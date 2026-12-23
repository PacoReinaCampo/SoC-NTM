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

-- Control the matrix summation operation through the START and READY handshake.

entity accelerator_matrix_summation is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the matrix summation.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the matrix summation.
    start : in    std_logic;
    ready : out   std_logic;

    -- Enable transfers on the data input length path.
    data_in_length_enable : in    std_logic;
    data_in_i_enable      : in    std_logic;
    data_in_j_enable      : in    std_logic;

    -- Enable transfers on the data length path.
    data_length_enable : out   std_logic;
    data_i_enable      : out   std_logic;
    data_j_enable      : out   std_logic;

    -- Transfer strobes for the data output.
    data_out_i_enable : out   std_logic;
    data_out_j_enable : out   std_logic;

    -- DATA
    -- Dimension limits for the matrix summation.
    size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_matrix_summation;

-- Internal datapath and control for the matrix summation.

architecture accelerator_matrix_summation_architecture of accelerator_matrix_summation is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type summation_ctrl_fsm_t is (
    STATE_STARTER,        -- STEP 0
    STATE_INPUT_I,        -- STEP 1
    STATE_INPUT_J,        -- STEP 2
    STATE_INPUT_LENGTH,   -- STEP 3
    STATE_ENDER_I,        -- STEP 4
    STATE_ENDER_J,        -- STEP 5
    STATE_ENDER_LENGTH,   -- STEP 6
    STATE_CLEAN_I,        -- STEP 7
    STATE_CLEAN_J,        -- STEP 8
    STATE_SCALAR_ADDER_I, -- STEP 9
    STATE_SCALAR_ADDER_J  -- STEP 10
  );

  -- Buffer

  -- Indexed storage for matrix buffer.

  type matrix_buffer_t is array(CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal summation_ctrl_fsm_int : summation_ctrl_fsm_t;

  -- Buffer
  -- Local storage for matrix internal.
  signal matrix_int : matrix_buffer_t;

  -- Control Internal
  signal index_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_l_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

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

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- DATA_OUT = summation(DATA_IN)

  -- CONTROL
  -- Sequence the matrix summation operations.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      data_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      data_length_enable <= '0';
      data_i_enable      <= '0';
      data_j_enable      <= '0';

      data_out_i_enable <= '0';
      data_out_j_enable <= '0';

      -- Control Internal
      start_scalar_float_adder <= '0';

      operation_scalar_float_adder <= '0';

      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;
      index_l_loop <= ZERO_CONTROL;

      -- Data Internal
      data_a_in_scalar_float_adder <= ZERO_DATA;
      data_b_in_scalar_float_adder <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case summation_ctrl_fsm_int is

        when STATE_STARTER => -- STEP 0

          -- Control Outputs
          ready <= '0';

          data_out_i_enable <= '0';
          data_out_j_enable <= '0';

          if (start = '1') then
            -- Control Outputs
            data_length_enable <= '1';
            data_i_enable      <= '1';
            data_j_enable      <= '1';

            -- Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_l_loop <= ZERO_CONTROL;

            -- FSM Control
            summation_ctrl_fsm_int <= STATE_INPUT_I;
          else
            -- Control Outputs
            data_length_enable <= '0';
            data_i_enable      <= '0';
            data_j_enable      <= '0';
          end if;

        when STATE_INPUT_I => -- STEP 1

          if ((data_in_i_enable = '1') and (data_in_j_enable = '1') and (data_in_length_enable = '1')) then
            -- Data Inputs
            matrix_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop))) <= data_in;

            -- FSM Control
            summation_ctrl_fsm_int <= STATE_ENDER_LENGTH;
          end if;

          -- Control Outputs
          data_length_enable <= '0';
          data_i_enable      <= '0';
          data_j_enable      <= '0';

        when STATE_INPUT_J => -- STEP 2

          if ((data_in_j_enable = '1') and (data_in_length_enable = '1')) then
            -- Data Inputs
            matrix_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop))) <= data_in;

            -- FSM Control
            if (unsigned(index_l_loop) = unsigned(length_in) - unsigned(ONE_CONTROL)) then
              summation_ctrl_fsm_int <= STATE_ENDER_J;
            else
              summation_ctrl_fsm_int <= STATE_ENDER_LENGTH;
            end if;
          end if;

          -- Control Outputs
          data_length_enable <= '0';
          data_i_enable      <= '0';
          data_j_enable      <= '0';

        when STATE_INPUT_LENGTH => -- STEP 3

          if (data_in_length_enable = '1') then
            -- Data Inputs
            matrix_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop))) <= data_in;

            -- FSM Control
            if ((unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_loop) = unsigned(length_in) - unsigned(ONE_CONTROL))) then
              summation_ctrl_fsm_int <= STATE_ENDER_I;
            elsif (unsigned(index_l_loop) = unsigned(length_in) - unsigned(ONE_CONTROL)) then
              summation_ctrl_fsm_int <= STATE_ENDER_J;
            else
              summation_ctrl_fsm_int <= STATE_ENDER_LENGTH;
            end if;
          end if;

          -- Control Outputs
          data_length_enable <= '0';
          data_i_enable      <= '0';
          data_j_enable      <= '0';

        when STATE_ENDER_I => -- STEP 4

          if ((unsigned(index_i_loop) = unsigned(size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_loop) = unsigned(length_in) - unsigned(ONE_CONTROL))) then
            -- Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_l_loop <= ZERO_CONTROL;

            -- FSM Control
            summation_ctrl_fsm_int <= STATE_CLEAN_I;
          elsif ((unsigned(index_i_loop) < unsigned(size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_loop) = unsigned(length_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            data_length_enable <= '1';
            data_i_enable      <= '1';
            data_j_enable      <= '1';

            -- Control Internal
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_l_loop <= ZERO_CONTROL;

            -- FSM Control
            summation_ctrl_fsm_int <= STATE_INPUT_I;
          end if;

        when STATE_ENDER_J => -- STEP 5

          if ((unsigned(index_j_loop) < unsigned(size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_loop) = unsigned(length_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            data_length_enable <= '1';
            data_j_enable      <= '1';

            -- Control Internal
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_l_loop <= ZERO_CONTROL;

            -- FSM Control
            summation_ctrl_fsm_int <= STATE_INPUT_J;
          end if;

        when STATE_ENDER_LENGTH => -- STEP 6

          if (unsigned(index_l_loop) < unsigned(length_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            data_length_enable <= '1';

            -- Control Internal
            index_l_loop <= std_logic_vector(unsigned(index_l_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            summation_ctrl_fsm_int <= STATE_INPUT_LENGTH;
          end if;

        when STATE_CLEAN_I => -- STEP 7

          -- Data Inputs
          data_a_in_scalar_float_adder <= matrix_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

          if (unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            data_b_in_scalar_float_adder <= ZERO_DATA;
          else
            data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
          end if;

          -- Control Outputs
          data_i_enable <= '0';
          data_j_enable <= '0';

          data_out_i_enable <= '0';
          data_out_j_enable <= '0';

          -- Control Internal
          start_scalar_float_adder <= '1';

          operation_scalar_float_adder <= '0';

          -- FSM Control
          if (unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) then
            summation_ctrl_fsm_int <= STATE_SCALAR_ADDER_I;
          else
            summation_ctrl_fsm_int <= STATE_SCALAR_ADDER_J;
          end if;

        when STATE_CLEAN_J => -- STEP 8

          -- Data Inputs
          data_a_in_scalar_float_adder <= matrix_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

          if (unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            data_b_in_scalar_float_adder <= ZERO_DATA;
          else
            data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
          end if;

          -- Control Outputs
          data_j_enable <= '0';

          data_out_j_enable <= '0';

          -- Control Internal
          start_scalar_float_adder <= '1';

          operation_scalar_float_adder <= '0';

          -- FSM Control
          if (unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) then
            summation_ctrl_fsm_int <= STATE_SCALAR_ADDER_I;
          else
            summation_ctrl_fsm_int <= STATE_SCALAR_ADDER_J;
          end if;

        when STATE_SCALAR_ADDER_I => -- STEP 10

          if (ready_scalar_float_adder = '1') then
            if ((unsigned(index_i_loop) = unsigned(size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL))) then
              -- Control Outputs
              ready <= '1';

              -- Control Internal
              index_i_loop <= ZERO_CONTROL;
              index_j_loop <= ZERO_CONTROL;

              -- FSM Control
              summation_ctrl_fsm_int <= STATE_STARTER;
            elsif ((unsigned(index_i_loop) < unsigned(size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL))) then
              -- Control Internal
              index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
              index_j_loop <= ZERO_CONTROL;

              -- FSM Control
              summation_ctrl_fsm_int <= STATE_CLEAN_I;
            end if;

            -- Data Outputs
            data_out <= data_out_scalar_float_adder;

            -- Control Outputs
            data_out_i_enable <= '1';
            data_out_j_enable <= '1';
          else
            -- Control Internal
            start_scalar_float_adder <= '0';
          end if;

        when STATE_SCALAR_ADDER_J => -- STEP 11

          if (ready_scalar_float_adder = '1') then
            if ((unsigned(index_j_loop) < unsigned(size_j_in) - unsigned(ONE_CONTROL))) then
              -- Data Outputs
              data_out <= data_out_scalar_float_adder;

              -- Control Outputs
              data_out_j_enable <= '1';

              -- Control Internal
              index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));

              -- FSM Control
              summation_ctrl_fsm_int <= STATE_CLEAN_J;
            end if;
          else
            -- Control Internal
            start_scalar_float_adder <= '0';
          end if;

        when others =>

          -- FSM Control
          summation_ctrl_fsm_int <= STATE_STARTER;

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
      DATA_A_IN => data_a_in_scalar_float_adder,
      DATA_B_IN => data_b_in_scalar_float_adder,

      data_out     => data_out_scalar_float_adder,
      OVERFLOW_OUT => overflow_out_scalar_float_adder
    );

end architecture accelerator_matrix_summation_architecture;
