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

-- Share math declarations across the design units.
package accelerator_math_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- MATH - ALGEBRA
  ------------------------------------------------------------------------------

  -- VECTOR
  component accelerator_dot_product is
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

  component accelerator_vector_convolution is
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
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_vector_cosine_similarity is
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
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_vector_multiplication is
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

  component accelerator_vector_summation is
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

  component accelerator_vector_module is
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
  component accelerator_matrix_convolution is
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

  component accelerator_matrix_vector_convolution is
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

  component accelerator_matrix_inverse is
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

  component accelerator_matrix_multiplication is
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

  component accelerator_matrix_product is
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

  component accelerator_matrix_vector_product is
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

  component accelerator_transpose_vector_product is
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

  component accelerator_matrix_summation is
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

  component accelerator_matrix_transpose is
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
  component accelerator_tensor_convolution is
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

  component accelerator_tensor_matrix_convolution is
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

  component accelerator_tensor_inverse is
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

  component accelerator_tensor_product is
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

  component accelerator_tensor_matrix_product is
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

  component accelerator_tensor_transpose is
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
  component accelerator_scalar_cosh_function is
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

  component accelerator_scalar_exponentiator_function is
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

  component accelerator_scalar_logarithm_function is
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

  component accelerator_scalar_power_function is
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

  component accelerator_scalar_sinh_function is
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

  component accelerator_scalar_sqrt_function is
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

  component accelerator_scalar_tanh_function is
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
  component accelerator_vector_cosh_function is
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

  component accelerator_vector_exponentiator_function is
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

  component accelerator_vector_logarithm_function is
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

  component accelerator_vector_power_function is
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

  component accelerator_vector_sinh_function is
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

  component accelerator_vector_sqrt_function is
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

  component accelerator_vector_tanh_function is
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
  component accelerator_matrix_cosh_function is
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

  component accelerator_matrix_exponentiator_function is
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

  component accelerator_matrix_logarithm_function is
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

  component accelerator_matrix_power_function is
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

  component accelerator_matrix_sinh_function is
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

  component accelerator_matrix_sqrt_function is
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

  component accelerator_matrix_tanh_function is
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
  component accelerator_scalar_logistic_function is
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

  component accelerator_scalar_oneplus_function is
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
  component accelerator_vector_logistic_function is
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

  component accelerator_vector_oneplus_function is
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
  component accelerator_matrix_logistic_function is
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

  component accelerator_matrix_oneplus_function is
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
  component accelerator_vector_differentiation is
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

  component accelerator_vector_integration is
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

  component accelerator_vector_softmax is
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
  component accelerator_matrix_differentiation is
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

  component accelerator_matrix_integration is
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

  component accelerator_matrix_softmax is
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
  component accelerator_tensor_differentiation is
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

      -- Interface value for control.
      control : in    std_logic_vector(1 downto 0);

      -- CONTROL
      -- Request and completion handshake for the tensor differentiation.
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

  component accelerator_tensor_integration is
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

  component accelerator_tensor_softmax is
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

end package accelerator_math_vhdl_pkg;
