--------------------------------------------------------------------------------
--                                            __ _      _     _               --
--                                           / _(_)    | |   | |              --
--                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |              --
--               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |              --
--              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |              --
--               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|              --
--                  | |                                                       --
--                  |_|                                                       --
--                                                                            --
--                                                                            --
--              Peripheral-NTM for MPSoC                                      --
--              Neural Turing Machine for MPSoC                               --
--                                                                            --
--------------------------------------------------------------------------------

-- Copyright (c) 2020-2021 by the author(s)
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in
-- all copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
-- THE SOFTWARE.
--
--------------------------------------------------------------------------------
-- Author(s):
--   Paco Reina Campo <pacoreinacampo@queenfield.tech>

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.model_arithmetic_vhdl_pkg.all;
  use work.model_math_vhdl_pkg.all;
  use work.model_ntm_core_vhdl_pkg.all;

-- Reduce weighted memory rows over the slot dimension for each read head.

entity model_reading is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the reading.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the reading.
    start : in    std_logic;
    ready : out   std_logic;

    m_in_j_enable : in    std_logic; -- for j in 0 to N-1
    m_in_k_enable : in    std_logic; -- for k in 0 to W-1

    w_in_i_enable : in    std_logic; -- for i in 0 to R-1
    w_in_j_enable : in    std_logic; -- for j in 0 to N-1

    m_out_j_enable : out   std_logic; -- for j in 0 to N-1
    m_out_k_enable : out   std_logic; -- for k in 0 to W-1

    w_out_i_enable : out   std_logic; -- for i in 0 to R-1
    w_out_j_enable : out   std_logic; -- for j in 0 to N-1

    r_out_i_enable : out   std_logic; -- for i in 0 to R-1
    r_out_k_enable : out   std_logic; -- for k in 0 to W-1

    -- DATA
    -- Dimension limits for the reading.
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the W channel.
    w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the R channel.
    r_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_reading;

-- Internal datapath and control for the reading.

