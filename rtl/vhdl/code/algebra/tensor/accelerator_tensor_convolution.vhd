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
-- Control the tensor convolution operation through the START and READY handshake.

entity accelerator_tensor_convolution is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the tensor convolution.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the tensor convolution.
    start : in    std_logic;
    ready : out   std_logic;

    -- Transfer strobes for the operand A input.
    data_a_in_i_enable : in    std_logic;
    data_a_in_j_enable : in    std_logic;
    data_a_in_k_enable : in    std_logic;
    data_b_in_i_enable : in    std_logic;
    data_b_in_j_enable : in    std_logic;
    data_b_in_k_enable : in    std_logic;

    -- Enable transfers on the data i path.
    data_i_enable : out   std_logic;
    data_j_enable : out   std_logic;
    data_k_enable : out   std_logic;

    -- Transfer strobes for the data output.
    data_out_i_enable : out   std_logic;
    data_out_j_enable : out   std_logic;
    data_out_k_enable : out   std_logic;

    -- DATA
    -- Dimension limits for the tensor convolution.
    size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input operands for the tensor convolution.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_tensor_convolution;

-- Internal datapath and control for the tensor convolution.

architecture accelerator_tensor_convolution_architecture of accelerator_tensor_convolution is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type convolution_ctrl_fsm_t is (
    STATE_STARTER,             -- STEP 0
    STATE_INPUT_I,             -- STEP 1
    STATE_INPUT_J,             -- STEP 2
    STATE_INPUT_K,             -- STEP 3
    STATE_ENDER_I,             -- STEP 4
    STATE_ENDER_J,             -- STEP 5
    STATE_ENDER_K,             -- STEP 6
    STATE_CLEAN_I,             -- STEP 7
    STATE_CLEAN_J,             -- STEP 8
    STATE_CLEAN_K,             -- STEP 9
    STATE_SCALAR_MULTIPLIER_I, -- STEP 10
    STATE_SCALAR_MULTIPLIER_J, -- STEP 11
    STATE_SCALAR_MULTIPLIER_K, -- STEP 12
    STATE_SCALAR_ADDER_I,      -- STEP 13
    STATE_SCALAR_ADDER_J,      -- STEP 14
    STATE_SCALAR_ADDER_K       -- STEP 15
  );

  -- Buffer

  -- Indexed storage for tensor buffer.

  type tensor_buffer_t is array(CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal convolution_ctrl_fsm_int : convolution_ctrl_fsm_t;

  -- Buffer
  -- Working values for tensor a internal.
  signal tensor_a_int : tensor_buffer_t;
  signal tensor_b_int : tensor_buffer_t;

  -- Control Internal
  signal index_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_m_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_n_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_p_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Input operands for the i convolution internal.
  signal data_a_in_i_convolution_int : std_logic;
  signal data_a_in_j_convolution_int : std_logic;
  signal data_a_in_k_convolution_int : std_logic;
  signal data_b_in_i_convolution_int : std_logic;
  signal data_b_in_j_convolution_int : std_logic;
  signal data_b_in_k_convolution_int : std_logic;

  -- SCALAR ADDER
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

  -- SCALAR MULTIPLIER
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

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- DATA_OUT = DATA_A_IN · DATA_B_IN

  -- CONTROL
  -- Sequence the tensor convolution operations.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      data_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      data_i_enable <= '0';
      data_j_enable <= '0';
      data_k_enable <= '0';

      data_out_i_enable <= '0';
      data_out_j_enable <= '0';
      data_out_k_enable <= '0';

      -- Control Internal
      start_scalar_float_adder      <= '0';
      start_scalar_float_multiplier <= '0';

      operation_scalar_float_adder <= '0';

      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;
      index_k_loop <= ZERO_CONTROL;
      index_m_loop <= ZERO_CONTROL;
      index_n_loop <= ZERO_CONTROL;
      index_p_loop <= ZERO_CONTROL;

      data_a_in_i_convolution_int <= '0';
      data_a_in_j_convolution_int <= '0';
      data_a_in_k_convolution_int <= '0';
      data_b_in_i_convolution_int <= '0';
      data_b_in_j_convolution_int <= '0';
      data_b_in_k_convolution_int <= '0';

      -- Data Internal
      data_a_in_scalar_float_adder <= ZERO_DATA;
      data_b_in_scalar_float_adder <= ZERO_DATA;

      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case convolution_ctrl_fsm_int is

        when STATE_STARTER => -- STEP 0

          -- Control Outputs
          data_out_i_enable <= '0';
          data_out_j_enable <= '0';
          data_out_k_enable <= '0';

          if (start = '1') then
            if ((unsigned(size_a_i_in) = unsigned(size_b_i_in)) and (unsigned(size_a_k_in) = unsigned(size_b_j_in))) then
              -- Control Outputs
              data_i_enable <= '1';
              data_j_enable <= '1';
              data_k_enable <= '1';

              -- Control Internal
              index_i_loop <= ZERO_CONTROL;
              index_j_loop <= ZERO_CONTROL;
              index_k_loop <= ZERO_CONTROL;
              index_m_loop <= ZERO_CONTROL;
              index_n_loop <= ZERO_CONTROL;
              index_p_loop <= ZERO_CONTROL;

              -- FSM Control
              convolution_ctrl_fsm_int <= STATE_INPUT_I;
            else
              -- Control Outputs
              ready <= '1';
            end if;
          else
            -- Control Outputs
            ready <= '0';

            data_i_enable <= '0';
            data_j_enable <= '0';
            data_k_enable <= '0';
          end if;

        when STATE_INPUT_I => -- STEP 1

          if ((data_a_in_i_enable = '1') and (data_a_in_j_enable = '1') and (data_a_in_k_enable = '1')) then
            -- Data Inputs
            tensor_a_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= data_a_in;

            -- Control Internal
            data_a_in_i_convolution_int <= '1';
            data_a_in_j_convolution_int <= '1';
            data_a_in_k_convolution_int <= '1';
          end if;

          if ((data_b_in_i_enable = '1') and (data_b_in_j_enable = '1') and (data_b_in_k_enable = '1')) then
            -- Data Inputs
            tensor_b_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= data_b_in;

            -- Control Internal
            data_b_in_i_convolution_int <= '1';
            data_b_in_j_convolution_int <= '1';
            data_b_in_k_convolution_int <= '1';
          end if;

          -- Control Outputs
          data_i_enable <= '0';
          data_j_enable <= '0';
          data_k_enable <= '0';

          if (data_a_in_i_convolution_int = '1' and data_a_in_j_convolution_int = '1' and data_a_in_k_convolution_int = '1' and data_b_in_i_convolution_int = '1' and data_b_in_j_convolution_int = '1' and data_b_in_k_convolution_int = '1') then
            -- Control Internal
            data_a_in_i_convolution_int <= '0';
            data_a_in_j_convolution_int <= '0';
            data_a_in_k_convolution_int <= '0';
            data_b_in_i_convolution_int <= '0';
            data_b_in_j_convolution_int <= '0';
            data_b_in_k_convolution_int <= '0';

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_ENDER_K;
          end if;

        when STATE_INPUT_J => -- STEP 2

          if ((data_a_in_j_enable = '1') and (data_a_in_k_enable = '1')) then
            -- Data Inputs
            tensor_a_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= data_a_in;

            -- Control Internal
            data_a_in_j_convolution_int <= '1';
            data_a_in_k_convolution_int <= '1';
          end if;

          if ((data_b_in_j_enable = '1') and (data_b_in_k_enable = '1')) then
            -- Data Inputs
            tensor_b_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= data_b_in;

            -- Control Internal
            data_b_in_j_convolution_int <= '1';
            data_b_in_k_convolution_int <= '1';
          end if;

          -- Control Outputs
          data_j_enable <= '0';
          data_k_enable <= '0';

          if (data_a_in_j_convolution_int = '1' and data_a_in_k_convolution_int = '1' and data_b_in_j_convolution_int = '1' and data_b_in_k_convolution_int = '1') then
            -- Control Internal
            data_a_in_j_convolution_int <= '0';
            data_a_in_k_convolution_int <= '0';
            data_b_in_j_convolution_int <= '0';
            data_b_in_k_convolution_int <= '0';

            -- FSM Control
            if (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL)) then
              convolution_ctrl_fsm_int <= STATE_ENDER_J;
            else
              convolution_ctrl_fsm_int <= STATE_ENDER_K;
            end if;
          end if;

        when STATE_INPUT_K => -- STEP 3

          if (data_a_in_k_enable = '1') then
            -- Data Inputs
            tensor_a_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= data_a_in;

            -- Control Internal
            data_a_in_k_convolution_int <= '1';
          end if;

          if (data_b_in_k_enable = '1') then
            -- Data Inputs
            tensor_b_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= data_b_in;

            -- Control Internal
            data_b_in_k_convolution_int <= '1';
          end if;

          -- Control Outputs
          data_k_enable <= '0';

          if (data_a_in_k_convolution_int = '1' and data_b_in_k_convolution_int = '1') then
            -- Control Internal
            data_a_in_k_convolution_int <= '0';
            data_b_in_k_convolution_int <= '0';

            -- FSM Control
            if (unsigned(index_j_loop) = unsigned(size_a_j_in) - unsigned(ONE_CONTROL) and unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL)) then
              convolution_ctrl_fsm_int <= STATE_ENDER_I;
            elsif (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL)) then
              convolution_ctrl_fsm_int <= STATE_ENDER_J;
            else
              convolution_ctrl_fsm_int <= STATE_ENDER_K;
            end if;
          end if;

        when STATE_ENDER_I => -- STEP 4

          if ((unsigned(index_i_loop) = unsigned(size_a_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_a_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL))) then -- Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN_I;
          elsif ((unsigned(index_i_loop) < unsigned(size_a_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_a_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL))) then -- Control Outputs
            data_i_enable <= '1';
            data_j_enable <= '1';
            data_k_enable <= '1';

            -- Control Internal
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT_I;
          end if;

        when STATE_ENDER_J => -- STEP 5

          if ((unsigned(index_j_loop) < unsigned(size_a_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL))) then -- Control Outputs
            data_j_enable <= '1';
            data_k_enable <= '1';

            -- Control Internal
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT_J;
          end if;

        when STATE_ENDER_K => -- STEP 6

          if (unsigned(index_k_loop) < unsigned(size_b_k_in) - unsigned(ONE_CONTROL)) then -- Control Outputs
            data_k_enable <= '1';

            -- Control Internal
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT_K;
          end if;

        when STATE_CLEAN_I => -- STEP 7

          -- Data Inputs
          data_a_in_scalar_float_multiplier <= tensor_a_int(to_integer(unsigned(index_m_loop)), to_integer(unsigned(index_n_loop)), to_integer(unsigned(index_p_loop)));
          data_b_in_scalar_float_multiplier <= tensor_b_int(to_integer(unsigned(index_i_loop) - unsigned(index_m_loop)), to_integer(unsigned(index_j_loop) - unsigned(index_n_loop)), to_integer(unsigned(index_k_loop) - unsigned(index_p_loop)));

          -- Control Outputs
          data_i_enable <= '0';
          data_j_enable <= '0';
          data_k_enable <= '0';

          data_out_i_enable <= '0';
          data_out_j_enable <= '0';
          data_out_k_enable <= '0';

          -- Control Internal
          start_scalar_float_multiplier <= '1';

          -- FSM Control
          if ((unsigned(index_j_loop) = unsigned(size_a_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL))) then
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_I;
          elsif (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL)) then
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_J;
          else
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_K;
          end if;

        when STATE_CLEAN_J => -- STEP 8

          -- Data Inputs
          data_a_in_scalar_float_multiplier <= tensor_a_int(to_integer(unsigned(index_m_loop)), to_integer(unsigned(index_n_loop)), to_integer(unsigned(index_p_loop)));
          data_b_in_scalar_float_multiplier <= tensor_b_int(to_integer(unsigned(index_i_loop) - unsigned(index_m_loop)), to_integer(unsigned(index_j_loop) - unsigned(index_n_loop)), to_integer(unsigned(index_k_loop) - unsigned(index_p_loop)));

          -- Control Outputs
          data_j_enable <= '0';
          data_k_enable <= '0';

          data_out_j_enable <= '0';
          data_out_k_enable <= '0';

          -- Control Internal
          start_scalar_float_multiplier <= '1';

          -- FSM Control
          if ((unsigned(index_j_loop) = unsigned(size_a_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL))) then
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_I;
          elsif (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL)) then
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_J;
          else
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_K;
          end if;

        when STATE_CLEAN_K => -- STEP 9

          -- Data Inputs
          data_a_in_scalar_float_multiplier <= tensor_a_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
          data_b_in_scalar_float_multiplier <= tensor_b_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

          -- Control Outputs
          data_k_enable <= '0';

          data_out_k_enable <= '0';

          -- Control Internal
          start_scalar_float_multiplier <= '1';

          -- FSM Control
          if ((unsigned(index_j_loop) = unsigned(size_a_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL))) then
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_I;
          elsif (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL)) then
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_J;
          else
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_K;
          end if;

        when STATE_SCALAR_MULTIPLIER_I => -- STEP 10

          if (ready_scalar_float_multiplier = '1') then
            -- Control Internal
            start_scalar_float_adder <= '1';

            operation_scalar_float_adder <= '0';

            -- Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (unsigned(index_m_loop) = unsigned(ZERO_CONTROL)) then
              data_b_in_scalar_float_adder <= ZERO_DATA;
            else
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end if;

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_SCALAR_ADDER_I;
          else
            -- Control Internal
            start_scalar_float_multiplier <= '0';
          end if;

        when STATE_SCALAR_MULTIPLIER_J => -- STEP 11

          if (ready_scalar_float_multiplier = '1') then
            -- Control Internal
            start_scalar_float_adder <= '1';

            operation_scalar_float_adder <= '0';

            -- Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (unsigned(index_n_loop) = unsigned(ZERO_CONTROL)) then
              data_b_in_scalar_float_adder <= ZERO_DATA;
            else
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end if;

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_SCALAR_ADDER_J;
          else
            -- Control Internal
            start_scalar_float_multiplier <= '0';
          end if;

        when STATE_SCALAR_MULTIPLIER_K => -- STEP 12

          if (ready_scalar_float_multiplier = '1') then
            -- Control Internal
            start_scalar_float_adder <= '1';

            operation_scalar_float_adder <= '0';

            -- Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (unsigned(index_p_loop) = unsigned(ZERO_CONTROL)) then
              data_b_in_scalar_float_adder <= ZERO_DATA;
            else
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end if;

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_SCALAR_ADDER_K;
          else
            -- Control Internal
            start_scalar_float_multiplier <= '0';
          end if;

        when STATE_SCALAR_ADDER_I => -- STEP 13

          if (ready_scalar_float_adder = '1') then
            if ((unsigned(index_i_loop) = unsigned(size_a_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_a_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL))) then
              if (unsigned(index_m_loop) = unsigned(index_i_loop)) then
                -- Data Outputs
                data_out <= data_out_scalar_float_adder;

                -- Control Outputs
                data_out_i_enable <= '1';
                data_out_j_enable <= '1';
                data_out_k_enable <= '1';

                ready <= '1';

                -- Control Internal
                index_i_loop <= ZERO_CONTROL;
                index_j_loop <= ZERO_CONTROL;
                index_k_loop <= ZERO_CONTROL;
                index_m_loop <= ZERO_CONTROL;

                -- FSM Control
                convolution_ctrl_fsm_int <= STATE_STARTER;
              else
                -- Control Internal
                index_m_loop <= std_logic_vector(unsigned(index_m_loop) + unsigned(ONE_CONTROL));

                -- FSM Control
                convolution_ctrl_fsm_int <= STATE_CLEAN_I;
              end if;
            elsif ((unsigned(index_i_loop) < unsigned(size_a_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_a_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL))) then
              if (unsigned(index_m_loop) = unsigned(index_i_loop)) then
                -- Data Outputs
                data_out <= data_out_scalar_float_adder;

                -- Control Outputs
                data_out_i_enable <= '1';
                data_out_j_enable <= '1';
                data_out_k_enable <= '1';

                -- Control Internal
                index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
                index_j_loop <= ZERO_CONTROL;
                index_k_loop <= ZERO_CONTROL;
                index_m_loop <= ZERO_CONTROL;
              else
                -- Control Internal
                index_m_loop <= std_logic_vector(unsigned(index_m_loop) + unsigned(ONE_CONTROL));
              end if;

              -- FSM Control
              convolution_ctrl_fsm_int <= STATE_CLEAN_I;
            end if;
          else
            -- Control Internal
            start_scalar_float_adder <= '0';
          end if;

        when STATE_SCALAR_ADDER_J => -- STEP 14

          if (ready_scalar_float_adder = '1') then
            if ((unsigned(index_j_loop) < unsigned(size_a_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_b_k_in) - unsigned(ONE_CONTROL))) then
              if (unsigned(index_n_loop) = unsigned(index_j_loop)) then
                -- Data Outputs
                data_out <= data_out_scalar_float_adder;

                -- Control Outputs
                data_out_j_enable <= '1';
                data_out_k_enable <= '1';

                -- Control Internal
                index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
                index_k_loop <= ZERO_CONTROL;
                index_n_loop <= ZERO_CONTROL;
              else
                -- Control Internal
                index_n_loop <= std_logic_vector(unsigned(index_n_loop) + unsigned(ONE_CONTROL));
              end if;

              -- FSM Control
              convolution_ctrl_fsm_int <= STATE_CLEAN_J;
            end if;
          else
            -- Control Internal
            start_scalar_float_adder <= '0';
          end if;

        when STATE_SCALAR_ADDER_K => -- STEP 15

          if (ready_scalar_float_adder = '1') then
            if (unsigned(index_k_loop) < unsigned(size_b_k_in) - unsigned(ONE_CONTROL)) then
              if (unsigned(index_p_loop) = unsigned(index_k_loop)) then
                -- Data Outputs
                data_out <= data_out_scalar_float_adder;

                -- Control Outputs
                data_out_k_enable <= '1';

                -- Control Internal
                index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
                index_p_loop <= ZERO_CONTROL;
              else
                -- Control Internal
                index_p_loop <= std_logic_vector(unsigned(index_p_loop) + unsigned(ONE_CONTROL));
              end if;

              -- FSM Control
              convolution_ctrl_fsm_int <= STATE_CLEAN_K;
            end if;
          else
            -- Control Internal
            start_scalar_float_adder <= '0';
          end if;

        when others =>

          -- FSM Control
          convolution_ctrl_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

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
      data_a_in => data_a_in_scalar_float_adder,
      data_b_in => data_b_in_scalar_float_adder,

      data_out     => data_out_scalar_float_adder,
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
      data_a_in => data_a_in_scalar_float_multiplier,
      data_b_in => data_b_in_scalar_float_multiplier,

      data_out     => data_out_scalar_float_multiplier,
      OVERFLOW_OUT => overflow_out_scalar_float_multiplier
    );

end architecture accelerator_tensor_convolution_architecture;
