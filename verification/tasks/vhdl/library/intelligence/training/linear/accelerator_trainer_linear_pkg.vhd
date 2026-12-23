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

-- Share trainer linear declarations across the design units.
package accelerator_trainer_linear_pkg is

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
  signal stimulus_accelerator_trainer_vector_differentiation_test : boolean := false;

  -- Select the accelerator trainer vector differentiation case 0 stimulus.
  signal stimulus_accelerator_trainer_vector_differentiation_case_0 : boolean := false;

  -- Select the accelerator trainer vector differentiation case 1 stimulus.
  signal stimulus_accelerator_trainer_vector_differentiation_case_1 : boolean := false;

  -- Select the accelerator trainer linear stimulus.
  signal stimulus_accelerator_trainer_linear_test : boolean := false;

  -- Select the accelerator trainer linear case 0 stimulus.
  signal stimulus_accelerator_trainer_linear_case_0 : boolean := false;

  -- Select the accelerator trainer linear case 1 stimulus.
  signal stimulus_accelerator_trainer_linear_case_1 : boolean := false;

  -- MATRIX-FUNCTIONALITY
  signal stimulus_accelerator_trainer_matrix_differentiation_test : boolean := false;

  -- Select the accelerator trainer matrix differentiation case 0 stimulus.
  signal stimulus_accelerator_trainer_matrix_differentiation_case_0 : boolean := false;

  -- Select the accelerator trainer matrix differentiation case 1 stimulus.
  signal stimulus_accelerator_trainer_matrix_differentiation_case_1 : boolean := false;

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component accelerator_trainer_linear_stimulus is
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
      -- Clock and reset for the trainer linear stimulus.
      clk : out   std_logic;
      rst : out   std_logic;

      -- VECTOR TRAINER DIFFERENTIATION
      -- CONTROL
      -- Interface values for trainer vector differentiation start.
      trainer_vector_differentiation_start : out   std_logic;
      trainer_vector_differentiation_ready : in    std_logic;

      trainer_vector_differentiation_x_in_t_enable : out   std_logic; -- for t out 0 to T-1
      trainer_vector_differentiation_x_in_l_enable : out   std_logic; -- for l out 0 to L-1

      trainer_vector_differentiation_x_out_t_enable : in    std_logic; -- for t out 0 to T-1
      trainer_vector_differentiation_x_out_l_enable : in    std_logic; -- for l out 0 to L-1

      trainer_vector_differentiation_y_out_t_enable : in    std_logic; -- for t out 0 to L-1
      trainer_vector_differentiation_y_out_l_enable : in    std_logic; -- for l out 0 to L-1

      -- DATA
      -- Interface values for trainer vector differentiation size t in.
      trainer_vector_differentiation_size_t_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      trainer_vector_differentiation_size_l_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface value for trainer vector differentiation length in.
      trainer_vector_differentiation_length_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for trainer vector differentiation x in.
      trainer_vector_differentiation_x_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for trainer vector differentiation y output.
      trainer_vector_differentiation_y_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX TRAINER DIFFERENTIATION
      -- CONTROL
      -- Interface values for trainer matrix differentiation start.
      trainer_matrix_differentiation_start : out   std_logic;
      trainer_matrix_differentiation_ready : in    std_logic;

      trainer_matrix_differentiation_x_in_t_enable : out   std_logic; -- for t out 0 to T-1
      trainer_matrix_differentiation_x_in_i_enable : out   std_logic; -- for i out 0 to R-1
      trainer_matrix_differentiation_x_in_l_enable : out   std_logic; -- for l out 0 to L-1

      trainer_matrix_differentiation_x_out_t_enable : in    std_logic; -- for t out 0 to T-1
      trainer_matrix_differentiation_x_out_i_enable : in    std_logic; -- for i out 0 to R-1
      trainer_matrix_differentiation_x_out_l_enable : in    std_logic; -- for l out 0 to L-1

      trainer_matrix_differentiation_y_out_t_enable : in    std_logic; -- for t out 0 to L-1
      trainer_matrix_differentiation_y_out_i_enable : in    std_logic; -- for i out 0 to R-1
      trainer_matrix_differentiation_y_out_l_enable : in    std_logic; -- for l out 0 to L-1

      -- DATA
      -- Interface values for trainer matrix differentiation size t in.
      trainer_matrix_differentiation_size_t_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      trainer_matrix_differentiation_size_r_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      trainer_matrix_differentiation_size_l_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface value for trainer matrix differentiation length in.
      trainer_matrix_differentiation_length_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for trainer matrix differentiation x in.
      trainer_matrix_differentiation_x_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for trainer matrix differentiation y output.
      trainer_matrix_differentiation_y_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- TRAINER LINEAR
      -- CONTROL
      -- Interface values for trainer linear start.
      trainer_linear_start : out   std_logic;
      trainer_linear_ready : in    std_logic;

      trainer_linear_x_in_t_enable : out   std_logic; -- for t out 0 to T-1
      trainer_linear_x_in_x_enable : out   std_logic; -- for x out 0 to X-1

      trainer_linear_x_out_t_enable : in    std_logic; -- for t out 0 to T-1
      trainer_linear_x_out_x_enable : in    std_logic; -- for x out 0 to X-1

      trainer_linear_h_in_t_enable : out   std_logic; -- for t out 0 to T-1
      trainer_linear_h_in_l_enable : out   std_logic; -- for l out 0 to L-1

      trainer_linear_h_out_t_enable : in    std_logic; -- for t out 0 to T-1
      trainer_linear_h_out_l_enable : in    std_logic; -- for l out 0 to L-1

      trainer_linear_w_out_l_enable : in    std_logic; -- for l out 0 to L-1
      trainer_linear_w_out_x_enable : in    std_logic; -- for x out 0 to X-1

      trainer_linear_b_out_enable : in    std_logic; -- for l out 0 to L-1

      -- DATA
      -- Interface values for trainer linear size t in.
      trainer_linear_size_t_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      trainer_linear_size_x_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      trainer_linear_size_l_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface values for trainer linear x in.
      trainer_linear_x_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      trainer_linear_h_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface values for trainer linear w output.
      trainer_linear_w_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      trainer_linear_b_out : in    std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

end package accelerator_trainer_linear_pkg;
