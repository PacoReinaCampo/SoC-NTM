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
  use work.accelerator_arithmetic_vhdl_pkg.all;
  use work.accelerator_math_vhdl_pkg.all;
  use work.accelerator_pnn_controller_vhdl_pkg.all;

-- Control the trainer operation through the START and READY handshake.

entity accelerator_trainer is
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

    -- Output data for the W channel.
    w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_trainer;

-- Internal datapath and control for the trainer.

architecture accelerator_trainer_architecture of accelerator_trainer is

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine
  -- Input

  -- Legal phases of the controller x in sequence.

  type controller_x_in_fsm_t is (
    STATE_STARTER_X_IN, -- STEP 0
    STATE_INPUT_X_IN_T, -- STEP 1
    STATE_INPUT_X_IN_X, -- STEP 2
    STATE_CLEAN_X_IN_T, -- STEP 3
    STATE_CLEAN_X_IN_X  -- STEP 4
  );

  -- Ops

  -- Legal phases of the controller differentiation sequence.

  type controller_differentiation_fsm_t is (
    STATE_STARTER_DIFFERENTIATION, -- STEP 0
    STATE_INPUT_I_DIFFERENTIATION, -- STEP 1
    STATE_INPUT_J_DIFFERENTIATION, -- STEP 2
    STATE_INPUT_K_DIFFERENTIATION, -- STEP 3
    STATE_CLEAN_I_DIFFERENTIATION, -- STEP 4
    STATE_CLEAN_J_DIFFERENTIATION, -- STEP 5
    STATE_CLEAN_K_DIFFERENTIATION  -- STEP 6
  );

  -- Output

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
    STATE_STARTER_B_OUT,  -- STEP 0
    STATE_CLEAN_B_OUT_T,  -- STEP 1
    STATE_CLEAN_B_OUT_L,  -- STEP 2
    STATE_OUTPUT_B_OUT_T, -- STEP 3
    STATE_OUTPUT_B_OUT_L  -- STEP 4
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  -- Input
  -- Current phase of the controller x in.
  signal controller_x_in_fsm_int : controller_x_in_fsm_t;

  -- Ops
  -- Current phase of the controller differentiation.
  signal controller_differentiation_fsm_int : controller_differentiation_fsm_t;

  -- Output
  -- Current phase of the controller w output.
  signal controller_w_out_fsm_int : controller_w_out_fsm_t;
  signal controller_b_out_fsm_int : controller_b_out_fsm_t;

  -- Buffer
  -- Input
  -- Local storage for matrix x input internal.
  signal matrix_x_in_int : matrix_buffer_t;

  -- Ops
  -- Local storage for tensor operation internal.
  signal tensor_operation_int : tensor_buffer_t;

  -- Output
  -- Working values for matrix w output internal.
  signal matrix_w_out_int : matrix_buffer_t;
  signal vector_b_out_int : vector_buffer_t;

  -- Control Internal - Index
  -- Input
  -- Position counters for t x input loop.
  signal index_t_x_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_x_x_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Ops
  -- Position counters for i differentiation loop.
  signal index_i_differentiation_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_differentiation_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_differentiation_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Output
  -- Position counters for l w output loop.
  signal index_l_w_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_x_w_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l b output loop.
  signal index_l_b_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Control Internal - Enable
  -- Input
  -- Enable transfers on the data x in path.
  signal data_x_in_enable_int : std_logic;

  -- Ops
  -- Enable transfers on the data differentiation path.
  signal data_differentiation_enable_int : std_logic;

  -- DIFFERENTIATION
  -- CONTROL
  -- Request and completion handshake for the differentiation.
  signal start_differentiation : std_logic;
  signal ready_differentiation : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_i_enable_differentiation : std_logic;
  signal data_in_j_enable_differentiation : std_logic;
  signal data_in_k_enable_differentiation : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_differentiation : std_logic;
  signal data_j_enable_differentiation : std_logic;
  signal data_k_enable_differentiation : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_differentiation : std_logic;
  signal data_out_j_enable_differentiation : std_logic;

  -- DATA
  -- Dimension limits for the trainer.
  signal size_i_in_differentiation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_differentiation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_differentiation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_differentiation   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_differentiation  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- SCALAR FLOAT ADDER
  -- CONTROL
  -- Request and completion handshake for the scalar float adder.
  signal start_scalar_float_adder : std_logic;
  signal ready_scalar_float_adder : std_logic;

  -- Operation selector for the scalar float adder.
  signal operation_scalar_float_adder : std_logic;

  -- DATA
  -- Input operands for the scalar float adder.
  signal data_a_in_scalar_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result and status from the scalar float adder.
  signal data_out_scalar_float_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_float_adder : std_logic;

  -- VECTOR SUMMATION
  -- CONTROL
  -- Request and completion handshake for the vector summation.
  signal start_vector_summation : std_logic;
  signal ready_vector_summation : std_logic;

  -- Enable transfers on the data input length path.
  signal data_in_length_enable_vector_summation : std_logic;
  signal data_in_enable_vector_summation        : std_logic;

  -- Enable transfers on the data path.
  signal data_enable_length_vector_summation : std_logic;
  signal data_enable_vector_summation        : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_summation : std_logic;

  -- DATA
  -- Dimension limits for the trainer.
  signal size_in_vector_summation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_vector_summation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_summation   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_summation  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- SCALAR FLOAT MULTIPLIER
  -- CONTROL
  -- Request and completion handshake for the scalar float multiplier.
  signal start_scalar_float_multiplier : std_logic;
  signal ready_scalar_float_multiplier : std_logic;

  -- DATA
  -- Input operands for the scalar float multiplier.
  signal data_a_in_scalar_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result and status from the scalar float multiplier.
  signal data_out_scalar_float_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_float_multiplier : std_logic;

  -- VECTOR DIFFERENTIATION
  -- CONTROL
  -- Request and completion handshake for the vector differentiation.
  signal start_vector_differentiation : std_logic;
  signal ready_vector_differentiation : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_enable_vector_differentiation : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_differentiation : std_logic;

  -- DATA
  -- Dimension limits for the trainer.
  signal size_in_vector_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_vector_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_vector_differentiation   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_differentiation  : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- INPUT CONTROL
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

  -- OPS CONTROL
  p_differentiation_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      data_in_i_enable_differentiation <= '0';
      data_in_j_enable_differentiation <= '0';
      data_in_k_enable_differentiation <= '0';

      data_differentiation_enable_int <= '0';

      index_i_differentiation_loop <= ZERO_CONTROL;
      index_j_differentiation_loop <= ZERO_CONTROL;
      index_k_differentiation_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_differentiation_fsm_int is

        when STATE_STARTER_DIFFERENTIATION => -- STEP 0

          -- Control Internal
          data_in_i_enable_differentiation <= '0';
          data_in_j_enable_differentiation <= '0';
          data_in_k_enable_differentiation <= '0';

          data_differentiation_enable_int <= '0';

          if (start = '1') then
            -- Data Inputs
            size_i_in_differentiation <= size_t_in;
            size_j_in_differentiation <= size_l_in;
            size_k_in_differentiation <= size_x_in;

            -- Control Internal
            index_i_differentiation_loop <= ZERO_CONTROL;
            index_j_differentiation_loop <= ZERO_CONTROL;
            index_k_differentiation_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_differentiation_fsm_int <= STATE_INPUT_I_DIFFERENTIATION;
          end if;

        when STATE_INPUT_I_DIFFERENTIATION => -- STEP 5

          -- Data Inputs
          data_in_differentiation <= tensor_operation_int(to_integer(unsigned(index_i_differentiation_loop)), to_integer(unsigned(index_j_differentiation_loop)), to_integer(unsigned(index_k_differentiation_loop)));

          -- Control Internal
          if (unsigned(index_i_differentiation_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_differentiation_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_differentiation_loop) = unsigned(ZERO_CONTROL)) then
            start_differentiation <= '1';
          end if;

          data_in_i_enable_differentiation <= '1';
          data_in_j_enable_differentiation <= '1';
          data_in_k_enable_differentiation <= '1';

          -- FSM Control
          controller_differentiation_fsm_int <= STATE_CLEAN_K_DIFFERENTIATION;

        when STATE_INPUT_J_DIFFERENTIATION => -- STEP 5

          -- Data Inputs
          data_in_differentiation <= tensor_operation_int(to_integer(unsigned(index_i_differentiation_loop)), to_integer(unsigned(index_j_differentiation_loop)), to_integer(unsigned(index_k_differentiation_loop)));

          data_in_j_enable_differentiation <= '1';
          data_in_k_enable_differentiation <= '1';

          -- FSM Control
          if (unsigned(index_k_differentiation_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            controller_differentiation_fsm_int <= STATE_CLEAN_J_DIFFERENTIATION;
          else
            controller_differentiation_fsm_int <= STATE_CLEAN_K_DIFFERENTIATION;
          end if;

        when STATE_INPUT_K_DIFFERENTIATION => -- STEP 6

          -- Data Inputs
          data_in_differentiation <= tensor_operation_int(to_integer(unsigned(index_i_differentiation_loop)), to_integer(unsigned(index_j_differentiation_loop)), to_integer(unsigned(index_k_differentiation_loop)));

          -- Control Internal
          data_in_k_enable_differentiation <= '1';

          -- FSM Control
          if ((unsigned(index_j_differentiation_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_differentiation_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
            controller_differentiation_fsm_int <= STATE_CLEAN_I_DIFFERENTIATION;
          elsif (unsigned(index_k_differentiation_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            controller_differentiation_fsm_int <= STATE_CLEAN_J_DIFFERENTIATION;
          else
            controller_differentiation_fsm_int <= STATE_CLEAN_K_DIFFERENTIATION;
          end if;

        when STATE_CLEAN_I_DIFFERENTIATION => -- STEP 7

          if (data_i_enable_differentiation = '1' and data_j_enable_differentiation = '1' and data_k_enable_differentiation = '1') then
            if ((unsigned(index_j_differentiation_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_differentiation_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
              -- Data Internal
              tensor_operation_int(to_integer(unsigned(index_i_differentiation_loop)), to_integer(unsigned(index_j_differentiation_loop)), to_integer(unsigned(index_k_differentiation_loop))) <= data_out_differentiation;

              -- Control Internal
              data_differentiation_enable_int <= '1';

              index_i_differentiation_loop <= ZERO_CONTROL;
              index_j_differentiation_loop <= ZERO_CONTROL;
              index_k_differentiation_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_differentiation_fsm_int <= STATE_STARTER_DIFFERENTIATION;
            elsif ((unsigned(index_j_differentiation_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_differentiation_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
              -- Data Internal
              tensor_operation_int(to_integer(unsigned(index_i_differentiation_loop)), to_integer(unsigned(index_j_differentiation_loop)), to_integer(unsigned(index_k_differentiation_loop))) <= data_out_differentiation;

              -- Control Internal
              index_i_differentiation_loop <= std_logic_vector(unsigned(index_i_differentiation_loop) + unsigned(ONE_CONTROL));
              index_j_differentiation_loop <= ZERO_CONTROL;
              index_k_differentiation_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_differentiation_fsm_int <= STATE_INPUT_J_DIFFERENTIATION;
            end if;
          else
            -- Control Internal
            start_differentiation <= '0';

            data_in_i_enable_differentiation <= '0';
            data_in_j_enable_differentiation <= '0';
            data_in_k_enable_differentiation <= '0';
          end if;

        when STATE_CLEAN_J_DIFFERENTIATION => -- STEP 7

          if (data_j_enable_differentiation = '1' and data_k_enable_differentiation = '1') then
            if ((unsigned(index_j_differentiation_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_differentiation_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
              -- Data Internal
              tensor_operation_int(to_integer(unsigned(index_i_differentiation_loop)), to_integer(unsigned(index_j_differentiation_loop)), to_integer(unsigned(index_k_differentiation_loop))) <= data_out_differentiation;

              -- Control Internal
              index_j_differentiation_loop <= std_logic_vector(unsigned(index_j_differentiation_loop) + unsigned(ONE_CONTROL));
              index_k_differentiation_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_differentiation_fsm_int <= STATE_INPUT_J_DIFFERENTIATION;
            end if;
          else
            -- Control Internal
            start_differentiation <= '0';

            data_in_i_enable_differentiation <= '0';
            data_in_j_enable_differentiation <= '0';
            data_in_k_enable_differentiation <= '0';
          end if;

        when STATE_CLEAN_K_DIFFERENTIATION => -- STEP 8

          if (data_k_enable_differentiation = '1') then
            if (unsigned(index_k_differentiation_loop) < unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              tensor_operation_int(to_integer(unsigned(index_i_differentiation_loop)), to_integer(unsigned(index_j_differentiation_loop)), to_integer(unsigned(index_k_differentiation_loop))) <= data_out_differentiation;

              -- Control Internal
              index_k_differentiation_loop <= std_logic_vector(unsigned(index_k_differentiation_loop) + unsigned(ONE_CONTROL));

              -- FSM Control
              controller_differentiation_fsm_int <= STATE_INPUT_J_DIFFERENTIATION;
            end if;
          else
            -- Control Internal
            start_differentiation <= '0';

            data_in_i_enable_differentiation <= '0';
            data_in_j_enable_differentiation <= '0';
            data_in_k_enable_differentiation <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_differentiation_fsm_int <= STATE_STARTER_DIFFERENTIATION;

      end case;

    end if;

  end process p_differentiation_fsm;

  -- OUTPUT CONTROL
  -- dW(l;x) = summation(d*(t;l) · x(t;x))[t in 0 to T]
  p_w_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      w_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      w_out_l_enable <= '0';
      w_out_x_enable <= '0';

      -- Control Internal
      index_l_w_out_loop <= ZERO_CONTROL;
      index_x_w_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_w_out_fsm_int is

        when STATE_STARTER_W_OUT => -- STEP 0

          if (data_x_in_enable_int = '1') then
            -- Data Internal

            -- Control Internal
            index_l_w_out_loop <= ZERO_CONTROL;
            index_x_w_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_L;
          end if;

        when STATE_CLEAN_W_OUT_L => -- STEP 1

          -- Control Outputs
          w_out_l_enable <= '0';
          w_out_x_enable <= '0';

          -- FSM Control
          controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_X;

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
            ready <= '1';

            w_out_l_enable <= '1';
            w_out_x_enable <= '1';

            -- Control Internal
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
      ready <= '0';

      b_out_l_enable <= '0';

      -- Control Internal
      index_l_b_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_b_out_fsm_int is

        when STATE_STARTER_B_OUT => -- STEP 0

          if (data_x_in_enable_int = '1') then
            -- Control Internal

            -- Control Internal
            index_l_b_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_b_out_fsm_int <= STATE_CLEAN_B_OUT_L;
          end if;

        when STATE_CLEAN_B_OUT_L => -- STEP 1

          -- Control Outputs
          b_out_l_enable <= '0';

          -- FSM Control
          controller_b_out_fsm_int <= STATE_OUTPUT_B_OUT_L;

        when STATE_OUTPUT_B_OUT_L => -- STEP 2

          if (unsigned(index_l_b_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            b_out <= vector_b_out_int(to_integer(unsigned(index_l_b_out_loop)));

            -- Control Outputs
            ready <= '1';

            b_out_l_enable <= '1';

            -- Control Internal
            index_l_b_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_b_out_fsm_int <= STATE_STARTER_B_OUT;
          elsif (unsigned(index_l_b_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            b_out <= vector_b_out_int(to_integer(unsigned(index_l_b_out_loop)));

            -- Control Outputs
            b_out_l_enable <= '1';

            -- Control Internal
            index_l_b_out_loop <= std_logic_vector(unsigned(index_l_b_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_b_out_fsm_int <= STATE_CLEAN_B_OUT_L;
          end if;

        when others =>

          -- FSM Control
          controller_b_out_fsm_int <= STATE_STARTER_B_OUT;

      end case;

    end if;

  end process p_b_out_fsm;

  -- SCALAR ADDER
  scalar_float_adder : accelerator_scalar_float_adder
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_scalar_float_adder,
      ready => ready_scalar_float_adder,

      OPERATION => operation_scalar_float_adder,

      -- DATA
      DATA_A_IN => data_a_in_scalar_float_adder,
      DATA_B_IN => data_b_in_scalar_float_adder,

      DATA_OUT     => data_out_scalar_float_adder,
      OVERFLOW_OUT => overflow_out_scalar_float_adder
    );

  -- SCALAR MULTIPLIER
  scalar_float_multiplier : accelerator_scalar_float_multiplier
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_scalar_float_multiplier,
      ready => ready_scalar_float_multiplier,

      -- DATA
      DATA_A_IN => data_a_in_scalar_float_multiplier,
      DATA_B_IN => data_b_in_scalar_float_multiplier,

      DATA_OUT     => data_out_scalar_float_multiplier,
      OVERFLOW_OUT => overflow_out_scalar_float_multiplier
    );

  -- VECTOR SUMMATION
  vector_summation : accelerator_vector_summation
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_vector_summation,
      ready => ready_vector_summation,

      DATA_IN_LENGTH_ENABLE => data_in_length_enable_vector_summation,
      DATA_IN_ENABLE        => data_in_enable_vector_summation,

      DATA_LENGTH_ENABLE => data_enable_length_vector_summation,
      DATA_ENABLE        => data_enable_vector_summation,

      DATA_OUT_ENABLE => data_out_enable_vector_summation,

      -- DATA
      SIZE_IN   => size_in_vector_summation,
      LENGTH_IN => length_in_vector_summation,
      DATA_IN   => data_in_vector_summation,
      DATA_OUT  => data_out_vector_summation
    );

  -- VECTOR DIFFERENTIATION
  vector_differentiation : accelerator_vector_differentiation
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_vector_differentiation,
      ready => ready_vector_differentiation,

      DATA_IN_ENABLE => data_in_enable_vector_differentiation,

      DATA_OUT_ENABLE => data_out_enable_vector_differentiation,

      -- DATA
      SIZE_IN   => size_in_vector_differentiation,
      LENGTH_IN => length_in_vector_differentiation,
      DATA_IN   => data_in_vector_differentiation,
      DATA_OUT  => data_out_vector_differentiation
    );

end architecture accelerator_trainer_architecture;
