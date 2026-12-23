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
  use work.accelerator_float_pkg.all;

-- Supply clock, reset and input transactions to the accelerator float tests.

entity accelerator_float_stimulus is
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
    -- Clock and reset for the float stimulus.
    clk : out   std_logic;
    rst : out   std_logic;

    ------------------------------------------------------------------------------
    -- STIMULUS SCALAR FLOAT
    ------------------------------------------------------------------------------

    -- SCALAR FLOAT ADDER
    -- CONTROL
    -- Interface values for scalar float adder start.
    scalar_float_adder_start : out   std_logic;
    scalar_float_adder_ready : in    std_logic;

    -- Interface value for scalar float adder operation.
    scalar_float_adder_operation : out   std_logic;

    -- DATA
    -- Interface values for scalar float adder data a in.
    scalar_float_adder_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_float_adder_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_float_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_float_adder_overflow_out : in    std_logic;

    -- SCALAR FLOAT MULTIPLIER
    -- CONTROL
    -- Interface values for scalar float multiplier start.
    scalar_float_multiplier_start : out   std_logic;
    scalar_float_multiplier_ready : in    std_logic;

    -- DATA
    -- Interface values for scalar float multiplier data a in.
    scalar_float_multiplier_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_float_multiplier_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_float_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_float_multiplier_overflow_out : in    std_logic;

    -- SCALAR FLOAT DIVIDER
    -- CONTROL
    -- Interface values for scalar float divider start.
    scalar_float_divider_start : out   std_logic;
    scalar_float_divider_ready : in    std_logic;

    -- DATA
    -- Interface values for scalar float divider data a in.
    scalar_float_divider_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_float_divider_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_float_divider_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_float_divider_overflow_out : in    std_logic;

    ------------------------------------------------------------------------------
    -- STIMULUS VECTOR FLOAT
    ------------------------------------------------------------------------------

    -- VECTOR FLOAT ADDER
    -- CONTROL
    -- Interface values for vector float adder start.
    vector_float_adder_start : out   std_logic;
    vector_float_adder_ready : in    std_logic;

    -- Interface value for vector float adder operation.
    vector_float_adder_operation : out   std_logic;

    -- Enable transfers on the vector float adder data a in path.
    vector_float_adder_data_a_in_enable : out   std_logic;
    vector_float_adder_data_b_in_enable : out   std_logic;

    -- Enable transfers on the vector float adder data output path.
    vector_float_adder_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector float adder size in.
    vector_float_adder_size_in      : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_float_adder_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_float_adder_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_float_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_float_adder_overflow_out : in    std_logic;

    -- VECTOR FLOAT MULTIPLIER
    -- CONTROL
    -- Interface values for vector float multiplier start.
    vector_float_multiplier_start : out   std_logic;
    vector_float_multiplier_ready : in    std_logic;

    -- Enable transfers on the vector float multiplier data a in path.
    vector_float_multiplier_data_a_in_enable : out   std_logic;
    vector_float_multiplier_data_b_in_enable : out   std_logic;

    -- Enable transfers on the vector float multiplier data output path.
    vector_float_multiplier_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector float multiplier size in.
    vector_float_multiplier_size_in      : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_float_multiplier_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_float_multiplier_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_float_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_float_multiplier_overflow_out : in    std_logic;

    -- VECTOR FLOAT DIVIDER
    -- CONTROL
    -- Interface values for vector float divider start.
    vector_float_divider_start : out   std_logic;
    vector_float_divider_ready : in    std_logic;

    -- Enable transfers on the vector float divider data a in path.
    vector_float_divider_data_a_in_enable : out   std_logic;
    vector_float_divider_data_b_in_enable : out   std_logic;

    -- Enable transfers on the vector float divider data output path.
    vector_float_divider_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector float divider size in.
    vector_float_divider_size_in      : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_float_divider_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_float_divider_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_float_divider_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_float_divider_overflow_out : in    std_logic;

    ------------------------------------------------------------------------------
    -- STIMULUS MATRIX FLOAT
    ------------------------------------------------------------------------------

    -- MATRIX FLOAT ADDER
    -- CONTROL
    -- Interface values for matrix float adder start.
    matrix_float_adder_start : out   std_logic;
    matrix_float_adder_ready : in    std_logic;

    -- Interface value for matrix float adder operation.
    matrix_float_adder_operation : out   std_logic;

    -- Enable transfers on the matrix float adder data a input i path.
    matrix_float_adder_data_a_in_i_enable : out   std_logic;
    matrix_float_adder_data_a_in_j_enable : out   std_logic;
    matrix_float_adder_data_b_in_i_enable : out   std_logic;
    matrix_float_adder_data_b_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix float adder data output i path.
    matrix_float_adder_data_out_i_enable : in    std_logic;
    matrix_float_adder_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix float adder size i in.
    matrix_float_adder_size_i_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_float_adder_size_j_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_float_adder_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_float_adder_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_float_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_float_adder_overflow_out : in    std_logic;

    -- MATRIX FLOAT MULTIPLIER
    -- CONTROL
    -- Interface values for matrix float multiplier start.
    matrix_float_multiplier_start : out   std_logic;
    matrix_float_multiplier_ready : in    std_logic;

    -- Enable transfers on the matrix float multiplier data a input i path.
    matrix_float_multiplier_data_a_in_i_enable : out   std_logic;
    matrix_float_multiplier_data_a_in_j_enable : out   std_logic;
    matrix_float_multiplier_data_b_in_i_enable : out   std_logic;
    matrix_float_multiplier_data_b_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix float multiplier data output i path.
    matrix_float_multiplier_data_out_i_enable : in    std_logic;
    matrix_float_multiplier_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix float multiplier size i in.
    matrix_float_multiplier_size_i_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_float_multiplier_size_j_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_float_multiplier_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_float_multiplier_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_float_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_float_multiplier_overflow_out : in    std_logic;

    -- MATRIX FLOAT DIVIDER
    -- CONTROL
    -- Interface values for matrix float divider start.
    matrix_float_divider_start : out   std_logic;
    matrix_float_divider_ready : in    std_logic;

    -- Enable transfers on the matrix float divider data a input i path.
    matrix_float_divider_data_a_in_i_enable : out   std_logic;
    matrix_float_divider_data_a_in_j_enable : out   std_logic;
    matrix_float_divider_data_b_in_i_enable : out   std_logic;
    matrix_float_divider_data_b_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix float divider data output i path.
    matrix_float_divider_data_out_i_enable : in    std_logic;
    matrix_float_divider_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix float divider size i in.
    matrix_float_divider_size_i_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_float_divider_size_j_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_float_divider_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_float_divider_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_float_divider_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_float_divider_overflow_out : in    std_logic;

    ------------------------------------------------------------------------------
    -- STIMULUS TENSOR
    ------------------------------------------------------------------------------

    -- TENSOR ADDER
    -- CONTROL
    -- Interface values for tensor float adder start.
    tensor_float_adder_start : out   std_logic;
    tensor_float_adder_ready : in    std_logic;

    -- Interface value for tensor float adder operation.
    tensor_float_adder_operation : out   std_logic;

    -- Enable transfers on the tensor float adder data a input i path.
    tensor_float_adder_data_a_in_i_enable : out   std_logic;
    tensor_float_adder_data_a_in_j_enable : out   std_logic;
    tensor_float_adder_data_a_in_k_enable : out   std_logic;
    tensor_float_adder_data_b_in_i_enable : out   std_logic;
    tensor_float_adder_data_b_in_j_enable : out   std_logic;
    tensor_float_adder_data_b_in_k_enable : out   std_logic;

    -- Enable transfers on the tensor float adder data output i path.
    tensor_float_adder_data_out_i_enable : in    std_logic;
    tensor_float_adder_data_out_j_enable : in    std_logic;
    tensor_float_adder_data_out_k_enable : in    std_logic;

    -- DATA
    -- Interface values for tensor float adder size i in.
    tensor_float_adder_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_float_adder_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_float_adder_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_float_adder_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_float_adder_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for tensor float adder data output.
    tensor_float_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_float_adder_overflow_out : in    std_logic;

    -- TENSOR MULTIPLIER
    -- CONTROL
    -- Interface values for tensor float multiplier start.
    tensor_float_multiplier_start : out   std_logic;
    tensor_float_multiplier_ready : in    std_logic;

    -- Enable transfers on the tensor float multiplier data a input i path.
    tensor_float_multiplier_data_a_in_i_enable : out   std_logic;
    tensor_float_multiplier_data_a_in_j_enable : out   std_logic;
    tensor_float_multiplier_data_a_in_k_enable : out   std_logic;
    tensor_float_multiplier_data_b_in_i_enable : out   std_logic;
    tensor_float_multiplier_data_b_in_j_enable : out   std_logic;
    tensor_float_multiplier_data_b_in_k_enable : out   std_logic;

    -- Enable transfers on the tensor float multiplier data output i path.
    tensor_float_multiplier_data_out_i_enable : in    std_logic;
    tensor_float_multiplier_data_out_j_enable : in    std_logic;
    tensor_float_multiplier_data_out_k_enable : in    std_logic;

    -- DATA
    -- Interface values for tensor float multiplier size i in.
    tensor_float_multiplier_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_float_multiplier_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_float_multiplier_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_float_multiplier_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_float_multiplier_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for tensor float multiplier data output.
    tensor_float_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_float_multiplier_overflow_out : in    std_logic;

    -- TENSOR DIVIDER
    -- CONTROL
    -- Interface values for tensor float divider start.
    tensor_float_divider_start : out   std_logic;
    tensor_float_divider_ready : in    std_logic;

    -- Enable transfers on the tensor float divider data a input i path.
    tensor_float_divider_data_a_in_i_enable : out   std_logic;
    tensor_float_divider_data_a_in_j_enable : out   std_logic;
    tensor_float_divider_data_a_in_k_enable : out   std_logic;
    tensor_float_divider_data_b_in_i_enable : out   std_logic;
    tensor_float_divider_data_b_in_j_enable : out   std_logic;
    tensor_float_divider_data_b_in_k_enable : out   std_logic;

    -- Enable transfers on the tensor float divider data output i path.
    tensor_float_divider_data_out_i_enable : in    std_logic;
    tensor_float_divider_data_out_j_enable : in    std_logic;
    tensor_float_divider_data_out_k_enable : in    std_logic;

    -- DATA
    -- Interface values for tensor float divider size i in.
    tensor_float_divider_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_float_divider_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_float_divider_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_float_divider_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_float_divider_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for tensor float divider data output.
    tensor_float_divider_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_float_divider_overflow_out : in    std_logic
  );
