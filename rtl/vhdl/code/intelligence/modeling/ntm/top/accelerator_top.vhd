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
-- Author(s):
--   Paco Reina Campo <pacoreinacampo@queenfield.tech>

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Coordinate NTM frame loading, memory access, controller updates and the final Y stream.

entity accelerator_top is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer                  := 64;
    CONTROL_SIZE : integer                  := 4;
    SIZE_T       : integer range 2 to 65535 := 3;
    USE_LSTM     : boolean                  := false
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
end entity accelerator_top;

-- Internal datapath and control for the top.

architecture accelerator_top_architecture of accelerator_top is

  -- Each frame begins with zero hidden state, memory, cell state and attention.
  -- SIZE_T includes the reset step, as in model_top. USE_LSTM selects the shared-gate cell.
  -- Inputs are binary64 in row-major order. All six external extents are 1..4.

  subtype word_t is std_logic_vector(63 downto 0);

  -- Legal phases of the top sequence.

  type state_t is (
    STATE_IDLE, STATE_LOAD_FRAME, STATE_LAUNCH_XI, STATE_WAIT_XI, STATE_LAUNCH_RHO,
    STATE_WAIT_RHO, STATE_LAUNCH_ERASE, STATE_WAIT_ERASE, STATE_LAUNCH_WRITE, STATE_WAIT_WRITE,
    STATE_LAUNCH_READ, STATE_WAIT_READ, STATE_LAUNCH_ADDR, STATE_WAIT_ADDR, STATE_LAUNCH_CTRL,
    STATE_WAIT_CTRL, STATE_LAUNCH_OUT, STATE_WAIT_OUT
  );

  -- Indexed storage for words 4.

  type words_4_t is array(0 to 3) of word_t;

  -- Indexed storage for words 8.

  type words_8_t is array(0 to 7) of word_t;

  -- Indexed storage for words 16.

  type words_16_t is array(0 to 15) of word_t;

  -- Indexed storage for words 32.

  type words_32_t is array(0 to 31) of word_t;

  -- Indexed storage for words 64.

  type words_64_t is array(0 to 63) of word_t;

  -- Indexed storage for words 256.

  type words_256_t is array(0 to 255) of word_t;

  -- Current control phase and working data.
  signal state       : state_t;
  signal valid_sizes : boolean;
  signal active      : std_logic_vector(8 downto 0);
  signal last_x      : natural range 0 to 3;
  signal last_y      : natural range 0 to 3;
  signal last_w      : natural range 0 to 3;
  signal last_l      : natural range 0 to 3;
  signal last_r      : natural range 0 to 3;
  signal last_s      : natural range 0 to 7;
  signal last_m      : natural range 0 to 15;
  signal w0          : natural range 0 to 3;
  signal w1          : natural range 0 to 3;
  signal k0          : natural range 0 to 3;
  signal k1          : natural range 0 to 3;
  signal k2          : natural range 0 to 3;
  signal u0          : natural range 0 to 3;
  signal u1          : natural range 0 to 3;
  signal v0          : natural range 0 to 3;
  signal v1          : natural range 0 to 7;
  signal d0          : natural range 0 to 3;
  signal d1          : natural range 0 to 3;
  signal d2          : natural range 0 to 15;
  signal b0          : natural range 0 to 3;
  signal x0          : natural range 0 to 3;
  signal p0          : natural range 0 to 3;
  signal p1          : natural range 0 to 3;
  signal p2          : natural range 0 to 3;
  signal q0          : natural range 0 to 3;
  signal q1          : natural range 0 to 3;
  signal last_n      : natural range 0 to 3;
  signal step_idx    : natural range 0 to 65535;
  signal ctrl_rst    : std_logic;
  signal dim_x       : std_logic_vector(3 downto 0);
  signal dim_y       : std_logic_vector(3 downto 0);
  signal dim_n       : std_logic_vector(3 downto 0);
  signal dim_w       : std_logic_vector(3 downto 0);
  signal dim_l       : std_logic_vector(3 downto 0);
  signal dim_r       : std_logic_vector(3 downto 0);
  signal dim_s       : std_logic_vector(3 downto 0);
  signal dim_m       : std_logic_vector(3 downto 0);

  -- Working values for b ram.
  signal b_ram      : words_4_t;
  signal x_ram      : words_4_t;
  signal hidden_ram : words_4_t;

  -- Local storage for xi ram.
  signal xi_ram : words_8_t;

  -- Working values for w ram.
  signal w_ram       : words_16_t;
  signal u_ram       : words_16_t;
  signal q_ram       : words_16_t;
  signal reads_ram   : words_16_t;
  signal memory_ram  : words_16_t;
  signal weights_ram : words_16_t;

  -- Local storage for v ram.
  signal v_ram : words_32_t;

  -- Working values for k ram.
  signal k_ram   : words_64_t;
  signal p_ram   : words_64_t;
  signal rho_ram : words_64_t;

  -- Local storage for d ram.
  signal d_ram : words_256_t;

  -- Working values for sending l.
  signal sending_l          : std_logic;
  signal send_l0            : natural range 0 to 3;
  signal sending_ll         : std_logic;
  signal send_ll0           : natural range 0 to 3;
  signal send_ll1           : natural range 0 to 3;
  signal sending_ls         : std_logic;
  signal send_ls0           : natural range 0 to 3;
  signal send_ls1           : natural range 0 to 7;
  signal sending_lx         : std_logic;
  signal send_lx0           : natural range 0 to 3;
  signal send_lx1           : natural range 0 to 3;
  signal sending_nw         : std_logic;
  signal send_nw0           : natural range 0 to 3;
  signal send_nw1           : natural range 0 to 3;
  signal sending_r          : std_logic;
  signal send_r0            : natural range 0 to 3;
  signal sending_rl         : std_logic;
  signal send_rl0           : natural range 0 to 3;
  signal send_rl1           : natural range 0 to 3;
  signal sending_rlm        : std_logic;
  signal send_rlm0          : natural range 0 to 3;
  signal send_rlm1          : natural range 0 to 3;
  signal send_rlm2          : natural range 0 to 15;
  signal sending_rlw        : std_logic;
  signal send_rlw0          : natural range 0 to 3;
  signal send_rlw1          : natural range 0 to 3;
  signal send_rlw2          : natural range 0 to 3;
  signal sending_rm         : std_logic;
  signal send_rm0           : natural range 0 to 3;
  signal send_rm1           : natural range 0 to 15;
  signal sending_rml        : std_logic;
  signal send_rml0          : natural range 0 to 3;
  signal send_rml1          : natural range 0 to 15;
  signal send_rml2          : natural range 0 to 3;
  signal sending_rn         : std_logic;
  signal send_rn0           : natural range 0 to 3;
  signal send_rn1           : natural range 0 to 3;
  signal sending_rw         : std_logic;
  signal send_rw0           : natural range 0 to 3;
  signal send_rw1           : natural range 0 to 3;
  signal sending_ryw        : std_logic;
  signal send_ryw0          : natural range 0 to 3;
  signal send_ryw1          : natural range 0 to 3;
  signal send_ryw2          : natural range 0 to 3;
  signal sending_s          : std_logic;
  signal send_s0            : natural range 0 to 7;
  signal sending_sl         : std_logic;
  signal send_sl0           : natural range 0 to 7;
  signal send_sl1           : natural range 0 to 3;
  signal sending_w          : std_logic;
  signal send_w0            : natural range 0 to 3;
  signal sending_x          : std_logic;
  signal send_x0            : natural range 0 to 3;
  signal sending_yl         : std_logic;
  signal send_yl0           : natural range 0 to 3;
  signal send_yl1           : natural range 0 to 3;
  signal recv_l0            : natural range 0 to 3;
  signal recv_nw0           : natural range 0 to 3;
  signal recv_nw1           : natural range 0 to 3;
  signal recv_rm0           : natural range 0 to 3;
  signal recv_rm1           : natural range 0 to 15;
  signal recv_rn0           : natural range 0 to 3;
  signal recv_rn1           : natural range 0 to 3;
  signal recv_rw0           : natural range 0 to 3;
  signal recv_rw1           : natural range 0 to 3;
  signal recv_s0            : natural range 0 to 7;
  signal start_xi           : std_logic;
  signal ready_xi           : std_logic;
  signal valid_xi           : std_logic;
  signal result_xi          : std_logic_vector(63 downto 0);
  signal xi_proj_word       : std_logic_vector(63 downto 0);
  signal xi_hidden_word     : std_logic_vector(63 downto 0);
  signal start_rho          : std_logic;
  signal ready_rho          : std_logic;
  signal valid_rho          : std_logic;
  signal result_rho         : std_logic_vector(63 downto 0);
  signal rho_decoder_word   : std_logic_vector(63 downto 0);
  signal rho_heads_word     : std_logic_vector(63 downto 0);
  signal start_erase        : std_logic;
  signal ready_erase        : std_logic;
  signal valid_erase        : std_logic;
  signal result_erase       : std_logic_vector(63 downto 0);
  signal erase_memory_word  : std_logic_vector(63 downto 0);
  signal erase_weights_word : std_logic_vector(63 downto 0);
  signal erase_update_word  : std_logic_vector(63 downto 0);
  signal start_write        : std_logic;
  signal ready_write        : std_logic;
  signal valid_write        : std_logic;
  signal result_write       : std_logic_vector(63 downto 0);
  signal write_memory_word  : std_logic_vector(63 downto 0);
  signal write_weights_word : std_logic_vector(63 downto 0);
  signal write_update_word  : std_logic_vector(63 downto 0);
  signal start_read         : std_logic;
  signal ready_read         : std_logic;
  signal valid_read         : std_logic;
  signal result_read        : std_logic_vector(63 downto 0);
  signal read_memory_word   : std_logic_vector(63 downto 0);
  signal read_weights_word  : std_logic_vector(63 downto 0);
  signal start_addr         : std_logic;
  signal ready_addr         : std_logic;
  signal valid_addr         : std_logic;
  signal result_addr        : std_logic_vector(63 downto 0);
  signal addr_keys_word     : std_logic_vector(63 downto 0);
  signal addr_beta_word     : std_logic_vector(63 downto 0);
  signal addr_gate_word     : std_logic_vector(63 downto 0);
  signal addr_shift_word    : std_logic_vector(63 downto 0);
  signal addr_gamma_word    : std_logic_vector(63 downto 0);
  signal addr_memory_word   : std_logic_vector(63 downto 0);
  signal addr_weights_word  : std_logic_vector(63 downto 0);
  signal start_ctrl         : std_logic;
  signal ready_ctrl         : std_logic;
  signal valid_ctrl         : std_logic;
  signal result_ctrl        : std_logic_vector(63 downto 0);
  signal ctrl_w_word        : std_logic_vector(63 downto 0);
  signal ctrl_k_word        : std_logic_vector(63 downto 0);
  signal ctrl_u_word        : std_logic_vector(63 downto 0);
  signal ctrl_v_word        : std_logic_vector(63 downto 0);
  signal ctrl_d_word        : std_logic_vector(63 downto 0);
  signal ctrl_b_word        : std_logic_vector(63 downto 0);
  signal ctrl_x_word        : std_logic_vector(63 downto 0);
  signal ctrl_reads_word    : std_logic_vector(63 downto 0);
  signal ctrl_rho_word      : std_logic_vector(63 downto 0);
  signal ctrl_xi_word       : std_logic_vector(63 downto 0);
  signal ctrl_hidden_word   : std_logic_vector(63 downto 0);
  signal start_out          : std_logic;
  signal ready_out          : std_logic;
  signal valid_out          : std_logic;
  signal result_out         : std_logic_vector(63 downto 0);
  signal out_p_word         : std_logic_vector(63 downto 0);
  signal out_q_word         : std_logic_vector(63 downto 0);
  signal out_reads_word     : std_logic_vector(63 downto 0);
  signal out_hidden_word    : std_logic_vector(63 downto 0);

