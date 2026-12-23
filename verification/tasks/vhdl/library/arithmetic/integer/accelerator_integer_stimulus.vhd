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
  use work.accelerator_integer_pkg.all;

-- Supply clock, reset and input transactions to the accelerator integer tests.

entity accelerator_integer_stimulus is
  generic (
    -- SYSTEM-SIZE
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4;

    X : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- x in 0 to X-1
    Y : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- y in 0 to Y-1
    N : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- j in 0 to N-1
    W : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- k in 0 to W-1
    L : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- l in 0 to L-1
    R : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE))  -- i in 0 to R-1
  );
  port (
    -- GLOBAL
    -- Clock and reset for the integer stimulus.
    clk : out   std_logic;
    rst : out   std_logic;

    ------------------------------------------------------------------------------
    -- STIMULUS SCALAR
    ------------------------------------------------------------------------------

    -- SCALAR ADDER
    -- CONTROL
    -- Interface values for scalar integer adder start.
    scalar_integer_adder_start : out   std_logic;
    scalar_integer_adder_ready : in    std_logic;

    -- Interface value for scalar integer adder operation.
    scalar_integer_adder_operation : out   std_logic;

    -- DATA
    -- Interface values for scalar integer adder data a in.
    scalar_integer_adder_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_integer_adder_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for scalar integer adder data output.
    scalar_integer_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_integer_adder_overflow_out : in    std_logic;

    -- SCALAR MULTIPLIER
    -- CONTROL
    -- Interface values for scalar integer multiplier start.
    scalar_integer_multiplier_start : out   std_logic;
    scalar_integer_multiplier_ready : in    std_logic;

    -- DATA
    -- Interface values for scalar integer multiplier data a in.
    scalar_integer_multiplier_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_integer_multiplier_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for scalar integer multiplier data output.
    scalar_integer_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_integer_multiplier_overflow_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- SCALAR DIVIDER
    -- CONTROL
    -- Interface values for scalar integer divider start.
    scalar_integer_divider_start : out   std_logic;
    scalar_integer_divider_ready : in    std_logic;

    -- DATA
    -- Interface values for scalar integer divider data a in.
    scalar_integer_divider_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_integer_divider_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for scalar integer divider data output.
    scalar_integer_divider_data_out      : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_integer_divider_remainder_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    ------------------------------------------------------------------------------
    -- STIMULUS VECTOR
    ------------------------------------------------------------------------------

    -- VECTOR ADDER
    -- CONTROL
    -- Interface values for vector integer adder start.
    vector_integer_adder_start : out   std_logic;
    vector_integer_adder_ready : in    std_logic;

    -- Interface value for vector integer adder operation.
    vector_integer_adder_operation : out   std_logic;

    -- Enable transfers on the vector integer adder data a in path.
    vector_integer_adder_data_a_in_enable : out   std_logic;
    vector_integer_adder_data_b_in_enable : out   std_logic;

    -- Enable transfers on the vector integer adder data output path.
    vector_integer_adder_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector integer adder size in.
    vector_integer_adder_size_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_integer_adder_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_integer_adder_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for vector integer adder data output.
    vector_integer_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_integer_adder_overflow_out : in    std_logic;

    -- VECTOR MULTIPLIER
    -- CONTROL
    -- Interface values for vector integer multiplier start.
    vector_integer_multiplier_start : out   std_logic;
    vector_integer_multiplier_ready : in    std_logic;

    -- Enable transfers on the vector integer multiplier data a in path.
    vector_integer_multiplier_data_a_in_enable : out   std_logic;
    vector_integer_multiplier_data_b_in_enable : out   std_logic;

    -- Enable transfers on the vector integer multiplier data output path.
    vector_integer_multiplier_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector integer multiplier size in.
    vector_integer_multiplier_size_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_integer_multiplier_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_integer_multiplier_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for vector integer multiplier data output.
    vector_integer_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_integer_multiplier_overflow_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- VECTOR DIVIDER
    -- CONTROL
    -- Interface values for vector integer divider start.
    vector_integer_divider_start : out   std_logic;
    vector_integer_divider_ready : in    std_logic;

    -- Enable transfers on the vector integer divider data a in path.
    vector_integer_divider_data_a_in_enable : out   std_logic;
    vector_integer_divider_data_b_in_enable : out   std_logic;

    -- Enable transfers on the vector integer divider data output path.
    vector_integer_divider_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector integer divider size in.
    vector_integer_divider_size_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_integer_divider_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_integer_divider_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for vector integer divider data output.
    vector_integer_divider_data_out      : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_integer_divider_remainder_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    ------------------------------------------------------------------------------
    -- STIMULUS MATRIX
    ------------------------------------------------------------------------------

    -- MATRIX ADDER
    -- CONTROL
    -- Interface values for matrix integer adder start.
    matrix_integer_adder_start : out   std_logic;
    matrix_integer_adder_ready : in    std_logic;

    -- Interface value for matrix integer adder operation.
    matrix_integer_adder_operation : out   std_logic;

    -- Enable transfers on the matrix integer adder data a input i path.
    matrix_integer_adder_data_a_in_i_enable : out   std_logic;
    matrix_integer_adder_data_a_in_j_enable : out   std_logic;
    matrix_integer_adder_data_b_in_i_enable : out   std_logic;
    matrix_integer_adder_data_b_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix integer adder data output i path.
    matrix_integer_adder_data_out_i_enable : in    std_logic;
    matrix_integer_adder_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix integer adder size i in.
    matrix_integer_adder_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_integer_adder_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_integer_adder_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_integer_adder_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for matrix integer adder data output.
    matrix_integer_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_integer_adder_overflow_out : in    std_logic;

    -- MATRIX MULTIPLIER
    -- CONTROL
    -- Interface values for matrix integer multiplier start.
    matrix_integer_multiplier_start : out   std_logic;
    matrix_integer_multiplier_ready : in    std_logic;

    -- Enable transfers on the matrix integer multiplier data a input i path.
    matrix_integer_multiplier_data_a_in_i_enable : out   std_logic;
    matrix_integer_multiplier_data_a_in_j_enable : out   std_logic;
    matrix_integer_multiplier_data_b_in_i_enable : out   std_logic;
    matrix_integer_multiplier_data_b_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix integer multiplier data output i path.
    matrix_integer_multiplier_data_out_i_enable : in    std_logic;
    matrix_integer_multiplier_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix integer multiplier size i in.
    matrix_integer_multiplier_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_integer_multiplier_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_integer_multiplier_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_integer_multiplier_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for matrix integer multiplier data output.
    matrix_integer_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_integer_multiplier_overflow_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- MATRIX DIVIDER
    -- CONTROL
    -- Interface values for matrix integer divider start.
    matrix_integer_divider_start : out   std_logic;
    matrix_integer_divider_ready : in    std_logic;

    -- Enable transfers on the matrix integer divider data a input i path.
    matrix_integer_divider_data_a_in_i_enable : out   std_logic;
    matrix_integer_divider_data_a_in_j_enable : out   std_logic;
    matrix_integer_divider_data_b_in_i_enable : out   std_logic;
    matrix_integer_divider_data_b_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix integer divider data output i path.
    matrix_integer_divider_data_out_i_enable : in    std_logic;
    matrix_integer_divider_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix integer divider size i in.
    matrix_integer_divider_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_integer_divider_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_integer_divider_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_integer_divider_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for matrix integer divider data output.
    matrix_integer_divider_data_out      : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_integer_divider_remainder_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    ------------------------------------------------------------------------------
    -- STIMULUS TENSOR
    ------------------------------------------------------------------------------

    -- TENSOR ADDER
    -- CONTROL
    -- Interface values for tensor integer adder start.
    tensor_integer_adder_start : out   std_logic;
    tensor_integer_adder_ready : in    std_logic;

    -- Interface value for tensor integer adder operation.
    tensor_integer_adder_operation : out   std_logic;

    -- Enable transfers on the tensor integer adder data a input i path.
    tensor_integer_adder_data_a_in_i_enable : out   std_logic;
    tensor_integer_adder_data_a_in_j_enable : out   std_logic;
    tensor_integer_adder_data_a_in_k_enable : out   std_logic;
    tensor_integer_adder_data_b_in_i_enable : out   std_logic;
    tensor_integer_adder_data_b_in_j_enable : out   std_logic;
    tensor_integer_adder_data_b_in_k_enable : out   std_logic;

    -- Enable transfers on the tensor integer adder data output i path.
    tensor_integer_adder_data_out_i_enable : in    std_logic;
    tensor_integer_adder_data_out_j_enable : in    std_logic;
    tensor_integer_adder_data_out_k_enable : in    std_logic;

    -- DATA
    -- Interface values for tensor integer adder size i in.
    tensor_integer_adder_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_integer_adder_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_integer_adder_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_integer_adder_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_integer_adder_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for tensor integer adder data output.
    tensor_integer_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_integer_adder_overflow_out : in    std_logic;

    -- TENSOR MULTIPLIER
    -- CONTROL
    -- Interface values for tensor integer multiplier start.
    tensor_integer_multiplier_start : out   std_logic;
    tensor_integer_multiplier_ready : in    std_logic;

    -- Enable transfers on the tensor integer multiplier data a input i path.
    tensor_integer_multiplier_data_a_in_i_enable : out   std_logic;
    tensor_integer_multiplier_data_a_in_j_enable : out   std_logic;
    tensor_integer_multiplier_data_a_in_k_enable : out   std_logic;
    tensor_integer_multiplier_data_b_in_i_enable : out   std_logic;
    tensor_integer_multiplier_data_b_in_j_enable : out   std_logic;
    tensor_integer_multiplier_data_b_in_k_enable : out   std_logic;

    -- Enable transfers on the tensor integer multiplier data output i path.
    tensor_integer_multiplier_data_out_i_enable : in    std_logic;
    tensor_integer_multiplier_data_out_j_enable : in    std_logic;
    tensor_integer_multiplier_data_out_k_enable : in    std_logic;

    -- DATA
    -- Interface values for tensor integer multiplier size i in.
    tensor_integer_multiplier_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_integer_multiplier_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_integer_multiplier_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_integer_multiplier_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_integer_multiplier_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for tensor integer multiplier data output.
    tensor_integer_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_integer_multiplier_overflow_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- TENSOR DIVIDER
    -- CONTROL
    -- Interface values for tensor integer divider start.
    tensor_integer_divider_start : out   std_logic;
    tensor_integer_divider_ready : in    std_logic;

    -- Enable transfers on the tensor integer divider data a input i path.
    tensor_integer_divider_data_a_in_i_enable : out   std_logic;
    tensor_integer_divider_data_a_in_j_enable : out   std_logic;
    tensor_integer_divider_data_a_in_k_enable : out   std_logic;
    tensor_integer_divider_data_b_in_i_enable : out   std_logic;
    tensor_integer_divider_data_b_in_j_enable : out   std_logic;
    tensor_integer_divider_data_b_in_k_enable : out   std_logic;

    -- Enable transfers on the tensor integer divider data output i path.
    tensor_integer_divider_data_out_i_enable : in    std_logic;
    tensor_integer_divider_data_out_j_enable : in    std_logic;
    tensor_integer_divider_data_out_k_enable : in    std_logic;

    -- DATA
    -- Interface values for tensor integer divider size i in.
    tensor_integer_divider_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_integer_divider_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_integer_divider_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_integer_divider_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_integer_divider_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for tensor integer divider data output.
    tensor_integer_divider_data_out      : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_integer_divider_remainder_out : in    std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_integer_stimulus;

-- Simulation logic for the integer stimulus.

architecture accelerator_integer_stimulus_architecture of accelerator_integer_stimulus is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- Clock period used by the testbench.
  constant PERIOD : time := 10 ns;

  -- Encode the waiting and working phases.
  constant WAITING : time := 50 ns;
  constant WORKING : time := 1 ms;

  -- Reference values for max positive.
  constant MAX_POSITIVE : std_logic_vector(DATA_SIZE - 1 downto 0) := "0111111111111111111111111111111111111111111111111111111111111111";
  constant MIN_NEGATIVE : std_logic_vector(DATA_SIZE - 1 downto 0) := "1000000000000000000000000000000000000000000000000000000000000000";

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- LOOP
  -- Position counters for i loop.
  signal index_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- GLOBAL
  -- Clock and reset for the integer stimulus.
  signal clk_int : std_logic;
  signal rst_int : std_logic;

  -- CONTROL
  -- Internal request to start a new operation.
  signal start_int : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- clk generation
  p_clk : process
  begin

    clk_int <= '1';
    wait for PERIOD / 2;

    clk_int <= '0';
    wait for PERIOD / 2;

  end process p_clk;

  clk <= clk_int;

  -- rst generation
  p_rst : process
  begin

    rst_int <= '0';
    wait for WAITING;

    rst_int <= '1';
    wait for WORKING;

  end process p_rst;

  rst <= rst_int;

  -- start generation
  p_start : process
  begin

    start_int <= '0';
    wait for WAITING;

    start_int <= '1';
    wait for PERIOD;

    start_int <= '0';
    wait for WORKING;

  end process p_start;

  -- SCALAR-FUNCTIONALITY
  scalar_integer_adder_start      <= start_int;
  scalar_integer_multiplier_start <= start_int;
  scalar_integer_divider_start    <= start_int;

  -- VECTOR-FUNCTIONALITY
  vector_integer_adder_start      <= start_int;
  vector_integer_multiplier_start <= start_int;
  vector_integer_divider_start    <= start_int;

  -- MATRIX-FUNCTIONALITY
  matrix_integer_adder_start      <= start_int;
  matrix_integer_multiplier_start <= start_int;
  matrix_integer_divider_start    <= start_int;

  -- TENSOR-FUNCTIONALITY
  tensor_integer_adder_start      <= start_int;
  tensor_integer_multiplier_start <= start_int;
  tensor_integer_divider_start    <= start_int;

  ------------------------------------------------------------------------------
  -- STIMULUS
  ------------------------------------------------------------------------------

  -- Run the test sequence and check its completion.
  p_main_test : process
  begin

    -------------------------------------------------------------------
    -- SCALAR-INTEGER
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_TEST                        ";
      -------------------------------------------------------------------

      -- CONTROL
      scalar_integer_adder_operation <= '0';

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE 0                      ";
        -------------------------------------------------------------------

        scalar_integer_adder_data_a_in <= MAX_POSITIVE;
        scalar_integer_adder_data_b_in <= MAX_POSITIVE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE 1                      ";
        -------------------------------------------------------------------

        scalar_integer_adder_data_a_in <= MAX_POSITIVE;
        scalar_integer_adder_data_b_in <= MIN_NEGATIVE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_2) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE 2                      ";
        -------------------------------------------------------------------

        scalar_integer_adder_data_a_in <= MIN_NEGATIVE;
        scalar_integer_adder_data_b_in <= MAX_POSITIVE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_3) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE 3                      ";
        -------------------------------------------------------------------

        scalar_integer_adder_data_a_in <= MIN_NEGATIVE;
        scalar_integer_adder_data_b_in <= MIN_NEGATIVE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_4) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE 4                      ";
        -------------------------------------------------------------------

        scalar_integer_adder_data_a_in <= INT_P_NINE;
        scalar_integer_adder_data_b_in <= INT_P_ONE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_5) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE 5                      ";
        -------------------------------------------------------------------

        scalar_integer_adder_data_a_in <= INT_P_TWO;
        scalar_integer_adder_data_b_in <= INT_N_EIGHT;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_6) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE 6                      ";
        -------------------------------------------------------------------

        scalar_integer_adder_data_a_in <= INT_N_SEVEN;
        scalar_integer_adder_data_b_in <= INT_P_THREE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_7) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE 7                      ";
        -------------------------------------------------------------------

        scalar_integer_adder_data_a_in <= INT_N_FOUR;
        scalar_integer_adder_data_b_in <= INT_N_SIX;
      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_TEST                   ";
      -------------------------------------------------------------------

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE 0                 ";
        -------------------------------------------------------------------

        scalar_integer_multiplier_data_a_in <= MAX_POSITIVE;
        scalar_integer_multiplier_data_b_in <= MAX_POSITIVE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE 1                 ";
        -------------------------------------------------------------------

        scalar_integer_multiplier_data_a_in <= MAX_POSITIVE;
        scalar_integer_multiplier_data_b_in <= MIN_NEGATIVE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_2) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE 2                 ";
        -------------------------------------------------------------------

        scalar_integer_multiplier_data_a_in <= MIN_NEGATIVE;
        scalar_integer_multiplier_data_b_in <= MAX_POSITIVE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_3) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE 3                 ";
        -------------------------------------------------------------------

        scalar_integer_multiplier_data_a_in <= MIN_NEGATIVE;
        scalar_integer_multiplier_data_b_in <= MIN_NEGATIVE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_4) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE 4                 ";
        -------------------------------------------------------------------

        scalar_integer_multiplier_data_a_in <= INT_P_NINE;
        scalar_integer_multiplier_data_b_in <= INT_P_ONE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_5) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE 5                 ";
        -------------------------------------------------------------------

        scalar_integer_multiplier_data_a_in <= INT_P_TWO;
        scalar_integer_multiplier_data_b_in <= INT_N_EIGHT;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_6) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE 6                 ";
        -------------------------------------------------------------------

        scalar_integer_multiplier_data_a_in <= INT_N_SEVEN;
        scalar_integer_multiplier_data_b_in <= INT_P_THREE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_7) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE 7                 ";
        -------------------------------------------------------------------

        scalar_integer_multiplier_data_a_in <= INT_N_FOUR;
        scalar_integer_multiplier_data_b_in <= INT_N_SIX;
      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_TEST                      ";
      -------------------------------------------------------------------

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE 0                    ";
        -------------------------------------------------------------------

        scalar_integer_divider_data_a_in <= MAX_POSITIVE;
        scalar_integer_divider_data_b_in <= MAX_POSITIVE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE 1                    ";
        -------------------------------------------------------------------

        scalar_integer_divider_data_a_in <= MAX_POSITIVE;
        scalar_integer_divider_data_b_in <= MIN_NEGATIVE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_2) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE 2                    ";
        -------------------------------------------------------------------

        scalar_integer_divider_data_a_in <= MIN_NEGATIVE;
        scalar_integer_divider_data_b_in <= MAX_POSITIVE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_3) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE 3                    ";
        -------------------------------------------------------------------

        scalar_integer_divider_data_a_in <= MIN_NEGATIVE;
        scalar_integer_divider_data_b_in <= MIN_NEGATIVE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_4) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE 4                    ";
        -------------------------------------------------------------------

        scalar_integer_divider_data_a_in <= INT_P_NINE;
        scalar_integer_divider_data_b_in <= INT_P_ONE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_5) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE 5                    ";
        -------------------------------------------------------------------

        scalar_integer_divider_data_a_in <= INT_P_TWO;
        scalar_integer_divider_data_b_in <= INT_N_EIGHT;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_6) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE 6                    ";
        -------------------------------------------------------------------

        scalar_integer_divider_data_a_in <= INT_N_SEVEN;
        scalar_integer_divider_data_b_in <= INT_P_THREE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_7) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE 7                    ";
        -------------------------------------------------------------------

        scalar_integer_divider_data_a_in <= INT_N_FOUR;
        scalar_integer_divider_data_b_in <= INT_N_SIX;
      end if;

      wait for WORKING;
    end if;

    -------------------------------------------------------------------
    -- VECTOR-INTEGER
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_TEST                        ";
      -------------------------------------------------------------------

      -- CONTROL
      vector_integer_adder_operation <= '0';

      -- DATA
      vector_integer_adder_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE 0                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_integer_adder_data_a_in <= ZERO_DATA;
        vector_integer_adder_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_INTEGER_ADDER_FIRST_RUN : loop

          if (vector_integer_adder_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_integer_adder_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integer_adder_data_a_in_enable <= '1';
            vector_integer_adder_data_b_in_enable <= '1';

            -- DATA
            vector_integer_adder_data_a_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));
            vector_integer_adder_data_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_integer_adder_data_out_enable = '1' or vector_integer_adder_start = '1') and (unsigned(index_i_loop) < unsigned(vector_integer_adder_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integer_adder_data_a_in_enable <= '1';
            vector_integer_adder_data_b_in_enable <= '1';

            -- DATA
            vector_integer_adder_data_a_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));
            vector_integer_adder_data_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_integer_adder_data_a_in_enable <= '0';
            vector_integer_adder_data_b_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_INTEGER_ADDER_FIRST_RUN when vector_integer_adder_ready = '1';

        end loop VECTOR_INTEGER_ADDER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE 1                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_integer_adder_data_a_in <= ZERO_DATA;
        vector_integer_adder_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_INTEGER_ADDER_SECOND_RUN : loop

          if (vector_integer_adder_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_integer_adder_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integer_adder_data_a_in_enable <= '1';
            vector_integer_adder_data_b_in_enable <= '1';

            -- DATA
            vector_integer_adder_data_a_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));
            vector_integer_adder_data_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_integer_adder_data_out_enable = '1' or vector_integer_adder_start = '1') and (unsigned(index_i_loop) < unsigned(vector_integer_adder_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integer_adder_data_a_in_enable <= '1';
            vector_integer_adder_data_b_in_enable <= '1';

            -- DATA
            vector_integer_adder_data_a_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));
            vector_integer_adder_data_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_integer_adder_data_a_in_enable <= '0';
            vector_integer_adder_data_b_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_INTEGER_ADDER_SECOND_RUN when vector_integer_adder_ready = '1';

        end loop VECTOR_INTEGER_ADDER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_TEST                   ";
      -------------------------------------------------------------------

      -- DATA
      vector_integer_multiplier_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE 0                 ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_integer_multiplier_data_a_in <= ZERO_DATA;
        vector_integer_multiplier_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_INTEGER_MULTIPLIER_FIRST_RUN : loop

          if (vector_integer_multiplier_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_integer_multiplier_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integer_multiplier_data_a_in_enable <= '1';
            vector_integer_multiplier_data_b_in_enable <= '1';

            -- DATA
            vector_integer_multiplier_data_a_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));
            vector_integer_multiplier_data_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_integer_multiplier_data_out_enable = '1' or vector_integer_multiplier_start = '1') and (unsigned(index_i_loop) < unsigned(vector_integer_multiplier_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integer_multiplier_data_a_in_enable <= '1';
            vector_integer_multiplier_data_b_in_enable <= '1';

            -- DATA
            vector_integer_multiplier_data_a_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));
            vector_integer_multiplier_data_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_integer_multiplier_data_a_in_enable <= '0';
            vector_integer_multiplier_data_b_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_INTEGER_MULTIPLIER_FIRST_RUN when vector_integer_multiplier_ready = '1';

        end loop VECTOR_INTEGER_MULTIPLIER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE 1                 ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_integer_multiplier_data_a_in <= ZERO_DATA;
        vector_integer_multiplier_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_INTEGER_MULTIPLIER_SECOND_RUN : loop

          if (vector_integer_multiplier_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_integer_multiplier_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integer_multiplier_data_a_in_enable <= '1';
            vector_integer_multiplier_data_b_in_enable <= '1';

            -- DATA
            vector_integer_multiplier_data_a_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));
            vector_integer_multiplier_data_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_integer_multiplier_data_out_enable = '1' or vector_integer_multiplier_start = '1') and (unsigned(index_i_loop) < unsigned(vector_integer_multiplier_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integer_multiplier_data_a_in_enable <= '1';
            vector_integer_multiplier_data_b_in_enable <= '1';

            -- DATA
            vector_integer_multiplier_data_a_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));
            vector_integer_multiplier_data_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_integer_multiplier_data_a_in_enable <= '0';
            vector_integer_multiplier_data_b_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_INTEGER_MULTIPLIER_SECOND_RUN when vector_integer_multiplier_ready = '1';

        end loop VECTOR_INTEGER_MULTIPLIER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_TEST                      ";
      -------------------------------------------------------------------

      -- DATA
      vector_integer_divider_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE 0                    ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_integer_divider_data_a_in <= ZERO_DATA;
        vector_integer_divider_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_INTEGER_DIVIDER_FIRST_RUN : loop

          if (vector_integer_divider_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_integer_divider_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integer_divider_data_a_in_enable <= '1';
            vector_integer_divider_data_b_in_enable <= '1';

            -- DATA
            vector_integer_divider_data_a_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));
            vector_integer_divider_data_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_integer_divider_data_out_enable = '1' or vector_integer_divider_start = '1') and (unsigned(index_i_loop) < unsigned(vector_integer_divider_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integer_divider_data_a_in_enable <= '1';
            vector_integer_divider_data_b_in_enable <= '1';

            -- DATA
            vector_integer_divider_data_a_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));
            vector_integer_divider_data_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_integer_divider_data_a_in_enable <= '0';
            vector_integer_divider_data_b_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_INTEGER_DIVIDER_FIRST_RUN when vector_integer_divider_ready = '1';

        end loop VECTOR_INTEGER_DIVIDER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE 1                    ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_integer_divider_data_a_in <= ZERO_DATA;
        vector_integer_divider_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_INTEGER_DIVIDER_SECOND_RUN : loop

          if (vector_integer_divider_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_integer_divider_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integer_divider_data_a_in_enable <= '1';
            vector_integer_divider_data_b_in_enable <= '1';

            -- DATA
            vector_integer_divider_data_a_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));
            vector_integer_divider_data_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_integer_divider_data_out_enable = '1' or vector_integer_divider_start = '1') and (unsigned(index_i_loop) < unsigned(vector_integer_divider_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integer_divider_data_a_in_enable <= '1';
            vector_integer_divider_data_b_in_enable <= '1';

            -- DATA
            vector_integer_divider_data_a_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));
            vector_integer_divider_data_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_integer_divider_data_a_in_enable <= '0';
            vector_integer_divider_data_b_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_INTEGER_DIVIDER_SECOND_RUN when vector_integer_divider_ready = '1';

        end loop VECTOR_INTEGER_DIVIDER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -------------------------------------------------------------------
    -- MATRIX-INTEGER
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_TEST                        ";
      -------------------------------------------------------------------

      -- CONTROL
      matrix_integer_adder_operation <= '0';

      -- DATA
      matrix_integer_adder_size_i_in <= FOUR_CONTROL;
      matrix_integer_adder_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE 0                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_integer_adder_data_a_in <= ZERO_DATA;
        matrix_integer_adder_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_INTEGER_ADDER_FIRST_RUN : loop

          if (matrix_integer_adder_data_out_i_enable = '1' and matrix_integer_adder_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_adder_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_adder_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_adder_data_a_in_i_enable <= '1';
            matrix_integer_adder_data_a_in_j_enable <= '1';
            matrix_integer_adder_data_b_in_i_enable <= '1';
            matrix_integer_adder_data_b_in_j_enable <= '1';
          elsif (matrix_integer_adder_data_out_i_enable = '1' and matrix_integer_adder_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_adder_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_adder_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_adder_data_a_in_i_enable <= '1';
            matrix_integer_adder_data_a_in_j_enable <= '1';
            matrix_integer_adder_data_b_in_i_enable <= '1';
            matrix_integer_adder_data_b_in_j_enable <= '1';
          elsif (matrix_integer_adder_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_adder_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_adder_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_adder_data_a_in_j_enable <= '1';
            matrix_integer_adder_data_b_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_integer_adder_data_a_in_i_enable <= '0';
            matrix_integer_adder_data_a_in_j_enable <= '0';
            matrix_integer_adder_data_b_in_i_enable <= '0';
            matrix_integer_adder_data_b_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_integer_adder_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_integer_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integer_adder_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_integer_adder_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_integer_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integer_adder_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_integer_adder_data_out_j_enable = '1' or matrix_integer_adder_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_integer_adder_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_INTEGER_ADDER_FIRST_RUN when matrix_integer_adder_ready = '1';

        end loop MATRIX_INTEGER_ADDER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE 1                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_integer_adder_data_a_in <= ZERO_DATA;
        matrix_integer_adder_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_INTEGER_ADDER_SECOND_RUN : loop

          if (matrix_integer_adder_data_out_i_enable = '1' and matrix_integer_adder_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_adder_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_adder_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_adder_data_a_in_i_enable <= '1';
            matrix_integer_adder_data_a_in_j_enable <= '1';
            matrix_integer_adder_data_b_in_i_enable <= '1';
            matrix_integer_adder_data_b_in_j_enable <= '1';
          elsif (matrix_integer_adder_data_out_i_enable = '1' and matrix_integer_adder_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_adder_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_adder_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_adder_data_a_in_i_enable <= '1';
            matrix_integer_adder_data_a_in_j_enable <= '1';
            matrix_integer_adder_data_b_in_i_enable <= '1';
            matrix_integer_adder_data_b_in_j_enable <= '1';
          elsif (matrix_integer_adder_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_adder_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_adder_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_adder_data_a_in_j_enable <= '1';
            matrix_integer_adder_data_b_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_integer_adder_data_a_in_i_enable <= '0';
            matrix_integer_adder_data_a_in_j_enable <= '0';
            matrix_integer_adder_data_b_in_i_enable <= '0';
            matrix_integer_adder_data_b_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_integer_adder_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_integer_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integer_adder_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_integer_adder_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_integer_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integer_adder_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_integer_adder_data_out_j_enable = '1' or matrix_integer_adder_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_integer_adder_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_INTEGER_ADDER_SECOND_RUN when matrix_integer_adder_ready = '1';

        end loop MATRIX_INTEGER_ADDER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_TEST                   ";
      -------------------------------------------------------------------

      -- DATA
      matrix_integer_multiplier_size_i_in <= FOUR_CONTROL;
      matrix_integer_multiplier_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE 0                 ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_integer_multiplier_data_a_in <= ZERO_DATA;
        matrix_integer_multiplier_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_INTEGER_MULTIPLIER_FIRST_RUN : loop

          if (matrix_integer_multiplier_data_out_i_enable = '1' and matrix_integer_multiplier_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_multiplier_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_multiplier_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_multiplier_data_a_in_i_enable <= '1';
            matrix_integer_multiplier_data_a_in_j_enable <= '1';
            matrix_integer_multiplier_data_b_in_i_enable <= '1';
            matrix_integer_multiplier_data_b_in_j_enable <= '1';
          elsif (matrix_integer_multiplier_data_out_i_enable = '1' and matrix_integer_multiplier_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_multiplier_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_multiplier_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_multiplier_data_a_in_i_enable <= '1';
            matrix_integer_multiplier_data_a_in_j_enable <= '1';
            matrix_integer_multiplier_data_b_in_i_enable <= '1';
            matrix_integer_multiplier_data_b_in_j_enable <= '1';
          elsif (matrix_integer_multiplier_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_multiplier_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_multiplier_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_multiplier_data_a_in_j_enable <= '1';
            matrix_integer_multiplier_data_b_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_integer_multiplier_data_a_in_i_enable <= '0';
            matrix_integer_multiplier_data_a_in_j_enable <= '0';
            matrix_integer_multiplier_data_b_in_i_enable <= '0';
            matrix_integer_multiplier_data_b_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_integer_multiplier_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_integer_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integer_multiplier_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_integer_multiplier_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_integer_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integer_multiplier_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_integer_multiplier_data_out_j_enable = '1' or matrix_integer_multiplier_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_integer_multiplier_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_INTEGER_MULTIPLIER_FIRST_RUN when matrix_integer_multiplier_ready = '1';

        end loop MATRIX_INTEGER_MULTIPLIER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE 1                 ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_integer_multiplier_data_a_in <= ZERO_DATA;
        matrix_integer_multiplier_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_INTEGER_MULTIPLIER_SECOND_RUN : loop

          if (matrix_integer_multiplier_data_out_i_enable = '1' and matrix_integer_multiplier_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_multiplier_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_multiplier_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_multiplier_data_a_in_i_enable <= '1';
            matrix_integer_multiplier_data_a_in_j_enable <= '1';
            matrix_integer_multiplier_data_b_in_i_enable <= '1';
            matrix_integer_multiplier_data_b_in_j_enable <= '1';
          elsif (matrix_integer_multiplier_data_out_i_enable = '1' and matrix_integer_multiplier_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_multiplier_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_multiplier_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_multiplier_data_a_in_i_enable <= '1';
            matrix_integer_multiplier_data_a_in_j_enable <= '1';
            matrix_integer_multiplier_data_b_in_i_enable <= '1';
            matrix_integer_multiplier_data_b_in_j_enable <= '1';
          elsif (matrix_integer_multiplier_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_multiplier_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_multiplier_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_multiplier_data_a_in_j_enable <= '1';
            matrix_integer_multiplier_data_b_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_integer_multiplier_data_a_in_i_enable <= '0';
            matrix_integer_multiplier_data_a_in_j_enable <= '0';
            matrix_integer_multiplier_data_b_in_i_enable <= '0';
            matrix_integer_multiplier_data_b_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_integer_multiplier_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_integer_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integer_multiplier_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_integer_multiplier_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_integer_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integer_multiplier_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_integer_multiplier_data_out_j_enable = '1' or matrix_integer_multiplier_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_integer_multiplier_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_INTEGER_MULTIPLIER_SECOND_RUN when matrix_integer_multiplier_ready = '1';

        end loop MATRIX_INTEGER_MULTIPLIER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_TEST                      ";
      -------------------------------------------------------------------

      -- DATA
      matrix_integer_divider_size_i_in <= FOUR_CONTROL;
      matrix_integer_divider_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE 0                    ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_integer_divider_data_a_in <= ZERO_DATA;
        matrix_integer_divider_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_INTEGER_DIVIDER_FIRST_RUN : loop

          if (matrix_integer_divider_data_out_i_enable = '1' and matrix_integer_divider_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_divider_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_divider_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_divider_data_a_in_i_enable <= '1';
            matrix_integer_divider_data_a_in_j_enable <= '1';
            matrix_integer_divider_data_b_in_i_enable <= '1';
            matrix_integer_divider_data_b_in_j_enable <= '1';
          elsif (matrix_integer_divider_data_out_i_enable = '1' and matrix_integer_divider_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_divider_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_divider_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_divider_data_a_in_i_enable <= '1';
            matrix_integer_divider_data_a_in_j_enable <= '1';
            matrix_integer_divider_data_b_in_i_enable <= '1';
            matrix_integer_divider_data_b_in_j_enable <= '1';
          elsif (matrix_integer_divider_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_divider_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_divider_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_divider_data_a_in_j_enable <= '1';
            matrix_integer_divider_data_b_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_integer_divider_data_a_in_i_enable <= '0';
            matrix_integer_divider_data_a_in_j_enable <= '0';
            matrix_integer_divider_data_b_in_i_enable <= '0';
            matrix_integer_divider_data_b_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_integer_divider_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_integer_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integer_divider_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_integer_divider_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_integer_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integer_divider_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_integer_divider_data_out_j_enable = '1' or matrix_integer_divider_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_integer_divider_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_INTEGER_DIVIDER_FIRST_RUN when matrix_integer_divider_ready = '1';

        end loop MATRIX_INTEGER_DIVIDER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE 1                    ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_integer_divider_data_a_in <= ZERO_DATA;
        matrix_integer_divider_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_INTEGER_DIVIDER_SECOND_RUN : loop

          if (matrix_integer_divider_data_out_i_enable = '1' and matrix_integer_divider_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_divider_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_divider_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_divider_data_a_in_i_enable <= '1';
            matrix_integer_divider_data_a_in_j_enable <= '1';
            matrix_integer_divider_data_b_in_i_enable <= '1';
            matrix_integer_divider_data_b_in_j_enable <= '1';
          elsif (matrix_integer_divider_data_out_i_enable = '1' and matrix_integer_divider_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_divider_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_divider_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_divider_data_a_in_i_enable <= '1';
            matrix_integer_divider_data_a_in_j_enable <= '1';
            matrix_integer_divider_data_b_in_i_enable <= '1';
            matrix_integer_divider_data_b_in_j_enable <= '1';
          elsif (matrix_integer_divider_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integer_divider_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_integer_divider_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integer_divider_data_a_in_j_enable <= '1';
            matrix_integer_divider_data_b_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_integer_divider_data_a_in_i_enable <= '0';
            matrix_integer_divider_data_a_in_j_enable <= '0';
            matrix_integer_divider_data_b_in_i_enable <= '0';
            matrix_integer_divider_data_b_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_integer_divider_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_integer_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integer_divider_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_integer_divider_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_integer_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integer_divider_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_integer_divider_data_out_j_enable = '1' or matrix_integer_divider_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_integer_divider_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_INTEGER_DIVIDER_SECOND_RUN when matrix_integer_divider_ready = '1';

        end loop MATRIX_INTEGER_DIVIDER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -------------------------------------------------------------------
    -- TENSOR-INTEGER
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_TENSOR_INTEGER_ADDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_TENSOR_INTEGER_ADDER_TEST                        ";
      -------------------------------------------------------------------

      -- CONTROL
      tensor_integer_adder_operation <= '0';

      -- DATA
      tensor_integer_adder_size_i_in <= FOUR_CONTROL;
      tensor_integer_adder_size_j_in <= FOUR_CONTROL;
      tensor_integer_adder_size_k_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_TENSOR_INTEGER_ADDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_INTEGER_ADDER_CASE 0                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_integer_adder_data_a_in <= ZERO_DATA;
        tensor_integer_adder_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_INTEGER_ADDER_FIRST_RUN : loop

          if (tensor_integer_adder_data_out_i_enable = '1' and tensor_integer_adder_data_out_j_enable = '1' and tensor_integer_adder_data_out_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_adder_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_adder_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_adder_data_a_in_i_enable <= '1';
            tensor_integer_adder_data_a_in_j_enable <= '1';
            tensor_integer_adder_data_a_in_k_enable <= '1';
            tensor_integer_adder_data_b_in_i_enable <= '1';
            tensor_integer_adder_data_b_in_j_enable <= '1';
            tensor_integer_adder_data_b_in_k_enable <= '1';
          elsif (tensor_integer_adder_data_out_i_enable = '1' and tensor_integer_adder_data_out_j_enable = '1' and tensor_integer_adder_data_out_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_adder_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_adder_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_adder_data_a_in_i_enable <= '1';
            tensor_integer_adder_data_a_in_j_enable <= '1';
            tensor_integer_adder_data_a_in_k_enable <= '1';
            tensor_integer_adder_data_b_in_i_enable <= '1';
            tensor_integer_adder_data_b_in_j_enable <= '1';
            tensor_integer_adder_data_b_in_k_enable <= '1';
          elsif (tensor_integer_adder_data_out_j_enable = '1' and tensor_integer_adder_data_out_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_adder_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_adder_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_adder_data_a_in_j_enable <= '1';
            tensor_integer_adder_data_a_in_k_enable <= '1';
            tensor_integer_adder_data_b_in_j_enable <= '1';
            tensor_integer_adder_data_b_in_k_enable <= '1';
          elsif (tensor_integer_adder_data_out_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_adder_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_adder_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_adder_data_a_in_k_enable <= '1';
            tensor_integer_adder_data_b_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_integer_adder_data_a_in_i_enable <= '0';
            tensor_integer_adder_data_a_in_j_enable <= '0';
            tensor_integer_adder_data_a_in_k_enable <= '0';
            tensor_integer_adder_data_b_in_i_enable <= '0';
            tensor_integer_adder_data_b_in_j_enable <= '0';
            tensor_integer_adder_data_b_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_integer_adder_data_out_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_integer_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integer_adder_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integer_adder_data_out_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_integer_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integer_adder_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integer_adder_data_out_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_integer_adder_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_integer_adder_data_out_k_enable = '1' or tensor_integer_adder_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_integer_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_INTEGER_ADDER_FIRST_RUN when tensor_integer_adder_ready = '1';

        end loop TENSOR_INTEGER_ADDER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_TENSOR_INTEGER_ADDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_INTEGER_ADDER_CASE 1                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_integer_adder_data_a_in <= ZERO_DATA;
        tensor_integer_adder_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_INTEGER_ADDER_SECOND_RUN : loop

          if (tensor_integer_adder_data_out_i_enable = '1' and tensor_integer_adder_data_out_j_enable = '1' and tensor_integer_adder_data_out_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_adder_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_adder_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_adder_data_a_in_i_enable <= '1';
            tensor_integer_adder_data_a_in_j_enable <= '1';
            tensor_integer_adder_data_a_in_k_enable <= '1';
            tensor_integer_adder_data_b_in_i_enable <= '1';
            tensor_integer_adder_data_b_in_j_enable <= '1';
            tensor_integer_adder_data_b_in_k_enable <= '1';
          elsif (tensor_integer_adder_data_out_i_enable = '1' and tensor_integer_adder_data_out_j_enable = '1' and tensor_integer_adder_data_out_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_adder_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_adder_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_adder_data_a_in_i_enable <= '1';
            tensor_integer_adder_data_a_in_j_enable <= '1';
            tensor_integer_adder_data_a_in_k_enable <= '1';
            tensor_integer_adder_data_b_in_i_enable <= '1';
            tensor_integer_adder_data_b_in_j_enable <= '1';
            tensor_integer_adder_data_b_in_k_enable <= '1';
          elsif (tensor_integer_adder_data_out_j_enable = '1' and tensor_integer_adder_data_out_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_adder_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_adder_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_adder_data_a_in_j_enable <= '1';
            tensor_integer_adder_data_a_in_k_enable <= '1';
            tensor_integer_adder_data_b_in_j_enable <= '1';
            tensor_integer_adder_data_b_in_k_enable <= '1';
          elsif (tensor_integer_adder_data_out_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_adder_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_adder_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_adder_data_a_in_k_enable <= '1';
            tensor_integer_adder_data_b_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_integer_adder_data_a_in_i_enable <= '0';
            tensor_integer_adder_data_a_in_j_enable <= '0';
            tensor_integer_adder_data_a_in_k_enable <= '0';
            tensor_integer_adder_data_b_in_i_enable <= '0';
            tensor_integer_adder_data_b_in_j_enable <= '0';
            tensor_integer_adder_data_b_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_integer_adder_data_out_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_integer_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integer_adder_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integer_adder_data_out_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_integer_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integer_adder_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integer_adder_data_out_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_integer_adder_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_integer_adder_data_out_k_enable = '1' or tensor_integer_adder_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_integer_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_INTEGER_ADDER_SECOND_RUN when tensor_integer_adder_ready = '1';

        end loop TENSOR_INTEGER_ADDER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_TENSOR_INTEGER_MULTIPLIER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_TENSOR_INTEGER_MULTIPLIER_TEST                   ";
      -------------------------------------------------------------------

      -- DATA
      tensor_integer_multiplier_size_i_in <= FOUR_CONTROL;
      tensor_integer_multiplier_size_j_in <= FOUR_CONTROL;
      tensor_integer_multiplier_size_k_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_TENSOR_INTEGER_MULTIPLIER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_INTEGER_MULTIPLIER_CASE 0                 ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_integer_multiplier_data_a_in <= ZERO_DATA;
        tensor_integer_multiplier_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_INTEGER_MULTIPLIER_FIRST_RUN : loop

          if (tensor_integer_multiplier_data_out_i_enable = '1' and tensor_integer_multiplier_data_out_j_enable = '1' and tensor_integer_multiplier_data_out_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_multiplier_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_multiplier_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_multiplier_data_a_in_i_enable <= '1';
            tensor_integer_multiplier_data_a_in_j_enable <= '1';
            tensor_integer_multiplier_data_a_in_k_enable <= '1';
            tensor_integer_multiplier_data_b_in_i_enable <= '1';
            tensor_integer_multiplier_data_b_in_j_enable <= '1';
            tensor_integer_multiplier_data_b_in_k_enable <= '1';
          elsif (tensor_integer_multiplier_data_out_i_enable = '1' and tensor_integer_multiplier_data_out_j_enable = '1' and tensor_integer_multiplier_data_out_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_multiplier_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_multiplier_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_multiplier_data_a_in_i_enable <= '1';
            tensor_integer_multiplier_data_a_in_j_enable <= '1';
            tensor_integer_multiplier_data_a_in_k_enable <= '1';
            tensor_integer_multiplier_data_b_in_i_enable <= '1';
            tensor_integer_multiplier_data_b_in_j_enable <= '1';
            tensor_integer_multiplier_data_b_in_k_enable <= '1';
          elsif (tensor_integer_multiplier_data_out_j_enable = '1' and tensor_integer_multiplier_data_out_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_multiplier_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_multiplier_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_multiplier_data_a_in_j_enable <= '1';
            tensor_integer_multiplier_data_a_in_k_enable <= '1';
            tensor_integer_multiplier_data_b_in_j_enable <= '1';
            tensor_integer_multiplier_data_b_in_k_enable <= '1';
          elsif (tensor_integer_multiplier_data_out_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_multiplier_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_multiplier_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_multiplier_data_a_in_k_enable <= '1';
            tensor_integer_multiplier_data_b_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_integer_multiplier_data_a_in_i_enable <= '0';
            tensor_integer_multiplier_data_a_in_j_enable <= '0';
            tensor_integer_multiplier_data_a_in_k_enable <= '0';
            tensor_integer_multiplier_data_b_in_i_enable <= '0';
            tensor_integer_multiplier_data_b_in_j_enable <= '0';
            tensor_integer_multiplier_data_b_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_integer_multiplier_data_out_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_integer_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integer_multiplier_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integer_multiplier_data_out_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_integer_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integer_multiplier_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integer_multiplier_data_out_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_integer_multiplier_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_integer_multiplier_data_out_k_enable = '1' or tensor_integer_multiplier_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_integer_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_INTEGER_MULTIPLIER_FIRST_RUN when tensor_integer_multiplier_ready = '1';

        end loop TENSOR_INTEGER_MULTIPLIER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_TENSOR_INTEGER_MULTIPLIER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_INTEGER_MULTIPLIER_CASE 1                 ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_integer_multiplier_data_a_in <= ZERO_DATA;
        tensor_integer_multiplier_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_INTEGER_MULTIPLIER_SECOND_RUN : loop

          if (tensor_integer_multiplier_data_out_i_enable = '1' and tensor_integer_multiplier_data_out_j_enable = '1' and tensor_integer_multiplier_data_out_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_multiplier_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_multiplier_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_multiplier_data_a_in_i_enable <= '1';
            tensor_integer_multiplier_data_a_in_j_enable <= '1';
            tensor_integer_multiplier_data_a_in_k_enable <= '1';
            tensor_integer_multiplier_data_b_in_i_enable <= '1';
            tensor_integer_multiplier_data_b_in_j_enable <= '1';
            tensor_integer_multiplier_data_b_in_k_enable <= '1';
          elsif (tensor_integer_multiplier_data_out_i_enable = '1' and tensor_integer_multiplier_data_out_j_enable = '1' and tensor_integer_multiplier_data_out_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_multiplier_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_multiplier_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_multiplier_data_a_in_i_enable <= '1';
            tensor_integer_multiplier_data_a_in_j_enable <= '1';
            tensor_integer_multiplier_data_a_in_k_enable <= '1';
            tensor_integer_multiplier_data_b_in_i_enable <= '1';
            tensor_integer_multiplier_data_b_in_j_enable <= '1';
            tensor_integer_multiplier_data_b_in_k_enable <= '1';
          elsif (tensor_integer_multiplier_data_out_j_enable = '1' and tensor_integer_multiplier_data_out_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_multiplier_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_multiplier_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_multiplier_data_a_in_j_enable <= '1';
            tensor_integer_multiplier_data_a_in_k_enable <= '1';
            tensor_integer_multiplier_data_b_in_j_enable <= '1';
            tensor_integer_multiplier_data_b_in_k_enable <= '1';
          elsif (tensor_integer_multiplier_data_out_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_multiplier_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_multiplier_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_multiplier_data_a_in_k_enable <= '1';
            tensor_integer_multiplier_data_b_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_integer_multiplier_data_a_in_i_enable <= '0';
            tensor_integer_multiplier_data_a_in_j_enable <= '0';
            tensor_integer_multiplier_data_a_in_k_enable <= '0';
            tensor_integer_multiplier_data_b_in_i_enable <= '0';
            tensor_integer_multiplier_data_b_in_j_enable <= '0';
            tensor_integer_multiplier_data_b_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_integer_multiplier_data_out_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_integer_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integer_multiplier_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integer_multiplier_data_out_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_integer_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integer_multiplier_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integer_multiplier_data_out_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_integer_multiplier_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_integer_multiplier_data_out_k_enable = '1' or tensor_integer_multiplier_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_integer_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_INTEGER_MULTIPLIER_SECOND_RUN when tensor_integer_multiplier_ready = '1';

        end loop TENSOR_INTEGER_MULTIPLIER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_TENSOR_INTEGER_DIVIDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_TENSOR_INTEGER_DIVIDER_TEST                      ";
      -------------------------------------------------------------------

      -- DATA
      tensor_integer_divider_size_i_in <= FOUR_CONTROL;
      tensor_integer_divider_size_j_in <= FOUR_CONTROL;
      tensor_integer_divider_size_k_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_TENSOR_INTEGER_DIVIDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_INTEGER_DIVIDER_CASE 0                    ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_integer_divider_data_a_in <= ZERO_DATA;
        tensor_integer_divider_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_INTEGER_DIVIDER_FIRST_RUN : loop

          if (tensor_integer_divider_data_out_i_enable = '1' and tensor_integer_divider_data_out_j_enable = '1' and tensor_integer_divider_data_out_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_divider_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_divider_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_divider_data_a_in_i_enable <= '1';
            tensor_integer_divider_data_a_in_j_enable <= '1';
            tensor_integer_divider_data_a_in_k_enable <= '1';
            tensor_integer_divider_data_b_in_i_enable <= '1';
            tensor_integer_divider_data_b_in_j_enable <= '1';
            tensor_integer_divider_data_b_in_k_enable <= '1';
          elsif (tensor_integer_divider_data_out_i_enable = '1' and tensor_integer_divider_data_out_j_enable = '1' and tensor_integer_divider_data_out_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_divider_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_divider_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_divider_data_a_in_i_enable <= '1';
            tensor_integer_divider_data_a_in_j_enable <= '1';
            tensor_integer_divider_data_a_in_k_enable <= '1';
            tensor_integer_divider_data_b_in_i_enable <= '1';
            tensor_integer_divider_data_b_in_j_enable <= '1';
            tensor_integer_divider_data_b_in_k_enable <= '1';
          elsif (tensor_integer_divider_data_out_j_enable = '1' and tensor_integer_divider_data_out_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_divider_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_divider_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_divider_data_a_in_j_enable <= '1';
            tensor_integer_divider_data_a_in_k_enable <= '1';
            tensor_integer_divider_data_b_in_j_enable <= '1';
            tensor_integer_divider_data_b_in_k_enable <= '1';
          elsif (tensor_integer_divider_data_out_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_divider_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_divider_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_divider_data_a_in_k_enable <= '1';
            tensor_integer_divider_data_b_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_integer_divider_data_a_in_i_enable <= '0';
            tensor_integer_divider_data_a_in_j_enable <= '0';
            tensor_integer_divider_data_a_in_k_enable <= '0';
            tensor_integer_divider_data_b_in_i_enable <= '0';
            tensor_integer_divider_data_b_in_j_enable <= '0';
            tensor_integer_divider_data_b_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_integer_divider_data_out_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_integer_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integer_divider_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integer_divider_data_out_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_integer_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integer_divider_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integer_divider_data_out_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_integer_divider_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_integer_divider_data_out_k_enable = '1' or tensor_integer_divider_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_integer_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_INTEGER_DIVIDER_FIRST_RUN when tensor_integer_divider_ready = '1';

        end loop TENSOR_INTEGER_DIVIDER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_TENSOR_INTEGER_DIVIDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_INTEGER_DIVIDER_CASE 1                    ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_integer_divider_data_a_in <= ZERO_DATA;
        tensor_integer_divider_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_INTEGER_DIVIDER_SECOND_RUN : loop

          if (tensor_integer_divider_data_out_i_enable = '1' and tensor_integer_divider_data_out_j_enable = '1' and tensor_integer_divider_data_out_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_divider_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_divider_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_divider_data_a_in_i_enable <= '1';
            tensor_integer_divider_data_a_in_j_enable <= '1';
            tensor_integer_divider_data_a_in_k_enable <= '1';
            tensor_integer_divider_data_b_in_i_enable <= '1';
            tensor_integer_divider_data_b_in_j_enable <= '1';
            tensor_integer_divider_data_b_in_k_enable <= '1';
          elsif (tensor_integer_divider_data_out_i_enable = '1' and tensor_integer_divider_data_out_j_enable = '1' and tensor_integer_divider_data_out_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_divider_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_divider_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_divider_data_a_in_i_enable <= '1';
            tensor_integer_divider_data_a_in_j_enable <= '1';
            tensor_integer_divider_data_a_in_k_enable <= '1';
            tensor_integer_divider_data_b_in_i_enable <= '1';
            tensor_integer_divider_data_b_in_j_enable <= '1';
            tensor_integer_divider_data_b_in_k_enable <= '1';
          elsif (tensor_integer_divider_data_out_j_enable = '1' and tensor_integer_divider_data_out_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_divider_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_divider_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_divider_data_a_in_j_enable <= '1';
            tensor_integer_divider_data_a_in_k_enable <= '1';
            tensor_integer_divider_data_b_in_j_enable <= '1';
            tensor_integer_divider_data_b_in_k_enable <= '1';
          elsif (tensor_integer_divider_data_out_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integer_divider_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_integer_divider_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integer_divider_data_a_in_k_enable <= '1';
            tensor_integer_divider_data_b_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_integer_divider_data_a_in_i_enable <= '0';
            tensor_integer_divider_data_a_in_j_enable <= '0';
            tensor_integer_divider_data_a_in_k_enable <= '0';
            tensor_integer_divider_data_b_in_i_enable <= '0';
            tensor_integer_divider_data_b_in_j_enable <= '0';
            tensor_integer_divider_data_b_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_integer_divider_data_out_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_integer_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integer_divider_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integer_divider_data_out_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_integer_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integer_divider_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integer_divider_data_out_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_integer_divider_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integer_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_integer_divider_data_out_k_enable = '1' or tensor_integer_divider_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_integer_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_INTEGER_DIVIDER_SECOND_RUN when tensor_integer_divider_ready = '1';

        end loop TENSOR_INTEGER_DIVIDER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -- Signal completion of the test sequence.
    a_end_of_test : assert false
      report "END OF TEST"
      severity failure;

  end process p_main_test;

end architecture accelerator_integer_stimulus_architecture;
