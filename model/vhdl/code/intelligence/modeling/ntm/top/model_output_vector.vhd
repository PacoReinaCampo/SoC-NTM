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

-- Combine read-head data and the controller state into the output vector.

entity model_output_vector is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the output vector.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the output vector.
    start : in    std_logic;
    ready : out   std_logic;

    p_in_i_enable : in    std_logic; -- for i in 0 to R-1
    p_in_y_enable : in    std_logic; -- for y in 0 to Y-1
    p_in_k_enable : in    std_logic; -- for k in 0 to W-1

    p_out_i_enable : out   std_logic; -- for i in 0 to R-1
    p_out_y_enable : out   std_logic; -- for y in 0 to Y-1
    p_out_k_enable : out   std_logic; -- for k in 0 to W-1

    r_in_i_enable : in    std_logic; -- for i in 0 to R-1
    r_in_k_enable : in    std_logic; -- for j in 0 to W-1

    r_out_i_enable : out   std_logic; -- for i in 0 to R-1
    r_out_k_enable : out   std_logic; -- for j in 0 to W-1

    q_in_y_enable : in    std_logic; -- for y in 0 to Y-1
    q_in_l_enable : in    std_logic; -- for l in 0 to L-1

    q_out_y_enable : out   std_logic; -- for y in 0 to Y-1
    q_out_l_enable : out   std_logic; -- for l in 0 to L-1

    h_in_enable : in    std_logic; -- for l in 0 to L-1

    h_out_enable : out   std_logic; -- for l in 0 to L-1

    y_out_enable : out   std_logic; -- for y in 0 to Y-1

    -- DATA
    -- Dimension limits for the output vector.
    size_y_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the P channel.
    p_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    r_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Input data for the Q channel.
    q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    h_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the Y channel.
    y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_output_vector;

-- Internal datapath and control for the output vector.