begin

  valid_sizes <= (unsigned(size_x_in) >= 1 and unsigned(size_x_in) <= 4) and
                 (unsigned(size_y_in) >= 1 and unsigned(size_y_in) <= 4) and
                 (unsigned(size_n_in) >= 1 and unsigned(size_n_in) <= 4) and
                 (unsigned(size_w_in) >= 1 and unsigned(size_w_in) <= 4) and
                 (unsigned(size_l_in) >= 1 and unsigned(size_l_in) <= 4) and
                 (unsigned(size_r_in) >= 1 and unsigned(size_r_in) <= 4);
  dim_x       <= std_logic_vector(to_unsigned(last_x + 1, 4));
  dim_y       <= std_logic_vector(to_unsigned(last_y + 1, 4));
  dim_n       <= std_logic_vector(to_unsigned(last_n + 1, 4));
  dim_w       <= std_logic_vector(to_unsigned(last_w + 1, 4));
  dim_l       <= std_logic_vector(to_unsigned(last_l + 1, 4));
  dim_r       <= std_logic_vector(to_unsigned(last_r + 1, 4));
  dim_s       <= std_logic_vector(to_unsigned(last_s + 1, 4));
  dim_m       <= std_logic_vector(to_unsigned(last_m + 1, 4));

  -- A request stays asserted until its innermost enable transfers one word.
  -- Outer enables mark row and plane boundaries. Independent banks may stall.
  w_out_l_enable <= active(0) when w1 = 0 else '0';
  w_out_x_enable <= active(0);
  k_out_i_enable <= active(1) when k1 = 0 and k2 = 0 else '0';
  k_out_l_enable <= active(1) when k2 = 0 else '0';
  k_out_k_enable <= active(1);
  u_out_l_enable <= active(2) when u1 = 0 else '0';
  u_out_p_enable <= active(2);
  v_out_l_enable <= active(3) when v1 = 0 else '0';
  v_out_s_enable <= active(3);
  d_out_i_enable <= active(4) when d1 = 0 and d2 = 0 else '0';
  d_out_l_enable <= active(4) when d2 = 0 else '0';
  d_out_m_enable <= active(4);
  b_out_enable   <= active(5);
  x_out_enable   <= active(6);
  p_out_i_enable <= active(7) when p1 = 0 and p2 = 0 else '0';
  p_out_y_enable <= active(7) when p2 = 0 else '0';
  p_out_k_enable <= active(7);
  q_out_y_enable <= active(8) when q1 = 0 else '0';
  q_out_l_enable <= active(8);

  -- Do not clear the operand RAMs on reset. Each frame overwrites every used word.
  p_load_operands : process (clk)
  begin

    if rising_edge(clk) then
      if active(0) = '1' and w_in_x_enable = '1' and
         (w1 /= 0 or w_in_l_enable = '1') then
        w_ram(w0 * 4 + w1) <= w_in;
      end if;
      if active(1) = '1' and k_in_k_enable = '1' and
         (k1 /= 0 or k2 /= 0 or k_in_i_enable = '1') and
         (k2 /= 0 or k_in_l_enable = '1') then
        k_ram((k0 * 4 + k1) * 4 + k2) <= k_in;
      end if;
      if active(2) = '1' and u_in_p_enable = '1' and
         (u1 /= 0 or u_in_l_enable = '1') then
        u_ram(u0 * 4 + u1) <= u_in;
      end if;
      if active(3) = '1' and v_in_s_enable = '1' and
         (v1 /= 0 or v_in_l_enable = '1') then
        v_ram(v0 * 8 + v1) <= v_in;
      end if;
      if active(4) = '1' and d_in_m_enable = '1' and
         (d1 /= 0 or d2 /= 0 or d_in_i_enable = '1') and
         (d2 /= 0 or d_in_l_enable = '1') then
        d_ram((d0 * 4 + d1) * 16 + d2) <= d_in;
      end if;
      if active(5) = '1' and b_in_enable = '1' then
        b_ram(b0) <= b_in;
      end if;
      if active(6) = '1' and x_in_enable = '1' then
        x_ram(x0) <= x_in;
      end if;
      if active(7) = '1' and p_in_k_enable = '1' and
         (p1 /= 0 or p2 /= 0 or p_in_i_enable = '1') and
         (p2 /= 0 or p_in_y_enable = '1') then
        p_ram((p0 * 4 + p1) * 4 + p2) <= p_in;
      end if;
      if active(8) = '1' and q_in_l_enable = '1' and
         (q1 /= 0 or q_in_y_enable = '1') then
        q_ram(q0 * 4 + q1) <= q_in;
      end if;
    end if;

  end process p_load_operands;

  -- Handle the track inputs.
  p_track_inputs : process (clk, rst)
  begin

    if rst = '0' then
      active <= (others => '0');
    elsif rising_edge(clk) then
      if state = STATE_IDLE and start = '1' and valid_sizes then
        active <= (others => '1');
        w0     <= 0;
        w1     <= 0;
        k0     <= 0;
        k1     <= 0;
        k2     <= 0;
        u0     <= 0;
        u1     <= 0;
        v0     <= 0;
        v1     <= 0;
        d0     <= 0;
        d1     <= 0;
        d2     <= 0;
        b0     <= 0;
        x0     <= 0;
        p0     <= 0;
        p1     <= 0;
        p2     <= 0;
        q0     <= 0;
        q1     <= 0;
      else
        if active(0) = '1' and w_in_x_enable = '1' and
           (w1 /= 0 or w_in_l_enable = '1') then
          if w1 = last_x then
            w1 <= 0;
            if w0 = last_l then
              w0        <= 0;
              active(0) <= '0';
            else
              w0 <= w0 + 1;
            end if;
          else
            w1 <= w1 + 1;
          end if;
        end if;
        if active(1) = '1' and k_in_k_enable = '1' and
           (k1 /= 0 or k2 /= 0 or k_in_i_enable = '1') and
           (k2 /= 0 or k_in_l_enable = '1') then
          if k2 = last_w then
            k2 <= 0;
            if k1 = last_l then
              k1 <= 0;
              if k0 = last_r then
                k0        <= 0;
                active(1) <= '0';
              else
                k0 <= k0 + 1;
              end if;
            else
              k1 <= k1 + 1;
            end if;
          else
            k2 <= k2 + 1;
          end if;
        end if;
        if active(2) = '1' and u_in_p_enable = '1' and
           (u1 /= 0 or u_in_l_enable = '1') then
          if u1 = last_l then
            u1 <= 0;
            if u0 = last_l then
              u0        <= 0;
              active(2) <= '0';
            else
              u0 <= u0 + 1;
            end if;
          else
            u1 <= u1 + 1;
          end if;
        end if;
        if active(3) = '1' and v_in_s_enable = '1' and
           (v1 /= 0 or v_in_l_enable = '1') then
          if v1 = last_s then
            v1 <= 0;
            if v0 = last_l then
              v0        <= 0;
              active(3) <= '0';
            else
              v0 <= v0 + 1;
            end if;
          else
            v1 <= v1 + 1;
          end if;
        end if;
        if active(4) = '1' and d_in_m_enable = '1' and
           (d1 /= 0 or d2 /= 0 or d_in_i_enable = '1') and
           (d2 /= 0 or d_in_l_enable = '1') then
          if d2 = last_m then
            d2 <= 0;
            if d1 = last_l then
              d1 <= 0;
              if d0 = last_r then
                d0        <= 0;
                active(4) <= '0';
              else
                d0 <= d0 + 1;
              end if;
            else
              d1 <= d1 + 1;
            end if;
          else
            d2 <= d2 + 1;
          end if;
        end if;
        if active(5) = '1' and b_in_enable = '1' then
          if b0 = last_l then
            b0        <= 0;
            active(5) <= '0';
          else
            b0 <= b0 + 1;
          end if;
        end if;
        if active(6) = '1' and x_in_enable = '1' then
          if x0 = last_x then
            x0        <= 0;
            active(6) <= '0';
          else
            x0 <= x0 + 1;
          end if;
        end if;
        if active(7) = '1' and p_in_k_enable = '1' and
           (p1 /= 0 or p2 /= 0 or p_in_i_enable = '1') and
           (p2 /= 0 or p_in_y_enable = '1') then
          if p2 = last_w then
            p2 <= 0;
            if p1 = last_y then
              p1 <= 0;
              if p0 = last_r then
                p0        <= 0;
                active(7) <= '0';
              else
                p0 <= p0 + 1;
              end if;
            else
              p1 <= p1 + 1;
            end if;
          else
            p2 <= p2 + 1;
          end if;
        end if;
        if active(8) = '1' and q_in_l_enable = '1' and
           (q1 /= 0 or q_in_y_enable = '1') then
          if q1 = last_l then
            q1 <= 0;
            if q0 = last_y then
              q0        <= 0;
              active(8) <= '0';
            else
              q0 <= q0 + 1;
            end if;
          else
            q1 <= q1 + 1;
          end if;
        end if;
      end if;
    end if;

  end process p_track_inputs;

  -- Stream V and D in transposed order for the two dot products. The controller
  -- consumes their original order. No read uses a partially updated hidden vector.
  start_xi       <= '1' when state = STATE_LAUNCH_XI else '0';
  xi_proj_word   <= v_ram(send_sl1 * 8 + send_sl0);
  xi_hidden_word <= x"0000000000000000" when step_idx = 1 else hidden_ram(send_l0);

  -- Connect the interface vector to its local interface.
  u_interface_vector : entity work.accelerator_interface_vector
    port map (
      clk            => clk,
      rst            => rst,
      start          => start_xi,
      ready          => ready_xi,
      U_IN_S_ENABLE  => sending_sl,
      u_in_l_enable  => sending_sl,
      U_OUT_S_ENABLE => open,
      u_out_l_enable => open,
      H_IN_ENABLE    => sending_l,
      H_OUT_ENABLE   => open,
      XI_OUT_ENABLE  => valid_xi,
      SIZE_S_IN      => dim_s,
      size_l_in      => dim_l,
      u_in           => xi_proj_word,
      H_IN           => xi_hidden_word,
      XI_OUT         => result_xi
    );

  start_rho        <= '1' when state = STATE_LAUNCH_RHO else '0';
  rho_decoder_word <= d_ram((send_rml0 * 4 + send_rml2) * 16 + send_rml1);
  rho_heads_word   <= x"0000000000000000" when step_idx = 1 else hidden_ram(send_rl1);

  -- Connect the interface matrix to its local interface.
  u_interface_matrix : entity work.accelerator_interface_matrix
    port map (
      clk              => clk,
      rst              => rst,
      start            => start_rho,
      ready            => ready_rho,
      U_IN_I_ENABLE    => sending_rml,
      U_IN_M_ENABLE    => sending_rml,
      u_in_l_enable    => sending_rml,
      U_OUT_I_ENABLE   => open,
      U_OUT_M_ENABLE   => open,
      u_out_l_enable   => open,
      H_IN_I_ENABLE    => sending_rl,
      H_IN_L_ENABLE    => sending_rl,
      H_OUT_I_ENABLE   => open,
      H_OUT_L_ENABLE   => open,
      RHO_OUT_I_ENABLE => open,
      RHO_OUT_M_ENABLE => valid_rho,
      SIZE_M_IN        => dim_m,
      size_r_in        => dim_r,
      size_l_in        => dim_l,
      u_in             => rho_decoder_word,
      H_IN             => rho_heads_word,
      RHO_OUT          => result_rho
    );

  start_erase        <= '1' when state = STATE_LAUNCH_ERASE else '0';
  erase_memory_word  <= x"0000000000000000" when step_idx = 1 else memory_ram(send_nw0 * 4 + send_nw1);
  erase_weights_word <= x"0000000000000000" when step_idx = 1 else weights_ram(send_rn0 * 4 + send_rn1);
  erase_update_word  <= xi_ram(send_w0 + last_w + 1);

  -- Connect the erasing to its local interface.
  u_erasing : entity work.accelerator_erasing
    port map (
      clk            => clk,
      rst            => rst,
      start          => start_erase,
      ready          => ready_erase,
      M_IN_J_ENABLE  => sending_nw,
      M_IN_K_ENABLE  => sending_nw,
      W_IN_I_ENABLE  => sending_rn,
      W_IN_J_ENABLE  => sending_rn,
      E_IN_ENABLE    => sending_w,
      W_OUT_I_ENABLE => open,
      W_OUT_J_ENABLE => open,
      E_OUT_ENABLE   => open,
      M_OUT_J_ENABLE => open,
      M_OUT_K_ENABLE => valid_erase,
      size_r_in      => dim_r,
      size_n_in      => dim_n,
      size_w_in      => dim_w,
      M_IN           => erase_memory_word,
      E_IN           => erase_update_word,
      w_in           => erase_weights_word,
      M_OUT          => result_erase
    );

  start_write        <= '1' when state = STATE_LAUNCH_WRITE else '0';
  write_memory_word  <= memory_ram(send_nw0 * 4 + send_nw1);
  write_weights_word <= x"0000000000000000" when step_idx = 1 else weights_ram(send_rn0 * 4 + send_rn1);
  write_update_word  <= xi_ram(send_w0);

  -- Connect the writing to its local interface.
  u_writing : entity work.accelerator_writing
    port map (
      clk            => clk,
      rst            => rst,
      start          => start_write,
      ready          => ready_write,
      M_IN_J_ENABLE  => sending_nw,
      M_IN_K_ENABLE  => sending_nw,
      W_IN_I_ENABLE  => sending_rn,
      W_IN_J_ENABLE  => sending_rn,
      A_IN_ENABLE    => sending_w,
      W_OUT_I_ENABLE => open,
      W_OUT_J_ENABLE => open,
      A_OUT_ENABLE   => open,
      M_OUT_J_ENABLE => open,
      M_OUT_K_ENABLE => valid_write,
      size_r_in      => dim_r,
      size_n_in      => dim_n,
      size_w_in      => dim_w,
      M_IN           => write_memory_word,
      A_IN           => write_update_word,
      w_in           => write_weights_word,
      M_OUT          => result_write
    );

  start_read        <= '1' when state = STATE_LAUNCH_READ else '0';
  read_memory_word  <= memory_ram(send_nw0 * 4 + send_nw1);
  read_weights_word <= x"0000000000000000" when step_idx = 1 else weights_ram(send_rn0 * 4 + send_rn1);

  -- Connect the reading to its local interface.
  u_reading : entity work.accelerator_reading
    port map (
      clk            => clk,
      rst            => rst,
      start          => start_read,
      ready          => ready_read,
      M_IN_J_ENABLE  => sending_nw,
      M_IN_K_ENABLE  => sending_nw,
      W_IN_I_ENABLE  => sending_rn,
      W_IN_J_ENABLE  => sending_rn,
      M_OUT_J_ENABLE => open,
      M_OUT_K_ENABLE => open,
      W_OUT_I_ENABLE => open,
      W_OUT_J_ENABLE => open,
      R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => valid_read,
      size_r_in      => dim_r,
      size_n_in      => dim_n,
      size_w_in      => dim_w,
      w_in           => read_weights_word,
      M_IN           => read_memory_word,
      R_OUT          => result_read
    );

  start_addr        <= '1' when state = STATE_LAUNCH_ADDR else '0';
  addr_keys_word    <= rho_ram(send_rw0 * 16 + last_n + 4 + send_rw1);
  addr_beta_word    <= rho_ram(send_r0 * 16 + last_n + 3);
  addr_gate_word    <= rho_ram(send_r0 * 16 + last_n + 2);
  addr_shift_word   <= rho_ram(send_rn0 * 16 + send_rn1 + 1);
  addr_gamma_word   <= rho_ram(send_r0 * 16 + 0);
  addr_memory_word  <= memory_ram(send_nw0 * 4 + send_nw1);
  addr_weights_word <= x"0000000000000000" when step_idx = 1 else weights_ram(send_rn0 * 4 + send_rn1);

  -- Connect the addressing to its local interface.
  u_addressing : entity work.accelerator_addressing
    port map (
      clk              => clk,
      rst              => rst,
      start            => start_addr,
      ready            => ready_addr,
      k_in_i_enable    => sending_rw,
      k_in_k_enable    => sending_rw,
      BETA_IN_ENABLE   => sending_r,
      G_IN_ENABLE      => sending_r,
      S_IN_I_ENABLE    => sending_rn,
      S_IN_J_ENABLE    => sending_rn,
      GAMMA_IN_ENABLE  => sending_r,
      k_out_i_enable   => open,
      k_out_k_enable   => open,
      BETA_OUT_ENABLE  => open,
      G_OUT_ENABLE     => open,
      S_OUT_I_ENABLE   => open,
      S_OUT_J_ENABLE   => open,
      GAMMA_OUT_ENABLE => open,
      M_IN_J_ENABLE    => sending_nw,
      M_IN_K_ENABLE    => sending_nw,
      M_OUT_J_ENABLE   => open,
      M_OUT_K_ENABLE   => open,
      W_IN_I_ENABLE    => sending_rn,
      W_IN_J_ENABLE    => sending_rn,
      W_OUT_I_ENABLE   => open,
      W_OUT_J_ENABLE   => valid_addr,
      size_r_in        => dim_r,
      size_n_in        => dim_n,
      size_w_in        => dim_w,
      k_in             => addr_keys_word,
      BETA_IN          => addr_beta_word,
      G_IN             => addr_gate_word,
      S_IN             => addr_shift_word,
      GAMMA_IN         => addr_gamma_word,
      M_IN             => addr_memory_word,
      w_in             => addr_weights_word,
      W_OUT            => result_addr
    );

  start_ctrl       <= '1' when state = STATE_LAUNCH_CTRL else '0';
  ctrl_w_word      <= w_ram(send_lx0 * 4 + send_lx1);
  ctrl_k_word      <= k_ram((send_rlw0 * 4 + send_rlw1) * 4 + send_rlw2);
  ctrl_u_word      <= u_ram(send_ll0 * 4 + send_ll1);
  ctrl_v_word      <= v_ram(send_ls0 * 8 + send_ls1);
  ctrl_d_word      <= d_ram((send_rlm0 * 4 + send_rlm1) * 16 + send_rlm2);
  ctrl_b_word      <= b_ram(send_l0);
  ctrl_x_word      <= x_ram(send_x0);
  ctrl_reads_word  <= reads_ram(send_rw0 * 4 + send_rw1);
  ctrl_rho_word    <= rho_ram(send_rm0 * 16 + send_rm1);
  ctrl_xi_word     <= xi_ram(send_s0);
  ctrl_hidden_word <= x"0000000000000000" when step_idx = 1 else hidden_ram(send_l0);

  -- Connect the controller to its local interface.
  controller : entity work.accelerator_controller
    generic map (USE_LSTM => USE_LSTM)
    port map (
      clk              => clk,
      rst              => ctrl_rst,
      start            => start_ctrl,
      ready            => ready_ctrl,
      w_in_l_enable    => sending_lx,
      w_in_x_enable    => sending_lx,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => sending_rlw,
      k_in_l_enable    => sending_rlw,
      k_in_k_enable    => sending_rlw,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => sending_rlm,
      d_in_l_enable    => sending_rlm,
      d_in_m_enable    => sending_rlm,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => sending_ll,
      u_in_p_enable    => sending_ll,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => sending_ls,
      v_in_s_enable    => sending_ls,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => sending_l,
      b_out_enable     => open,
      x_in_enable      => sending_x,
      x_out_enable     => open,
      R_IN_I_ENABLE    => sending_rw,
      R_IN_K_ENABLE    => sending_rw,
      R_OUT_I_ENABLE   => open,
      R_OUT_K_ENABLE   => open,
      RHO_IN_I_ENABLE  => sending_rm,
      RHO_IN_M_ENABLE  => sending_rm,
      RHO_OUT_I_ENABLE => open,
      RHO_OUT_M_ENABLE => open,
      XI_IN_ENABLE     => sending_s,
      XI_OUT_ENABLE    => open,
      H_IN_ENABLE      => sending_l,
      H_OUT_ENABLE     => valid_ctrl,
      size_x_in        => dim_x,
      size_w_in        => dim_w,
      size_l_in        => dim_l,
      size_r_in        => dim_r,
      SIZE_S_IN        => dim_s,
      SIZE_M_IN        => dim_m,
      w_in             => ctrl_w_word,
      d_in             => ctrl_d_word,
      k_in             => ctrl_k_word,
      u_in             => ctrl_u_word,
      v_in             => ctrl_v_word,
      b_in             => ctrl_b_word,
      x_in             => ctrl_x_word,
      R_IN             => ctrl_reads_word,
      RHO_IN           => ctrl_rho_word,
      XI_IN            => ctrl_xi_word,
      H_IN             => ctrl_hidden_word,
      H_OUT            => result_ctrl
    );

  start_out       <= '1' when state = STATE_LAUNCH_OUT else '0';
  out_p_word      <= p_ram((send_ryw0 * 4 + send_ryw1) * 4 + send_ryw2);
  out_q_word      <= q_ram(send_yl0 * 4 + send_yl1);
  out_reads_word  <= reads_ram(send_rw0 * 4 + send_rw1);
  out_hidden_word <= hidden_ram(send_l0);

  -- Connect the output vector to its local interface.
  u_output_vector : entity work.accelerator_output_vector
    port map (
      clk            => clk,
      rst            => rst,
      start          => start_out,
      ready          => ready_out,
      p_in_i_enable  => sending_ryw,
      p_in_y_enable  => sending_ryw,
      p_in_k_enable  => sending_ryw,
      p_out_i_enable => open,
      p_out_y_enable => open,
      p_out_k_enable => open,
      R_IN_I_ENABLE  => sending_rw,
      R_IN_K_ENABLE  => sending_rw,
      R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open,
      q_in_y_enable  => sending_yl,
      q_in_l_enable  => sending_yl,
      q_out_y_enable => open,
      q_out_l_enable => open,
      H_IN_ENABLE    => sending_l,
      H_OUT_ENABLE   => open,
      y_out_enable   => valid_out,
      size_y_in      => dim_y,
      size_l_in      => dim_l,
      size_w_in      => dim_w,
      size_r_in      => dim_r,
      p_in           => out_p_word,
      R_IN           => out_reads_word,
      q_in           => out_q_word,
      H_IN           => out_hidden_word,
      y_out          => result_out
    );

  -- A start edge arms each stream. Stop at its last element independently.
  p_send_operands : process (clk, rst)
  begin

    if rst = '0' then
      sending_l   <= '0';
      sending_ll  <= '0';
      sending_ls  <= '0';
      sending_lx  <= '0';
      sending_nw  <= '0';
      sending_r   <= '0';
      sending_rl  <= '0';
      sending_rlm <= '0';
      sending_rlw <= '0';
      sending_rm  <= '0';
      sending_rml <= '0';
      sending_rn  <= '0';
      sending_rw  <= '0';
      sending_ryw <= '0';
      sending_s   <= '0';
      sending_sl  <= '0';
      sending_w   <= '0';
      sending_x   <= '0';
      sending_yl  <= '0';
    elsif rising_edge(clk) then
      if start_xi = '1' or start_ctrl = '1' or start_out = '1' then
        sending_l <= '1';
        send_l0   <= 0;
      else
        if sending_l = '1' then
          if send_l0 = last_l then
            send_l0   <= 0;
            sending_l <= '0';
          else
            send_l0 <= send_l0 + 1;
          end if;
        end if;
      end if;
      if start_ctrl = '1' then
        sending_ll <= '1';
        send_ll0   <= 0;
        send_ll1   <= 0;
      else
        if sending_ll = '1' then
          if send_ll1 = last_l then
            send_ll1 <= 0;
            if send_ll0 = last_l then
              send_ll0   <= 0;
              sending_ll <= '0';
            else
              send_ll0 <= send_ll0 + 1;
            end if;
          else
            send_ll1 <= send_ll1 + 1;
          end if;
        end if;
      end if;
      if start_ctrl = '1' then
        sending_ls <= '1';
        send_ls0   <= 0;
        send_ls1   <= 0;
      else
        if sending_ls = '1' then
          if send_ls1 = last_s then
            send_ls1 <= 0;
            if send_ls0 = last_l then
              send_ls0   <= 0;
              sending_ls <= '0';
            else
              send_ls0 <= send_ls0 + 1;
            end if;
          else
            send_ls1 <= send_ls1 + 1;
          end if;
        end if;
      end if;
      if start_ctrl = '1' then
        sending_lx <= '1';
        send_lx0   <= 0;
        send_lx1   <= 0;
      else
        if sending_lx = '1' then
          if send_lx1 = last_x then
            send_lx1 <= 0;
            if send_lx0 = last_l then
              send_lx0   <= 0;
              sending_lx <= '0';
            else
              send_lx0 <= send_lx0 + 1;
            end if;
          else
            send_lx1 <= send_lx1 + 1;
          end if;
        end if;
      end if;
      if start_erase = '1' or start_write = '1' or start_read = '1' or start_addr = '1' then
        sending_nw <= '1';
        send_nw0   <= 0;
        send_nw1   <= 0;
      else
        if sending_nw = '1' then
          if send_nw1 = last_w then
            send_nw1 <= 0;
            if send_nw0 = last_n then
              send_nw0   <= 0;
              sending_nw <= '0';
            else
              send_nw0 <= send_nw0 + 1;
            end if;
          else
            send_nw1 <= send_nw1 + 1;
          end if;
        end if;
      end if;
      if start_addr = '1' then
        sending_r <= '1';
        send_r0   <= 0;
      else
        if sending_r = '1' then
          if send_r0 = last_r then
            send_r0   <= 0;
            sending_r <= '0';
          else
            send_r0 <= send_r0 + 1;
          end if;
        end if;
      end if;
      if start_rho = '1' then
        sending_rl <= '1';
        send_rl0   <= 0;
        send_rl1   <= 0;
      else
        if sending_rl = '1' then
          if send_rl1 = last_l then
            send_rl1 <= 0;
            if send_rl0 = last_r then
              send_rl0   <= 0;
              sending_rl <= '0';
            else
              send_rl0 <= send_rl0 + 1;
            end if;
          else
            send_rl1 <= send_rl1 + 1;
          end if;
        end if;
      end if;
      if start_ctrl = '1' then
        sending_rlm <= '1';
        send_rlm0   <= 0;
        send_rlm1   <= 0;
        send_rlm2   <= 0;
      else
        if sending_rlm = '1' then
          if send_rlm2 = last_m then
            send_rlm2 <= 0;
            if send_rlm1 = last_l then
              send_rlm1 <= 0;
              if send_rlm0 = last_r then
                send_rlm0   <= 0;
                sending_rlm <= '0';
              else
                send_rlm0 <= send_rlm0 + 1;
              end if;
            else
              send_rlm1 <= send_rlm1 + 1;
            end if;
          else
            send_rlm2 <= send_rlm2 + 1;
          end if;
        end if;
      end if;
      if start_ctrl = '1' then
        sending_rlw <= '1';
        send_rlw0   <= 0;
        send_rlw1   <= 0;
        send_rlw2   <= 0;
      else
        if sending_rlw = '1' then
          if send_rlw2 = last_w then
            send_rlw2 <= 0;
            if send_rlw1 = last_l then
              send_rlw1 <= 0;
              if send_rlw0 = last_r then
                send_rlw0   <= 0;
                sending_rlw <= '0';
              else
                send_rlw0 <= send_rlw0 + 1;
              end if;
            else
              send_rlw1 <= send_rlw1 + 1;
            end if;
          else
            send_rlw2 <= send_rlw2 + 1;
          end if;
        end if;
      end if;
      if start_ctrl = '1' then
        sending_rm <= '1';
        send_rm0   <= 0;
        send_rm1   <= 0;
      else
        if sending_rm = '1' then
          if send_rm1 = last_m then
            send_rm1 <= 0;
            if send_rm0 = last_r then
              send_rm0   <= 0;
              sending_rm <= '0';
            else
              send_rm0 <= send_rm0 + 1;
            end if;
          else
            send_rm1 <= send_rm1 + 1;
          end if;
        end if;
      end if;
      if start_rho = '1' then
        sending_rml <= '1';
        send_rml0   <= 0;
        send_rml1   <= 0;
        send_rml2   <= 0;
      else
        if sending_rml = '1' then
          if send_rml2 = last_l then
            send_rml2 <= 0;
            if send_rml1 = last_m then
              send_rml1 <= 0;
              if send_rml0 = last_r then
                send_rml0   <= 0;
                sending_rml <= '0';
              else
                send_rml0 <= send_rml0 + 1;
              end if;
            else
              send_rml1 <= send_rml1 + 1;
            end if;
          else
            send_rml2 <= send_rml2 + 1;
          end if;
        end if;
      end if;
      if start_erase = '1' or start_write = '1' or start_read = '1' or start_addr = '1' then
        sending_rn <= '1';
        send_rn0   <= 0;
        send_rn1   <= 0;
      else
        if sending_rn = '1' then
          if send_rn1 = last_n then
            send_rn1 <= 0;
            if send_rn0 = last_r then
              send_rn0   <= 0;
              sending_rn <= '0';
            else
              send_rn0 <= send_rn0 + 1;
            end if;
          else
            send_rn1 <= send_rn1 + 1;
          end if;
        end if;
      end if;
      if start_addr = '1' or start_ctrl = '1' or start_out = '1' then
        sending_rw <= '1';
        send_rw0   <= 0;
        send_rw1   <= 0;
      else
        if sending_rw = '1' then
          if send_rw1 = last_w then
            send_rw1 <= 0;
            if send_rw0 = last_r then
              send_rw0   <= 0;
              sending_rw <= '0';
            else
              send_rw0 <= send_rw0 + 1;
            end if;
          else
            send_rw1 <= send_rw1 + 1;
          end if;
        end if;
      end if;
      if start_out = '1' then
        sending_ryw <= '1';
        send_ryw0   <= 0;
        send_ryw1   <= 0;
        send_ryw2   <= 0;
      else
        if sending_ryw = '1' then
          if send_ryw2 = last_w then
            send_ryw2 <= 0;
            if send_ryw1 = last_y then
              send_ryw1 <= 0;
              if send_ryw0 = last_r then
                send_ryw0   <= 0;
                sending_ryw <= '0';
              else
                send_ryw0 <= send_ryw0 + 1;
              end if;
            else
              send_ryw1 <= send_ryw1 + 1;
            end if;
          else
            send_ryw2 <= send_ryw2 + 1;
          end if;
        end if;
      end if;
      if start_ctrl = '1' then
        sending_s <= '1';
        send_s0   <= 0;
      else
        if sending_s = '1' then
          if send_s0 = last_s then
            send_s0   <= 0;
            sending_s <= '0';
          else
            send_s0 <= send_s0 + 1;
          end if;
        end if;
      end if;
      if start_xi = '1' then
        sending_sl <= '1';
        send_sl0   <= 0;
        send_sl1   <= 0;
      else
        if sending_sl = '1' then
          if send_sl1 = last_l then
            send_sl1 <= 0;
            if send_sl0 = last_s then
              send_sl0   <= 0;
              sending_sl <= '0';
            else
              send_sl0 <= send_sl0 + 1;
            end if;
          else
            send_sl1 <= send_sl1 + 1;
          end if;
        end if;
      end if;
      if start_erase = '1' or start_write = '1' then
        sending_w <= '1';
        send_w0   <= 0;
      else
        if sending_w = '1' then
          if send_w0 = last_w then
            send_w0   <= 0;
            sending_w <= '0';
          else
            send_w0 <= send_w0 + 1;
          end if;
        end if;
      end if;
      if start_ctrl = '1' then
        sending_x <= '1';
        send_x0   <= 0;
      else
        if sending_x = '1' then
          if send_x0 = last_x then
            send_x0   <= 0;
            sending_x <= '0';
          else
            send_x0 <= send_x0 + 1;
          end if;
        end if;
      end if;
      if start_out = '1' then
        sending_yl <= '1';
        send_yl0   <= 0;
        send_yl1   <= 0;
      else
        if sending_yl = '1' then
          if send_yl1 = last_l then
            send_yl1 <= 0;
            if send_yl0 = last_y then
              send_yl0   <= 0;
              sending_yl <= '0';
            else
              send_yl0 <= send_yl0 + 1;
            end if;
          else
            send_yl1 <= send_yl1 + 1;
          end if;
        end if;
      end if;
    end if;

  end process p_send_operands;

  -- Consume the final data word on the same rising edge as READY.
  p_capture_results : process (clk)
  begin

    if rising_edge(clk) then
      if start_ctrl = '1' then
        recv_l0 <= 0;
      else
        if valid_ctrl = '1' then
          hidden_ram(recv_l0) <= result_ctrl;
          if recv_l0 /= last_l then
            recv_l0 <= recv_l0 + 1;
          end if;
        end if;
      end if;
      if start_erase = '1' or start_write = '1' then
        recv_nw0 <= 0;
        recv_nw1 <= 0;
      else
        if valid_erase = '1' then
          memory_ram(recv_nw0 * 4 + recv_nw1) <= result_erase;
          if recv_nw1 = last_w then
            recv_nw1 <= 0;
            if recv_nw0 /= last_n then
              recv_nw0 <= recv_nw0 + 1;
            end if;
          else
            recv_nw1 <= recv_nw1 + 1;
          end if;
        end if;
        if valid_write = '1' then
          memory_ram(recv_nw0 * 4 + recv_nw1) <= result_write;
          if recv_nw1 = last_w then
            recv_nw1 <= 0;
            if recv_nw0 /= last_n then
              recv_nw0 <= recv_nw0 + 1;
            end if;
          else
            recv_nw1 <= recv_nw1 + 1;
          end if;
        end if;
      end if;
      if start_rho = '1' then
        recv_rm0 <= 0;
        recv_rm1 <= 0;
      else
        if valid_rho = '1' then
          rho_ram(recv_rm0 * 16 + recv_rm1) <= result_rho;
          if recv_rm1 = last_m then
            recv_rm1 <= 0;
            if recv_rm0 /= last_r then
              recv_rm0 <= recv_rm0 + 1;
            end if;
          else
            recv_rm1 <= recv_rm1 + 1;
          end if;
        end if;
      end if;
      if start_addr = '1' then
        recv_rn0 <= 0;
        recv_rn1 <= 0;
      else
        if valid_addr = '1' then
          weights_ram(recv_rn0 * 4 + recv_rn1) <= result_addr;
          if recv_rn1 = last_n then
            recv_rn1 <= 0;
            if recv_rn0 /= last_r then
              recv_rn0 <= recv_rn0 + 1;
            end if;
          else
            recv_rn1 <= recv_rn1 + 1;
          end if;
        end if;
      end if;
      if start_read = '1' then
        recv_rw0 <= 0;
        recv_rw1 <= 0;
      else
        if valid_read = '1' then
          reads_ram(recv_rw0 * 4 + recv_rw1) <= result_read;
          if recv_rw1 = last_w then
            recv_rw1 <= 0;
            if recv_rw0 /= last_r then
              recv_rw0 <= recv_rw0 + 1;
            end if;
          else
            recv_rw1 <= recv_rw1 + 1;
          end if;
        end if;
      end if;
      if start_xi = '1' then
        recv_s0 <= 0;
      else
        if valid_xi = '1' then
          xi_ram(recv_s0) <= result_xi;
          if recv_s0 /= last_s then
            recv_s0 <= recv_s0 + 1;
          end if;
        end if;
      end if;
    end if;

  end process p_capture_results;

  -- Handle the sequence frame.
  p_sequence_frame : process (clk, rst)
  begin

    if rst = '0' then
      state        <= STATE_IDLE;
      ready        <= '0';
      y_out_enable <= '0';
      y_out        <= x"0000000000000000";
      ctrl_rst     <= '0';
      step_idx     <= 1;
    elsif rising_edge(clk) then
      ready        <= '0';
      y_out_enable <= '0';

      case state is

        when STATE_IDLE =>

          if start = '1' and valid_sizes then
            ctrl_rst <= '0';
            step_idx <= 1;
            last_x   <= to_integer(unsigned(size_x_in)) - 1;
            last_y   <= to_integer(unsigned(size_y_in)) - 1;
            last_n   <= to_integer(unsigned(size_n_in)) - 1;
            last_w   <= to_integer(unsigned(size_w_in)) - 1;
            last_l   <= to_integer(unsigned(size_l_in)) - 1;
            last_r   <= to_integer(unsigned(size_r_in)) - 1;
            last_s   <= to_integer(unsigned(size_w_in)) * 2 - 1;
            last_m   <= to_integer(unsigned(size_n_in)) + to_integer(unsigned(size_w_in)) + 2;
            state    <= STATE_LOAD_FRAME;
          end if;

        when STATE_LOAD_FRAME =>

          if active = "000000000" then
            ctrl_rst <= '1';
            state    <= STATE_LAUNCH_XI;
          end if;

        when STATE_LAUNCH_XI =>

          state <= STATE_WAIT_XI;

        when STATE_WAIT_XI =>

          if ready_xi = '1' then
            state <= STATE_LAUNCH_RHO;
          end if;

        when STATE_LAUNCH_RHO =>

          state <= STATE_WAIT_RHO;

        when STATE_WAIT_RHO =>

          if ready_rho = '1' then
            state <= STATE_LAUNCH_ERASE;
          end if;

        when STATE_LAUNCH_ERASE =>

          state <= STATE_WAIT_ERASE;

        when STATE_WAIT_ERASE =>

          if ready_erase = '1' then
            state <= STATE_LAUNCH_WRITE;
          end if;

        when STATE_LAUNCH_WRITE =>

          state <= STATE_WAIT_WRITE;

        when STATE_WAIT_WRITE =>

          if ready_write = '1' then
            state <= STATE_LAUNCH_READ;
          end if;

        when STATE_LAUNCH_READ =>

          state <= STATE_WAIT_READ;

        when STATE_WAIT_READ =>

          if ready_read = '1' then
            -- New attention is only used on the following time step.
            if step_idx < SIZE_T - 1 then
              state <= STATE_LAUNCH_ADDR;
            else
              state <= STATE_LAUNCH_CTRL;
            end if;
          end if;

        when STATE_LAUNCH_ADDR =>

          state <= STATE_WAIT_ADDR;

        when STATE_WAIT_ADDR =>

          if ready_addr = '1' then
            state <= STATE_LAUNCH_CTRL;
          end if;

        when STATE_LAUNCH_CTRL =>

          state <= STATE_WAIT_CTRL;

        when STATE_WAIT_CTRL =>

          if ready_ctrl = '1' then
            if step_idx < SIZE_T - 1 then
              step_idx <= step_idx + 1;
              state    <= STATE_LAUNCH_XI;
            else
              state <= STATE_LAUNCH_OUT;
            end if;
          end if;

        when STATE_LAUNCH_OUT =>

          state <= STATE_WAIT_OUT;

        when STATE_WAIT_OUT =>

          if valid_out = '1' then
            y_out_enable <= '1';
            y_out        <= result_out;
          end if;
          if ready_out = '1' then
            ready <= '1';
            state <= STATE_IDLE;
          end if;

      end case;

    end if;

  end process p_sequence_frame;

end architecture accelerator_top_architecture;
