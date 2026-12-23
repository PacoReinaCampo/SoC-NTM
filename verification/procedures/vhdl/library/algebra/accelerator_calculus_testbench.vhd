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
  use work.model_math_vhdl_pkg.all;
  use work.accelerator_math_vhdl_pkg.all;
  use work.accelerator_calculus_pkg.all;

-- Drive the accelerator calculus tests and monitor the responses.

entity accelerator_calculus_testbench is
  generic (
    -- SYSTEM-SIZE
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4;

    X : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- x in 0 to X-1
    Y : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- y in 0 to Y-1
    N : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- j in 0 to N-1
    W : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- k in 0 to W-1
    L : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- l in 0 to L-1
    R : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- i in 0 to R-1

    -- VECTOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_VECTOR_DIFFERENTIATION_TEST : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_INTEGRATION_TEST     : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_SOFTMAX_TEST         : boolean := false;

    -- Select the enabled test cases.
    ENABLE_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_INTEGRATION_CASE_0     : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_SOFTMAX_CASE_0         : boolean := false;

    -- Select the enabled test cases.
    ENABLE_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_INTEGRATION_CASE_1     : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_SOFTMAX_CASE_1         : boolean := false;

    -- MATRIX-FUNCTIONALITY
    ENABLE_ACCELERATOR_MATRIX_DIFFERENTIATION_TEST : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INTEGRATION_TEST     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_SOFTMAX_TEST         : boolean := false;

    -- Select the enabled test cases.
    ENABLE_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INTEGRATION_CASE_0     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_SOFTMAX_CASE_0         : boolean := false;

    -- Select the enabled test cases.
    ENABLE_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INTEGRATION_CASE_1     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_SOFTMAX_CASE_1         : boolean := false;

    -- TENSOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_TENSOR_DIFFERENTIATION_TEST : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INTEGRATION_TEST     : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_SOFTMAX_TEST         : boolean := false;

    -- Select the enabled test cases.
    ENABLE_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INTEGRATION_CASE_0     : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_SOFTMAX_CASE_0         : boolean := false;

    -- Select the enabled test cases.
    ENABLE_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INTEGRATION_CASE_1     : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_SOFTMAX_CASE_1         : boolean := false
  );
end entity accelerator_calculus_testbench;

-- Simulation logic for the calculus testbench.

