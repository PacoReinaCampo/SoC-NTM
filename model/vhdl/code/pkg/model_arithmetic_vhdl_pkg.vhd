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

-- Share arithmetic declarations across the design units.
package model_arithmetic_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- Data and control widths in bits.
  constant DATA_SIZE    : integer := 64;
  constant CONTROL_SIZE : integer := 4;

  -- Reference values for zero control.
  constant ZERO_CONTROL  : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(0, CONTROL_SIZE));
  constant ONE_CONTROL   : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(1, CONTROL_SIZE));
  constant TWO_CONTROL   : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(2, CONTROL_SIZE));
  constant THREE_CONTROL : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(3, CONTROL_SIZE));
  constant FOUR_CONTROL  : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(4, CONTROL_SIZE));
  constant FIVE_CONTROL  : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(5, CONTROL_SIZE));

  -- Reference values for zero udata.
  constant ZERO_UDATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(0, DATA_SIZE));
  constant ONE_UDATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(1, DATA_SIZE));
  constant TWO_UDATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(2, DATA_SIZE));
  constant THREE_UDATA : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(3, DATA_SIZE));
  constant FOUR_UDATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(4, DATA_SIZE));
  constant FIVE_UDATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(5, DATA_SIZE));

  -- Reference values for zero sdata.
  constant ZERO_SDATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(0, DATA_SIZE));
  constant ONE_SDATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(1, DATA_SIZE));
  constant TWO_SDATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(2, DATA_SIZE));
  constant THREE_SDATA : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(3, DATA_SIZE));
  constant FOUR_SDATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(4, DATA_SIZE));
  constant FIVE_SDATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(5, DATA_SIZE));

  -- Reference values for zero real.
  constant ZERO_REAL  : real := 0.0;
  constant ONE_REAL   : real := 1.0;
  constant TWO_REAL   : real := 2.0;
  constant THREE_REAL : real := 3.0;
  constant FOUR_REAL  : real := 4.0;
  constant FIVE_REAL  : real := 5.0;

  -- Reference values for zero data.
  constant ZERO_DATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := to_slv(to_float(ZERO_REAL, float64'high, -float64'low));
  constant ONE_DATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := to_slv(to_float(ONE_REAL, float64'high, -float64'low));
  constant TWO_DATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := to_slv(to_float(TWO_REAL, float64'high, -float64'low));
  constant THREE_DATA : std_logic_vector(DATA_SIZE - 1 downto 0) := to_slv(to_float(THREE_REAL, float64'high, -float64'low));
  constant FOUR_DATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := to_slv(to_float(FOUR_REAL, float64'high, -float64'low));
  constant FIVE_DATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := to_slv(to_float(FIVE_REAL, float64'high, -float64'low));

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Buffer

  -- Indexed storage for vector buffer.

  type vector_buffer_t is array(CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Indexed storage for matrix buffer.

  type matrix_buffer_t is array(CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Indexed storage for tensor buffer.

  type tensor_buffer_t is array(CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Indexed storage for array4 buffer.

  type array4_buffer_t is array(CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- ARITHMETIC - INTEGER
  ------------------------------------------------------------------------------

  -- SCALAR
  component model_scalar_integer_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar integer adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar integer adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the scalar integer adder.
      operation : in    std_logic;

      -- DATA
      -- Input operands for the scalar integer adder.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the scalar integer adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_scalar_integer_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar integer multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar integer multiplier.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input operands for the scalar integer multiplier.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the scalar integer multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_integer_divider is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar integer divider.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar integer divider.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input operands for the scalar integer divider.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the scalar integer divider.
      data_out      : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      remainder_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- VECTOR
  component model_vector_integer_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector integer adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector integer adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the vector integer adder.
      operation : in    std_logic;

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

      -- Result and status from the vector integer adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_vector_integer_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector integer multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector integer multiplier.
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

      -- Result and status from the vector integer multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_integer_divider is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector integer divider.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector integer divider.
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

      -- Result and status from the vector integer divider.
      data_out      : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      remainder_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- MATRIX
  component model_matrix_integer_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix integer adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix integer adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the matrix integer adder.
      operation : in    std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix integer adder.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the matrix integer adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_matrix_integer_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix integer multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix integer multiplier.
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
      -- Dimension limits for the matrix integer multiplier.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the matrix integer multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_integer_divider is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix integer divider.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix integer divider.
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
      -- Dimension limits for the matrix integer divider.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the matrix integer divider.
      data_out      : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      remainder_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- TENSOR
  component model_tensor_integer_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor integer adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor integer adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the tensor integer adder.
      operation : in    std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor integer adder.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the tensor integer adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_tensor_integer_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor integer multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor integer multiplier.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor integer multiplier.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the tensor integer multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_integer_divider is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor integer divider.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor integer divider.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor integer divider.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the tensor integer divider.
      data_out      : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      remainder_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- ARITHMETIC - FLOAT
  ------------------------------------------------------------------------------

  -- SCALAR
  component model_scalar_float_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar float adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar float adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the scalar float adder.
      operation : in    std_logic;

      -- DATA
      -- Input operands for the scalar float adder.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the scalar float adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_scalar_float_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar float multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar float multiplier.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input operands for the scalar float multiplier.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the scalar float multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_scalar_float_divider is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar float divider.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar float divider.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input operands for the scalar float divider.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the scalar float divider.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  -- VECTOR
  component model_vector_float_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector float adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector float adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the vector float adder.
      operation : in    std_logic;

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

      -- Result and status from the vector float adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_vector_float_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector float multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector float multiplier.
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

      -- Result and status from the vector float multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_vector_float_divider is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector float divider.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector float divider.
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

      -- Result and status from the vector float divider.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  -- MATRIX
  component model_matrix_float_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix float adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix float adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the matrix float adder.
      operation : in    std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix float adder.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the matrix float adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_matrix_float_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix float multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix float multiplier.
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
      -- Dimension limits for the matrix float multiplier.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the matrix float multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_matrix_float_divider is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix float divider.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix float divider.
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
      -- Dimension limits for the matrix float divider.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the matrix float divider.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  -- TENSOR
  component model_tensor_float_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor float adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor float adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the tensor float adder.
      operation : in    std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor float adder.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the tensor float adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_tensor_float_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor float multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor float multiplier.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor float multiplier.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the tensor float multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_tensor_float_divider is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor float divider.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor float divider.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor float divider.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the tensor float divider.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  ------------------------------------------------------------------------------
  -- ARITHMETIC - FIXED
  ------------------------------------------------------------------------------

  -- SCALAR
  component model_scalar_fixed_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar fixed adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar fixed adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the scalar fixed adder.
      operation : in    std_logic;

      -- DATA
      -- Input operands for the scalar fixed adder.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the scalar fixed adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_scalar_fixed_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar fixed multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar fixed multiplier.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input operands for the scalar fixed multiplier.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the scalar fixed multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_scalar_fixed_divider is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar fixed divider.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar fixed divider.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input operands for the scalar fixed divider.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the scalar fixed divider.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  -- VECTOR
  component model_vector_fixed_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector fixed adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector fixed adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the vector fixed adder.
      operation : in    std_logic;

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

      -- Result and status from the vector fixed adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_vector_fixed_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector fixed multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector fixed multiplier.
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

      -- Result and status from the vector fixed multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_vector_fixed_divider is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the vector fixed divider.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the vector fixed divider.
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

      -- Result and status from the vector fixed divider.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  -- MATRIX
  component model_matrix_fixed_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix fixed adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix fixed adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the matrix fixed adder.
      operation : in    std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the matrix fixed adder.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the matrix fixed adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_matrix_fixed_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix fixed multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix fixed multiplier.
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
      -- Dimension limits for the matrix fixed multiplier.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the matrix fixed multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_matrix_fixed_divider is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the matrix fixed divider.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the matrix fixed divider.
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
      -- Dimension limits for the matrix fixed divider.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the matrix fixed divider.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  -- TENSOR
  component model_tensor_fixed_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor fixed adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor fixed adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the tensor fixed adder.
      operation : in    std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor fixed adder.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the tensor fixed adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_tensor_fixed_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor fixed multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor fixed multiplier.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor fixed multiplier.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the tensor fixed multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_tensor_fixed_divider is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the tensor fixed divider.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the tensor fixed divider.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Transfer strobes for the data output.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the tensor fixed divider.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the tensor fixed divider.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- ARITHMETIC - INTEGER
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar integer adder.

  function function_scalar_integer_adder (
    -- Operation selector for scalar integer adder.
    operation : std_logic;

    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- Compute the scalar integer multiplier.

  function function_scalar_integer_multiplier (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- Compute the scalar integer divider.

  function function_scalar_integer_divider (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- VECTOR

  -- Compute the vector integer adder.

  function function_vector_integer_adder (
    -- Operation selector for vector integer adder.
    operation : std_logic;

    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the vector integer multiplier.

  function function_vector_integer_multiplier (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the vector integer divider.

  function function_vector_integer_divider (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t;

  -- MATRIX

  -- Compute the matrix integer adder.

  function function_matrix_integer_adder (
    -- Operation selector for matrix integer adder.
    operation : std_logic;

    -- Dimension limits for matrix integer adder.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the matrix integer multiplier.

  function function_matrix_integer_multiplier (
    -- Dimension limits for matrix integer multiplier.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the matrix integer divider.

  function function_matrix_integer_divider (
    -- Dimension limits for matrix integer divider.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- TENSOR

  -- Compute the tensor integer adder.

  function function_tensor_integer_adder (
    -- Operation selector for tensor integer adder.
    operation : std_logic;

    -- Dimension limits for tensor integer adder.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t;

  -- Compute the tensor integer multiplier.

  function function_tensor_integer_multiplier (
    -- Dimension limits for tensor integer multiplier.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t;

  -- Compute the tensor integer divider.

  function function_tensor_integer_divider (
    -- Dimension limits for tensor integer divider.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t;

  ------------------------------------------------------------------------------
  -- ARITHMETIC - FLOAT
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar float adder.

  function function_scalar_float_adder (
    -- Operation selector for scalar float adder.
    operation : std_logic;

    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- Compute the scalar float multiplier.

  function function_scalar_float_multiplier (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- Compute the scalar float divider.

  function function_scalar_float_divider (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- VECTOR

  -- Compute the vector float adder.

  function function_vector_float_adder (
    -- Operation selector for vector float adder.
    operation : std_logic;

    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the vector float multiplier.

  function function_vector_float_multiplier (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the vector float divider.

  function function_vector_float_divider (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t;

  -- MATRIX

  -- Compute the matrix float adder.

  function function_matrix_float_adder (
    -- Operation selector for matrix float adder.
    operation : std_logic;

    -- Dimension limits for matrix float adder.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the matrix float multiplier.

  function function_matrix_float_multiplier (
    -- Dimension limits for matrix float multiplier.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the matrix float divider.

  function function_matrix_float_divider (
    -- Dimension limits for matrix float divider.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- TENSOR

  -- Compute the tensor float adder.

  function function_tensor_float_adder (
    -- Operation selector for tensor float adder.
    operation : std_logic;

    -- Dimension limits for tensor float adder.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t;

  -- Compute the tensor float multiplier.

  function function_tensor_float_multiplier (
    -- Dimension limits for tensor float multiplier.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t;

  -- Compute the tensor float divider.

  function function_tensor_float_divider (
    -- Dimension limits for tensor float divider.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t;

  ------------------------------------------------------------------------------
  -- ARITHMETIC - FIXED
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar fixed adder.

  function function_scalar_fixed_adder (
    -- Operation selector for scalar fixed adder.
    operation : std_logic;

    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- Compute the scalar fixed multiplier.

  function function_scalar_fixed_multiplier (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- Compute the scalar fixed divider.

  function function_scalar_fixed_divider (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- VECTOR

  -- Compute the vector fixed adder.

  function function_vector_fixed_adder (
    -- Operation selector for vector fixed adder.
    operation : std_logic;

    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the vector fixed multiplier.

  function function_vector_fixed_multiplier (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the vector fixed divider.

  function function_vector_fixed_divider (
    -- Number of elements in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector a input.
    vector_a_input : vector_buffer_t;
    vector_b_input : vector_buffer_t
  ) return vector_buffer_t;

  -- MATRIX

  -- Compute the matrix fixed adder.

  function function_matrix_fixed_adder (
    -- Operation selector for matrix fixed adder.
    operation : std_logic;

    -- Dimension limits for matrix fixed adder.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the matrix fixed multiplier.

  function function_matrix_fixed_multiplier (
    -- Dimension limits for matrix fixed multiplier.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the matrix fixed divider.

  function function_matrix_fixed_divider (
    -- Dimension limits for matrix fixed divider.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix a input.
    matrix_a_input : matrix_buffer_t;
    matrix_b_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- TENSOR

  -- Compute the tensor fixed adder.

  function function_tensor_fixed_adder (
    -- Operation selector for tensor fixed adder.
    operation : std_logic;

    -- Dimension limits for tensor fixed adder.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t;

  -- Compute the tensor fixed multiplier.

  function function_tensor_fixed_multiplier (
    -- Dimension limits for tensor fixed multiplier.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t;

  -- Compute the tensor fixed divider.

  function function_tensor_fixed_divider (
    -- Dimension limits for tensor fixed divider.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t;

  ------------------------------------------------------------------------------
  -- MATH - RANDOM
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar randomness generation.

  function scalar_randomness_generation (
    -- Interface values for seed1 in.
    seed1_in : integer;
    seed2_in : integer
  ) return std_logic_vector;

  -- VECTOR

  -- Compute the vector randomness generation.

  function vector_randomness_generation (
    -- Interface value for data l in.
    data_l_in : integer;

    -- Interface values for seed1 in.
    seed1_in : integer;
    seed2_in : integer
  ) return vector_buffer_t;

  -- MATRIX

  -- Compute the matrix randomness generation.

  function matrix_randomness_generation (
    -- Interface values for data i in.
    data_i_in : integer;
    data_j_in : integer;

    -- Interface values for seed1 in.
    seed1_in : integer;
    seed2_in : integer
  ) return matrix_buffer_t;

  -- TENSOR

  -- Compute the tensor randomness generation.

  function tensor_randomness_generation (
    -- Interface values for data i in.
    data_i_in : integer;
    data_j_in : integer;
    data_k_in : integer;

    -- Interface values for seed1 in.
    seed1_in : integer;
    seed2_in : integer
  ) return tensor_buffer_t;

end package model_arithmetic_vhdl_pkg;

package body model_arithmetic_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- ARITHMETIC - INTEGER
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar integer adder.

  function function_scalar_integer_adder (
    -- Operation selector for scalar integer adder.
    operation : std_logic;

    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    if (operation = '1') then
      scalar_output := std_logic_vector(signed(scalar_a_input) - signed(scalar_b_input));
    else
      scalar_output := std_logic_vector(signed(scalar_a_input) + signed(scalar_b_input));
    end if;

    return scalar_output;

  end function function_scalar_integer_adder;

  -- Compute the scalar integer multiplier.

  function function_scalar_integer_multiplier (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := std_logic_vector(resize(signed(scalar_a_input), DATA_SIZE / 2) * resize(signed(scalar_b_input), DATA_SIZE / 2));

    return scalar_output;

  end function function_scalar_integer_multiplier;

  -- Compute the scalar integer divider.

  function function_scalar_integer_divider (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := std_logic_vector(signed(scalar_a_input) / signed(scalar_b_input));

    return scalar_output;

  end function function_scalar_integer_divider;

  -- VECTOR

  -- Compute the vector integer adder.

  function function_vector_integer_adder (
    -- Operation selector for vector integer adder.
    operation : std_logic;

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

      if (operation = '1') then
        vector_output(i) := std_logic_vector(signed(vector_a_input(i)) - signed(vector_b_input(i)));
      else
        vector_output(i) := std_logic_vector(signed(vector_a_input(i)) + signed(vector_b_input(i)));
      end if;

    end loop;

    return vector_output;

  end function function_vector_integer_adder;

  -- Compute the vector integer multiplier.

  function function_vector_integer_multiplier (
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

      vector_output(i) := std_logic_vector(resize(signed(vector_a_input(i)), DATA_SIZE / 2) * resize(signed(vector_b_input(i)), DATA_SIZE / 2));

    end loop;

    return vector_output;

  end function function_vector_integer_multiplier;

  -- Compute the vector integer divider.

  function function_vector_integer_divider (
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

      vector_output(i) := std_logic_vector(signed(vector_a_input(i)) / signed(vector_b_input(i)));

    end loop;

    return vector_output;

  end function function_vector_integer_divider;

  -- MATRIX

  -- Compute the matrix integer adder.

  function function_matrix_integer_adder (
    -- Operation selector for matrix integer adder.
    operation : std_logic;

    -- Dimension limits for matrix integer adder.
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

        if (operation = '1') then
          matrix_output(i, j) := std_logic_vector(signed(matrix_a_input(i, j)) - signed(matrix_b_input(i, j)));
        else
          matrix_output(i, j) := std_logic_vector(signed(matrix_a_input(i, j)) + signed(matrix_b_input(i, j)));
        end if;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_integer_adder;

  -- Compute the matrix integer multiplier.

  function function_matrix_integer_multiplier (
    -- Dimension limits for matrix integer multiplier.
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

        matrix_output(i, j) := std_logic_vector(resize(signed(matrix_a_input(i, j)), DATA_SIZE / 2) * resize(signed(matrix_b_input(i, j)), DATA_SIZE / 2));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_integer_multiplier;

  -- Compute the matrix integer divider.

  function function_matrix_integer_divider (
    -- Dimension limits for matrix integer divider.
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

        matrix_output(i, j) := std_logic_vector(signed(matrix_a_input(i, j)) / signed(matrix_b_input(i, j)));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_integer_divider;

  -- TENSOR

  -- Compute the tensor integer adder.

  function function_tensor_integer_adder (
    -- Operation selector for tensor integer adder.
    operation : std_logic;

    -- Dimension limits for tensor integer adder.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          if (operation = '1') then
            tensor_output(i, j, k) := std_logic_vector(signed(tensor_a_input(i, j, k)) - signed(tensor_b_input(i, j, k)));
          else
            tensor_output(i, j, k) := std_logic_vector(signed(tensor_a_input(i, j, k)) + signed(tensor_b_input(i, j, k)));
          end if;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_integer_adder;

  -- Compute the tensor integer multiplier.

  function function_tensor_integer_multiplier (
    -- Dimension limits for tensor integer multiplier.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := std_logic_vector(resize(signed(tensor_a_input(i, j, k)), DATA_SIZE / 2) * resize(signed(tensor_b_input(i, j, k)), DATA_SIZE / 2));

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_integer_multiplier;

  -- Compute the tensor integer divider.

  function function_tensor_integer_divider (
    -- Dimension limits for tensor integer divider.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := std_logic_vector(signed(tensor_a_input(i, j, k)) / signed(tensor_b_input(i, j, k)));

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_integer_divider;

  ------------------------------------------------------------------------------
  -- ARITHMETIC - FLOAT
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar float adder.

  function function_scalar_float_adder (
    -- Operation selector for scalar float adder.
    operation : std_logic;

    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    if (operation = '1') then
      scalar_output := to_slv(to_float(to_real(to_float(scalar_a_input, float64'high, -float64'low)) - to_real(to_float(scalar_b_input, float64'high, -float64'low)), float64'high, -float64'low));
    else
      scalar_output := to_slv(to_float(to_real(to_float(scalar_a_input, float64'high, -float64'low)) + to_real(to_float(scalar_b_input, float64'high, -float64'low)), float64'high, -float64'low));
    end if;

    return scalar_output;

  end function function_scalar_float_adder;

  -- Compute the scalar float multiplier.

  function function_scalar_float_multiplier (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(to_real(to_float(scalar_a_input, float64'high, -float64'low)) * to_real(to_float(scalar_b_input, float64'high, -float64'low)), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_float_multiplier;

  -- Compute the scalar float divider.

  function function_scalar_float_divider (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(to_real(to_float(scalar_a_input, float64'high, -float64'low)) / to_real(to_float(scalar_b_input, float64'high, -float64'low)), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_float_divider;

  -- VECTOR

  -- Compute the vector float adder.

  function function_vector_float_adder (
    -- Operation selector for vector float adder.
    operation : std_logic;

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

      if (operation = '1') then
        vector_output(i) := to_slv(to_float(to_real(to_float(vector_a_input(i), float64'high, -float64'low)) - to_real(to_float(vector_b_input(i), float64'high, -float64'low)), float64'high, -float64'low));
      else
        vector_output(i) := to_slv(to_float(to_real(to_float(vector_a_input(i), float64'high, -float64'low)) + to_real(to_float(vector_b_input(i), float64'high, -float64'low)), float64'high, -float64'low));
      end if;

    end loop;

    return vector_output;

  end function function_vector_float_adder;

  -- Compute the vector float multiplier.

  function function_vector_float_multiplier (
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

      vector_output(i) := to_slv(to_float(to_real(to_float(vector_a_input(i), float64'high, -float64'low)) * to_real(to_float(vector_b_input(i), float64'high, -float64'low)), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_float_multiplier;

  -- Compute the vector float divider.

  function function_vector_float_divider (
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

      vector_output(i) := to_slv(to_float(to_real(to_float(vector_a_input(i), float64'high, -float64'low)) / to_real(to_float(vector_b_input(i), float64'high, -float64'low)), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_float_divider;

  -- MATRIX

  -- Compute the matrix float adder.

  function function_matrix_float_adder (
    -- Operation selector for matrix float adder.
    operation : std_logic;

    -- Dimension limits for matrix float adder.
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

        if (operation = '1') then
          matrix_output(i, j) := to_slv(to_float(to_real(to_float(matrix_a_input(i, j), float64'high, -float64'low)) - to_real(to_float(matrix_b_input(i, j), float64'high, -float64'low)), float64'high, -float64'low));
        else
          matrix_output(i, j) := to_slv(to_float(to_real(to_float(matrix_a_input(i, j), float64'high, -float64'low)) + to_real(to_float(matrix_b_input(i, j), float64'high, -float64'low)), float64'high, -float64'low));
        end if;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_float_adder;

  -- Compute the matrix float multiplier.

  function function_matrix_float_multiplier (
    -- Dimension limits for matrix float multiplier.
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

        matrix_output(i, j) := to_slv(to_float(to_real(to_float(matrix_a_input(i, j), float64'high, -float64'low)) * to_real(to_float(matrix_b_input(i, j), float64'high, -float64'low)), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_float_multiplier;

  -- Compute the matrix float divider.

  function function_matrix_float_divider (
    -- Dimension limits for matrix float divider.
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

        matrix_output(i, j) := to_slv(to_float(to_real(to_float(matrix_a_input(i, j), float64'high, -float64'low)) / to_real(to_float(matrix_b_input(i, j), float64'high, -float64'low)), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_float_divider;

  -- TENSOR

  -- Compute the tensor float adder.

  function function_tensor_float_adder (
    -- Operation selector for tensor float adder.
    operation : std_logic;

    -- Dimension limits for tensor float adder.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          if (operation = '1') then
            tensor_output(i, j, k) := to_slv(to_float(to_real(to_float(tensor_a_input(i, j, k), float64'high, -float64'low)) - to_real(to_float(tensor_b_input(i, j, k), float64'high, -float64'low)), float64'high, -float64'low));
          else
            tensor_output(i, j, k) := to_slv(to_float(to_real(to_float(tensor_a_input(i, j, k), float64'high, -float64'low)) + to_real(to_float(tensor_b_input(i, j, k), float64'high, -float64'low)), float64'high, -float64'low));
          end if;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_float_adder;

  -- Compute the tensor float multiplier.

  function function_tensor_float_multiplier (
    -- Dimension limits for tensor float multiplier.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := to_slv(to_float(to_real(to_float(tensor_a_input(i, j, k), float64'high, -float64'low)) * to_real(to_float(tensor_b_input(i, j, k), float64'high, -float64'low)), float64'high, -float64'low));

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_float_multiplier;

  -- Compute the tensor float divider.

  function function_tensor_float_divider (
    -- Dimension limits for tensor float divider.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := to_slv(to_float(to_real(to_float(tensor_a_input(i, j, k), float64'high, -float64'low)) / to_real(to_float(tensor_b_input(i, j, k), float64'high, -float64'low)), float64'high, -float64'low));

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_float_divider;

  ------------------------------------------------------------------------------
  -- ARITHMETIC - FIXED
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar fixed adder.

  function function_scalar_fixed_adder (
    -- Operation selector for scalar fixed adder.
    operation : std_logic;

    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    if (operation = '1') then
      scalar_output := std_logic_vector(to_sfixed(to_real(to_sfixed(scalar_a_input, DATA_SIZE - 1, 0)) - to_real(to_sfixed(scalar_b_input, DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
    else
      scalar_output := std_logic_vector(to_sfixed(to_real(to_sfixed(scalar_a_input, DATA_SIZE - 1, 0)) + to_real(to_sfixed(scalar_b_input, DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
    end if;

    return scalar_output;

  end function function_scalar_fixed_adder;

  -- Compute the scalar fixed multiplier.

  function function_scalar_fixed_multiplier (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := std_logic_vector(to_sfixed(to_real(to_sfixed(scalar_a_input, DATA_SIZE - 1, 0)) * to_real(to_sfixed(scalar_b_input, DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

    return scalar_output;

  end function function_scalar_fixed_multiplier;

  -- Compute the scalar fixed divider.

  function function_scalar_fixed_divider (
    -- Interface values for scalar a input.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Local storage for scalar output.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := std_logic_vector(to_sfixed(to_real(to_sfixed(scalar_a_input, DATA_SIZE - 1, 0)) / to_real(to_sfixed(scalar_b_input, DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

    return scalar_output;

  end function function_scalar_fixed_divider;

  -- VECTOR

  -- Compute the vector fixed adder.

  function function_vector_fixed_adder (
    -- Operation selector for vector fixed adder.
    operation : std_logic;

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

      if (operation = '1') then
        vector_output(i) := std_logic_vector(to_sfixed(to_real(to_sfixed(vector_a_input(i), DATA_SIZE - 1, 0)) - to_real(to_sfixed(vector_b_input(i), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
      else
        vector_output(i) := std_logic_vector(to_sfixed(to_real(to_sfixed(vector_a_input(i), DATA_SIZE - 1, 0)) + to_real(to_sfixed(vector_b_input(i), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
      end if;

    end loop;

    return vector_output;

  end function function_vector_fixed_adder;

  -- Compute the vector fixed multiplier.

  function function_vector_fixed_multiplier (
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

      vector_output(i) := std_logic_vector(to_sfixed(to_real(to_sfixed(vector_a_input(i), DATA_SIZE - 1, 0)) * to_real(to_sfixed(vector_b_input(i), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

    end loop;

    return vector_output;

  end function function_vector_fixed_multiplier;

  -- Compute the vector fixed divider.

  function function_vector_fixed_divider (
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

      vector_output(i) := std_logic_vector(to_sfixed(to_real(to_sfixed(vector_a_input(i), DATA_SIZE - 1, 0)) / to_real(to_sfixed(vector_b_input(i), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

    end loop;

    return vector_output;

  end function function_vector_fixed_divider;

  -- MATRIX

  -- Compute the matrix fixed adder.

  function function_matrix_fixed_adder (
    -- Operation selector for matrix fixed adder.
    operation : std_logic;

    -- Dimension limits for matrix fixed adder.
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

        if (operation = '1') then
          matrix_output(i, j) := std_logic_vector(to_sfixed(to_real(to_sfixed(matrix_a_input(i, j), DATA_SIZE - 1, 0)) - to_real(to_sfixed(matrix_b_input(i, j), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
        else
          matrix_output(i, j) := std_logic_vector(to_sfixed(to_real(to_sfixed(matrix_a_input(i, j), DATA_SIZE - 1, 0)) + to_real(to_sfixed(matrix_b_input(i, j), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
        end if;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_fixed_adder;

  -- Compute the matrix fixed multiplier.

  function function_matrix_fixed_multiplier (
    -- Dimension limits for matrix fixed multiplier.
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

        matrix_output(i, j) := std_logic_vector(to_sfixed(to_real(to_sfixed(matrix_a_input(i, j), DATA_SIZE - 1, 0)) * to_real(to_sfixed(matrix_b_input(i, j), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_fixed_multiplier;

  -- Compute the matrix fixed divider.

  function function_matrix_fixed_divider (
    -- Dimension limits for matrix fixed divider.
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

        matrix_output(i, j) := std_logic_vector(to_sfixed(to_real(to_sfixed(matrix_a_input(i, j), DATA_SIZE - 1, 0)) / to_real(to_sfixed(matrix_b_input(i, j), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_fixed_divider;

  -- TENSOR

  -- Compute the tensor fixed adder.

  function function_tensor_fixed_adder (
    -- Operation selector for tensor fixed adder.
    operation : std_logic;

    -- Dimension limits for tensor fixed adder.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          if (operation = '1') then
            tensor_output(i, j, k) := std_logic_vector(to_sfixed(to_real(to_sfixed(tensor_a_input(i, j, k), DATA_SIZE - 1, 0)) - to_real(to_sfixed(tensor_b_input(i, j, k), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
          else
            tensor_output(i, j, k) := std_logic_vector(to_sfixed(to_real(to_sfixed(tensor_a_input(i, j, k), DATA_SIZE - 1, 0)) + to_real(to_sfixed(tensor_b_input(i, j, k), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
          end if;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_fixed_adder;

  -- Compute the tensor fixed multiplier.

  function function_tensor_fixed_multiplier (
    -- Dimension limits for tensor fixed multiplier.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := std_logic_vector(to_sfixed(to_real(to_sfixed(tensor_a_input(i, j, k), DATA_SIZE - 1, 0)) * to_real(to_sfixed(tensor_b_input(i, j, k), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_fixed_multiplier;

  -- Compute the tensor fixed divider.

  function function_tensor_fixed_divider (
    -- Dimension limits for tensor fixed divider.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor a input.
    tensor_a_input : tensor_buffer_t;
    tensor_b_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Local storage for tensor output.
    variable tensor_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := std_logic_vector(to_sfixed(to_real(to_sfixed(tensor_a_input(i, j, k), DATA_SIZE - 1, 0)) / to_real(to_sfixed(tensor_b_input(i, j, k), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_fixed_divider;

  ------------------------------------------------------------------------------
  -- MATH - RANDOM
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Compute the scalar randomness generation.

  function scalar_randomness_generation (
    -- Interface values for seed1 in.
    seed1_in : integer;
    seed2_in : integer
  ) return std_logic_vector is

    -- Working values for seed1.
    variable seed1 : integer;
    variable seed2 : integer;

    -- Local storage for r.
    variable r : real;

    -- Local storage for random sample.
    variable random_sample : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    seed1 := seed1_in;
    seed2 := seed2_in;

    -- randomness generation
    for m in 0 to DATA_SIZE - 1 loop

      uniform(seed1, seed2, r);

      random_sample(m) := '1' when r > 0.5 else '0';

    end loop;

    return random_sample;

  end function scalar_randomness_generation;

  -- VECTOR

  -- Compute the vector randomness generation.

  function vector_randomness_generation (
    -- Interface value for data l in.
    data_l_in : integer;

    -- Interface values for seed1 in.
    seed1_in : integer;
    seed2_in : integer
  ) return vector_buffer_t is

    -- Working values for seed1.
    variable seed1 : integer;
    variable seed2 : integer;

    -- Local storage for r.
    variable r : real;

    -- Local storage for random sample.
    variable random_sample : vector_buffer_t;

  begin

    seed1 := seed1_in;
    seed2 := seed2_in;

    -- randomness generation
    for l in 0 to data_l_in - 1 loop

      for m in 0 to DATA_SIZE - 1 loop

        uniform(seed1, seed2, r);

        random_sample(l)(m) := '1' when r > 0.5 else '0';

      end loop;

    end loop;

    return random_sample;

  end function vector_randomness_generation;

  -- MATRIX

  -- Compute the matrix randomness generation.

  function matrix_randomness_generation (
    -- Interface values for data i in.
    data_i_in : integer;
    data_j_in : integer;

    -- Interface values for seed1 in.
    seed1_in : integer;
    seed2_in : integer
  ) return matrix_buffer_t is

    -- Working values for seed1.
    variable seed1 : integer;
    variable seed2 : integer;

    -- Local storage for r.
    variable r : real;

    -- Local storage for random sample.
    variable random_sample : matrix_buffer_t;

  begin

    seed1 := seed1_in;
    seed2 := seed2_in;

    -- randomness generation
    for i in 0 to data_i_in - 1 loop

      for j in 0 to data_j_in - 1 loop

        for m in 0 to DATA_SIZE - 1 loop

          uniform(seed1, seed2, r);

          random_sample(i, j)(m) := '1' when r > 0.5 else '0';

        end loop;

      end loop;

    end loop;

    return random_sample;

  end function matrix_randomness_generation;

  -- TENSOR

  -- Compute the tensor randomness generation.

  function tensor_randomness_generation (
    -- Interface values for data i in.
    data_i_in : integer;
    data_j_in : integer;
    data_k_in : integer;

    -- Interface values for seed1 in.
    seed1_in : integer;
    seed2_in : integer
  ) return tensor_buffer_t is

    -- Working values for seed1.
    variable seed1 : integer;
    variable seed2 : integer;

    -- Local storage for r.
    variable r : real;

    -- Local storage for random sample.
    variable random_sample : tensor_buffer_t;

  begin

    seed1 := seed1_in;
    seed2 := seed2_in;

    -- randomness generation
    for i in 0 to data_i_in - 1 loop

      for j in 0 to data_j_in - 1 loop

        for k in 0 to data_k_in - 1 loop

          for m in 0 to DATA_SIZE - 1 loop

            uniform(seed1, seed2, r);

            random_sample(i, j, k)(m) := '1' when r > 0.5 else '0';

          end loop;

        end loop;

      end loop;

    end loop;

    return random_sample;

  end function tensor_randomness_generation;

end package body model_arithmetic_vhdl_pkg;
