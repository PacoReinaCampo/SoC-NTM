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

-- Control the content based addressing operation through the START and READY handshake.

entity model_content_based_addressing is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the content based addressing.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the content based addressing.
    start : in    std_logic;
    ready : out   std_logic;

    k_in_enable : in    std_logic; -- for j in 0 to J-1

    k_out_enable : out   std_logic; -- for j in 0 to J-1

    m_in_i_enable : in    std_logic; -- for i in 0 to I-1
    m_in_j_enable : in    std_logic; -- for j in 0 to J-1

    m_out_i_enable : out   std_logic; -- for i in 0 to I-1
    m_out_j_enable : out   std_logic; -- for j in 0 to J-1

    c_out_enable : out   std_logic; -- for i in 0 to I-1

    -- DATA
    -- Dimension limits for the content based addressing.
    size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the K channel.
    k_in    : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    beta_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    m_in    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the C channel.
    c_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_content_based_addressing;

-- Internal datapath and control for the content based addressing.

architecture model_content_based_addressing_architecture of model_content_based_addressing is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Inputs:
  -- K_IN [J]
  -- BETA_IN [1]
  -- M_IN [I,J]

  -- Outputs:
  -- C_OUT [I]

  -- States:
  -- INPUT_I_STATE, CLEAN_IN_I_STATE
  -- INPUT_J_STATE, CLEAN_IN_J_STATE

  -- OUTPUT_I_STATE, CLEAN_OUT_J_STATE

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type controller_k_in_fsm_t is (
    STATE_STARTER_K_IN, -- STEP 0
    STATE_INPUT_K_IN_J, -- STEP 1
    STATE_CLEAN_K_IN_J  -- STEP 2
  );

  -- Legal phases of the controller m in sequence.

  type controller_m_in_fsm_t is (
    STATE_STARTER_M_IN, -- STEP 0
    STATE_INPUT_M_IN_I, -- STEP 1
    STATE_INPUT_M_IN_J, -- STEP 2
    STATE_CLEAN_M_IN_I, -- STEP 3
    STATE_CLEAN_M_IN_J  -- STEP 4
  );

  -- Legal phases of the controller c output sequence.

  type controller_c_out_fsm_t is (
    STATE_STARTER_C_OUT, -- STEP 0
    STATE_CLEAN_C_OUT_I, -- STEP 1
    STATE_OUTPUT_C_OUT_I -- STEP 2
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal controller_k_in_fsm_int : controller_k_in_fsm_t;
  signal controller_m_in_fsm_int : controller_m_in_fsm_t;

  -- Current phase of the controller c output.
  signal controller_c_out_fsm_int : controller_c_out_fsm_t;

  -- Buffer
  -- Working values for vector k input internal.
  signal vector_k_in_int : vector_buffer_t;
  signal matrix_m_in_int : matrix_buffer_t;

  -- Local storage for vector c output internal.
  signal vector_c_out_int : vector_buffer_t;

  -- Control Internal
  signal index_j_k_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i m input loop.
  signal index_i_m_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_m_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i c output loop.
  signal index_i_c_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Enable transfers on the data k in path.
  signal data_k_in_enable_int : std_logic;
  signal data_m_in_enable_int : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- C(M[i,·],k,beta)[i] = softmax(exponentiation(cosine_similarity(k,M[i,·])·beta))[i]

  -- CONTROL
  -- Sequence the k input state machine.
  p_k_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      k_out_enable <= '0';

      -- Control Internal
      index_j_k_in_loop <= ZERO_CONTROL;

      data_k_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_k_in_fsm_int is

        when STATE_STARTER_K_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            k_out_enable <= '1';

            -- Control Internal
            index_j_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= '0';

            -- FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_J;
          else
            -- Control Outputs
            k_out_enable <= '0';
          end if;

        when STATE_INPUT_K_IN_J => -- STEP 1

          if (k_in_enable = '1') then
            -- Data Inputs
            vector_k_in_int(to_integer(unsigned(index_j_k_in_loop))) <= k_in;

            -- FSM Control
            controller_k_in_fsm_int <= STATE_CLEAN_K_IN_J;
          end if;

          -- Control Outputs
          k_out_enable <= '0';

        when STATE_CLEAN_K_IN_J => -- STEP 2

          if (unsigned(index_j_k_in_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            k_out_enable <= '1';

            -- Control Internal
            index_j_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= '1';

            -- FSM Control
            controller_k_in_fsm_int <= STATE_STARTER_K_IN;
          elsif (unsigned(index_j_k_in_loop) < unsigned(size_j_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            k_out_enable <= '1';

            -- Control Internal
            index_j_k_in_loop <= std_logic_vector(unsigned(index_j_k_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_J;
          end if;

        when others =>

          -- FSM Control
          controller_k_in_fsm_int <= STATE_STARTER_K_IN;

      end case;

    end if;

  end process p_k_in_fsm;

  -- Sequence the m input state machine.
  p_m_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      m_out_i_enable <= '0';
      m_out_j_enable <= '0';

      -- Control Internal
      index_i_m_in_loop <= ZERO_CONTROL;
      index_j_m_in_loop <= ZERO_CONTROL;

      data_m_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_m_in_fsm_int is

        when STATE_STARTER_M_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            m_out_i_enable <= '1';
            m_out_j_enable <= '1';

            -- Control Internal
            index_i_m_in_loop <= ZERO_CONTROL;
            index_j_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= '0';

            -- FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_I;
          else
            -- Control Outputs
            m_out_i_enable <= '0';
            m_out_j_enable <= '0';
          end if;

        when STATE_INPUT_M_IN_I => -- STEP 1

          if ((m_in_i_enable = '1') and (m_in_j_enable = '1')) then
            -- Data Inputs
            matrix_m_in_int(to_integer(unsigned(index_i_m_in_loop)), to_integer(unsigned(index_j_m_in_loop))) <= m_in;

            -- FSM Control
            controller_m_in_fsm_int <= STATE_CLEAN_M_IN_J;
          end if;

          -- Control Outputs
          m_out_i_enable <= '0';
          m_out_j_enable <= '0';

        when STATE_INPUT_M_IN_J => -- STEP 2

          if (m_in_j_enable = '1') then
            -- Data Inputs
            matrix_m_in_int(to_integer(unsigned(index_i_m_in_loop)), to_integer(unsigned(index_j_m_in_loop))) <= m_in;

            -- FSM Control
            if (unsigned(index_j_m_in_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) then
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_I;
            else
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_J;
            end if;
          end if;

          -- Control Outputs
          m_out_j_enable <= '0';

        when STATE_CLEAN_M_IN_I => -- STEP 3

          if ((unsigned(index_i_m_in_loop) = unsigned(size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_m_in_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            m_out_i_enable <= '1';
            m_out_j_enable <= '1';

            -- Control Internal
            index_i_m_in_loop <= ZERO_CONTROL;
            index_j_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= '1';

            -- FSM Control
            controller_m_in_fsm_int <= STATE_STARTER_M_IN;
          elsif ((unsigned(index_i_m_in_loop) < unsigned(size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_m_in_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            m_out_i_enable <= '1';
            m_out_j_enable <= '1';

            -- Control Internal
            index_i_m_in_loop <= std_logic_vector(unsigned(index_i_m_in_loop) + unsigned(ONE_CONTROL));
            index_j_m_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_I;
          end if;

        when STATE_CLEAN_M_IN_J => -- STEP 4

          if (unsigned(index_j_m_in_loop) < unsigned(size_j_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            m_out_j_enable <= '1';

            -- Control Internal
            index_j_m_in_loop <= std_logic_vector(unsigned(index_j_m_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_J;
          end if;

        when others =>

          -- FSM Control
          controller_m_in_fsm_int <= STATE_STARTER_M_IN;

      end case;

    end if;

  end process p_m_in_fsm;

  -- Sequence the c output state machine.
  p_c_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      c_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      c_out_enable <= '0';

      -- Control Internal
      index_i_c_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_c_out_fsm_int is

        when STATE_STARTER_C_OUT => -- STEP 0

          if (data_k_in_enable_int = '1' and data_m_in_enable_int = '1') then
            -- Control Internal
            vector_c_out_int <= function_model_vector_content_based_addressing (
                                                                                SIZE_N_IN         => size_i_in,
                                                                                SIZE_W_IN         => size_j_in,

                                                                                vector_k_input    => vector_k_in_int,
                                                                                scalar_beta_input => beta_in,
                                                                                matrix_m_input    => matrix_m_in_int
                                                                              );

            -- Control Internal
            index_i_c_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_c_out_fsm_int <= STATE_CLEAN_C_OUT_I;
          end if;

        when STATE_CLEAN_C_OUT_I => -- STEP 1

          -- Control Outputs
          c_out_enable <= '0';

          -- FSM Control
          controller_c_out_fsm_int <= STATE_OUTPUT_C_OUT_I;

        when STATE_OUTPUT_C_OUT_I => -- STEP 2

          if (unsigned(index_i_c_out_loop) = unsigned(size_i_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            c_out <= vector_c_out_int(to_integer(unsigned(index_i_c_out_loop)));

            -- Control Outputs
            ready <= '1';

            c_out_enable <= '1';

            -- Control Internal
            index_i_c_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_c_out_fsm_int <= STATE_STARTER_C_OUT;
          elsif (unsigned(index_i_c_out_loop) < unsigned(size_i_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            c_out <= vector_c_out_int(to_integer(unsigned(index_i_c_out_loop)));

            -- Control Outputs
            c_out_enable <= '1';

            -- Control Internal
            index_i_c_out_loop <= std_logic_vector(unsigned(index_i_c_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_c_out_fsm_int <= STATE_CLEAN_C_OUT_I;
          end if;

        when others =>

          -- FSM Control
          controller_c_out_fsm_int <= STATE_STARTER_C_OUT;

      end case;

    end if;

  end process p_c_out_fsm;

end architecture model_content_based_addressing_architecture;
