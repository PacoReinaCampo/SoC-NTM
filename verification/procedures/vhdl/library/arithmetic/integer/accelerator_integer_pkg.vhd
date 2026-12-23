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

-- Share integer declarations across the design units.
package accelerator_integer_pkg is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- SYSTEM-SIZE

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- SYSTEM-SIZE
  constant X : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- x in 0 to X-1
  constant Y : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- y in 0 to Y-1
  constant N : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- j in 0 to N-1
  constant W : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- k in 0 to W-1
  constant L : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- l in 0 to L-1
  constant R : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- i in 0 to R-1

  -- Seeds
  -- Random generator seeds for tensor sample a.
  constant TENSOR_SAMPLE_A_SEED1 : integer := 1;
  constant TENSOR_SAMPLE_A_SEED2 : integer := 2;

  -- Random generator seeds for tensor sample b.
  constant TENSOR_SAMPLE_B_SEED1 : integer := 3;
  constant TENSOR_SAMPLE_B_SEED2 : integer := 4;

  -- Random generator seeds for matrix sample a.
  constant MATRIX_SAMPLE_A_SEED1 : integer := 5;
  constant MATRIX_SAMPLE_A_SEED2 : integer := 6;

  -- Random generator seeds for matrix sample b.
  constant MATRIX_SAMPLE_B_SEED1 : integer := 7;
  constant MATRIX_SAMPLE_B_SEED2 : integer := 8;

  -- Random generator seeds for vector sample a.
  constant VECTOR_SAMPLE_A_SEED1 : integer := 9;
  constant VECTOR_SAMPLE_A_SEED2 : integer := 10;

  -- Random generator seeds for vector sample b.
  constant VECTOR_SAMPLE_B_SEED1 : integer := 11;
  constant VECTOR_SAMPLE_B_SEED2 : integer := 12;

  -- Random generator seeds for scalar sample a.
  constant SCALAR_SAMPLE_A_SEED1 : integer := 13;
  constant SCALAR_SAMPLE_A_SEED2 : integer := 14;

  -- Random generator seeds for scalar sample b.
  constant SCALAR_SAMPLE_B_SEED1 : integer := 15;
  constant SCALAR_SAMPLE_B_SEED2 : integer := 16;

  -- Integer Buffer
  constant TENSOR_SAMPLE_A : tensor_buffer_t := tensor_randomness_generation(CONTROL_SIZE, CONTROL_SIZE, CONTROL_SIZE, TENSOR_SAMPLE_A_SEED1, TENSOR_SAMPLE_A_SEED2);
  constant TENSOR_SAMPLE_B : tensor_buffer_t := tensor_randomness_generation(CONTROL_SIZE, CONTROL_SIZE, CONTROL_SIZE, TENSOR_SAMPLE_A_SEED1, TENSOR_SAMPLE_A_SEED2);

  -- Reference data for matrix sample a.
  constant MATRIX_SAMPLE_A : matrix_buffer_t := matrix_randomness_generation(CONTROL_SIZE, CONTROL_SIZE, MATRIX_SAMPLE_A_SEED1, MATRIX_SAMPLE_A_SEED2);
  constant MATRIX_SAMPLE_B : matrix_buffer_t := matrix_randomness_generation(CONTROL_SIZE, CONTROL_SIZE, MATRIX_SAMPLE_A_SEED1, MATRIX_SAMPLE_A_SEED2);

  -- Reference data for vector sample a.
  constant VECTOR_SAMPLE_A : vector_buffer_t := vector_randomness_generation(CONTROL_SIZE, VECTOR_SAMPLE_A_SEED1, VECTOR_SAMPLE_A_SEED2);
  constant VECTOR_SAMPLE_B : vector_buffer_t := vector_randomness_generation(CONTROL_SIZE, VECTOR_SAMPLE_B_SEED1, VECTOR_SAMPLE_B_SEED2);

  -- Reference data for scalar sample a.
  constant SCALAR_SAMPLE_A : std_logic_vector(DATA_SIZE - 1 downto 0) := scalar_randomness_generation(SCALAR_SAMPLE_A_SEED1, SCALAR_SAMPLE_A_SEED2);
  constant SCALAR_SAMPLE_B : std_logic_vector(DATA_SIZE - 1 downto 0) := scalar_randomness_generation(SCALAR_SAMPLE_B_SEED1, SCALAR_SAMPLE_B_SEED2);

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Names of the active test and case for waveform inspection.
  signal monitor_test : string(70 downto 1) := "                                                                      ";
  signal monitor_case : string(70 downto 1) := "                                                                      ";

  -- SCALAR-FUNCTIONALITY
  signal stimulus_accelerator_scalar_integer_adder_test      : boolean := false;
  signal stimulus_accelerator_scalar_integer_multiplier_test : boolean := false;
  signal stimulus_accelerator_scalar_integer_divider_test    : boolean := false;

  -- Select the accelerator scalar integer adder case 0 and related cases.
  signal stimulus_accelerator_scalar_integer_adder_case_0      : boolean := false;
  signal stimulus_accelerator_scalar_integer_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_scalar_integer_divider_case_0    : boolean := false;

  -- Select the accelerator scalar integer adder case 1 and related cases.
  signal stimulus_accelerator_scalar_integer_adder_case_1      : boolean := false;
  signal stimulus_accelerator_scalar_integer_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_scalar_integer_divider_case_1    : boolean := false;

  -- VECTOR-FUNCTIONALITY
  signal stimulus_accelerator_vector_integer_adder_test      : boolean := false;
  signal stimulus_accelerator_vector_integer_multiplier_test : boolean := false;
  signal stimulus_accelerator_vector_integer_divider_test    : boolean := false;

  -- Select the accelerator vector integer adder case 0 and related cases.
  signal stimulus_accelerator_vector_integer_adder_case_0      : boolean := false;
  signal stimulus_accelerator_vector_integer_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_vector_integer_divider_case_0    : boolean := false;

  -- Select the accelerator vector integer adder case 1 and related cases.
  signal stimulus_accelerator_vector_integer_adder_case_1      : boolean := false;
  signal stimulus_accelerator_vector_integer_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_vector_integer_divider_case_1    : boolean := false;

  -- MATRIX-FUNCTIONALITY
  signal stimulus_accelerator_matrix_integer_adder_test      : boolean := false;
  signal stimulus_accelerator_matrix_integer_multiplier_test : boolean := false;
  signal stimulus_accelerator_matrix_integer_divider_test    : boolean := false;

  -- Select the accelerator matrix integer adder case 0 and related cases.
  signal stimulus_accelerator_matrix_integer_adder_case_0      : boolean := false;
  signal stimulus_accelerator_matrix_integer_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_matrix_integer_divider_case_0    : boolean := false;

  -- Select the accelerator matrix integer adder case 1 and related cases.
  signal stimulus_accelerator_matrix_integer_adder_case_1      : boolean := false;
  signal stimulus_accelerator_matrix_integer_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_matrix_integer_divider_case_1    : boolean := false;

  -- TENSOR-FUNCTIONALITY
  signal stimulus_accelerator_tensor_integer_adder_test      : boolean := false;
  signal stimulus_accelerator_tensor_integer_multiplier_test : boolean := false;
  signal stimulus_accelerator_tensor_integer_divider_test    : boolean := false;

  -- Select the accelerator tensor integer adder case 0 and related cases.
  signal stimulus_accelerator_tensor_integer_adder_case_0      : boolean := false;
  signal stimulus_accelerator_tensor_integer_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_tensor_integer_divider_case_0    : boolean := false;

  -- Select the accelerator tensor integer adder case 1 and related cases.
  signal stimulus_accelerator_tensor_integer_adder_case_1      : boolean := false;
  signal stimulus_accelerator_tensor_integer_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_tensor_integer_divider_case_1    : boolean := false;

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component accelerator_integer_stimulus is
    generic (
      -- SYSTEM-SIZE
      DATA_SIZE    : integer := 128;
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
      -- STIMULUS INTEGER SCALAR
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
      -- STIMULUS INTEGER VECTOR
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
      -- STIMULUS INTEGER MATRIX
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
      -- STIMULUS INTEGER TENSOR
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
  end component;

------------------------------------------------------------------------------
-- Functions
------------------------------------------------------------------------------

end package accelerator_integer_pkg;
