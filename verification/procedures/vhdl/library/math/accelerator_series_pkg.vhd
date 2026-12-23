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

-- Share series declarations across the design units.
package accelerator_series_pkg is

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

  -- Float Buffer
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
  signal stimulus_accelerator_scalar_cosh_test          : boolean := false;
  signal stimulus_accelerator_scalar_exponentiator_test : boolean := false;
  signal stimulus_accelerator_scalar_logarithm_test     : boolean := false;
  signal stimulus_accelerator_scalar_sinh_test          : boolean := false;
  signal stimulus_accelerator_scalar_tanh_test          : boolean := false;

  -- Select the accelerator scalar cosh case 0 and related cases.
  signal stimulus_accelerator_scalar_cosh_case_0          : boolean := false;
  signal stimulus_accelerator_scalar_exponentiator_case_0 : boolean := false;
  signal stimulus_accelerator_scalar_logarithm_case_0     : boolean := false;
  signal stimulus_accelerator_scalar_sinh_case_0          : boolean := false;
  signal stimulus_accelerator_scalar_tanh_case_0          : boolean := false;

  -- Select the accelerator scalar cosh case 1 and related cases.
  signal stimulus_accelerator_scalar_cosh_case_1          : boolean := false;
  signal stimulus_accelerator_scalar_exponentiator_case_1 : boolean := false;
  signal stimulus_accelerator_scalar_logarithm_case_1     : boolean := false;
  signal stimulus_accelerator_scalar_sinh_case_1          : boolean := false;
  signal stimulus_accelerator_scalar_tanh_case_1          : boolean := false;

  -- VECTOR-FUNCTIONALITY
  signal stimulus_accelerator_vector_cosh_test          : boolean := false;
  signal stimulus_accelerator_vector_exponentiator_test : boolean := false;
  signal stimulus_accelerator_vector_logarithm_test     : boolean := false;
  signal stimulus_accelerator_vector_sinh_test          : boolean := false;
  signal stimulus_accelerator_vector_tanh_test          : boolean := false;

  -- Select the accelerator vector cosh case 0 and related cases.
  signal stimulus_accelerator_vector_cosh_case_0          : boolean := false;
  signal stimulus_accelerator_vector_exponentiator_case_0 : boolean := false;
  signal stimulus_accelerator_vector_logarithm_case_0     : boolean := false;
  signal stimulus_accelerator_vector_sinh_case_0          : boolean := false;
  signal stimulus_accelerator_vector_tanh_case_0          : boolean := false;

  -- Select the accelerator vector cosh case 1 and related cases.
  signal stimulus_accelerator_vector_cosh_case_1          : boolean := false;
  signal stimulus_accelerator_vector_exponentiator_case_1 : boolean := false;
  signal stimulus_accelerator_vector_logarithm_case_1     : boolean := false;
  signal stimulus_accelerator_vector_sinh_case_1          : boolean := false;
  signal stimulus_accelerator_vector_tanh_case_1          : boolean := false;

  -- MATRIX-FUNCTIONALITY
  signal stimulus_accelerator_matrix_cosh_test          : boolean := false;
  signal stimulus_accelerator_matrix_exponentiator_test : boolean := false;
  signal stimulus_accelerator_matrix_logarithm_test     : boolean := false;
  signal stimulus_accelerator_matrix_sinh_test          : boolean := false;
  signal stimulus_accelerator_matrix_tanh_test          : boolean := false;

  -- Select the accelerator matrix cosh case 0 and related cases.
  signal stimulus_accelerator_matrix_cosh_case_0          : boolean := false;
  signal stimulus_accelerator_matrix_exponentiator_case_0 : boolean := false;
  signal stimulus_accelerator_matrix_logarithm_case_0     : boolean := false;
  signal stimulus_accelerator_matrix_sinh_case_0          : boolean := false;
  signal stimulus_accelerator_matrix_tanh_case_0          : boolean := false;

  -- Select the accelerator matrix cosh case 1 and related cases.
  signal stimulus_accelerator_matrix_cosh_case_1          : boolean := false;
  signal stimulus_accelerator_matrix_exponentiator_case_1 : boolean := false;
  signal stimulus_accelerator_matrix_logarithm_case_1     : boolean := false;
  signal stimulus_accelerator_matrix_sinh_case_1          : boolean := false;
  signal stimulus_accelerator_matrix_tanh_case_1          : boolean := false;

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component accelerator_series_stimulus is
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
      -- Clock and reset for the series stimulus.
      clk : out   std_logic;
      rst : out   std_logic;

      ------------------------------------------------------------------------------
      -- STIMULUS SCALAR
      ------------------------------------------------------------------------------

      -- SCALAR COSH
      -- CONTROL
      -- Interface values for scalar cosh start.
      scalar_cosh_start : out   std_logic;
      scalar_cosh_ready : in    std_logic;

      -- DATA
      -- Interface values for scalar cosh data in.
      scalar_cosh_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_cosh_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- SCALAR EXPONENTIATOR
      -- CONTROL
      -- Interface values for scalar exponentiator start.
      scalar_exponentiator_start : out   std_logic;
      scalar_exponentiator_ready : in    std_logic;

      -- DATA
      -- Interface values for scalar exponentiator data in.
      scalar_exponentiator_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_exponentiator_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- SCALAR LOGARITHM
      -- CONTROL
      -- Interface values for scalar logarithm start.
      scalar_logarithm_start : out   std_logic;
      scalar_logarithm_ready : in    std_logic;

      -- DATA
      -- Interface values for scalar logarithm data in.
      scalar_logarithm_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_logarithm_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- SCALAR SINH
      -- CONTROL
      -- Interface values for scalar sinh start.
      scalar_sinh_start : out   std_logic;
      scalar_sinh_ready : in    std_logic;

      -- DATA
      -- Interface values for scalar sinh data in.
      scalar_sinh_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_sinh_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- SCALAR TANH
      -- CONTROL
      -- Interface values for scalar tanh start.
      scalar_tanh_start : out   std_logic;
      scalar_tanh_ready : in    std_logic;

      -- DATA
      -- Interface values for scalar tanh data in.
      scalar_tanh_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_tanh_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      ------------------------------------------------------------------------------
      -- STIMULUS VECTOR
      ------------------------------------------------------------------------------

      -- VECTOR COSH
      -- CONTROL
      -- Interface values for vector cosh start.
      vector_cosh_start : out   std_logic;
      vector_cosh_ready : in    std_logic;

      -- Enable transfers on the vector cosh data in path.
      vector_cosh_data_in_enable : out   std_logic;

      -- Enable transfers on the vector cosh data output path.
      vector_cosh_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector cosh size in.
      vector_cosh_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_cosh_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_cosh_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR EXPONENTIATOR
      -- CONTROL
      -- Interface values for vector exponentiator start.
      vector_exponentiator_start : out   std_logic;
      vector_exponentiator_ready : in    std_logic;

      -- Enable transfers on the vector exponentiator data in path.
      vector_exponentiator_data_in_enable : out   std_logic;

      -- Enable transfers on the vector exponentiator data output path.
      vector_exponentiator_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector exponentiator size in.
      vector_exponentiator_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_exponentiator_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_exponentiator_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR LOGARITHM
      -- CONTROL
      -- Interface values for vector logarithm start.
      vector_logarithm_start : out   std_logic;
      vector_logarithm_ready : in    std_logic;

      -- Enable transfers on the vector logarithm data in path.
      vector_logarithm_data_in_enable : out   std_logic;

      -- Enable transfers on the vector logarithm data output path.
      vector_logarithm_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector logarithm size in.
      vector_logarithm_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_logarithm_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_logarithm_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR SINH
      -- CONTROL
      -- Interface values for vector sinh start.
      vector_sinh_start : out   std_logic;
      vector_sinh_ready : in    std_logic;

      -- Enable transfers on the vector sinh data in path.
      vector_sinh_data_in_enable : out   std_logic;

      -- Enable transfers on the vector sinh data output path.
      vector_sinh_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector sinh size in.
      vector_sinh_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_sinh_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_sinh_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR TANH
      -- CONTROL
      -- Interface values for vector tanh start.
      vector_tanh_start : out   std_logic;
      vector_tanh_ready : in    std_logic;

      -- Enable transfers on the vector tanh data in path.
      vector_tanh_data_in_enable : out   std_logic;

      -- Enable transfers on the vector tanh data output path.
      vector_tanh_data_out_enable : in    std_logic;

      -- DATA
      -- Interface values for vector tanh size in.
      vector_tanh_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_tanh_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_tanh_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      ------------------------------------------------------------------------------
      -- STIMULUS MATRIX
      ------------------------------------------------------------------------------

      -- MATRIX COSH
      -- CONTROL
      -- Interface values for matrix cosh start.
      matrix_cosh_start : out   std_logic;
      matrix_cosh_ready : in    std_logic;

      -- Enable transfers on the matrix cosh data input i path.
      matrix_cosh_data_in_i_enable : out   std_logic;
      matrix_cosh_data_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix cosh data output i path.
      matrix_cosh_data_out_i_enable : in    std_logic;
      matrix_cosh_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix cosh size i in.
      matrix_cosh_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_cosh_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_cosh_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_cosh_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX EXPONENTIATOR
      -- CONTROL
      -- Interface values for matrix exponentiator start.
      matrix_exponentiator_start : out   std_logic;
      matrix_exponentiator_ready : in    std_logic;

      -- Enable transfers on the matrix exponentiator data input i path.
      matrix_exponentiator_data_in_i_enable : out   std_logic;
      matrix_exponentiator_data_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix exponentiator data output i path.
      matrix_exponentiator_data_out_i_enable : in    std_logic;
      matrix_exponentiator_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix exponentiator size i in.
      matrix_exponentiator_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_exponentiator_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_exponentiator_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_exponentiator_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX LOGARITHM
      -- CONTROL
      -- Interface values for matrix logarithm start.
      matrix_logarithm_start : out   std_logic;
      matrix_logarithm_ready : in    std_logic;

      -- Enable transfers on the matrix logarithm data input i path.
      matrix_logarithm_data_in_i_enable : out   std_logic;
      matrix_logarithm_data_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix logarithm data output i path.
      matrix_logarithm_data_out_i_enable : in    std_logic;
      matrix_logarithm_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix logarithm size i in.
      matrix_logarithm_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_logarithm_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_logarithm_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_logarithm_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX SINH
      -- CONTROL
      -- Interface values for matrix sinh start.
      matrix_sinh_start : out   std_logic;
      matrix_sinh_ready : in    std_logic;

      -- Enable transfers on the matrix sinh data input i path.
      matrix_sinh_data_in_i_enable : out   std_logic;
      matrix_sinh_data_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix sinh data output i path.
      matrix_sinh_data_out_i_enable : in    std_logic;
      matrix_sinh_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix sinh size i in.
      matrix_sinh_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_sinh_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_sinh_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_sinh_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX TANH
      -- CONTROL
      -- Interface values for matrix tanh start.
      matrix_tanh_start : out   std_logic;
      matrix_tanh_ready : in    std_logic;

      -- Enable transfers on the matrix tanh data input i path.
      matrix_tanh_data_in_i_enable : out   std_logic;
      matrix_tanh_data_in_j_enable : out   std_logic;

      -- Enable transfers on the matrix tanh data output i path.
      matrix_tanh_data_out_i_enable : in    std_logic;
      matrix_tanh_data_out_j_enable : in    std_logic;

      -- DATA
      -- Interface values for matrix tanh size i in.
      matrix_tanh_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_tanh_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_tanh_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_tanh_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

------------------------------------------------------------------------------
-- Functions
------------------------------------------------------------------------------

end package accelerator_series_pkg;
