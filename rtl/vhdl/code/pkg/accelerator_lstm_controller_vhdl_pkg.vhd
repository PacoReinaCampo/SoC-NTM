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

-- Share lstm controller declarations across the design units.
package accelerator_lstm_controller_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component accelerator_activation_gate_vector is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the activation gate vector.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the activation gate vector.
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

      d_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      d_in_l_enable : in    std_logic; -- for l in 0 to L-1
      d_in_m_enable : in    std_logic; -- for m in 0 to M-1

      d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      d_out_l_enable : out   std_logic; -- for l in 0 to L-1
      d_out_m_enable : out   std_logic; -- for m in 0 to M-1

      u_in_l_enable : in    std_logic; -- for l in 0 to L-1
      u_in_p_enable : in    std_logic; -- for p in 0 to L-1

      u_out_l_enable : out   std_logic; -- for l in 0 to L-1
      u_out_p_enable : out   std_logic; -- for p in 0 to L-1

      v_in_l_enable : in    std_logic; -- for l in 0 to L-1
      v_in_s_enable : in    std_logic; -- for s in 0 to S-1

      v_out_l_enable : out   std_logic; -- for l in 0 to L-1
      v_out_s_enable : out   std_logic; -- for s in 0 to S-1

      b_in_enable : in    std_logic; -- for l in 0 to L-1

      b_out_enable : out   std_logic; -- for l in 0 to L-1

      x_in_enable : in    std_logic; -- for x in 0 to X-1

      x_out_enable : out   std_logic; -- for x in 0 to X-1

      r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      r_in_k_enable : in    std_logic; -- for k in 0 to W-1

      r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      xi_in_enable : in    std_logic; -- for s in 0 to S-1

      xi_out_enable : out   std_logic; -- for s in 0 to S-1

      h_in_enable : in    std_logic; -- for l in 0 to L-1

      h_out_enable : out   std_logic; -- for l in 0 to L-1

      a_out_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the activation gate vector.
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the W channel.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the A channel.
      a_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_activation_trainer is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the activation trainer.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the activation trainer.
      start : in    std_logic;
      ready : out   std_logic;

      x_in_t_enable : in    std_logic; -- for t in 0 to X-1
      x_in_x_enable : in    std_logic; -- for x in 0 to X-1

      x_out_t_enable : out   std_logic; -- for t in 0 to X-1
      x_out_x_enable : out   std_logic; -- for x in 0 to X-1

      r_in_t_enable : in    std_logic; -- for t in 0 to T-1
      r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      r_in_k_enable : in    std_logic; -- for k in 0 to W-1

      r_out_t_enable : out   std_logic; -- for t in 0 to T-1
      r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      rho_in_t_enable : in    std_logic; -- for t in 0 to T-1
      rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

      rho_out_t_enable : out   std_logic; -- for t in 0 to T-1
      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      xi_in_t_enable : in    std_logic; -- for t in 0 to T-1
      xi_in_s_enable : in    std_logic; -- for s in 0 to S-1

      xi_out_t_enable : out   std_logic; -- for t in 0 to T-1
      xi_out_s_enable : out   std_logic; -- for s in 0 to S-1

      h_in_t_enable : in    std_logic; -- for t in 0 to T-1
      h_in_l_enable : in    std_logic; -- for l in 0 to L-1

      h_out_t_enable : out   std_logic; -- for t in 0 to T-1
      h_out_l_enable : out   std_logic; -- for l in 0 to L-1

      a_in_t_enable : in    std_logic; -- for t in 0 to T-1
      a_in_l_enable : in    std_logic; -- for l in 0 to L-1

      a_out_t_enable : out   std_logic; -- for t in 0 to T-1
      a_out_l_enable : out   std_logic; -- for l in 0 to L-1

      i_in_t_enable : in    std_logic; -- for t in 0 to T-1
      i_in_l_enable : in    std_logic; -- for l in 0 to L-1

      i_out_t_enable : out   std_logic; -- for t in 0 to T-1
      i_out_l_enable : out   std_logic; -- for l in 0 to L-1

      s_in_t_enable : in    std_logic; -- for t in 0 to T-1
      s_in_l_enable : in    std_logic; -- for l in 0 to L-1

      s_out_t_enable : out   std_logic; -- for t in 0 to T-1
      s_out_l_enable : out   std_logic; -- for l in 0 to L-1

      w_out_l_enable : out   std_logic; -- for l in 0 to L-1
      w_out_x_enable : out   std_logic; -- for x in 0 to X-1

      k_out_l_enable : out   std_logic; -- for l in 0 to L-1
      k_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      k_out_k_enable : out   std_logic; -- for k in 0 to W-1

      d_out_l_enable : out   std_logic; -- for l in 0 to L-1
      d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      d_out_m_enable : out   std_logic; -- for s in 0 to M-1

      u_out_l_enable : out   std_logic; -- for l in 0 to L-1
      u_out_p_enable : out   std_logic; -- for p in 0 to L-1

      v_out_l_enable : out   std_logic; -- for l in 0 to L-1
      v_out_s_enable : out   std_logic; -- for s in 0 to S-1

      b_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the activation trainer.
      size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the A channel.
      a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the W channel.
      w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      v_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_input_gate_vector is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the input gate vector.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the input gate vector.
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

      d_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      d_in_l_enable : in    std_logic; -- for l in 0 to L-1
      d_in_m_enable : in    std_logic; -- for m in 0 to M-1

      d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      d_out_l_enable : out   std_logic; -- for l in 0 to L-1
      d_out_m_enable : out   std_logic; -- for m in 0 to M-1

      u_in_l_enable : in    std_logic; -- for l in 0 to L-1
      u_in_p_enable : in    std_logic; -- for p in 0 to L-1

      u_out_l_enable : out   std_logic; -- for l in 0 to L-1
      u_out_p_enable : out   std_logic; -- for p in 0 to L-1

      v_in_l_enable : in    std_logic; -- for l in 0 to L-1
      v_in_s_enable : in    std_logic; -- for s in 0 to S-1

      v_out_l_enable : out   std_logic; -- for l in 0 to L-1
      v_out_s_enable : out   std_logic; -- for s in 0 to S-1

      b_in_enable : in    std_logic; -- for l in 0 to L-1

      b_out_enable : out   std_logic; -- for l in 0 to L-1

      x_in_enable : in    std_logic; -- for x in 0 to X-1

      x_out_enable : out   std_logic; -- for x in 0 to X-1

      r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      r_in_k_enable : in    std_logic; -- for k in 0 to W-1

      r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      xi_in_enable : in    std_logic; -- for s in 0 to S-1

      xi_out_enable : out   std_logic; -- for s in 0 to S-1

      h_in_enable : in    std_logic; -- for l in 0 to L-1

      h_out_enable : out   std_logic; -- for l in 0 to L-1

      i_out_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the input gate vector.
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the W channel.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the I channel.
      i_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_input_trainer is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the input trainer.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the input trainer.
      start : in    std_logic;
      ready : out   std_logic;

      x_in_t_enable : in    std_logic; -- for t in 0 to X-1
      x_in_x_enable : in    std_logic; -- for x in 0 to X-1

      x_out_t_enable : out   std_logic; -- for t in 0 to X-1
      x_out_x_enable : out   std_logic; -- for x in 0 to X-1

      r_in_t_enable : in    std_logic; -- for t in 0 to T-1
      r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      r_in_k_enable : in    std_logic; -- for k in 0 to W-1

      r_out_t_enable : out   std_logic; -- for t in 0 to T-1
      r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      rho_in_t_enable : in    std_logic; -- for t in 0 to T-1
      rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

      rho_out_t_enable : out   std_logic; -- for t in 0 to T-1
      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      xi_in_t_enable : in    std_logic; -- for t in 0 to T-1
      xi_in_s_enable : in    std_logic; -- for s in 0 to S-1

      xi_out_t_enable : out   std_logic; -- for t in 0 to T-1
      xi_out_s_enable : out   std_logic; -- for s in 0 to S-1

      h_in_t_enable : in    std_logic; -- for t in 0 to T-1
      h_in_l_enable : in    std_logic; -- for l in 0 to L-1

      h_out_t_enable : out   std_logic; -- for t in 0 to T-1
      h_out_l_enable : out   std_logic; -- for l in 0 to L-1

      a_in_t_enable : in    std_logic; -- for t in 0 to T-1
      a_in_l_enable : in    std_logic; -- for l in 0 to L-1

      a_out_t_enable : out   std_logic; -- for t in 0 to T-1
      a_out_l_enable : out   std_logic; -- for l in 0 to L-1

      i_in_t_enable : in    std_logic; -- for t in 0 to T-1
      i_in_l_enable : in    std_logic; -- for l in 0 to L-1

      i_out_t_enable : out   std_logic; -- for t in 0 to T-1
      i_out_l_enable : out   std_logic; -- for l in 0 to L-1

      s_in_t_enable : in    std_logic; -- for t in 0 to T-1
      s_in_l_enable : in    std_logic; -- for l in 0 to L-1

      s_out_t_enable : out   std_logic; -- for t in 0 to T-1
      s_out_l_enable : out   std_logic; -- for l in 0 to L-1

      w_out_l_enable : out   std_logic; -- for l in 0 to L-1
      w_out_x_enable : out   std_logic; -- for x in 0 to X-1

      k_out_l_enable : out   std_logic; -- for l in 0 to L-1
      k_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      k_out_k_enable : out   std_logic; -- for k in 0 to W-1

      d_out_l_enable : out   std_logic; -- for l in 0 to L-1
      d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      d_out_m_enable : out   std_logic; -- for s in 0 to M-1

      u_out_l_enable : out   std_logic; -- for l in 0 to L-1
      u_out_p_enable : out   std_logic; -- for p in 0 to L-1

      v_out_l_enable : out   std_logic; -- for l in 0 to L-1
      v_out_s_enable : out   std_logic; -- for s in 0 to S-1

      b_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the input trainer.
      size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the A channel.
      a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the W channel.
      w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      v_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_output_gate_vector is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the output gate vector.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the output gate vector.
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

      d_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      d_in_l_enable : in    std_logic; -- for l in 0 to L-1
      d_in_m_enable : in    std_logic; -- for m in 0 to M-1

      d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      d_out_l_enable : out   std_logic; -- for l in 0 to L-1
      d_out_m_enable : out   std_logic; -- for m in 0 to M-1

      u_in_l_enable : in    std_logic; -- for l in 0 to L-1
      u_in_p_enable : in    std_logic; -- for p in 0 to L-1

      u_out_l_enable : out   std_logic; -- for l in 0 to L-1
      u_out_p_enable : out   std_logic; -- for p in 0 to L-1

      v_in_l_enable : in    std_logic; -- for l in 0 to L-1
      v_in_s_enable : in    std_logic; -- for s in 0 to S-1

      v_out_l_enable : out   std_logic; -- for l in 0 to L-1
      v_out_s_enable : out   std_logic; -- for s in 0 to S-1

      b_in_enable : in    std_logic; -- for l in 0 to L-1

      b_out_enable : out   std_logic; -- for l in 0 to L-1

      x_in_enable : in    std_logic; -- for x in 0 to X-1

      x_out_enable : out   std_logic; -- for x in 0 to X-1

      r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      r_in_k_enable : in    std_logic; -- for k in 0 to W-1

      r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      xi_in_enable : in    std_logic; -- for s in 0 to S-1

      xi_out_enable : out   std_logic; -- for s in 0 to S-1

      h_in_enable : in    std_logic; -- for l in 0 to L-1

      h_out_enable : out   std_logic; -- for l in 0 to L-1

      o_out_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the output gate vector.
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the W channel.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the O channel.
      o_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_output_trainer is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the output trainer.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the output trainer.
      start : in    std_logic;
      ready : out   std_logic;

      x_in_t_enable : in    std_logic; -- for t in 0 to X-1
      x_in_x_enable : in    std_logic; -- for x in 0 to X-1

      x_out_t_enable : out   std_logic; -- for t in 0 to X-1
      x_out_x_enable : out   std_logic; -- for x in 0 to X-1

      r_in_t_enable : in    std_logic; -- for t in 0 to T-1
      r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      r_in_k_enable : in    std_logic; -- for k in 0 to W-1

      r_out_t_enable : out   std_logic; -- for t in 0 to T-1
      r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      rho_in_t_enable : in    std_logic; -- for t in 0 to T-1
      rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

      rho_out_t_enable : out   std_logic; -- for t in 0 to T-1
      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      xi_in_t_enable : in    std_logic; -- for t in 0 to T-1
      xi_in_s_enable : in    std_logic; -- for s in 0 to S-1

      xi_out_t_enable : out   std_logic; -- for t in 0 to T-1
      xi_out_s_enable : out   std_logic; -- for s in 0 to S-1

      h_in_t_enable : in    std_logic; -- for t in 0 to T-1
      h_in_l_enable : in    std_logic; -- for l in 0 to L-1

      h_out_t_enable : out   std_logic; -- for t in 0 to T-1
      h_out_l_enable : out   std_logic; -- for l in 0 to L-1

      a_in_t_enable : in    std_logic; -- for t in 0 to T-1
      a_in_l_enable : in    std_logic; -- for l in 0 to L-1

      a_out_t_enable : out   std_logic; -- for t in 0 to T-1
      a_out_l_enable : out   std_logic; -- for l in 0 to L-1

      o_in_t_enable : in    std_logic; -- for t in 0 to T-1
      o_in_l_enable : in    std_logic; -- for l in 0 to L-1

      o_out_t_enable : out   std_logic; -- for t in 0 to T-1
      o_out_l_enable : out   std_logic; -- for l in 0 to L-1

      w_out_l_enable : out   std_logic; -- for l in 0 to L-1
      w_out_x_enable : out   std_logic; -- for x in 0 to X-1

      k_out_l_enable : out   std_logic; -- for l in 0 to L-1
      k_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      k_out_k_enable : out   std_logic; -- for k in 0 to W-1

      d_out_l_enable : out   std_logic; -- for l in 0 to L-1
      d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      d_out_m_enable : out   std_logic; -- for s in 0 to M-1

      u_out_l_enable : out   std_logic; -- for l in 0 to L-1
      u_out_p_enable : out   std_logic; -- for p in 0 to L-1

      v_out_l_enable : out   std_logic; -- for l in 0 to L-1
      v_out_s_enable : out   std_logic; -- for s in 0 to S-1

      b_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the output trainer.
      size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the A channel.
      a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      o_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the W channel.
      w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      v_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_forget_gate_vector is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the forget gate vector.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the forget gate vector.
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

      d_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      d_in_l_enable : in    std_logic; -- for l in 0 to L-1
      d_in_m_enable : in    std_logic; -- for m in 0 to M-1

      d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      d_out_l_enable : out   std_logic; -- for l in 0 to L-1
      d_out_m_enable : out   std_logic; -- for m in 0 to M-1

      u_in_l_enable : in    std_logic; -- for l in 0 to L-1
      u_in_p_enable : in    std_logic; -- for p in 0 to L-1

      u_out_l_enable : out   std_logic; -- for l in 0 to L-1
      u_out_p_enable : out   std_logic; -- for p in 0 to L-1

      v_in_l_enable : in    std_logic; -- for l in 0 to L-1
      v_in_s_enable : in    std_logic; -- for s in 0 to S-1

      v_out_l_enable : out   std_logic; -- for l in 0 to L-1
      v_out_s_enable : out   std_logic; -- for s in 0 to S-1

      b_in_enable : in    std_logic; -- for l in 0 to L-1

      b_out_enable : out   std_logic; -- for l in 0 to L-1

      x_in_enable : in    std_logic; -- for x in 0 to X-1

      x_out_enable : out   std_logic; -- for x in 0 to X-1

      r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      r_in_k_enable : in    std_logic; -- for k in 0 to W-1

      r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      xi_in_enable : in    std_logic; -- for s in 0 to S-1

      xi_out_enable : out   std_logic; -- for s in 0 to S-1

      h_in_enable : in    std_logic; -- for l in 0 to L-1

      h_out_enable : out   std_logic; -- for l in 0 to L-1

      f_out_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the forget gate vector.
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the W channel.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the F channel.
      f_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_forget_trainer is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the forget trainer.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the forget trainer.
      start : in    std_logic;
      ready : out   std_logic;

      x_in_t_enable : in    std_logic; -- for t in 0 to X-1
      x_in_x_enable : in    std_logic; -- for x in 0 to X-1

      x_out_t_enable : out   std_logic; -- for t in 0 to X-1
      x_out_x_enable : out   std_logic; -- for x in 0 to X-1

      r_in_t_enable : in    std_logic; -- for t in 0 to T-1
      r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      r_in_k_enable : in    std_logic; -- for k in 0 to W-1

      r_out_t_enable : out   std_logic; -- for t in 0 to T-1
      r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      rho_in_t_enable : in    std_logic; -- for t in 0 to T-1
      rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

      rho_out_t_enable : out   std_logic; -- for t in 0 to T-1
      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      xi_in_t_enable : in    std_logic; -- for t in 0 to T-1
      xi_in_s_enable : in    std_logic; -- for s in 0 to S-1

      xi_out_t_enable : out   std_logic; -- for t in 0 to T-1
      xi_out_s_enable : out   std_logic; -- for s in 0 to S-1

      h_in_t_enable : in    std_logic; -- for t in 0 to T-1
      h_in_l_enable : in    std_logic; -- for l in 0 to L-1

      h_out_t_enable : out   std_logic; -- for t in 0 to T-1
      h_out_l_enable : out   std_logic; -- for l in 0 to L-1

      f_in_t_enable : in    std_logic; -- for t in 0 to T-1
      f_in_l_enable : in    std_logic; -- for l in 0 to L-1

      f_out_t_enable : out   std_logic; -- for t in 0 to T-1
      f_out_l_enable : out   std_logic; -- for l in 0 to L-1

      s_in_t_enable : in    std_logic; -- for t in 0 to T-1
      s_in_l_enable : in    std_logic; -- for l in 0 to L-1

      s_out_t_enable : out   std_logic; -- for t in 0 to T-1
      s_out_l_enable : out   std_logic; -- for l in 0 to L-1

      w_out_l_enable : out   std_logic; -- for l in 0 to L-1
      w_out_x_enable : out   std_logic; -- for x in 0 to X-1

      k_out_l_enable : out   std_logic; -- for l in 0 to L-1
      k_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      k_out_k_enable : out   std_logic; -- for k in 0 to W-1

      d_out_l_enable : out   std_logic; -- for l in 0 to L-1
      d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      d_out_m_enable : out   std_logic; -- for s in 0 to M-1

      u_out_l_enable : out   std_logic; -- for l in 0 to L-1
      u_out_p_enable : out   std_logic; -- for p in 0 to L-1

      v_out_l_enable : out   std_logic; -- for l in 0 to L-1
      v_out_s_enable : out   std_logic; -- for s in 0 to S-1

      b_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the forget trainer.
      size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the F channel.
      f_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the W channel.
      w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      v_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_state_gate_vector is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the state gate vector.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the state gate vector.
      start : in    std_logic;
      ready : out   std_logic;

      i_in_enable : in    std_logic; -- for l in 0 to L-1
      f_in_enable : in    std_logic; -- for l in 0 to L-1
      a_in_enable : in    std_logic; -- for l in 0 to L-1

      i_out_enable : out   std_logic; -- for l in 0 to L-1
      f_out_enable : out   std_logic; -- for l in 0 to L-1
      a_out_enable : out   std_logic; -- for l in 0 to L-1

      s_in_enable : in    std_logic; -- for l in 0 to L-1

      s_out_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Size of dimension L.
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the S channel.
      s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      f_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the S channel.
      s_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_hidden_gate_vector is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the hidden gate vector.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the hidden gate vector.
      start : in    std_logic;
      ready : out   std_logic;

      s_in_enable : in    std_logic; -- for l in 0 to L-1
      o_in_enable : in    std_logic; -- for l in 0 to L-1

      s_out_enable : out   std_logic; -- for l in 0 to L-1
      o_out_enable : out   std_logic; -- for l in 0 to L-1

      h_out_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Size of dimension L.
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the S channel.
      s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      o_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the H channel.
      h_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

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

      d_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      d_in_l_enable : in    std_logic; -- for l in 0 to L-1
      d_in_m_enable : in    std_logic; -- for m in 0 to M-1

      d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      d_out_l_enable : out   std_logic; -- for l in 0 to L-1
      d_out_m_enable : out   std_logic; -- for m in 0 to M-1

      u_in_l_enable : in    std_logic; -- for l in 0 to L-1
      u_in_p_enable : in    std_logic; -- for p in 0 to L-1

      u_out_l_enable : out   std_logic; -- for l in 0 to L-1
      u_out_p_enable : out   std_logic; -- for p in 0 to L-1

      v_in_l_enable : in    std_logic; -- for l in 0 to L-1
      v_in_s_enable : in    std_logic; -- for s in 0 to S-1

      v_out_l_enable : out   std_logic; -- for l in 0 to L-1
      v_out_s_enable : out   std_logic; -- for s in 0 to S-1

      b_in_enable : in    std_logic; -- for l in 0 to L-1

      b_out_enable : out   std_logic; -- for l in 0 to L-1

      x_in_enable : in    std_logic; -- for x in 0 to X-1

      x_out_enable : out   std_logic; -- for x in 0 to X-1

      r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      r_in_k_enable : in    std_logic; -- for k in 0 to W-1

      r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      xi_in_enable : in    std_logic; -- for s in 0 to S-1

      xi_out_enable : out   std_logic; -- for s in 0 to S-1

      h_in_enable : in    std_logic; -- for l in 0 to L-1

      h_out_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the controller.
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the W channel.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the H channel.
      h_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

end package accelerator_lstm_controller_vhdl_pkg;
