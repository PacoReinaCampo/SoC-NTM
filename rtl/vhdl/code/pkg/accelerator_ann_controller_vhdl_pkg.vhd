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

-- Share ann controller declarations across the design units.
package accelerator_ann_controller_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- COMPOMENTS
  ------------------------------------------------------------------------------

  component accelerator_masked_multi_head_attention is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the masked multi head attention.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the masked multi head attention.
      start : in    std_logic;
      ready : out   std_logic;

      k_in_h_enable : in    std_logic; -- for h in 0 to H-1
      k_in_d_enable : in    std_logic; -- for d in 0 to D-1
      k_in_k_enable : in    std_logic; -- for k in 0 to K-1

      q_in_h_enable : in    std_logic; -- for h in 0 to H-1
      q_in_d_enable : in    std_logic; -- for d in 0 to D-1
      q_in_k_enable : in    std_logic; -- for k in 0 to K-1

      v_in_h_enable : in    std_logic; -- for h in 0 to H-1
      v_in_d_enable : in    std_logic; -- for d in 0 to D-1
      v_in_k_enable : in    std_logic; -- for k in 0 to K-1

      m_in_m_enable : in    std_logic; -- for n in 0 to N-1
      m_in_n_enable : in    std_logic; -- for n in 0 to N-1

      w_oh_in_l_enable : in    std_logic; -- for l in 0 to L-1
      w_oh_in_d_enable : in    std_logic; -- for d in 0 to D-1

      x_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_in_d_enable : in    std_logic; -- for d in 0 to D-1

      y_out_n_enable : in    std_logic; -- for n in 0 to N-1
      y_out_d_enable : in    std_logic; -- for d in 0 to D-1

      -- DATA
      -- Dimension limits for the masked multi head attention.
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_v_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_h_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the K channel.
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the M channel.
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for w oh in.
      w_oh_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Y channel.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_masked_scaled_dot_product_attention is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the masked scaled dot product attention.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the masked scaled dot product attention.
      start : in    std_logic;
      ready : out   std_logic;

      k_in_h_enable : in    std_logic; -- for h in 0 to H-1
      k_in_d_enable : in    std_logic; -- for d in 0 to D-1
      k_in_k_enable : in    std_logic; -- for k in 0 to K-1

      q_in_h_enable : in    std_logic; -- for h in 0 to H-1
      q_in_d_enable : in    std_logic; -- for d in 0 to D-1
      q_in_k_enable : in    std_logic; -- for k in 0 to K-1

      v_in_h_enable : in    std_logic; -- for h in 0 to H-1
      v_in_d_enable : in    std_logic; -- for d in 0 to D-1
      v_in_k_enable : in    std_logic; -- for k in 0 to K-1

      m_in_m_enable : in    std_logic; -- for n in 0 to N-1
      m_in_n_enable : in    std_logic; -- for n in 0 to N-1

      x_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_in_d_enable : in    std_logic; -- for d in 0 to D-1

      u_out_n_enable : in    std_logic; -- for n in 0 to N-1
      u_out_d_enable : in    std_logic; -- for d in 0 to D-1

      -- DATA
      -- Dimension limits for the masked scaled dot product attention.
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_v_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the K channel.
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the M channel.
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the U channel.
      u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_multi_head_attention is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the multi head attention.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the multi head attention.
      start : in    std_logic;
      ready : out   std_logic;

      k_in_h_enable : in    std_logic; -- for h in 0 to H-1
      k_in_d_enable : in    std_logic; -- for d in 0 to D-1
      k_in_k_enable : in    std_logic; -- for k in 0 to K-1

      q_in_h_enable : in    std_logic; -- for h in 0 to H-1
      q_in_d_enable : in    std_logic; -- for d in 0 to D-1
      q_in_k_enable : in    std_logic; -- for k in 0 to K-1

      v_in_h_enable : in    std_logic; -- for h in 0 to H-1
      v_in_d_enable : in    std_logic; -- for d in 0 to D-1
      v_in_k_enable : in    std_logic; -- for k in 0 to K-1

      w_oh_in_l_enable : in    std_logic; -- for l in 0 to L-1
      w_oh_in_d_enable : in    std_logic; -- for d in 0 to D-1

      x_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_in_d_enable : in    std_logic; -- for d in 0 to D-1

      y_out_n_enable : in    std_logic; -- for n in 0 to N-1
      y_out_d_enable : in    std_logic; -- for d in 0 to D-1

      -- DATA
      -- Dimension limits for the multi head attention.
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_v_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_h_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the K channel.
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for w oh in.
      w_oh_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Y channel.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_scaled_dot_product_attention is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scaled dot product attention.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scaled dot product attention.
      start : in    std_logic;
      ready : out   std_logic;

      k_in_h_enable : in    std_logic; -- for h in 0 to H-1
      k_in_d_enable : in    std_logic; -- for d in 0 to D-1
      k_in_k_enable : in    std_logic; -- for k in 0 to K-1

      q_in_h_enable : in    std_logic; -- for h in 0 to H-1
      q_in_d_enable : in    std_logic; -- for d in 0 to D-1
      q_in_k_enable : in    std_logic; -- for k in 0 to K-1

      v_in_h_enable : in    std_logic; -- for h in 0 to H-1
      v_in_d_enable : in    std_logic; -- for d in 0 to D-1
      v_in_k_enable : in    std_logic; -- for k in 0 to K-1

      x_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_in_d_enable : in    std_logic; -- for d in 0 to D-1

      u_out_n_enable : in    std_logic; -- for n in 0 to N-1
      u_out_d_enable : in    std_logic; -- for d in 0 to D-1

      -- DATA
      -- Dimension limits for the scaled dot product attention.
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_v_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the K channel.
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the U channel.
      u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- INPUTS
  ------------------------------------------------------------------------------

  component accelerator_inputs_vector is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the inputs vector.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the inputs vector.
      start : in    std_logic;
      ready : out   std_logic;

      w_in_d_enable : in    std_logic; -- for d in 0 to D-1
      w_in_x_enable : in    std_logic; -- for x in 0 to X-1

      k_in_r_enable : in    std_logic; -- for r in 0 to R-1
      k_in_d_enable : in    std_logic; -- for d in 0 to D-1
      k_in_w_enable : in    std_logic; -- for w in 0 to W-1

      v_in_d_enable : in    std_logic; -- for d in 0 to D-1
      v_in_s_enable : in    std_logic; -- for s in 0 to S-1

      d_in_r_enable : in    std_logic; -- for r in 0 to R-1
      d_in_d_enable : in    std_logic; -- for d in 0 to D-1
      d_in_p_enable : in    std_logic; -- for p in 0 to P-1

      x_in_l_enable : in    std_logic; -- for l in 0 to L-1
      x_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_in_x_enable : in    std_logic; -- for x in 0 to X-1

      r_in_l_enable : in    std_logic; -- for l in 0 to L-1
      r_in_n_enable : in    std_logic; -- for n in 0 to N-1
      r_in_r_enable : in    std_logic; -- for r in 0 to R-1
      r_in_w_enable : in    std_logic; -- for w in 0 to W-1

      xi_in_l_enable : in    std_logic; -- for l in 0 to L-1
      xi_in_n_enable : in    std_logic; -- for n in 0 to N-1
      xi_in_s_enable : in    std_logic; -- for s in 0 to S-1

      rho_in_l_enable : in    std_logic; -- for l in 0 to L-1
      rho_in_n_enable : in    std_logic; -- for n in 0 to N-1
      rho_in_r_enable : in    std_logic; -- for r in 0 to R-1
      rho_in_p_enable : in    std_logic; -- for p in 0 to P-1

      x_out_l_enable : in    std_logic; -- for l in 0 to L-1
      x_out_n_enable : in    std_logic; -- for n in 0 to N-1
      x_out_d_enable : in    std_logic; -- for d in 0 to D-1

      -- DATA
      -- Dimension limits for the inputs vector.
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_q_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_v_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_p_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the W channel.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the X channel.
      x_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_keys_vector is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the keys vector.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the keys vector.
      start : in    std_logic;
      ready : out   std_logic;

      k_in_d_enable : in    std_logic; -- for d in 0 to D-1
      k_in_k_enable : in    std_logic; -- for k in 0 to K-1

      x_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_in_d_enable : in    std_logic; -- for d in 0 to D-1

      k_out_n_enable : in    std_logic; -- for n in 0 to N-1
      k_out_k_enable : in    std_logic; -- for k in 0 to K-1

      -- DATA
      -- Dimension limits for the keys vector.
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the K channel.
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the K channel.
      k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_queries_vector is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the queries vector.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the queries vector.
      start : in    std_logic;
      ready : out   std_logic;

      q_in_n_enable : in    std_logic; -- for n in 0 to N-1
      q_in_k_enable : in    std_logic; -- for k in 0 to K-1

      x_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_in_d_enable : in    std_logic; -- for d in 0 to D-1

      k_out_n_enable : in    std_logic; -- for n in 0 to N-1
      k_out_k_enable : in    std_logic; -- for k in 0 to K-1

      -- DATA
      -- Dimension limits for the queries vector.
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the Q channel.
      q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the K channel.
      k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_values_vector is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the values vector.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the values vector.
      start : in    std_logic;
      ready : out   std_logic;

      v_in_d_enable : in    std_logic; -- for d in 0 to D-1
      v_in_v_enable : in    std_logic; -- for v in 0 to V-1

      x_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_in_d_enable : in    std_logic; -- for d in 0 to D-1

      v_out_n_enable : in    std_logic; -- for n in 0 to N-1
      v_out_v_enable : in    std_logic; -- for v in 0 to V-1

      -- DATA
      -- Dimension limits for the values vector.
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_v_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the V channel.
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the V channel.
      v_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- FUNCTIONS
  ------------------------------------------------------------------------------

  component accelerator_layer_norm is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the layer norm.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the layer norm.
      start : in    std_logic;
      ready : out   std_logic;

      z_in_n_enable : in    std_logic; -- for n in 0 to N-1
      z_in_d_enable : in    std_logic; -- for d in 0 to D-1

      gamma_in_n_enable : in    std_logic; -- for n in 0 to N-1
      gamma_in_d_enable : in    std_logic; -- for d in 0 to D-1

      beta_in_n_enable : in    std_logic; -- for n in 0 to N-1
      beta_in_d_enable : in    std_logic; -- for d in 0 to D-1

      n_out_n_enable : in    std_logic; -- for n in 0 to N-1
      n_out_d_enable : in    std_logic; -- for d in 0 to D-1

      -- DATA
      -- Dimension limits for the layer norm.
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the Z channel.
      z_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      gamma_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      beta_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the N channel.
      n_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_positional_encoding is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the positional encoding.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the positional encoding.
      start : in    std_logic;
      ready : out   std_logic;

      x_in_l_enable : in    std_logic; -- for l in 0 to L-1
      x_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_in_d_enable : in    std_logic; -- for d in 0 to D-1

      pe_in_l_enable : in    std_logic; -- for l in 0 to L-1
      pe_in_n_enable : in    std_logic; -- for n in 0 to N-1
      pe_in_d_enable : in    std_logic; -- for d in 0 to D-1

      y_out_l_enable : in    std_logic; -- for l in 0 to L-1
      y_out_n_enable : in    std_logic; -- for n in 0 to N-1
      y_out_d_enable : in    std_logic; -- for d in 0 to D-1

      -- DATA
      -- Dimension limits for the positional encoding.
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      pe_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Y channel.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- CONTROLLER
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- FNN
  ------------------------------------------------------------------------------

  component accelerator_fnn is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the FNN.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the FNN.
      start : in    std_logic;
      ready : out   std_logic;

      w1_in_m_enable : in    std_logic; -- for m in 0 to M-1
      w1_in_d_enable : in    std_logic; -- for d in 0 to D-1

      b1_in_m_enable : in    std_logic; -- for m in 0 to M-1

      w2_in_d_enable : in    std_logic; -- for d in 0 to D-1
      w2_in_m_enable : in    std_logic; -- for m in 0 to M-1

      b2_in_d_enable : in    std_logic; -- for d in 0 to D-1

      x_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_in_d_enable : in    std_logic; -- for d in 0 to D-1

      y_out_d_enable : in    std_logic; -- for d in 0 to D-1

      -- DATA
      -- Dimension limits for the FNN.
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface values for w1 in.
      w1_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b1_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      w2_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b2_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      x_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Y channel.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- LSTM
  ------------------------------------------------------------------------------

  component accelerator_lstm is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the LSTM.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the LSTM.
      start : in    std_logic;
      ready : out   std_logic;

      w1_in_m_enable : in    std_logic; -- for m in 0 to M-1
      w1_in_d_enable : in    std_logic; -- for d in 0 to D-1

      b1_in_m_enable : in    std_logic; -- for m in 0 to M-1

      w2_in_d_enable : in    std_logic; -- for d in 0 to D-1
      w2_in_m_enable : in    std_logic; -- for m in 0 to M-1

      b2_in_d_enable : in    std_logic; -- for d in 0 to D-1

      x_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_in_d_enable : in    std_logic; -- for d in 0 to D-1

      y_out_d_enable : in    std_logic; -- for d in 0 to D-1

      -- DATA
      -- Dimension limits for the LSTM.
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface values for w1 in.
      w1_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b1_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      w2_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b2_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      x_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Y channel.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- TOP
  ------------------------------------------------------------------------------

  component accelerator_controller is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the controller.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the controller.
      start : in    std_logic;
      ready : out   std_logic;

      w_i_in_d_enable : in    std_logic; -- for d in 0 to D-1
      w_i_in_x_enable : in    std_logic; -- for x in 0 to X-1

      k_i_in_r_enable : in    std_logic; -- for r in 0 to R-1
      k_i_in_d_enable : in    std_logic; -- for d in 0 to D-1
      k_i_in_w_enable : in    std_logic; -- for w in 0 to W-1

      v_i_in_d_enable : in    std_logic; -- for d in 0 to D-1
      v_i_in_s_enable : in    std_logic; -- for s in 0 to S-1

      d_i_in_r_enable : in    std_logic; -- for r in 0 to R-1
      d_i_in_d_enable : in    std_logic; -- for d in 0 to D-1
      d_i_in_p_enable : in    std_logic; -- for p in 0 to P-1

      x_i_in_l_enable : in    std_logic; -- for l in 0 to L-1
      x_i_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_i_in_x_enable : in    std_logic; -- for x in 0 to X-1

      r_i_in_l_enable : in    std_logic; -- for l in 0 to L-1
      r_i_in_n_enable : in    std_logic; -- for n in 0 to N-1
      r_i_in_r_enable : in    std_logic; -- for r in 0 to R-1
      r_i_in_w_enable : in    std_logic; -- for w in 0 to W-1

      xi_i_in_l_enable : in    std_logic; -- for l in 0 to L-1
      xi_i_in_n_enable : in    std_logic; -- for n in 0 to N-1
      xi_i_in_s_enable : in    std_logic; -- for s in 0 to S-1

      rho_i_in_l_enable : in    std_logic; -- for l in 0 to L-1
      rho_i_in_n_enable : in    std_logic; -- for n in 0 to N-1
      rho_i_in_r_enable : in    std_logic; -- for r in 0 to R-1
      rho_i_in_p_enable : in    std_logic; -- for p in 0 to P-1

      w_o_in_d_enable : in    std_logic; -- for d in 0 to D-1
      w_o_in_x_enable : in    std_logic; -- for x in 0 to X-1

      k_o_in_r_enable : in    std_logic; -- for r in 0 to R-1
      k_o_in_d_enable : in    std_logic; -- for d in 0 to D-1
      k_o_in_w_enable : in    std_logic; -- for w in 0 to W-1

      v_o_in_d_enable : in    std_logic; -- for d in 0 to D-1
      v_o_in_s_enable : in    std_logic; -- for s in 0 to S-1

      d_o_in_r_enable : in    std_logic; -- for r in 0 to R-1
      d_o_in_d_enable : in    std_logic; -- for d in 0 to D-1
      d_o_in_p_enable : in    std_logic; -- for p in 0 to P-1

      x_o_in_l_enable : in    std_logic; -- for l in 0 to L-1
      x_o_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_o_in_x_enable : in    std_logic; -- for x in 0 to X-1

      r_o_in_l_enable : in    std_logic; -- for l in 0 to L-1
      r_o_in_n_enable : in    std_logic; -- for n in 0 to N-1
      r_o_in_r_enable : in    std_logic; -- for r in 0 to R-1
      r_o_in_w_enable : in    std_logic; -- for w in 0 to W-1

      xi_o_in_l_enable : in    std_logic; -- for l in 0 to L-1
      xi_o_in_n_enable : in    std_logic; -- for n in 0 to N-1
      xi_o_in_s_enable : in    std_logic; -- for s in 0 to S-1

      rho_o_in_l_enable : in    std_logic; -- for l in 0 to L-1
      rho_o_in_n_enable : in    std_logic; -- for n in 0 to N-1
      rho_o_in_r_enable : in    std_logic; -- for r in 0 to R-1
      rho_o_in_p_enable : in    std_logic; -- for p in 0 to P-1

      -- DATA
      -- Dimension limits for the controller.
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_v_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_h_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the K channel.
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for w oh in.
      w_oh_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface values for w1 in.
      w1_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b1_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface values for w2 in.
      w2_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b2_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      z_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Z channel.
      z_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_decoder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the decoder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the decoder.
      start : in    std_logic;
      ready : out   std_logic;

      k_in_h_enable : in    std_logic; -- for h in 0 to H-1
      k_in_d_enable : in    std_logic; -- for d in 0 to D-1
      k_in_k_enable : in    std_logic; -- for k in 0 to K-1

      q_in_h_enable : in    std_logic; -- for h in 0 to H-1
      q_in_d_enable : in    std_logic; -- for d in 0 to D-1
      q_in_k_enable : in    std_logic; -- for k in 0 to K-1

      v_in_h_enable : in    std_logic; -- for h in 0 to H-1
      v_in_d_enable : in    std_logic; -- for d in 0 to D-1
      v_in_k_enable : in    std_logic; -- for k in 0 to K-1

      w_oh_in_l_enable : in    std_logic; -- for l in 0 to L-1
      w_oh_in_d_enable : in    std_logic; -- for d in 0 to D-1

      w1_in_m_enable : in    std_logic; -- for m in 0 to M-1
      w1_in_d_enable : in    std_logic; -- for d in 0 to D-1

      b1_in_m_enable : in    std_logic; -- for m in 0 to M-1

      w2_in_d_enable : in    std_logic; -- for d in 0 to D-1
      w2_in_m_enable : in    std_logic; -- for m in 0 to M-1

      b2_in_d_enable : in    std_logic; -- for d in 0 to D-1

      x_in_l_enable : in    std_logic; -- for l in 0 to L-1
      x_in_n_enable : in    std_logic; -- for n in 0 to N-1
      x_in_d_enable : in    std_logic; -- for d in 0 to D-1

      z_in_l_enable : in    std_logic; -- for l in 0 to L-1
      z_in_n_enable : in    std_logic; -- for n in 0 to N-1
      z_in_d_enable : in    std_logic; -- for d in 0 to D-1

      z_out_l_enable : in    std_logic; -- for l in 0 to L-1
      z_out_n_enable : in    std_logic; -- for n in 0 to N-1
      z_out_d_enable : in    std_logic; -- for d in 0 to D-1

      -- DATA
      -- Dimension limits for the decoder.
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_v_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_h_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the K channel.
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for w oh in.
      w_oh_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface values for w1 in.
      w1_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b1_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface values for w2 in.
      w2_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b2_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      z_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Z channel.
      z_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_encoder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the encoder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the encoder.
      start : in    std_logic;
      ready : out   std_logic;

      k_in_h_enable : in    std_logic; -- for h in 0 to H-1
      k_in_d_enable : in    std_logic; -- for d in 0 to D-1
      k_in_k_enable : in    std_logic; -- for k in 0 to K-1

      q_in_h_enable : in    std_logic; -- for h in 0 to H-1
      q_in_d_enable : in    std_logic; -- for d in 0 to D-1
      q_in_k_enable : in    std_logic; -- for k in 0 to K-1

      v_in_h_enable : in    std_logic; -- for h in 0 to H-1
      v_in_d_enable : in    std_logic; -- for d in 0 to D-1
      v_in_k_enable : in    std_logic; -- for k in 0 to K-1

      w_oh_in_l_enable : in    std_logic; -- for l in 0 to L-1
      w_oh_in_d_enable : in    std_logic; -- for d in 0 to D-1

      w1_in_m_enable : in    std_logic; -- for m in 0 to M-1
      w1_in_d_enable : in    std_logic; -- for d in 0 to D-1

      b1_in_m_enable : in    std_logic; -- for m in 0 to M-1

      w2_in_d_enable : in    std_logic; -- for d in 0 to D-1
      w2_in_m_enable : in    std_logic; -- for m in 0 to M-1

      b2_in_d_enable : in    std_logic; -- for d in 0 to D-1

      pe_in_l_enable : in    std_logic; -- for l in 0 to L-1
      pe_in_n_enable : in    std_logic; -- for n in 0 to N-1
      pe_in_d_enable : in    std_logic; -- for d in 0 to D-1

      z_out_l_enable : in    std_logic; -- for l in 0 to L-1
      z_out_n_enable : in    std_logic; -- for n in 0 to N-1
      z_out_d_enable : in    std_logic; -- for d in 0 to D-1

      -- DATA
      -- Dimension limits for the encoder.
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_v_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_h_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_p_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the K channel.
      k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      q_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface value for w oh in.
      w_oh_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface values for w1 in.
      w1_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      b1_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface values for w2 in.
      w2_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      b2_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface values for w i in.
      w_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      k_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      v_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface values for x i in.
      x_i_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      r_i_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      xi_i_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      rho_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface values for w o in.
      w_o_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      k_o_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      v_o_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      d_o_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface values for x o in.
      x_o_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      r_o_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      xi_o_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      rho_o_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the PE channel.
      pe_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Output data for the Z channel.
      z_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

end package accelerator_ann_controller_vhdl_pkg;