architecture model_reading_architecture of model_reading is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Inputs:
  -- W_IN [R,N]
  -- M_IN [N,W]

  -- Outputs:
  -- M_OUT [R,W]

  -- States:
  -- INPUT_R_STATE, CLEAN_IN_R_STATE
  -- INPUT_N_STATE, CLEAN_IN_N_STATE
  -- INPUT_W_STATE, CLEAN_IN_W_STATE

  -- OUTPUT_R_STATE, CLEAN_OUT_R_STATE
  -- OUTPUT_N_STATE, CLEAN_OUT_N_STATE

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type controller_w_in_fsm_t is (
    STATE_STARTER_W_IN, -- STEP 0
    STATE_INPUT_W_IN_I, -- STEP 1
    STATE_INPUT_W_IN_J, -- STEP 2
    STATE_CLEAN_W_IN_I, -- STEP 3
    STATE_CLEAN_W_IN_J  -- STEP 4
  );

  -- Legal phases of the controller m in sequence.

  type controller_m_in_fsm_t is (
    STATE_STARTER_M_IN, -- STEP 0
    STATE_INPUT_M_IN_J, -- STEP 1
    STATE_INPUT_M_IN_K, -- STEP 2
    STATE_CLEAN_M_IN_J, -- STEP 3
    STATE_CLEAN_M_IN_K  -- STEP 4
  );

  -- Legal phases of the controller r output sequence.

  type controller_r_out_fsm_t is (
    STATE_STARTER_R_OUT,  -- STEP 0
    STATE_CLEAN_R_OUT_I,  -- STEP 1
    STATE_CLEAN_R_OUT_K,  -- STEP 2
    STATE_OUTPUT_R_OUT_I, -- STEP 3
    STATE_OUTPUT_R_OUT_K  -- STEP 4
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal controller_w_in_fsm_int : controller_w_in_fsm_t;
  signal controller_m_in_fsm_int : controller_m_in_fsm_t;

  -- Current phase of the controller r output.
  signal controller_r_out_fsm_int : controller_r_out_fsm_t;

  -- Buffer
  -- Working values for matrix w input internal.
  signal matrix_w_in_int : matrix_buffer_t;
  signal matrix_m_in_int : matrix_buffer_t;

  -- Local storage for matrix r output internal.
  signal matrix_r_out_int : matrix_buffer_t;

  -- Control Internal
  signal index_i_w_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_w_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for j m input loop.
  signal index_j_m_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_m_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i r output loop.
  signal index_i_r_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_r_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Enable transfers on the data w in path.
  signal data_w_in_enable_int : std_logic;
  signal data_m_in_enable_int : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- r(t;i;k) = summation(w(t;i;j)·M(t;j;k))[j in 1 to N]

  -- CONTROL
  -- Sequence the w input state machine.
  p_w_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      w_out_i_enable <= '0';
      w_out_j_enable <= '0';

      -- Control Internal
      index_i_w_in_loop <= ZERO_CONTROL;
      index_j_w_in_loop <= ZERO_CONTROL;

      data_w_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_w_in_fsm_int is

        when STATE_STARTER_W_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            w_out_i_enable <= '1';
            w_out_j_enable <= '1';

            -- Control Internal
            index_i_w_in_loop <= ZERO_CONTROL;
            index_j_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= '0';

            -- FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_I;
          else
            -- Control Outputs
            w_out_i_enable <= '0';
            w_out_j_enable <= '0';
          end if;

        when STATE_INPUT_W_IN_I => -- STEP 1

          if ((w_in_i_enable = '1') and (w_in_j_enable = '1')) then
            -- Data Inputs
            matrix_w_in_int(to_integer(unsigned(index_i_w_in_loop)), to_integer(unsigned(index_j_w_in_loop))) <= w_in;

            -- FSM Control
            controller_w_in_fsm_int <= STATE_CLEAN_W_IN_J;
          end if;

          -- Control Outputs
          w_out_i_enable <= '0';
          w_out_j_enable <= '0';

        when STATE_INPUT_W_IN_J => -- STEP 2

          if (w_in_j_enable = '1') then
            -- Data Inputs
            matrix_w_in_int(to_integer(unsigned(index_i_w_in_loop)), to_integer(unsigned(index_j_w_in_loop))) <= w_in;

            -- FSM Control
            if (unsigned(index_j_w_in_loop) = unsigned(size_n_in) - unsigned(ONE_CONTROL)) then
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_I;
            else
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_J;
            end if;
          end if;

          -- Control Outputs
          w_out_j_enable <= '0';

        when STATE_CLEAN_W_IN_I => -- STEP 3

          if ((unsigned(index_i_w_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_w_in_loop) = unsigned(size_n_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            w_out_i_enable <= '1';
            w_out_j_enable <= '1';

            -- Control Internal
            index_i_w_in_loop <= ZERO_CONTROL;
            index_j_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= '1';

            -- FSM Control
            controller_w_in_fsm_int <= STATE_STARTER_W_IN;
          elsif ((unsigned(index_i_w_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_w_in_loop) = unsigned(size_n_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            w_out_i_enable <= '1';
            w_out_j_enable <= '1';

            -- Control Internal
            index_i_w_in_loop <= std_logic_vector(unsigned(index_i_w_in_loop) + unsigned(ONE_CONTROL));
            index_j_w_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_I;
          end if;

        when STATE_CLEAN_W_IN_J => -- STEP 4

          if (unsigned(index_j_w_in_loop) < unsigned(size_n_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            w_out_j_enable <= '1';

            -- Control Internal
            index_j_w_in_loop <= std_logic_vector(unsigned(index_j_w_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_J;
          end if;

        when others =>

          -- FSM Control
          controller_w_in_fsm_int <= STATE_STARTER_W_IN;

      end case;

    end if;

  end process p_w_in_fsm;

  -- Sequence the m input state machine.
  p_m_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      m_out_j_enable <= '0';
      m_out_k_enable <= '0';

      -- Control Internal
      index_j_m_in_loop <= ZERO_CONTROL;
      index_k_m_in_loop <= ZERO_CONTROL;

      data_m_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_m_in_fsm_int is

        when STATE_STARTER_M_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            m_out_j_enable <= '1';
            m_out_k_enable <= '1';

            -- Control Internal
            index_j_m_in_loop <= ZERO_CONTROL;
            index_k_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= '0';

            -- FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_J;
          else
            -- Control Outputs
            m_out_j_enable <= '0';
            m_out_k_enable <= '0';
          end if;

        when STATE_INPUT_M_IN_J => -- STEP 1

          if ((m_in_j_enable = '1') and (m_in_k_enable = '1')) then
            -- Data Inputs
            matrix_m_in_int(to_integer(unsigned(index_j_m_in_loop)), to_integer(unsigned(index_k_m_in_loop))) <= m_in;

            -- FSM Control
            controller_m_in_fsm_int <= STATE_CLEAN_M_IN_K;
          end if;

          -- Control Outputs
          m_out_j_enable <= '0';
          m_out_k_enable <= '0';

        when STATE_INPUT_M_IN_K => -- STEP 2

          if (m_in_k_enable = '1') then
            -- Data Inputs
            matrix_m_in_int(to_integer(unsigned(index_j_m_in_loop)), to_integer(unsigned(index_k_m_in_loop))) <= m_in;

            -- FSM Control
            if (unsigned(index_k_m_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_J;
            else
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_K;
            end if;
          end if;

          -- Control Outputs
          m_out_k_enable <= '0';

        when STATE_CLEAN_M_IN_J => -- STEP 3

          if ((unsigned(index_j_m_in_loop) = unsigned(size_n_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_m_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            m_out_j_enable <= '1';
            m_out_k_enable <= '1';

            -- Control Internal
            index_j_m_in_loop <= ZERO_CONTROL;
            index_k_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= '1';

            -- FSM Control
            controller_m_in_fsm_int <= STATE_STARTER_M_IN;
          elsif ((unsigned(index_j_m_in_loop) < unsigned(size_n_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_m_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            m_out_j_enable <= '1';
            m_out_k_enable <= '1';

            -- Control Internal
            index_j_m_in_loop <= std_logic_vector(unsigned(index_j_m_in_loop) + unsigned(ONE_CONTROL));
            index_k_m_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_J;
          end if;

        when STATE_CLEAN_M_IN_K => -- STEP 4

          if (unsigned(index_k_m_in_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            m_out_k_enable <= '1';

            -- Control Internal
            index_k_m_in_loop <= std_logic_vector(unsigned(index_k_m_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_K;
          end if;

        when others =>

          -- FSM Control
          controller_m_in_fsm_int <= STATE_STARTER_M_IN;

      end case;

    end if;

  end process p_m_in_fsm;

  -- Sequence the r output state machine.
  p_r_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      r_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      r_out_i_enable <= '0';
      r_out_k_enable <= '0';

      -- Control Internal
      index_i_r_out_loop <= ZERO_CONTROL;
      index_k_r_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_r_out_fsm_int is

        when STATE_STARTER_R_OUT => -- STEP 0

          if (data_w_in_enable_int = '1' and data_m_in_enable_int = '1') then
            -- Data Internal
            matrix_r_out_int <= function_model_reading (
                                                        size_r_in      => size_r_in,
                                                        size_n_in      => size_n_in,
                                                        size_w_in      => size_w_in,

                                                        matrix_w_input => matrix_w_in_int,
                                                        matrix_m_input => matrix_m_in_int
                                                      );

            -- Control Internal
            index_i_r_out_loop <= ZERO_CONTROL;
            index_k_r_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_r_out_fsm_int <= STATE_CLEAN_R_OUT_I;
          end if;

        when STATE_CLEAN_R_OUT_I => -- STEP 1

          -- Control Outputs
          r_out_i_enable <= '0';
          r_out_k_enable <= '0';

          -- FSM Control
          controller_r_out_fsm_int <= STATE_OUTPUT_R_OUT_K;

        when STATE_CLEAN_R_OUT_K => -- STEP 2

          -- Control Outputs
          r_out_k_enable <= '0';

          -- FSM Control
          if (unsigned(index_k_r_out_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            controller_r_out_fsm_int <= STATE_OUTPUT_R_OUT_I;
          else
            controller_r_out_fsm_int <= STATE_OUTPUT_R_OUT_K;
          end if;

        when STATE_OUTPUT_R_OUT_I => -- STEP 3

          if ((unsigned(index_i_r_out_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_r_out_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            r_out <= matrix_r_out_int(to_integer(unsigned(index_i_r_out_loop)), to_integer(unsigned(index_k_r_out_loop)));

            -- Control Outputs
            ready <= '1';

            r_out_i_enable <= '1';
            r_out_k_enable <= '1';

            -- Control Internal
            index_i_r_out_loop <= ZERO_CONTROL;
            index_k_r_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_r_out_fsm_int <= STATE_STARTER_R_OUT;
          elsif ((unsigned(index_i_r_out_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_r_out_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            r_out <= matrix_r_out_int(to_integer(unsigned(index_i_r_out_loop)), to_integer(unsigned(index_k_r_out_loop)));

            -- Control Outputs
            r_out_i_enable <= '1';
            r_out_k_enable <= '1';

            -- Control Internal
            index_i_r_out_loop <= std_logic_vector(unsigned(index_i_r_out_loop) + unsigned(ONE_CONTROL));
            index_k_r_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_r_out_fsm_int <= STATE_CLEAN_R_OUT_I;
          end if;

        when STATE_OUTPUT_R_OUT_K => -- STEP 4

          if (unsigned(index_k_r_out_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            r_out <= matrix_r_out_int(to_integer(unsigned(index_i_r_out_loop)), to_integer(unsigned(index_k_r_out_loop)));

            -- Control Outputs
            r_out_k_enable <= '1';

            -- Control Internal
            index_k_r_out_loop <= std_logic_vector(unsigned(index_k_r_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_r_out_fsm_int <= STATE_CLEAN_R_OUT_K;
          end if;

        when others =>

          -- FSM Control
          controller_r_out_fsm_int <= STATE_STARTER_R_OUT;

      end case;

    end if;

  end process p_r_out_fsm;

end architecture model_reading_architecture;
