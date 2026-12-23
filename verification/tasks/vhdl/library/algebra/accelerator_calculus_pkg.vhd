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

-- Share calculus declarations across the design units.
package accelerator_calculus_pkg is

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
  signal stimulus_accelerator_vector_differentiation_test : boolean := false;
  signal stimulus_accelerator_vector_integration_test     : boolean := false;
  signal stimulus_accelerator_vector_softmax_test         : boolean := false;

  -- Select the accelerator vector differentiation case 0 and related cases.
  signal stimulus_accelerator_vector_differentiation_case_0 : boolean := false;
  signal stimulus_accelerator_vector_integration_case_0     : boolean := false;
  signal stimulus_accelerator_vector_softmax_case_0         : boolean := false;

  -- Select the accelerator vector differentiation case 1 and related cases.
  signal stimulus_accelerator_vector_differentiation_case_1 : boolean := false;
  signal stimulus_accelerator_vector_integration_case_1     : boolean := false;
  signal stimulus_accelerator_vector_softmax_case_1         : boolean := false;

  -- MATRIX-FUNCTIONALITY
  signal stimulus_accelerator_matrix_differentiation_test : boolean := false;
  signal stimulus_accelerator_matrix_integration_test     : boolean := false;
  signal stimulus_accelerator_matrix_softmax_test         : boolean := false;

  -- Select the accelerator matrix differentiation case 0 and related cases.
  signal stimulus_accelerator_matrix_differentiation_case_0 : boolean := false;
  signal stimulus_accelerator_matrix_integration_case_0     : boolean := false;
  signal stimulus_accelerator_matrix_softmax_case_0         : boolean := false;

  -- Select the accelerator matrix differentiation case 1 and related cases.
  signal stimulus_accelerator_matrix_differentiation_case_1 : boolean := false;
  signal stimulus_accelerator_matrix_integration_case_1     : boolean := false;
  signal stimulus_accelerator_matrix_softmax_case_1         : boolean := false;

  -- TENSOR-FUNCTIONALITY
  signal stimulus_accelerator_tensor_differentiation_test : boolean := false;
  signal stimulus_accelerator_tensor_integration_test     : boolean := false;
  signal stimulus_accelerator_tensor_softmax_test         : boolean := false;

  -- Select the accelerator tensor differentiation case 0 and related cases.
  signal stimulus_accelerator_tensor_differentiation_case_0 : boolean := false;
  signal stimulus_accelerator_tensor_integration_case_0     : boolean := false;
  signal stimulus_accelerator_tensor_softmax_case_0         : boolean := false;

  -- Select the accelerator tensor differentiation case 1 and related cases.
  signal stimulus_accelerator_tensor_differentiation_case_1 : boolean := false;
  signal stimulus_accelerator_tensor_integration_case_1     : boolean := false;
  signal stimulus_accelerator_tensor_softmax_case_1         : boolean := false;

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component accelerator_calculus_stimulus is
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
      -- Clock and reset for the calculus stimulus.
      clk : out   std_logic;
      rst : out   std_logic;

      -- VECTOR DIFFERENTIATION
      -- CONTROL
      -- Interface values for vector differentiation start.
      vector_differentiation_start : out   std_logic;
      vector_differentiation_ready : in    std_logic;

      -- Enable transfers on the vector differentiation data in path.
      vector_differentiation_data_in_enable : out   std_logic;

      -- Enable transfers on the vector differentiation data path.
      vector_differentiation_data_enable : in    std_logic;

      -- Enable transfers on the vector differentiation data output path.
      vector_differentiation_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector differentiation size in.
      vector_differentiation_size_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_differentiation_length_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_differentiation_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_differentiation_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR INTEGRATION
      -- CONTROL
      -- Interface values for vector integration start.
      vector_integration_start : out   std_logic;
      vector_integration_ready : in    std_logic;

      -- Enable transfers on the vector integration data in path.
      vector_integration_data_in_enable : out   std_logic;

      -- Enable transfers on the vector integration data path.
      vector_integration_data_enable : in    std_logic;

      -- Enable transfers on the vector integration data output path.
      vector_integration_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector integration size in.
      vector_integration_size_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_integration_length_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_integration_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_integration_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR SOFTMAX
      -- CONTROL
      -- Interface values for vector softmax start.
      vector_softmax_start : out   std_logic;
      vector_softmax_ready : in    std_logic;

      -- Enable transfers on the vector softmax data in path.
      vector_softmax_data_in_enable : out   std_logic;

      -- Enable transfers on the vector softmax data path.
      vector_softmax_data_enable : in    std_logic;

      -- Enable transfers on the vector softmax data output path.
      vector_softmax_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector softmax size in.
      vector_softmax_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_softmax_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_softmax_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX DIFFERENTIATION
      -- CONTROL
      -- Interface values for matrix differentiation start.
      matrix_differentiation_start : out   std_logic;
      matrix_differentiation_ready : in    std_logic;

      -- Interface value for matrix differentiation control.
      matrix_differentiation_control : out   std_logic;

      -- Enable transfers on the matrix differentiation data input i path.
      matrix_differentiation_data_in_i_enable : out   std_logic;
      matrix_differentiation_data_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix differentiation data i path.
      matrix_differentiation_data_i_enable : in    std_logic;
      matrix_differentiation_data_j_enable : in    std_logic;

      -- Enable transfers on the matrix differentiation data output i path.
      matrix_differentiation_data_out_i_enable : in    std_logic;
      matrix_differentiation_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix differentiation size i in.
      matrix_differentiation_size_i_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_differentiation_size_j_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_differentiation_length_i_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_differentiation_length_j_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_differentiation_data_in     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_differentiation_data_out    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX INTEGRATION
      -- CONTROL
      -- Interface values for matrix integration start.
      matrix_integration_start : out   std_logic;
      matrix_integration_ready : in    std_logic;

      -- Enable transfers on the matrix integration data input i path.
      matrix_integration_data_in_i_enable : out   std_logic;
      matrix_integration_data_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix integration data i path.
      matrix_integration_data_i_enable : in    std_logic;
      matrix_integration_data_j_enable : in    std_logic;

      -- Enable transfers on the matrix integration data output i path.
      matrix_integration_data_out_i_enable : in    std_logic;
      matrix_integration_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix integration size i in.
      matrix_integration_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_integration_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_integration_length_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_integration_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_integration_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX SOFTMAX
      -- CONTROL
      -- Interface values for matrix softmax start.
      matrix_softmax_start : out   std_logic;
      matrix_softmax_ready : in    std_logic;

      -- Enable transfers on the matrix softmax data input i path.
      matrix_softmax_data_in_i_enable : out   std_logic;
      matrix_softmax_data_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix softmax data i path.
      matrix_softmax_data_i_enable : in    std_logic;
      matrix_softmax_data_j_enable : in    std_logic;

      -- Enable transfers on the matrix softmax data output i path.
      matrix_softmax_data_out_i_enable : in    std_logic;
      matrix_softmax_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix softmax size i in.
      matrix_softmax_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_softmax_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_softmax_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_softmax_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- TENSOR DIFFERENTIATION
      -- CONTROL
      -- Interface values for tensor differentiation start.
      tensor_differentiation_start : out   std_logic;
      tensor_differentiation_ready : in    std_logic;

      -- Interface value for tensor differentiation control.
      tensor_differentiation_control : out   std_logic_vector(1 downto 0);

      -- Enable transfers on the tensor differentiation data input i path.
      tensor_differentiation_data_in_i_enable : out   std_logic;
      tensor_differentiation_data_in_j_enable : out   std_logic;
      tensor_differentiation_data_in_k_enable : out   std_logic;

      -- Enable transfers on the tensor differentiation data i path.
      tensor_differentiation_data_i_enable : in    std_logic;
      tensor_differentiation_data_j_enable : in    std_logic;
      tensor_differentiation_data_k_enable : in    std_logic;

      -- Enable transfers on the tensor differentiation data output i path.
      tensor_differentiation_data_out_i_enable : in    std_logic;
      tensor_differentiation_data_out_j_enable : in    std_logic;
      tensor_differentiation_data_out_k_enable : in    std_logic;

      -- DATA
      -- Interface values for tensor differentiation size i in.
      tensor_differentiation_size_i_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_differentiation_size_j_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_differentiation_size_k_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_differentiation_length_i_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_differentiation_length_j_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_differentiation_length_k_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_differentiation_data_in     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_differentiation_data_out    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- TENSOR INTEGRATION
      -- CONTROL
      -- Interface values for tensor integration start.
      tensor_integration_start : out   std_logic;
      tensor_integration_ready : in    std_logic;

      -- Enable transfers on the tensor integration data input i path.
      tensor_integration_data_in_i_enable : out   std_logic;
      tensor_integration_data_in_j_enable : out   std_logic;
      tensor_integration_data_in_k_enable : out   std_logic;

      -- Enable transfers on the tensor integration data i path.
      tensor_integration_data_i_enable : in    std_logic;
      tensor_integration_data_j_enable : in    std_logic;
      tensor_integration_data_k_enable : in    std_logic;

      -- Enable transfers on the tensor integration data output i path.
      tensor_integration_data_out_i_enable : in    std_logic;
      tensor_integration_data_out_j_enable : in    std_logic;
      tensor_integration_data_out_k_enable : in    std_logic;

      -- DATA
      -- Interface values for tensor integration size i in.
      tensor_integration_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_integration_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_integration_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_integration_length_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_integration_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_integration_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- TENSOR SOFTMAX
      -- CONTROL
      -- Interface values for tensor softmax start.
      tensor_softmax_start : out   std_logic;
      tensor_softmax_ready : in    std_logic;

      -- Enable transfers on the tensor softmax data input i path.
      tensor_softmax_data_in_i_enable : out   std_logic;
      tensor_softmax_data_in_j_enable : out   std_logic;
      tensor_softmax_data_in_k_enable : out   std_logic;

      -- Enable transfers on the tensor softmax data i path.
      tensor_softmax_data_i_enable : in    std_logic;
      tensor_softmax_data_j_enable : in    std_logic;
      tensor_softmax_data_k_enable : in    std_logic;

      -- Enable transfers on the tensor softmax data output i path.
      tensor_softmax_data_out_i_enable : in    std_logic;
      tensor_softmax_data_out_j_enable : in    std_logic;
      tensor_softmax_data_out_k_enable : in    std_logic;

      -- DATA
      -- Interface values for tensor softmax size i in.
      tensor_softmax_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_softmax_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_softmax_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_softmax_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_softmax_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

------------------------------------------------------------------------------
-- Functions
------------------------------------------------------------------------------

end package accelerator_calculus_pkg;
