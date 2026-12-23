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
  use work.model_pnn_controller_vhdl_pkg.all;

-- Control the trainer matrix differentiation operation through the START and READY handshake.

entity model_trainer_matrix_differentiation is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the trainer matrix differentiation.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the trainer matrix differentiation.
    start : in    std_logic;
    ready : out   std_logic;

    x_in_t_enable : in    std_logic; -- for t in 0 to T-1
    x_in_i_enable : in    std_logic; -- for i in 0 to R-1
    x_in_l_enable : in    std_logic; -- for l in 0 to L-1

    x_out_t_enable : out   std_logic; -- for t in 0 to T-1
    x_out_i_enable : out   std_logic; -- for i in 0 to R-1
    x_out_l_enable : out   std_logic; -- for l in 0 to L-1

    y_out_t_enable : out   std_logic; -- for l in 0 to T-1
    y_out_i_enable : out   std_logic; -- for i in 0 to R-1
    y_out_l_enable : out   std_logic; -- for l in 0 to L-1

    -- DATA
    -- Dimension limits for the trainer matrix differentiation.
    size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Input data for the X channel.
    x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the Y channel.
    y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_trainer_matrix_differentiation;

-- Internal datapath and control for the trainer matrix differentiation.

architecture model_trainer_matrix_differentiation_architecture of model_trainer_matrix_differentiation is

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type controller_x_in_fsm_t is (
    STATE_STARTER_X_IN, -- STEP 0
    STATE_INPUT_X_IN_T, -- STEP 1
    STATE_INPUT_X_IN_I, -- STEP 2
    STATE_INPUT_X_IN_L, -- STEP 3
    STATE_CLEAN_X_IN_T, -- STEP 4
    STATE_CLEAN_X_IN_I, -- STEP 5
    STATE_CLEAN_X_IN_L  -- STEP 6
  );

  -- Legal phases of the controller y output sequence.

  type controller_y_out_fsm_t is (
    STATE_STARTER_Y_OUT,  -- STEP 0
    STATE_CLEAN_Y_OUT_T,  -- STEP 1
    STATE_CLEAN_Y_OUT_I,  -- STEP 2
    STATE_CLEAN_Y_OUT_L,  -- STEP 3
    STATE_OUTPUT_Y_OUT_T, -- STEP 4
    STATE_OUTPUT_Y_OUT_I, -- STEP 5
    STATE_OUTPUT_Y_OUT_L  -- STEP 6
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal controller_x_in_fsm_int : controller_x_in_fsm_t;

  -- Current phase of the controller y output.
  signal controller_y_out_fsm_int : controller_y_out_fsm_t;

  -- Buffer
  -- Local storage for tensor x input internal.
  signal tensor_x_in_int : tensor_buffer_t;

  -- Local storage for tensor y output internal.
  signal tensor_y_out_int : tensor_buffer_t;

  -- Control Internal
  signal index_t_x_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_i_x_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_l_x_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for t y output loop.
  signal index_t_y_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_i_y_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_l_y_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Enable transfers on the data x in path.
  signal data_x_in_enable_int : std_logic;

  -- Enable transfers on the data y output path.
  signal data_y_out_enable_int : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- CONTROL
  -- Sequence the x input state machine.
  p_x_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      x_out_t_enable <= '0';
      x_out_i_enable <= '0';
      x_out_l_enable <= '0';

      -- Control Internal
      index_t_x_in_loop <= ZERO_CONTROL;
      index_i_x_in_loop <= ZERO_CONTROL;
      index_l_x_in_loop <= ZERO_CONTROL;

      data_x_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_x_in_fsm_int is

        when STATE_STARTER_X_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            x_out_t_enable <= '1';
            x_out_i_enable <= '1';
            x_out_l_enable <= '1';

            -- Control Internal
            index_t_x_in_loop <= ZERO_CONTROL;
            index_i_x_in_loop <= ZERO_CONTROL;
            index_l_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= '0';

            -- FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_T;
          else
            -- Control Outputs
            x_out_t_enable <= '0';
            x_out_i_enable <= '0';
            x_out_l_enable <= '0';
          end if;

        when STATE_INPUT_X_IN_T => -- STEP 1

          if ((x_in_t_enable = '1') and (x_in_i_enable = '1') and (x_in_l_enable = '1')) then
            -- Data Inputs
            tensor_x_in_int(to_integer(unsigned(index_t_x_in_loop)), to_integer(unsigned(index_i_x_in_loop)), to_integer(unsigned(index_l_x_in_loop))) <= x_in;

            -- FSM Control
            controller_x_in_fsm_int <= STATE_CLEAN_X_IN_L;
          end if;

          -- Control Outputs
          x_out_t_enable <= '0';
          x_out_i_enable <= '0';
          x_out_l_enable <= '0';

        when STATE_INPUT_X_IN_I => -- STEP 2

          if (x_in_i_enable = '1' and x_in_l_enable = '1') then
            -- Data Inputs
            tensor_x_in_int(to_integer(unsigned(index_t_x_in_loop)), to_integer(unsigned(index_i_x_in_loop)), to_integer(unsigned(index_l_x_in_loop))) <= x_in;

            -- FSM Control
            if (unsigned(index_l_x_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_T;
            else
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_L;
            end if;
          end if;

          -- Control Outputs
          x_out_i_enable <= '0';
          x_out_l_enable <= '0';

        when STATE_INPUT_X_IN_L => -- STEP 3

          if (x_in_l_enable = '1') then
            -- Data Inputs
            tensor_x_in_int(to_integer(unsigned(index_t_x_in_loop)), to_integer(unsigned(index_i_x_in_loop)), to_integer(unsigned(index_l_x_in_loop))) <= x_in;

            -- FSM Control
            if ((unsigned(index_i_x_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_x_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_T;
            elsif (unsigned(index_l_x_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_I;
            else
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_L;
            end if;
          end if;

          -- Control Outputs
          x_out_l_enable <= '0';

        when STATE_CLEAN_X_IN_T => -- STEP 4

          if ((unsigned(index_t_x_in_loop) = unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_i_x_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            x_out_t_enable <= '1';
            x_out_i_enable <= '1';
            x_out_l_enable <= '1';

            -- Control Internal
            index_t_x_in_loop <= ZERO_CONTROL;
            index_i_x_in_loop <= ZERO_CONTROL;
            index_l_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= '1';

            -- FSM Control
            controller_x_in_fsm_int <= STATE_STARTER_X_IN;
          elsif ((unsigned(index_t_x_in_loop) < unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_i_x_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            x_out_t_enable <= '1';
            x_out_i_enable <= '1';
            x_out_l_enable <= '1';

            -- Control Internal
            index_t_x_in_loop <= std_logic_vector(unsigned(index_t_x_in_loop) + unsigned(ONE_CONTROL));
            index_i_x_in_loop <= ZERO_CONTROL;
            index_l_x_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_T;
          end if;

        when STATE_CLEAN_X_IN_I => -- STEP 5

          if ((unsigned(index_i_x_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_x_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            x_out_i_enable <= '1';
            x_out_l_enable <= '1';

            -- Control Internal
            index_i_x_in_loop <= std_logic_vector(unsigned(index_i_x_in_loop) + unsigned(ONE_CONTROL));
            index_l_x_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_I;
          end if;

        when STATE_CLEAN_X_IN_L => -- STEP 6

          if (unsigned(index_l_x_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            x_out_l_enable <= '1';

            -- Control Internal
            index_l_x_in_loop <= std_logic_vector(unsigned(index_l_x_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_L;
          end if;

        when others =>

          -- FSM Control
          controller_x_in_fsm_int <= STATE_STARTER_X_IN;

      end case;

    end if;

  end process p_x_in_fsm;

  -- Sequence the y output state machine.
  p_y_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      y_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      y_out_t_enable <= '0';
      y_out_i_enable <= '0';
      y_out_l_enable <= '0';

      -- Control Internal
      data_y_out_enable_int <= '0';

      index_t_y_out_loop <= ZERO_CONTROL;
      index_i_y_out_loop <= ZERO_CONTROL;
      index_l_y_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_y_out_fsm_int is

        when STATE_STARTER_Y_OUT => -- STEP 0

          if (start = '1') then
            -- Control Internal
            index_t_y_out_loop <= ZERO_CONTROL;
            index_i_y_out_loop <= ZERO_CONTROL;
            index_l_y_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_T;
          end if;

          -- Control Outputs
          ready <= '0';

          y_out_t_enable <= '0';
          y_out_i_enable <= '0';
          y_out_l_enable <= '0';

        when STATE_CLEAN_Y_OUT_T => -- STEP 1

          if (index_t_y_out_loop = ZERO_CONTROL and index_l_y_out_loop = ZERO_CONTROL) then
            if (data_x_in_enable_int = '1') then
              -- Data Internal
              tensor_y_out_int <= function_trainer_matrix_differentiation (
                                                                           size_t_in    => size_t_in,
                                                                           size_r_in    => size_r_in,
                                                                           size_l_in    => size_l_in,

                                                                           length_in    => length_in,

                                                                           matrix_input => tensor_x_in_int
                                                                         );

              -- Control Internal
              data_y_out_enable_int <= '0';

              index_t_y_out_loop <= ZERO_CONTROL;
              index_i_y_out_loop <= ZERO_CONTROL;
              index_l_y_out_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_L;
            end if;
          else
            -- FSM Control
            controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_L;
          end if;

          -- Control Outputs
          y_out_t_enable <= '0';
          y_out_i_enable <= '0';
          y_out_l_enable <= '0';

        when STATE_CLEAN_Y_OUT_I => -- STEP 2

          -- Control Outputs
          y_out_i_enable <= '0';
          y_out_l_enable <= '0';

          -- FSM Control
          if (unsigned(index_l_y_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_I;
          else
            controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_L;
          end if;

        when STATE_CLEAN_Y_OUT_L => -- STEP 3

          -- Control Outputs
          y_out_l_enable <= '0';

          -- FSM Control
          if ((unsigned(index_i_y_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_y_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_T;
          elsif (unsigned(index_l_y_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_I;
          else
            controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_L;
          end if;

        when STATE_OUTPUT_Y_OUT_T => -- STEP 4

          if ((unsigned(index_t_y_out_loop) = unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_i_y_out_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            y_out <= tensor_y_out_int(to_integer(unsigned(index_t_y_out_loop)), to_integer(unsigned(index_i_y_out_loop)), to_integer(unsigned(index_l_y_out_loop)));

            -- Control Outputs
            ready <= '1';

            y_out_t_enable <= '1';
            y_out_i_enable <= '1';
            y_out_l_enable <= '1';

            -- Control Internal
            data_y_out_enable_int <= '1';

            index_t_y_out_loop <= ZERO_CONTROL;
            index_i_y_out_loop <= ZERO_CONTROL;
            index_l_y_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;
          elsif ((unsigned(index_t_y_out_loop) < unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_i_y_out_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            y_out <= tensor_y_out_int(to_integer(unsigned(index_t_y_out_loop)), to_integer(unsigned(index_i_y_out_loop)), to_integer(unsigned(index_l_y_out_loop)));

            -- Control Outputs
            y_out_t_enable <= '1';
            y_out_i_enable <= '1';
            y_out_l_enable <= '1';

            -- Control Internal
            index_t_y_out_loop <= std_logic_vector(unsigned(index_t_y_out_loop) + unsigned(ONE_CONTROL));
            index_i_y_out_loop <= ZERO_CONTROL;
            index_l_y_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_T;
          end if;

        when STATE_OUTPUT_Y_OUT_I => -- STEP 5

          if ((unsigned(index_i_y_out_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_y_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            y_out <= tensor_y_out_int(to_integer(unsigned(index_t_y_out_loop)), to_integer(unsigned(index_i_y_out_loop)), to_integer(unsigned(index_l_y_out_loop)));

            -- Control Outputs
            y_out_i_enable <= '1';
            y_out_l_enable <= '1';

            -- Control Internal
            index_i_y_out_loop <= std_logic_vector(unsigned(index_i_y_out_loop) + unsigned(ONE_CONTROL));
            index_l_y_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_I;
          end if;

        when STATE_OUTPUT_Y_OUT_L => -- STEP 6

          if (unsigned(index_l_y_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            y_out <= tensor_y_out_int(to_integer(unsigned(index_t_y_out_loop)), to_integer(unsigned(index_i_y_out_loop)), to_integer(unsigned(index_l_y_out_loop)));

            -- Control Outputs
            y_out_l_enable <= '1';

            -- Control Internal
            index_l_y_out_loop <= std_logic_vector(unsigned(index_l_y_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_L;
          end if;

        when others =>

          -- FSM Control
          controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;

      end case;

    end if;

  end process p_y_out_fsm;

end architecture model_trainer_matrix_differentiation_architecture;