end entity accelerator_float_stimulus;

-- Simulation logic for the float stimulus.

architecture accelerator_float_stimulus_architecture of accelerator_float_stimulus is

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

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- LOOP
  -- Position counters for i loop.
  signal index_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- GLOBAL
  -- Clock and reset for the float stimulus.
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
  scalar_float_adder_start      <= start_int;
  scalar_float_multiplier_start <= start_int;
  scalar_float_divider_start    <= start_int;

  -- VECTOR-FUNCTIONALITY
  vector_float_adder_start      <= start_int;
  vector_float_multiplier_start <= start_int;
  vector_float_divider_start    <= start_int;

  -- MATRIX-FUNCTIONALITY
  matrix_float_adder_start      <= start_int;
  matrix_float_multiplier_start <= start_int;
  matrix_float_divider_start    <= start_int;

  -- TENSOR-FUNCTIONALITY
  tensor_float_adder_start      <= start_int;
  tensor_float_multiplier_start <= start_int;
  tensor_float_divider_start    <= start_int;

  ------------------------------------------------------------------------------
  -- STIMULUS
  ------------------------------------------------------------------------------

  -- Run the test sequence and check its completion.
  p_main_test : process
  begin

    -------------------------------------------------------------------
    -- SCALAR-FLOAT
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_TEST                          ";
      -------------------------------------------------------------------

      -- CONTROL
      scalar_float_adder_operation <= '0';

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 0                        ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_P_INF;
        scalar_float_adder_data_b_in <= FLOAT_P_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 1                        ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_P_INF;
        scalar_float_adder_data_b_in <= FLOAT_N_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_2) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 2                        ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_N_INF;
        scalar_float_adder_data_b_in <= FLOAT_P_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_3) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 3                        ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_N_INF;
        scalar_float_adder_data_b_in <= FLOAT_N_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_4) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 4                        ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_P_NINE;
        scalar_float_adder_data_b_in <= FLOAT_P_ONE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_5) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 5                        ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_P_TWO;
        scalar_float_adder_data_b_in <= FLOAT_N_EIGHT;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_6) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 6                        ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_N_SEVEN;
        scalar_float_adder_data_b_in <= FLOAT_P_THREE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_7) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 7                        ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_N_FOUR;
        scalar_float_adder_data_b_in <= FLOAT_N_SIX;
      end if;

      -- CONTROL
      scalar_float_adder_operation <= '1';

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_8) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 8                        ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_P_INF;
        scalar_float_adder_data_b_in <= FLOAT_P_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_9) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 9                        ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_P_INF;
        scalar_float_adder_data_b_in <= FLOAT_N_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_10) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 10                       ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_N_INF;
        scalar_float_adder_data_b_in <= FLOAT_P_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_11) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 11                       ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_N_INF;
        scalar_float_adder_data_b_in <= FLOAT_N_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_12) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 12                       ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_P_NINE;
        scalar_float_adder_data_b_in <= FLOAT_P_ONE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_13) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 13                       ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_P_TWO;
        scalar_float_adder_data_b_in <= FLOAT_N_EIGHT;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_14) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 14                       ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_N_SEVEN;
        scalar_float_adder_data_b_in <= FLOAT_P_THREE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_15) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE 15                       ";
        -------------------------------------------------------------------

        scalar_float_adder_data_a_in <= FLOAT_N_FOUR;
        scalar_float_adder_data_b_in <= FLOAT_N_SIX;
      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_TEST                     ";
      -------------------------------------------------------------------

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 0                   ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_P_INF;
        scalar_float_multiplier_data_b_in <= FLOAT_P_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 1                   ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_P_INF;
        scalar_float_multiplier_data_b_in <= FLOAT_N_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_2) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 2                   ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_N_INF;
        scalar_float_multiplier_data_b_in <= FLOAT_P_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_3) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 3                   ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_N_INF;
        scalar_float_multiplier_data_b_in <= FLOAT_N_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_4) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 4                   ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_P_INF;
        scalar_float_multiplier_data_b_in <= FLOAT_P_ZERO;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_5) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 5                   ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_P_INF;
        scalar_float_multiplier_data_b_in <= FLOAT_N_ZERO;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_6) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 6                   ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_N_INF;
        scalar_float_multiplier_data_b_in <= FLOAT_P_ZERO;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_7) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 7                   ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_N_INF;
        scalar_float_multiplier_data_b_in <= FLOAT_N_ZERO;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_8) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 8                   ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_P_NINE;
        scalar_float_multiplier_data_b_in <= FLOAT_P_ONE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_9) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 9                   ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_P_TWO;
        scalar_float_multiplier_data_b_in <= FLOAT_N_EIGHT;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_10) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 10                  ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_N_SEVEN;
        scalar_float_multiplier_data_b_in <= FLOAT_P_THREE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_11) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 11                  ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_N_FOUR;
        scalar_float_multiplier_data_b_in <= FLOAT_N_SIX;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_12) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 12                  ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_N_NINE;
        scalar_float_multiplier_data_b_in <= FLOAT_N_ONE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_13) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 13                  ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_N_TWO;
        scalar_float_multiplier_data_b_in <= FLOAT_P_EIGHT;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_14) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 14                  ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_P_SEVEN;
        scalar_float_multiplier_data_b_in <= FLOAT_N_THREE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_15) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE 15                  ";
        -------------------------------------------------------------------

        scalar_float_multiplier_data_a_in <= FLOAT_P_FOUR;
        scalar_float_multiplier_data_b_in <= FLOAT_P_SIX;
      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_TEST                        ";
      -------------------------------------------------------------------

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 0                      ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_P_INF;
        scalar_float_divider_data_b_in <= FLOAT_P_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 1                      ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_P_INF;
        scalar_float_divider_data_b_in <= FLOAT_N_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_2) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 2                      ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_N_INF;
        scalar_float_divider_data_b_in <= FLOAT_P_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_3) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 3                      ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_N_INF;
        scalar_float_divider_data_b_in <= FLOAT_N_INF;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_4) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 4                      ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_P_ZERO;
        scalar_float_divider_data_b_in <= FLOAT_P_ZERO;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_5) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 5                      ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_P_ZERO;
        scalar_float_divider_data_b_in <= FLOAT_N_ZERO;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_6) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 6                      ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_N_ZERO;
        scalar_float_divider_data_b_in <= FLOAT_P_ZERO;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_7) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 7                      ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_N_ZERO;
        scalar_float_divider_data_b_in <= FLOAT_N_ZERO;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_8) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 8                      ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_P_NINE;
        scalar_float_divider_data_b_in <= FLOAT_P_ONE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_9) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 9                      ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_P_TWO;
        scalar_float_divider_data_b_in <= FLOAT_N_EIGHT;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_10) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 10                     ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_N_SEVEN;
        scalar_float_divider_data_b_in <= FLOAT_P_THREE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_11) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 11                     ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_N_FOUR;
        scalar_float_divider_data_b_in <= FLOAT_N_SIX;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_12) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 12                     ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_N_NINE;
        scalar_float_divider_data_b_in <= FLOAT_N_ONE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_13) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 13                     ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_N_TWO;
        scalar_float_divider_data_b_in <= FLOAT_P_EIGHT;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_14) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 14                     ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_P_SEVEN;
        scalar_float_divider_data_b_in <= FLOAT_N_THREE;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_15) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE 15                     ";
        -------------------------------------------------------------------

        scalar_float_divider_data_a_in <= FLOAT_P_FOUR;
        scalar_float_divider_data_b_in <= FLOAT_P_SIX;
      end if;

      wait for WORKING;
    end if;

    -------------------------------------------------------------------
    -- VECTOR-FLOAT
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_VECTOR_FLOAT_ADDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_FLOAT_ADDER_TEST                          ";
      -------------------------------------------------------------------

      -- OPERATION
      vector_float_adder_operation <= '0';

      -- DATA
      vector_float_adder_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_FLOAT_ADDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_FLOAT_ADDER_CASE 0                        ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_float_adder_data_a_in <= ZERO_DATA;
        vector_float_adder_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_FLOAT_ADDER_FIRST_RUN : loop

          if (vector_float_adder_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_float_adder_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_float_adder_data_a_in_enable <= '1';
            vector_float_adder_data_b_in_enable <= '1';

            -- DATA
            vector_float_adder_data_a_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));
            vector_float_adder_data_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_float_adder_data_out_enable = '1' or vector_float_adder_start = '1') and (unsigned(index_i_loop) < unsigned(vector_float_adder_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_float_adder_data_a_in_enable <= '1';
            vector_float_adder_data_b_in_enable <= '1';

            -- DATA
            vector_float_adder_data_a_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));
            vector_float_adder_data_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_float_adder_data_a_in_enable <= '0';
            vector_float_adder_data_b_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_FLOAT_ADDER_FIRST_RUN when vector_float_adder_ready = '1';

        end loop VECTOR_FLOAT_ADDER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_FLOAT_ADDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_FLOAT_ADDER_CASE 1                        ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_float_adder_data_a_in <= ZERO_DATA;
        vector_float_adder_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_FLOAT_ADDER_SECOND_RUN : loop

          if (vector_float_adder_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_float_adder_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_float_adder_data_a_in_enable <= '1';
            vector_float_adder_data_b_in_enable <= '1';

            -- DATA
            vector_float_adder_data_a_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));
            vector_float_adder_data_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_float_adder_data_out_enable = '1' or vector_float_adder_start = '1') and (unsigned(index_i_loop) < unsigned(vector_float_adder_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_float_adder_data_a_in_enable <= '1';
            vector_float_adder_data_b_in_enable <= '1';

            -- DATA
            vector_float_adder_data_a_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));
            vector_float_adder_data_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_float_adder_data_a_in_enable <= '0';
            vector_float_adder_data_b_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_FLOAT_ADDER_SECOND_RUN when vector_float_adder_ready = '1';

        end loop VECTOR_FLOAT_ADDER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_VECTOR_FLOAT_MULTIPLIER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_FLOAT_MULTIPLIER_TEST                     ";
      -------------------------------------------------------------------

      -- DATA
      vector_float_multiplier_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_FLOAT_MULTIPLIER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_FLOAT_MULTIPLIER_CASE 0                   ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_float_multiplier_data_a_in <= ZERO_DATA;
        vector_float_multiplier_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_FLOAT_MULTIPLIER_FIRST_RUN : loop

          if (vector_float_multiplier_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_float_multiplier_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_float_multiplier_data_a_in_enable <= '1';
            vector_float_multiplier_data_b_in_enable <= '1';

            -- DATA
            vector_float_multiplier_data_a_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));
            vector_float_multiplier_data_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_float_multiplier_data_out_enable = '1' or vector_float_multiplier_start = '1') and (unsigned(index_i_loop) < unsigned(vector_float_multiplier_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_float_multiplier_data_a_in_enable <= '1';
            vector_float_multiplier_data_b_in_enable <= '1';

            -- DATA
            vector_float_multiplier_data_a_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));
            vector_float_multiplier_data_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_float_multiplier_data_a_in_enable <= '0';
            vector_float_multiplier_data_b_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_FLOAT_MULTIPLIER_FIRST_RUN when vector_float_multiplier_ready = '1';

        end loop VECTOR_FLOAT_MULTIPLIER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_FLOAT_MULTIPLIER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_FLOAT_MULTIPLIER_CASE 1                   ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_float_multiplier_data_a_in <= ZERO_DATA;
        vector_float_multiplier_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_FLOAT_MULTIPLIER_SECOND_RUN : loop

          if (vector_float_multiplier_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_float_multiplier_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_float_multiplier_data_a_in_enable <= '1';
            vector_float_multiplier_data_b_in_enable <= '1';

            -- DATA
            vector_float_multiplier_data_a_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));
            vector_float_multiplier_data_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_float_multiplier_data_out_enable = '1' or vector_float_multiplier_start = '1') and (unsigned(index_i_loop) < unsigned(vector_float_multiplier_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_float_multiplier_data_a_in_enable <= '1';
            vector_float_multiplier_data_b_in_enable <= '1';

            -- DATA
            vector_float_multiplier_data_a_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));
            vector_float_multiplier_data_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_float_multiplier_data_a_in_enable <= '0';
            vector_float_multiplier_data_b_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_FLOAT_MULTIPLIER_SECOND_RUN when vector_float_multiplier_ready = '1';

        end loop VECTOR_FLOAT_MULTIPLIER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_VECTOR_FLOAT_DIVIDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_FLOAT_DIVIDER_TEST                        ";
      -------------------------------------------------------------------

      -- DATA
      vector_float_divider_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_FLOAT_DIVIDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_FLOAT_DIVIDER_CASE 0                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_float_divider_data_a_in <= ZERO_DATA;
        vector_float_divider_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_FLOAT_DIVIDER_FIRST_RUN : loop

          if (vector_float_divider_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_float_divider_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_float_divider_data_a_in_enable <= '1';
            vector_float_divider_data_b_in_enable <= '1';

            -- DATA
            vector_float_divider_data_a_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));
            vector_float_divider_data_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_float_divider_data_out_enable = '1' or vector_float_divider_start = '1') and (unsigned(index_i_loop) < unsigned(vector_float_divider_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_float_divider_data_a_in_enable <= '1';
            vector_float_divider_data_b_in_enable <= '1';

            -- DATA
            vector_float_divider_data_a_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));
            vector_float_divider_data_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_float_divider_data_a_in_enable <= '0';
            vector_float_divider_data_b_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_FLOAT_DIVIDER_FIRST_RUN when vector_float_divider_ready = '1';

        end loop VECTOR_FLOAT_DIVIDER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_FLOAT_DIVIDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_FLOAT_DIVIDER_CASE 1                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_float_divider_data_a_in <= ZERO_DATA;
        vector_float_divider_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_FLOAT_DIVIDER_SECOND_RUN : loop

          if (vector_float_divider_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_float_divider_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_float_divider_data_a_in_enable <= '1';
            vector_float_divider_data_b_in_enable <= '1';

            -- DATA
            vector_float_divider_data_a_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));
            vector_float_divider_data_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_float_divider_data_out_enable = '1' or vector_float_divider_start = '1') and (unsigned(index_i_loop) < unsigned(vector_float_divider_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_float_divider_data_a_in_enable <= '1';
            vector_float_divider_data_b_in_enable <= '1';

            -- DATA
            vector_float_divider_data_a_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));
            vector_float_divider_data_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_float_divider_data_a_in_enable <= '0';
            vector_float_divider_data_b_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_FLOAT_DIVIDER_SECOND_RUN when vector_float_divider_ready = '1';

        end loop VECTOR_FLOAT_DIVIDER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -------------------------------------------------------------------
    -- MATRIX-FLOAT
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_MATRIX_FLOAT_ADDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_FLOAT_ADDER_TEST                          ";
      -------------------------------------------------------------------

      -- CONTROL
      matrix_float_adder_operation <= '0';

      -- DATA
      matrix_float_adder_size_i_in <= FOUR_CONTROL;
      matrix_float_adder_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_FLOAT_ADDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_FLOAT_ADDER_CASE 0                        ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_float_adder_data_a_in <= ZERO_DATA;
        matrix_float_adder_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_FLOAT_ADDER_FIRST_RUN : loop

          if (matrix_float_adder_data_out_i_enable = '1' and matrix_float_adder_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_adder_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_adder_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_adder_data_a_in_i_enable <= '1';
            matrix_float_adder_data_a_in_j_enable <= '1';
            matrix_float_adder_data_b_in_i_enable <= '1';
            matrix_float_adder_data_b_in_j_enable <= '1';
          elsif (matrix_float_adder_data_out_i_enable = '1' and matrix_float_adder_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_adder_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_adder_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_adder_data_a_in_i_enable <= '1';
            matrix_float_adder_data_a_in_j_enable <= '1';
            matrix_float_adder_data_b_in_i_enable <= '1';
            matrix_float_adder_data_b_in_j_enable <= '1';
          elsif (matrix_float_adder_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_adder_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_adder_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_adder_data_a_in_j_enable <= '1';
            matrix_float_adder_data_b_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_float_adder_data_a_in_i_enable <= '0';
            matrix_float_adder_data_a_in_j_enable <= '0';
            matrix_float_adder_data_b_in_i_enable <= '0';
            matrix_float_adder_data_b_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_float_adder_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_float_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_float_adder_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_float_adder_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_float_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_float_adder_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_float_adder_data_out_j_enable = '1' or matrix_float_adder_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_float_adder_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_FLOAT_ADDER_FIRST_RUN when matrix_float_adder_ready = '1';

        end loop MATRIX_FLOAT_ADDER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_FLOAT_ADDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_FLOAT_ADDER_CASE 1                        ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_float_adder_data_a_in <= ZERO_DATA;
        matrix_float_adder_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_FLOAT_ADDER_SECOND_RUN : loop

          if (matrix_float_adder_data_out_i_enable = '1' and matrix_float_adder_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_adder_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_adder_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_adder_data_a_in_i_enable <= '1';
            matrix_float_adder_data_a_in_j_enable <= '1';
            matrix_float_adder_data_b_in_i_enable <= '1';
            matrix_float_adder_data_b_in_j_enable <= '1';
          elsif (matrix_float_adder_data_out_i_enable = '1' and matrix_float_adder_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_adder_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_adder_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_adder_data_a_in_i_enable <= '1';
            matrix_float_adder_data_a_in_j_enable <= '1';
            matrix_float_adder_data_b_in_i_enable <= '1';
            matrix_float_adder_data_b_in_j_enable <= '1';
          elsif (matrix_float_adder_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_adder_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_adder_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_adder_data_a_in_j_enable <= '1';
            matrix_float_adder_data_b_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_float_adder_data_a_in_i_enable <= '0';
            matrix_float_adder_data_a_in_j_enable <= '0';
            matrix_float_adder_data_b_in_i_enable <= '0';
            matrix_float_adder_data_b_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_float_adder_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_float_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_float_adder_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_float_adder_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_float_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_float_adder_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_float_adder_data_out_j_enable = '1' or matrix_float_adder_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_float_adder_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_FLOAT_ADDER_SECOND_RUN when matrix_float_adder_ready = '1';

        end loop MATRIX_FLOAT_ADDER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_MATRIX_FLOAT_MULTIPLIER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_FLOAT_MULTIPLIER_TEST                     ";
      -------------------------------------------------------------------

      -- DATA
      matrix_float_multiplier_size_i_in <= FOUR_CONTROL;
      matrix_float_multiplier_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_FLOAT_MULTIPLIER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_FLOAT_MULTIPLIER_CASE 0                   ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_float_multiplier_data_a_in <= ZERO_DATA;
        matrix_float_multiplier_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_FLOAT_MULTIPLIER_FIRST_RUN : loop

          if (matrix_float_multiplier_data_out_i_enable = '1' and matrix_float_multiplier_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_multiplier_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_multiplier_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_multiplier_data_a_in_i_enable <= '1';
            matrix_float_multiplier_data_a_in_j_enable <= '1';
            matrix_float_multiplier_data_b_in_i_enable <= '1';
            matrix_float_multiplier_data_b_in_j_enable <= '1';
          elsif (matrix_float_multiplier_data_out_i_enable = '1' and matrix_float_multiplier_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_multiplier_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_multiplier_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_multiplier_data_a_in_i_enable <= '1';
            matrix_float_multiplier_data_a_in_j_enable <= '1';
            matrix_float_multiplier_data_b_in_i_enable <= '1';
            matrix_float_multiplier_data_b_in_j_enable <= '1';
          elsif (matrix_float_multiplier_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_multiplier_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_multiplier_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_multiplier_data_a_in_j_enable <= '1';
            matrix_float_multiplier_data_b_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_float_multiplier_data_a_in_i_enable <= '0';
            matrix_float_multiplier_data_a_in_j_enable <= '0';
            matrix_float_multiplier_data_b_in_i_enable <= '0';
            matrix_float_multiplier_data_b_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_float_multiplier_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_float_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_float_multiplier_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_float_multiplier_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_float_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_float_multiplier_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_float_multiplier_data_out_j_enable = '1' or matrix_float_multiplier_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_float_multiplier_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_FLOAT_MULTIPLIER_FIRST_RUN when matrix_float_multiplier_ready = '1';

        end loop MATRIX_FLOAT_MULTIPLIER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_FLOAT_MULTIPLIER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_FLOAT_MULTIPLIER_CASE 1                   ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_float_multiplier_data_a_in <= ZERO_DATA;
        matrix_float_multiplier_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_FLOAT_MULTIPLIER_SECOND_RUN : loop

          if (matrix_float_multiplier_data_out_i_enable = '1' and matrix_float_multiplier_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_multiplier_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_multiplier_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_multiplier_data_a_in_i_enable <= '1';
            matrix_float_multiplier_data_a_in_j_enable <= '1';
            matrix_float_multiplier_data_b_in_i_enable <= '1';
            matrix_float_multiplier_data_b_in_j_enable <= '1';
          elsif (matrix_float_multiplier_data_out_i_enable = '1' and matrix_float_multiplier_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_multiplier_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_multiplier_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_multiplier_data_a_in_i_enable <= '1';
            matrix_float_multiplier_data_a_in_j_enable <= '1';
            matrix_float_multiplier_data_b_in_i_enable <= '1';
            matrix_float_multiplier_data_b_in_j_enable <= '1';
          elsif (matrix_float_multiplier_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_multiplier_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_multiplier_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_multiplier_data_a_in_j_enable <= '1';
            matrix_float_multiplier_data_b_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_float_multiplier_data_a_in_i_enable <= '0';
            matrix_float_multiplier_data_a_in_j_enable <= '0';
            matrix_float_multiplier_data_b_in_i_enable <= '0';
            matrix_float_multiplier_data_b_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_float_multiplier_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_float_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_float_multiplier_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_float_multiplier_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_float_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_float_multiplier_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_float_multiplier_data_out_j_enable = '1' or matrix_float_multiplier_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_float_multiplier_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_FLOAT_MULTIPLIER_SECOND_RUN when matrix_float_multiplier_ready = '1';

        end loop MATRIX_FLOAT_MULTIPLIER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_MATRIX_FLOAT_DIVIDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_FLOAT_DIVIDER_TEST                        ";
      -------------------------------------------------------------------

      -- DATA
      matrix_float_divider_size_i_in <= FOUR_CONTROL;
      matrix_float_divider_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_FLOAT_DIVIDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_FLOAT_DIVIDER_CASE 0                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_float_divider_data_a_in <= ZERO_DATA;
        matrix_float_divider_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_FLOAT_DIVIDER_FIRST_RUN : loop

          if (matrix_float_divider_data_out_i_enable = '1' and matrix_float_divider_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_divider_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_divider_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_divider_data_a_in_i_enable <= '1';
            matrix_float_divider_data_a_in_j_enable <= '1';
            matrix_float_divider_data_b_in_i_enable <= '1';
            matrix_float_divider_data_b_in_j_enable <= '1';
          elsif (matrix_float_divider_data_out_i_enable = '1' and matrix_float_divider_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_divider_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_divider_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_divider_data_a_in_i_enable <= '1';
            matrix_float_divider_data_a_in_j_enable <= '1';
            matrix_float_divider_data_b_in_i_enable <= '1';
            matrix_float_divider_data_b_in_j_enable <= '1';
          elsif (matrix_float_divider_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_divider_data_a_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_divider_data_b_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_divider_data_a_in_j_enable <= '1';
            matrix_float_divider_data_b_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_float_divider_data_a_in_i_enable <= '0';
            matrix_float_divider_data_a_in_j_enable <= '0';
            matrix_float_divider_data_b_in_i_enable <= '0';
            matrix_float_divider_data_b_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_float_divider_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_float_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_float_divider_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_float_divider_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_float_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_float_divider_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_float_divider_data_out_j_enable = '1' or matrix_float_divider_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_float_divider_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_FLOAT_DIVIDER_FIRST_RUN when matrix_float_divider_ready = '1';

        end loop MATRIX_FLOAT_DIVIDER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_FLOAT_DIVIDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_FLOAT_DIVIDER_CASE 1                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_float_divider_data_a_in <= ZERO_DATA;
        matrix_float_divider_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_FLOAT_DIVIDER_SECOND_RUN : loop

          if (matrix_float_divider_data_out_i_enable = '1' and matrix_float_divider_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_divider_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_divider_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_divider_data_a_in_i_enable <= '1';
            matrix_float_divider_data_a_in_j_enable <= '1';
            matrix_float_divider_data_b_in_i_enable <= '1';
            matrix_float_divider_data_b_in_j_enable <= '1';
          elsif (matrix_float_divider_data_out_i_enable = '1' and matrix_float_divider_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_divider_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_divider_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_divider_data_a_in_i_enable <= '1';
            matrix_float_divider_data_a_in_j_enable <= '1';
            matrix_float_divider_data_b_in_i_enable <= '1';
            matrix_float_divider_data_b_in_j_enable <= '1';
          elsif (matrix_float_divider_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_float_divider_data_a_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));
            matrix_float_divider_data_b_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_float_divider_data_a_in_j_enable <= '1';
            matrix_float_divider_data_b_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_float_divider_data_a_in_i_enable <= '0';
            matrix_float_divider_data_a_in_j_enable <= '0';
            matrix_float_divider_data_b_in_i_enable <= '0';
            matrix_float_divider_data_b_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_float_divider_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_float_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_float_divider_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_float_divider_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_float_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_float_divider_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_float_divider_data_out_j_enable = '1' or matrix_float_divider_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_float_divider_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_FLOAT_DIVIDER_SECOND_RUN when matrix_float_divider_ready = '1';

        end loop MATRIX_FLOAT_DIVIDER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -------------------------------------------------------------------
    -- TENSOR-FLOAT
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_TENSOR_FLOAT_ADDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_TENSOR_FLOAT_ADDER_TEST                          ";
      -------------------------------------------------------------------

      -- CONTROL
      tensor_float_adder_operation <= '0';

      -- DATA
      tensor_float_adder_size_i_in <= FOUR_CONTROL;
      tensor_float_adder_size_j_in <= FOUR_CONTROL;
      tensor_float_adder_size_k_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_TENSOR_FLOAT_ADDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_FLOAT_ADDER_CASE 0                        ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_float_adder_data_a_in <= ZERO_DATA;
        tensor_float_adder_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_FLOAT_ADDER_FIRST_RUN : loop

          if (tensor_float_adder_data_out_i_enable = '1' and tensor_float_adder_data_out_j_enable = '1' and tensor_float_adder_data_out_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_adder_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_adder_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_adder_data_a_in_i_enable <= '1';
            tensor_float_adder_data_a_in_j_enable <= '1';
            tensor_float_adder_data_a_in_k_enable <= '1';
            tensor_float_adder_data_b_in_i_enable <= '1';
            tensor_float_adder_data_b_in_j_enable <= '1';
            tensor_float_adder_data_b_in_k_enable <= '1';
          elsif (tensor_float_adder_data_out_i_enable = '1' and tensor_float_adder_data_out_j_enable = '1' and tensor_float_adder_data_out_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_adder_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_adder_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_adder_data_a_in_i_enable <= '1';
            tensor_float_adder_data_a_in_j_enable <= '1';
            tensor_float_adder_data_a_in_k_enable <= '1';
            tensor_float_adder_data_b_in_i_enable <= '1';
            tensor_float_adder_data_b_in_j_enable <= '1';
            tensor_float_adder_data_b_in_k_enable <= '1';
          elsif (tensor_float_adder_data_out_j_enable = '1' and tensor_float_adder_data_out_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_adder_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_adder_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_adder_data_a_in_j_enable <= '1';
            tensor_float_adder_data_a_in_k_enable <= '1';
            tensor_float_adder_data_b_in_j_enable <= '1';
            tensor_float_adder_data_b_in_k_enable <= '1';
          elsif (tensor_float_adder_data_out_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_adder_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_adder_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_adder_data_a_in_k_enable <= '1';
            tensor_float_adder_data_b_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_float_adder_data_a_in_i_enable <= '0';
            tensor_float_adder_data_a_in_j_enable <= '0';
            tensor_float_adder_data_a_in_k_enable <= '0';
            tensor_float_adder_data_b_in_i_enable <= '0';
            tensor_float_adder_data_b_in_j_enable <= '0';
            tensor_float_adder_data_b_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_float_adder_data_out_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_float_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_float_adder_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_float_adder_data_out_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_float_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_float_adder_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_float_adder_data_out_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_float_adder_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_float_adder_data_out_k_enable = '1' or tensor_float_adder_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_float_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_FLOAT_ADDER_FIRST_RUN when tensor_float_adder_ready = '1';

        end loop TENSOR_FLOAT_ADDER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_TENSOR_FLOAT_ADDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_FLOAT_ADDER_CASE 1                        ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_float_adder_data_a_in <= ZERO_DATA;
        tensor_float_adder_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_FLOAT_ADDER_SECOND_RUN : loop

          if (tensor_float_adder_data_out_i_enable = '1' and tensor_float_adder_data_out_j_enable = '1' and tensor_float_adder_data_out_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_adder_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_adder_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_adder_data_a_in_i_enable <= '1';
            tensor_float_adder_data_a_in_j_enable <= '1';
            tensor_float_adder_data_a_in_k_enable <= '1';
            tensor_float_adder_data_b_in_i_enable <= '1';
            tensor_float_adder_data_b_in_j_enable <= '1';
            tensor_float_adder_data_b_in_k_enable <= '1';
          elsif (tensor_float_adder_data_out_i_enable = '1' and tensor_float_adder_data_out_j_enable = '1' and tensor_float_adder_data_out_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_adder_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_adder_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_adder_data_a_in_i_enable <= '1';
            tensor_float_adder_data_a_in_j_enable <= '1';
            tensor_float_adder_data_a_in_k_enable <= '1';
            tensor_float_adder_data_b_in_i_enable <= '1';
            tensor_float_adder_data_b_in_j_enable <= '1';
            tensor_float_adder_data_b_in_k_enable <= '1';
          elsif (tensor_float_adder_data_out_j_enable = '1' and tensor_float_adder_data_out_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_adder_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_adder_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_adder_data_a_in_j_enable <= '1';
            tensor_float_adder_data_a_in_k_enable <= '1';
            tensor_float_adder_data_b_in_j_enable <= '1';
            tensor_float_adder_data_b_in_k_enable <= '1';
          elsif (tensor_float_adder_data_out_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_adder_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_adder_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_adder_data_a_in_k_enable <= '1';
            tensor_float_adder_data_b_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_float_adder_data_a_in_i_enable <= '0';
            tensor_float_adder_data_a_in_j_enable <= '0';
            tensor_float_adder_data_a_in_k_enable <= '0';
            tensor_float_adder_data_b_in_i_enable <= '0';
            tensor_float_adder_data_b_in_j_enable <= '0';
            tensor_float_adder_data_b_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_float_adder_data_out_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_float_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_float_adder_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_float_adder_data_out_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_float_adder_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_float_adder_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_float_adder_data_out_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_float_adder_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_float_adder_data_out_k_enable = '1' or tensor_float_adder_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_float_adder_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_FLOAT_ADDER_SECOND_RUN when tensor_float_adder_ready = '1';

        end loop TENSOR_FLOAT_ADDER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_TENSOR_FLOAT_MULTIPLIER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_TENSOR_FLOAT_MULTIPLIER_TEST                     ";
      -------------------------------------------------------------------

      -- DATA
      tensor_float_multiplier_size_i_in <= FOUR_CONTROL;
      tensor_float_multiplier_size_j_in <= FOUR_CONTROL;
      tensor_float_multiplier_size_k_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_TENSOR_FLOAT_MULTIPLIER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_FLOAT_MULTIPLIER_CASE 0                   ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_float_multiplier_data_a_in <= ZERO_DATA;
        tensor_float_multiplier_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_FLOAT_MULTIPLIER_FIRST_RUN : loop

          if (tensor_float_multiplier_data_out_i_enable = '1' and tensor_float_multiplier_data_out_j_enable = '1' and tensor_float_multiplier_data_out_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_multiplier_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_multiplier_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_multiplier_data_a_in_i_enable <= '1';
            tensor_float_multiplier_data_a_in_j_enable <= '1';
            tensor_float_multiplier_data_a_in_k_enable <= '1';
            tensor_float_multiplier_data_b_in_i_enable <= '1';
            tensor_float_multiplier_data_b_in_j_enable <= '1';
            tensor_float_multiplier_data_b_in_k_enable <= '1';
          elsif (tensor_float_multiplier_data_out_i_enable = '1' and tensor_float_multiplier_data_out_j_enable = '1' and tensor_float_multiplier_data_out_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_multiplier_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_multiplier_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_multiplier_data_a_in_i_enable <= '1';
            tensor_float_multiplier_data_a_in_j_enable <= '1';
            tensor_float_multiplier_data_a_in_k_enable <= '1';
            tensor_float_multiplier_data_b_in_i_enable <= '1';
            tensor_float_multiplier_data_b_in_j_enable <= '1';
            tensor_float_multiplier_data_b_in_k_enable <= '1';
          elsif (tensor_float_multiplier_data_out_j_enable = '1' and tensor_float_multiplier_data_out_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_multiplier_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_multiplier_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_multiplier_data_a_in_j_enable <= '1';
            tensor_float_multiplier_data_a_in_k_enable <= '1';
            tensor_float_multiplier_data_b_in_j_enable <= '1';
            tensor_float_multiplier_data_b_in_k_enable <= '1';
          elsif (tensor_float_multiplier_data_out_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_multiplier_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_multiplier_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_multiplier_data_a_in_k_enable <= '1';
            tensor_float_multiplier_data_b_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_float_multiplier_data_a_in_i_enable <= '0';
            tensor_float_multiplier_data_a_in_j_enable <= '0';
            tensor_float_multiplier_data_a_in_k_enable <= '0';
            tensor_float_multiplier_data_b_in_i_enable <= '0';
            tensor_float_multiplier_data_b_in_j_enable <= '0';
            tensor_float_multiplier_data_b_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_float_multiplier_data_out_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_float_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_float_multiplier_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_float_multiplier_data_out_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_float_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_float_multiplier_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_float_multiplier_data_out_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_float_multiplier_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_float_multiplier_data_out_k_enable = '1' or tensor_float_multiplier_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_float_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_FLOAT_MULTIPLIER_FIRST_RUN when tensor_float_multiplier_ready = '1';

        end loop TENSOR_FLOAT_MULTIPLIER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_TENSOR_FLOAT_MULTIPLIER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_FLOAT_MULTIPLIER_CASE 1                   ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_float_multiplier_data_a_in <= ZERO_DATA;
        tensor_float_multiplier_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_FLOAT_MULTIPLIER_SECOND_RUN : loop

          if (tensor_float_multiplier_data_out_i_enable = '1' and tensor_float_multiplier_data_out_j_enable = '1' and tensor_float_multiplier_data_out_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_multiplier_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_multiplier_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_multiplier_data_a_in_i_enable <= '1';
            tensor_float_multiplier_data_a_in_j_enable <= '1';
            tensor_float_multiplier_data_a_in_k_enable <= '1';
            tensor_float_multiplier_data_b_in_i_enable <= '1';
            tensor_float_multiplier_data_b_in_j_enable <= '1';
            tensor_float_multiplier_data_b_in_k_enable <= '1';
          elsif (tensor_float_multiplier_data_out_i_enable = '1' and tensor_float_multiplier_data_out_j_enable = '1' and tensor_float_multiplier_data_out_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_multiplier_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_multiplier_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_multiplier_data_a_in_i_enable <= '1';
            tensor_float_multiplier_data_a_in_j_enable <= '1';
            tensor_float_multiplier_data_a_in_k_enable <= '1';
            tensor_float_multiplier_data_b_in_i_enable <= '1';
            tensor_float_multiplier_data_b_in_j_enable <= '1';
            tensor_float_multiplier_data_b_in_k_enable <= '1';
          elsif (tensor_float_multiplier_data_out_j_enable = '1' and tensor_float_multiplier_data_out_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_multiplier_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_multiplier_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_multiplier_data_a_in_j_enable <= '1';
            tensor_float_multiplier_data_a_in_k_enable <= '1';
            tensor_float_multiplier_data_b_in_j_enable <= '1';
            tensor_float_multiplier_data_b_in_k_enable <= '1';
          elsif (tensor_float_multiplier_data_out_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_multiplier_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_multiplier_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_multiplier_data_a_in_k_enable <= '1';
            tensor_float_multiplier_data_b_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_float_multiplier_data_a_in_i_enable <= '0';
            tensor_float_multiplier_data_a_in_j_enable <= '0';
            tensor_float_multiplier_data_a_in_k_enable <= '0';
            tensor_float_multiplier_data_b_in_i_enable <= '0';
            tensor_float_multiplier_data_b_in_j_enable <= '0';
            tensor_float_multiplier_data_b_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_float_multiplier_data_out_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_float_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_float_multiplier_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_float_multiplier_data_out_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_float_multiplier_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_float_multiplier_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_float_multiplier_data_out_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_float_multiplier_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_float_multiplier_data_out_k_enable = '1' or tensor_float_multiplier_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_float_multiplier_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_FLOAT_MULTIPLIER_SECOND_RUN when tensor_float_multiplier_ready = '1';

        end loop TENSOR_FLOAT_MULTIPLIER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_TENSOR_FLOAT_DIVIDER_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_TENSOR_FLOAT_DIVIDER_TEST                        ";
      -------------------------------------------------------------------

      -- DATA
      tensor_float_divider_size_i_in <= FOUR_CONTROL;
      tensor_float_divider_size_j_in <= FOUR_CONTROL;
      tensor_float_divider_size_k_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_TENSOR_FLOAT_DIVIDER_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_FLOAT_DIVIDER_CASE 0                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_float_divider_data_a_in <= ZERO_DATA;
        tensor_float_divider_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_FLOAT_DIVIDER_FIRST_RUN : loop

          if (tensor_float_divider_data_out_i_enable = '1' and tensor_float_divider_data_out_j_enable = '1' and tensor_float_divider_data_out_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_divider_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_divider_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_divider_data_a_in_i_enable <= '1';
            tensor_float_divider_data_a_in_j_enable <= '1';
            tensor_float_divider_data_a_in_k_enable <= '1';
            tensor_float_divider_data_b_in_i_enable <= '1';
            tensor_float_divider_data_b_in_j_enable <= '1';
            tensor_float_divider_data_b_in_k_enable <= '1';
          elsif (tensor_float_divider_data_out_i_enable = '1' and tensor_float_divider_data_out_j_enable = '1' and tensor_float_divider_data_out_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_divider_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_divider_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_divider_data_a_in_i_enable <= '1';
            tensor_float_divider_data_a_in_j_enable <= '1';
            tensor_float_divider_data_a_in_k_enable <= '1';
            tensor_float_divider_data_b_in_i_enable <= '1';
            tensor_float_divider_data_b_in_j_enable <= '1';
            tensor_float_divider_data_b_in_k_enable <= '1';
          elsif (tensor_float_divider_data_out_j_enable = '1' and tensor_float_divider_data_out_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_divider_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_divider_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_divider_data_a_in_j_enable <= '1';
            tensor_float_divider_data_a_in_k_enable <= '1';
            tensor_float_divider_data_b_in_j_enable <= '1';
            tensor_float_divider_data_b_in_k_enable <= '1';
          elsif (tensor_float_divider_data_out_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_divider_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_divider_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_divider_data_a_in_k_enable <= '1';
            tensor_float_divider_data_b_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_float_divider_data_a_in_i_enable <= '0';
            tensor_float_divider_data_a_in_j_enable <= '0';
            tensor_float_divider_data_a_in_k_enable <= '0';
            tensor_float_divider_data_b_in_i_enable <= '0';
            tensor_float_divider_data_b_in_j_enable <= '0';
            tensor_float_divider_data_b_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_float_divider_data_out_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_float_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_float_divider_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_float_divider_data_out_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_float_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_float_divider_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_float_divider_data_out_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_float_divider_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_float_divider_data_out_k_enable = '1' or tensor_float_divider_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_float_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_FLOAT_DIVIDER_FIRST_RUN when tensor_float_divider_ready = '1';

        end loop TENSOR_FLOAT_DIVIDER_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_TENSOR_FLOAT_DIVIDER_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_FLOAT_DIVIDER_CASE 1                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_float_divider_data_a_in <= ZERO_DATA;
        tensor_float_divider_data_b_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_FLOAT_DIVIDER_SECOND_RUN : loop

          if (tensor_float_divider_data_out_i_enable = '1' and tensor_float_divider_data_out_j_enable = '1' and tensor_float_divider_data_out_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_divider_data_a_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_divider_data_b_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_divider_data_a_in_i_enable <= '1';
            tensor_float_divider_data_a_in_j_enable <= '1';
            tensor_float_divider_data_a_in_k_enable <= '1';
            tensor_float_divider_data_b_in_i_enable <= '1';
            tensor_float_divider_data_b_in_j_enable <= '1';
            tensor_float_divider_data_b_in_k_enable <= '1';
          elsif (tensor_float_divider_data_out_i_enable = '1' and tensor_float_divider_data_out_j_enable = '1' and tensor_float_divider_data_out_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_divider_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_divider_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_divider_data_a_in_i_enable <= '1';
            tensor_float_divider_data_a_in_j_enable <= '1';
            tensor_float_divider_data_a_in_k_enable <= '1';
            tensor_float_divider_data_b_in_i_enable <= '1';
            tensor_float_divider_data_b_in_j_enable <= '1';
            tensor_float_divider_data_b_in_k_enable <= '1';
          elsif (tensor_float_divider_data_out_j_enable = '1' and tensor_float_divider_data_out_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_divider_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_divider_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_divider_data_a_in_j_enable <= '1';
            tensor_float_divider_data_a_in_k_enable <= '1';
            tensor_float_divider_data_b_in_j_enable <= '1';
            tensor_float_divider_data_b_in_k_enable <= '1';
          elsif (tensor_float_divider_data_out_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_float_divider_data_a_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));
            tensor_float_divider_data_b_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_float_divider_data_a_in_k_enable <= '1';
            tensor_float_divider_data_b_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_float_divider_data_a_in_i_enable <= '0';
            tensor_float_divider_data_a_in_j_enable <= '0';
            tensor_float_divider_data_a_in_k_enable <= '0';
            tensor_float_divider_data_b_in_i_enable <= '0';
            tensor_float_divider_data_b_in_j_enable <= '0';
            tensor_float_divider_data_b_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_float_divider_data_out_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_float_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_float_divider_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_float_divider_data_out_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_float_divider_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_float_divider_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_float_divider_data_out_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_float_divider_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_float_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_float_divider_data_out_k_enable = '1' or tensor_float_divider_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_float_divider_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_FLOAT_DIVIDER_SECOND_RUN when tensor_float_divider_ready = '1';

        end loop TENSOR_FLOAT_DIVIDER_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -- Signal completion of the test sequence.
    a_end_of_test : assert false
      report "END OF TEST"
      severity failure;

  end process p_main_test;

end architecture accelerator_float_stimulus_architecture;
