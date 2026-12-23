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
  use work.model_arithmetic_vhdl_pkg.all;

-- Share fixed declarations across the design units.
package model_fixed_pkg is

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

  -- FIXEDS
  -- Reference values for fixed p zero.
  constant FIXED_P_ZERO  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"0000000000000000";
  constant FIXED_P_ONE   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"3FF199999999999A";
  constant FIXED_P_TWO   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"400199999999999A";
  constant FIXED_P_THREE : std_logic_vector(DATA_SIZE - 1 downto 0) := X"400A666666666666";
  constant FIXED_P_FOUR  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"401199999999999A";
  constant FIXED_P_FIVE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"4016000000000000";
  constant FIXED_P_SIX   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"401A666666666666";
  constant FIXED_P_SEVEN : std_logic_vector(DATA_SIZE - 1 downto 0) := X"401ECCCCCCCCCCCD";
  constant FIXED_P_EIGHT : std_logic_vector(DATA_SIZE - 1 downto 0) := X"402199999999999A";
  constant FIXED_P_NINE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"4023CCCCCCCCCCCD";
  constant FIXED_P_INF   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"7FF0000000000000";

  -- Reference values for fixed n zero.
  constant FIXED_N_ZERO  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"8000000000000000";
  constant FIXED_N_ONE   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"BFF199999999999A";
  constant FIXED_N_TWO   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C00199999999999A";
  constant FIXED_N_THREE : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C00A666666666666";
  constant FIXED_N_FOUR  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C01199999999999A";
  constant FIXED_N_FIVE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C016000000000000";
  constant FIXED_N_SIX   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C01A666666666666";
  constant FIXED_N_SEVEN : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C01ECCCCCCCCCCCD";
  constant FIXED_N_EIGHT : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C02199999999999A";
  constant FIXED_N_NINE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C023CCCCCCCCCCCD";
  constant FIXED_N_INF   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"FFF0000000000000";

  -- Fixed Buffer
  constant TENSOR_SAMPLE_A : tensor_buffer_t := (((FIXED_P_TWO, FIXED_P_ONE, FIXED_P_THREE, FIXED_P_FOUR), (FIXED_P_TWO, FIXED_P_ONE, FIXED_P_ONE, FIXED_P_TWO), (FIXED_P_NINE, FIXED_P_ONE, FIXED_P_FOUR, FIXED_P_TWO), (FIXED_P_ONE, FIXED_P_SIX, FIXED_P_ONE, FIXED_P_TWO)), ((FIXED_P_FOUR, FIXED_P_NINE, FIXED_P_FOUR, FIXED_P_EIGHT), (FIXED_P_TWO, FIXED_P_TWO, FIXED_P_ONE, FIXED_P_ONE), (FIXED_P_THREE, FIXED_P_ONE, FIXED_P_SIX, FIXED_P_FIVE), (FIXED_P_FOUR, FIXED_P_FOUR, FIXED_P_FIVE, FIXED_P_EIGHT)), ((FIXED_P_EIGHT, FIXED_P_ONE, FIXED_P_SIX, FIXED_P_TWO), (FIXED_P_EIGHT, FIXED_P_FIVE, FIXED_P_SIX, FIXED_P_TWO), (FIXED_P_NINE, FIXED_P_ONE, FIXED_P_FIVE, FIXED_P_NINE), (FIXED_P_ONE, FIXED_P_FOUR, FIXED_P_ONE, FIXED_P_FOUR)), ((FIXED_P_ONE, FIXED_P_THREE, FIXED_P_ONE, FIXED_P_TWO), (FIXED_P_EIGHT, FIXED_P_FOUR, FIXED_P_ONE, FIXED_P_EIGHT), (FIXED_P_FIVE, FIXED_P_EIGHT, FIXED_P_THREE, FIXED_P_FOUR), (FIXED_P_ONE, FIXED_P_FOUR, FIXED_N_THREE, FIXED_P_EIGHT)));
  constant TENSOR_SAMPLE_B : tensor_buffer_t := (((FIXED_P_TWO, FIXED_P_FIVE, FIXED_P_THREE, FIXED_P_ONE), (FIXED_P_ONE, FIXED_P_FOUR, FIXED_P_ONE, FIXED_P_FOUR), (FIXED_P_TWO, FIXED_P_FOUR, FIXED_P_NINE, FIXED_P_EIGHT), (FIXED_P_FOUR, FIXED_P_TWO, FIXED_P_ONE, FIXED_P_TWO)), ((FIXED_P_THREE, FIXED_P_ONE, FIXED_P_FIVE, FIXED_P_SIX), (FIXED_P_FIVE, FIXED_P_FOUR, FIXED_P_EIGHT, FIXED_P_FOUR), (FIXED_P_FOUR, FIXED_P_FIVE, FIXED_P_FOUR, FIXED_P_ONE), (FIXED_P_FIVE, FIXED_P_SIX, FIXED_P_EIGHT, FIXED_P_FIVE)), ((FIXED_P_EIGHT, FIXED_P_NINE, FIXED_P_ONE, FIXED_P_FIVE), (FIXED_P_ONE, FIXED_P_TWO, FIXED_P_SIX, FIXED_P_ONE), (FIXED_P_NINE, FIXED_P_FOUR, FIXED_P_EIGHT, FIXED_P_ONE), (FIXED_P_FIVE, FIXED_P_FOUR, FIXED_P_EIGHT, FIXED_P_FOUR)), ((FIXED_P_FIVE, FIXED_P_FOUR, FIXED_N_NINE, FIXED_P_ONE), (FIXED_P_THREE, FIXED_P_EIGHT, FIXED_P_FOUR, FIXED_P_FOUR), (FIXED_P_THREE, FIXED_P_SIX, FIXED_P_FOUR, FIXED_P_SIX), (FIXED_P_ONE, FIXED_P_EIGHT, FIXED_N_ONE, FIXED_P_EIGHT)));

  -- Reference data for matrix sample a.
  constant MATRIX_SAMPLE_A : matrix_buffer_t := ((FIXED_P_ONE, FIXED_N_ONE, FIXED_P_FOUR, FIXED_P_ONE), (FIXED_P_THREE, FIXED_P_SIX, FIXED_N_ONE, FIXED_N_NINE), (FIXED_P_SEVEN, FIXED_P_FOUR, FIXED_P_EIGHT, FIXED_P_FOUR), (FIXED_P_FIVE, FIXED_P_SIX, FIXED_P_THREE, FIXED_P_NINE));
  constant MATRIX_SAMPLE_B : matrix_buffer_t := ((FIXED_P_ONE, FIXED_P_TWO, FIXED_P_SEVEN, FIXED_P_SIX), (FIXED_P_FOUR, FIXED_P_NINE, FIXED_P_TWO, FIXED_P_ONE), (FIXED_P_ONE, FIXED_P_FIVE, FIXED_P_THREE, FIXED_P_SIX), (FIXED_P_EIGHT, FIXED_P_FOUR, FIXED_N_ONE, FIXED_P_FOUR));

  -- Reference data for vector sample a.
  constant VECTOR_SAMPLE_A : vector_buffer_t := (FIXED_P_FOUR, FIXED_N_ONE, FIXED_P_SEVEN, FIXED_N_THREE);
  constant VECTOR_SAMPLE_B : vector_buffer_t := (FIXED_P_THREE, FIXED_P_SIX, FIXED_N_NINE, FIXED_N_ONE);

  -- Reference data for scalar sample a.
  constant SCALAR_SAMPLE_A : std_logic_vector(DATA_SIZE - 1 downto 0) := FIXED_P_NINE;
  constant SCALAR_SAMPLE_B : std_logic_vector(DATA_SIZE - 1 downto 0) := FIXED_N_FOUR;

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

  -- Select the accelerator scalar fixed adder case 2 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_2      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_2 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_2    : boolean := false;

  -- Select the accelerator scalar fixed adder case 3 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_3      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_3 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_3    : boolean := false;

  -- Select the accelerator scalar fixed adder case 4 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_4      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_4 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_4    : boolean := false;

  -- Select the accelerator scalar fixed adder case 5 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_5      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_5 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_5    : boolean := false;

  -- Select the accelerator scalar fixed adder case 6 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_6      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_6 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_6    : boolean := false;

  -- Select the accelerator scalar fixed adder case 7 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_7      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_7 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_7    : boolean := false;

  -- Select the accelerator scalar fixed adder case 8 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_8      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_8 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_8    : boolean := false;

  -- Select the accelerator scalar fixed adder case 9 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_9      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_9 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_9    : boolean := false;

  -- Select the accelerator scalar fixed adder case 10 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_10      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_10 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_10    : boolean := false;

  -- Select the accelerator scalar fixed adder case 11 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_11      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_11 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_11    : boolean := false;

  -- Select the accelerator scalar fixed adder case 12 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_12      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_12 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_12    : boolean := false;

  -- Select the accelerator scalar fixed adder case 13 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_13      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_13 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_13    : boolean := false;

  -- Select the accelerator scalar fixed adder case 14 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_14      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_14 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_14    : boolean := false;

  -- Select the accelerator scalar fixed adder case 15 and related cases.
  signal stimulus_accelerator_scalar_fixed_adder_case_15      : boolean := false;
  signal stimulus_accelerator_scalar_fixed_multiplier_case_15 : boolean := false;
  signal stimulus_accelerator_scalar_fixed_divider_case_15    : boolean := false;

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

  component model_fixed_stimulus is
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

end package model_fixed_pkg;