architecture accelerator_calculus_testbench_architecture of accelerator_calculus_testbench is

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- Reference value for empty.
  constant EMPTY : std_logic_vector(DATA_SIZE - 1 downto 0) := (others => '0');

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- GLOBAL
  -- Clock and reset for the calculus testbench.
  signal clk : std_logic;
  signal rst : std_logic;

  -- VECTOR DIFFERENTIATION
  -- CONTROL
  -- Request and completion handshake for the vector differentiation.
  signal start_vector_differentiation : std_logic;
  signal ready_vector_differentiation : std_logic;

  -- Local storage for ready vector differentiation model.
  signal ready_vector_differentiation_model : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_enable_vector_differentiation : std_logic;

  -- Enable transfers on the data path.
  signal data_enable_vector_differentiation : std_logic;

  -- Enable transfers on the data path.
  signal data_enable_vector_differentiation_model : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_differentiation : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_differentiation_model : std_logic;

  -- DATA
  -- Dimension limits for the calculus testbench.
  signal size_in_vector_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_vector_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_vector_differentiation   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_differentiation  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result from the vector differentiation model.
  signal data_out_vector_differentiation_model : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR INTEGRATION
  -- CONTROL
  -- Request and completion handshake for the vector integration.
  signal start_vector_integration : std_logic;
  signal ready_vector_integration : std_logic;

  -- Local storage for ready vector integration model.
  signal ready_vector_integration_model : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_enable_vector_integration : std_logic;

  -- Enable transfers on the data path.
  signal data_enable_vector_integration : std_logic;

  -- Enable transfers on the data path.
  signal data_enable_vector_integration_model : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_integration : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_integration_model : std_logic;

  -- DATA
  -- Dimension limits for the calculus testbench.
  signal size_in_vector_integration   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_vector_integration : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_vector_integration   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_integration  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result from the vector integration model.
  signal data_out_vector_integration_model : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR SOFTMAX
  -- CONTROL
  -- Request and completion handshake for the vector softmax.
  signal start_vector_softmax : std_logic;
  signal ready_vector_softmax : std_logic;

  -- Local storage for ready vector softmax model.
  signal ready_vector_softmax_model : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_enable_vector_softmax : std_logic;

  -- Enable transfers on the data path.
  signal data_enable_vector_softmax : std_logic;

  -- Enable transfers on the data path.
  signal data_enable_vector_softmax_model : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_softmax : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_softmax_model : std_logic;

  -- DATA
  -- Dimension limits for the calculus testbench.
  signal size_in_vector_softmax  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_softmax  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_softmax : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result from the vector softmax model.
  signal data_out_vector_softmax_model : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX DIFFERENTIATION
  -- CONTROL
  -- Request and completion handshake for the matrix differentiation.
  signal start_matrix_differentiation : std_logic;
  signal ready_matrix_differentiation : std_logic;

  -- Local storage for ready matrix differentiation model.
  signal ready_matrix_differentiation_model : std_logic;

  -- Local storage for control matrix differentiation.
  signal control_matrix_differentiation : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_i_enable_matrix_differentiation : std_logic;
  signal data_in_j_enable_matrix_differentiation : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_matrix_differentiation : std_logic;
  signal data_j_enable_matrix_differentiation : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_matrix_differentiation_model : std_logic;
  signal data_j_enable_matrix_differentiation_model : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_matrix_differentiation : std_logic;
  signal data_out_j_enable_matrix_differentiation : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_matrix_differentiation_model : std_logic;
  signal data_out_j_enable_matrix_differentiation_model : std_logic;

  -- DATA
  -- Dimension limits for the calculus testbench.
  signal size_i_in_matrix_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_i_in_matrix_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal length_j_in_matrix_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_matrix_differentiation     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_differentiation    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result from the matrix differentiation model.
  signal data_out_matrix_differentiation_model : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX INTEGRATION
  -- CONTROL
  -- Request and completion handshake for the matrix integration.
  signal start_matrix_integration : std_logic;
  signal ready_matrix_integration : std_logic;

  -- Local storage for ready matrix integration model.
  signal ready_matrix_integration_model : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_i_enable_matrix_integration : std_logic;
  signal data_in_j_enable_matrix_integration : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_matrix_integration : std_logic;
  signal data_j_enable_matrix_integration : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_matrix_integration_model : std_logic;
  signal data_j_enable_matrix_integration_model : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_matrix_integration : std_logic;
  signal data_out_j_enable_matrix_integration : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_matrix_integration_model : std_logic;
  signal data_out_j_enable_matrix_integration_model : std_logic;

  -- DATA
  -- Dimension limits for the calculus testbench.
  signal size_i_in_matrix_integration : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_integration : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_matrix_integration : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_matrix_integration   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_integration  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result from the matrix integration model.
  signal data_out_matrix_integration_model : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX SOFTMAX
  -- CONTROL
  -- Request and completion handshake for the matrix softmax.
  signal start_matrix_softmax : std_logic;
  signal ready_matrix_softmax : std_logic;

  -- Local storage for ready matrix softmax model.
  signal ready_matrix_softmax_model : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_i_enable_matrix_softmax : std_logic;
  signal data_in_j_enable_matrix_softmax : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_matrix_softmax : std_logic;
  signal data_j_enable_matrix_softmax : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_matrix_softmax_model : std_logic;
  signal data_j_enable_matrix_softmax_model : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_matrix_softmax : std_logic;
  signal data_out_j_enable_matrix_softmax : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_matrix_softmax_model : std_logic;
  signal data_out_j_enable_matrix_softmax_model : std_logic;

  -- DATA
  -- Dimension limits for the calculus testbench.
  signal size_i_in_matrix_softmax : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_softmax : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_softmax   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_softmax  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result from the matrix softmax model.
  signal data_out_matrix_softmax_model : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR DIFFERENTIATION
  -- CONTROL
  -- Request and completion handshake for the tensor differentiation.
  signal start_tensor_differentiation : std_logic;
  signal ready_tensor_differentiation : std_logic;

  -- Local storage for ready tensor differentiation model.
  signal ready_tensor_differentiation_model : std_logic;

  -- Local storage for control tensor differentiation.
  signal control_tensor_differentiation : std_logic_vector(1 downto 0);

  -- Transfer strobes for the data input.
  signal data_in_i_enable_tensor_differentiation : std_logic;
  signal data_in_j_enable_tensor_differentiation : std_logic;
  signal data_in_k_enable_tensor_differentiation : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_tensor_differentiation : std_logic;
  signal data_j_enable_tensor_differentiation : std_logic;
  signal data_k_enable_tensor_differentiation : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_tensor_differentiation_model : std_logic;
  signal data_j_enable_tensor_differentiation_model : std_logic;
  signal data_k_enable_tensor_differentiation_model : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_tensor_differentiation : std_logic;
  signal data_out_j_enable_tensor_differentiation : std_logic;
  signal data_out_k_enable_tensor_differentiation : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_tensor_differentiation_model : std_logic;
  signal data_out_j_enable_tensor_differentiation_model : std_logic;
  signal data_out_k_enable_tensor_differentiation_model : std_logic;

  -- DATA
  -- Dimension limits for the calculus testbench.
  signal size_i_in_tensor_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_i_in_tensor_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal length_j_in_tensor_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal length_k_in_tensor_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_tensor_differentiation     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_tensor_differentiation    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result from the tensor differentiation model.
  signal data_out_tensor_differentiation_model : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR INTEGRATION
  -- CONTROL
  -- Request and completion handshake for the tensor integration.
  signal start_tensor_integration : std_logic;
  signal ready_tensor_integration : std_logic;

  -- Local storage for ready tensor integration model.
  signal ready_tensor_integration_model : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_i_enable_tensor_integration : std_logic;
  signal data_in_j_enable_tensor_integration : std_logic;
  signal data_in_k_enable_tensor_integration : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_tensor_integration : std_logic;
  signal data_j_enable_tensor_integration : std_logic;
  signal data_k_enable_tensor_integration : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_tensor_integration_model : std_logic;
  signal data_j_enable_tensor_integration_model : std_logic;
  signal data_k_enable_tensor_integration_model : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_tensor_integration : std_logic;
  signal data_out_j_enable_tensor_integration : std_logic;
  signal data_out_k_enable_tensor_integration : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_tensor_integration_model : std_logic;
  signal data_out_j_enable_tensor_integration_model : std_logic;
  signal data_out_k_enable_tensor_integration_model : std_logic;

  -- DATA
  -- Dimension limits for the calculus testbench.
  signal size_i_in_tensor_integration : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_integration : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_integration : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_tensor_integration : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_tensor_integration   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_tensor_integration  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result from the tensor integration model.
  signal data_out_tensor_integration_model : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR SOFTMAX
  -- CONTROL
  -- Request and completion handshake for the tensor softmax.
  signal start_tensor_softmax : std_logic;
  signal ready_tensor_softmax : std_logic;

  -- Local storage for ready tensor softmax model.
  signal ready_tensor_softmax_model : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_i_enable_tensor_softmax : std_logic;
  signal data_in_j_enable_tensor_softmax : std_logic;
  signal data_in_k_enable_tensor_softmax : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_tensor_softmax : std_logic;
  signal data_j_enable_tensor_softmax : std_logic;
  signal data_k_enable_tensor_softmax : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_tensor_softmax_model : std_logic;
  signal data_j_enable_tensor_softmax_model : std_logic;
  signal data_k_enable_tensor_softmax_model : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_tensor_softmax : std_logic;
  signal data_out_j_enable_tensor_softmax : std_logic;
  signal data_out_k_enable_tensor_softmax : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_tensor_softmax_model : std_logic;
  signal data_out_j_enable_tensor_softmax_model : std_logic;
  signal data_out_k_enable_tensor_softmax_model : std_logic;

  -- DATA
  -- Dimension limits for the calculus testbench.
  signal size_i_in_tensor_softmax : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_softmax : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_softmax : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_tensor_softmax   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_tensor_softmax  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result from the tensor softmax model.
  signal data_out_tensor_softmax_model : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Connect the calculus stimulus to its local interface.
  u_calculus_stimulus : accelerator_calculus_stimulus
    generic map (
      -- SYSTEM-SIZE
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE,

      X => X,
      Y => Y,
      N => N,
      W => W,
      L => L,
      R => R
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- VECTOR DIFFERENTIATION
      -- CONTROL
      VECTOR_DIFFERENTIATION_START => start_vector_differentiation,
      VECTOR_DIFFERENTIATION_READY => ready_vector_differentiation,

      VECTOR_DIFFERENTIATION_DATA_IN_ENABLE => data_in_enable_vector_differentiation,

      VECTOR_DIFFERENTIATION_DATA_ENABLE => data_enable_vector_differentiation,

      VECTOR_DIFFERENTIATION_DATA_OUT_ENABLE => data_out_enable_vector_differentiation,

      -- DATA
      VECTOR_DIFFERENTIATION_SIZE_IN   => size_in_vector_differentiation,
      VECTOR_DIFFERENTIATION_LENGTH_IN => length_in_vector_differentiation,
      VECTOR_DIFFERENTIATION_DATA_IN   => data_in_vector_differentiation,
      VECTOR_DIFFERENTIATION_DATA_OUT  => data_out_vector_differentiation,

      -- VECTOR INTEGRATION
      -- CONTROL
      VECTOR_INTEGRATION_START => start_vector_integration,
      VECTOR_INTEGRATION_READY => ready_vector_integration,

      VECTOR_INTEGRATION_DATA_IN_ENABLE => data_in_enable_vector_integration,

      VECTOR_INTEGRATION_DATA_ENABLE => data_enable_vector_integration,

      VECTOR_INTEGRATION_DATA_OUT_ENABLE => data_out_enable_vector_integration,

      -- DATA
      VECTOR_INTEGRATION_SIZE_IN   => size_in_vector_integration,
      VECTOR_INTEGRATION_LENGTH_IN => length_in_vector_integration,
      VECTOR_INTEGRATION_DATA_IN   => data_in_vector_integration,
      VECTOR_INTEGRATION_DATA_OUT  => data_out_vector_integration,

      -- VECTOR SOFTMAX
      -- CONTROL
      VECTOR_SOFTMAX_START => start_vector_softmax,
      VECTOR_SOFTMAX_READY => ready_vector_softmax,

      VECTOR_SOFTMAX_DATA_IN_ENABLE => data_in_enable_vector_softmax,

      VECTOR_SOFTMAX_DATA_ENABLE => data_enable_vector_softmax,

      VECTOR_SOFTMAX_DATA_OUT_ENABLE => data_out_enable_vector_softmax,

      -- DATA
      VECTOR_SOFTMAX_SIZE_IN  => size_in_vector_softmax,
      VECTOR_SOFTMAX_DATA_IN  => data_in_vector_softmax,
      VECTOR_SOFTMAX_DATA_OUT => data_out_vector_softmax,

      -- MATRIX DIFFERENTIATION
      -- CONTROL
      MATRIX_DIFFERENTIATION_START => start_matrix_differentiation,
      MATRIX_DIFFERENTIATION_READY => ready_matrix_differentiation,

      MATRIX_DIFFERENTIATION_CONTROL => control_matrix_differentiation,

      MATRIX_DIFFERENTIATION_DATA_IN_I_ENABLE => data_in_i_enable_matrix_differentiation,
      MATRIX_DIFFERENTIATION_DATA_IN_J_ENABLE => data_in_j_enable_matrix_differentiation,

      MATRIX_DIFFERENTIATION_DATA_I_ENABLE => data_i_enable_matrix_differentiation,
      MATRIX_DIFFERENTIATION_DATA_J_ENABLE => data_j_enable_matrix_differentiation,

      MATRIX_DIFFERENTIATION_DATA_OUT_I_ENABLE => data_out_i_enable_matrix_differentiation,
      MATRIX_DIFFERENTIATION_DATA_OUT_J_ENABLE => data_out_j_enable_matrix_differentiation,

      -- DATA
      MATRIX_DIFFERENTIATION_SIZE_I_IN   => size_i_in_matrix_differentiation,
      MATRIX_DIFFERENTIATION_SIZE_J_IN   => size_j_in_matrix_differentiation,
      MATRIX_DIFFERENTIATION_LENGTH_I_IN => length_i_in_matrix_differentiation,
      MATRIX_DIFFERENTIATION_LENGTH_J_IN => length_j_in_matrix_differentiation,
      MATRIX_DIFFERENTIATION_DATA_IN     => data_in_matrix_differentiation,
      MATRIX_DIFFERENTIATION_DATA_OUT    => data_out_matrix_differentiation,

      -- MATRIX INTEGRATION
      -- CONTROL
      MATRIX_INTEGRATION_START => start_matrix_integration,
      MATRIX_INTEGRATION_READY => ready_matrix_integration,

      MATRIX_INTEGRATION_DATA_IN_I_ENABLE => data_in_i_enable_matrix_integration,
      MATRIX_INTEGRATION_DATA_IN_J_ENABLE => data_in_j_enable_matrix_integration,

      MATRIX_INTEGRATION_DATA_I_ENABLE => data_i_enable_matrix_integration,
      MATRIX_INTEGRATION_DATA_J_ENABLE => data_j_enable_matrix_integration,

      MATRIX_INTEGRATION_DATA_OUT_I_ENABLE => data_out_i_enable_matrix_integration,
      MATRIX_INTEGRATION_DATA_OUT_J_ENABLE => data_out_j_enable_matrix_integration,

      -- DATA
      MATRIX_INTEGRATION_SIZE_I_IN => size_i_in_matrix_integration,
      MATRIX_INTEGRATION_SIZE_J_IN => size_j_in_matrix_integration,
      MATRIX_INTEGRATION_LENGTH_IN => length_in_matrix_integration,
      MATRIX_INTEGRATION_DATA_IN   => data_in_matrix_integration,
      MATRIX_INTEGRATION_DATA_OUT  => data_out_matrix_integration,

      -- MATRIX SOFTMAX
      -- CONTROL
      MATRIX_SOFTMAX_START => start_matrix_softmax,
      MATRIX_SOFTMAX_READY => ready_matrix_softmax,

      MATRIX_SOFTMAX_DATA_IN_I_ENABLE => data_in_i_enable_matrix_softmax,
      MATRIX_SOFTMAX_DATA_IN_J_ENABLE => data_in_j_enable_matrix_softmax,

      MATRIX_SOFTMAX_DATA_I_ENABLE => data_i_enable_matrix_softmax,
      MATRIX_SOFTMAX_DATA_J_ENABLE => data_j_enable_matrix_softmax,

      MATRIX_SOFTMAX_DATA_OUT_I_ENABLE => data_out_i_enable_matrix_softmax,
      MATRIX_SOFTMAX_DATA_OUT_J_ENABLE => data_out_j_enable_matrix_softmax,

      -- DATA
      MATRIX_SOFTMAX_SIZE_I_IN => size_i_in_matrix_softmax,
      MATRIX_SOFTMAX_SIZE_J_IN => size_j_in_matrix_softmax,
      MATRIX_SOFTMAX_DATA_IN   => data_in_matrix_softmax,
      MATRIX_SOFTMAX_DATA_OUT  => data_out_matrix_softmax,

      -- TENSOR DIFFERENTIATION
      -- CONTROL
      TENSOR_DIFFERENTIATION_START => start_tensor_differentiation,
      TENSOR_DIFFERENTIATION_READY => ready_tensor_differentiation,

      TENSOR_DIFFERENTIATION_CONTROL => control_tensor_differentiation,

      TENSOR_DIFFERENTIATION_DATA_IN_I_ENABLE => data_in_i_enable_tensor_differentiation,
      TENSOR_DIFFERENTIATION_DATA_IN_J_ENABLE => data_in_j_enable_tensor_differentiation,
      TENSOR_DIFFERENTIATION_DATA_IN_K_ENABLE => data_in_k_enable_tensor_differentiation,

      TENSOR_DIFFERENTIATION_DATA_I_ENABLE => data_i_enable_tensor_differentiation,
      TENSOR_DIFFERENTIATION_DATA_J_ENABLE => data_j_enable_tensor_differentiation,
      TENSOR_DIFFERENTIATION_DATA_K_ENABLE => data_k_enable_tensor_differentiation,

      TENSOR_DIFFERENTIATION_DATA_OUT_I_ENABLE => data_out_i_enable_tensor_differentiation,
      TENSOR_DIFFERENTIATION_DATA_OUT_J_ENABLE => data_out_j_enable_tensor_differentiation,
      TENSOR_DIFFERENTIATION_DATA_OUT_K_ENABLE => data_out_k_enable_tensor_differentiation,

      -- DATA
      TENSOR_DIFFERENTIATION_SIZE_I_IN   => size_i_in_tensor_differentiation,
      TENSOR_DIFFERENTIATION_SIZE_J_IN   => size_j_in_tensor_differentiation,
      TENSOR_DIFFERENTIATION_SIZE_K_IN   => size_k_in_tensor_differentiation,
      TENSOR_DIFFERENTIATION_LENGTH_I_IN => length_i_in_tensor_differentiation,
      TENSOR_DIFFERENTIATION_LENGTH_J_IN => length_j_in_tensor_differentiation,
      TENSOR_DIFFERENTIATION_LENGTH_K_IN => length_k_in_tensor_differentiation,
      TENSOR_DIFFERENTIATION_DATA_IN     => data_in_tensor_differentiation,
      TENSOR_DIFFERENTIATION_DATA_OUT    => data_out_tensor_differentiation,

      -- TENSOR INTEGRATION
      -- CONTROL
      TENSOR_INTEGRATION_START => start_tensor_integration,
      TENSOR_INTEGRATION_READY => ready_tensor_integration,

      TENSOR_INTEGRATION_DATA_IN_I_ENABLE => data_in_i_enable_tensor_integration,
      TENSOR_INTEGRATION_DATA_IN_J_ENABLE => data_in_j_enable_tensor_integration,
      TENSOR_INTEGRATION_DATA_IN_K_ENABLE => data_in_k_enable_tensor_integration,

      TENSOR_INTEGRATION_DATA_I_ENABLE => data_i_enable_tensor_integration,
      TENSOR_INTEGRATION_DATA_J_ENABLE => data_j_enable_tensor_integration,
      TENSOR_INTEGRATION_DATA_K_ENABLE => data_k_enable_tensor_integration,

      TENSOR_INTEGRATION_DATA_OUT_I_ENABLE => data_out_i_enable_tensor_integration,
      TENSOR_INTEGRATION_DATA_OUT_J_ENABLE => data_out_j_enable_tensor_integration,
      TENSOR_INTEGRATION_DATA_OUT_K_ENABLE => data_out_k_enable_tensor_integration,

      -- DATA
      TENSOR_INTEGRATION_SIZE_I_IN => size_i_in_tensor_integration,
      TENSOR_INTEGRATION_SIZE_J_IN => size_j_in_tensor_integration,
      TENSOR_INTEGRATION_SIZE_K_IN => size_k_in_tensor_integration,
      TENSOR_INTEGRATION_LENGTH_IN => length_in_tensor_integration,
      TENSOR_INTEGRATION_DATA_IN   => data_in_tensor_integration,
      TENSOR_INTEGRATION_DATA_OUT  => data_out_tensor_integration,

      -- TENSOR SOFTMAX
      -- CONTROL
      TENSOR_SOFTMAX_START => start_tensor_softmax,
      TENSOR_SOFTMAX_READY => ready_tensor_softmax,

      TENSOR_SOFTMAX_DATA_IN_I_ENABLE => data_in_i_enable_tensor_softmax,
      TENSOR_SOFTMAX_DATA_IN_J_ENABLE => data_in_j_enable_tensor_softmax,
      TENSOR_SOFTMAX_DATA_IN_K_ENABLE => data_in_k_enable_tensor_softmax,

      TENSOR_SOFTMAX_DATA_I_ENABLE => data_i_enable_tensor_softmax,
      TENSOR_SOFTMAX_DATA_J_ENABLE => data_j_enable_tensor_softmax,
      TENSOR_SOFTMAX_DATA_K_ENABLE => data_k_enable_tensor_softmax,

      TENSOR_SOFTMAX_DATA_OUT_I_ENABLE => data_out_i_enable_tensor_softmax,
      TENSOR_SOFTMAX_DATA_OUT_J_ENABLE => data_out_j_enable_tensor_softmax,
      TENSOR_SOFTMAX_DATA_OUT_K_ENABLE => data_out_k_enable_tensor_softmax,

      -- DATA
      TENSOR_SOFTMAX_SIZE_I_IN => size_i_in_tensor_softmax,
      TENSOR_SOFTMAX_SIZE_J_IN => size_j_in_tensor_softmax,
      TENSOR_SOFTMAX_SIZE_K_IN => size_k_in_tensor_softmax,
      TENSOR_SOFTMAX_DATA_IN   => data_in_tensor_softmax,
      TENSOR_SOFTMAX_DATA_OUT  => data_out_tensor_softmax
    );

  -- VECTOR DIFFERENTIATION

  accelerator_vector_differentiation_test : if (ENABLE_ACCELERATOR_VECTOR_DIFFERENTIATION_TEST) generate

    -- Connect the vector differentiation to its local interface.
    vector_differentiation : accelerator_vector_differentiation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_vector_differentiation,
        READY => ready_vector_differentiation,

        DATA_IN_ENABLE => data_in_enable_vector_differentiation,

        DATA_ENABLE => data_enable_vector_differentiation,

        DATA_OUT_ENABLE => data_out_enable_vector_differentiation,

        -- DATA
        SIZE_IN   => size_in_vector_differentiation,
        LENGTH_IN => length_in_vector_differentiation,
        DATA_IN   => data_in_vector_differentiation,
        DATA_OUT  => data_out_vector_differentiation
      );

    -- Connect the vector differentiation model to its local interface.
    u_vector_differentiation_model : model_vector_differentiation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_vector_differentiation,
        READY => ready_vector_differentiation_model,

        DATA_IN_ENABLE => data_in_enable_vector_differentiation,

        DATA_ENABLE => data_enable_vector_differentiation_model,

        DATA_OUT_ENABLE => data_out_enable_vector_differentiation_model,

        -- DATA
        SIZE_IN   => size_in_vector_differentiation,
        LENGTH_IN => length_in_vector_differentiation,
        DATA_IN   => data_in_vector_differentiation,
        DATA_OUT  => data_out_vector_differentiation_model
      );

  end generate accelerator_vector_differentiation_test;

  -- VECTOR INTEGRATION

  accelerator_vector_integration_test : if (ENABLE_ACCELERATOR_VECTOR_INTEGRATION_TEST) generate

    -- Connect the vector integration to its local interface.
    vector_integration : accelerator_vector_integration
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_vector_integration,
        READY => ready_vector_integration,

        DATA_IN_ENABLE => data_in_enable_vector_integration,

        DATA_ENABLE => data_enable_vector_integration,

        DATA_OUT_ENABLE => data_out_enable_vector_integration,

        -- DATA
        SIZE_IN   => size_in_vector_integration,
        LENGTH_IN => length_in_vector_integration,
        DATA_IN   => data_in_vector_integration,
        DATA_OUT  => data_out_vector_integration
      );

    -- Connect the vector integration model to its local interface.
    u_vector_integration_model : model_vector_integration
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_vector_integration,
        READY => ready_vector_integration_model,

        DATA_IN_ENABLE => data_in_enable_vector_integration,

        DATA_ENABLE => data_enable_vector_integration_model,

        DATA_OUT_ENABLE => data_out_enable_vector_integration_model,

        -- DATA
        SIZE_IN   => size_in_vector_integration,
        LENGTH_IN => length_in_vector_integration,
        DATA_IN   => data_in_vector_integration,
        DATA_OUT  => data_out_vector_integration_model
      );

  end generate accelerator_vector_integration_test;

  -- VECTOR SOFTMAX

  accelerator_vector_softmax_test : if (ENABLE_ACCELERATOR_VECTOR_SOFTMAX_TEST) generate

    -- Connect the vector softmax to its local interface.
    vector_softmax : accelerator_vector_softmax
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_vector_softmax,
        READY => ready_vector_softmax,

        DATA_IN_ENABLE => data_in_enable_vector_softmax,

        DATA_ENABLE => data_enable_vector_softmax,

        DATA_OUT_ENABLE => data_out_enable_vector_softmax,

        -- DATA
        SIZE_IN  => size_in_vector_softmax,
        DATA_IN  => data_in_vector_softmax,
        DATA_OUT => data_out_vector_softmax
      );

    -- Connect the vector softmax model to its local interface.
    u_vector_softmax_model : model_vector_softmax
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_vector_softmax,
        READY => ready_vector_softmax_model,

        DATA_IN_ENABLE => data_in_enable_vector_softmax,

        DATA_ENABLE => data_enable_vector_softmax_model,

        DATA_OUT_ENABLE => data_out_enable_vector_softmax_model,

        -- DATA
        SIZE_IN  => size_in_vector_softmax,
        DATA_IN  => data_in_vector_softmax,
        DATA_OUT => data_out_vector_softmax_model
      );

  end generate accelerator_vector_softmax_test;

  -- Handle the vector assertion.
  p_vector_assertion : process (clk, rst)

    -- Index of the current element.
    variable i : integer := 0;

  begin

    if rising_edge(clk) then
      if (ready_vector_differentiation = '1' and data_out_enable_vector_differentiation = '1') then
        -- Check data_out_vector_differentiation against its expected value.
        a_data_out_vector_differentiation_data_out_vector_di : assert data_out_vector_differentiation = data_out_vector_differentiation_model
          report "VECTOR DIFFERENTIATION: CALCULATED = " & to_string(data_out_vector_differentiation) & "; CORRECT = " & to_string(data_out_vector_differentiation_model)
          severity error;

        i := 0;
      elsif (data_out_enable_vector_differentiation = '1' and not data_out_vector_differentiation = EMPTY) then
        -- Check data_out_vector_differentiation against its expected value for sample 2.
        a_data_out_vector_differentiation_data_out_vector_di_sample_2 : assert data_out_vector_differentiation = data_out_vector_differentiation_model
          report "VECTOR DIFFERENTIATION: CALCULATED = " & to_string(data_out_vector_differentiation) & "; CORRECT = " & to_string(data_out_vector_differentiation_model)
          severity error;

        i := i + 1;
      end if;

      if (ready_vector_integration = '1' and data_out_enable_vector_integration = '1') then
        -- Check data_out_vector_integration against its expected value.
        a_data_out_vector_integration_data_out_vector_integr : assert data_out_vector_integration = data_out_vector_integration_model
          report "VECTOR INTEGRATION: CALCULATED = " & to_string(data_out_vector_integration) & "; CORRECT = " & to_string(data_out_vector_integration_model)
          severity error;

        i := 0;
      elsif (data_out_enable_vector_integration = '1' and not data_out_vector_integration = EMPTY) then
        -- Check data_out_vector_integration against its expected value for sample 2.
        a_data_out_vector_integration_data_out_vector_integr_sample_2 : assert data_out_vector_integration = data_out_vector_integration_model
          report "VECTOR INTEGRATION: CALCULATED = " & to_string(data_out_vector_integration) & "; CORRECT = " & to_string(data_out_vector_integration_model)
          severity error;

        i := i + 1;
      end if;

      if (ready_vector_softmax = '1' and data_out_enable_vector_softmax = '1') then
        -- Check data_out_vector_softmax against its expected value.
        a_data_out_vector_softmax_data_out_vector_softmax_mo : assert data_out_vector_softmax = data_out_vector_softmax_model
          report "VECTOR SOFTMAX: CALCULATED = " & to_string(data_out_vector_softmax) & "; CORRECT = " & to_string(data_out_vector_softmax_model)
          severity error;

        i := 0;
      elsif (data_out_enable_vector_softmax = '1' and not data_out_vector_softmax = EMPTY) then
        -- Check data_out_vector_softmax against its expected value for sample 2.
        a_data_out_vector_softmax_data_out_vector_softmax_mo_sample_2 : assert data_out_vector_softmax = data_out_vector_softmax_model
          report "VECTOR SOFTMAX: CALCULATED = " & to_string(data_out_vector_softmax) & "; CORRECT = " & to_string(data_out_vector_softmax_model)
          severity error;

        i := i + 1;
      end if;
    end if;

  end process p_vector_assertion;

  -- MATRIX DIFFERENTIATION

  accelerator_matrix_differentiation_test : if (ENABLE_ACCELERATOR_MATRIX_DIFFERENTIATION_TEST) generate

    -- Connect the matrix differentiation to its local interface.
    matrix_differentiation : accelerator_matrix_differentiation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_matrix_differentiation,
        READY => ready_matrix_differentiation,

        CONTROL => control_matrix_differentiation,

        DATA_IN_I_ENABLE => data_in_i_enable_matrix_differentiation,
        DATA_IN_J_ENABLE => data_in_j_enable_matrix_differentiation,

        DATA_I_ENABLE => data_i_enable_matrix_differentiation,
        DATA_J_ENABLE => data_j_enable_matrix_differentiation,

        DATA_OUT_I_ENABLE => data_out_i_enable_matrix_differentiation,
        DATA_OUT_J_ENABLE => data_out_j_enable_matrix_differentiation,

        -- DATA
        SIZE_I_IN   => size_i_in_matrix_differentiation,
        SIZE_J_IN   => size_j_in_matrix_differentiation,
        LENGTH_I_IN => length_i_in_matrix_differentiation,
        LENGTH_J_IN => length_j_in_matrix_differentiation,
        DATA_IN     => data_in_matrix_differentiation,
        DATA_OUT    => data_out_matrix_differentiation
      );

    -- Connect the matrix differentiation model to its local interface.
    u_matrix_differentiation_model : model_matrix_differentiation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_matrix_differentiation,
        READY => ready_matrix_differentiation_model,

        CONTROL => control_matrix_differentiation,

        DATA_IN_I_ENABLE => data_in_i_enable_matrix_differentiation,
        DATA_IN_J_ENABLE => data_in_j_enable_matrix_differentiation,

        DATA_I_ENABLE => data_i_enable_matrix_differentiation_model,
        DATA_J_ENABLE => data_j_enable_matrix_differentiation_model,

        DATA_OUT_I_ENABLE => data_out_i_enable_matrix_differentiation_model,
        DATA_OUT_J_ENABLE => data_out_j_enable_matrix_differentiation_model,

        -- DATA
        SIZE_I_IN   => size_i_in_matrix_differentiation,
        SIZE_J_IN   => size_j_in_matrix_differentiation,
        LENGTH_I_IN => length_i_in_matrix_differentiation,
        LENGTH_J_IN => length_j_in_matrix_differentiation,
        DATA_IN     => data_in_matrix_differentiation,
        DATA_OUT    => data_out_matrix_differentiation_model
      );

  end generate accelerator_matrix_differentiation_test;

  -- MATRIX INTEGRATION

  accelerator_matrix_integration_test : if (ENABLE_ACCELERATOR_MATRIX_INTEGRATION_TEST) generate

    -- Connect the matrix integration to its local interface.
    matrix_integration : accelerator_matrix_integration
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_matrix_integration,
        READY => ready_matrix_integration,

        DATA_IN_I_ENABLE => data_in_i_enable_matrix_integration,
        DATA_IN_J_ENABLE => data_in_j_enable_matrix_integration,

        DATA_I_ENABLE => data_i_enable_matrix_integration,
        DATA_J_ENABLE => data_j_enable_matrix_integration,

        DATA_OUT_I_ENABLE => data_out_i_enable_matrix_integration,
        DATA_OUT_J_ENABLE => data_out_j_enable_matrix_integration,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_integration,
        SIZE_J_IN => size_j_in_matrix_integration,
        LENGTH_IN => length_in_matrix_integration,
        DATA_IN   => data_in_matrix_integration,
        DATA_OUT  => data_out_matrix_integration
      );

    -- Connect the matrix integration model to its local interface.
    u_matrix_integration_model : model_matrix_integration
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_matrix_integration,
        READY => ready_matrix_integration_model,

        DATA_IN_I_ENABLE => data_in_i_enable_matrix_integration,
        DATA_IN_J_ENABLE => data_in_j_enable_matrix_integration,

        DATA_I_ENABLE => data_i_enable_matrix_integration_model,
        DATA_J_ENABLE => data_j_enable_matrix_integration_model,

        DATA_OUT_I_ENABLE => data_out_i_enable_matrix_integration_model,
        DATA_OUT_J_ENABLE => data_out_j_enable_matrix_integration_model,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_integration,
        SIZE_J_IN => size_j_in_matrix_integration,
        LENGTH_IN => length_in_matrix_integration,
        DATA_IN   => data_in_matrix_integration,
        DATA_OUT  => data_out_matrix_integration_model
      );

  end generate accelerator_matrix_integration_test;

  -- MATRIX SOFTMAX

  accelerator_matrix_softmax_test : if (ENABLE_ACCELERATOR_MATRIX_SOFTMAX_TEST) generate

    -- Connect the matrix softmax to its local interface.
    matrix_softmax : accelerator_matrix_softmax
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_matrix_softmax,
        READY => ready_matrix_softmax,

        DATA_IN_I_ENABLE => data_in_i_enable_matrix_softmax,
        DATA_IN_J_ENABLE => data_in_j_enable_matrix_softmax,

        DATA_I_ENABLE => data_i_enable_matrix_softmax,
        DATA_J_ENABLE => data_j_enable_matrix_softmax,

        DATA_OUT_I_ENABLE => data_out_i_enable_matrix_softmax,
        DATA_OUT_J_ENABLE => data_out_j_enable_matrix_softmax,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_softmax,
        SIZE_J_IN => size_j_in_matrix_softmax,
        DATA_IN   => data_in_matrix_softmax,
        DATA_OUT  => data_out_matrix_softmax
      );

    -- Connect the matrix softmax model to its local interface.
    u_matrix_softmax_model : model_matrix_softmax
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_matrix_softmax,
        READY => ready_matrix_softmax_model,

        DATA_IN_I_ENABLE => data_in_i_enable_matrix_softmax,
        DATA_IN_J_ENABLE => data_in_j_enable_matrix_softmax,

        DATA_I_ENABLE => data_i_enable_matrix_softmax_model,
        DATA_J_ENABLE => data_j_enable_matrix_softmax_model,

        DATA_OUT_I_ENABLE => data_out_i_enable_matrix_softmax_model,
        DATA_OUT_J_ENABLE => data_out_j_enable_matrix_softmax_model,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_softmax,
        SIZE_J_IN => size_j_in_matrix_softmax,
        DATA_IN   => data_in_matrix_softmax,
        DATA_OUT  => data_out_matrix_softmax_model
      );

  end generate accelerator_matrix_softmax_test;

  -- Handle the matrix assertion.
  p_matrix_assertion : process (clk, rst)

    -- Index of the current element.
    variable i : integer := 0;
    variable j : integer := 0;

  begin

    if rising_edge(clk) then
      if (ready_matrix_differentiation = '1' and data_out_i_enable_matrix_differentiation = '1' and data_out_j_enable_matrix_differentiation = '1') then
        -- Check data_out_matrix_differentiation against its expected value.
        a_data_out_matrix_differentiation_data_out_matrix_di : assert data_out_matrix_differentiation = data_out_matrix_differentiation_model
          report "MATRIX DIFFERENTIATION: CALCULATED = " & to_string(data_out_matrix_differentiation) & "; CORRECT = " & to_string(data_out_matrix_differentiation_model)
          severity error;

        i := 0;
        j := 0;
      elsif (data_out_i_enable_matrix_differentiation = '1' and data_out_j_enable_matrix_differentiation = '1' and not data_out_matrix_differentiation = EMPTY) then
        -- Check data_out_matrix_differentiation against its expected value for sample 2.
        a_data_out_matrix_differentiation_data_out_matrix_di_sample_2 : assert data_out_matrix_differentiation = data_out_matrix_differentiation_model
          report "MATRIX DIFFERENTIATION: CALCULATED = " & to_string(data_out_matrix_differentiation) & "; CORRECT = " & to_string(data_out_matrix_differentiation_model)
          severity error;

        i := i + 1;
        j := 0;
      elsif (data_out_j_enable_matrix_differentiation = '1' and not data_out_matrix_differentiation = EMPTY) then
        -- Check data_out_matrix_differentiation against its expected value for sample 3.
        a_data_out_matrix_differentiation_data_out_matrix_di_sample_3 : assert data_out_matrix_differentiation = data_out_matrix_differentiation_model
          report "MATRIX DIFFERENTIATION: CALCULATED = " & to_string(data_out_matrix_differentiation) & "; CORRECT = " & to_string(data_out_matrix_differentiation_model)
          severity error;

        j := j + 1;
      end if;

      if (ready_matrix_integration = '1' and data_out_i_enable_matrix_integration = '1' and data_out_j_enable_matrix_integration = '1') then
        -- Check data_out_matrix_integration against its expected value.
        a_data_out_matrix_integration_data_out_matrix_integr : assert data_out_matrix_integration = data_out_matrix_integration_model
          report "MATRIX INTEGRATION: CALCULATED = " & to_string(data_out_matrix_integration) & "; CORRECT = " & to_string(data_out_matrix_integration_model)
          severity error;

        i := 0;
        j := 0;
      elsif (data_out_i_enable_matrix_integration = '1' and data_out_j_enable_matrix_integration = '1' and not data_out_matrix_integration = EMPTY) then
        -- Check data_out_matrix_integration against its expected value for sample 2.
        a_data_out_matrix_integration_data_out_matrix_integr_sample_2 : assert data_out_matrix_integration = data_out_matrix_integration_model
          report "MATRIX INTEGRATION: CALCULATED = " & to_string(data_out_matrix_integration) & "; CORRECT = " & to_string(data_out_matrix_integration_model)
          severity error;

        i := i + 1;
        j := 0;
      elsif (data_out_j_enable_matrix_integration = '1' and not data_out_matrix_integration = EMPTY) then
        -- Check data_out_matrix_integration against its expected value for sample 3.
        a_data_out_matrix_integration_data_out_matrix_integr_sample_3 : assert data_out_matrix_integration = data_out_matrix_integration_model
          report "MATRIX INTEGRATION: CALCULATED = " & to_string(data_out_matrix_integration) & "; CORRECT = " & to_string(data_out_matrix_integration_model)
          severity error;

        j := j + 1;
      end if;

      if (ready_matrix_softmax = '1' and data_out_i_enable_matrix_softmax = '1' and data_out_j_enable_matrix_softmax = '1') then
        -- Check data_out_matrix_softmax against its expected value.
        a_data_out_matrix_softmax_data_out_matrix_softmax_mo : assert data_out_matrix_softmax = data_out_matrix_softmax_model
          report "MATRIX SOFTMAX: CALCULATED = " & to_string(data_out_matrix_softmax) & "; CORRECT = " & to_string(data_out_matrix_softmax_model)
          severity error;

        i := 0;
        j := 0;
      elsif (data_out_i_enable_matrix_softmax = '1' and data_out_j_enable_matrix_softmax = '1' and not data_out_matrix_softmax = EMPTY) then
        -- Check data_out_matrix_softmax against its expected value for sample 2.
        a_data_out_matrix_softmax_data_out_matrix_softmax_mo_sample_2 : assert data_out_matrix_softmax = data_out_matrix_softmax_model
          report "MATRIX SOFTMAX: CALCULATED = " & to_string(data_out_matrix_softmax) & "; CORRECT = " & to_string(data_out_matrix_softmax_model)
          severity error;

        i := i + 1;
        j := 0;
      elsif (data_out_j_enable_matrix_softmax = '1' and not data_out_matrix_softmax = EMPTY) then
        -- Check data_out_matrix_softmax against its expected value for sample 3.
        a_data_out_matrix_softmax_data_out_matrix_softmax_mo_sample_3 : assert data_out_matrix_softmax = data_out_matrix_softmax_model
          report "MATRIX SOFTMAX: CALCULATED = " & to_string(data_out_matrix_softmax) & "; CORRECT = " & to_string(data_out_matrix_softmax_model)
          severity error;

        j := j + 1;
      end if;
    end if;

  end process p_matrix_assertion;

  -- TENSOR DIFFERENTIATION

  accelerator_tensor_differentiation_test : if (ENABLE_ACCELERATOR_TENSOR_DIFFERENTIATION_TEST) generate

    -- Connect the tensor differentiation to its local interface.
    tensor_differentiation : accelerator_tensor_differentiation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_tensor_differentiation,
        READY => ready_tensor_differentiation,

        CONTROL => control_tensor_differentiation,

        DATA_IN_I_ENABLE => data_in_i_enable_tensor_differentiation,
        DATA_IN_J_ENABLE => data_in_j_enable_tensor_differentiation,
        DATA_IN_K_ENABLE => data_in_k_enable_tensor_differentiation,

        DATA_I_ENABLE => data_i_enable_tensor_differentiation,
        DATA_J_ENABLE => data_j_enable_tensor_differentiation,
        DATA_K_ENABLE => data_k_enable_tensor_differentiation,

        DATA_OUT_I_ENABLE => data_out_i_enable_tensor_differentiation,
        DATA_OUT_J_ENABLE => data_out_j_enable_tensor_differentiation,
        DATA_OUT_K_ENABLE => data_out_k_enable_tensor_differentiation,

        -- DATA
        SIZE_I_IN   => size_i_in_tensor_differentiation,
        SIZE_J_IN   => size_j_in_tensor_differentiation,
        SIZE_K_IN   => size_k_in_tensor_differentiation,
        LENGTH_I_IN => length_i_in_tensor_differentiation,
        LENGTH_J_IN => length_j_in_tensor_differentiation,
        LENGTH_K_IN => length_k_in_tensor_differentiation,
        DATA_IN     => data_in_tensor_differentiation,
        DATA_OUT    => data_out_tensor_differentiation
      );

    -- Connect the tensor differentiation model to its local interface.
    u_tensor_differentiation_model : model_tensor_differentiation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_tensor_differentiation,
        READY => ready_tensor_differentiation_model,

        CONTROL => control_tensor_differentiation,

        DATA_IN_I_ENABLE => data_in_i_enable_tensor_differentiation,
        DATA_IN_J_ENABLE => data_in_j_enable_tensor_differentiation,
        DATA_IN_K_ENABLE => data_in_k_enable_tensor_differentiation,

        DATA_I_ENABLE => data_i_enable_tensor_differentiation_model,
        DATA_J_ENABLE => data_j_enable_tensor_differentiation_model,
        DATA_K_ENABLE => data_k_enable_tensor_differentiation_model,

        DATA_OUT_I_ENABLE => data_out_i_enable_tensor_differentiation_model,
        DATA_OUT_J_ENABLE => data_out_j_enable_tensor_differentiation_model,
        DATA_OUT_K_ENABLE => data_out_k_enable_tensor_differentiation_model,

        -- DATA
        SIZE_I_IN   => size_i_in_tensor_differentiation,
        SIZE_J_IN   => size_j_in_tensor_differentiation,
        SIZE_K_IN   => size_k_in_tensor_differentiation,
        LENGTH_I_IN => length_i_in_tensor_differentiation,
        LENGTH_J_IN => length_j_in_tensor_differentiation,
        LENGTH_K_IN => length_k_in_tensor_differentiation,
        DATA_IN     => data_in_tensor_differentiation,
        DATA_OUT    => data_out_tensor_differentiation_model
      );

  end generate accelerator_tensor_differentiation_test;

  -- TENSOR INTEGRATION

  accelerator_tensor_integration_test : if (ENABLE_ACCELERATOR_TENSOR_INTEGRATION_TEST) generate

    -- Connect the tensor integration to its local interface.
    tensor_integration : accelerator_tensor_integration
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_tensor_integration,
        READY => ready_tensor_integration,

        DATA_IN_I_ENABLE => data_in_i_enable_tensor_integration,
        DATA_IN_J_ENABLE => data_in_j_enable_tensor_integration,
        DATA_IN_K_ENABLE => data_in_k_enable_tensor_integration,

        DATA_I_ENABLE => data_i_enable_tensor_integration,
        DATA_J_ENABLE => data_j_enable_tensor_integration,
        DATA_K_ENABLE => data_k_enable_tensor_integration,

        DATA_OUT_I_ENABLE => data_out_i_enable_tensor_integration,
        DATA_OUT_J_ENABLE => data_out_j_enable_tensor_integration,
        DATA_OUT_K_ENABLE => data_out_k_enable_tensor_integration,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_integration,
        SIZE_J_IN => size_j_in_tensor_integration,
        SIZE_K_IN => size_k_in_tensor_integration,
        LENGTH_IN => length_in_tensor_integration,
        DATA_IN   => data_in_tensor_integration,
        DATA_OUT  => data_out_tensor_integration
      );

    -- Connect the tensor integration model to its local interface.
    u_tensor_integration_model : model_tensor_integration
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_tensor_integration,
        READY => ready_tensor_integration_model,

        DATA_IN_I_ENABLE => data_in_i_enable_tensor_integration,
        DATA_IN_J_ENABLE => data_in_j_enable_tensor_integration,
        DATA_IN_K_ENABLE => data_in_k_enable_tensor_integration,

        DATA_I_ENABLE => data_i_enable_tensor_integration_model,
        DATA_J_ENABLE => data_j_enable_tensor_integration_model,
        DATA_K_ENABLE => data_k_enable_tensor_integration_model,

        DATA_OUT_I_ENABLE => data_out_i_enable_tensor_integration_model,
        DATA_OUT_J_ENABLE => data_out_j_enable_tensor_integration_model,
        DATA_OUT_K_ENABLE => data_out_k_enable_tensor_integration_model,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_integration,
        SIZE_J_IN => size_j_in_tensor_integration,
        SIZE_K_IN => size_k_in_tensor_integration,
        LENGTH_IN => length_in_tensor_integration,
        DATA_IN   => data_in_tensor_integration,
        DATA_OUT  => data_out_tensor_integration_model
      );

  end generate accelerator_tensor_integration_test;

  -- TENSOR SOFTMAX

  accelerator_tensor_softmax_test : if (ENABLE_ACCELERATOR_TENSOR_SOFTMAX_TEST) generate

    -- Connect the tensor softmax to its local interface.
    tensor_softmax : accelerator_tensor_softmax
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_tensor_softmax,
        READY => ready_tensor_softmax,

        DATA_IN_I_ENABLE => data_in_i_enable_tensor_softmax,
        DATA_IN_J_ENABLE => data_in_j_enable_tensor_softmax,
        DATA_IN_K_ENABLE => data_in_k_enable_tensor_softmax,

        DATA_I_ENABLE => data_i_enable_tensor_softmax,
        DATA_J_ENABLE => data_j_enable_tensor_softmax,
        DATA_K_ENABLE => data_k_enable_tensor_softmax,

        DATA_OUT_I_ENABLE => data_out_i_enable_tensor_softmax,
        DATA_OUT_J_ENABLE => data_out_j_enable_tensor_softmax,
        DATA_OUT_K_ENABLE => data_out_k_enable_tensor_softmax,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_softmax,
        SIZE_J_IN => size_j_in_tensor_softmax,
        SIZE_K_IN => size_k_in_tensor_softmax,
        DATA_IN   => data_in_tensor_softmax,
        DATA_OUT  => data_out_tensor_softmax
      );

    -- Connect the tensor softmax model to its local interface.
    u_tensor_softmax_model : model_tensor_softmax
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        START => start_tensor_softmax,
        READY => ready_tensor_softmax_model,

        DATA_IN_I_ENABLE => data_in_i_enable_tensor_softmax,
        DATA_IN_J_ENABLE => data_in_j_enable_tensor_softmax,
        DATA_IN_K_ENABLE => data_in_k_enable_tensor_softmax,

        DATA_I_ENABLE => data_i_enable_tensor_softmax_model,
        DATA_J_ENABLE => data_j_enable_tensor_softmax_model,
        DATA_K_ENABLE => data_k_enable_tensor_softmax_model,

        DATA_OUT_I_ENABLE => data_out_i_enable_tensor_softmax_model,
        DATA_OUT_J_ENABLE => data_out_j_enable_tensor_softmax_model,
        DATA_OUT_K_ENABLE => data_out_k_enable_tensor_softmax_model,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_softmax,
        SIZE_J_IN => size_j_in_tensor_softmax,
        SIZE_K_IN => size_k_in_tensor_softmax,
        DATA_IN   => data_in_tensor_softmax,
        DATA_OUT  => data_out_tensor_softmax_model
      );

  end generate accelerator_tensor_softmax_test;

  -- Handle the tensor assertion.
  p_tensor_assertion : process (clk, rst)

    -- Index of the current element.
    variable i : integer := 0;
    variable j : integer := 0;
    variable k : integer := 0;

  begin

    if rising_edge(clk) then
      if (ready_tensor_differentiation = '1' and data_out_i_enable_tensor_differentiation = '1' and data_out_j_enable_tensor_differentiation = '1' and data_out_k_enable_tensor_differentiation = '1') then
        -- Check data_out_tensor_differentiation against its expected value.
        a_data_out_tensor_differentiation_data_out_tensor_di : assert data_out_tensor_differentiation = data_out_tensor_differentiation_model
          report "TENSOR DIFFERENTIATION: CALCULATED = " & to_string(data_out_tensor_differentiation) & "; CORRECT = " & to_string(data_out_tensor_differentiation_model)
          severity error;

        i := 0;
        j := 0;
        k := 0;
      elsif (data_out_i_enable_tensor_differentiation = '1' and data_out_j_enable_tensor_differentiation = '1' and data_out_k_enable_tensor_softmax = '1' and not data_out_tensor_differentiation = EMPTY) then
        -- Check data_out_tensor_differentiation against its expected value for sample 2.
        a_data_out_tensor_differentiation_data_out_tensor_di_sample_2 : assert data_out_tensor_differentiation = data_out_tensor_differentiation_model
          report "TENSOR DIFFERENTIATION: CALCULATED = " & to_string(data_out_tensor_differentiation) & "; CORRECT = " & to_string(data_out_tensor_differentiation_model)
          severity error;

        i := i + 1;
        j := 0;
        k := 0;
      elsif (data_out_j_enable_tensor_differentiation = '1' and data_out_k_enable_tensor_softmax = '1' and not data_out_tensor_differentiation = EMPTY) then
        -- Check data_out_tensor_differentiation against its expected value for sample 3.
        a_data_out_tensor_differentiation_data_out_tensor_di_sample_3 : assert data_out_tensor_differentiation = data_out_tensor_differentiation_model
          report "TENSOR DIFFERENTIATION: CALCULATED = " & to_string(data_out_tensor_differentiation) & "; CORRECT = " & to_string(data_out_tensor_differentiation_model)
          severity error;

        j := j + 1;
        k := 0;
      elsif (data_out_k_enable_tensor_softmax = '1' and not data_out_tensor_differentiation = EMPTY) then
        -- Check data_out_tensor_differentiation against its expected value for sample 4.
        a_data_out_tensor_differentiation_data_out_tensor_di_sample_4 : assert data_out_tensor_differentiation = data_out_tensor_differentiation_model
          report "TENSOR DIFFERENTIATION: CALCULATED = " & to_string(data_out_tensor_differentiation) & "; CORRECT = " & to_string(data_out_tensor_differentiation_model)
          severity error;

        k := k + 1;
      end if;

      if (ready_tensor_integration = '1' and data_out_i_enable_tensor_integration = '1' and data_out_j_enable_tensor_integration = '1' and data_out_k_enable_tensor_integration = '1') then
        -- Check data_out_tensor_integration against its expected value.
        a_data_out_tensor_integration_data_out_tensor_integr : assert data_out_tensor_integration = data_out_tensor_integration_model
          report "TENSOR INTEGRATION: CALCULATED = " & to_string(data_out_tensor_integration) & "; CORRECT = " & to_string(data_out_tensor_integration_model)
          severity error;

        i := 0;
        j := 0;
        k := 0;
      elsif (data_out_i_enable_tensor_integration = '1' and data_out_j_enable_tensor_integration = '1' and data_out_k_enable_tensor_softmax = '1' and not data_out_tensor_integration = EMPTY) then
        -- Check data_out_tensor_integration against its expected value for sample 2.
        a_data_out_tensor_integration_data_out_tensor_integr_sample_2 : assert data_out_tensor_integration = data_out_tensor_integration_model
          report "TENSOR INTEGRATION: CALCULATED = " & to_string(data_out_tensor_integration) & "; CORRECT = " & to_string(data_out_tensor_integration_model)
          severity error;

        i := i + 1;
        j := 0;
        k := 0;
      elsif (data_out_j_enable_tensor_integration = '1' and data_out_k_enable_tensor_softmax = '1' and not data_out_tensor_integration = EMPTY) then
        -- Check data_out_tensor_integration against its expected value for sample 3.
        a_data_out_tensor_integration_data_out_tensor_integr_sample_3 : assert data_out_tensor_integration = data_out_tensor_integration_model
          report "TENSOR INTEGRATION: CALCULATED = " & to_string(data_out_tensor_integration) & "; CORRECT = " & to_string(data_out_tensor_integration_model)
          severity error;

        j := j + 1;
        k := 0;
      elsif (data_out_k_enable_tensor_softmax = '1' and not data_out_tensor_integration = EMPTY) then
        -- Check data_out_tensor_integration against its expected value for sample 4.
        a_data_out_tensor_integration_data_out_tensor_integr_sample_4 : assert data_out_tensor_integration = data_out_tensor_integration_model
          report "TENSOR INTEGRATION: CALCULATED = " & to_string(data_out_tensor_integration) & "; CORRECT = " & to_string(data_out_tensor_integration_model)
          severity error;

        k := k + 1;
      end if;

      if (ready_tensor_softmax = '1' and data_out_i_enable_tensor_softmax = '1' and data_out_j_enable_tensor_softmax = '1' and data_out_k_enable_tensor_softmax = '1') then
        -- Check data_out_tensor_softmax against its expected value.
        a_data_out_tensor_softmax_data_out_tensor_softmax_mo : assert data_out_tensor_softmax = data_out_tensor_softmax_model
          report "TENSOR SOFTMAX: CALCULATED = " & to_string(data_out_tensor_softmax) & "; CORRECT = " & to_string(data_out_tensor_softmax_model)
          severity error;

        i := 0;
        j := 0;
        k := 0;
      elsif (data_out_i_enable_tensor_softmax = '1' and data_out_j_enable_tensor_softmax = '1' and data_out_k_enable_tensor_softmax = '1' and not data_out_tensor_softmax = EMPTY) then
        -- Check data_out_tensor_softmax against its expected value for sample 2.
        a_data_out_tensor_softmax_data_out_tensor_softmax_mo_sample_2 : assert data_out_tensor_softmax = data_out_tensor_softmax_model
          report "TENSOR SOFTMAX: CALCULATED = " & to_string(data_out_tensor_softmax) & "; CORRECT = " & to_string(data_out_tensor_softmax_model)
          severity error;

        i := i + 1;
        j := 0;
        k := 0;
      elsif (data_out_j_enable_tensor_softmax = '1' and data_out_k_enable_tensor_softmax = '1' and not data_out_tensor_softmax = EMPTY) then
        -- Check data_out_tensor_softmax against its expected value for sample 3.
        a_data_out_tensor_softmax_data_out_tensor_softmax_mo_sample_3 : assert data_out_tensor_softmax = data_out_tensor_softmax_model
          report "TENSOR SOFTMAX: CALCULATED = " & to_string(data_out_tensor_softmax) & "; CORRECT = " & to_string(data_out_tensor_softmax_model)
          severity error;

        j := j + 1;
        k := 0;
      elsif (data_out_k_enable_tensor_softmax = '1' and not data_out_tensor_softmax = EMPTY) then
        -- Check data_out_tensor_softmax against its expected value for sample 4.
        a_data_out_tensor_softmax_data_out_tensor_softmax_mo_sample_4 : assert data_out_tensor_softmax = data_out_tensor_softmax_model
          report "TENSOR SOFTMAX: CALCULATED = " & to_string(data_out_tensor_softmax) & "; CORRECT = " & to_string(data_out_tensor_softmax_model)
          severity error;

        k := k + 1;
      end if;
    end if;

  end process p_tensor_assertion;

end architecture accelerator_calculus_testbench_architecture;
