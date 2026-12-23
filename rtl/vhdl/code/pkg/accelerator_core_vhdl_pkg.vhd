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

-- Share core declarations across the design units.
package accelerator_core_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- READ HEADS
  ------------------------------------------------------------------------------

  component accelerator_reading is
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

  component accelerator_writing is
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

      -- Input data for the W channel.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the M channel.
      m_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_erasing is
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

      -- Input data for the W channel.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      e_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the M channel.
      m_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- MEMORY
  ------------------------------------------------------------------------------

  component accelerator_content_based_addressing is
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
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the K channel.
      k_in    : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      beta_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      m_in    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the C channel.
      c_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_addressing is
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

  component accelerator_top is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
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

  component accelerator_interface_vector is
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

      -- Key Vector
      u_in_s_enable : in    std_logic; -- for s in 0 to S-1
      u_in_l_enable : in    std_logic; -- for l in 0 to L-1

      u_out_s_enable : out   std_logic; -- for s in 0 to S-1
      u_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- Hidden State
      h_in_enable : in    std_logic; -- for l in 0 to L-1

      h_out_enable : out   std_logic; -- for l in 0 to L-1

      -- Interface
      xi_out_enable : out   std_logic; -- for s in 0 to S-1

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

  component accelerator_interface_matrix is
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

      h_out_i_enable : out   std_logic; -- for i in 0 to R-1
      h_out_l_enable : out   std_logic; -- for l in 0 to L-1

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

  component accelerator_output_vector is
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

end package accelerator_core_vhdl_pkg;
