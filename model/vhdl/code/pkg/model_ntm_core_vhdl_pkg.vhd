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
  use ieee.float_pkg.all;
  use work.model_arithmetic_vhdl_pkg.all;
  use work.model_math_vhdl_pkg.all;
  use work.model_fnn_controller_vhdl_pkg.all;

-- Share ntm core declarations across the design units.
package model_ntm_core_vhdl_pkg is

  -- Only the interface axes exceed the base buffer capacity.
  constant MAX_S : integer := 2 * CONTROL_SIZE;
  constant MAX_M : integer := 2 * CONTROL_SIZE + 3;

  -- Indexed storage for NTM v buffer.

  type ntm_v_buffer_t is array(CONTROL_SIZE - 1 downto 0, MAX_S - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Indexed storage for NTM d buffer.

  type ntm_d_buffer_t is array(CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0, MAX_M - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- READ HEADS
  ------------------------------------------------------------------------------

  component model_reading is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the reading.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the reading.
      start : in    std_logic;
      ready : out   std_logic;

      m_in_j_enable : in    std_logic; -- for j in 0 to N-1
      m_in_k_enable : in    std_logic; -- for k in 0 to W-1

      w_in_i_enable : in    std_logic; -- for i in 0 to R-1
      w_in_j_enable : in    std_logic; -- for j in 0 to N-1

      m_out_j_enable : out   std_logic; -- for j in 0 to N-1
      m_out_k_enable : out   std_logic; -- for k in 0 to W-1

      w_out_i_enable : out   std_logic; -- for i in 0 to R-1
      w_out_j_enable : out   std_logic; -- for j in 0 to N-1

      r_out_i_enable : out   std_logic; -- for i in 0 to R-1
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      -- DATA
      -- Dimension limits for the reading.
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the W channel.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the R channel.
      r_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- WRITE HEADS
  ------------------------------------------------------------------------------

  component model_writing is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the writing.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the writing.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the M input.
      m_in_j_enable : in    std_logic;
      m_in_k_enable : in    std_logic;

      -- Transfer strobes for the W input.
      w_in_i_enable : in    std_logic;
      w_in_j_enable : in    std_logic;

      -- Transfer strobes for the A input.
      a_in_enable : in    std_logic;

      -- Transfer strobes for the W output.
      w_out_i_enable : out   std_logic;
      w_out_j_enable : out   std_logic;

      -- Transfer strobes for the A output.
      a_out_enable : out   std_logic;

      -- Transfer strobes for the M output.
      m_out_j_enable : out   std_logic;
      m_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the writing.
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the M channel.
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the M channel.
      m_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_erasing is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the erasing.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the erasing.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the M input.
      m_in_j_enable : in    std_logic;
      m_in_k_enable : in    std_logic;

      w_in_i_enable : in    std_logic; -- for i in 0 to R-1
      w_in_j_enable : in    std_logic; -- for j in 0 to N-1

      e_in_enable : in    std_logic; -- for k in 0 to W-1

      w_out_i_enable : out   std_logic; -- for i in 0 to R-1
      w_out_j_enable : out   std_logic; -- for j in 0 to N-1

      e_out_enable : out   std_logic; -- for k in 0 to W-1

      m_out_j_enable : out   std_logic;
      m_out_k_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the erasing.
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the M channel.
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      e_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the M channel.
      m_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- MEMORY
  ------------------------------------------------------------------------------

  component model_content_based_addressing is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the content based addressing.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the content based addressing.
      start : in    std_logic;
      ready : out   std_logic;

      -- Transfer strobes for the K input.
      k_in_enable : in    std_logic;

      -- Transfer strobes for the K output.
      k_out_enable : out   std_logic;

      -- Transfer strobes for the M input.
      m_in_i_enable : in    std_logic;
      m_in_j_enable : in    std_logic;

      -- Transfer strobes for the M output.
      m_out_i_enable : out   std_logic;
      m_out_j_enable : out   std_logic;

      -- Transfer strobes for the C output.
      c_out_enable : out   std_logic;

      -- DATA
      -- Dimension limits for the content based addressing.
      size_i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the K channel.
      k_in    : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      beta_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      m_in    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the C channel.
      c_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_addressing is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the addressing.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the addressing.
      start : in    std_logic;
      ready : out   std_logic;

      k_in_i_enable : in    std_logic; -- for i in 0 to R-1
      k_in_k_enable : in    std_logic; -- for k in 0 to W-1

      beta_in_enable : in    std_logic; -- for i in 0 to R-1

      g_in_enable : in    std_logic; -- for i in 0 to R-1

      s_in_i_enable : in    std_logic; -- for i in 0 to R-1
      s_in_j_enable : in    std_logic; -- for j in 0 to N-1

      gamma_in_enable : in    std_logic; -- for i in 0 to R-1

      k_out_i_enable : out   std_logic; -- for i in 0 to R-1
      k_out_k_enable : out   std_logic; -- for k in 0 to W-1

      beta_out_enable : out   std_logic; -- for i in 0 to R-1

      g_out_enable : out   std_logic; -- for i in 0 to R-1

      s_out_i_enable : out   std_logic; -- for i in 0 to R-1
      s_out_j_enable : out   std_logic; -- for j in 0 to N-1

      gamma_out_enable : out   std_logic; -- for i in 0 to R-1

      m_in_j_enable : in    std_logic; -- for j in 0 to N-1
      m_in_k_enable : in    std_logic; -- for k in 0 to W-1

      m_out_j_enable : out   std_logic; -- for j in 0 to N-1
      m_out_k_enable : out   std_logic; -- for k in 0 to W-1

      w_in_i_enable : in    std_logic; -- for i in 0 to R-1
      w_in_j_enable : in    std_logic; -- for j in 0 to N-1

      w_out_i_enable : out   std_logic; -- for i in 0 to R-1
      w_out_j_enable : out   std_logic; -- for j in 0 to N-1

      -- DATA
      -- Dimension limits for the addressing.
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the K channel.
      k_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      beta_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      g_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      s_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      gamma_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the M channel.
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the W channel.
      w_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- TOP
  ------------------------------------------------------------------------------

  component model_top is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4;
      SIZE_T       : integer range 2 to 65535 := 3;
      USE_LSTM     : boolean := false
    );
    port (
      -- GLOBAL
      -- Clock and reset for the top.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the top.
      start : in    std_logic;
      ready : out   std_logic;

      w_in_l_enable : in    std_logic; -- for l in 0 to L-1
      w_in_x_enable : in    std_logic; -- for x in 0 to X-1

      w_out_l_enable : out   std_logic; -- for l in 0 to L-1
      w_out_x_enable : out   std_logic; -- for x in 0 to X-1

      k_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      k_in_l_enable : in    std_logic; -- for l in 0 to L-1
      k_in_k_enable : in    std_logic; -- for k in 0 to W-1

      k_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      k_out_l_enable : out   std_logic; -- for l in 0 to L-1
      k_out_k_enable : out   std_logic; -- for k in 0 to W-1

      u_in_l_enable : in    std_logic; -- for l in 0 to L-1
      u_in_p_enable : in    std_logic; -- for p in 0 to L-1

      u_out_l_enable : out   std_logic; -- for l in 0 to L-1
      u_out_p_enable : out   std_logic; -- for p in 0 to L-1

      v_in_l_enable : in    std_logic; -- for l in 0 to L-1
      v_in_s_enable : in    std_logic; -- for s in 0 to S-1

      v_out_l_enable : out   std_logic; -- for l in 0 to L-1
      v_out_s_enable : out   std_logic; -- for s in 0 to S-1

      d_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      d_in_l_enable : in    std_logic; -- for l in 0 to L-1
      d_in_m_enable : in    std_logic; -- for m in 0 to M-1

      d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      d_out_l_enable : out   std_logic; -- for l in 0 to L-1
      d_out_m_enable : out   std_logic; -- for m in 0 to M-1

      b_in_enable : in    std_logic; -- for l in 0 to L-1

      b_out_enable : out   std_logic; -- for l in 0 to L-1

      x_in_enable : in    std_logic; -- for x in 0 to X-1

      x_out_enable : out   std_logic; -- for x in 0 to X-1

      p_in_i_enable : in    std_logic; -- for i in 0 to R-1
      p_in_y_enable : in    std_logic; -- for y in 0 to Y-1
      p_in_k_enable : in    std_logic; -- for k in 0 to W-1

      p_out_i_enable : out   std_logic; -- for i in 0 to R-1
      p_out_y_enable : out   std_logic; -- for y in 0 to Y-1
      p_out_k_enable : out   std_logic; -- for k in 0 to W-1

      q_in_y_enable : in    std_logic; -- for y in 0 to Y-1
      q_in_l_enable : in    std_logic; -- for l in 0 to L-1

      q_out_y_enable : out   std_logic; -- for y in 0 to Y-1
      q_out_l_enable : out   std_logic; -- for l in 0 to L-1

      y_out_enable : out   std_logic; -- for y in 0 to Y-1

      -- DATA
      -- Dimension limits for the top.
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_y_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the W channel.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the P channel.
      p_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Y channel.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_interface_vector is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the interface vector.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the interface vector.
      start : in    std_logic;
      ready : out   std_logic;

      -- Weight
      u_in_s_enable : in    std_logic; -- for s in 0 to S-1
      u_in_l_enable : in    std_logic; -- for l in 0 to L-1

      u_out_s_enable : out   std_logic; -- for s in 0 to S-1
      u_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- Hidden State
      h_in_enable : in    std_logic; -- for l in 0 to L-1

      h_out_enable : in    std_logic; -- for l in 0 to L-1

      -- Interface
      xi_out_enable : in    std_logic; -- for s in 0 to S-1

      -- DATA
      -- Dimension limits for the interface vector.
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the U channel.
      u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the H channel.
      h_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the XI channel.
      xi_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_interface_matrix is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the interface matrix.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the interface matrix.
      start : in    std_logic;
      ready : out   std_logic;

      -- Weight
      u_in_i_enable : in    std_logic; -- for i in 0 to R-1
      u_in_m_enable : in    std_logic; -- for m in 0 to M-1
      u_in_l_enable : in    std_logic; -- for l in 0 to L-1

      u_out_i_enable : out   std_logic; -- for i in 0 to R-1
      u_out_m_enable : out   std_logic; -- for m in 0 to M-1
      u_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- Hidden State
      h_in_i_enable : in    std_logic; -- for i in 0 to R-1
      h_in_l_enable : in    std_logic; -- for l in 0 to L-1

      h_out_i_enable : in    std_logic; -- for i in 0 to R-1
      h_out_l_enable : in    std_logic; -- for l in 0 to L-1

      -- Interface
      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      -- DATA
      -- Dimension limits for the interface matrix.
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the U channel.
      u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the H channel.
      h_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the RHO channel.
      rho_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_output_vector is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the output vector.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the output vector.
      start : in    std_logic;
      ready : out   std_logic;

      p_in_i_enable : in    std_logic; -- for i in 0 to R-1
      p_in_y_enable : in    std_logic; -- for y in 0 to Y-1
      p_in_k_enable : in    std_logic; -- for k in 0 to W-1

      p_out_i_enable : out   std_logic; -- for i in 0 to R-1
      p_out_y_enable : out   std_logic; -- for y in 0 to Y-1
      p_out_k_enable : out   std_logic; -- for k in 0 to W-1

      r_in_i_enable : in    std_logic; -- for i in 0 to R-1
      r_in_k_enable : in    std_logic; -- for j in 0 to W-1

      r_out_i_enable : out   std_logic; -- for i in 0 to R-1
      r_out_k_enable : out   std_logic; -- for j in 0 to W-1

      q_in_y_enable : in    std_logic; -- for y in 0 to Y-1
      q_in_l_enable : in    std_logic; -- for l in 0 to L-1

      q_out_y_enable : out   std_logic; -- for y in 0 to Y-1
      q_out_l_enable : out   std_logic; -- for l in 0 to L-1

      h_in_enable : in    std_logic; -- for l in 0 to L-1

      h_out_enable : out   std_logic; -- for l in 0 to L-1

      y_out_enable : out   std_logic; -- for y in 0 to Y-1

      -- DATA
      -- Dimension limits for the output vector.
      size_y_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the P channel.
      p_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the Q channel.
      q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Y channel.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- READ HEADS
  ------------------------------------------------------------------------------

  -- Compute the model reading.

  function function_model_reading (
    -- Dimension limits for reading.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    matrix_m_input : matrix_buffer_t
  ) return matrix_buffer_t;

  ------------------------------------------------------------------------------
  -- WRITE HEADS
  ------------------------------------------------------------------------------

  -- Compute the model writing.

  function function_model_writing (
    -- Dimension limits for writing.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix m input.
    matrix_m_input : matrix_buffer_t;
    vector_a_input : vector_buffer_t;
    matrix_w_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model erasing.

  function function_model_erasing (
    -- Dimension limits for erasing.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix m input.
    matrix_m_input : matrix_buffer_t;
    vector_e_input : vector_buffer_t;
    matrix_w_input : matrix_buffer_t
  ) return matrix_buffer_t;

  ------------------------------------------------------------------------------
  -- MEMORY
  ------------------------------------------------------------------------------

  -- Compute the model vector content based addressing.

  function function_model_vector_content_based_addressing (
    -- Dimension limits for vector content based addressing.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector k input.
    vector_k_input    : vector_buffer_t;
    scalar_beta_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_m_input    : matrix_buffer_t
  ) return vector_buffer_t;

  -- Compute the model matrix content based addressing.

  function function_model_matrix_content_based_addressing (
    -- Dimension limits for matrix content based addressing.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix k input.
    matrix_k_input    : matrix_buffer_t;
    vector_beta_input : vector_buffer_t;
    matrix_m_input    : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model addressing.

  function function_model_addressing (
    -- Dimension limits for addressing.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix k input.
    matrix_k_input     : matrix_buffer_t;
    vector_beta_input  : vector_buffer_t;
    vector_g_input     : vector_buffer_t;
    matrix_s_input     : matrix_buffer_t;
    vector_gamma_input : vector_buffer_t;

    -- Interface value for matrix m input.
    matrix_m_input : matrix_buffer_t;

    -- Interface value for matrix w input.
    matrix_w_input : matrix_buffer_t

  ) return matrix_buffer_t;

  ------------------------------------------------------------------------------
  -- TOP - INTERFACE
  ------------------------------------------------------------------------------

  -- Compute the model interface vector.

  function function_model_interface_vector (
    -- Dimension limits for interface vector.
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix u input.
    matrix_u_input : matrix_buffer_t;

    -- Interface value for vector h input.
    vector_h_input : vector_buffer_t
  ) return vector_buffer_t;

  -- Compute the model interface matrix.

  function function_model_interface_matrix (
    -- Dimension limits for interface matrix.
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for tensor u input.
    tensor_u_input : tensor_buffer_t;

    -- Interface value for vector h input.
    vector_h_input : vector_buffer_t
  ) return matrix_buffer_t;

  ------------------------------------------------------------------------------
  -- TOP - OUTPUT
  ------------------------------------------------------------------------------

  -- Compute the model output vector.

  function function_model_output_vector (
    -- Dimension limits for output vector.
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor p input.
    tensor_p_input : tensor_buffer_t;
    matrix_r_input : matrix_buffer_t;

    -- Interface values for matrix q input.
    matrix_q_input : matrix_buffer_t;
    vector_h_input : vector_buffer_t
  ) return vector_buffer_t;

  ------------------------------------------------------------------------------
  -- TOP
  ------------------------------------------------------------------------------

  -- Compute the model top.

  function function_model_top (
    -- Dimension limits for top.
    size_t_in : in std_logic_vector;
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    tensor_k_input : tensor_buffer_t;
    matrix_u_input : matrix_buffer_t;
    matrix_v_input : ntm_v_buffer_t;
    tensor_d_input : ntm_d_buffer_t;
    vector_b_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t;

    -- Interface values for tensor p input.
    tensor_p_input : tensor_buffer_t;
    matrix_q_input : matrix_buffer_t;
    use_lstm : boolean := false
  ) return vector_buffer_t;

end package model_ntm_core_vhdl_pkg;

package body model_ntm_core_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- READ HEADS
  ------------------------------------------------------------------------------

  -- Compute the model reading.

  function function_model_reading (
    -- Dimension limits for reading.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    matrix_m_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix r output.
    variable matrix_r_output : matrix_buffer_t := (others => (others => ZERO_DATA));

  begin

    -- r(t;i;k) = summation(w(t;i;j)·M(t;j;k)) over memory locations.
    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

        for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

          matrix_r_output(i, k) := function_scalar_float_adder('0', matrix_r_output(i, k), function_scalar_float_multiplier(matrix_w_input(i, j), matrix_m_input(j, k)));

        end loop;

      end loop;

    end loop;

    return matrix_r_output;

  end function function_model_reading;

  ------------------------------------------------------------------------------
  -- WRITE HEADS
  ------------------------------------------------------------------------------

  -- Compute the model writing.

  function function_model_writing (
    -- Dimension limits for writing.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix m input.
    matrix_m_input : matrix_buffer_t;
    vector_a_input : vector_buffer_t;
    matrix_w_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Working values for matrix first operation internal.
    variable matrix_first_operation_int  : matrix_buffer_t;
    variable matrix_second_operation_int : matrix_buffer_t;

    -- Local storage for vector w internal.
    variable vector_w_int : vector_buffer_t;

    -- Local storage for matrix m output.
    variable matrix_m_output : matrix_buffer_t;

  begin

    -- M(t;j;k) = M(t;j;k) + w(t;i;j)·a(t;k)
    matrix_first_operation_int := (others => (others => ZERO_DATA));

    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        vector_w_int(j) := matrix_w_input(i, j);

      end loop;

      matrix_second_operation_int := function_transpose_vector_product (
                                                                        SIZE_A_IN => size_n_in,
                                                                        SIZE_B_IN => size_w_in,

                                                                        vector_a_input => vector_w_int,
                                                                        vector_b_input => vector_a_input
                                                                      );

      matrix_first_operation_int := function_matrix_float_adder (
                                                                 OPERATION => '0',

                                                                 size_i_in => size_n_in,
                                                                 size_j_in => size_w_in,

                                                                 matrix_a_input => matrix_first_operation_int,
                                                                 matrix_b_input => matrix_second_operation_int
                                                               );

    end loop;

    matrix_m_output := function_matrix_float_adder (
                                                    OPERATION => '0',

                                                    size_i_in => size_n_in,
                                                    size_j_in => size_w_in,

                                                    matrix_a_input => matrix_m_input,
                                                    matrix_b_input => matrix_first_operation_int
                                                  );

    return matrix_m_output;

  end function function_model_writing;

  -- Compute the model erasing.

  function function_model_erasing (
    -- Dimension limits for erasing.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix m input.
    matrix_m_input : matrix_buffer_t;
    vector_e_input : vector_buffer_t;
    matrix_w_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Working values for matrix first operation internal.
    variable matrix_first_operation_int  : matrix_buffer_t;
    variable matrix_second_operation_int : matrix_buffer_t;

    -- Local storage for vector w internal.
    variable vector_w_int : vector_buffer_t;

    -- Local storage for matrix m output.
    variable matrix_m_output : matrix_buffer_t;

  begin

    -- M(t;j;k) = M(t;j;k)·(1 - w(t;i;j)·e(t;k))
    matrix_first_operation_int := (others => (others => ONE_DATA));

    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        vector_w_int(j) := matrix_w_input(i, j);

      end loop;

      matrix_second_operation_int := function_transpose_vector_product (
                                                                        SIZE_A_IN => size_n_in,
                                                                        SIZE_B_IN => size_w_in,

                                                                        vector_a_input => vector_w_int,
                                                                        vector_b_input => vector_e_input
                                                                      );

      matrix_first_operation_int := function_matrix_float_adder (
                                                                 OPERATION => '1',

                                                                 size_i_in => size_n_in,
                                                                 size_j_in => size_w_in,

                                                                 matrix_a_input => matrix_first_operation_int,
                                                                 matrix_b_input => matrix_second_operation_int
                                                               );

    end loop;

    matrix_m_output := function_matrix_float_multiplier (
                                                         size_i_in => size_n_in,
                                                         size_j_in => size_w_in,

                                                         matrix_a_input => matrix_m_input,
                                                         matrix_b_input => matrix_first_operation_int
                                                       );

    return matrix_m_output;

  end function function_model_erasing;

  ------------------------------------------------------------------------------
  -- MEMORY
  ------------------------------------------------------------------------------

  -- Compute the model vector content based addressing.

  function function_model_vector_content_based_addressing (
    -- Dimension limits for vector content based addressing.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector k input.
    vector_k_input    : vector_buffer_t;
    scalar_beta_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_m_input    : matrix_buffer_t
  ) return vector_buffer_t is

    -- Working values for row data.
    variable row_data        : vector_buffer_t                          := (others => ZERO_DATA);
    variable similarity      : vector_buffer_t                          := (others => ZERO_DATA);
    variable scores          : vector_buffer_t                          := (others => ZERO_DATA);
    variable vector_c_output : vector_buffer_t                          := (others => ZERO_DATA);
    variable peak            : std_logic_vector(DATA_SIZE - 1 downto 0) := ZERO_DATA;
    variable total           : std_logic_vector(DATA_SIZE - 1 downto 0) := ZERO_DATA;

  begin

    -- Stable softmax over all slots of this head, not a running prefix.
    for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

      for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

        row_data(k) := matrix_m_input(j, k);

      end loop;

      similarity := function_vector_cosine_similarity(size_w_in, vector_k_input, row_data);
      scores(j)  := function_scalar_float_multiplier(scalar_beta_input, similarity(to_integer(unsigned(size_w_in)) - 1));

      if j = 0 or to_float(scores(j), 11, 52) > to_float(peak, 11, 52) then
        peak := scores(j);
      end if;

    end loop;

    for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

      scores(j) := function_scalar_exponentiator(function_scalar_float_adder('1', scores(j), peak));
      total     := function_scalar_float_adder('0', total, scores(j));

    end loop;

    for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

      vector_c_output(j) := function_scalar_float_divider(scores(j), total);

    end loop;

    return vector_c_output;

  end function function_model_vector_content_based_addressing;

  -- Compute the model matrix content based addressing.

  function function_model_matrix_content_based_addressing (
    -- Dimension limits for matrix content based addressing.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix k input.
    matrix_k_input    : matrix_buffer_t;
    vector_beta_input : vector_buffer_t;
    matrix_m_input    : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Working values for key.
    variable key             : vector_buffer_t := (others => ZERO_DATA);
    variable weights         : vector_buffer_t := (others => ZERO_DATA);
    variable matrix_c_output : matrix_buffer_t := (others => (others => ZERO_DATA));

  begin

    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

        key(k) := matrix_k_input(i, k);

      end loop;

      weights := function_model_vector_content_based_addressing(size_n_in, size_w_in, key, vector_beta_input(i), matrix_m_input);

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        matrix_c_output(i, j) := weights(j);

      end loop;

    end loop;

    return matrix_c_output;

  end function function_model_matrix_content_based_addressing;

  -- Compute the model addressing.

  function function_model_addressing (
    -- Dimension limits for addressing.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix k input.
    matrix_k_input     : matrix_buffer_t;
    vector_beta_input  : vector_buffer_t;
    vector_g_input     : vector_buffer_t;
    matrix_s_input     : matrix_buffer_t;
    vector_gamma_input : vector_buffer_t;

    -- Interface value for matrix m input.
    matrix_m_input : matrix_buffer_t;

    -- Interface value for matrix w input.
    matrix_w_input : matrix_buffer_t

  ) return matrix_buffer_t is

    -- Local storage for matrix wc output.
    variable matrix_wc_output : matrix_buffer_t;

    -- Working values for vector wg output.
    variable vector_wg_output : vector_buffer_t;
    variable matrix_wg_output : matrix_buffer_t;

    -- Working values for total.
    variable total           : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable vector_s_input  : vector_buffer_t;
    variable vector_w_output : vector_buffer_t;
    variable matrix_w_output : matrix_buffer_t;

  begin

    -- wc(t;i;j) = C(M(t;j;k),k(t;i;k),beta(t;i))
    matrix_wc_output := function_model_matrix_content_based_addressing (
                                                                        size_r_in => size_r_in,
                                                                        size_n_in => size_n_in,
                                                                        size_w_in => size_w_in,

                                                                        matrix_k_input    => matrix_k_input,
                                                                        vector_beta_input => vector_beta_input,
                                                                        matrix_m_input    => matrix_m_input
                                                                      );

    -- Interpolate each head with its previous weights.
    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        matrix_wg_output(i, j) := function_scalar_float_adder('0',
                                                              function_scalar_float_multiplier(vector_g_input(i), matrix_wc_output(i, j)),
                                                              function_scalar_float_multiplier(function_scalar_float_adder('1', ONE_DATA, vector_g_input(i)), matrix_w_input(i, j)));

      end loop;

    end loop;

    -- w(t;i;j) = wg(t;i;j)*s(t;i;j)
    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        vector_wg_output(j) := matrix_wg_output(i, j);
        vector_s_input(j)   := matrix_s_input(i, j);

      end loop;

      vector_w_output := function_vector_convolution (
                                                      LENGTH_IN => size_n_in,

                                                      vector_a_input => vector_wg_output,
                                                      vector_b_input => vector_s_input
                                                    );

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        matrix_w_output(i, j) := vector_w_output(j);

      end loop;

    end loop;

    -- Normalize each head. A zero exponent gives equal weights at reset.
    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      total := ZERO_DATA;

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        if unsigned(vector_gamma_input(i)(62 downto 0)) = 0 then
          matrix_w_output(i, j) := ONE_DATA;
        elsif vector_gamma_input(i) = ONE_DATA then
          null;
        elsif vector_gamma_input(i) = TWO_DATA then
          matrix_w_output(i, j) := function_scalar_float_multiplier(matrix_w_output(i, j), matrix_w_output(i, j));
        elsif matrix_w_output(i, j)(63) = '1' or unsigned(matrix_w_output(i, j)(62 downto 0)) = 0 then
          matrix_w_output(i, j) := ZERO_DATA;
        else
          matrix_w_output(i, j) := function_scalar_power(matrix_w_output(i, j), vector_gamma_input(i));
        end if;

        total := function_scalar_float_adder('0', total, matrix_w_output(i, j));

      end loop;

      if unsigned(total(62 downto 0)) /= 0 then

        for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

          matrix_w_output(i, j) := function_scalar_float_divider(matrix_w_output(i, j), total);

        end loop;

      else

        for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

          matrix_w_output(i, j) := ZERO_DATA;

        end loop;

      end if;

    end loop;

    return matrix_w_output;

  end function function_model_addressing;

  ------------------------------------------------------------------------------
  -- TOP - INTERFACE
  ------------------------------------------------------------------------------

  -- Compute the model interface vector.

  function function_model_interface_vector (
    -- Dimension limits for interface vector.
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for matrix u input.
    matrix_u_input : matrix_buffer_t;

    -- Interface value for vector h input.
    vector_h_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector xi output.
    variable vector_xi_output : vector_buffer_t;

  begin

    -- xi(t;s) = U(s;l)·h(t;l)

    vector_xi_output := function_matrix_vector_product (
                                                        SIZE_A_I_IN => size_s_in,
                                                        SIZE_A_J_IN => size_l_in,
                                                        SIZE_B_IN   => size_l_in,

                                                        matrix_a_input => matrix_u_input,
                                                        vector_b_input => vector_h_input
                                                      );

    return vector_xi_output;

  end function function_model_interface_vector;

  -- Compute the model interface matrix.

  function function_model_interface_matrix (
    -- Dimension limits for interface matrix.
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for tensor u input.
    tensor_u_input : tensor_buffer_t;

    -- Interface value for vector h input.
    vector_h_input : vector_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix h internal.
    variable matrix_h_int : matrix_buffer_t;

    -- Local storage for matrix rho output.
    variable matrix_rho_output : matrix_buffer_t;

  begin

    -- rho(t;i;m) = U(i;m;l)·h(t;i;l)

    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        matrix_h_int(i, l) := vector_h_input(l);

      end loop;

    end loop;

    matrix_rho_output := function_tensor_matrix_product (
                                                         SIZE_A_I_IN => size_r_in,
                                                         SIZE_A_J_IN => size_m_in,
                                                         SIZE_A_K_IN => size_l_in,
                                                         SIZE_B_I_IN => size_r_in,
                                                         SIZE_B_J_IN => size_l_in,

                                                         tensor_a_input => tensor_u_input,
                                                         matrix_b_input => matrix_h_int
                                                       );

    return matrix_rho_output;

  end function function_model_interface_matrix;

  ------------------------------------------------------------------------------
  -- TOP - OUTPUT
  ------------------------------------------------------------------------------

  -- Compute the model output vector.

  function function_model_output_vector (
    -- Dimension limits for output vector.
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor p input.
    tensor_p_input : tensor_buffer_t;
    matrix_r_input : matrix_buffer_t;

    -- Interface values for matrix q input.
    matrix_q_input : matrix_buffer_t;
    vector_h_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector y output.
    variable vector_y_output : vector_buffer_t;

  begin

    -- y(t;y) = summation(P(i;y;k)·r(t;i;k)) + Q(y;l)·h(t;l)
    vector_y_output := function_matrix_vector_product(size_y_in, size_l_in, size_l_in, matrix_q_input, vector_h_input);

    for y in 0 to to_integer(unsigned(size_y_in)) - 1 loop

      for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

          vector_y_output(y) := function_scalar_float_adder('0', vector_y_output(y), function_scalar_float_multiplier(tensor_p_input(i, y, k), matrix_r_input(i, k)));

        end loop;

      end loop;

    end loop;

    return vector_y_output;

  end function function_model_output_vector;

  ------------------------------------------------------------------------------
  -- TOP
  ------------------------------------------------------------------------------

  -- Compute the model top.

  function function_model_top (
    -- Dimension limits for top.
    size_t_in : in std_logic_vector;
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    tensor_k_input : tensor_buffer_t;
    matrix_u_input : matrix_buffer_t;
    matrix_v_input : ntm_v_buffer_t;
    tensor_d_input : ntm_d_buffer_t;
    vector_b_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t;

    -- Interface values for tensor p input.
    tensor_p_input : tensor_buffer_t;
    matrix_q_input : matrix_buffer_t;
    use_lstm : boolean := false
  ) return vector_buffer_t is

    -- Indexed storage for xi buffer.

    type xi_buffer_t is array(MAX_S - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Indexed storage for rho buffer.

    type rho_buffer_t is array(CONTROL_SIZE - 1 downto 0, MAX_M - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Working values for matrix m internal.
    variable matrix_m_int     : matrix_buffer_t := (others => (others => ZERO_DATA));
    variable matrix_w_int     : matrix_buffer_t := (others => (others => ZERO_DATA));
    variable matrix_r_int     : matrix_buffer_t := (others => (others => ZERO_DATA));
    variable matrix_k_int     : matrix_buffer_t := (others => (others => ZERO_DATA));
    variable matrix_s_int     : matrix_buffer_t := (others => (others => ZERO_DATA));
    variable gate             : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable cell_state       : vector_buffer_t := (others => ZERO_DATA);
    variable vector_h_int     : vector_buffer_t := (others => ZERO_DATA);
    variable vector_a_int     : vector_buffer_t;
    variable vector_e_int     : vector_buffer_t;
    variable vector_next_int  : vector_buffer_t;
    variable vector_beta_int  : vector_buffer_t;
    variable vector_g_int     : vector_buffer_t;
    variable vector_gamma_int : vector_buffer_t;
    variable vector_xi_int    : xi_buffer_t;
    variable matrix_rho_int   : rho_buffer_t;
    variable size_s_in        : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    variable size_m_in        : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    variable total            : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    size_s_in := std_logic_vector(shift_left(unsigned(size_w_in), 1));
    size_m_in := std_logic_vector(unsigned(size_n_in) + unsigned(size_w_in) + 3);

    -- t = 0 initializes the state. Advance all heads before returning the final Y.
    for t in 1 to to_integer(unsigned(size_t_in)) - 1 loop

      -- V and D arrive as [L,S] and [R,L,M]. Project over the hidden dimension.
      for s in 0 to to_integer(unsigned(size_s_in)) - 1 loop

        total := ZERO_DATA;

        for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

          total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(matrix_v_input(l, s), vector_h_int(l)));

        end loop;

        vector_xi_int(s) := total;

      end loop;

      for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

        vector_a_int(k) := vector_xi_int(k);
        vector_e_int(k) := vector_xi_int(to_integer(unsigned(size_w_in)) + k);

      end loop;

      for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

        for m in 0 to to_integer(unsigned(size_m_in)) - 1 loop

          total := ZERO_DATA;

          for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

            total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(tensor_d_input(i, l, m), vector_h_int(l)));

          end loop;

          matrix_rho_int(i, m) := total;

        end loop;

        vector_gamma_int(i) := matrix_rho_int(i, 0);

        for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

          matrix_s_int(i, j) := matrix_rho_int(i, j + 1);

        end loop;

        vector_g_int(i)    := matrix_rho_int(i, to_integer(unsigned(size_n_in)) + 1);
        vector_beta_int(i) := matrix_rho_int(i, to_integer(unsigned(size_n_in)) + 2);

        for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

          matrix_k_int(i, k) := matrix_rho_int(i, to_integer(unsigned(size_n_in)) + 3 + k);

        end loop;

      end loop;

      -- Memory update and read heads
      matrix_m_int := function_model_erasing(size_r_in, size_n_in, size_w_in, matrix_m_int, vector_e_int, matrix_w_int);
      matrix_m_int := function_model_writing(size_r_in, size_n_in, size_w_in, matrix_m_int, vector_a_int, matrix_w_int);
      matrix_r_int := function_model_reading(size_r_in, size_n_in, size_w_in, matrix_w_int, matrix_m_int);

      -- The next weights are consumed on the following time step.
      if t + 1 < to_integer(unsigned(size_t_in)) then
        matrix_w_int := function_model_addressing(size_r_in, size_n_in, size_w_in, matrix_k_int, vector_beta_int, vector_g_int,
                                                  matrix_s_int, vector_gamma_int, matrix_m_int, matrix_w_int);
      end if;

      -- FNN or shared-gate LSTM. All rows use the same previous hidden vector.
      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        total := vector_b_input(l);

        for x in 0 to to_integer(unsigned(size_x_in)) - 1 loop

          total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(matrix_w_input(l, x), vector_x_input(x)));

        end loop;

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

            total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(tensor_k_input(i, l, k), matrix_r_int(i, k)));

          end loop;

          for m in 0 to to_integer(unsigned(size_m_in)) - 1 loop

            total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(tensor_d_input(i, l, m), matrix_rho_int(i, m)));

          end loop;

        end loop;

        for s in 0 to to_integer(unsigned(size_s_in)) - 1 loop

          total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(matrix_v_input(l, s), vector_xi_int(s)));

        end loop;

        for p in 0 to to_integer(unsigned(size_l_in)) - 1 loop

          total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(matrix_u_input(l, p), vector_h_int(p)));

        end loop;

        gate := function_scalar_logistic(total);

        if use_lstm then
          -- The RTL shares the input, forget and output gate parameters.
          cell_state(l)      := function_scalar_float_adder('0', function_scalar_float_multiplier(gate, cell_state(l)),
                                                            function_scalar_float_multiplier(gate, function_scalar_tanh(total)));
          vector_next_int(l) := function_scalar_float_multiplier(gate, function_scalar_tanh(cell_state(l)));
        else
          vector_next_int(l) := gate;
        end if;

      end loop;

      vector_h_int := vector_next_int;

    end loop;

    return function_model_output_vector(size_y_in, size_l_in, size_w_in, size_r_in, tensor_p_input, matrix_r_int, matrix_q_input, vector_h_int);

  end function function_model_top;

end package body model_ntm_core_vhdl_pkg;
