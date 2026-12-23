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

-- Share function declarations across the design units.
package accelerator_function_pkg is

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

  -- SCALAR-FUNCTIONALITY
  signal stimulus_accelerator_scalar_logistic_test : boolean := false;
  signal stimulus_accelerator_scalar_oneplus_test  : boolean := false;

  -- Select the accelerator scalar logistic case 0 and related cases.
  signal stimulus_accelerator_scalar_logistic_case_0 : boolean := false;
  signal stimulus_accelerator_scalar_oneplus_case_0  : boolean := false;

  -- Select the accelerator scalar logistic case 1 and related cases.
  signal stimulus_accelerator_scalar_logistic_case_1 : boolean := false;
  signal stimulus_accelerator_scalar_oneplus_case_1  : boolean := false;

  -- VECTOR-FUNCTIONALITY
  signal stimulus_accelerator_vector_logistic_test : boolean := false;
  signal stimulus_accelerator_vector_oneplus_test  : boolean := false;

  -- Select the accelerator vector logistic case 0 and related cases.
  signal stimulus_accelerator_vector_logistic_case_0 : boolean := false;
  signal stimulus_accelerator_vector_oneplus_case_0  : boolean := false;

  -- Select the accelerator vector logistic case 1 and related cases.
  signal stimulus_accelerator_vector_logistic_case_1 : boolean := false;
  signal stimulus_accelerator_vector_oneplus_case_1  : boolean := false;

  -- MATRIX-FUNCTIONALITY
  signal stimulus_accelerator_matrix_logistic_test : boolean := false;
  signal stimulus_accelerator_matrix_oneplus_test  : boolean := false;

  -- Select the accelerator matrix logistic case 0 and related cases.
  signal stimulus_accelerator_matrix_logistic_case_0 : boolean := false;
  signal stimulus_accelerator_matrix_oneplus_case_0  : boolean := false;

  -- Select the accelerator matrix logistic case 1 and related cases.
  signal stimulus_accelerator_matrix_logistic_case_1 : boolean := false;
  signal stimulus_accelerator_matrix_oneplus_case_1  : boolean := false;

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component accelerator_function_stimulus is
    generic (
      -- SYSTEM-SIZE
      DATA_SIZE    : integer := 128;
      CONTROL_SIZE : integer := 4;

      X : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- x out 0 to X-1
      Y : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- y out 0 to Y-1
      N : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- j out 0 to N-1
      W : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- k out 0 to W-1
      L : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- l out 0 to L-1
      R : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE))  -- i out 0 to R-1
    );
    port (
      -- GLOBAL
      -- Clock and reset for the function stimulus.
      clk : out   std_logic;
      rst : out   std_logic;

      ------------------------------------------------------------------------------
      -- STIMULUS SCALAR
      ------------------------------------------------------------------------------

      -- SCALAR LOGISTIC
      -- CONTROL
      -- Interface values for scalar logistic start.
      scalar_logistic_start : out   std_logic;
      scalar_logistic_ready : in    std_logic;

      -- DATA
      -- Interface values for scalar logistic data in.
      scalar_logistic_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_logistic_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- SCALAR ONEPLUS
      -- CONTROL
      -- Interface values for scalar oneplus start.
      scalar_oneplus_start : out   std_logic;
      scalar_oneplus_ready : in    std_logic;

      -- DATA
      -- Interface values for scalar oneplus data in.
      scalar_oneplus_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_oneplus_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      ------------------------------------------------------------------------------
      -- STIMULUS VECTOR
      ------------------------------------------------------------------------------

      -- VECTOR LOGISTIC
      -- CONTROL
      -- Interface values for vector logistic start.
      vector_logistic_start : out   std_logic;
      vector_logistic_ready : in    std_logic;

      -- Enable transfers on the vector logistic data in path.
      vector_logistic_data_in_enable : out   std_logic;

      -- Enable transfers on the vector logistic data output path.
      vector_logistic_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector logistic size in.
      vector_logistic_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_logistic_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_logistic_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR ONEPLUS
      -- CONTROL
      -- Interface values for vector oneplus start.
      vector_oneplus_start : out   std_logic;
      vector_oneplus_ready : in    std_logic;

      -- Enable transfers on the vector oneplus data in path.
      vector_oneplus_data_in_enable : out   std_logic;

      -- Enable transfers on the vector oneplus data output path.
      vector_oneplus_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector oneplus size in.
      vector_oneplus_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_oneplus_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_oneplus_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      ------------------------------------------------------------------------------
      -- STIMULUS MATRIX
      ------------------------------------------------------------------------------

      -- MATRIX LOGISTIC
      -- CONTROL
      -- Interface values for matrix logistic start.
      matrix_logistic_start : out   std_logic;
      matrix_logistic_ready : in    std_logic;

      -- Enable transfers on the matrix logistic data input i path.
      matrix_logistic_data_in_i_enable : out   std_logic;
      matrix_logistic_data_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix logistic data output i path.
      matrix_logistic_data_out_i_enable : in    std_logic;
      matrix_logistic_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix logistic size i in.
      matrix_logistic_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_logistic_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_logistic_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_logistic_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX ONEPLUS
      -- CONTROL
      -- Interface values for matrix oneplus start.
      matrix_oneplus_start : out   std_logic;
      matrix_oneplus_ready : in    std_logic;

      -- Enable transfers on the matrix oneplus data input i path.
      matrix_oneplus_data_in_i_enable : out   std_logic;
      matrix_oneplus_data_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix oneplus data output i path.
      matrix_oneplus_data_out_i_enable : in    std_logic;
      matrix_oneplus_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix oneplus size i in.
      matrix_oneplus_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_oneplus_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_oneplus_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_oneplus_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

------------------------------------------------------------------------------
-- Functions
------------------------------------------------------------------------------

end package accelerator_function_pkg;
