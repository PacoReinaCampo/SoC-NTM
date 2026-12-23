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

-- Control the trainer operation through the START and READY handshake.

entity model_trainer is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the trainer.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the trainer.
    start : in    std_logic;
    ready : out   std_logic;

    x_in_t_enable : in    std_logic; -- for t in 0 to T-1
    x_in_x_enable : in    std_logic; -- for x in 0 to X-1

    x_out_t_enable : out   std_logic; -- for t in 0 to T-1
    x_out_x_enable : out   std_logic; -- for x in 0 to X-1

    h_in_t_enable : in    std_logic; -- for t in 0 to T-1
    h_in_l_enable : in    std_logic; -- for l in 0 to L-1

    h_out_t_enable : out   std_logic; -- for t in 0 to T-1
    h_out_l_enable : out   std_logic; -- for l in 0 to L-1

    w_out_l_enable : out   std_logic; -- for l in 0 to L-1
    w_out_x_enable : out   std_logic; -- for x in 0 to X-1

    b_out_l_enable : out   std_logic; -- for l in 0 to L-1

    -- DATA
    -- Dimension limits for the trainer.
    size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the X channel.
    x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    h_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the W channel.
    w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_trainer;

-- Internal datapath and control for the trainer.

architecture model_trainer_architecture of model_trainer is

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
    STATE_INPUT_X_IN_X, -- STEP 2
    STATE_CLEAN_X_IN_T, -- STEP 3
    STATE_CLEAN_X_IN_X  -- STEP 4
  );

  -- Legal phases of the controller h in sequence.

  type controller_h_in_fsm_t is (
    STATE_STARTER_H_IN, -- STEP 0
    STATE_INPUT_H_IN_T, -- STEP 1
    STATE_INPUT_H_IN_L, -- STEP 2
    STATE_CLEAN_H_IN_T, -- STEP 3
    STATE_CLEAN_H_IN_L  -- STEP 4
  );

  -- Legal phases of the controller w output sequence.

  type controller_w_out_fsm_t is (
    STATE_STARTER_W_OUT,  -- STEP 0
    STATE_CLEAN_W_OUT_L,  -- STEP 1
    STATE_CLEAN_W_OUT_X,  -- STEP 2
    STATE_OUTPUT_W_OUT_L, -- STEP 3
    STATE_OUTPUT_W_OUT_X  -- STEP 4
  );

  -- Legal phases of the controller b output sequence.

  type controller_b_out_fsm_t is (
    STATE_STARTER_B_OUT, -- STEP 0
    STATE_CLEAN_B_OUT_L, -- STEP 1
    STATE_OUTPUT_B_OUT_L -- STEP 2
  );

  -- Legal phases of the controller output sequence.

  type controller_out_fsm_t is (
    STATE_STARTER_OUT, -- STEP 0
    STATE_CLEAN_OUT,   -- STEP 1
    STATE_OUTPUT_OUT   -- STEP 2
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal controller_x_in_fsm_int : controller_x_in_fsm_t;
  signal controller_h_in_fsm_int : controller_h_in_fsm_t;

  -- Current phase of the controller w output.
  signal controller_w_out_fsm_int : controller_w_out_fsm_t;
  signal controller_b_out_fsm_int : controller_b_out_fsm_t;

  -- Current phase of the controller output.
  signal controller_out_fsm_int : controller_out_fsm_t;

  -- Buffer
  -- Working values for matrix x input internal.
  signal matrix_x_in_int : matrix_buffer_t;
  signal matrix_h_in_int : matrix_buffer_t;

  -- Working values for matrix w output internal.
  signal matrix_w_out_int : matrix_buffer_t;
  signal vector_b_out_int : vector_buffer_t;

  -- Control Internal
  signal index_t_x_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_x_x_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for t h input loop.
  signal index_t_h_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_l_h_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l w output loop.
  signal index_l_w_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_x_w_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l b output loop.
  signal index_l_b_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Enable transfers on the data x in path.
  signal data_x_in_enable_int : std_logic;
  signal data_h_in_enable_int : std_logic;

  -- Enable transfers on the data w output path.
  signal data_w_out_enable_int : std_logic;
  signal data_b_out_enable_int : std_logic;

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
      x_out_x_enable <= '0';

      -- Control Internal
      index_t_x_in_loop <= ZERO_CONTROL;
      index_x_x_in_loop <= ZERO_CONTROL;

      data_x_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_x_in_fsm_int is

        when STATE_STARTER_X_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            x_out_t_enable <= '1';
            x_out_x_enable <= '1';

            -- Control Internal
            index_t_x_in_loop <= ZERO_CONTROL;
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= '0';

            -- FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_T;
          else
            -- Control Outputs
            x_out_t_enable <= '0';
            x_out_x_enable <= '0';
          end if;

        when STATE_INPUT_X_IN_T => -- STEP 1

          if ((x_in_t_enable = '1') and (x_in_x_enable = '1')) then
            -- Data Inputs
            matrix_x_in_int(to_integer(unsigned(index_t_x_in_loop)), to_integer(unsigned(index_x_x_in_loop))) <= x_in;

            -- FSM Control
            controller_x_in_fsm_int <= STATE_CLEAN_X_IN_X;
          end if;

          -- Control Outputs
          x_out_t_enable <= '0';
          x_out_x_enable <= '0';

        when STATE_INPUT_X_IN_X => -- STEP 2

          if (x_in_x_enable = '1') then
            -- Data Inputs
            matrix_x_in_int(to_integer(unsigned(index_t_x_in_loop)), to_integer(unsigned(index_x_x_in_loop))) <= x_in;

            -- FSM Control
            if (unsigned(index_x_x_in_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_T;
            else
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_X;
            end if;
          end if;

          -- Control Outputs
          x_out_x_enable <= '0';

        when STATE_CLEAN_X_IN_T => -- STEP 3

          if ((unsigned(index_t_x_in_loop) = unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_x_in_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            x_out_t_enable <= '1';
            x_out_x_enable <= '1';

            -- Control Internal
            index_t_x_in_loop <= ZERO_CONTROL;
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= '1';

            -- FSM Control
            controller_x_in_fsm_int <= STATE_STARTER_X_IN;
          elsif ((unsigned(index_t_x_in_loop) < unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_x_in_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            x_out_t_enable <= '1';
            x_out_x_enable <= '1';

            -- Control Internal
            index_t_x_in_loop <= std_logic_vector(unsigned(index_t_x_in_loop) + unsigned(ONE_CONTROL));
            index_x_x_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_T;
          end if;

        when STATE_CLEAN_X_IN_X => -- STEP 4

          if (unsigned(index_x_x_in_loop) < unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            x_out_x_enable <= '1';

            -- Control Internal
            index_x_x_in_loop <= std_logic_vector(unsigned(index_x_x_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_X;
          end if;

        when others =>

          -- FSM Control
          controller_x_in_fsm_int <= STATE_STARTER_X_IN;

      end case;

    end if;

  end process p_x_in_fsm;

  -- Sequence the h input state machine.
  p_h_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      h_out_t_enable <= '0';
      h_out_l_enable <= '0';

      -- Control Internal
      index_t_h_in_loop <= ZERO_CONTROL;
      index_l_h_in_loop <= ZERO_CONTROL;

      data_h_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_h_in_fsm_int is

        when STATE_STARTER_H_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            h_out_t_enable <= '1';
            h_out_l_enable <= '1';

            -- Control Internal
            index_t_h_in_loop <= ZERO_CONTROL;
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= '0';

            -- FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_T;
          else
            -- Control Outputs
            h_out_t_enable <= '0';
            h_out_l_enable <= '0';
          end if;

        when STATE_INPUT_H_IN_T => -- STEP 1

          if ((h_in_t_enable = '1') and (h_in_l_enable = '1')) then
            -- Data Inputs
            matrix_h_in_int(to_integer(unsigned(index_t_h_in_loop)), to_integer(unsigned(index_l_h_in_loop))) <= h_in;

            -- FSM Control
            controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
          end if;

          -- Control Outputs
          h_out_t_enable <= '0';
          h_out_l_enable <= '0';

        when STATE_INPUT_H_IN_L => -- STEP 2

          if (h_in_l_enable = '1') then
            -- Data Inputs
            matrix_h_in_int(to_integer(unsigned(index_t_h_in_loop)), to_integer(unsigned(index_l_h_in_loop))) <= h_in;

            -- FSM Control
            if (unsigned(index_l_h_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              controller_h_in_fsm_int <= STATE_CLEAN_H_IN_T;
            else
              controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
            end if;
          end if;

          -- Control Outputs
          h_out_l_enable <= '0';

        when STATE_CLEAN_H_IN_T => -- STEP 3

          if ((unsigned(index_t_h_in_loop) = unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_h_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            h_out_t_enable <= '1';
            h_out_l_enable <= '1';

            -- Control Internal
            index_t_h_in_loop <= ZERO_CONTROL;
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= '1';

            -- FSM Control
            controller_h_in_fsm_int <= STATE_STARTER_H_IN;
          elsif ((unsigned(index_t_h_in_loop) < unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_h_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            h_out_t_enable <= '1';
            h_out_l_enable <= '1';

            -- Control Internal
            index_t_h_in_loop <= std_logic_vector(unsigned(index_t_h_in_loop) + unsigned(ONE_CONTROL));
            index_l_h_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_T;
          end if;

        when STATE_CLEAN_H_IN_L => -- STEP 4

          if (unsigned(index_l_h_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            h_out_l_enable <= '1';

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

  -- dW(l;x) = summation(d*(t;l) · x(t;x))[t in 0 to T]
  p_w_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      w_out <= ZERO_DATA;

      -- Control Outputs
      w_out_l_enable <= '0';
      w_out_x_enable <= '0';

      -- Control Internal
      data_w_out_enable_int <= '0';

      index_l_w_out_loop <= ZERO_CONTROL;
      index_x_w_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_w_out_fsm_int is

        when STATE_STARTER_W_OUT => -- STEP 0

          if (start = '1') then
            -- Control Internal
            index_l_w_out_loop <= ZERO_CONTROL;
            index_x_w_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_L;
          end if;

          -- Control Outputs
          w_out_l_enable <= '0';
          w_out_x_enable <= '0';

        when STATE_CLEAN_W_OUT_L => -- STEP 1

          if (index_l_w_out_loop = ZERO_CONTROL and index_x_w_out_loop = ZERO_CONTROL) then
            if (data_x_in_enable_int = '1' and data_h_in_enable_int = '1') then
              -- Data Internal
              matrix_w_out_int <= function_model_pnn_w_trainer (
                                                                size_t_in      => size_t_in,
                                                                size_x_in      => size_x_in,
                                                                size_l_in      => size_l_in,

                                                                vector_x_input => matrix_x_in_int,
                                                                vector_h_input => matrix_h_in_int
                                                              );

              -- Control Internal
              data_w_out_enable_int <= '0';

              index_l_w_out_loop <= ZERO_CONTROL;
              index_x_w_out_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_X;
            end if;
          else
            -- FSM Control
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_X;
          end if;

          -- Control Outputs
          w_out_l_enable <= '0';
          w_out_x_enable <= '0';

        when STATE_CLEAN_W_OUT_X => -- STEP 2

          -- Control Outputs
          w_out_x_enable <= '0';

          -- FSM Control
          if (unsigned(index_x_w_out_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_L;
          else
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_X;
          end if;

        when STATE_OUTPUT_W_OUT_L => -- STEP 3

          if ((unsigned(index_l_w_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_w_out_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            w_out <= matrix_w_out_int(to_integer(unsigned(index_l_w_out_loop)), to_integer(unsigned(index_x_w_out_loop)));

            -- Control Outputs
            w_out_l_enable <= '1';
            w_out_x_enable <= '1';

            -- Control Internal
            data_w_out_enable_int <= '1';

            index_l_w_out_loop <= ZERO_CONTROL;
            index_x_w_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_out_fsm_int <= STATE_STARTER_W_OUT;
          elsif ((unsigned(index_l_w_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_w_out_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            w_out <= matrix_w_out_int(to_integer(unsigned(index_l_w_out_loop)), to_integer(unsigned(index_x_w_out_loop)));

            -- Control Outputs
            w_out_l_enable <= '1';
            w_out_x_enable <= '1';

            -- Control Internal
            index_l_w_out_loop <= std_logic_vector(unsigned(index_l_w_out_loop) + unsigned(ONE_CONTROL));
            index_x_w_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_L;
          end if;

        when STATE_OUTPUT_W_OUT_X => -- STEP 4

          if (unsigned(index_x_w_out_loop) < unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            w_out_x_enable <= '1';

            -- Control Internal
            index_x_w_out_loop <= std_logic_vector(unsigned(index_x_w_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_X;
          end if;

        when others =>

          -- FSM Control
          controller_w_out_fsm_int <= STATE_STARTER_W_OUT;

      end case;

    end if;

  end process p_w_out_fsm;

  -- db(l) = summation(d*(t;l))[t in 0 to T]
  p_b_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      b_out <= ZERO_DATA;

      -- Control Outputs
      b_out_l_enable <= '0';

      -- Control Internal
      data_b_out_enable_int <= '0';

      index_l_b_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_b_out_fsm_int is

        when STATE_STARTER_B_OUT => -- STEP 0

          if (start = '1') then
            -- Control Internal
            index_l_b_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_b_out_fsm_int <= STATE_CLEAN_B_OUT_L;
          end if;

          -- Control Outputs
          b_out_l_enable <= '0';

        when STATE_CLEAN_B_OUT_L => -- STEP 1

          if (index_l_b_out_loop = ZERO_CONTROL) then
            if (data_h_in_enable_int = '1') then
              -- Control Internal
              vector_b_out_int <= function_model_pnn_b_trainer (
                                                                size_t_in      => size_t_in,
                                                                size_l_in      => size_l_in,

                                                                vector_h_input => matrix_h_in_int
                                                              );

              -- Control Internal
              data_b_out_enable_int <= '0';

              index_l_b_out_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_b_out_fsm_int <= STATE_OUTPUT_B_OUT_L;
            end if;
          else
            -- FSM Control
            controller_b_out_fsm_int <= STATE_OUTPUT_B_OUT_L;
          end if;

          -- Control Outputs
          b_out_l_enable <= '0';

        when STATE_OUTPUT_B_OUT_L => -- STEP 2

          if (unsigned(index_l_b_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Internal
            data_b_out_enable_int <= '1';

            index_l_b_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_b_out_fsm_int <= STATE_STARTER_B_OUT;
          elsif (unsigned(index_l_b_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Internal
            index_l_b_out_loop <= std_logic_vector(unsigned(index_l_b_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_b_out_fsm_int <= STATE_CLEAN_B_OUT_L;
          end if;

          -- Data Outputs
          b_out <= vector_b_out_int(to_integer(unsigned(index_l_b_out_loop)));

          -- Control Outputs
          b_out_l_enable <= '1';

        when others =>

          -- FSM Control
          controller_b_out_fsm_int <= STATE_STARTER_B_OUT;

      end case;

    end if;

  end process p_b_out_fsm;

  -- Sequence the output state machine.
  p_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      ready <= '0';
    elsif (rising_edge(clk)) then

      case controller_out_fsm_int is

        when STATE_STARTER_OUT => -- STEP 0

          if (start = '1') then
            -- FSM Control
            controller_out_fsm_int <= STATE_CLEAN_OUT;
          end if;

          -- Control Outputs
          ready <= '0';

        when STATE_CLEAN_OUT => -- STEP 1

          if (data_w_out_enable_int = '1' and data_b_out_enable_int = '1') then
            -- FSM Control
            controller_out_fsm_int <= STATE_OUTPUT_OUT;
          end if;

        when STATE_OUTPUT_OUT => -- STEP 2

          -- Control Outputs
          ready <= '1';

          -- FSM Control
          controller_out_fsm_int <= STATE_STARTER_OUT;

        when others =>

          -- FSM Control
          controller_out_fsm_int <= STATE_STARTER_OUT;

      end case;

    end if;

  end process p_out_fsm;

end architecture model_trainer_architecture;
