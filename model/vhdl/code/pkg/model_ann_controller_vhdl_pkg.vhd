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
  use ieee.float_pkg.all;
  use work.model_arithmetic_vhdl_pkg.all;
  use work.model_math_vhdl_pkg.all;

-- Share ann controller declarations across the design units.
package model_ann_controller_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- COMPOMENTS
  ------------------------------------------------------------------------------

  component model_masked_multi_head_attention is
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

  component model_masked_scaled_dot_product_attention is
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

  component model_multi_head_attention is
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

  component model_scaled_dot_product_attention is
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

  component model_inputs_vector is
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

  component model_keys_vector is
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

  component model_queries_vector is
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

  component model_values_vector is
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

  component model_layer_norm is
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

  component model_positional_encoding is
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

  component model_controller is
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

  component model_decoder is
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

  component model_encoder is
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

  component model_trainer_vector_differentiation is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the trainer vector differentiation.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the trainer vector differentiation.
      start : in    std_logic;
      ready : out   std_logic;

      x_in_t_enable : in    std_logic; -- for t in 0 to T-1
      x_in_l_enable : in    std_logic; -- for l in 0 to L-1

      x_out_t_enable : out   std_logic; -- for t in 0 to T-1
      x_out_l_enable : out   std_logic; -- for l in 0 to L-1

      y_out_t_enable : out   std_logic; -- for l in 0 to T-1
      y_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the trainer vector differentiation.
      size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Length of the input sequence.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Y channel.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_trainer_matrix_differentiation is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the trainer matrix differentiation.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the trainer matrix differentiation.
      start : in    std_logic;
      ready : out   std_logic;

      x_in_t_enable : in    std_logic; -- for t in 0 to T-1
      x_in_i_enable : in    std_logic; -- for i in 0 to R-1
      x_in_l_enable : in    std_logic; -- for l in 0 to L-1

      x_out_t_enable : out   std_logic; -- for t in 0 to T-1
      x_out_i_enable : out   std_logic; -- for i in 0 to R-1
      x_out_l_enable : out   std_logic; -- for l in 0 to L-1

      y_out_t_enable : out   std_logic; -- for l in 0 to T-1
      y_out_i_enable : out   std_logic; -- for i in 0 to R-1
      y_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the trainer matrix differentiation.
      size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Length of the input sequence.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Y channel.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- COMPOMENTS
  ------------------------------------------------------------------------------

  -- Compute the model masked multi head attention.

  function function_model_masked_multi_head_attention (
    -- Dimension limits for masked multi head attention.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor k input.
    tensor_k_input : tensor_buffer_t;
    tensor_q_input : tensor_buffer_t;
    tensor_v_input : tensor_buffer_t;

    -- Interface value for matrix m input.
    matrix_m_input : matrix_buffer_t;

    -- Interface value for matrix w oh input.
    matrix_w_oh_input : matrix_buffer_t;

    -- Interface value for matrix x input.
    matrix_x_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model masked scaled dot product attention.

  function function_model_masked_scaled_dot_product_attention (
    -- Dimension limits for masked scaled dot product attention.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix k input.
    matrix_k_input : matrix_buffer_t;
    matrix_q_input : matrix_buffer_t;
    matrix_v_input : matrix_buffer_t;

    -- Interface value for matrix m input.
    matrix_m_input : matrix_buffer_t;

    -- Interface value for matrix x input.
    matrix_x_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model multi head attention.

  function function_model_multi_head_attention (
    -- Dimension limits for multi head attention.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor k input.
    tensor_k_input : tensor_buffer_t;
    tensor_q_input : tensor_buffer_t;
    tensor_v_input : tensor_buffer_t;

    -- Interface value for matrix w oh input.
    matrix_w_oh_input : matrix_buffer_t;

    -- Interface value for matrix x input.
    matrix_x_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model scaled dot product attention.

  function function_model_scaled_dot_product_attention (
    -- Dimension limits for scaled dot product attention.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor k input.
    tensor_k_input : tensor_buffer_t;
    tensor_q_input : tensor_buffer_t;
    tensor_v_input : tensor_buffer_t;

    -- Interface value for matrix x input.
    matrix_x_input : matrix_buffer_t
  ) return matrix_buffer_t;

  ------------------------------------------------------------------------------
  -- INPUTS
  ------------------------------------------------------------------------------

  -- Compute the model inputs vector.

  function function_model_inputs_vector (
    -- Dimension limits for inputs vector.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_p_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    tensor_k_input : tensor_buffer_t;
    matrix_v_input : matrix_buffer_t;
    tensor_d_input : tensor_buffer_t;

    -- Interface values for tensor x input.
    tensor_x_input   : tensor_buffer_t;
    array4_r_input   : array4_buffer_t;
    tensor_xi_input  : tensor_buffer_t;
    array4_rho_input : array4_buffer_t
  ) return tensor_buffer_t;

  -- Compute the model keys vector.

  function function_model_keys_vector (
    -- Dimension limits for keys vector.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix k input.
    matrix_k_input : matrix_buffer_t;
    matrix_x_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model queries vector.

  function function_model_queries_vector (
    -- Dimension limits for queries vector.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix x input.
    matrix_x_input : matrix_buffer_t;
    matrix_q_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model values vector.

  function function_model_values_vector (
    -- Dimension limits for values vector.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix x input.
    matrix_x_input : matrix_buffer_t;
    matrix_v_input : matrix_buffer_t
  ) return matrix_buffer_t;

  ------------------------------------------------------------------------------
  -- FUNCTIONS
  ------------------------------------------------------------------------------

  -- Compute the model layer norm.

  function function_model_layer_norm (
    -- Dimension limits for layer norm.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix z input.
    matrix_z_input     : matrix_buffer_t;
    matrix_gamma_input : matrix_buffer_t;
    matrix_beta_input  : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model positional encoding.

  function function_model_positional_encoding (
    -- Dimension limits for positional encoding.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor x input.
    tensor_x_input  : tensor_buffer_t;
    tensor_pe_input : tensor_buffer_t
  ) return tensor_buffer_t;

  ------------------------------------------------------------------------------
  -- FNN
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- CONVOLUTIONAL
  ------------------------------------------------------------------------------

  -- Compute the model FNN convolutional controller.

  function function_model_fnn_convolutional_controller (
    -- Dimension limits for FNN convolutional controller.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t
  ) return vector_buffer_t;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Compute the model FNN standard controller.

  function function_model_fnn_standard_controller (
    -- Dimension limits for FNN standard controller.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t
  ) return vector_buffer_t;

  ------------------------------------------------------------------------------
  -- LSTM
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- CONVOLUTIONAL
  ------------------------------------------------------------------------------

  -- Compute the model LSTM convolutional controller.

  function function_model_lstm_convolutional_controller (
    -- Dimension limits for LSTM convolutional controller.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t
  ) return vector_buffer_t;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Compute the model LSTM standard controller.

  function function_model_lstm_standard_controller (
    -- Dimension limits for LSTM standard controller.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t
  ) return vector_buffer_t;

  ------------------------------------------------------------------------------
  -- TOP
  ------------------------------------------------------------------------------

  -- Compute the model decoder.

  function function_model_decoder (
    -- Dimension limits for decoder.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor k input.
    tensor_k_input : tensor_buffer_t;
    tensor_q_input : tensor_buffer_t;
    tensor_v_input : tensor_buffer_t;

    -- Interface value for matrix w oh input.
    matrix_w_oh_input : matrix_buffer_t;

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface values for tensor x input.
    tensor_x_input : tensor_buffer_t;
    tensor_z_input : tensor_buffer_t
  ) return tensor_buffer_t;

  -- Compute the model encoder.

  function function_model_encoder (
    -- Dimension limits for encoder.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor k input.
    tensor_k_input : tensor_buffer_t;
    tensor_q_input : tensor_buffer_t;
    tensor_v_input : tensor_buffer_t;

    -- Interface value for matrix w oh input.
    matrix_w_oh_input : matrix_buffer_t;

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface value for tensor x input.
    tensor_x_input : tensor_buffer_t
  ) return tensor_buffer_t;

  -- Compute the model controller.

  function function_model_controller (
    -- Dimension limits for controller.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_p_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor k input.
    tensor_k_input : tensor_buffer_t;
    tensor_q_input : tensor_buffer_t;
    tensor_v_input : tensor_buffer_t;

    -- Interface value for matrix w oh input.
    matrix_w_oh_input : matrix_buffer_t;

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface values for matrix w i input.
    matrix_w_i_input : matrix_buffer_t;
    tensor_k_i_input : tensor_buffer_t;
    matrix_v_i_input : matrix_buffer_t;
    tensor_d_i_input : tensor_buffer_t;

    -- Interface values for tensor x i input.
    tensor_x_i_input   : tensor_buffer_t;
    array4_r_i_input   : array4_buffer_t;
    tensor_xi_i_input  : tensor_buffer_t;
    array4_rho_i_input : array4_buffer_t;

    -- Interface values for matrix w o input.
    matrix_w_o_input : matrix_buffer_t;
    tensor_k_o_input : tensor_buffer_t;
    matrix_v_o_input : matrix_buffer_t;
    tensor_d_o_input : tensor_buffer_t;

    -- Interface values for tensor x o input.
    tensor_x_o_input   : tensor_buffer_t;
    array4_r_o_input   : array4_buffer_t;
    tensor_xi_o_input  : tensor_buffer_t;
    array4_rho_o_input : array4_buffer_t;

    -- Interface value for tensor pe input.
    tensor_pe_input : tensor_buffer_t
  ) return tensor_buffer_t;

end package model_ann_controller_vhdl_pkg;

package body model_ann_controller_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- COMPOMENTS
  ------------------------------------------------------------------------------

  -- Compute the model masked multi head attention.

  function function_model_masked_multi_head_attention (
    -- Dimension limits for masked multi head attention.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor k input.
    tensor_k_input : tensor_buffer_t;
    tensor_q_input : tensor_buffer_t;
    tensor_v_input : tensor_buffer_t;

    -- Interface value for matrix m input.
    matrix_m_input : matrix_buffer_t;

    -- Interface value for matrix w oh input.
    matrix_w_oh_input : matrix_buffer_t;

    -- Interface value for matrix x input.
    matrix_x_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix y output.
    variable matrix_y_output : matrix_buffer_t;

  begin

    return matrix_y_output;

  end function function_model_masked_multi_head_attention;

  -- Compute the model masked scaled dot product attention.

  function function_model_masked_scaled_dot_product_attention (
    -- Dimension limits for masked scaled dot product attention.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix k input.
    matrix_k_input : matrix_buffer_t;
    matrix_q_input : matrix_buffer_t;
    matrix_v_input : matrix_buffer_t;

    -- Interface value for matrix m input.
    matrix_m_input : matrix_buffer_t;

    -- Interface value for matrix x input.
    matrix_x_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Working values for matrix k internal.
    variable matrix_k_int : matrix_buffer_t;
    variable matrix_q_int : matrix_buffer_t;
    variable matrix_v_int : matrix_buffer_t;

    -- Working values for matrix operation internal.
    variable matrix_operation_int : matrix_buffer_t;
    variable matrix_dimension_int : matrix_buffer_t;

    -- Local storage for matrix u output.
    variable matrix_u_output : matrix_buffer_t;

  begin

    matrix_k_int := function_model_keys_vector (
                                                size_n_in => size_n_in,
                                                size_d_in => size_d_in,
                                                size_k_in => size_k_in,

                                                matrix_k_input => matrix_k_input,
                                                matrix_x_input => matrix_x_input
                                              );

    matrix_q_int := function_model_keys_vector (
                                                size_n_in => size_n_in,
                                                size_d_in => size_d_in,
                                                size_k_in => size_k_in,

                                                matrix_k_input => matrix_q_input,
                                                matrix_x_input => matrix_x_input
                                              );

    matrix_operation_int := function_matrix_transpose (
                                                       SIZE_I_IN => size_n_in,
                                                       SIZE_J_IN => size_n_in,

                                                       matrix_input => matrix_k_int
                                                     );

    matrix_operation_int := function_matrix_product (
                                                     SIZE_A_I_IN => size_n_in,
                                                     SIZE_A_J_IN => size_n_in,
                                                     SIZE_B_I_IN => size_n_in,
                                                     SIZE_B_J_IN => size_n_in,

                                                     matrix_a_input => matrix_q_int,
                                                     matrix_b_input => matrix_operation_int
                                                   );

    matrix_operation_int := function_matrix_float_adder (
                                                         OPERATION => '0',

                                                         SIZE_I_IN => size_n_in,
                                                         SIZE_J_IN => size_n_in,

                                                         matrix_a_input => matrix_operation_int,
                                                         matrix_b_input => matrix_m_input
                                                       );

    for i in 0 to to_integer(unsigned(size_n_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        matrix_dimension_int(i, j) := to_slv(to_float(sqrt(to_real(to_float(size_d_in, float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    matrix_operation_int := function_matrix_float_divider (
                                                           SIZE_I_IN => size_n_in,
                                                           SIZE_J_IN => size_n_in,

                                                           matrix_a_input => matrix_operation_int,
                                                           matrix_b_input => matrix_dimension_int
                                                         );

    matrix_operation_int := function_matrix_softmax (
                                                     SIZE_I_IN => size_n_in,
                                                     SIZE_J_IN => size_n_in,

                                                     matrix_input => matrix_operation_int
                                                   );

    matrix_v_int := function_model_keys_vector (
                                                size_n_in => size_n_in,
                                                size_d_in => size_d_in,
                                                size_k_in => size_k_in,

                                                matrix_k_input => matrix_v_input,
                                                matrix_x_input => matrix_x_input
                                              );

    matrix_u_output := function_matrix_product (
                                                SIZE_A_I_IN => size_n_in,
                                                SIZE_A_J_IN => size_n_in,
                                                SIZE_B_I_IN => size_n_in,
                                                SIZE_B_J_IN => size_n_in,

                                                matrix_a_input => matrix_operation_int,
                                                matrix_b_input => matrix_v_int
                                              );

    return matrix_u_output;

  end function function_model_masked_scaled_dot_product_attention;

  -- Compute the model multi head attention.

  function function_model_multi_head_attention (
    -- Dimension limits for multi head attention.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor k input.
    tensor_k_input : tensor_buffer_t;
    tensor_q_input : tensor_buffer_t;
    tensor_v_input : tensor_buffer_t;

    -- Interface value for matrix w oh input.
    matrix_w_oh_input : matrix_buffer_t;

    -- Interface value for matrix x input.
    matrix_x_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix y output.
    variable matrix_y_output : matrix_buffer_t;

  begin

    return matrix_y_output;

  end function function_model_multi_head_attention;

  -- Compute the model scaled dot product attention.

  function function_model_scaled_dot_product_attention (
    -- Dimension limits for scaled dot product attention.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor k input.
    tensor_k_input : tensor_buffer_t;
    tensor_q_input : tensor_buffer_t;
    tensor_v_input : tensor_buffer_t;

    -- Interface value for matrix x input.
    matrix_x_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix u output.
    variable matrix_u_output : matrix_buffer_t;

  begin

    return matrix_u_output;

  end function function_model_scaled_dot_product_attention;

  ------------------------------------------------------------------------------
  -- INPUTS
  ------------------------------------------------------------------------------

  -- Compute the model inputs vector.

  function function_model_inputs_vector (
    -- Dimension limits for inputs vector.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_p_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    tensor_k_input : tensor_buffer_t;
    matrix_v_input : matrix_buffer_t;
    tensor_d_input : tensor_buffer_t;

    -- Interface values for tensor x input.
    tensor_x_input   : tensor_buffer_t;
    array4_r_input   : array4_buffer_t;
    tensor_xi_input  : tensor_buffer_t;
    array4_rho_input : array4_buffer_t
  ) return tensor_buffer_t is

    -- Working values for matrix x internal.
    variable matrix_x_int  : matrix_buffer_t;
    variable matrix_xi_int : matrix_buffer_t;

    -- Working values for tensor r internal.
    variable tensor_r_int   : tensor_buffer_t;
    variable tensor_rho_int : tensor_buffer_t;

    -- Local storage for tensor x output.
    variable tensor_x_output : tensor_buffer_t;

  begin

    -- X(l;n;d) = W(d;x)·x(l;n;x) + K(i;d;k)·r(l;n;i;k) + D(i;d;p)·rho(l;n;i;p) + V(d;s)·xi(l;n;s)

    for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for x in 0 to to_integer(unsigned(size_x_in)) - 1 loop

          matrix_x_int(n, x) := tensor_x_input(l, n, x);

        end loop;

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

            tensor_r_int(n, i, k) := array4_r_input(l, n, i, k);

          end loop;

          for p in 0 to to_integer(unsigned(size_p_in)) - 1 loop

            tensor_rho_int(n, i, p) := array4_rho_input(l, n, i, p);

          end loop;

        end loop;

        for s in 0 to to_integer(unsigned(size_s_in)) - 1 loop

          matrix_xi_int(n, s) := tensor_xi_input(l, n, s);

        end loop;

        -- W(d;x)·x(l;n;x)

        -- K(i;d;k)·r(l;n;i;k)
        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          end loop;

        end loop;

      -- D(i;d;p)·rho(l;n;i;p)

      -- V(d;s)·xi(l;n;s)

      end loop;

    end loop;

    return tensor_x_output;

  end function function_model_inputs_vector;

  -- Compute the model keys vector.

  function function_model_keys_vector (
    -- Dimension limits for keys vector.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix k input.
    matrix_k_input : matrix_buffer_t;
    matrix_x_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix k output.
    variable matrix_k_output : matrix_buffer_t;

  begin

    -- K(n;k) = X(n;d)·K(d;k)
    matrix_k_output := function_matrix_product (
                                                SIZE_A_I_IN => size_n_in,
                                                SIZE_A_J_IN => size_d_in,
                                                SIZE_B_I_IN => size_d_in,
                                                SIZE_B_J_IN => size_k_in,

                                                matrix_a_input => matrix_x_input,
                                                matrix_b_input => matrix_k_input
                                              );

    return matrix_k_output;

  end function function_model_keys_vector;

  -- Compute the model queries vector.

  function function_model_queries_vector (
    -- Dimension limits for queries vector.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix x input.
    matrix_x_input : matrix_buffer_t;
    matrix_q_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix q output.
    variable matrix_q_output : matrix_buffer_t;

  begin

    -- Q(n;k) = X(n;d)·Q(d;k)
    matrix_q_output := function_matrix_product (
                                                SIZE_A_I_IN => size_n_in,
                                                SIZE_A_J_IN => size_d_in,
                                                SIZE_B_I_IN => size_d_in,
                                                SIZE_B_J_IN => size_k_in,

                                                matrix_a_input => matrix_x_input,
                                                matrix_b_input => matrix_q_input
                                              );

    return matrix_q_output;

  end function function_model_queries_vector;

  -- Compute the model values vector.

  function function_model_values_vector (
    -- Dimension limits for values vector.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix x input.
    matrix_x_input : matrix_buffer_t;
    matrix_v_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix v output.
    variable matrix_v_output : matrix_buffer_t;

  begin

    -- V(n;v) = X(n;d)·V(d;v)
    matrix_v_output := function_matrix_product (
                                                SIZE_A_I_IN => size_n_in,
                                                SIZE_A_J_IN => size_d_in,
                                                SIZE_B_I_IN => size_d_in,
                                                SIZE_B_J_IN => size_v_in,

                                                matrix_a_input => matrix_x_input,
                                                matrix_b_input => matrix_v_input
                                              );

    return matrix_v_output;

  end function function_model_values_vector;

  ------------------------------------------------------------------------------
  -- FUNCTIONS
  ------------------------------------------------------------------------------

  -- Compute the model layer norm.

  function function_model_layer_norm (
    -- Dimension limits for layer norm.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix z input.
    matrix_z_input     : matrix_buffer_t;
    matrix_gamma_input : matrix_buffer_t;
    matrix_beta_input  : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Local storage for matrix n output.
    variable matrix_n_output : matrix_buffer_t;

  begin

    return matrix_n_output;

  end function function_model_layer_norm;

  -- Compute the model positional encoding.

  function function_model_positional_encoding (
    -- Dimension limits for positional encoding.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor x input.
    tensor_x_input  : tensor_buffer_t;
    tensor_pe_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Working values for scalar operation one internal.
    variable scalar_operation_one_int   : real;
    variable scalar_operation_two_int   : real;
    variable scalar_operation_three_int : real;

    -- Local storage for tensor y output.
    variable tensor_y_output : tensor_buffer_t;

  begin

    scalar_operation_three_int := to_real(to_float(size_d_in, float64'high, -float64'low));

    -- Data Outputs
    for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          scalar_operation_one_int := to_real(to_float(tensor_pe_input(l, n, d), float64'high, -float64'low));
          scalar_operation_two_int := to_real(to_float(tensor_x_input(l, n, d), float64'high, -float64'low));

          if (tensor_x_input(l, n, d)(0) = '0') then
            tensor_y_output(l, n, d) := to_slv(to_float(sin(scalar_operation_one_int / 10000.0 ** (2.0 * scalar_operation_two_int / scalar_operation_three_int)), float64'high, -float64'low));
          else
            tensor_y_output(l, n, d) := to_slv(to_float(cos(scalar_operation_one_int / 10000.0 ** (2.0 * scalar_operation_two_int / scalar_operation_three_int)), float64'high, -float64'low));
          end if;

        end loop;

      end loop;

    end loop;

    return tensor_y_output;

  end function function_model_positional_encoding;

  ------------------------------------------------------------------------------
  -- CONTROLLER
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- FNN
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- CONVOLUTIONAL
  ------------------------------------------------------------------------------

  -- Compute the model FNN convolutional controller.

  function function_model_fnn_convolutional_controller (
    -- Dimension limits for FNN convolutional controller.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector operation internal.
    variable vector_operation_int : vector_buffer_t;

    -- Local storage for vector y output.
    variable vector_y_output : vector_buffer_t;

  begin

    -- y(n;d) = W2(d;m)*(sigmoid(W1(m;d)*x(n;d) + b1(m))) + b2(d)

    -- W1(m;d)*x(n;d)
    vector_operation_int := function_matrix_vector_convolution (
                                                                SIZE_A_I_IN => size_m_in,
                                                                SIZE_A_J_IN => size_d_in,
                                                                SIZE_B_IN   => size_d_in,

                                                                matrix_a_input => matrix_w1_input,
                                                                vector_b_input => vector_x_input
                                                              );

    -- b1(m)
    vector_operation_int := function_vector_float_adder (
                                                         OPERATION => '0',

                                                         SIZE_IN => size_m_in,

                                                         vector_a_input => vector_operation_int,
                                                         vector_b_input => vector_b1_input
                                                       );

    -- sigmoid(.)
    vector_operation_int := function_vector_logistic (
                                                      SIZE_IN => size_m_in,

                                                      vector_input => vector_operation_int
                                                    );

    -- W2(d;m)*sigmoid(.)
    vector_operation_int := function_matrix_vector_convolution (
                                                                SIZE_A_I_IN => size_d_in,
                                                                SIZE_A_J_IN => size_m_in,
                                                                SIZE_B_IN   => size_m_in,

                                                                matrix_a_input => matrix_w2_input,
                                                                vector_b_input => vector_operation_int
                                                              );

    -- b2(d)
    vector_y_output := function_vector_float_adder (
                                                    OPERATION => '0',

                                                    SIZE_IN => size_d_in,

                                                    vector_a_input => vector_operation_int,
                                                    vector_b_input => vector_b2_input
                                                  );

    return vector_y_output;

  end function function_model_fnn_convolutional_controller;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Compute the model FNN standard controller.

  function function_model_fnn_standard_controller (
    -- Dimension limits for FNN standard controller.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector operation internal.
    variable vector_operation_int : vector_buffer_t;

    -- Local storage for vector y output.
    variable vector_y_output : vector_buffer_t;

  begin

    -- y(n;d) = W2(d;m)·(sigmoid(W1(m;d)·x(n;d) + b1(m))) + b2(d)

    -- W1(m;d)·x(n;d)
    vector_operation_int := function_matrix_vector_product (
                                                            SIZE_A_I_IN => size_m_in,
                                                            SIZE_A_J_IN => size_d_in,
                                                            SIZE_B_IN   => size_d_in,

                                                            matrix_a_input => matrix_w1_input,
                                                            vector_b_input => vector_x_input
                                                          );

    -- b1(m)
    vector_operation_int := function_vector_float_adder (
                                                         OPERATION => '0',

                                                         SIZE_IN => size_m_in,

                                                         vector_a_input => vector_operation_int,
                                                         vector_b_input => vector_b1_input
                                                       );

    -- sigmoid(.)
    vector_operation_int := function_vector_logistic (
                                                      SIZE_IN => size_m_in,

                                                      vector_input => vector_operation_int
                                                    );

    -- W2(d;m)·sigmoid(.)
    vector_operation_int := function_matrix_vector_product (
                                                            SIZE_A_I_IN => size_d_in,
                                                            SIZE_A_J_IN => size_m_in,
                                                            SIZE_B_IN   => size_m_in,

                                                            matrix_a_input => matrix_w2_input,
                                                            vector_b_input => vector_operation_int
                                                          );

    -- b2(d)
    vector_y_output := function_vector_float_adder (
                                                    OPERATION => '0',

                                                    SIZE_IN => size_d_in,

                                                    vector_a_input => vector_operation_int,
                                                    vector_b_input => vector_b2_input
                                                  );

    return vector_y_output;

  end function function_model_fnn_standard_controller;

  ------------------------------------------------------------------------------
  -- LSTM
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- CONVOLUTIONAL
  ------------------------------------------------------------------------------

  -- Compute the model LSTM convolutional controller.

  function function_model_lstm_convolutional_controller (
    -- Dimension limits for LSTM convolutional controller.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector operation internal.
    variable vector_operation_int : vector_buffer_t;

    -- Local storage for vector y output.
    variable vector_y_output : vector_buffer_t;

  begin

    -- y(n;d) = W2(d;m)*(sigmoid(W1(m;d)*x(n;d) + b1(m))) + b2(d)

    -- W1(m;d)*x(n;d)
    vector_operation_int := function_matrix_vector_convolution (
                                                                SIZE_A_I_IN => size_m_in,
                                                                SIZE_A_J_IN => size_d_in,
                                                                SIZE_B_IN   => size_d_in,

                                                                matrix_a_input => matrix_w1_input,
                                                                vector_b_input => vector_x_input
                                                              );

    -- b1(m)
    vector_operation_int := function_vector_float_adder (
                                                         OPERATION => '0',

                                                         SIZE_IN => size_m_in,

                                                         vector_a_input => vector_operation_int,
                                                         vector_b_input => vector_b1_input
                                                       );

    -- sigmoid(.)
    vector_operation_int := function_vector_logistic (
                                                      SIZE_IN => size_m_in,

                                                      vector_input => vector_operation_int
                                                    );

    -- W2(d;m)*sigmoid(.)
    vector_operation_int := function_matrix_vector_convolution (
                                                                SIZE_A_I_IN => size_d_in,
                                                                SIZE_A_J_IN => size_m_in,
                                                                SIZE_B_IN   => size_m_in,

                                                                matrix_a_input => matrix_w2_input,
                                                                vector_b_input => vector_operation_int
                                                              );

    -- b2(d)
    vector_y_output := function_vector_float_adder (
                                                    OPERATION => '0',

                                                    SIZE_IN => size_d_in,

                                                    vector_a_input => vector_operation_int,
                                                    vector_b_input => vector_b2_input
                                                  );

    return vector_y_output;

  end function function_model_lstm_convolutional_controller;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Compute the model LSTM standard controller.

  function function_model_lstm_standard_controller (
    -- Dimension limits for LSTM standard controller.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector operation internal.
    variable vector_operation_int : vector_buffer_t;

    -- Local storage for vector y output.
    variable vector_y_output : vector_buffer_t;

  begin

    -- y(n;d) = W2(d;m)·(sigmoid(W1(m;d)·x(n;d) + b1(m))) + b2(d)

    -- W1(m;d)·x(n;d)
    vector_operation_int := function_matrix_vector_product (
                                                            SIZE_A_I_IN => size_m_in,
                                                            SIZE_A_J_IN => size_d_in,
                                                            SIZE_B_IN   => size_d_in,

                                                            matrix_a_input => matrix_w1_input,
                                                            vector_b_input => vector_x_input
                                                          );

    -- b1(m)
    vector_operation_int := function_vector_float_adder (
                                                         OPERATION => '0',

                                                         SIZE_IN => size_m_in,

                                                         vector_a_input => vector_operation_int,
                                                         vector_b_input => vector_b1_input
                                                       );

    -- sigmoid(.)
    vector_operation_int := function_vector_logistic (
                                                      SIZE_IN => size_m_in,

                                                      vector_input => vector_operation_int
                                                    );

    -- W2(d;m)·sigmoid(.)
    vector_operation_int := function_matrix_vector_product (
                                                            SIZE_A_I_IN => size_d_in,
                                                            SIZE_A_J_IN => size_m_in,
                                                            SIZE_B_IN   => size_m_in,

                                                            matrix_a_input => matrix_w2_input,
                                                            vector_b_input => vector_operation_int
                                                          );

    -- b2(d)
    vector_y_output := function_vector_float_adder (
                                                    OPERATION => '0',

                                                    SIZE_IN => size_d_in,

                                                    vector_a_input => vector_operation_int,
                                                    vector_b_input => vector_b2_input
                                                  );

    return vector_y_output;

  end function function_model_lstm_standard_controller;

  ------------------------------------------------------------------------------
  -- TOP
  ------------------------------------------------------------------------------

  -- Compute the model decoder.

  function function_model_decoder (
    -- Dimension limits for decoder.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor k input.
    tensor_k_input : tensor_buffer_t;
    tensor_q_input : tensor_buffer_t;
    tensor_v_input : tensor_buffer_t;

    -- Interface value for matrix w oh input.
    matrix_w_oh_input : matrix_buffer_t;

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface values for tensor x input.
    tensor_x_input : tensor_buffer_t;
    tensor_z_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Working values for matrix gamma input.
    variable matrix_gamma_input : matrix_buffer_t;
    variable matrix_beta_input  : matrix_buffer_t;

    -- Local storage for matrix m input.
    variable matrix_m_input : matrix_buffer_t;

    -- Working values for vector x internal.
    variable vector_x_int : vector_buffer_t;
    variable vector_y_int : vector_buffer_t;

    -- Working values for matrix x internal.
    variable matrix_x_int : matrix_buffer_t;
    variable matrix_y_int : matrix_buffer_t;
    variable matrix_z_int : matrix_buffer_t;

    -- Local storage for tensor z output.
    variable tensor_z_output : tensor_buffer_t;

  begin

    for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          matrix_x_int(n, d) := tensor_x_input(l, n, d);

        end loop;

      end loop;

      matrix_y_int := function_model_masked_multi_head_attention (
                                                                  size_n_in => size_n_in,
                                                                  size_d_in => size_d_in,
                                                                  size_k_in => size_k_in,
                                                                  size_v_in => size_v_in,
                                                                  size_h_in => size_h_in,

                                                                  tensor_k_input => tensor_k_input,
                                                                  tensor_q_input => tensor_q_input,
                                                                  tensor_v_input => tensor_v_input,

                                                                  matrix_m_input => matrix_m_input,

                                                                  matrix_w_oh_input => matrix_w_oh_input,

                                                                  matrix_x_input => matrix_x_int
                                                                );

      matrix_z_int := function_matrix_float_adder (
                                                   OPERATION => '0',

                                                   SIZE_I_IN => size_n_in,
                                                   SIZE_J_IN => size_d_in,

                                                   matrix_a_input => matrix_x_int,
                                                   matrix_b_input => matrix_y_int
                                                 );

      matrix_x_int := function_model_layer_norm (
                                                 size_n_in => size_n_in,
                                                 size_d_in => size_d_in,

                                                 matrix_z_input     => matrix_z_int,
                                                 matrix_gamma_input => matrix_gamma_input,
                                                 matrix_beta_input  => matrix_beta_input
                                               );

      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          matrix_z_int(n, d) := tensor_z_input(l, n, d);

        end loop;

      end loop;

      matrix_y_int := function_model_multi_head_attention (
                                                           size_n_in => size_n_in,
                                                           size_d_in => size_d_in,
                                                           size_k_in => size_k_in,
                                                           size_v_in => size_v_in,
                                                           size_h_in => size_h_in,

                                                           tensor_k_input => tensor_k_input,
                                                           tensor_q_input => tensor_q_input,
                                                           tensor_v_input => tensor_v_input,

                                                           matrix_w_oh_input => matrix_w_oh_input,

                                                           matrix_x_input => matrix_x_int
                                                         );

      matrix_z_int := function_matrix_float_adder (
                                                   OPERATION => '0',

                                                   SIZE_I_IN => size_n_in,
                                                   SIZE_J_IN => size_d_in,

                                                   matrix_a_input => matrix_x_int,
                                                   matrix_b_input => matrix_y_int
                                                 );

      matrix_x_int := function_model_layer_norm (
                                                 size_n_in => size_n_in,
                                                 size_d_in => size_d_in,

                                                 matrix_z_input     => matrix_z_int,
                                                 matrix_gamma_input => matrix_gamma_input,
                                                 matrix_beta_input  => matrix_beta_input
                                               );

      vector_y_int := function_model_fnn_standard_controller (
                                                              size_n_in => size_n_in,
                                                              size_d_in => size_d_in,
                                                              size_m_in => size_m_in,

                                                              matrix_w1_input => matrix_w1_input,
                                                              vector_b1_input => vector_b1_input,

                                                              matrix_w2_input => matrix_w2_input,
                                                              vector_b2_input => vector_b2_input,

                                                              vector_x_input => vector_x_int
                                                            );

      matrix_z_int := function_matrix_float_adder (
                                                   OPERATION => '0',

                                                   SIZE_I_IN => size_n_in,
                                                   SIZE_J_IN => size_d_in,

                                                   matrix_a_input => matrix_x_int,
                                                   matrix_b_input => matrix_y_int
                                                 );

      matrix_x_int := function_model_layer_norm (
                                                 size_n_in => size_n_in,
                                                 size_d_in => size_d_in,

                                                 matrix_z_input     => matrix_z_int,
                                                 matrix_gamma_input => matrix_gamma_input,
                                                 matrix_beta_input  => matrix_beta_input
                                               );

    end loop;

    return tensor_z_output;

  end function function_model_decoder;

  -- Compute the model encoder.

  function function_model_encoder (
    -- Dimension limits for encoder.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor k input.
    tensor_k_input : tensor_buffer_t;
    tensor_q_input : tensor_buffer_t;
    tensor_v_input : tensor_buffer_t;

    -- Interface value for matrix w oh input.
    matrix_w_oh_input : matrix_buffer_t;

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface value for tensor x input.
    tensor_x_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Working values for matrix gamma input.
    variable matrix_gamma_input : matrix_buffer_t;
    variable matrix_beta_input  : matrix_buffer_t;

    -- Working values for vector x internal.
    variable vector_x_int : vector_buffer_t;
    variable vector_y_int : vector_buffer_t;

    -- Working values for matrix x internal.
    variable matrix_x_int : matrix_buffer_t;
    variable matrix_y_int : matrix_buffer_t;
    variable matrix_z_int : matrix_buffer_t;

    -- Local storage for tensor z output.
    variable tensor_z_output : tensor_buffer_t;

  begin

    for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          matrix_z_int(n, d) := tensor_x_input(l, n, d);

        end loop;

      end loop;

      matrix_y_int := function_model_multi_head_attention (
                                                           size_n_in => size_n_in,
                                                           size_d_in => size_d_in,
                                                           size_k_in => size_k_in,
                                                           size_v_in => size_v_in,
                                                           size_h_in => size_h_in,

                                                           tensor_k_input => tensor_k_input,
                                                           tensor_q_input => tensor_q_input,
                                                           tensor_v_input => tensor_v_input,

                                                           matrix_w_oh_input => matrix_w_oh_input,

                                                           matrix_x_input => matrix_x_int
                                                         );

      matrix_z_int := function_matrix_float_adder (
                                                   OPERATION => '0',

                                                   SIZE_I_IN => size_n_in,
                                                   SIZE_J_IN => size_d_in,

                                                   matrix_a_input => matrix_x_int,
                                                   matrix_b_input => matrix_y_int
                                                 );

      matrix_x_int := function_model_layer_norm (
                                                 size_n_in => size_n_in,
                                                 size_d_in => size_d_in,

                                                 matrix_z_input     => matrix_z_int,
                                                 matrix_gamma_input => matrix_gamma_input,
                                                 matrix_beta_input  => matrix_beta_input
                                               );

      vector_y_int := function_model_fnn_standard_controller (
                                                              size_n_in => size_n_in,
                                                              size_d_in => size_d_in,
                                                              size_m_in => size_m_in,

                                                              matrix_w1_input => matrix_w1_input,
                                                              vector_b1_input => vector_b1_input,

                                                              matrix_w2_input => matrix_w2_input,
                                                              vector_b2_input => vector_b2_input,

                                                              vector_x_input => vector_x_int
                                                            );

      matrix_z_int := function_matrix_float_adder (
                                                   OPERATION => '0',

                                                   SIZE_I_IN => size_n_in,
                                                   SIZE_J_IN => size_d_in,

                                                   matrix_a_input => matrix_x_int,
                                                   matrix_b_input => matrix_y_int
                                                 );

      matrix_x_int := function_model_layer_norm (
                                                 size_n_in => size_n_in,
                                                 size_d_in => size_d_in,

                                                 matrix_z_input     => matrix_z_int,
                                                 matrix_gamma_input => matrix_gamma_input,
                                                 matrix_beta_input  => matrix_beta_input
                                               );

    end loop;

    return tensor_z_output;

  end function function_model_encoder;

  -- Compute the model controller.

  function function_model_controller (
    -- Dimension limits for controller.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_p_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for tensor k input.
    tensor_k_input : tensor_buffer_t;
    tensor_q_input : tensor_buffer_t;
    tensor_v_input : tensor_buffer_t;

    -- Interface value for matrix w oh input.
    matrix_w_oh_input : matrix_buffer_t;

    -- Interface values for matrix w1 input.
    matrix_w1_input : matrix_buffer_t;
    vector_b1_input : vector_buffer_t;

    -- Interface values for matrix w2 input.
    matrix_w2_input : matrix_buffer_t;
    vector_b2_input : vector_buffer_t;

    -- Interface values for matrix w i input.
    matrix_w_i_input : matrix_buffer_t;
    tensor_k_i_input : tensor_buffer_t;
    matrix_v_i_input : matrix_buffer_t;
    tensor_d_i_input : tensor_buffer_t;

    -- Interface values for tensor x i input.
    tensor_x_i_input   : tensor_buffer_t;
    array4_r_i_input   : array4_buffer_t;
    tensor_xi_i_input  : tensor_buffer_t;
    array4_rho_i_input : array4_buffer_t;

    -- Interface values for matrix w o input.
    matrix_w_o_input : matrix_buffer_t;
    tensor_k_o_input : tensor_buffer_t;
    matrix_v_o_input : matrix_buffer_t;
    tensor_d_o_input : tensor_buffer_t;

    -- Interface values for tensor x o input.
    tensor_x_o_input   : tensor_buffer_t;
    array4_r_o_input   : array4_buffer_t;
    tensor_xi_o_input  : tensor_buffer_t;
    array4_rho_o_input : array4_buffer_t;

    -- Interface value for tensor pe input.
    tensor_pe_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Working values for tensor x input internal.
    variable tensor_x_in_int  : tensor_buffer_t;
    variable tensor_x_out_int : tensor_buffer_t;

    -- Working values for tensor x internal.
    variable tensor_x_int : tensor_buffer_t;
    variable tensor_y_int : tensor_buffer_t;
    variable tensor_z_int : tensor_buffer_t;

    -- Local storage for tensor z output.
    variable tensor_z_output : tensor_buffer_t;

  begin

    -- Input Embedding
    tensor_x_in_int := function_model_inputs_vector (
                                                     size_l_in => size_l_in,
                                                     size_n_in => size_n_in,
                                                     size_d_in => size_d_in,
                                                     size_k_in => size_k_in,
                                                     size_v_in => size_v_in,
                                                     size_x_in => size_x_in,
                                                     size_w_in => size_w_in,
                                                     size_r_in => size_r_in,
                                                     size_p_in => size_p_in,
                                                     size_s_in => size_s_in,

                                                     matrix_w_input => matrix_w_i_input,
                                                     tensor_k_input => tensor_k_i_input,
                                                     matrix_v_input => matrix_v_i_input,
                                                     tensor_d_input => tensor_d_i_input,

                                                     tensor_x_input   => tensor_x_i_input,
                                                     array4_r_input   => array4_r_i_input,
                                                     tensor_xi_input  => tensor_xi_i_input,
                                                     array4_rho_input => array4_rho_i_input
                                                   );

    tensor_x_in_int := function_model_positional_encoding (
                                                           size_l_in => size_l_in,
                                                           size_n_in => size_n_in,
                                                           size_d_in => size_d_in,

                                                           tensor_x_input  => tensor_x_in_int,
                                                           tensor_pe_input => tensor_pe_input
                                                         );

    tensor_x_in_int := function_tensor_float_adder (
                                                    OPERATION => '0',

                                                    SIZE_I_IN => size_l_in,
                                                    SIZE_J_IN => size_n_in,
                                                    size_k_in => size_d_in,

                                                    tensor_a_input => tensor_x_in_int,
                                                    tensor_b_input => tensor_y_int
                                                  );

    -- Output Embedding
    tensor_x_out_int := function_model_inputs_vector (
                                                      size_l_in => size_l_in,
                                                      size_n_in => size_n_in,
                                                      size_d_in => size_d_in,
                                                      size_k_in => size_k_in,
                                                      size_v_in => size_v_in,
                                                      size_x_in => size_x_in,
                                                      size_w_in => size_w_in,
                                                      size_r_in => size_r_in,
                                                      size_p_in => size_p_in,
                                                      size_s_in => size_s_in,

                                                      matrix_w_input => matrix_w_o_input,
                                                      tensor_k_input => tensor_k_o_input,
                                                      matrix_v_input => matrix_v_o_input,
                                                      tensor_d_input => tensor_d_o_input,

                                                      tensor_x_input   => tensor_x_o_input,
                                                      array4_r_input   => array4_r_o_input,
                                                      tensor_xi_input  => tensor_xi_o_input,
                                                      array4_rho_input => array4_rho_o_input
                                                    );

    tensor_x_out_int := function_model_positional_encoding (
                                                            size_l_in => size_l_in,
                                                            size_n_in => size_n_in,
                                                            size_d_in => size_d_in,

                                                            tensor_x_input  => tensor_x_out_int,
                                                            tensor_pe_input => tensor_pe_input
                                                          );

    tensor_x_out_int := function_tensor_float_adder (
                                                     OPERATION => '0',

                                                     SIZE_I_IN => size_l_in,
                                                     SIZE_J_IN => size_n_in,
                                                     size_k_in => size_d_in,

                                                     tensor_a_input => tensor_x_out_int,
                                                     tensor_b_input => tensor_y_int
                                                   );

    -- Encoder
    tensor_z_output := function_model_encoder (
                                               size_l_in => size_l_in,
                                               size_n_in => size_n_in,
                                               size_d_in => size_d_in,
                                               size_m_in => size_m_in,
                                               size_k_in => size_k_in,
                                               size_v_in => size_v_in,
                                               size_h_in => size_h_in,

                                               tensor_k_input => tensor_k_input,
                                               tensor_q_input => tensor_q_input,
                                               tensor_v_input => tensor_v_input,

                                               matrix_w_oh_input => matrix_w_oh_input,

                                               matrix_w1_input => matrix_w1_input,
                                               vector_b1_input => vector_b1_input,

                                               matrix_w2_input => matrix_w2_input,
                                               vector_b2_input => vector_b2_input,

                                               tensor_x_input => tensor_x_int);

    -- Decoder
    tensor_z_output := function_model_decoder (
                                               size_l_in => size_l_in,
                                               size_n_in => size_n_in,
                                               size_d_in => size_d_in,
                                               size_m_in => size_m_in,
                                               size_k_in => size_k_in,
                                               size_v_in => size_v_in,
                                               size_h_in => size_h_in,

                                               tensor_k_input => tensor_k_input,
                                               tensor_q_input => tensor_q_input,
                                               tensor_v_input => tensor_v_input,

                                               matrix_w_oh_input => matrix_w_oh_input,

                                               matrix_w1_input => matrix_w1_input,
                                               vector_b1_input => vector_b1_input,

                                               matrix_w2_input => matrix_w2_input,
                                               vector_b2_input => vector_b2_input,

                                               tensor_x_input => tensor_x_out_int,
                                               tensor_z_input => tensor_z_int);

    return tensor_z_output;

  end function function_model_controller;

end package body model_ann_controller_vhdl_pkg;
