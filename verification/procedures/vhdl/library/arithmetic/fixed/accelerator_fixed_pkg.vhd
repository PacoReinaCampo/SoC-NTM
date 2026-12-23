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

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.accelerator_arithmetic_vhdl_pkg.all;

-- Share fixed declarations across the design units.
package accelerator_fixed_pkg is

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

  -- Fixed Buffer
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
  signal stimulus_accelerator_scalar_adder_test      : boolean := false;
  signal stimulus_accelerator_scalar_multiplier_test : boolean := false;
  signal stimulus_accelerator_scalar_divider_test    : boolean := false;

  -- Select the accelerator scalar fixed adder and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_test      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_test : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_test    : boolean := false;

  -- Select the accelerator scalar fixed adder case 0 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_0      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_0    : boolean := false;

  -- Select the accelerator scalar fixed adder case 1 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_1      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_1    : boolean := false;

  -- VECTOR-FUNCTIONALITY
  signal stimulus_accelerator_vector_fixed_adder_test      : boolean := false;
  signal stimulus_accelerator_vector_fixed_multiplier_test : boolean := false;
  signal stimulus_accelerator_vector_fixed_divider_test    : boolean := false;

  -- Select the accelerator vector fixed adder case 0 and related cases.
  signal stimulus_accelerator_vector_fixed_adder_case_0      : boolean := false;
  signal stimulus_accelerator_vector_fixed_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_vector_fixed_divider_case_0    : boolean := false;

  -- Select the accelerator vector fixed adder case 1 and related cases.
  signal stimulus_accelerator_vector_fixed_adder_case_1      : boolean := false;
  signal stimulus_accelerator_vector_fixed_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_vector_fixed_divider_case_1    : boolean := false;

  -- MATRIX-FUNCTIONALITY
  signal stimulus_accelerator_matrix_fixed_adder_test      : boolean := false;
  signal stimulus_accelerator_matrix_fixed_multiplier_test : boolean := false;
  signal stimulus_accelerator_matrix_fixed_divider_test    : boolean := false;

  -- Select the accelerator matrix fixed adder case 0 and related cases.
  signal stimulus_accelerator_matrix_fixed_adder_case_0      : boolean := false;
  signal stimulus_accelerator_matrix_fixed_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_matrix_fixed_divider_case_0    : boolean := false;

  -- Select the accelerator matrix fixed adder case 1 and related cases.
  signal stimulus_accelerator_matrix_fixed_adder_case_1      : boolean := false;
  signal stimulus_accelerator_matrix_fixed_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_matrix_fixed_divider_case_1    : boolean := false;

  -- TENSOR-FUNCTIONALITY
  signal stimulus_accelerator_tensor_fixed_adder_test      : boolean := false;
  signal stimulus_accelerator_tensor_fixed_multiplier_test : boolean := false;
  signal stimulus_accelerator_tensor_fixed_divider_test    : boolean := false;

  -- Select the accelerator tensor fixed adder case 0 and related cases.
  signal stimulus_accelerator_tensor_fixed_adder_case_0      : boolean := false;
  signal stimulus_accelerator_tensor_fixed_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_tensor_fixed_divider_case_0    : boolean := false;

  -- Select the accelerator tensor fixed adder case 1 and related cases.
  signal stimulus_accelerator_tensor_fixed_adder_case_1      : boolean := false;
  signal stimulus_accelerator_tensor_fixed_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_tensor_fixed_divider_case_1    : boolean := false;

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component accelerator_fixed_stimulus is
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
      -- Clock and reset for the fixed stimulus.
      clk : out   std_logic;
      rst : out   std_logic;

      ------------------------------------------------------------------------------
      -- STIMULUS SCALAR FIXED
      ------------------------------------------------------------------------------

      -- SCALAR FIXED ADDER
      -- CONTROL
      -- Interface values for scalar fixed adder start.
      scalar_fixed_adder_start : out   std_logic;
      scalar_fixed_adder_ready : in    std_logic;

      -- Interface value for scalar fixed adder operation.
      scalar_fixed_adder_operation : out   std_logic;

      -- DATA
      -- Interface values for scalar fixed adder data a in.
      scalar_fixed_adder_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_fixed_adder_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_fixed_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_fixed_adder_overflow_out : in    std_logic;

      -- SCALAR FIXED MULTIPLIER
      -- CONTROL
      -- Interface values for scalar fixed multiplier start.
      scalar_fixed_multiplier_start : out   std_logic;
      scalar_fixed_multiplier_ready : in    std_logic;

      -- DATA
      -- Interface values for scalar fixed multiplier data a in.
      scalar_fixed_multiplier_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_fixed_multiplier_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_fixed_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_fixed_multiplier_overflow_out : in    std_logic;

      -- SCALAR FIXED DIVIDER
      -- CONTROL
      -- Interface values for scalar fixed divider start.
      scalar_fixed_divider_start : out   std_logic;
      scalar_fixed_divider_ready : in    std_logic;

      -- DATA
      -- Interface values for scalar fixed divider data a in.
      scalar_fixed_divider_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_fixed_divider_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_fixed_divider_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_fixed_divider_overflow_out : in    std_logic;

      ------------------------------------------------------------------------------
      -- STIMULUS VECTOR FIXED
      ------------------------------------------------------------------------------

      -- VECTOR FIXED ADDER
      -- CONTROL
      -- Interface values for vector fixed adder start.
      vector_fixed_adder_start : out   std_logic;
      vector_fixed_adder_ready : in    std_logic;

      -- Interface value for vector fixed adder operation.
      vector_fixed_adder_operation : out   std_logic;

      -- Enable transfers on the vector fixed adder data a in path.
      vector_fixed_adder_data_a_in_enable : out   std_logic;
      vector_fixed_adder_data_b_in_enable : out   std_logic;

      -- Enable transfers on the vector fixed adder data output path.
      vector_fixed_adder_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector fixed adder size in.
      vector_fixed_adder_size_in      : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_fixed_adder_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_fixed_adder_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_fixed_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_fixed_adder_overflow_out : in    std_logic;

      -- VECTOR FIXED MULTIPLIER
      -- CONTROL
      -- Interface values for vector fixed multiplier start.
      vector_fixed_multiplier_start : out   std_logic;
      vector_fixed_multiplier_ready : in    std_logic;

      -- Enable transfers on the vector fixed multiplier data a in path.
      vector_fixed_multiplier_data_a_in_enable : out   std_logic;
      vector_fixed_multiplier_data_b_in_enable : out   std_logic;

      -- Enable transfers on the vector fixed multiplier data output path.
      vector_fixed_multiplier_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector fixed multiplier size in.
      vector_fixed_multiplier_size_in      : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_fixed_multiplier_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_fixed_multiplier_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_fixed_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_fixed_multiplier_overflow_out : in    std_logic;

      -- VECTOR FIXED DIVIDER
      -- CONTROL
      -- Interface values for vector fixed divider start.
      vector_fixed_divider_start : out   std_logic;
      vector_fixed_divider_ready : in    std_logic;

      -- Enable transfers on the vector fixed divider data a in path.
      vector_fixed_divider_data_a_in_enable : out   std_logic;
      vector_fixed_divider_data_b_in_enable : out   std_logic;

      -- Enable transfers on the vector fixed divider data output path.
      vector_fixed_divider_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector fixed divider size in.
      vector_fixed_divider_size_in      : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_fixed_divider_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_fixed_divider_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_fixed_divider_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_fixed_divider_overflow_out : in    std_logic;

      ------------------------------------------------------------------------------
      -- STIMULUS MATRIX FIXED
      ------------------------------------------------------------------------------

      -- MATRIX FIXED ADDER
      -- CONTROL
      -- Interface values for matrix fixed adder start.
      matrix_fixed_adder_start : out   std_logic;
      matrix_fixed_adder_ready : in    std_logic;

      -- Interface value for matrix fixed adder operation.
      matrix_fixed_adder_operation : out   std_logic;

      -- Enable transfers on the matrix fixed adder data a input i path.
      matrix_fixed_adder_data_a_in_i_enable : out   std_logic;
      matrix_fixed_adder_data_a_in_j_enable : out   std_logic;
      matrix_fixed_adder_data_b_in_i_enable : out   std_logic;
      matrix_fixed_adder_data_b_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix fixed adder data output i path.
      matrix_fixed_adder_data_out_i_enable : in    std_logic;
      matrix_fixed_adder_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix fixed adder size i in.
      matrix_fixed_adder_size_i_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_fixed_adder_size_j_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_fixed_adder_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_fixed_adder_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_fixed_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_fixed_adder_overflow_out : in    std_logic;

      -- MATRIX FIXED MULTIPLIER
      -- CONTROL
      -- Interface values for matrix fixed multiplier start.
      matrix_fixed_multiplier_start : out   std_logic;
      matrix_fixed_multiplier_ready : in    std_logic;

      -- Enable transfers on the matrix fixed multiplier data a input i path.
      matrix_fixed_multiplier_data_a_in_i_enable : out   std_logic;
      matrix_fixed_multiplier_data_a_in_j_enable : out   std_logic;
      matrix_fixed_multiplier_data_b_in_i_enable : out   std_logic;
      matrix_fixed_multiplier_data_b_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix fixed multiplier data output i path.
      matrix_fixed_multiplier_data_out_i_enable : in    std_logic;
      matrix_fixed_multiplier_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix fixed multiplier size i in.
      matrix_fixed_multiplier_size_i_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_fixed_multiplier_size_j_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_fixed_multiplier_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_fixed_multiplier_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_fixed_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_fixed_multiplier_overflow_out : in    std_logic;

      -- MATRIX FIXED DIVIDER
      -- CONTROL
      -- Interface values for matrix fixed divider start.
      matrix_fixed_divider_start : out   std_logic;
      matrix_fixed_divider_ready : in    std_logic;

      -- Enable transfers on the matrix fixed divider data a input i path.
      matrix_fixed_divider_data_a_in_i_enable : out   std_logic;
      matrix_fixed_divider_data_a_in_j_enable : out   std_logic;
      matrix_fixed_divider_data_b_in_i_enable : out   std_logic;
      matrix_fixed_divider_data_b_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix fixed divider data output i path.
      matrix_fixed_divider_data_out_i_enable : in    std_logic;
      matrix_fixed_divider_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix fixed divider size i in.
      matrix_fixed_divider_size_i_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_fixed_divider_size_j_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_fixed_divider_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_fixed_divider_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_fixed_divider_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_fixed_divider_overflow_out : in    std_logic;

      ------------------------------------------------------------------------------
      -- STIMULUS TENSOR FIXED
      ------------------------------------------------------------------------------

      -- TENSOR ADDER
      -- CONTROL
      -- Interface values for tensor fixed adder start.
      tensor_fixed_adder_start : out   std_logic;
      tensor_fixed_adder_ready : in    std_logic;

      -- Interface value for tensor fixed adder operation.
      tensor_fixed_adder_operation : out   std_logic;

      -- Enable transfers on the tensor fixed adder data a input i path.
      tensor_fixed_adder_data_a_in_i_enable : out   std_logic;
      tensor_fixed_adder_data_a_in_j_enable : out   std_logic;
      tensor_fixed_adder_data_a_in_k_enable : out   std_logic;
      tensor_fixed_adder_data_b_in_i_enable : out   std_logic;
      tensor_fixed_adder_data_b_in_j_enable : out   std_logic;
      tensor_fixed_adder_data_b_in_k_enable : out   std_logic;

      -- Enable transfers on the tensor fixed adder data output i path.
      tensor_fixed_adder_data_out_i_enable : in    std_logic;
      tensor_fixed_adder_data_out_j_enable : in    std_logic;
      tensor_fixed_adder_data_out_k_enable : in    std_logic;

      -- DATA
      -- Interface values for tensor fixed adder size i in.
      tensor_fixed_adder_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_fixed_adder_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_fixed_adder_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_fixed_adder_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_fixed_adder_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface values for tensor fixed adder data output.
      tensor_fixed_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_fixed_adder_overflow_out : in    std_logic;

      -- TENSOR MULTIPLIER
      -- CONTROL
      -- Interface values for tensor fixed multiplier start.
      tensor_fixed_multiplier_start : out   std_logic;
      tensor_fixed_multiplier_ready : in    std_logic;

      -- Enable transfers on the tensor fixed multiplier data a input i path.
      tensor_fixed_multiplier_data_a_in_i_enable : out   std_logic;
      tensor_fixed_multiplier_data_a_in_j_enable : out   std_logic;
      tensor_fixed_multiplier_data_a_in_k_enable : out   std_logic;
      tensor_fixed_multiplier_data_b_in_i_enable : out   std_logic;
      tensor_fixed_multiplier_data_b_in_j_enable : out   std_logic;
      tensor_fixed_multiplier_data_b_in_k_enable : out   std_logic;

      -- Enable transfers on the tensor fixed multiplier data output i path.
      tensor_fixed_multiplier_data_out_i_enable : in    std_logic;
      tensor_fixed_multiplier_data_out_j_enable : in    std_logic;
      tensor_fixed_multiplier_data_out_k_enable : in    std_logic;

      -- DATA
      -- Interface values for tensor fixed multiplier size i in.
      tensor_fixed_multiplier_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_fixed_multiplier_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_fixed_multiplier_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_fixed_multiplier_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_fixed_multiplier_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface values for tensor fixed multiplier data output.
      tensor_fixed_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_fixed_multiplier_overflow_out : in    std_logic;

      -- TENSOR DIVIDER
      -- CONTROL
      -- Interface values for tensor fixed divider start.
      tensor_fixed_divider_start : out   std_logic;
      tensor_fixed_divider_ready : in    std_logic;

      -- Enable transfers on the tensor fixed divider data a input i path.
      tensor_fixed_divider_data_a_in_i_enable : out   std_logic;
      tensor_fixed_divider_data_a_in_j_enable : out   std_logic;
      tensor_fixed_divider_data_a_in_k_enable : out   std_logic;
      tensor_fixed_divider_data_b_in_i_enable : out   std_logic;
      tensor_fixed_divider_data_b_in_j_enable : out   std_logic;
      tensor_fixed_divider_data_b_in_k_enable : out   std_logic;

      -- Enable transfers on the tensor fixed divider data output i path.
      tensor_fixed_divider_data_out_i_enable : in    std_logic;
      tensor_fixed_divider_data_out_j_enable : in    std_logic;
      tensor_fixed_divider_data_out_k_enable : in    std_logic;

      -- DATA
      -- Interface values for tensor fixed divider size i in.
      tensor_fixed_divider_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_fixed_divider_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_fixed_divider_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_fixed_divider_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_fixed_divider_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface values for tensor fixed divider data output.
      tensor_fixed_divider_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_fixed_divider_overflow_out : in    std_logic
    );
  end component;

------------------------------------------------------------------------------
-- Functions
------------------------------------------------------------------------------

end package accelerator_fixed_pkg;
