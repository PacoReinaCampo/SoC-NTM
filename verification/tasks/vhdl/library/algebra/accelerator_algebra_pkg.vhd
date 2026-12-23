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
  use work.accelerator_math_vhdl_pkg.all;

-- Share algebra declarations across the design units.
package accelerator_algebra_pkg is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- SYSTEM-SIZE
  constant CONTROL_T_SIZE : integer := 3;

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

  -- FLOATS
  -- Encoded positive floating-point test values.
  constant FLOAT_P_ZERO  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"0000000000000000";
  constant FLOAT_P_ONE   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"3FF199999999999A";
  constant FLOAT_P_TWO   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"400199999999999A";
  constant FLOAT_P_THREE : std_logic_vector(DATA_SIZE - 1 downto 0) := X"400A666666666666";
  constant FLOAT_P_FOUR  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"401199999999999A";
  constant FLOAT_P_FIVE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"4016000000000000";
  constant FLOAT_P_SIX   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"401A666666666666";
  constant FLOAT_P_SEVEN : std_logic_vector(DATA_SIZE - 1 downto 0) := X"401ECCCCCCCCCCCD";
  constant FLOAT_P_EIGHT : std_logic_vector(DATA_SIZE - 1 downto 0) := X"402199999999999A";
  constant FLOAT_P_NINE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"4023CCCCCCCCCCCD";
  constant FLOAT_P_INF   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"7FF0000000000000";

  -- Encoded negative floating-point test values.
  constant FLOAT_N_ZERO  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"8000000000000000";
  constant FLOAT_N_ONE   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"BFF199999999999A";
  constant FLOAT_N_TWO   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C00199999999999A";
  constant FLOAT_N_THREE : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C00A666666666666";
  constant FLOAT_N_FOUR  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C01199999999999A";
  constant FLOAT_N_FIVE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C016000000000000";
  constant FLOAT_N_SIX   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C01A666666666666";
  constant FLOAT_N_SEVEN : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C01ECCCCCCCCCCCD";
  constant FLOAT_N_EIGHT : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C02199999999999A";
  constant FLOAT_N_NINE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C023CCCCCCCCCCCD";
  constant FLOAT_N_INF   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"FFF0000000000000";

  -- Buffer
  -- Reference data for tensor sample a.
  constant TENSOR_SAMPLE_A : tensor_buffer_t := (((FLOAT_P_TWO, FLOAT_P_ONE, FLOAT_P_THREE, FLOAT_P_FOUR), (FLOAT_P_TWO, FLOAT_P_ONE, FLOAT_P_ONE, FLOAT_P_TWO), (FLOAT_P_NINE, FLOAT_P_ONE, FLOAT_P_FOUR, FLOAT_P_TWO), (FLOAT_P_ONE, FLOAT_P_SIX, FLOAT_P_ONE, FLOAT_P_TWO)), ((FLOAT_P_FOUR, FLOAT_P_NINE, FLOAT_P_FOUR, FLOAT_P_EIGHT), (FLOAT_P_TWO, FLOAT_P_TWO, FLOAT_P_ONE, FLOAT_P_ONE), (FLOAT_P_THREE, FLOAT_P_ONE, FLOAT_P_SIX, FLOAT_P_FIVE), (FLOAT_P_FOUR, FLOAT_P_FOUR, FLOAT_P_FIVE, FLOAT_P_EIGHT)), ((FLOAT_P_EIGHT, FLOAT_P_ONE, FLOAT_P_SIX, FLOAT_P_TWO), (FLOAT_P_EIGHT, FLOAT_P_FIVE, FLOAT_P_SIX, FLOAT_P_TWO), (FLOAT_P_NINE, FLOAT_P_ONE, FLOAT_P_FIVE, FLOAT_P_NINE), (FLOAT_P_ONE, FLOAT_P_FOUR, FLOAT_P_ONE, FLOAT_P_FOUR)), ((FLOAT_P_ONE, FLOAT_P_THREE, FLOAT_P_ONE, FLOAT_P_TWO), (FLOAT_P_EIGHT, FLOAT_P_FOUR, FLOAT_P_ONE, FLOAT_P_EIGHT), (FLOAT_P_FIVE, FLOAT_P_EIGHT, FLOAT_P_THREE, FLOAT_P_FOUR), (FLOAT_P_ONE, FLOAT_P_FOUR, FLOAT_N_THREE, FLOAT_P_EIGHT)));
  constant TENSOR_SAMPLE_B : tensor_buffer_t := (((FLOAT_P_TWO, FLOAT_P_FIVE, FLOAT_P_THREE, FLOAT_P_ONE), (FLOAT_P_ONE, FLOAT_P_FOUR, FLOAT_P_ONE, FLOAT_P_FOUR), (FLOAT_P_TWO, FLOAT_P_FOUR, FLOAT_P_NINE, FLOAT_P_EIGHT), (FLOAT_P_FOUR, FLOAT_P_TWO, FLOAT_P_ONE, FLOAT_P_TWO)), ((FLOAT_P_THREE, FLOAT_P_ONE, FLOAT_P_FIVE, FLOAT_P_SIX), (FLOAT_P_FIVE, FLOAT_P_FOUR, FLOAT_P_EIGHT, FLOAT_P_FOUR), (FLOAT_P_FOUR, FLOAT_P_FIVE, FLOAT_P_FOUR, FLOAT_P_ONE), (FLOAT_P_FIVE, FLOAT_P_SIX, FLOAT_P_EIGHT, FLOAT_P_FIVE)), ((FLOAT_P_EIGHT, FLOAT_P_NINE, FLOAT_P_ONE, FLOAT_P_FIVE), (FLOAT_P_ONE, FLOAT_P_TWO, FLOAT_P_SIX, FLOAT_P_ONE), (FLOAT_P_NINE, FLOAT_P_FOUR, FLOAT_P_EIGHT, FLOAT_P_ONE), (FLOAT_P_FIVE, FLOAT_P_FOUR, FLOAT_P_EIGHT, FLOAT_P_FOUR)), ((FLOAT_P_FIVE, FLOAT_P_FOUR, FLOAT_N_NINE, FLOAT_P_ONE), (FLOAT_P_THREE, FLOAT_P_EIGHT, FLOAT_P_FOUR, FLOAT_P_FOUR), (FLOAT_P_THREE, FLOAT_P_SIX, FLOAT_P_FOUR, FLOAT_P_SIX), (FLOAT_P_ONE, FLOAT_P_EIGHT, FLOAT_N_ONE, FLOAT_P_EIGHT)));

  -- Reference data for matrix sample a.
  constant MATRIX_SAMPLE_A : matrix_buffer_t := ((FLOAT_P_ONE, FLOAT_N_ONE, FLOAT_P_FOUR, FLOAT_P_ONE), (FLOAT_P_THREE, FLOAT_P_SIX, FLOAT_N_ONE, FLOAT_N_NINE), (FLOAT_P_SEVEN, FLOAT_P_FOUR, FLOAT_P_EIGHT, FLOAT_P_FOUR), (FLOAT_P_FIVE, FLOAT_P_SIX, FLOAT_P_THREE, FLOAT_P_NINE));
  constant MATRIX_SAMPLE_B : matrix_buffer_t := ((FLOAT_P_ONE, FLOAT_P_TWO, FLOAT_P_SEVEN, FLOAT_P_SIX), (FLOAT_P_FOUR, FLOAT_P_NINE, FLOAT_P_TWO, FLOAT_P_ONE), (FLOAT_P_ONE, FLOAT_P_FIVE, FLOAT_P_THREE, FLOAT_P_SIX), (FLOAT_P_EIGHT, FLOAT_P_FOUR, FLOAT_N_ONE, FLOAT_P_FOUR));

  -- Reference data for vector sample a.
  constant VECTOR_SAMPLE_A : vector_buffer_t := (FLOAT_P_FOUR, FLOAT_N_ONE, FLOAT_P_SEVEN, FLOAT_N_THREE);
  constant VECTOR_SAMPLE_B : vector_buffer_t := (FLOAT_P_THREE, FLOAT_P_SIX, FLOAT_N_NINE, FLOAT_N_ONE);

  -- Reference data for scalar sample a.
  constant SCALAR_SAMPLE_A : std_logic_vector(DATA_SIZE - 1 downto 0) := FLOAT_P_NINE;
  constant SCALAR_SAMPLE_B : std_logic_vector(DATA_SIZE - 1 downto 0) := FLOAT_N_FOUR;

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Names of the active test and case for waveform inspection.
  signal monitor_test : string(70 downto 1) := "                                                                      ";
  signal monitor_case : string(70 downto 1) := "                                                                      ";

  -- VECTOR-FUNCTIONALITY
  signal stimulus_accelerator_dot_product_test              : boolean := false;
  signal stimulus_accelerator_vector_convolution_test       : boolean := false;
  signal stimulus_accelerator_vector_cosine_similarity_test : boolean := false;
  signal stimulus_accelerator_vector_multiplication_test    : boolean := false;
  signal stimulus_accelerator_vector_summation_test         : boolean := false;
  signal stimulus_accelerator_vector_module_test            : boolean := false;

  -- Select the accelerator dot product case 0 and related cases.
  signal stimulus_accelerator_dot_product_case_0              : boolean := false;
  signal stimulus_accelerator_vector_convolution_case_0       : boolean := false;
  signal stimulus_accelerator_vector_cosine_similarity_case_0 : boolean := false;
  signal stimulus_accelerator_vector_multiplication_case_0    : boolean := false;
  signal stimulus_accelerator_vector_summation_case_0         : boolean := false;
  signal stimulus_accelerator_vector_module_case_0            : boolean := false;

  -- Select the accelerator dot product case 1 and related cases.
  signal stimulus_accelerator_dot_product_case_1              : boolean := false;
  signal stimulus_accelerator_vector_convolution_case_1       : boolean := false;
  signal stimulus_accelerator_vector_cosine_similarity_case_1 : boolean := false;
  signal stimulus_accelerator_vector_multiplication_case_1    : boolean := false;
  signal stimulus_accelerator_vector_summation_case_1         : boolean := false;
  signal stimulus_accelerator_vector_module_case_1            : boolean := false;

  -- MATRIX-FUNCTIONALITY
  signal stimulus_accelerator_matrix_convolution_test        : boolean := false;
  signal stimulus_accelerator_matrix_vector_convolution_test : boolean := false;
  signal stimulus_accelerator_matrix_inverse_test            : boolean := false;
  signal stimulus_accelerator_matrix_multiplication_test     : boolean := false;
  signal stimulus_accelerator_matrix_product_test            : boolean := false;
  signal stimulus_accelerator_matrix_vector_product_test     : boolean := false;
  signal stimulus_accelerator_matrix_summation_test          : boolean := false;
  signal stimulus_accelerator_matrix_transpose_test          : boolean := false;

  -- Select the accelerator matrix convolution case 0 and related cases.
  signal stimulus_accelerator_matrix_convolution_case_0        : boolean := false;
  signal stimulus_accelerator_matrix_vector_convolution_case_0 : boolean := false;
  signal stimulus_accelerator_matrix_inverse_case_0            : boolean := false;
  signal stimulus_accelerator_matrix_multiplication_case_0     : boolean := false;
  signal stimulus_accelerator_matrix_product_case_0            : boolean := false;
  signal stimulus_accelerator_matrix_vector_product_case_0     : boolean := false;
  signal stimulus_accelerator_matrix_summation_case_0          : boolean := false;
  signal stimulus_accelerator_matrix_transpose_case_0          : boolean := false;

  -- Select the accelerator matrix convolution case 1 and related cases.
  signal stimulus_accelerator_matrix_convolution_case_1        : boolean := false;
  signal stimulus_accelerator_matrix_vector_convolution_case_1 : boolean := false;
  signal stimulus_accelerator_matrix_inverse_case_1            : boolean := false;
  signal stimulus_accelerator_matrix_multiplication_case_1     : boolean := false;
  signal stimulus_accelerator_matrix_product_case_1            : boolean := false;
  signal stimulus_accelerator_matrix_vector_product_case_1     : boolean := false;
  signal stimulus_accelerator_matrix_summation_case_1          : boolean := false;
  signal stimulus_accelerator_matrix_transpose_case_1          : boolean := false;

  -- TENSOR-FUNCTIONALITY
  signal stimulus_accelerator_tensor_convolution_test        : boolean := false;
  signal stimulus_accelerator_tensor_matrix_convolution_test : boolean := false;
  signal stimulus_accelerator_tensor_inverse_test            : boolean := false;
  signal stimulus_accelerator_tensor_product_test            : boolean := false;
  signal stimulus_accelerator_tensor_matrix_product_test     : boolean := false;
  signal stimulus_accelerator_tensor_transpose_test          : boolean := false;

  -- Select the accelerator tensor convolution case 0 and related cases.
  signal stimulus_accelerator_tensor_convolution_case_0        : boolean := false;
  signal stimulus_accelerator_tensor_matrix_convolution_case_0 : boolean := false;
  signal stimulus_accelerator_tensor_inverse_case_0            : boolean := false;
  signal stimulus_accelerator_tensor_product_case_0            : boolean := false;
  signal stimulus_accelerator_tensor_matrix_product_case_0     : boolean := false;
  signal stimulus_accelerator_tensor_transpose_case_0          : boolean := false;

  -- Select the accelerator tensor convolution case 1 and related cases.
  signal stimulus_accelerator_tensor_convolution_case_1        : boolean := false;
  signal stimulus_accelerator_tensor_matrix_convolution_case_1 : boolean := false;
  signal stimulus_accelerator_tensor_inverse_case_1            : boolean := false;
  signal stimulus_accelerator_tensor_product_case_1            : boolean := false;
  signal stimulus_accelerator_tensor_matrix_product_case_1     : boolean := false;
  signal stimulus_accelerator_tensor_transpose_case_1          : boolean := false;

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component accelerator_algebra_stimulus is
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
      -- Clock and reset for the algebra stimulus.
      clk : out   std_logic;
      rst : out   std_logic;

      -- DOT PRODUCT
      -- CONTROL
      -- Interface values for dot product start.
      dot_product_start : out   std_logic;
      dot_product_ready : in    std_logic;

      -- Enable transfers on the dot product data a in path.
      dot_product_data_a_in_enable : out   std_logic;
      dot_product_data_b_in_enable : out   std_logic;

      -- Enable transfers on the dot product data output path.
      dot_product_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for dot product length in.
      dot_product_length_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      dot_product_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      dot_product_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      dot_product_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR CONVOLUTION
      -- CONTROL
      -- Interface values for vector convolution start.
      vector_convolution_start : out   std_logic;
      vector_convolution_ready : in    std_logic;

      -- Enable transfers on the vector convolution data a in path.
      vector_convolution_data_a_in_enable : out   std_logic;
      vector_convolution_data_b_in_enable : out   std_logic;

      -- Enable transfers on the vector convolution data path.
      vector_convolution_data_enable : in    std_logic;

      -- Enable transfers on the vector convolution data output path.
      vector_convolution_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector convolution length in.
      vector_convolution_length_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_convolution_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_convolution_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_convolution_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR COSINE_SIMILARITY
      -- CONTROL
      -- Interface values for vector cosine similarity start.
      vector_cosine_similarity_start : out   std_logic;
      vector_cosine_similarity_ready : in    std_logic;

      -- Enable transfers on the vector cosine similarity data a in path.
      vector_cosine_similarity_data_a_in_enable : out   std_logic;
      vector_cosine_similarity_data_b_in_enable : out   std_logic;

      -- Enable transfers on the vector cosine similarity data output path.
      vector_cosine_similarity_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector cosine similarity length in.
      vector_cosine_similarity_length_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_cosine_similarity_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_cosine_similarity_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_cosine_similarity_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR MULTIPLICATION
      -- CONTROL
      -- Interface values for vector multiplication start.
      vector_multiplication_start : out   std_logic;
      vector_multiplication_ready : in    std_logic;

      -- Enable transfers on the vector multiplication data input length path.
      vector_multiplication_data_in_length_enable : out   std_logic;
      vector_multiplication_data_in_enable        : out   std_logic;

      -- Enable transfers on the vector multiplication data length path.
      vector_multiplication_data_length_enable : in    std_logic;
      vector_multiplication_data_enable        : in    std_logic;

      -- Enable transfers on the vector multiplication data output path.
      vector_multiplication_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector multiplication size in.
      vector_multiplication_size_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_multiplication_length_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_multiplication_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_multiplication_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR SUMMATION
      -- CONTROL
      -- Interface values for vector summation start.
      vector_summation_start : out   std_logic;
      vector_summation_ready : in    std_logic;

      -- Enable transfers on the vector summation data input length path.
      vector_summation_data_in_length_enable : out   std_logic;
      vector_summation_data_in_enable        : out   std_logic;

      -- Enable transfers on the vector summation data length path.
      vector_summation_data_length_enable : in    std_logic;
      vector_summation_data_enable        : in    std_logic;

      -- Enable transfers on the vector summation data output path.
      vector_summation_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector summation size in.
      vector_summation_size_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_summation_length_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_summation_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_summation_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR MODULE
      -- CONTROL
      -- Interface values for vector module start.
      vector_module_start : out   std_logic;
      vector_module_ready : in    std_logic;

      -- Enable transfers on the vector module data in path.
      vector_module_data_in_enable : out   std_logic;

      -- Enable transfers on the vector module data path.
      vector_module_data_enable : in    std_logic;

      -- Enable transfers on the vector module data output path.
      vector_module_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector module length in.
      vector_module_length_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_module_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_module_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX CONVOLUTION
      -- CONTROL
      -- Interface values for matrix convolution start.
      matrix_convolution_start : out   std_logic;
      matrix_convolution_ready : in    std_logic;

      -- Enable transfers on the matrix convolution data a input i path.
      matrix_convolution_data_a_in_i_enable : out   std_logic;
      matrix_convolution_data_a_in_j_enable : out   std_logic;
      matrix_convolution_data_b_in_i_enable : out   std_logic;
      matrix_convolution_data_b_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix convolution data i path.
      matrix_convolution_data_i_enable : in    std_logic;
      matrix_convolution_data_j_enable : in    std_logic;

      -- Enable transfers on the matrix convolution data output i path.
      matrix_convolution_data_out_i_enable : in    std_logic;
      matrix_convolution_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix convolution size a i in.
      matrix_convolution_size_a_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_convolution_size_a_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_convolution_size_b_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_convolution_size_b_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_convolution_data_a_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_convolution_data_b_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_convolution_data_out    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX VECTOR CONVOLUTION
      -- CONTROL
      -- Interface values for matrix vector convolution start.
      matrix_vector_convolution_start : out   std_logic;
      matrix_vector_convolution_ready : in    std_logic;

      -- Enable transfers on the matrix vector convolution data a input i path.
      matrix_vector_convolution_data_a_in_i_enable : out   std_logic;
      matrix_vector_convolution_data_a_in_j_enable : out   std_logic;
      matrix_vector_convolution_data_b_in_enable   : out   std_logic;

      -- Enable transfers on the matrix vector convolution data i path.
      matrix_vector_convolution_data_i_enable : in    std_logic;
      matrix_vector_convolution_data_j_enable : in    std_logic;

      -- Enable transfers on the matrix vector convolution data output path.
      matrix_vector_convolution_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix vector convolution size a i in.
      matrix_vector_convolution_size_a_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_vector_convolution_size_a_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_vector_convolution_size_b_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_vector_convolution_data_a_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_vector_convolution_data_b_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_vector_convolution_data_out    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX INVERSE
      -- CONTROL
      -- Interface values for matrix inverse start.
      matrix_inverse_start : out   std_logic;
      matrix_inverse_ready : in    std_logic;

      -- Enable transfers on the matrix inverse data input i path.
      matrix_inverse_data_in_i_enable : out   std_logic;
      matrix_inverse_data_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix inverse data i path.
      matrix_inverse_data_i_enable : in    std_logic;
      matrix_inverse_data_j_enable : in    std_logic;

      -- Enable transfers on the matrix inverse data output i path.
      matrix_inverse_data_out_i_enable : in    std_logic;
      matrix_inverse_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix inverse size i in.
      matrix_inverse_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_inverse_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_inverse_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_inverse_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX MULTIPLICATION
      -- CONTROL
      -- Interface values for matrix multiplication start.
      matrix_multiplication_start : out   std_logic;
      matrix_multiplication_ready : in    std_logic;

      -- Enable transfers on the matrix multiplication data input length path.
      matrix_multiplication_data_in_length_enable : out   std_logic;
      matrix_multiplication_data_in_i_enable      : out   std_logic;
      matrix_multiplication_data_in_j_enable      : out   std_logic;

      -- Enable transfers on the matrix multiplication data length path.
      matrix_multiplication_data_length_enable : in    std_logic;
      matrix_multiplication_data_i_enable      : in    std_logic;
      matrix_multiplication_data_j_enable      : in    std_logic;

      -- Enable transfers on the matrix multiplication data output i path.
      matrix_multiplication_data_out_i_enable : in    std_logic;
      matrix_multiplication_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix multiplication size i in.
      matrix_multiplication_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_multiplication_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_multiplication_length_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_multiplication_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_multiplication_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX PRODUCT
      -- CONTROL
      -- Interface values for matrix product start.
      matrix_product_start : out   std_logic;
      matrix_product_ready : in    std_logic;

      -- Enable transfers on the matrix product data a input i path.
      matrix_product_data_a_in_i_enable : out   std_logic;
      matrix_product_data_a_in_j_enable : out   std_logic;
      matrix_product_data_b_in_i_enable : out   std_logic;
      matrix_product_data_b_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix product data i path.
      matrix_product_data_i_enable : in    std_logic;
      matrix_product_data_j_enable : in    std_logic;

      -- Enable transfers on the matrix product data output i path.
      matrix_product_data_out_i_enable : in    std_logic;
      matrix_product_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix product size a i in.
      matrix_product_size_a_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_product_size_a_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_product_size_b_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_product_size_b_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_product_data_a_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_product_data_b_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_product_data_out    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX VECTOR PRODUCT
      -- CONTROL
      -- Interface values for matrix vector product start.
      matrix_vector_product_start : out   std_logic;
      matrix_vector_product_ready : in    std_logic;

      -- Enable transfers on the matrix vector product data a input i path.
      matrix_vector_product_data_a_in_i_enable : out   std_logic;
      matrix_vector_product_data_a_in_j_enable : out   std_logic;
      matrix_vector_product_data_b_in_enable   : out   std_logic;

      -- Enable transfers on the matrix vector product data i path.
      matrix_vector_product_data_i_enable : in    std_logic;
      matrix_vector_product_data_j_enable : in    std_logic;

      -- Enable transfers on the matrix vector product data output path.
      matrix_vector_product_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix vector product size a i in.
      matrix_vector_product_size_a_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_vector_product_size_a_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_vector_product_size_b_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_vector_product_data_a_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_vector_product_data_b_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_vector_product_data_out    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX SUMMATION
      -- CONTROL
      -- Interface values for matrix summation start.
      matrix_summation_start : out   std_logic;
      matrix_summation_ready : in    std_logic;

      -- Enable transfers on the matrix summation data input length path.
      matrix_summation_data_in_length_enable : out   std_logic;
      matrix_summation_data_in_i_enable      : out   std_logic;
      matrix_summation_data_in_j_enable      : out   std_logic;

      -- Enable transfers on the matrix summation data length path.
      matrix_summation_data_length_enable : in    std_logic;
      matrix_summation_data_i_enable      : in    std_logic;
      matrix_summation_data_j_enable      : in    std_logic;

      -- Enable transfers on the matrix summation data output i path.
      matrix_summation_data_out_i_enable : in    std_logic;
      matrix_summation_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix summation size i in.
      matrix_summation_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_summation_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_summation_length_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_summation_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_summation_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX TRANSPOSE
      -- CONTROL
      -- Interface values for matrix transpose start.
      matrix_transpose_start : out   std_logic;
      matrix_transpose_ready : in    std_logic;

      -- Enable transfers on the matrix transpose data input i path.
      matrix_transpose_data_in_i_enable : out   std_logic;
      matrix_transpose_data_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix transpose data i path.
      matrix_transpose_data_i_enable : in    std_logic;
      matrix_transpose_data_j_enable : in    std_logic;

      -- Enable transfers on the matrix transpose data output i path.
      matrix_transpose_data_out_i_enable : in    std_logic;
      matrix_transpose_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix transpose size i in.
      matrix_transpose_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_transpose_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_transpose_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_transpose_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- TENSOR CONVOLUTION
      -- CONTROL
      -- Interface values for tensor convolution start.
      tensor_convolution_start : out   std_logic;
      tensor_convolution_ready : in    std_logic;

      -- Enable transfers on the tensor convolution data a input i path.
      tensor_convolution_data_a_in_i_enable : out   std_logic;
      tensor_convolution_data_a_in_j_enable : out   std_logic;
      tensor_convolution_data_a_in_k_enable : out   std_logic;
      tensor_convolution_data_b_in_i_enable : out   std_logic;
      tensor_convolution_data_b_in_j_enable : out   std_logic;
      tensor_convolution_data_b_in_k_enable : out   std_logic;

      -- Enable transfers on the tensor convolution data i path.
      tensor_convolution_data_i_enable : in    std_logic;
      tensor_convolution_data_j_enable : in    std_logic;
      tensor_convolution_data_k_enable : in    std_logic;

      -- Enable transfers on the tensor convolution data output i path.
      tensor_convolution_data_out_i_enable : in    std_logic;
      tensor_convolution_data_out_j_enable : in    std_logic;
      tensor_convolution_data_out_k_enable : in    std_logic;

      -- DATA
      -- Interface values for tensor convolution size a i in.
      tensor_convolution_size_a_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_convolution_size_a_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_convolution_size_a_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_convolution_size_b_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_convolution_size_b_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_convolution_size_b_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_convolution_data_a_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_convolution_data_b_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_convolution_data_out    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- TENSOR MATRIX CONVOLUTION
      -- CONTROL
      -- Interface values for tensor matrix convolution start.
      tensor_matrix_convolution_start : out   std_logic;
      tensor_matrix_convolution_ready : in    std_logic;

      -- Enable transfers on the tensor matrix convolution data a input i path.
      tensor_matrix_convolution_data_a_in_i_enable : out   std_logic;
      tensor_matrix_convolution_data_a_in_j_enable : out   std_logic;
      tensor_matrix_convolution_data_a_in_k_enable : out   std_logic;
      tensor_matrix_convolution_data_b_in_i_enable : out   std_logic;
      tensor_matrix_convolution_data_b_in_j_enable : out   std_logic;

      -- Enable transfers on the tensor matrix convolution data i path.
      tensor_matrix_convolution_data_i_enable : in    std_logic;
      tensor_matrix_convolution_data_j_enable : in    std_logic;
      tensor_matrix_convolution_data_k_enable : in    std_logic;

      -- Enable transfers on the tensor matrix convolution data output i path.
      tensor_matrix_convolution_data_out_i_enable : in    std_logic;
      tensor_matrix_convolution_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for tensor matrix convolution size a i in.
      tensor_matrix_convolution_size_a_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_matrix_convolution_size_a_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_matrix_convolution_size_a_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_matrix_convolution_size_b_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_matrix_convolution_size_b_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_matrix_convolution_data_a_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_matrix_convolution_data_b_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_matrix_convolution_data_out    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- TENSOR INVERSE
      -- CONTROL
      -- Interface values for tensor inverse start.
      tensor_inverse_start : out   std_logic;
      tensor_inverse_ready : in    std_logic;

      -- Enable transfers on the tensor inverse data input i path.
      tensor_inverse_data_in_i_enable : out   std_logic;
      tensor_inverse_data_in_j_enable : out   std_logic;
      tensor_inverse_data_in_k_enable : out   std_logic;

      -- Enable transfers on the tensor inverse data i path.
      tensor_inverse_data_i_enable : in    std_logic;
      tensor_inverse_data_j_enable : in    std_logic;
      tensor_inverse_data_k_enable : in    std_logic;

      -- Enable transfers on the tensor inverse data output i path.
      tensor_inverse_data_out_i_enable : in    std_logic;
      tensor_inverse_data_out_j_enable : in    std_logic;
      tensor_inverse_data_out_k_enable : in    std_logic;

      -- DATA
      -- Interface values for tensor inverse size i in.
      tensor_inverse_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_inverse_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_inverse_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_inverse_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_inverse_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- TENSOR PRODUCT
      -- CONTROL
      -- Interface values for tensor product start.
      tensor_product_start : out   std_logic;
      tensor_product_ready : in    std_logic;

      -- Enable transfers on the tensor product data a input i path.
      tensor_product_data_a_in_i_enable : out   std_logic;
      tensor_product_data_a_in_j_enable : out   std_logic;
      tensor_product_data_a_in_k_enable : out   std_logic;
      tensor_product_data_b_in_i_enable : out   std_logic;
      tensor_product_data_b_in_j_enable : out   std_logic;
      tensor_product_data_b_in_k_enable : out   std_logic;

      -- Enable transfers on the tensor product data i path.
      tensor_product_data_i_enable : in    std_logic;
      tensor_product_data_j_enable : in    std_logic;
      tensor_product_data_k_enable : in    std_logic;

      -- Enable transfers on the tensor product data output i path.
      tensor_product_data_out_i_enable : in    std_logic;
      tensor_product_data_out_j_enable : in    std_logic;
      tensor_product_data_out_k_enable : in    std_logic;

      -- DATA
      -- Interface values for tensor product size a i in.
      tensor_product_size_a_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_product_size_a_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_product_size_a_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_product_size_b_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_product_size_b_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_product_size_b_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_product_data_a_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_product_data_b_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_product_data_out    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- TENSOR MATRIX PRODUCT
      -- CONTROL
      -- Interface values for tensor matrix product start.
      tensor_matrix_product_start : out   std_logic;
      tensor_matrix_product_ready : in    std_logic;

      -- Enable transfers on the tensor matrix product data a input i path.
      tensor_matrix_product_data_a_in_i_enable : out   std_logic;
      tensor_matrix_product_data_a_in_j_enable : out   std_logic;
      tensor_matrix_product_data_a_in_k_enable : out   std_logic;
      tensor_matrix_product_data_b_in_i_enable : out   std_logic;
      tensor_matrix_product_data_b_in_j_enable : out   std_logic;

      -- Enable transfers on the tensor matrix product data i path.
      tensor_matrix_product_data_i_enable : in    std_logic;
      tensor_matrix_product_data_j_enable : in    std_logic;
      tensor_matrix_product_data_k_enable : in    std_logic;

      -- Enable transfers on the tensor matrix product data output i path.
      tensor_matrix_product_data_out_i_enable : in    std_logic;
      tensor_matrix_product_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for tensor matrix product size a i in.
      tensor_matrix_product_size_a_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_matrix_product_size_a_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_matrix_product_size_a_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_matrix_product_size_b_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_matrix_product_size_b_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_matrix_product_data_a_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_matrix_product_data_b_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_matrix_product_data_out    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- TENSOR TRANSPOSE
      -- CONTROL
      -- Interface values for tensor transpose start.
      tensor_transpose_start : out   std_logic;
      tensor_transpose_ready : in    std_logic;

      -- Enable transfers on the tensor transpose data input i path.
      tensor_transpose_data_in_i_enable : out   std_logic;
      tensor_transpose_data_in_j_enable : out   std_logic;
      tensor_transpose_data_in_k_enable : out   std_logic;

      -- Enable transfers on the tensor transpose data i path.
      tensor_transpose_data_i_enable : in    std_logic;
      tensor_transpose_data_j_enable : in    std_logic;
      tensor_transpose_data_k_enable : in    std_logic;

      -- Enable transfers on the tensor transpose data output i path.
      tensor_transpose_data_out_i_enable : in    std_logic;
      tensor_transpose_data_out_j_enable : in    std_logic;
      tensor_transpose_data_out_k_enable : in    std_logic;

      -- DATA
      -- Interface values for tensor transpose size i in.
      tensor_transpose_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_transpose_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_transpose_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_transpose_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_transpose_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

------------------------------------------------------------------------------
-- Functions
------------------------------------------------------------------------------

end package accelerator_algebra_pkg;