architecture model_output_vector_architecture of model_output_vector is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- P_IN [R,Y,W], R_IN [Y,L]
  -- Q_IN [Y,L],   H_IN [L]

  -- Outputs:
  -- Y_OUT [Y]

  -- States:
  -- INPUT_R_STATE, CLEAN_IN_R_STATE
  -- INPUT_Y_STATE, CLEAN_IN_Y_STATE
  -- INPUT_L_STATE, CLEAN_IN_L_STATE
  -- INPUT_W_STATE, CLEAN_IN_W_STATE

  -- OUTPUT_Y_STATE, CLEAN_OUT_Y_STATE

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type controller_p_in_fsm_t is (
    STATE_STARTER_P_IN, -- STEP 0
    STATE_INPUT_P_IN_I, -- STEP 1
    STATE_INPUT_P_IN_Y, -- STEP 2
    STATE_INPUT_P_IN_K, -- STEP 3
    STATE_CLEAN_P_IN_I, -- STEP 4
    STATE_CLEAN_P_IN_Y, -- STEP 5
    STATE_CLEAN_P_IN_K  -- STEP 6
  );

  -- Legal phases of the controller r in sequence.

  type controller_r_in_fsm_t is (
    STATE_STARTER_R_IN, -- STEP 0
    STATE_INPUT_R_IN_I, -- STEP 1
    STATE_INPUT_R_IN_K, -- STEP 2
    STATE_CLEAN_R_IN_I, -- STEP 3
    STATE_CLEAN_R_IN_K  -- STEP 4
  );

  -- Legal phases of the controller q in sequence.

  type controller_q_in_fsm_t is (
    STATE_STARTER_Q_IN, -- STEP 0
    STATE_INPUT_Q_IN_Y, -- STEP 1
    STATE_INPUT_Q_IN_L, -- STEP 2
    STATE_CLEAN_Q_IN_Y, -- STEP 3
    STATE_CLEAN_Q_IN_L  -- STEP 4
  );

  -- Legal phases of the controller h in sequence.

  type controller_h_in_fsm_t is (
    STATE_STARTER_H_IN, -- STEP 0
    STATE_INPUT_H_IN_L, -- STEP 1
    STATE_CLEAN_H_IN_L  -- STEP 2
  );

  -- Legal phases of the controller y output sequence.

  type controller_y_out_fsm_t is (
    STATE_STARTER_Y_OUT, -- STEP 0
    STATE_CLEAN_Y_OUT_Y, -- STEP 1
    STATE_OUTPUT_Y_OUT_Y -- STEP 2
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal controller_p_in_fsm_int : controller_p_in_fsm_t;
  signal controller_r_in_fsm_int : controller_r_in_fsm_t;
  signal controller_q_in_fsm_int : controller_q_in_fsm_t;
  signal controller_h_in_fsm_int : controller_h_in_fsm_t;

  -- Current phase of the controller y output.
  signal controller_y_out_fsm_int : controller_y_out_fsm_t;

  -- Buffer
  -- Working values for tensor p input internal.
  signal tensor_p_in_int : tensor_buffer_t;
  signal matrix_r_in_int : matrix_buffer_t;
  signal matrix_q_in_int : matrix_buffer_t;
  signal vector_h_in_int : vector_buffer_t;

  -- Local storage for vector y output internal.
  signal vector_y_out_int : vector_buffer_t;

  -- Control Internal
  signal index_i_p_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_y_p_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_p_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i r input loop.
  signal index_i_r_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_r_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for y q input loop.
  signal index_y_q_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_l_q_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l h input loop.
  signal index_l_h_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for y y output loop.
  signal index_y_y_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Enable transfers on the data p in path.
  signal data_p_in_enable_int : std_logic;
  signal data_r_in_enable_int : std_logic;
  signal data_q_in_enable_int : std_logic;
  signal data_h_in_enable_int : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- y(t;y) = P(i;y;k)·r(t;i;k) + Q(y;l)·h(t;l)

  -- CONTROL
  -- Sequence the in state machine.
  p_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      p_out_i_enable <= '0';
      p_out_y_enable <= '0';
      p_out_k_enable <= '0';

      -- Control Internal
      index_i_p_in_loop <= ZERO_CONTROL;
      index_y_p_in_loop <= ZERO_CONTROL;
      index_k_p_in_loop <= ZERO_CONTROL;

      data_p_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_p_in_fsm_int is

        when STATE_STARTER_P_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            p_out_i_enable <= '1';
            p_out_y_enable <= '1';
            p_out_k_enable <= '1';

            -- Control Internal
            index_i_p_in_loop <= ZERO_CONTROL;
            index_y_p_in_loop <= ZERO_CONTROL;
            index_k_p_in_loop <= ZERO_CONTROL;

            data_p_in_enable_int <= '0';

            -- FSM Control
            controller_p_in_fsm_int <= STATE_INPUT_P_IN_I;
          else
            -- Control Outputs
            p_out_i_enable <= '0';
            p_out_y_enable <= '0';
            p_out_k_enable <= '0';
          end if;

        when STATE_INPUT_P_IN_I | STATE_INPUT_P_IN_Y | STATE_INPUT_P_IN_K =>

          if ((p_in_i_enable = '1' or controller_p_in_fsm_int = STATE_INPUT_P_IN_Y or controller_p_in_fsm_int = STATE_INPUT_P_IN_K) and
              (p_in_y_enable = '1' or controller_p_in_fsm_int = STATE_INPUT_P_IN_K) and
              (p_in_k_enable = '1')) then
            -- Data Inputs
            tensor_p_in_int(to_integer(unsigned(index_i_p_in_loop)), to_integer(unsigned(index_y_p_in_loop)), to_integer(unsigned(index_k_p_in_loop))) <= p_in;

            -- FSM Control
            if ((unsigned(index_y_p_in_loop) = unsigned(size_y_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_p_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
              controller_p_in_fsm_int <= STATE_CLEAN_P_IN_I;
            elsif (unsigned(index_k_p_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
              controller_p_in_fsm_int <= STATE_CLEAN_P_IN_Y;
            else
              controller_p_in_fsm_int <= STATE_CLEAN_P_IN_K;
            end if;
          end if;

          -- Control Outputs
          p_out_i_enable <= '0';
          p_out_y_enable <= '0';
          p_out_k_enable <= '0';

        when STATE_CLEAN_P_IN_I => -- STEP 3

          if ((unsigned(index_i_p_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_y_p_in_loop) = unsigned(size_y_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_p_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            p_out_i_enable <= '1';
            p_out_y_enable <= '1';
            p_out_k_enable <= '1';

            -- Control Internal
            index_i_p_in_loop <= ZERO_CONTROL;
            index_y_p_in_loop <= ZERO_CONTROL;
            index_k_p_in_loop <= ZERO_CONTROL;

            data_p_in_enable_int <= '1';

            -- FSM Control
            controller_p_in_fsm_int <= STATE_STARTER_P_IN;
          elsif ((unsigned(index_i_p_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_y_p_in_loop) = unsigned(size_y_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_p_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            p_out_i_enable <= '1';
            p_out_y_enable <= '1';
            p_out_k_enable <= '1';

            -- Control Internal
            index_i_p_in_loop <= std_logic_vector(unsigned(index_i_p_in_loop) + unsigned(ONE_CONTROL));
            index_y_p_in_loop <= ZERO_CONTROL;
            index_k_p_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_p_in_fsm_int <= STATE_INPUT_P_IN_I;
          end if;

        when STATE_CLEAN_P_IN_Y => -- STEP 3

          if ((unsigned(index_y_p_in_loop) < unsigned(size_y_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_p_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            p_out_y_enable <= '1';
            p_out_k_enable <= '1';

            -- Control Internal
            index_y_p_in_loop <= std_logic_vector(unsigned(index_y_p_in_loop) + unsigned(ONE_CONTROL));
            index_k_p_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_p_in_fsm_int <= STATE_INPUT_P_IN_Y;
          end if;

        when STATE_CLEAN_P_IN_K => -- STEP 4

          if (unsigned(index_k_p_in_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            p_out_k_enable <= '1';

            -- Control Internal
            index_k_p_in_loop <= std_logic_vector(unsigned(index_k_p_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_p_in_fsm_int <= STATE_INPUT_P_IN_K;
          end if;

        when others =>

          -- FSM Control
          controller_p_in_fsm_int <= STATE_STARTER_P_IN;

      end case;

    end if;

  end process p_in_fsm;

  -- Sequence the r input state machine.
  p_r_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      r_out_i_enable <= '0';
      r_out_k_enable <= '0';

      -- Control Internal
      index_i_r_in_loop <= ZERO_CONTROL;
      index_k_r_in_loop <= ZERO_CONTROL;

      data_r_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_r_in_fsm_int is

        when STATE_STARTER_R_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            r_out_i_enable <= '1';
            r_out_k_enable <= '1';

            -- Control Internal
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= '0';

            -- FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_I;
          else
            -- Control Outputs
            r_out_i_enable <= '0';
            r_out_k_enable <= '0';
          end if;

        when STATE_INPUT_R_IN_I => -- STEP 1

          if ((r_in_i_enable = '1') and (r_in_k_enable = '1')) then
            -- Data Inputs
            matrix_r_in_int(to_integer(unsigned(index_i_r_in_loop)), to_integer(unsigned(index_k_r_in_loop))) <= r_in;

            -- FSM Control
            controller_r_in_fsm_int <= STATE_CLEAN_R_IN_K;
          end if;

          -- Control Outputs
          r_out_i_enable <= '0';
          r_out_k_enable <= '0';

        when STATE_INPUT_R_IN_K => -- STEP 2

          if (r_in_k_enable = '1') then
            -- Data Inputs
            matrix_r_in_int(to_integer(unsigned(index_i_r_in_loop)), to_integer(unsigned(index_k_r_in_loop))) <= r_in;

            -- FSM Control
            if (unsigned(index_k_r_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_I;
            else
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_K;
            end if;
          end if;

          -- Control Outputs
          r_out_k_enable <= '0';

        when STATE_CLEAN_R_IN_I => -- STEP 3

          if ((unsigned(index_i_r_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_r_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            r_out_i_enable <= '1';
            r_out_k_enable <= '1';

            -- Control Internal
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= '1';

            -- FSM Control
            controller_r_in_fsm_int <= STATE_STARTER_R_IN;
          elsif ((unsigned(index_i_r_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_r_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            r_out_i_enable <= '1';
            r_out_k_enable <= '1';

            -- Control Internal
            index_i_r_in_loop <= std_logic_vector(unsigned(index_i_r_in_loop) + unsigned(ONE_CONTROL));
            index_k_r_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_I;
          end if;

        when STATE_CLEAN_R_IN_K => -- STEP 4

          if (unsigned(index_k_r_in_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            r_out_k_enable <= '1';

            -- Control Internal
            index_k_r_in_loop <= std_logic_vector(unsigned(index_k_r_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_K;
          end if;

        when others =>

          -- FSM Control
          controller_r_in_fsm_int <= STATE_STARTER_R_IN;

      end case;

    end if;

  end process p_r_in_fsm;

  -- Sequence the q input state machine.
  p_q_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      q_out_y_enable <= '0';
      q_out_l_enable <= '0';

      -- Control Internal
      index_y_q_in_loop <= ZERO_CONTROL;
      index_l_q_in_loop <= ZERO_CONTROL;

      data_q_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_q_in_fsm_int is

        when STATE_STARTER_Q_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            q_out_y_enable <= '1';
            q_out_l_enable <= '1';

            -- Control Internal
            index_y_q_in_loop <= ZERO_CONTROL;
            index_l_q_in_loop <= ZERO_CONTROL;

            data_q_in_enable_int <= '0';

            -- FSM Control
            controller_q_in_fsm_int <= STATE_INPUT_Q_IN_Y;
          else
            -- Control Outputs
            q_out_y_enable <= '0';
            q_out_l_enable <= '0';
          end if;

        when STATE_INPUT_Q_IN_Y => -- STEP 1

          if ((q_in_y_enable = '1') and (q_in_l_enable = '1')) then
            -- Data Inputs
            matrix_q_in_int(to_integer(unsigned(index_y_q_in_loop)), to_integer(unsigned(index_l_q_in_loop))) <= q_in;

            -- FSM Control
            controller_q_in_fsm_int <= STATE_CLEAN_Q_IN_L;
          end if;

          -- Control Outputs
          q_out_y_enable <= '0';
          q_out_l_enable <= '0';

        when STATE_INPUT_Q_IN_L => -- STEP 2

          if (q_in_l_enable = '1') then
            -- Data Inputs
            matrix_q_in_int(to_integer(unsigned(index_y_q_in_loop)), to_integer(unsigned(index_l_q_in_loop))) <= q_in;

            -- FSM Control
            if (unsigned(index_l_q_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              controller_q_in_fsm_int <= STATE_CLEAN_Q_IN_Y;
            else
              controller_q_in_fsm_int <= STATE_CLEAN_Q_IN_L;
            end if;
          end if;

          -- Control Outputs
          q_out_l_enable <= '0';

        when STATE_CLEAN_Q_IN_Y => -- STEP 3

          if ((unsigned(index_y_q_in_loop) = unsigned(size_y_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_q_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            q_out_y_enable <= '1';
            q_out_l_enable <= '1';

            -- Control Internal
            index_y_q_in_loop <= ZERO_CONTROL;
            index_l_q_in_loop <= ZERO_CONTROL;

            data_q_in_enable_int <= '1';

            -- FSM Control
            controller_q_in_fsm_int <= STATE_STARTER_Q_IN;
          elsif ((unsigned(index_y_q_in_loop) < unsigned(size_y_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_q_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            q_out_y_enable <= '1';
            q_out_l_enable <= '1';

            -- Control Internal
            index_y_q_in_loop <= std_logic_vector(unsigned(index_y_q_in_loop) + unsigned(ONE_CONTROL));
            index_l_q_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_q_in_fsm_int <= STATE_INPUT_Q_IN_Y;
          end if;

        when STATE_CLEAN_Q_IN_L => -- STEP 4

          if (unsigned(index_l_q_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            q_out_l_enable <= '1';

            -- Control Internal
            index_l_q_in_loop <= std_logic_vector(unsigned(index_l_q_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_q_in_fsm_int <= STATE_INPUT_Q_IN_L;
          end if;

        when others =>

          -- FSM Control
          controller_q_in_fsm_int <= STATE_STARTER_Q_IN;

      end case;

    end if;

  end process p_q_in_fsm;

  -- Sequence the h input state machine.
  p_h_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      h_out_enable <= '0';

      -- Control Internal
      index_l_h_in_loop <= ZERO_CONTROL;

      data_h_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_h_in_fsm_int is

        when STATE_STARTER_H_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            h_out_enable <= '1';

            -- Control Internal
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= '0';

            -- FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_L;
          else
            -- Control Outputs
            h_out_enable <= '0';
          end if;

        when STATE_INPUT_H_IN_L => -- STEP 1

          if (h_in_enable = '1') then
            -- Data Inputs
            vector_h_in_int(to_integer(unsigned(index_l_h_in_loop))) <= h_in;

            -- FSM Control
            controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
          end if;

          -- Control Outputs
          h_out_enable <= '0';

        when STATE_CLEAN_H_IN_L => -- STEP 2

          if (unsigned(index_l_h_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            h_out_enable <= '1';

            -- Control Internal
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= '1';

            -- FSM Control
            controller_h_in_fsm_int <= STATE_STARTER_H_IN;
          elsif (unsigned(index_l_h_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            h_out_enable <= '1';

            -- Control Internal
            index_l_h_in_loop <= std_logic_vector(unsigned(index_l_h_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_L;
          end if;

        when others =>

          -- FSM Control
          controller_h_in_fsm_int <= STATE_STARTER_H_IN;

      end case;

    end if;

  end process p_h_in_fsm;

  -- Sequence the y output state machine.
  p_y_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      y_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      y_out_enable <= '0';

      -- Control Internal
      index_y_y_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_y_out_fsm_int is

        when STATE_STARTER_Y_OUT => -- STEP 0

          y_out_enable <= '0';
          if (start = '1') then
            ready <= '0';
          elsif (ready = '0' and data_p_in_enable_int = '1' and data_r_in_enable_int = '1' and data_q_in_enable_int = '1' and data_h_in_enable_int = '1') then
            -- Control Internal
            vector_y_out_int <= function_model_output_vector (
                                                              size_y_in      => size_y_in,
                                                              size_l_in      => size_l_in,
                                                              size_w_in      => size_w_in,
                                                              size_r_in      => size_r_in,

                                                              tensor_p_input => tensor_p_in_int,
                                                              matrix_r_input => matrix_r_in_int,

                                                              matrix_q_input => matrix_q_in_int,
                                                              vector_h_input => vector_h_in_int
                                                            );

            -- Control Internal
            index_y_y_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_Y;
          end if;

        when STATE_CLEAN_Y_OUT_Y => -- STEP 1

          -- Control Outputs
          y_out_enable <= '0';

          -- FSM Control
          controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_Y;

        when STATE_OUTPUT_Y_OUT_Y => -- STEP 2

          if (unsigned(index_y_y_out_loop) = unsigned(size_y_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            y_out <= vector_y_out_int(to_integer(unsigned(index_y_y_out_loop)));

            -- Control Outputs
            ready <= '1';

            y_out_enable <= '1';

            -- Control Internal
            index_y_y_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;
          elsif (unsigned(index_y_y_out_loop) < unsigned(size_y_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            y_out <= vector_y_out_int(to_integer(unsigned(index_y_y_out_loop)));

            -- Control Outputs
            y_out_enable <= '1';

            -- Control Internal
            index_y_y_out_loop <= std_logic_vector(unsigned(index_y_y_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_Y;
          end if;

        when others =>

          -- FSM Control
          controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;

      end case;

    end if;

  end process p_y_out_fsm;

end architecture model_output_vector_architecture;
