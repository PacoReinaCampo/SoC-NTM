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
  use ieee.math_real.all;
  use ieee.fixed_pkg.all;
  use ieee.float_pkg.all;
  use work.model_arithmetic_vhdl_pkg.all;

-- Share math declarations across the design units.
package model_math_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- MATH - ALGEBRA
  ------------------------------------------------------------------------------

  -- VECTOR
  component model_dot_product is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the dot product.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the dot product.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Length of the input sequence.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_convolution is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector convolution.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector convolution.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Enable transfers on the data path.
      data_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Length of the input sequence.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_cosine_similarity is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector cosine similarity.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector cosine similarity.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Length of the input sequence.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_multiplication is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector multiplication.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector multiplication.
      start : in    std_logic;
      ready : out   std_logic;

      -- Enable transfers on the data input length path.
      data_in_length_enable : in    std_logic;
      data_in_enable        : in    std_logic;

      -- Enable transfers on the data length path.
      data_length_enable : out   std_logic;
      data_enable        : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_summation is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector summation.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector summation.
      start : in    std_logic;
      ready : out   std_logic;

      -- Enable transfers on the data input length path.
      data_in_length_enable : in    std_logic;
      data_in_enable        : in    std_logic;

      -- Enable transfers on the data length path.
      data_length_enable : out   std_logic;
      data_enable        : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_module is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector module.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector module.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_enable : in    std_logic;

      -- Enable transfers on the data path.
      data_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Length of the input sequence.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- MATRIX
  component model_matrix_convolution is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix convolution.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix convolution.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix convolution.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_vector_convolution is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix vector convolution.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix vector convolution.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_enable   : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix vector convolution.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_inverse is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix inverse.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix inverse.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix inverse.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_multiplication is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix multiplication.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix multiplication.
      start : in    std_logic;
      ready : out   std_logic;

      -- Enable transfers on the data input length path.
      data_in_length_enable : in    std_logic;
      data_in_i_enable      : in    std_logic;
      data_in_j_enable      : in    std_logic;

      -- Enable transfers on the data length path.
      data_length_enable : out   std_logic;
      data_i_enable      : out   std_logic;
      data_j_enable      : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix multiplication.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_product is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix product.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix product.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix product.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_vector_product is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix vector product.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix vector product.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_enable   : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix vector product.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_transpose_vector_product is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the transpose vector product.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the transpose vector product.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Enable transfers on the data path.
      data_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the transpose vector product.
      size_a_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operands for the transpose vector product.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_summation is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix summation.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix summation.
      start : in    std_logic;
      ready : out   std_logic;

      -- Enable transfers on the data input length path.
      data_in_length_enable : in    std_logic;
      data_in_i_enable      : in    std_logic;
      data_in_j_enable      : in    std_logic;

      -- Enable transfers on the data length path.
      data_length_enable : out   std_logic;
      data_i_enable      : out   std_logic;
      data_j_enable      : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix summation.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_transpose is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix transpose.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix transpose.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix transpose.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- TENSOR
  component model_tensor_convolution is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor convolution.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor convolution.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor convolution.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_matrix_convolution is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor matrix convolution.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor matrix convolution.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor matrix convolution.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_inverse is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor inverse.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor inverse.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;
      data_in_k_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor inverse.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_product is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor product.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor product.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor product.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_matrix_product is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor matrix product.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor matrix product.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor matrix product.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_transpose is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor transpose.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor transpose.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;
      data_in_k_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor transpose.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- MATH - SERIES
  ------------------------------------------------------------------------------

  -- SCALAR
  component model_scalar_cosh_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar cosh function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar cosh function.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input data for the current operation.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_exponentiator_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar exponentiator function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar exponentiator function.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input data for the current operation.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_logarithm_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar logarithm function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar logarithm function.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input data for the current operation.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_power_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar power function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar power function.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input operands for the scalar power function.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_sinh_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar sinh function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar sinh function.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input data for the current operation.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_sqrt_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar sqrt function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar sqrt function.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input data for the current operation.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_tanh_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar tanh function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar tanh function.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input data for the current operation.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- VECTOR
  component model_vector_cosh_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector cosh function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector cosh function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_exponentiator_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector exponentiator function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector exponentiator function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_logarithm_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector logarithm function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector logarithm function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_power_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector power function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector power function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_sinh_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector sinh function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector sinh function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_sqrt_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector sqrt function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector sqrt function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_tanh_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector tanh function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector tanh function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- MATRIX
  component model_matrix_cosh_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix cosh function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix cosh function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix cosh function.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_exponentiator_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix exponentiator function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix exponentiator function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix exponentiator function.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_logarithm_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix logarithm function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix logarithm function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix logarithm function.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_power_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix power function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix power function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix power function.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_sinh_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix sinh function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix sinh function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix sinh function.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_sqrt_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix sqrt function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix sqrt function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix sqrt function.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_tanh_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix tanh function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix tanh function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix tanh function.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- MATH - FUNCTION
  ------------------------------------------------------------------------------

  -- SCALAR
  component model_scalar_logistic_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar logistic function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar logistic function.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input data for the current operation.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_oneplus_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar oneplus function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar oneplus function.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input data for the current operation.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- VECTOR
  component model_vector_logistic_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector logistic function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector logistic function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_oneplus_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector oneplus function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector oneplus function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- MATRIX
  component model_matrix_logistic_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix logistic function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix logistic function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix logistic function.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_oneplus_function is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix oneplus function.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix oneplus function.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix oneplus function.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- MATH - CALCULUS
  ------------------------------------------------------------------------------

  -- VECTOR
  component model_vector_differentiation is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector differentiation.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector differentiation.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_enable : in    std_logic;

      -- Enable transfers on the data path.
      data_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_integration is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector integration.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector integration.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_enable : in    std_logic;

      -- Enable transfers on the data path.
      data_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_softmax is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector softmax.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector softmax.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_enable : in    std_logic;

      -- Enable transfers on the data path.
      data_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_enable : out   std_logic;

      -- DATA
      -- Number of elements in the input.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- MATRIX
  component model_matrix_differentiation is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix differentiation.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix differentiation.
      start : in    std_logic;
      ready : out   std_logic;

      -- Interface value for control.
      control : in    std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix differentiation.
      size_i_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      length_j_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_integration is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix integration.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix integration.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix integration.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_softmax is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix softmax.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix softmax.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix softmax.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- TENSOR
  component model_tensor_differentiation is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor differentiation.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor differentiation.
      start : in    std_logic;
      ready : out   std_logic;

      -- Interface value for control.
      control : in    std_logic_vector(1 downto 0);

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;
      data_in_k_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor differentiation.
      size_i_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      length_j_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      length_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_integration is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor integration.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor integration.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;
      data_in_k_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor integration.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_softmax is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor softmax.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor softmax.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the data input.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;
      data_in_k_enable : in    std_logic;

      -- Enable transfers on the data i path.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor softmax.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- MATH - ALGEBRA
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar summation.

  function function_scalar_summation (
    -- Length of the input sequence.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for scalar input.
    scalar_input : vector_buffer_t

  ) return std_logic_vector;

  -- VECTOR

  -- Compute the dot product.

  function function_dot_product (
    -- Length of the input sequence.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t

  ) return vector_buffer_t;

  -- Compute the vector convolution.

  function function_vector_convolution (
    -- Length of the input sequence.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t

  ) return vector_buffer_t;

  -- Compute the vector cosine similarity.

  function function_vector_cosine_similarity (
    -- Length of the input sequence.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t

  ) return vector_buffer_t;

  -- Compute the vector module.

  function function_vector_module (
    -- Length of the input sequence.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t

  ) return vector_buffer_t;

  -- Compute the vector multiplication.

  function function_vector_multiplication (
    -- Number of elements in the input.
    size_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : matrix_buffer_t

  ) return vector_buffer_t;

  -- Compute the vector summation.

  function function_vector_summation (
    -- Number of elements in the input.
    size_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : matrix_buffer_t

  ) return vector_buffer_t;

  -- MATRIX

  -- Compute the matrix convolution.

  function function_matrix_convolution (
    -- Dimension limits for matrix convolution.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t

  ) return matrix_buffer_t;

  -- Compute the matrix vector convolution.

  function function_matrix_vector_convolution (
    -- Dimension limits for matrix vector convolution.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the matrix inverse.

  function function_matrix_inverse (
    -- Dimension limits for matrix inverse.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t

  ) return matrix_buffer_t;

  -- Compute the matrix multiplication.

  function function_matrix_multiplication (
    -- Dimension limits for matrix multiplication.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : tensor_buffer_t

  ) return matrix_buffer_t;

  -- Compute the matrix product.

  function function_matrix_product (
    -- Dimension limits for matrix product.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t

  ) return matrix_buffer_t;

  -- Compute the matrix vector product.

  function function_matrix_vector_product (
    -- Dimension limits for matrix vector product.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the transpose vector product.

  function function_transpose_vector_product (
    -- Dimension limits for transpose vector product.
    size_a_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t
  ) return matrix_buffer_t;

  -- Compute the matrix summation.

  function function_matrix_summation (
    -- Dimension limits for matrix summation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : tensor_buffer_t

  ) return matrix_buffer_t;

  -- Compute the matrix transpose.

  function function_matrix_transpose (
    -- Dimension limits for matrix transpose.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t

  ) return matrix_buffer_t;

  -- TENSOR

  -- Compute the tensor convolution.

  function function_tensor_convolution (
    -- Dimension limits for tensor convolution.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t

  ) return tensor_buffer_t;

  -- Compute the tensor matrix convolution.

  function function_tensor_matrix_convolution (
    -- Dimension limits for tensor matrix convolution.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the tensor inverse.

  function function_tensor_inverse (
    -- Dimension limits for tensor inverse.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for tensor input.
    tensor_input : tensor_buffer_t

  ) return tensor_buffer_t;

  -- Compute the tensor product.

  function function_tensor_product (
    -- Dimension limits for tensor product.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t

  ) return tensor_buffer_t;

  -- Compute the tensor matrix product.

  function function_tensor_matrix_product (
    -- Dimension limits for tensor matrix product.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the tensor transpose.

  function function_tensor_transpose (
    -- Dimension limits for tensor transpose.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for tensor input.
    tensor_input : tensor_buffer_t

  ) return tensor_buffer_t;

  ------------------------------------------------------------------------------
  -- MATH - FUNCTION
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar logistic.

  function function_scalar_logistic (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Compute the scalar oneplus.

  function function_scalar_oneplus (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- VECTOR

  -- Compute the vector logistic.

  function function_vector_logistic (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the vector oneplus.

  function function_vector_oneplus (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t;

  -- MATRIX

  -- Compute the matrix logistic.

  function function_matrix_logistic (
    -- Dimension limits for matrix logistic.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the matrix oneplus.

  function function_matrix_oneplus (
    -- Dimension limits for matrix oneplus.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t;

  ------------------------------------------------------------------------------
  -- MATH - CALCULUS
  ------------------------------------------------------------------------------

  -- VECTOR

  -- Compute the vector differentiation.

  function function_vector_differentiation (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the vector integration.

  function function_vector_integration (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the vector softmax.

  function function_vector_softmax (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t;

  -- MATRIX

  -- Compute the matrix differentiation.

  function function_matrix_differentiation (
    -- Interface value for control.
    control : std_logic;

    -- Dimension limits for matrix differentiation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for length i in.
    length_i_in : std_logic_vector(DATA_SIZE - 1 downto 0);
    length_j_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the matrix integration.

  function function_matrix_integration (
    -- Dimension limits for matrix integration.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the matrix softmax.

  function function_matrix_softmax (
    -- Dimension limits for matrix softmax.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- TENSOR

  -- Compute the tensor differentiation.

  function function_tensor_differentiation (
    -- Interface value for control.
    control : std_logic_vector(1 downto 0);

    -- Dimension limits for tensor differentiation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for length i in.
    length_i_in : std_logic_vector(DATA_SIZE - 1 downto 0);
    length_j_in : std_logic_vector(DATA_SIZE - 1 downto 0);
    length_k_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for tensor input.
    tensor_input : tensor_buffer_t
  ) return tensor_buffer_t;

  -- Compute the tensor integration.

  function function_tensor_integration (
    -- Dimension limits for tensor integration.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for tensor input.
    tensor_input : tensor_buffer_t
  ) return tensor_buffer_t;

  -- Compute the tensor softmax.

  function function_tensor_softmax (
    -- Dimension limits for tensor softmax.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for tensor input.
    tensor_input : tensor_buffer_t
  ) return tensor_buffer_t;

  ------------------------------------------------------------------------------
  -- MATH - SERIES
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar cosh.

  function function_scalar_cosh (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Compute the scalar exponentiator.

  function function_scalar_exponentiator (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Compute the scalar sqrt.

  function function_scalar_sqrt (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Compute the scalar power.

  function function_scalar_power (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Compute the scalar logarithm.

  function function_scalar_logarithm (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Compute the scalar sinh.

  function function_scalar_sinh (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Compute the scalar tanh.

  function function_scalar_tanh (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- VECTOR

  -- Compute the vector cosh.

  function function_vector_cosh (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t

  ) return vector_buffer_t;

  -- Compute the vector exponentiator.

  function function_vector_exponentiator (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t

  ) return vector_buffer_t;

  -- Compute the vector sqrt.

  function function_vector_sqrt (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t

  ) return vector_buffer_t;

  -- Compute the vector power.

  function function_vector_power (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t

  ) return vector_buffer_t;

  -- Compute the vector logarithm.

  function function_vector_logarithm (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t

  ) return vector_buffer_t;

  -- Compute the vector sinh.

  function function_vector_sinh (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t

  ) return vector_buffer_t;

  -- Compute the vector tanh.

  function function_vector_tanh (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t

  ) return vector_buffer_t;

  -- MATRIX

  -- Compute the matrix cosh.

  function function_matrix_cosh (
    -- Dimension limits for matrix cosh.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t

  ) return matrix_buffer_t;

  -- Compute the matrix exponentiator.

  function function_matrix_exponentiator (
    -- Dimension limits for matrix exponentiator.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t

  ) return matrix_buffer_t;

  -- Compute the matrix sqrt.

  function function_matrix_sqrt (
    -- Dimension limits for matrix sqrt.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t

  ) return matrix_buffer_t;

  -- Compute the matrix power.

  function function_matrix_power (
    -- Dimension limits for matrix power.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t

  ) return matrix_buffer_t;

  -- Compute the matrix logarithm.

  function function_matrix_logarithm (
    -- Dimension limits for matrix logarithm.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t

  ) return matrix_buffer_t;

  -- Compute the matrix sinh.

  function function_matrix_sinh (
    -- Dimension limits for matrix sinh.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t

  ) return matrix_buffer_t;

  -- Compute the matrix tanh.

  function function_matrix_tanh (
    -- Dimension limits for matrix tanh.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t

  ) return matrix_buffer_t;

  ------------------------------------------------------------------------------
  -- MATH - STATITICS
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the model scalar mean.

  function function_model_scalar_mean (
    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for scalar input.
    scalar_input : vector_buffer_t
  ) return std_logic_vector;

  -- Compute the model scalar deviation.

  function function_model_scalar_deviation (
    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for scalar input.
    scalar_input : vector_buffer_t;
    scalar_mean  : std_logic_vector
  ) return std_logic_vector;

  -- VECTOR

  -- Compute the model vector mean.

  function function_model_vector_mean (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : matrix_buffer_t
  ) return vector_buffer_t;

  -- Compute the model vector deviation.

  function function_model_vector_deviation (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for vector input.
    vector_input : matrix_buffer_t;
    vector_mean  : vector_buffer_t
  ) return vector_buffer_t;

  -- MATRIX

  -- Compute the model matrix mean.

  function function_model_matrix_mean (
    -- Dimension limits for matrix mean.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : tensor_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model matrix deviation.

  function function_model_matrix_deviation (
    -- Dimension limits for matrix deviation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for matrix input.
    matrix_input : tensor_buffer_t;
    matrix_mean  : matrix_buffer_t
  ) return matrix_buffer_t;

end package model_math_vhdl_pkg;

package body model_math_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- MATH - ALGEBRA
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar summation.

  function function_scalar_summation (
    -- Length of the input sequence.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for scalar input.
    scalar_input : vector_buffer_t

  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := ZERO_DATA;

    for t in 0 to to_integer(unsigned(length_in)) - 1 loop

      scalar_output := function_scalar_float_adder (
                                                    OPERATION => '0',

                                                    scalar_a_input => scalar_output,
                                                    scalar_b_input => scalar_input(t)
                                                  );

    end loop;

    return scalar_output;

  end function function_scalar_summation;

  -- VECTOR

  -- Compute the dot product.

  function function_dot_product (
    -- Length of the input sequence.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t

  ) return vector_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    vector_output := (others => ZERO_DATA);

    for i in 0 to to_integer(unsigned(length_in)) - 1 loop

      scalar_operation_int := function_scalar_float_multiplier (
                                                                scalar_a_input => vector_a_input(i),
                                                                scalar_b_input => vector_b_input(i)
                                                              );

      vector_output(i) := function_scalar_float_adder (
                                                       OPERATION => '0',

                                                       scalar_a_input => scalar_operation_int,
                                                       scalar_b_input => vector_output(i)
                                                     );

    end loop;

    return vector_output;

  end function function_dot_product;

  -- Compute the vector convolution.

  function function_vector_convolution (
    -- Length of the input sequence.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t

  ) return vector_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(length_in)) - 1 loop

      vector_output(i) := ZERO_DATA;

      for m in 0 to i loop

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(m),
                                                                  scalar_b_input => vector_b_input(i - m)
                                                                );

        vector_output(i) := function_scalar_float_adder (
                                                         OPERATION => '0',

                                                         scalar_a_input => scalar_operation_int,
                                                         scalar_b_input => vector_output(i)
                                                       );

      end loop;

    end loop;

    return vector_output;

  end function function_vector_convolution;

  -- Compute the vector cosine similarity.

  function function_vector_cosine_similarity (
    -- Length of the input sequence.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t

  ) return vector_buffer_t is

    -- Working values for dot.
    variable dot           : std_logic_vector(DATA_SIZE - 1 downto 0) := ZERO_DATA;
    variable norm_a        : std_logic_vector(DATA_SIZE - 1 downto 0) := ZERO_DATA;
    variable norm_b        : std_logic_vector(DATA_SIZE - 1 downto 0) := ZERO_DATA;
    variable denominator   : std_logic_vector(DATA_SIZE - 1 downto 0) := ZERO_DATA;
    variable vector_output : vector_buffer_t                          := (others => ZERO_DATA);

  begin

    -- Prefix results support streaming. Empty memory rows have zero similarity.
    for i in 0 to to_integer(unsigned(length_in)) - 1 loop

      dot    := function_scalar_float_adder('0', dot, function_scalar_float_multiplier(vector_a_input(i), vector_b_input(i)));
      norm_a := function_scalar_float_adder('0', norm_a, function_scalar_float_multiplier(vector_a_input(i), vector_a_input(i)));
      norm_b := function_scalar_float_adder('0', norm_b, function_scalar_float_multiplier(vector_b_input(i), vector_b_input(i)));

      if norm_a = norm_b then
        denominator := norm_a;
      else
        denominator := function_scalar_float_multiplier(function_scalar_sqrt(norm_a), function_scalar_sqrt(norm_b));
      end if;

      if denominator /= ZERO_DATA then
        vector_output(i) := function_scalar_float_divider(dot, denominator);
      end if;

    end loop;

    return vector_output;

  end function function_vector_cosine_similarity;

  -- Compute the vector module.

  function function_vector_module (
    -- Length of the input sequence.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t

  ) return vector_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    vector_output := (others => ZERO_DATA);

    for i in 0 to to_integer(unsigned(length_in)) - 1 loop

      scalar_operation_int := function_scalar_float_multiplier (
                                                                scalar_a_input => vector_input(i),
                                                                scalar_b_input => vector_input(i)
                                                              );

      vector_output(i) := function_scalar_float_adder (
                                                       OPERATION => '0',

                                                       scalar_a_input => scalar_operation_int,
                                                       scalar_b_input => vector_output(i)
                                                     );

    end loop;

    for i in 0 to to_integer(unsigned(length_in)) - 1 loop

      vector_output(i) := function_scalar_sqrt (
                                                scalar_input => vector_output(i)
                                              );

    end loop;

    return vector_output;

  end function function_vector_module;

  -- Compute the vector multiplication.

  function function_vector_multiplication (
    -- Number of elements in the input.
    size_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : matrix_buffer_t

  ) return vector_buffer_t is

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := ONE_DATA;

    end loop;

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      for t in 0 to to_integer(unsigned(length_in)) - 1 loop

        vector_output(i) := function_scalar_float_multiplier (
                                                              scalar_a_input => vector_output(i),
                                                              scalar_b_input => vector_input(i, t)
                                                            );

      end loop;

    end loop;

    return vector_output;

  end function function_vector_multiplication;

  -- Compute the vector summation.

  function function_vector_summation (
    -- Number of elements in the input.
    size_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : matrix_buffer_t

  ) return vector_buffer_t is

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    vector_output := (others => ZERO_DATA);

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      for t in 0 to to_integer(unsigned(length_in)) - 1 loop

        vector_output(i) := function_scalar_float_adder (
                                                         OPERATION => '0',
                                                         scalar_a_input => vector_output(i),
                                                         scalar_b_input => vector_input(i, t)
                                                       );

      end loop;

    end loop;

    return vector_output;

  end function function_vector_summation;

  -- MATRIX

  -- Compute the matrix convolution.

  function function_matrix_convolution (
    -- Dimension limits for matrix convolution.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_b_j_in)) - 1 loop

        matrix_output(i, j) := ZERO_DATA;

        for m in 0 to i loop

          for n in 0 to j loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => matrix_a_input(m, n),
                                                                      scalar_b_input => matrix_b_input(i - m, j - n)
                                                                    );

            matrix_output(i, j) := function_scalar_float_adder (
                                                                OPERATION => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_output(i, j)
                                                              );

          end loop;

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_convolution;

  -- Compute the matrix vector convolution.

  function function_matrix_vector_convolution (
    -- Dimension limits for matrix vector convolution.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      vector_output(i) := ZERO_DATA;

      for j in 0 to to_integer(unsigned(size_a_j_in)) - 1 loop

        for m in 0 to i loop

          for n in 0 to j loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => matrix_a_input(m, n),
                                                                      scalar_b_input => vector_b_input(j - n)
                                                                    );

            vector_output(i) := function_scalar_float_adder (
                                                             OPERATION => '0',

                                                             scalar_a_input => scalar_operation_int,
                                                             scalar_b_input => vector_output(i)
                                                           );

          end loop;

        end loop;

      end loop;

    end loop;

    return vector_output;

  end function function_matrix_vector_convolution;

  -- Compute the matrix inverse.

  function function_matrix_inverse (
    -- Dimension limits for matrix inverse.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Indexed storage for augmented vector buffer.

    type augmented_vector_buffer_t is array(2 * CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Indexed storage for augmented matrix buffer.

    type augmented_matrix_buffer_t is array(CONTROL_SIZE - 1 downto 0, 2 * CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for n.
    variable n : integer;

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

    -- Working values for vector input internal.
    variable vector_in_int : augmented_vector_buffer_t;
    variable matrix_in_int : augmented_matrix_buffer_t;

    -- Working values for scalar ratio internal.
    variable scalar_ratio_int : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable scalar_sum_int   : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    if size_i_in /= size_j_in then
      return (others => (others => (others => 'X')));
    end if;

    -- Augmenting Identity Matrix of Order SIZE_IN
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_in_int(i, j) := matrix_input(i, j);

        if (i = j) then
          matrix_in_int(i, j + to_integer(unsigned(size_j_in))) := ONE_DATA;
        else
          matrix_in_int(i, j + to_integer(unsigned(size_j_in))) := ZERO_DATA;
        end if;

      end loop;

    end loop;

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      -- Search the reduced matrix. A singular matrix has no inverse.
      n := i;

      while n < to_integer(unsigned(size_i_in)) loop

        exit when matrix_in_int(n, i)(DATA_SIZE - 2 downto 0) /= ZERO_DATA(DATA_SIZE - 2 downto 0);
        n := n + 1;

      end loop;

      if n = to_integer(unsigned(size_i_in)) then
        return (others => (others => (others => 'X')));
      elsif n /= i then

        for j in 0 to 2 * to_integer(unsigned(size_j_in)) - 1 loop

          vector_in_int(j)    := matrix_in_int(i, j);
          matrix_in_int(i, j) := matrix_in_int(n, j);
          matrix_in_int(n, j) := vector_in_int(j);

        end loop;

      end if;

      -- Applying Gauss Jordan Elimination
      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        if (i /= j) then
          scalar_ratio_int := function_scalar_float_divider (
                                                             scalar_a_input => matrix_in_int(j, i),
                                                             scalar_b_input => matrix_in_int(i, i)
                                                           );

          for m in 0 to 2 * to_integer(unsigned(size_j_in)) - 1 loop

            scalar_sum_int := function_scalar_float_multiplier (
                                                                scalar_a_input => scalar_ratio_int,
                                                                scalar_b_input => matrix_in_int(i, m)
                                                              );

            matrix_in_int(j, m) := function_scalar_float_adder (
                                                                OPERATION => '1',

                                                                scalar_a_input => matrix_in_int(j, m),
                                                                scalar_b_input => scalar_sum_int
                                                              );

          end loop;

        end if;

      end loop;

    end loop;

    -- Row Operation to Make Principal Diagonal to 1
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in to_integer(unsigned(size_j_in)) to 2 * to_integer(unsigned(size_j_in)) - 1 loop

        matrix_in_int(i, j) := function_scalar_float_divider (
                                                              scalar_a_input => matrix_in_int(i, j),
                                                              scalar_b_input => matrix_in_int(i, i)
                                                            );

      end loop;

    end loop;

    -- Output
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := matrix_in_int(i, j + to_integer(unsigned(size_j_in)));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_inverse;

  -- Compute the matrix multiplication.

  function function_matrix_multiplication (
    -- Dimension limits for matrix multiplication.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : tensor_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := ONE_DATA;

      end loop;

    end loop;

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for t in 0 to to_integer(unsigned(length_in)) - 1 loop

          matrix_output(i, j) := function_scalar_float_multiplier (
                                                                   scalar_a_input => matrix_output(i, j),
                                                                   scalar_b_input => matrix_input(i, j, t)
                                                                 );

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_multiplication;

  -- Compute the matrix product.

  function function_matrix_product (
    -- Dimension limits for matrix product.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_b_j_in)) - 1 loop

        matrix_output(i, j) := ZERO_DATA;

        for m in 0 to to_integer(unsigned(size_a_j_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => matrix_a_input(i, m),
                                                                    scalar_b_input => matrix_b_input(m, j)
                                                                  );

          matrix_output(i, j) := function_scalar_float_adder (
                                                              OPERATION => '0',

                                                              scalar_a_input => scalar_operation_int,
                                                              scalar_b_input => matrix_output(i, j)
                                                            );

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_product;

  -- Compute the matrix vector product.

  function function_matrix_vector_product (
    -- Dimension limits for matrix vector product.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      vector_output(i) := ZERO_DATA;

      for m in 0 to to_integer(unsigned(size_a_j_in)) - 1 loop

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => matrix_a_input(i, m),
                                                                  scalar_b_input => vector_b_input(m)
                                                                );

        vector_output(i) := function_scalar_float_adder (
                                                         OPERATION => '0',

                                                         scalar_a_input => scalar_operation_int,
                                                         scalar_b_input => vector_output(i)
                                                       );

      end loop;

    end loop;

    return vector_output;

  end function function_matrix_vector_product;

  -- Compute the transpose vector product.

  function function_transpose_vector_product (
    -- Dimension limits for transpose vector product.
    size_a_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Outer product, one multiplication per output element.
    for i in 0 to to_integer(unsigned(size_a_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_b_in)) - 1 loop

        matrix_output(i, j) := function_scalar_float_multiplier(vector_a_input(i), vector_b_input(j));

      end loop;

    end loop;

    return matrix_output;

  end function function_transpose_vector_product;

  -- Compute the matrix summation.

  function function_matrix_summation (
    -- Dimension limits for matrix summation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : tensor_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    matrix_output := (others => (others => ZERO_DATA));

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for t in 0 to to_integer(unsigned(length_in)) - 1 loop

          matrix_output(i, j) := function_scalar_float_adder (
                                                              OPERATION => '0',

                                                              scalar_a_input => matrix_output(i, j),
                                                              scalar_b_input => matrix_input(i, j, t)
                                                            );

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_summation;

  -- Compute the matrix transpose.

  function function_matrix_transpose (
    -- Dimension limits for matrix transpose.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := matrix_input(j, i);

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_transpose;

  -- TENSOR

  -- Compute the tensor convolution.

  function function_tensor_convolution (
    -- Dimension limits for tensor convolution.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_b_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_b_k_in)) - 1 loop

          tensor_output(i, j, k) := ZERO_DATA;

          for m in 0 to i loop

            for n in 0 to j loop

              for p in 0 to k loop

                scalar_operation_int := function_scalar_float_multiplier (
                                                                          scalar_a_input => tensor_a_input(m, n, p),
                                                                          scalar_b_input => tensor_b_input(i - m, j - n, k - p)
                                                                        );

                tensor_output(i, j, k) := function_scalar_float_adder (
                                                                       OPERATION => '0',

                                                                       scalar_a_input => scalar_operation_int,
                                                                       scalar_b_input => tensor_output(i, j, k)
                                                                     );

              end loop;

            end loop;

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_convolution;

  -- Compute the tensor matrix convolution.

  function function_tensor_matrix_convolution (
    -- Dimension limits for tensor matrix convolution.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_b_j_in)) - 1 loop

        matrix_output(i, j) := ZERO_DATA;

        for k in 0 to to_integer(unsigned(size_a_k_in)) - 1 loop

          for m in 0 to i loop

            for n in 0 to j loop

              for p in 0 to k loop

                scalar_operation_int := function_scalar_float_multiplier (
                                                                          scalar_a_input => tensor_a_input(m, n, p),
                                                                          scalar_b_input => matrix_b_input(i - m, j - n)
                                                                        );

                matrix_output(i, j) := function_scalar_float_adder (
                                                                    OPERATION => '0',

                                                                    scalar_a_input => scalar_operation_int,
                                                                    scalar_b_input => matrix_output(i, j)
                                                                  );

              end loop;

            end loop;

          end loop;

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_tensor_matrix_convolution;

  -- Compute the tensor inverse.

  function function_tensor_inverse (
    -- Dimension limits for tensor inverse.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for tensor input.
    tensor_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

    -- Local storage for tensor input internal.
    variable tensor_in_int : tensor_buffer_t;

    -- Working values for data interchange input internal.
    variable data_interchange_in_int  : vector_buffer_t;
    variable data_interchange_out_int : vector_buffer_t;

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for data quotient internal.
    variable data_quotient_int : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    tensor_in_int := tensor_input;

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          if (i = j and j = k) then
            tensor_output(i, j, k) := ONE_DATA;
          else
            tensor_output(i, j, k) := ZERO_DATA;
          end if;

        end loop;

      end loop;

    end loop;

    for m in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      if (tensor_in_int(m, m, m) = ZERO_DATA) then

        for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

          if (tensor_in_int(i, m, m) /= ZERO_DATA) then

            for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

              if (tensor_in_int(i, j, m) /= ZERO_DATA) then

                for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

                  data_interchange_in_int(k)  := tensor_in_int(m, m, k);
                  data_interchange_out_int(k) := tensor_output(m, m, k);

                  tensor_in_int(m, m, k) := tensor_in_int(i, j, k);
                  tensor_output(m, m, k) := tensor_output(i, j, k);

                  tensor_in_int(i, j, k) := data_interchange_in_int(k);
                  tensor_output(i, j, k) := data_interchange_out_int(k);

                end loop;

              end if;

            end loop;

          end if;

        end loop;

      end if;

      for i in m + 1 to to_integer(unsigned(size_i_in)) - 1 loop

        data_quotient_int := function_scalar_float_divider (
                                                            scalar_a_input => tensor_in_int(i, m, m),
                                                            scalar_b_input => tensor_in_int(m, m, m)
                                                          );

        for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

          for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => data_quotient_int,
                                                                      scalar_b_input => tensor_in_int(m, j, k)
                                                                    );

            tensor_in_int(i, j, k) := function_scalar_float_adder (
                                                                   OPERATION => '1',

                                                                   scalar_a_input => tensor_in_int(i, j, k),
                                                                   scalar_b_input => scalar_operation_int
                                                                 );

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => data_quotient_int,
                                                                      scalar_b_input => tensor_output(m, j, k)
                                                                    );

            tensor_output(i, j, k) := function_scalar_float_adder (
                                                                   OPERATION => '1',

                                                                   scalar_a_input => tensor_output(i, j, k),
                                                                   scalar_b_input => scalar_operation_int
                                                                 );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_inverse;

  -- Compute the tensor product.

  function function_tensor_product (
    -- Dimension limits for tensor product.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_b_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_b_k_in)) - 1 loop

          tensor_output(i, j, k) := ZERO_DATA;

          for m in 0 to to_integer(unsigned(size_a_j_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => tensor_a_input(i, j, m),
                                                                      scalar_b_input => tensor_b_input(i, m, k)
                                                                    );

            tensor_output(i, j, k) := function_scalar_float_adder (
                                                                   OPERATION => '0',

                                                                   scalar_a_input => scalar_operation_int,
                                                                   scalar_b_input => tensor_output(i, j, k)
                                                                 );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_product;

  -- Compute the tensor matrix product.

  function function_tensor_matrix_product (
    -- Dimension limits for tensor matrix product.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_a_j_in)) - 1 loop

        matrix_output(i, j) := ZERO_DATA;

        for m in 0 to to_integer(unsigned(size_a_k_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => tensor_a_input(i, j, m),
                                                                    scalar_b_input => matrix_b_input(i, m)
                                                                  );

          matrix_output(i, j) := function_scalar_float_adder (
                                                              OPERATION => '0',

                                                              scalar_a_input => scalar_operation_int,
                                                              scalar_b_input => matrix_output(i, j)
                                                            );

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_tensor_matrix_product;

  -- Compute the tensor transpose.

  function function_tensor_transpose (
    -- Dimension limits for tensor transpose.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for tensor input.
    tensor_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := tensor_input(i, j, k);

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_transpose;

  ------------------------------------------------------------------------------
  -- MATH - FUNCTION
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar logistic.

  function function_scalar_logistic (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_operation_int := function_scalar_exponentiator (
                                                           scalar_input => scalar_input
                                                         );

    scalar_operation_int := function_scalar_float_divider (
                                                           scalar_a_input => ONE_DATA,
                                                           scalar_b_input => scalar_operation_int
                                                         );

    scalar_operation_int := function_scalar_float_adder (
                                                         OPERATION => '0',

                                                         scalar_a_input => ONE_DATA,
                                                         scalar_b_input => scalar_operation_int
                                                       );

    scalar_output := function_scalar_float_divider (
                                                    scalar_a_input => ONE_DATA,
                                                    scalar_b_input => scalar_operation_int
                                                  );

    return scalar_output;

  end function function_scalar_logistic;

  -- Compute the scalar oneplus.

  function function_scalar_oneplus (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_operation_int := function_scalar_exponentiator (
                                                           scalar_input => scalar_input
                                                         );

    scalar_operation_int := function_scalar_float_adder (
                                                         OPERATION => '0',

                                                         scalar_a_input => ONE_DATA,
                                                         scalar_b_input => scalar_operation_int
                                                       );

    scalar_operation_int := function_scalar_logarithm (
                                                       scalar_input => scalar_operation_int
                                                     );

    scalar_output := function_scalar_float_adder (
                                                  OPERATION => '0',

                                                  scalar_a_input => ONE_DATA,
                                                  scalar_b_input => scalar_operation_int
                                                );

    return scalar_output;

  end function function_scalar_oneplus;

  -- VECTOR

  -- Compute the vector logistic.

  function function_vector_logistic (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      scalar_operation_int := function_scalar_exponentiator (
                                                             scalar_input => vector_input(i)
                                                           );

      scalar_operation_int := function_scalar_float_divider (
                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => scalar_operation_int
                                                           );

      scalar_operation_int := function_scalar_float_adder (
                                                           OPERATION => '0',

                                                           scalar_a_input => ONE_DATA,
                                                           scalar_b_input => scalar_operation_int
                                                         );

      vector_output(i) := function_scalar_float_divider (
                                                         scalar_a_input => ONE_DATA,
                                                         scalar_b_input => scalar_operation_int
                                                       );

    end loop;

    return vector_output;

  end function function_vector_logistic;

  -- Compute the vector oneplus.

  function function_vector_oneplus (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      scalar_operation_int := function_scalar_exponentiator (
                                                             scalar_input => vector_input(i)
                                                           );

      scalar_operation_int := function_scalar_float_adder (
                                                           OPERATION => '0',

                                                           scalar_a_input => ONE_DATA,
                                                           scalar_b_input => scalar_operation_int
                                                         );

      scalar_operation_int := function_scalar_logarithm (
                                                         scalar_input => scalar_operation_int
                                                       );

      vector_output(i) := function_scalar_float_adder (
                                                       OPERATION => '0',

                                                       scalar_a_input => ONE_DATA,
                                                       scalar_b_input => scalar_operation_int
                                                     );

    end loop;

    return vector_output;

  end function function_vector_oneplus;

  -- MATRIX

  -- Compute the matrix logistic.

  function function_matrix_logistic (
    -- Dimension limits for matrix logistic.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        scalar_operation_int := function_scalar_exponentiator (
                                                               scalar_input => matrix_input(i, j)
                                                             );

        scalar_operation_int := function_scalar_float_divider (
                                                               scalar_a_input => ONE_DATA,
                                                               scalar_b_input => scalar_operation_int
                                                             );

        scalar_operation_int := function_scalar_float_adder (
                                                             OPERATION => '0',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => scalar_operation_int
                                                           );

        matrix_output(i, j) := function_scalar_float_divider (
                                                              scalar_a_input => ONE_DATA,
                                                              scalar_b_input => scalar_operation_int
                                                            );

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_logistic;

  -- Compute the matrix oneplus.

  function function_matrix_oneplus (
    -- Dimension limits for matrix oneplus.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        scalar_operation_int := function_scalar_exponentiator (
                                                               scalar_input => matrix_input(i, j)
                                                             );

        scalar_operation_int := function_scalar_float_adder (
                                                             OPERATION => '0',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => scalar_operation_int
                                                           );

        scalar_operation_int := function_scalar_logarithm (
                                                           scalar_input => scalar_operation_int
                                                         );

        matrix_output(i, j) := function_scalar_float_adder (
                                                            OPERATION => '0',

                                                            scalar_a_input => ONE_DATA,
                                                            scalar_b_input => scalar_operation_int
                                                          );

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_oneplus;

  ------------------------------------------------------------------------------
  -- MATH - CALCULUS
  ------------------------------------------------------------------------------

  -- VECTOR

  -- Compute the vector differentiation.

  function function_vector_differentiation (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      if (i = 0) then
        vector_output(i) := ZERO_DATA;
      else
        scalar_operation_int := function_scalar_float_adder (
                                                             OPERATION => '1',

                                                             scalar_a_input => vector_input(i),
                                                             scalar_b_input => vector_input(i - 1)
                                                           );

        vector_output(i) := function_scalar_float_divider (
                                                           scalar_a_input => scalar_operation_int,
                                                           scalar_b_input => length_in
                                                         );
      end if;

    end loop;

    return vector_output;

  end function function_vector_differentiation;

  -- Compute the vector integration.

  function function_vector_integration (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := ZERO_DATA;

      scalar_operation_int := function_scalar_float_multiplier (
                                                                scalar_a_input => vector_input(i),
                                                                scalar_b_input => length_in
                                                              );

      vector_output(i) := function_scalar_float_adder (
                                                       OPERATION => '0',

                                                       scalar_a_input => scalar_operation_int,
                                                       scalar_b_input => vector_output(i)
                                                     );

    end loop;

    return vector_output;

  end function function_vector_integration;

  -- Compute the vector softmax.

  function function_vector_softmax (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for data summation internal.
    variable data_summation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    data_summation_int := ZERO_DATA;

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      scalar_operation_int := function_scalar_exponentiator (
                                                             scalar_input => vector_input(i)
                                                           );

      data_summation_int := function_scalar_float_adder (
                                                         OPERATION => '0',

                                                         scalar_a_input => scalar_operation_int,
                                                         scalar_b_input => data_summation_int
                                                       );

      vector_output(i) := function_scalar_float_divider (
                                                         scalar_a_input => scalar_operation_int,
                                                         scalar_b_input => data_summation_int
                                                       );

    end loop;

    return vector_output;

  end function function_vector_softmax;

  -- MATRIX

  -- Compute the matrix differentiation.

  function function_matrix_differentiation (
    -- Interface value for control.
    control : std_logic;

    -- Dimension limits for matrix differentiation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for length i in.
    length_i_in : std_logic_vector(DATA_SIZE - 1 downto 0);
    length_j_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        if (control = '0') then
          if (i = 0) then
            matrix_output(i, j) := ZERO_DATA;
          else
            scalar_operation_int := function_scalar_float_adder (
                                                                 OPERATION => '1',

                                                                 scalar_a_input => matrix_input(i, j),
                                                                 scalar_b_input => matrix_input(i - 1, j)
                                                               );

            matrix_output(i, j) := function_scalar_float_divider (
                                                                  scalar_a_input => scalar_operation_int,
                                                                  scalar_b_input => length_i_in
                                                                );
          end if;
        elsif (control = '1') then
          if (j = 0) then
            matrix_output(i, j) := ZERO_DATA;
          else
            scalar_operation_int := function_scalar_float_adder (
                                                                 OPERATION => '1',

                                                                 scalar_a_input => matrix_input(i, j),
                                                                 scalar_b_input => matrix_input(i, j - 1)
                                                               );

            matrix_output(i, j) := function_scalar_float_divider (
                                                                  scalar_a_input => scalar_operation_int,
                                                                  scalar_b_input => length_j_in
                                                                );
          end if;
        end if;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_differentiation;

  -- Compute the matrix integration.

  function function_matrix_integration (
    -- Dimension limits for matrix integration.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := ZERO_DATA;

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => matrix_input(i, j),
                                                                  scalar_b_input => length_in
                                                                );

        matrix_output(i, j) := function_scalar_float_adder (
                                                            OPERATION => '0',

                                                            scalar_a_input => scalar_operation_int,
                                                            scalar_b_input => matrix_output(i, j)
                                                          );

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_integration;

  -- Compute the matrix softmax.

  function function_matrix_softmax (
    -- Dimension limits for matrix softmax.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for data summation internal.
    variable data_summation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    data_summation_int := ZERO_DATA;

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        scalar_operation_int := function_scalar_exponentiator (
                                                               scalar_input => matrix_input(i, j)
                                                             );

        data_summation_int := function_scalar_float_adder (
                                                           OPERATION => '0',

                                                           scalar_a_input => scalar_operation_int,
                                                           scalar_b_input => data_summation_int
                                                         );

        matrix_output(i, j) := function_scalar_float_divider (
                                                              scalar_a_input => scalar_operation_int,
                                                              scalar_b_input => data_summation_int
                                                            );

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_softmax;

  -- TENSOR

  -- Compute the tensor differentiation.

  function function_tensor_differentiation (
    -- Interface value for control.
    control : std_logic_vector(1 downto 0);

    -- Dimension limits for tensor differentiation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for length i in.
    length_i_in : std_logic_vector(DATA_SIZE - 1 downto 0);
    length_j_in : std_logic_vector(DATA_SIZE - 1 downto 0);
    length_k_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for tensor input.
    tensor_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          if (control = "01") then
            if (i = 0) then
              tensor_output(i, j, k) := ZERO_DATA;
            else
              scalar_operation_int := function_scalar_float_adder (
                                                                   OPERATION => '1',

                                                                   scalar_a_input => tensor_input(i, j, k),
                                                                   scalar_b_input => tensor_input(i - 1, j, k)
                                                                 );

              tensor_output(i, j, k) := function_scalar_float_divider (
                                                                       scalar_a_input => scalar_operation_int,
                                                                       scalar_b_input => length_i_in
                                                                     );
            end if;
          elsif (control = "10") then
            if (j = 0) then
              tensor_output(i, j, k) := ZERO_DATA;
            else
              scalar_operation_int := function_scalar_float_adder (
                                                                   OPERATION => '1',

                                                                   scalar_a_input => tensor_input(i, j, k),
                                                                   scalar_b_input => tensor_input(i, j - 1, k)
                                                                 );

              tensor_output(i, j, k) := function_scalar_float_divider (
                                                                       scalar_a_input => scalar_operation_int,
                                                                       scalar_b_input => length_j_in
                                                                     );
            end if;
          elsif (control = "11") then
            if (k = 0) then
              tensor_output(i, j, k) := ZERO_DATA;
            else
              scalar_operation_int := function_scalar_float_adder (
                                                                   OPERATION => '1',

                                                                   scalar_a_input => tensor_input(i, j, k),
                                                                   scalar_b_input => tensor_input(i, j, k - 1)
                                                                 );

              tensor_output(i, j, k) := function_scalar_float_divider (
                                                                       scalar_a_input => scalar_operation_int,
                                                                       scalar_b_input => length_k_in
                                                                     );
            end if;
          end if;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_differentiation;

  -- Compute the tensor integration.

  function function_tensor_integration (
    -- Dimension limits for tensor integration.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for tensor input.
    tensor_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := ZERO_DATA;

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => tensor_input(i, j, k),
                                                                    scalar_b_input => length_in
                                                                  );

          tensor_output(i, j, k) := function_scalar_float_adder (
                                                                 OPERATION => '0',

                                                                 scalar_a_input => scalar_operation_int,
                                                                 scalar_b_input => tensor_output(i, j, k)
                                                               );

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_integration;

  -- Compute the tensor softmax.

  function function_tensor_softmax (
    -- Dimension limits for tensor softmax.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for tensor input.
    tensor_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for data summation internal.
    variable data_summation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    data_summation_int := ZERO_DATA;

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          scalar_operation_int := function_scalar_exponentiator (
                                                                 scalar_input => tensor_input(i, j, k)
                                                               );

          data_summation_int := function_scalar_float_adder (
                                                             OPERATION => '0',

                                                             scalar_a_input => scalar_operation_int,
                                                             scalar_b_input => data_summation_int
                                                           );

          tensor_output(i, j, k) := function_scalar_float_divider (
                                                                   scalar_a_input => scalar_operation_int,
                                                                   scalar_b_input => data_summation_int
                                                                 );

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_softmax;

  ------------------------------------------------------------------------------
  -- MATH - SERIES
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar cosh.

  function function_scalar_cosh (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(cosh(to_real(to_float(scalar_input, float64'high, -float64'low))), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_cosh;

  -- Compute the scalar exponentiator.

  function function_scalar_exponentiator (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(exp(to_real(to_float(scalar_input, float64'high, -float64'low))), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_exponentiator;

  -- Compute the scalar sqrt.

  function function_scalar_sqrt (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(sqrt(to_real(to_float(scalar_input, float64'high, -float64'low))), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_sqrt;

  -- Compute the scalar power.

  function function_scalar_power (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(to_real(to_float(scalar_a_input, float64'high, -float64'low)) ** to_real(to_float(scalar_b_input, float64'high, -float64'low)), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_power;

  -- Compute the scalar logarithm.

  function function_scalar_logarithm (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(log(to_real(to_float(scalar_input, float64'high, -float64'low))), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_logarithm;

  -- Compute the scalar sinh.

  function function_scalar_sinh (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(sinh(to_real(to_float(scalar_input, float64'high, -float64'low))), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_sinh;

  -- Compute the scalar tanh.

  function function_scalar_tanh (
    -- Interface value for scalar input.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(tanh(to_real(to_float(scalar_input, float64'high, -float64'low))), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_tanh;

  -- VECTOR

  -- Compute the vector cosh.

  function function_vector_cosh (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(cosh(to_real(to_float(vector_input(i), float64'high, -float64'low))), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_cosh;

  -- Compute the vector exponentiator.

  function function_vector_exponentiator (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(exp(to_real(to_float(vector_input(i), float64'high, -float64'low))), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_exponentiator;

  -- Compute the vector sqrt.

  function function_vector_sqrt (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(sqrt(to_real(to_float(vector_input(i), float64'high, -float64'low))), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_sqrt;

  -- Compute the vector power.

  function function_vector_power (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t

  ) return vector_buffer_t is

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(to_real(to_float(vector_a_input(i), float64'high, -float64'low)) ** to_real(to_float(vector_b_input(i), float64'high, -float64'low)), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_power;

  -- Compute the vector logarithm.

  function function_vector_logarithm (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(log(to_real(to_float(vector_input(i), float64'high, -float64'low))), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_logarithm;

  -- Compute the vector sinh.

  function function_vector_sinh (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(sinh(to_real(to_float(vector_input(i), float64'high, -float64'low))), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_sinh;

  -- Compute the vector tanh.

  function function_vector_tanh (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(tanh(to_real(to_float(vector_input(i), float64'high, -float64'low))), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_tanh;

  -- MATRIX

  -- Compute the matrix cosh.

  function function_matrix_cosh (
    -- Dimension limits for matrix cosh.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(cosh(to_real(to_float(matrix_input(i, j), float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_cosh;

  -- Compute the matrix exponentiator.

  function function_matrix_exponentiator (
    -- Dimension limits for matrix exponentiator.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(exp(to_real(to_float(matrix_input(i, j), float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_exponentiator;

  -- Compute the matrix sqrt.

  function function_matrix_sqrt (
    -- Dimension limits for matrix sqrt.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(sqrt(to_real(to_float(matrix_input(i, j), float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_sqrt;

  -- Compute the matrix power.

  function function_matrix_power (
    -- Dimension limits for matrix power.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t

  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(to_real(to_float(matrix_a_input(i, j), float64'high, -float64'low)) ** to_real(to_float(matrix_b_input(i, j), float64'high, -float64'low)), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_power;

  -- Compute the matrix logarithm.

  function function_matrix_logarithm (
    -- Dimension limits for matrix logarithm.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(log(to_real(to_float(matrix_input(i, j), float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_logarithm;

  -- Compute the matrix sinh.

  function function_matrix_sinh (
    -- Dimension limits for matrix sinh.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(sinh(to_real(to_float(matrix_input(i, j), float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_sinh;

  -- Compute the matrix tanh.

  function function_matrix_tanh (
    -- Dimension limits for matrix tanh.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(tanh(to_real(to_float(matrix_input(i, j), float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_tanh;

  ------------------------------------------------------------------------------
  -- MATH - STATITICS
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the model scalar mean.

  function function_model_scalar_mean (
    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for scalar input.
    scalar_input : vector_buffer_t

  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := ZERO_DATA;

    for m in 0 to to_integer(unsigned(length_in)) - 1 loop

      scalar_output := function_scalar_float_adder (
                                                    OPERATION => '0',

                                                    scalar_a_input => scalar_output,
                                                    scalar_b_input => scalar_input(m)
                                                  );

    end loop;

    scalar_output := function_scalar_float_divider (
                                                    scalar_a_input => scalar_output,
                                                    scalar_b_input => length_in
                                                  );

    return scalar_output;

  end function function_model_scalar_mean;

  -- Compute the model scalar deviation.

  function function_model_scalar_deviation (
    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for scalar input.
    scalar_input : vector_buffer_t;
    scalar_mean  : std_logic_vector

  ) return std_logic_vector is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := ZERO_DATA;

    for m in 0 to to_integer(unsigned(length_in)) - 1 loop

      scalar_output := function_scalar_float_adder (
                                                    OPERATION => '0',

                                                    scalar_a_input => scalar_output,
                                                    scalar_b_input => scalar_input(m)
                                                  );

      scalar_operation_int := function_scalar_power (
                                                     scalar_a_input => scalar_mean,
                                                     scalar_b_input => TWO_DATA
                                                   );

      scalar_output := function_scalar_float_adder (
                                                    OPERATION => '1',

                                                    scalar_a_input => scalar_output,
                                                    scalar_b_input => scalar_operation_int
                                                  );

    end loop;

    scalar_output := function_scalar_float_divider (
                                                    scalar_a_input => scalar_output,
                                                    scalar_b_input => length_in
                                                  );

    scalar_output := function_scalar_sqrt (
                                           scalar_input => scalar_output
                                         );

    return scalar_output;

  end function function_model_scalar_deviation;

  -- VECTOR

  -- Compute the model vector mean.

  function function_model_vector_mean (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : matrix_buffer_t

  ) return vector_buffer_t is

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    vector_output := (others => ZERO_DATA);

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      for m in 0 to to_integer(unsigned(length_in)) - 1 loop

        vector_output(i) := function_scalar_float_adder (
                                                         OPERATION => '0',

                                                         scalar_a_input => vector_output(i),
                                                         scalar_b_input => vector_input(i, m)
                                                       );

      end loop;

    end loop;

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := function_scalar_float_divider (
                                                         scalar_a_input => vector_output(i),
                                                         scalar_b_input => length_in
                                                       );

    end loop;

    return vector_output;

  end function function_model_vector_mean;

  -- Compute the model vector deviation.

  function function_model_vector_deviation (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for vector input.
    vector_input : matrix_buffer_t;
    vector_mean  : vector_buffer_t

  ) return vector_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector output.
    variable vector_output : vector_buffer_t;

  begin

    -- Data Inputs
    vector_output := (others => ZERO_DATA);

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      for m in 0 to to_integer(unsigned(length_in)) - 1 loop

        vector_output(i) := function_scalar_float_adder (
                                                         OPERATION => '0',

                                                         scalar_a_input => vector_output(i),
                                                         scalar_b_input => vector_input(i, m)
                                                       );

        scalar_operation_int := function_scalar_power (
                                                       scalar_a_input => vector_mean(i),
                                                       scalar_b_input => TWO_DATA
                                                     );

        vector_output(i) := function_scalar_float_adder (
                                                         OPERATION => '1',

                                                         scalar_a_input => vector_output(i),
                                                         scalar_b_input => scalar_operation_int
                                                       );

      end loop;

    end loop;

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := function_scalar_float_divider (
                                                         scalar_a_input => vector_output(i),
                                                         scalar_b_input => length_in
                                                       );

    end loop;

    vector_output := function_vector_sqrt (
                                           size_in => size_in,

                                           vector_input => vector_output
                                         );

    return vector_output;

  end function function_model_vector_deviation;

  -- MATRIX

  -- Compute the model matrix mean.

  function function_model_matrix_mean (
    -- Dimension limits for matrix mean.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : tensor_buffer_t

  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    matrix_output := (others => (others => ZERO_DATA));

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for m in 0 to to_integer(unsigned(length_in)) - 1 loop

          matrix_output(i, j) := function_scalar_float_adder (
                                                              OPERATION => '0',

                                                              scalar_a_input => matrix_output(i, j),
                                                              scalar_b_input => matrix_input(i, j, m)
                                                            );

        end loop;

      end loop;

    end loop;

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := function_scalar_float_divider (

                                                              scalar_a_input => matrix_output(i, j),
                                                              scalar_b_input => length_in
                                                            );

      end loop;

    end loop;

    return matrix_output;

  end function function_model_matrix_mean;

  -- Compute the model matrix deviation.

  function function_model_matrix_deviation (
    -- Dimension limits for matrix deviation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for matrix input.
    matrix_input : tensor_buffer_t;
    matrix_mean  : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    -- Data Inputs
    matrix_output := (others => (others => ZERO_DATA));

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for m in 0 to to_integer(unsigned(length_in)) - 1 loop

          matrix_output(i, j) := function_scalar_float_adder (
                                                              OPERATION => '0',

                                                              scalar_a_input => matrix_output(i, j),
                                                              scalar_b_input => matrix_input(i, j, m)
                                                            );

          scalar_operation_int := function_scalar_power (
                                                         scalar_a_input => matrix_mean(i, j),
                                                         scalar_b_input => TWO_DATA
                                                       );

          matrix_output(i, j) := function_scalar_float_adder (
                                                              OPERATION => '1',

                                                              scalar_a_input => matrix_output(i, j),
                                                              scalar_b_input => scalar_operation_int
                                                            );

        end loop;

      end loop;

    end loop;

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := function_scalar_float_divider (

                                                              scalar_a_input => matrix_output(i, j),
                                                              scalar_b_input => length_in
                                                            );

      end loop;

    end loop;

    matrix_output := function_matrix_sqrt (
                                           size_i_in => size_i_in,
                                           size_j_in => size_j_in,

                                           matrix_input => matrix_output
                                         );

    return matrix_output;

  end function function_model_matrix_deviation;

end package body model_math_vhdl_pkg;
