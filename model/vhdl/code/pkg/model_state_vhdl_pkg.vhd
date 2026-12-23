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
  use work.model_math_vhdl_pkg.all;

-- Share state declarations across the design units.
package model_state_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Reference value for initial x.
  constant INITIAL_X : vector_buffer_t := (others => (others => '0'));

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- STATE - TOP
  ------------------------------------------------------------------------------

  component model_state_top is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the state top.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the state top.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Enable transfers on the data a i path.
      data_a_i_enable : out   std_logic;
      data_a_j_enable : out   std_logic;
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Enable transfers on the data k input i path.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Enable transfers on the data k i path.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Enable transfers on the data u in path.
      data_u_in_enable : in    std_logic;

      -- Enable transfers on the data u path.
      data_u_enable : out   std_logic;

      -- Enable transfers on the data y output path.
      data_y_out_enable : out   std_logic;

      -- DATA
      -- Interface value for length k in.
      length_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Dimension limits for the state top.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operands for the state top.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data k in.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data u in.
      data_u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data y output.
      data_y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- STATE - OUTPUTS
  ------------------------------------------------------------------------------

  component model_state_vector_output is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the state vector output.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the state vector output.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Enable transfers on the data a i path.
      data_a_i_enable : out   std_logic;
      data_a_j_enable : out   std_logic;
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Enable transfers on the data k input i path.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Enable transfers on the data k i path.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Enable transfers on the data u in path.
      data_u_in_enable : in    std_logic;

      -- Enable transfers on the data u path.
      data_u_enable : out   std_logic;

      -- Enable transfers on the data y output path.
      data_y_out_enable : out   std_logic;

      -- DATA
      -- Interface value for length k in.
      length_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Dimension limits for the state vector output.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operands for the state vector output.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data k in.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data u in.
      data_u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data y output.
      data_y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_state_vector_state is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the state vector state.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the state vector state.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Enable transfers on the data a i path.
      data_a_i_enable : out   std_logic;
      data_a_j_enable : out   std_logic;
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Enable transfers on the data k input i path.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Enable transfers on the data k i path.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Enable transfers on the data u in path.
      data_u_in_enable : in    std_logic;

      -- Enable transfers on the data u path.
      data_u_enable : out   std_logic;

      -- Enable transfers on the data x output path.
      data_x_out_enable : out   std_logic;

      -- DATA
      -- Interface value for length k in.
      length_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Dimension limits for the state vector state.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operands for the state vector state.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data k in.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data u in.
      data_u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data x output.
      data_x_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- STATE - FEEDBACK
  ------------------------------------------------------------------------------

  component model_state_matrix_state is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the state matrix state.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the state matrix state.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand A input.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Enable transfers on the data a i path.
      data_a_i_enable : out   std_logic;
      data_a_j_enable : out   std_logic;
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Enable transfers on the data k input i path.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Enable transfers on the data k i path.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Transfer strobes for the operand A output.
      data_a_out_i_enable : out   std_logic;
      data_a_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the state matrix state.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operands for the state matrix state.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data k in.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data a output.
      data_a_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_state_matrix_input is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the state matrix input.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the state matrix input.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the operand B input.
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Enable transfers on the data b i path.
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Enable transfers on the data k input i path.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Enable transfers on the data k i path.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Transfer strobes for the operand B output.
      data_b_out_i_enable : out   std_logic;
      data_b_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the state matrix input.
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operands for the state matrix input.
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data k in.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data b output.
      data_b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_state_matrix_output is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the state matrix output.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the state matrix output.
      start : in    std_logic;
      ready : out   std_logic;

      -- Enable transfers on the data c input i path.
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Enable transfers on the data c i path.
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Enable transfers on the data k input i path.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Enable transfers on the data k i path.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Enable transfers on the data c output i path.
      data_c_out_i_enable : out   std_logic;
      data_c_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the state matrix output.
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface values for data c in.
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data k in.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data c output.
      data_c_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_state_matrix_feedforward is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the state matrix feedforward.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the state matrix feedforward.
      start : in    std_logic;
      ready : out   std_logic;

      -- Enable transfers on the data d input i path.
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Enable transfers on the data d i path.
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Enable transfers on the data k input i path.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Enable transfers on the data k i path.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Enable transfers on the data d output i path.
      data_d_out_i_enable : out   std_logic;
      data_d_out_j_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the state matrix feedforward.
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface value for data d in.
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data k in.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for data d output.
      data_d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  -- Compute the matrix identity.

  function function_matrix_identity (
    -- Number of elements in the input.
    size_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0)
  ) return matrix_buffer_t;

  ------------------------------------------------------------------------------
  -- STATE - FEEDBACK
  ------------------------------------------------------------------------------

  -- Compute the state matrix state.

  function function_state_matrix_state (
    -- Dimension limits for state matrix state.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data a input.
    matrix_data_a_input : in matrix_buffer_t;
    matrix_data_b_input : in matrix_buffer_t;
    matrix_data_c_input : in matrix_buffer_t;
    matrix_data_d_input : in matrix_buffer_t;
    matrix_data_k_input : in matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the state matrix input.

  function function_state_matrix_input (
    -- Dimension limits for state matrix input.
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data b input.
    matrix_data_b_input : in matrix_buffer_t;
    matrix_data_d_input : in matrix_buffer_t;
    matrix_data_k_input : in matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the state matrix output.

  function function_state_matrix_output (
    -- Dimension limits for state matrix output.
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data c input.
    matrix_data_c_input : in matrix_buffer_t;
    matrix_data_d_input : in matrix_buffer_t;
    matrix_data_k_input : in matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the state matrix feedforward.

  function function_state_matrix_feedforward (
    -- Dimension limits for state matrix feedforward.
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data d input.
    matrix_data_d_input : in matrix_buffer_t;
    matrix_data_k_input : in matrix_buffer_t
  ) return matrix_buffer_t;

  ------------------------------------------------------------------------------
  -- STATE - OUTPUTS
  ------------------------------------------------------------------------------

  -- Compute the state vector output.

  function function_state_vector_output (
    -- Interface value for length k in.
    length_k_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Dimension limits for state vector output.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Dimension limits for state vector output.
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data a input.
    matrix_data_a_input : in matrix_buffer_t;
    matrix_data_b_input : in matrix_buffer_t;
    matrix_data_c_input : in matrix_buffer_t;
    matrix_data_d_input : in matrix_buffer_t;

    -- Interface value for matrix data k input.
    matrix_data_k_input : in matrix_buffer_t;

    -- Interface value for vector data u input.
    vector_data_u_input : in vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the state vector state.

  function function_state_vector_state (
    -- Interface value for length k in.
    length_k_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Dimension limits for state vector state.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Dimension limits for state vector state.
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data a input.
    matrix_data_a_input : in matrix_buffer_t;
    matrix_data_b_input : in matrix_buffer_t;
    matrix_data_c_input : in matrix_buffer_t;
    matrix_data_d_input : in matrix_buffer_t;

    -- Interface value for matrix data k input.
    matrix_data_k_input : in matrix_buffer_t;

    -- Interface value for vector data u input.
    vector_data_u_input : in vector_buffer_t
  ) return vector_buffer_t;

  ------------------------------------------------------------------------------
  -- STATE - TOP
  ------------------------------------------------------------------------------

  -- Compute the state top.

  function function_state_top (
    -- Interface value for length k in.
    length_k_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Dimension limits for state top.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Dimension limits for state top.
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data a input.
    matrix_data_a_input : in matrix_buffer_t;
    matrix_data_b_input : in matrix_buffer_t;
    matrix_data_c_input : in matrix_buffer_t;
    matrix_data_d_input : in matrix_buffer_t;

    -- Interface value for matrix data k input.
    matrix_data_k_input : in matrix_buffer_t;

    -- Interface value for vector data u input.
    vector_data_u_input : in vector_buffer_t
  ) return vector_buffer_t;

end package model_state_vhdl_pkg;

package body model_state_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  -- Compute the matrix identity.

  function function_matrix_identity (
    -- Number of elements in the input.
    size_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0)
  ) return matrix_buffer_t is

    -- Local storage for matrix output.
    variable matrix_output : matrix_buffer_t;

  begin

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_in)) - 1 loop

        if i = j then
          matrix_output(i, j) := ONE_DATA;
        else
          matrix_output(i, j) := ZERO_DATA;
        end if;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_identity;

  ------------------------------------------------------------------------------
  -- STATE - FEEDBACK
  ------------------------------------------------------------------------------

  -- Compute the state matrix state.

  function function_state_matrix_state (
    -- Dimension limits for state matrix state.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data a input.
    matrix_data_a_input : in matrix_buffer_t;
    matrix_data_b_input : in matrix_buffer_t;
    matrix_data_c_input : in matrix_buffer_t;
    matrix_data_d_input : in matrix_buffer_t;
    matrix_data_k_input : in matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix identity.
    variable matrix_identity : matrix_buffer_t;

    -- Working values for matrix first product.
    variable matrix_first_product  : matrix_buffer_t;
    variable matrix_second_product : matrix_buffer_t;
    variable matrix_adder          : matrix_buffer_t;
    variable matrix_inverse        : matrix_buffer_t;

    -- Local storage for matrix a output.
    variable matrix_a_output : matrix_buffer_t;

  begin

    -- a = A-B·K·inv(I+D·K)·C

    matrix_identity := function_matrix_identity(size_d_i_in);

    matrix_first_product := function_matrix_product (
                                                     size_a_i_in => size_d_i_in,
                                                     size_a_j_in => size_d_j_in,
                                                     size_b_i_in => size_k_i_in,
                                                     size_b_j_in => size_k_j_in,

                                                     matrix_a_input => matrix_data_d_input,
                                                     matrix_b_input => matrix_data_k_input
                                                   );

    matrix_adder := function_matrix_float_adder (
                                                 OPERATION => '0',

                                                 SIZE_I_IN => size_d_i_in,
                                                 SIZE_J_IN => size_k_j_in,

                                                 matrix_a_input => matrix_identity,
                                                 matrix_b_input => matrix_first_product
                                               );

    matrix_inverse := function_matrix_inverse (
                                               SIZE_I_IN => size_d_i_in,
                                               SIZE_J_IN => size_k_j_in,

                                               matrix_input => matrix_adder
                                             );

    matrix_first_product := function_matrix_product (
                                                     size_a_i_in => size_k_i_in,
                                                     size_a_j_in => size_k_j_in,
                                                     size_b_i_in => size_k_j_in,
                                                     size_b_j_in => size_d_i_in,

                                                     matrix_a_input => matrix_data_k_input,
                                                     matrix_b_input => matrix_inverse
                                                   );

    matrix_second_product := function_matrix_product (
                                                      size_a_i_in => size_b_i_in,
                                                      size_a_j_in => size_b_j_in,
                                                      size_b_i_in => size_k_i_in,
                                                      size_b_j_in => size_k_j_in,

                                                      matrix_a_input => matrix_data_b_input,
                                                      matrix_b_input => matrix_first_product
                                                    );

    matrix_first_product := function_matrix_product (
                                                     size_a_i_in => size_b_i_in,
                                                     size_a_j_in => size_k_j_in,
                                                     size_b_i_in => size_c_i_in,
                                                     size_b_j_in => size_c_j_in,

                                                     matrix_a_input => matrix_second_product,
                                                     matrix_b_input => matrix_data_c_input
                                                   );

    matrix_a_output := function_matrix_float_adder (
                                                    OPERATION => '1',

                                                    SIZE_I_IN => size_b_i_in,
                                                    SIZE_J_IN => size_c_j_in,

                                                    matrix_a_input => matrix_data_a_input,
                                                    matrix_b_input => matrix_first_product
                                                  );

    return matrix_a_output;

  end function function_state_matrix_state;

  -- Compute the state matrix input.

  function function_state_matrix_input (
    -- Dimension limits for state matrix input.
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data b input.
    matrix_data_b_input : in matrix_buffer_t;
    matrix_data_d_input : in matrix_buffer_t;
    matrix_data_k_input : in matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix identity.
    variable matrix_identity : matrix_buffer_t;

    -- Working values for matrix first product.
    variable matrix_first_product  : matrix_buffer_t;
    variable matrix_second_product : matrix_buffer_t;
    variable matrix_adder          : matrix_buffer_t;
    variable matrix_inverse        : matrix_buffer_t;

    -- Local storage for matrix b output.
    variable matrix_b_output : matrix_buffer_t;

  begin

    -- b = B·(I-K·inv(I+D·K)·D)

    matrix_identity := function_matrix_identity(size_d_i_in);

    matrix_first_product := function_matrix_product (
                                                     size_a_i_in => size_d_i_in,
                                                     size_a_j_in => size_d_j_in,
                                                     size_b_i_in => size_k_i_in,
                                                     size_b_j_in => size_k_j_in,

                                                     matrix_a_input => matrix_data_d_input,
                                                     matrix_b_input => matrix_data_k_input
                                                   );

    matrix_adder := function_matrix_float_adder (
                                                 OPERATION => '0',

                                                 SIZE_I_IN => size_d_i_in,
                                                 SIZE_J_IN => size_k_j_in,

                                                 matrix_a_input => matrix_identity,
                                                 matrix_b_input => matrix_first_product
                                               );

    matrix_inverse := function_matrix_inverse (
                                               SIZE_I_IN => size_d_i_in,
                                               SIZE_J_IN => size_k_j_in,

                                               matrix_input => matrix_adder
                                             );

    matrix_first_product := function_matrix_product (
                                                     size_a_i_in => size_k_i_in,
                                                     size_a_j_in => size_k_j_in,
                                                     size_b_i_in => size_k_j_in,
                                                     size_b_j_in => size_d_i_in,

                                                     matrix_a_input => matrix_data_k_input,
                                                     matrix_b_input => matrix_inverse
                                                   );

    matrix_second_product := function_matrix_product (
                                                      size_a_i_in => size_k_i_in,
                                                      size_a_j_in => size_k_j_in,
                                                      size_b_i_in => size_d_i_in,
                                                      size_b_j_in => size_d_j_in,

                                                      matrix_a_input => matrix_first_product,
                                                      matrix_b_input => matrix_data_d_input
                                                    );

    matrix_adder := function_matrix_float_adder (
                                                 OPERATION => '0',

                                                 SIZE_I_IN => size_k_i_in,
                                                 SIZE_J_IN => size_d_j_in,

                                                 matrix_a_input => matrix_identity,
                                                 matrix_b_input => matrix_second_product
                                               );

    matrix_b_output := function_matrix_product (
                                                size_a_i_in => size_b_i_in,
                                                size_a_j_in => size_b_j_in,
                                                size_b_i_in => size_k_i_in,
                                                size_b_j_in => size_b_j_in,

                                                matrix_a_input => matrix_data_b_input,
                                                matrix_b_input => matrix_adder
                                              );

    return matrix_b_output;

  end function function_state_matrix_input;

  -- Compute the state matrix output.

  function function_state_matrix_output (
    -- Dimension limits for state matrix output.
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data c input.
    matrix_data_c_input : in matrix_buffer_t;
    matrix_data_d_input : in matrix_buffer_t;
    matrix_data_k_input : in matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix identity.
    variable matrix_identity : matrix_buffer_t;

    -- Working values for matrix product.
    variable matrix_product : matrix_buffer_t;
    variable matrix_adder   : matrix_buffer_t;
    variable matrix_inverse : matrix_buffer_t;

    -- Local storage for matrix c output.
    variable matrix_c_output : matrix_buffer_t;

  begin

    -- c = inv(I+D·K)·C

    matrix_identity := function_matrix_identity(size_d_i_in);

    matrix_product := function_matrix_product (
                                               size_a_i_in => size_d_i_in,
                                               size_a_j_in => size_d_j_in,
                                               size_b_i_in => size_k_i_in,
                                               size_b_j_in => size_k_j_in,

                                               matrix_a_input => matrix_data_d_input,
                                               matrix_b_input => matrix_data_k_input
                                             );

    matrix_adder := function_matrix_float_adder (
                                                 OPERATION => '0',

                                                 SIZE_I_IN => size_d_i_in,
                                                 SIZE_J_IN => size_k_j_in,

                                                 matrix_a_input => matrix_identity,
                                                 matrix_b_input => matrix_product
                                               );

    matrix_inverse := function_matrix_inverse (
                                               SIZE_I_IN => size_d_i_in,
                                               SIZE_J_IN => size_k_j_in,

                                               matrix_input => matrix_adder
                                             );

    matrix_c_output := function_matrix_product (
                                                size_a_i_in => size_k_j_in,
                                                size_a_j_in => size_d_i_in,
                                                size_b_i_in => size_c_i_in,
                                                size_b_j_in => size_c_j_in,

                                                matrix_a_input => matrix_inverse,
                                                matrix_b_input => matrix_data_c_input
                                              );

    return matrix_c_output;

  end function function_state_matrix_output;

  -- Compute the state matrix feedforward.

  function function_state_matrix_feedforward (
    -- Dimension limits for state matrix feedforward.
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data d input.
    matrix_data_d_input : in matrix_buffer_t;
    matrix_data_k_input : in matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix identity.
    variable matrix_identity : matrix_buffer_t;

    -- Working values for matrix product.
    variable matrix_product : matrix_buffer_t;
    variable matrix_adder   : matrix_buffer_t;
    variable matrix_inverse : matrix_buffer_t;

    -- Local storage for matrix d output.
    variable matrix_d_output : matrix_buffer_t;

  begin

    -- d = inv(I+D·K)·D

    matrix_identity := function_matrix_identity(size_d_i_in);

    matrix_product := function_matrix_product (
                                               size_a_i_in => size_d_i_in,
                                               size_a_j_in => size_d_j_in,
                                               size_b_i_in => size_k_i_in,
                                               size_b_j_in => size_k_j_in,

                                               matrix_a_input => matrix_data_d_input,
                                               matrix_b_input => matrix_data_k_input
                                             );

    matrix_adder := function_matrix_float_adder (
                                                 OPERATION => '0',

                                                 SIZE_I_IN => size_d_i_in,
                                                 SIZE_J_IN => size_k_j_in,

                                                 matrix_a_input => matrix_identity,
                                                 matrix_b_input => matrix_product
                                               );

    matrix_inverse := function_matrix_inverse (
                                               SIZE_I_IN => size_d_i_in,
                                               SIZE_J_IN => size_k_j_in,

                                               matrix_input => matrix_adder
                                             );

    matrix_d_output := function_matrix_product (
                                                size_a_i_in => size_k_j_in,
                                                size_a_j_in => size_d_i_in,
                                                size_b_i_in => size_d_i_in,
                                                size_b_j_in => size_d_j_in,

                                                matrix_a_input => matrix_inverse,
                                                matrix_b_input => matrix_data_d_input
                                              );

    return matrix_d_output;

  end function function_state_matrix_feedforward;

  ------------------------------------------------------------------------------
  -- STATE - OUTPUTS
  ------------------------------------------------------------------------------

  -- Compute the state vector output.

  function function_state_vector_output (
    -- Interface value for length k in.
    length_k_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Dimension limits for state vector output.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Dimension limits for state vector output.
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data a input.
    matrix_data_a_input : in matrix_buffer_t;
    matrix_data_b_input : in matrix_buffer_t;
    matrix_data_c_input : in matrix_buffer_t;
    matrix_data_d_input : in matrix_buffer_t;

    -- Interface value for matrix data k input.
    matrix_data_k_input : in matrix_buffer_t;

    -- Interface value for vector data u input.
    vector_data_u_input : in vector_buffer_t
  ) return vector_buffer_t is

    -- Working values for matrix data a internal.
    variable matrix_data_a_int : matrix_buffer_t;
    variable matrix_data_b_int : matrix_buffer_t;
    variable matrix_data_c_int : matrix_buffer_t;
    variable matrix_data_d_int : matrix_buffer_t;

    -- Local storage for matrix exponent.
    variable matrix_exponent : matrix_buffer_t;

    -- Working values for matrix first product.
    variable matrix_first_product  : matrix_buffer_t;
    variable matrix_second_product : matrix_buffer_t;

    -- Local storage for vector product.
    variable vector_product : vector_buffer_t;

    -- Local storage for data summation internal.
    variable data_summation_int : vector_buffer_t;

    -- Local storage for vector y output.
    variable vector_y_output : vector_buffer_t;

  begin

    -- x(k+1) = A·x(k) + B·u(k)
    -- y(k) = C·x(k) + D·u(k)

    matrix_data_a_int := function_state_matrix_state (
                                                      size_a_i_in => size_a_i_in,
                                                      size_a_j_in => size_a_j_in,
                                                      size_b_i_in => size_b_i_in,
                                                      size_b_j_in => size_b_j_in,
                                                      size_c_i_in => size_c_i_in,
                                                      size_c_j_in => size_c_j_in,
                                                      size_d_i_in => size_d_i_in,
                                                      size_d_j_in => size_d_j_in,

                                                      size_k_i_in => size_k_i_in,
                                                      size_k_j_in => size_k_j_in,

                                                      matrix_data_a_input => matrix_data_a_input,
                                                      matrix_data_b_input => matrix_data_b_input,
                                                      matrix_data_c_input => matrix_data_c_input,
                                                      matrix_data_d_input => matrix_data_d_input,

                                                      matrix_data_k_input => matrix_data_k_input
                                                    );

    matrix_data_b_int := function_state_matrix_input (
                                                      size_b_i_in => size_b_i_in,
                                                      size_b_j_in => size_b_j_in,
                                                      size_d_i_in => size_d_i_in,
                                                      size_d_j_in => size_d_j_in,

                                                      size_k_i_in => size_k_i_in,
                                                      size_k_j_in => size_k_j_in,

                                                      matrix_data_b_input => matrix_data_b_input,
                                                      matrix_data_d_input => matrix_data_d_input,

                                                      matrix_data_k_input => matrix_data_k_input
                                                    );

    matrix_data_c_int := function_state_matrix_output (
                                                       size_c_i_in => size_c_i_in,
                                                       size_c_j_in => size_c_j_in,
                                                       size_d_i_in => size_d_i_in,
                                                       size_d_j_in => size_d_j_in,

                                                       size_k_i_in => size_k_i_in,
                                                       size_k_j_in => size_k_j_in,

                                                       matrix_data_c_input => matrix_data_c_input,
                                                       matrix_data_d_input => matrix_data_d_input,

                                                       matrix_data_k_input => matrix_data_k_input
                                                     );

    matrix_data_d_int := function_state_matrix_feedforward (
                                                            size_d_i_in => size_d_i_in,
                                                            size_d_j_in => size_d_j_in,

                                                            size_k_i_in => size_k_i_in,
                                                            size_k_j_in => size_k_j_in,

                                                            matrix_data_d_input => matrix_data_d_input,

                                                            matrix_data_k_input => matrix_data_k_input
                                                          );

    -- y(k) = C·exp(A,k)·x(0) + summation(C·exp(A,k-j)·B·u(j))[j in 0 to k-1] + D·u(k)

    matrix_exponent := matrix_data_a_int;

    for i in 0 to to_integer(unsigned(length_k_in)) - 1 loop

      matrix_exponent := function_matrix_product (
                                                  size_a_i_in => size_a_i_in,
                                                  size_a_j_in => size_a_j_in,
                                                  size_b_i_in => size_a_i_in,
                                                  size_b_j_in => size_a_j_in,

                                                  matrix_a_input => matrix_data_a_int,
                                                  matrix_b_input => matrix_exponent
                                                );

    end loop;

    matrix_first_product := function_matrix_product (
                                                     size_a_i_in => size_c_i_in,
                                                     size_a_j_in => size_c_j_in,
                                                     size_b_i_in => size_a_i_in,
                                                     size_b_j_in => size_a_j_in,

                                                     matrix_a_input => matrix_data_c_int,
                                                     matrix_b_input => matrix_exponent
                                                   );

    vector_product := function_matrix_vector_product (
                                                      size_a_i_in => size_c_i_in,
                                                      size_a_j_in => size_a_j_in,
                                                      SIZE_B_IN   => size_a_j_in,

                                                      matrix_a_input => matrix_first_product,
                                                      vector_b_input => INITIAL_X
                                                    );

    -- Initial Summation
    data_summation_int := vector_product;

    -- Summation
    for j in 0 to to_integer(unsigned(length_k_in)) - 1 loop

      matrix_exponent := matrix_data_a_int;

      for i in 0 to to_integer(unsigned(length_k_in)) - j loop

        matrix_exponent := function_matrix_product (
                                                    size_a_i_in => size_a_i_in,
                                                    size_a_j_in => size_a_j_in,
                                                    size_b_i_in => size_a_i_in,
                                                    size_b_j_in => size_a_j_in,

                                                    matrix_a_input => matrix_data_a_int,
                                                    matrix_b_input => matrix_exponent
                                                  );

      end loop;

      matrix_first_product := function_matrix_product (
                                                       size_a_i_in => size_c_i_in,
                                                       size_a_j_in => size_c_j_in,
                                                       size_b_i_in => size_a_i_in,
                                                       size_b_j_in => size_a_j_in,

                                                       matrix_a_input => matrix_data_c_int,
                                                       matrix_b_input => matrix_exponent
                                                     );

      matrix_second_product := function_matrix_product (
                                                        size_a_i_in => size_c_i_in,
                                                        size_a_j_in => size_a_j_in,
                                                        size_b_i_in => size_b_i_in,
                                                        size_b_j_in => size_b_j_in,

                                                        matrix_a_input => matrix_first_product,
                                                        matrix_b_input => matrix_data_b_int
                                                      );

      vector_product := function_matrix_vector_product (
                                                        size_a_i_in => size_c_i_in,
                                                        size_a_j_in => size_a_j_in,
                                                        SIZE_B_IN   => size_a_j_in,

                                                        matrix_a_input => matrix_second_product,
                                                        vector_b_input => vector_data_u_input
                                                      );

      data_summation_int := function_vector_float_adder (
                                                         OPERATION => '0',

                                                         size_in => size_a_j_in,

                                                         vector_a_input => data_summation_int,
                                                         vector_b_input => vector_product
                                                       );

    end loop;

    vector_product := function_matrix_vector_product (
                                                      size_a_i_in => size_d_i_in,
                                                      size_a_j_in => size_d_j_in,
                                                      SIZE_B_IN   => size_d_j_in,

                                                      matrix_a_input => matrix_data_d_int,
                                                      vector_b_input => vector_data_u_input
                                                    );

    vector_y_output := function_vector_float_adder (
                                                    OPERATION => '0',

                                                    size_in => size_a_j_in,

                                                    vector_a_input => data_summation_int,
                                                    vector_b_input => vector_product
                                                  );

    return vector_y_output;

  end function function_state_vector_output;

  -- Compute the state vector state.

  function function_state_vector_state (
    -- Interface value for length k in.
    length_k_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Dimension limits for state vector state.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Dimension limits for state vector state.
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data a input.
    matrix_data_a_input : in matrix_buffer_t;
    matrix_data_b_input : in matrix_buffer_t;
    matrix_data_c_input : in matrix_buffer_t;
    matrix_data_d_input : in matrix_buffer_t;

    -- Interface value for matrix data k input.
    matrix_data_k_input : in matrix_buffer_t;

    -- Interface value for vector data u input.
    vector_data_u_input : in vector_buffer_t
  ) return vector_buffer_t is

    -- Working values for matrix data a internal.
    variable matrix_data_a_int : matrix_buffer_t;
    variable matrix_data_b_int : matrix_buffer_t;
    variable matrix_data_c_int : matrix_buffer_t;
    variable matrix_data_d_int : matrix_buffer_t;

    -- Working values for matrix exponent.
    variable matrix_exponent : matrix_buffer_t;
    variable matrix_product  : matrix_buffer_t;

    -- Local storage for vector product.
    variable vector_product : vector_buffer_t;

    -- Local storage for vector x output.
    variable vector_x_output : vector_buffer_t;

  begin

    -- x(k+1) = A·x(k) + B·u(k)
    -- y(k) = C·x(k) + D·u(k)

    matrix_data_a_int := function_state_matrix_state (
                                                      size_a_i_in => size_a_i_in,
                                                      size_a_j_in => size_a_j_in,
                                                      size_b_i_in => size_b_i_in,
                                                      size_b_j_in => size_b_j_in,
                                                      size_c_i_in => size_c_i_in,
                                                      size_c_j_in => size_c_j_in,
                                                      size_d_i_in => size_d_i_in,
                                                      size_d_j_in => size_d_j_in,

                                                      size_k_i_in => size_k_i_in,
                                                      size_k_j_in => size_k_j_in,

                                                      matrix_data_a_input => matrix_data_a_input,
                                                      matrix_data_b_input => matrix_data_b_input,
                                                      matrix_data_c_input => matrix_data_c_input,
                                                      matrix_data_d_input => matrix_data_d_input,

                                                      matrix_data_k_input => matrix_data_k_input
                                                    );

    matrix_data_b_int := function_state_matrix_input (
                                                      size_b_i_in => size_b_i_in,
                                                      size_b_j_in => size_b_j_in,
                                                      size_d_i_in => size_d_i_in,
                                                      size_d_j_in => size_d_j_in,

                                                      size_k_i_in => size_k_i_in,
                                                      size_k_j_in => size_k_j_in,

                                                      matrix_data_b_input => matrix_data_b_input,
                                                      matrix_data_d_input => matrix_data_d_input,

                                                      matrix_data_k_input => matrix_data_k_input
                                                    );

    matrix_data_c_int := function_state_matrix_output (
                                                       size_c_i_in => size_c_i_in,
                                                       size_c_j_in => size_c_j_in,
                                                       size_d_i_in => size_d_i_in,
                                                       size_d_j_in => size_d_j_in,

                                                       size_k_i_in => size_k_i_in,
                                                       size_k_j_in => size_k_j_in,

                                                       matrix_data_c_input => matrix_data_c_input,
                                                       matrix_data_d_input => matrix_data_d_input,

                                                       matrix_data_k_input => matrix_data_k_input
                                                     );

    matrix_data_d_int := function_state_matrix_feedforward (
                                                            size_d_i_in => size_d_i_in,
                                                            size_d_j_in => size_d_j_in,

                                                            size_k_i_in => size_k_i_in,
                                                            size_k_j_in => size_k_j_in,

                                                            matrix_data_d_input => matrix_data_d_input,

                                                            matrix_data_k_input => matrix_data_k_input
                                                          );

    -- x(k) = exp(A,k)·x(0) + summation(exp(A,k-j-1)·B·u(j))[j in 0 to k-1]

    matrix_exponent := matrix_data_a_int;

    for i in 0 to to_integer(unsigned(length_k_in)) - 1 loop

      matrix_exponent := function_matrix_product (
                                                  size_a_i_in => size_a_i_in,
                                                  size_a_j_in => size_a_j_in,
                                                  size_b_i_in => size_a_i_in,
                                                  size_b_j_in => size_a_j_in,

                                                  matrix_a_input => matrix_data_a_int,
                                                  matrix_b_input => matrix_exponent
                                                );

    end loop;

    vector_product := function_matrix_vector_product (
                                                      size_a_i_in => size_c_i_in,
                                                      size_a_j_in => size_a_j_in,
                                                      SIZE_B_IN   => size_a_j_in,

                                                      matrix_a_input => matrix_exponent,
                                                      vector_b_input => INITIAL_X
                                                    );

    -- Initial Summation
    vector_x_output := vector_product;

    -- Summation
    for j in 0 to to_integer(unsigned(length_k_in)) - 1 loop

      matrix_exponent := matrix_data_a_int;

      for i in 0 to to_integer(unsigned(length_k_in)) - j loop

        matrix_exponent := function_matrix_product (
                                                    size_a_i_in => size_a_i_in,
                                                    size_a_j_in => size_a_j_in,
                                                    size_b_i_in => size_a_i_in,
                                                    size_b_j_in => size_a_j_in,

                                                    matrix_a_input => matrix_data_a_int,
                                                    matrix_b_input => matrix_exponent
                                                  );

      end loop;

      matrix_product := function_matrix_product (
                                                 size_a_i_in => size_a_i_in,
                                                 size_a_j_in => size_a_j_in,
                                                 size_b_i_in => size_b_i_in,
                                                 size_b_j_in => size_b_j_in,

                                                 matrix_a_input => matrix_exponent,
                                                 matrix_b_input => matrix_data_b_int
                                               );

      vector_product := function_matrix_vector_product (
                                                        size_a_i_in => size_a_i_in,
                                                        size_a_j_in => size_b_j_in,
                                                        SIZE_B_IN   => size_b_j_in,

                                                        matrix_a_input => matrix_product,
                                                        vector_b_input => vector_data_u_input
                                                      );

      vector_x_output := function_vector_float_adder (
                                                      OPERATION => '0',

                                                      size_in => size_a_j_in,

                                                      vector_a_input => vector_x_output,
                                                      vector_b_input => vector_product
                                                    );

    end loop;

    return vector_x_output;

  end function function_state_vector_state;

  ------------------------------------------------------------------------------
  -- STATE - TOP
  ------------------------------------------------------------------------------

  -- Compute the state top.

  function function_state_top (
    -- Interface value for length k in.
    length_k_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Dimension limits for state top.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Dimension limits for state top.
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix data a input.
    matrix_data_a_input : in matrix_buffer_t;
    matrix_data_b_input : in matrix_buffer_t;
    matrix_data_c_input : in matrix_buffer_t;
    matrix_data_d_input : in matrix_buffer_t;

    -- Interface value for matrix data k input.
    matrix_data_k_input : in matrix_buffer_t;

    -- Interface value for vector data u input.
    vector_data_u_input : in vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector y output.
    variable vector_y_output : vector_buffer_t;

  begin

    -- x(k+1) = A·x(k) + B·u(k)
    -- y(k) = C·x(k) + D·u(k)

    -- x(k) = exp(A,k)·x(0) + summation(exp(A,k-j-1)·B·u(j))[j in 0 to k-1]
    -- y(k) = C·exp(A,k)·x(0) + summation(C·exp(A,k-j)·B·u(j))[j in 0 to k-1] + D·u(k)

    -- SIZE: A[N,N]; B[N,P]; C[Q,N]; D[Q,P]; K[P,P]; x[N,1]; y[Q,1]; u[P,1];

    vector_y_output := function_state_vector_output (
                                                     length_k_in => length_k_in,

                                                     size_a_i_in => size_a_i_in,
                                                     size_a_j_in => size_a_j_in,
                                                     size_b_i_in => size_b_i_in,
                                                     size_b_j_in => size_b_j_in,
                                                     size_c_i_in => size_c_i_in,
                                                     size_c_j_in => size_c_j_in,
                                                     size_d_i_in => size_d_i_in,
                                                     size_d_j_in => size_d_j_in,

                                                     size_k_i_in => size_k_i_in,
                                                     size_k_j_in => size_k_j_in,

                                                     matrix_data_a_input => matrix_data_a_input,
                                                     matrix_data_b_input => matrix_data_b_input,
                                                     matrix_data_c_input => matrix_data_c_input,
                                                     matrix_data_d_input => matrix_data_d_input,

                                                     matrix_data_k_input => matrix_data_k_input,

                                                     vector_data_u_input => vector_data_u_input
                                                   );

    return vector_y_output;

  end function function_state_top;

end package body model_state_vhdl_pkg;
