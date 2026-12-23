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

-- Control the controller operation through the START and READY handshake.

entity accelerator_controller is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4;
    USE_LSTM     : boolean := true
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
end entity accelerator_controller;

-- Internal datapath and control for the controller.

architecture accelerator_controller_architecture of accelerator_controller is

  -- The NTM supplies one set of W,K,D,V,U,B for every gate.
  -- FNN uses sigmoid(z). LSTM shares i=f=o=sigmoid(z) and uses a=tanh(z).
  -- Reset clears the cell state. Each START consumes one complete time step.

  subtype word_t is std_logic_vector(63 downto 0);

  -- Legal phases of the controller sequence.

  type state_t is (
    STATE_IDLE, STATE_LOAD_INPUTS, STATE_BEGIN_ROW, STATE_INPUT_MAC, STATE_NEXT_INPUT,
    STATE_KEY_MAC, STATE_NEXT_KEY, STATE_DECODE_MAC, STATE_NEXT_DECODE, STATE_PROJECTION_MAC,
    STATE_NEXT_PROJECTION, STATE_RECURRENT_MAC, STATE_NEXT_RECURRENT, STATE_SAVE_ACTIVATION, STATE_ACTIVATE,
    STATE_REDUCE_ARG, STATE_POLYNOMIAL, STATE_COEFFICIENT, STATE_SQUARE_EXP, STATE_NEXT_SQUARE,
    STATE_DENOMINATOR, STATE_RECIPROCAL_INIT, STATE_REFINE, STATE_CORRECTION, STATE_NEW_ESTIMATE,
    STATE_CHECK_ESTIMATE, STATE_ACTIVATED, STATE_OFFSET_TANH, STATE_GATE_PRODUCT, STATE_NEXT_GATE,
    STATE_UPDATE_CELL, STATE_SAVE_CELL, STATE_PUBLISH, STATE_WAIT_MUL, STATE_WAIT_ADD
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
  signal state         : state_t;
  signal resume_state  : state_t;
  signal active        : std_logic_vector(10 downto 0);
  signal last_l        : natural range 0 to 3;
  signal last_m        : natural range 0 to 15;
  signal last_r        : natural range 0 to 3;
  signal last_s        : natural range 0 to 7;
  signal last_w        : natural range 0 to 3;
  signal last_x        : natural range 0 to 3;
  signal load_w0       : natural range 0 to 3;
  signal load_w1       : natural range 0 to 3;
  signal load_k0       : natural range 0 to 3;
  signal load_k1       : natural range 0 to 3;
  signal load_k2       : natural range 0 to 3;
  signal load_u0       : natural range 0 to 3;
  signal load_u1       : natural range 0 to 3;
  signal load_v0       : natural range 0 to 3;
  signal load_v1       : natural range 0 to 7;
  signal load_d0       : natural range 0 to 3;
  signal load_d1       : natural range 0 to 3;
  signal load_d2       : natural range 0 to 15;
  signal load_b0       : natural range 0 to 3;
  signal load_x0       : natural range 0 to 3;
  signal load_reads0   : natural range 0 to 3;
  signal load_reads1   : natural range 0 to 3;
  signal load_rho0     : natural range 0 to 3;
  signal load_rho1     : natural range 0 to 15;
  signal load_xi0      : natural range 0 to 7;
  signal load_hidden0  : natural range 0 to 3;
  signal head_idx      : natural range 0 to 3;
  signal row_idx       : natural range 0 to 3;
  signal col_idx       : natural range 0 to 3;
  signal key_idx       : natural range 0 to 3;
  signal m_idx         : natural range 0 to 15;
  signal s_idx         : natural range 0 to 7;
  signal decay         : std_logic_vector(63 downto 0);
  signal reciprocal    : std_logic_vector(63 downto 0);
  signal factor        : std_logic_vector(63 downto 0);
  signal reduced       : std_logic_vector(63 downto 0);
  signal preactivation : std_logic_vector(63 downto 0);
  signal gate          : std_logic_vector(63 downto 0);
  signal retained      : std_logic_vector(63 downto 0);
  signal power_idx     : natural range 0 to 15;
  signal phase_idx     : natural range 0 to 3;
  signal sign_q        : std_logic;

  -- Working values for b ram.
  signal b_ram      : words_4_t;
  signal x_ram      : words_4_t;
  signal hidden_ram : words_4_t;
  signal cell_ram   : words_4_t;

  -- Local storage for xi ram.
  signal xi_ram : words_8_t;

  -- Working values for w ram.
  signal w_ram     : words_16_t;
  signal u_ram     : words_16_t;
  signal reads_ram : words_16_t;

  -- Local storage for v ram.
  signal v_ram : words_32_t;

  -- Working values for k ram.
  signal k_ram   : words_64_t;
  signal rho_ram : words_64_t;

  -- Local storage for d ram.
  signal d_ram : words_256_t;

  -- Working values for acc.
  signal acc           : std_logic_vector(63 downto 0);
  signal left_arg      : std_logic_vector(63 downto 0);
  signal right_arg     : std_logic_vector(63 downto 0);
  signal launch_add    : std_logic;
  signal launch_mul    : std_logic;
  signal accumulate    : std_logic;
  signal sum_ready     : std_logic;
  signal product_ready : std_logic;
  signal sum           : std_logic_vector(63 downto 0);
  signal product       : std_logic_vector(63 downto 0);

begin

  -- Connect the add unit to its local interface.
  u_add_unit : entity work.accelerator_scalar_float_adder
    port map (
      clk          => clk,
      rst          => rst,
      start        => launch_add,
      ready        => sum_ready,
      OPERATION    => '0',
      DATA_A_IN    => left_arg,
      DATA_B_IN    => right_arg,
      DATA_OUT     => sum,
      OVERFLOW_OUT => open
    );

  -- Connect the mul unit to its local interface.
  u_mul_unit : entity work.accelerator_scalar_float_multiplier
    port map (
      clk          => clk,
      rst          => rst,
      start        => launch_mul,
      ready        => product_ready,
      DATA_A_IN    => left_arg,
      DATA_B_IN    => right_arg,
      DATA_OUT     => product,
      OVERFLOW_OUT => open
    );

  -- Each bank accepts one word on its innermost enable. Outer enables mark boundaries.
  w_out_l_enable   <= active(0) when load_w1 = 0 else '0';
  w_out_x_enable   <= active(0);
  k_out_i_enable   <= active(1) when load_k1 = 0 and load_k2 = 0 else '0';
  k_out_l_enable   <= active(1) when load_k2 = 0 else '0';
  k_out_k_enable   <= active(1);
  u_out_l_enable   <= active(2) when load_u1 = 0 else '0';
  u_out_p_enable   <= active(2);
  v_out_l_enable   <= active(3) when load_v1 = 0 else '0';
  v_out_s_enable   <= active(3);
  d_out_i_enable   <= active(4) when load_d1 = 0 and load_d2 = 0 else '0';
  d_out_l_enable   <= active(4) when load_d2 = 0 else '0';
  d_out_m_enable   <= active(4);
  b_out_enable     <= active(5);
  x_out_enable     <= active(6);
  r_out_i_enable   <= active(7) when load_reads1 = 0 else '0';
  r_out_k_enable   <= active(7);
  rho_out_i_enable <= active(8) when load_rho1 = 0 else '0';
  rho_out_m_enable <= active(8);
  xi_out_enable    <= active(9);

  -- Capture incoming values for subsequent processing.
  p_store_inputs : process (clk)
  begin

    if rising_edge(clk) then
      if active(0) = '1' and w_in_x_enable = '1' and (load_w1 /= 0 or w_in_l_enable = '1') then
        w_ram(load_w0 * 4 + load_w1) <= w_in;
      end if;
      if active(1) = '1' and k_in_k_enable = '1' and (load_k1 /= 0 or load_k2 /= 0 or k_in_i_enable = '1') and (load_k2 /= 0 or k_in_l_enable = '1') then
        k_ram((load_k0 * 4 + load_k1) * 4 + load_k2) <= k_in;
      end if;
      if active(2) = '1' and u_in_p_enable = '1' and (load_u1 /= 0 or u_in_l_enable = '1') then
        u_ram(load_u0 * 4 + load_u1) <= u_in;
      end if;
      if active(3) = '1' and v_in_s_enable = '1' and (load_v1 /= 0 or v_in_l_enable = '1') then
        v_ram(load_v0 * 8 + load_v1) <= v_in;
      end if;
      if active(4) = '1' and d_in_m_enable = '1' and (load_d1 /= 0 or load_d2 /= 0 or d_in_i_enable = '1') and (load_d2 /= 0 or d_in_l_enable = '1') then
        d_ram((load_d0 * 4 + load_d1) * 16 + load_d2) <= d_in;
      end if;
      if active(5) = '1' and b_in_enable = '1' then
        b_ram(load_b0) <= b_in;
      end if;
      if active(6) = '1' and x_in_enable = '1' then
        x_ram(load_x0) <= x_in;
      end if;
      if active(7) = '1' and r_in_k_enable = '1' and (load_reads1 /= 0 or r_in_i_enable = '1') then
        reads_ram(load_reads0 * 4 + load_reads1) <= r_in;
      end if;
      if active(8) = '1' and rho_in_m_enable = '1' and (load_rho1 /= 0 or rho_in_i_enable = '1') then
        rho_ram(load_rho0 * 16 + load_rho1) <= rho_in;
      end if;
      if active(9) = '1' and xi_in_enable = '1' then
        xi_ram(load_xi0) <= xi_in;
      end if;
      if active(10) = '1' and h_in_enable = '1' then
        hidden_ram(load_hidden0) <= h_in;
      end if;
    end if;

  end process p_store_inputs;

  -- Sequence the controller operations.
  p_control : process (clk, rst)
  begin

    if rst = '0' then
      state        <= STATE_IDLE;
      active       <= (others => '0');
      ready        <= '0';
      launch_mul   <= '0';
      launch_add   <= '0';
      accumulate   <= '0';
      h_out_enable <= '0';
      h_out        <= x"0000000000000000";
      gate         <= x"0000000000000000";
      cell_ram(0)  <= x"0000000000000000";
      cell_ram(1)  <= x"0000000000000000";
      cell_ram(2)  <= x"0000000000000000";
      cell_ram(3)  <= x"0000000000000000";
    elsif rising_edge(clk) then
      ready        <= '0';
      launch_mul   <= '0';
      launch_add   <= '0';
      h_out_enable <= '0';

      case state is

        when STATE_IDLE =>

          if start = '1' then
            last_l       <= to_integer(unsigned(size_l_in)) - 1;
            last_m       <= to_integer(unsigned(size_m_in)) - 1;
            last_r       <= to_integer(unsigned(size_r_in)) - 1;
            last_s       <= to_integer(unsigned(size_s_in)) - 1;
            last_w       <= to_integer(unsigned(size_w_in)) - 1;
            last_x       <= to_integer(unsigned(size_x_in)) - 1;
            active       <= (others => '1');
            load_w0      <= 0;
            load_w1      <= 0;
            load_k0      <= 0;
            load_k1      <= 0;
            load_k2      <= 0;
            load_u0      <= 0;
            load_u1      <= 0;
            load_v0      <= 0;
            load_v1      <= 0;
            load_d0      <= 0;
            load_d1      <= 0;
            load_d2      <= 0;
            load_b0      <= 0;
            load_x0      <= 0;
            load_reads0  <= 0;
            load_reads1  <= 0;
            load_rho0    <= 0;
            load_rho1    <= 0;
            load_xi0     <= 0;
            load_hidden0 <= 0;
            head_idx     <= 0;
            row_idx      <= 0;
            col_idx      <= 0;
            key_idx      <= 0;
            m_idx        <= 0;
            s_idx        <= 0;
            acc          <= x"0000000000000000";
            state        <= STATE_LOAD_INPUTS;
          end if;

        when STATE_LOAD_INPUTS =>

          if active(0) = '1' and w_in_x_enable = '1' and (load_w1 /= 0 or w_in_l_enable = '1') then
            if load_w1 = last_x then
              load_w1 <= 0;
              if load_w0 = last_l then
                load_w0   <= 0;
                active(0) <= '0';
              else
                load_w0 <= load_w0 + 1;
              end if;
            else
              load_w1 <= load_w1 + 1;
            end if;
          end if;
          if active(1) = '1' and k_in_k_enable = '1' and (load_k1 /= 0 or load_k2 /= 0 or k_in_i_enable = '1') and (load_k2 /= 0 or k_in_l_enable = '1') then
            if load_k2 = last_w then
              load_k2 <= 0;
              if load_k1 = last_l then
                load_k1 <= 0;
                if load_k0 = last_r then
                  load_k0   <= 0;
                  active(1) <= '0';
                else
                  load_k0 <= load_k0 + 1;
                end if;
              else
                load_k1 <= load_k1 + 1;
              end if;
            else
              load_k2 <= load_k2 + 1;
            end if;
          end if;
          if active(2) = '1' and u_in_p_enable = '1' and (load_u1 /= 0 or u_in_l_enable = '1') then
            if load_u1 = last_l then
              load_u1 <= 0;
              if load_u0 = last_l then
                load_u0   <= 0;
                active(2) <= '0';
              else
                load_u0 <= load_u0 + 1;
              end if;
            else
              load_u1 <= load_u1 + 1;
            end if;
          end if;
          if active(3) = '1' and v_in_s_enable = '1' and (load_v1 /= 0 or v_in_l_enable = '1') then
            if load_v1 = last_s then
              load_v1 <= 0;
              if load_v0 = last_l then
                load_v0   <= 0;
                active(3) <= '0';
              else
                load_v0 <= load_v0 + 1;
              end if;
            else
              load_v1 <= load_v1 + 1;
            end if;
          end if;
          if active(4) = '1' and d_in_m_enable = '1' and (load_d1 /= 0 or load_d2 /= 0 or d_in_i_enable = '1') and (load_d2 /= 0 or d_in_l_enable = '1') then
            if load_d2 = last_m then
              load_d2 <= 0;
              if load_d1 = last_l then
                load_d1 <= 0;
                if load_d0 = last_r then
                  load_d0   <= 0;
                  active(4) <= '0';
                else
                  load_d0 <= load_d0 + 1;
                end if;
              else
                load_d1 <= load_d1 + 1;
              end if;
            else
              load_d2 <= load_d2 + 1;
            end if;
          end if;
          if active(5) = '1' and b_in_enable = '1' then
            if load_b0 = last_l then
              load_b0   <= 0;
              active(5) <= '0';
            else
              load_b0 <= load_b0 + 1;
            end if;
          end if;
          if active(6) = '1' and x_in_enable = '1' then
            if load_x0 = last_x then
              load_x0   <= 0;
              active(6) <= '0';
            else
              load_x0 <= load_x0 + 1;
            end if;
          end if;
          if active(7) = '1' and r_in_k_enable = '1' and (load_reads1 /= 0 or r_in_i_enable = '1') then
            if load_reads1 = last_w then
              load_reads1 <= 0;
              if load_reads0 = last_r then
                load_reads0 <= 0;
                active(7)   <= '0';
              else
                load_reads0 <= load_reads0 + 1;
              end if;
            else
              load_reads1 <= load_reads1 + 1;
            end if;
          end if;
          if active(8) = '1' and rho_in_m_enable = '1' and (load_rho1 /= 0 or rho_in_i_enable = '1') then
            if load_rho1 = last_m then
              load_rho1 <= 0;
              if load_rho0 = last_r then
                load_rho0 <= 0;
                active(8) <= '0';
              else
                load_rho0 <= load_rho0 + 1;
              end if;
            else
              load_rho1 <= load_rho1 + 1;
            end if;
          end if;
          if active(9) = '1' and xi_in_enable = '1' then
            if load_xi0 = last_s then
              load_xi0  <= 0;
              active(9) <= '0';
            else
              load_xi0 <= load_xi0 + 1;
            end if;
          end if;
          if active(10) = '1' and h_in_enable = '1' then
            if load_hidden0 = last_l then
              load_hidden0 <= 0;
              active(10)   <= '0';
            else
              load_hidden0 <= load_hidden0 + 1;
            end if;
          end if;
          if active = "00000000000" then
            state <= STATE_BEGIN_ROW;
          end if;

        when STATE_BEGIN_ROW =>

          acc   <= b_ram(row_idx);
          state <= STATE_INPUT_MAC;

        when STATE_INPUT_MAC =>

          left_arg     <= w_ram(row_idx * 4 + col_idx);
          right_arg    <= x_ram(col_idx);
          launch_mul   <= '1';
          resume_state <= STATE_NEXT_INPUT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_NEXT_INPUT =>

          if col_idx = last_x then
            col_idx <= 0;
            state   <= STATE_KEY_MAC;
          else
            col_idx <= col_idx + 1;
            state   <= STATE_INPUT_MAC;
          end if;

        when STATE_KEY_MAC =>

          left_arg     <= k_ram((head_idx * 4 + row_idx) * 4 + key_idx);
          right_arg    <= reads_ram(head_idx * 4 + key_idx);
          launch_mul   <= '1';
          resume_state <= STATE_NEXT_KEY;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_NEXT_KEY =>

          if key_idx = last_w then
            key_idx <= 0;
            state   <= STATE_DECODE_MAC;
          else
            key_idx <= key_idx + 1;
            state   <= STATE_KEY_MAC;
          end if;

        when STATE_DECODE_MAC =>

          left_arg     <= d_ram((head_idx * 4 + row_idx) * 16 + m_idx);
          right_arg    <= rho_ram(head_idx * 16 + m_idx);
          launch_mul   <= '1';
          resume_state <= STATE_NEXT_DECODE;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_NEXT_DECODE =>

          if m_idx = last_m then
            m_idx <= 0;
            if head_idx = last_r then
              head_idx <= 0;
              state    <= STATE_PROJECTION_MAC;
            else
              head_idx <= head_idx + 1;
              state    <= STATE_KEY_MAC;
            end if;
          else
            m_idx <= m_idx + 1;
            state <= STATE_DECODE_MAC;
          end if;

        when STATE_PROJECTION_MAC =>

          left_arg     <= v_ram(row_idx * 8 + s_idx);
          right_arg    <= xi_ram(s_idx);
          launch_mul   <= '1';
          resume_state <= STATE_NEXT_PROJECTION;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_NEXT_PROJECTION =>

          if s_idx = last_s then
            s_idx <= 0;
            state <= STATE_RECURRENT_MAC;
          else
            s_idx <= s_idx + 1;
            state <= STATE_PROJECTION_MAC;
          end if;

        when STATE_RECURRENT_MAC =>

          left_arg     <= u_ram(row_idx * 4 + col_idx);
          right_arg    <= hidden_ram(col_idx);
          launch_mul   <= '1';
          resume_state <= STATE_NEXT_RECURRENT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_NEXT_RECURRENT =>

          if col_idx = last_l then
            col_idx <= 0;
            state   <= STATE_SAVE_ACTIVATION;
          else
            col_idx <= col_idx + 1;
            state   <= STATE_RECURRENT_MAC;
          end if;

        when STATE_SAVE_ACTIVATION =>

          phase_idx     <= 0;
          preactivation <= acc;
          state         <= STATE_ACTIVATE;

        when STATE_ACTIVATE =>

          -- Stable logistic: exp(-abs(z)) by range reduction, Horner and squaring.
          sign_q <= acc(63);
          if unsigned(acc(62 downto 0)) = 0 then
            acc   <= x"3FE0000000000000";
            state <= STATE_ACTIVATED;
          else
            if unsigned(acc(62 downto 0)) >= x"4087500000000000" then
              if acc(63) = '1' then
                acc <= x"0000000000000000";
              else
                acc <= x"3FF0000000000000";
              end if;
              state <= STATE_ACTIVATED;
            else
              left_arg     <= '1' & acc(62 downto 0);
              right_arg    <= x"3F50000000000000";
              launch_mul   <= '1';
              resume_state <= STATE_REDUCE_ARG;
              state        <= STATE_WAIT_MUL;
            end if;
          end if;

        when STATE_REDUCE_ARG =>

          reduced   <= acc;
          acc       <= x"3D6AE7F3E733B81F";
          power_idx <= 14;
          state     <= STATE_POLYNOMIAL;

        when STATE_POLYNOMIAL =>

          left_arg     <= acc;
          right_arg    <= reduced;
          launch_mul   <= '1';
          resume_state <= STATE_COEFFICIENT;
          state        <= STATE_WAIT_MUL;

        when STATE_COEFFICIENT =>

          left_arg <= acc;

          case power_idx is

            when 14 => right_arg <= x"3DA93974A8C07C9D";

            when 13 => right_arg <= x"3DE6124613A86D09";

            when 12 => right_arg <= x"3E21EED8EFF8D898";

            when 11 => right_arg <= x"3E5AE64567F544E4";

            when 10 => right_arg <= x"3E927E4FB7789F5C";

            when 9 => right_arg <= x"3EC71DE3A556C734";

            when 8 => right_arg <= x"3EFA01A01A01A01A";

            when 7 => right_arg <= x"3F2A01A01A01A01A";

            when 6 => right_arg <= x"3F56C16C16C16C17";

            when 5 => right_arg <= x"3F81111111111111";

            when 4 => right_arg <= x"3FA5555555555555";

            when 3 => right_arg <= x"3FC5555555555555";

            when 2 => right_arg <= x"3FE0000000000000";

            when 1 => right_arg <= x"3FF0000000000000";

            when 0 => right_arg <= x"3FF0000000000000";

            when others => right_arg <= x"3FF0000000000000";

          end case;

          launch_add <= '1';
          state      <= STATE_WAIT_ADD;
          if power_idx = 0 then
            power_idx    <= 9;
            resume_state <= STATE_SQUARE_EXP;
          else
            power_idx    <= power_idx - 1;
            resume_state <= STATE_POLYNOMIAL;
          end if;

        when STATE_SQUARE_EXP =>

          left_arg     <= acc;
          right_arg    <= acc;
          launch_mul   <= '1';
          resume_state <= STATE_NEXT_SQUARE;
          state        <= STATE_WAIT_MUL;

        when STATE_NEXT_SQUARE =>

          if power_idx = 0 then
            state <= STATE_DENOMINATOR;
          else
            power_idx <= power_idx - 1;
            state     <= STATE_SQUARE_EXP;
          end if;

        when STATE_DENOMINATOR =>

          decay        <= acc;
          left_arg     <= acc;
          right_arg    <= x"3FF0000000000000";
          launch_add   <= '1';
          resume_state <= STATE_RECIPROCAL_INIT;
          state        <= STATE_WAIT_ADD;

        when STATE_RECIPROCAL_INIT =>

          -- Six Newton iterations for 1/d with d in [1,2].
          factor     <= acc;
          reciprocal <= x"3FE0000000000000";
          power_idx  <= 0;
          state      <= STATE_REFINE;

        when STATE_REFINE =>

          left_arg     <= factor;
          right_arg    <= reciprocal;
          launch_mul   <= '1';
          resume_state <= STATE_CORRECTION;
          state        <= STATE_WAIT_MUL;

        when STATE_CORRECTION =>

          left_arg     <= x"4000000000000000";
          right_arg    <= (not acc(63)) & acc(62 downto 0);
          launch_add   <= '1';
          resume_state <= STATE_NEW_ESTIMATE;
          state        <= STATE_WAIT_ADD;

        when STATE_NEW_ESTIMATE =>

          left_arg     <= acc;
          right_arg    <= reciprocal;
          launch_mul   <= '1';
          resume_state <= STATE_CHECK_ESTIMATE;
          state        <= STATE_WAIT_MUL;

        when STATE_CHECK_ESTIMATE =>

          if power_idx = 5 then
            if sign_q = '1' then
              left_arg     <= acc;
              right_arg    <= decay;
              launch_mul   <= '1';
              resume_state <= STATE_ACTIVATED;
              state        <= STATE_WAIT_MUL;
            else
              state <= STATE_ACTIVATED;
            end if;
          else
            reciprocal <= acc;
            power_idx  <= power_idx + 1;
            state      <= STATE_REFINE;
          end if;

        when STATE_ACTIVATED =>

          if USE_LSTM then
            if phase_idx = 0 then
              gate         <= acc;
              phase_idx    <= phase_idx + 1;
              left_arg     <= preactivation;
              right_arg    <= x"4000000000000000";
              launch_mul   <= '1';
              resume_state <= STATE_ACTIVATE;
              state        <= STATE_WAIT_MUL;
            else
              -- tanh(x) = 2 sigmoid(2x) - 1.
              left_arg     <= acc;
              right_arg    <= x"4000000000000000";
              launch_mul   <= '1';
              resume_state <= STATE_OFFSET_TANH;
              state        <= STATE_WAIT_MUL;
            end if;
          else
            state <= STATE_PUBLISH;
          end if;

        when STATE_OFFSET_TANH =>

          left_arg     <= acc;
          right_arg    <= x"BFF0000000000000";
          launch_add   <= '1';
          resume_state <= STATE_GATE_PRODUCT;
          state        <= STATE_WAIT_ADD;

        when STATE_GATE_PRODUCT =>

          left_arg     <= acc;
          right_arg    <= gate;
          launch_mul   <= '1';
          resume_state <= STATE_NEXT_GATE;
          state        <= STATE_WAIT_MUL;

        when STATE_NEXT_GATE =>

          if phase_idx = 1 then
            retained     <= acc;
            left_arg     <= gate;
            right_arg    <= cell_ram(row_idx);
            launch_mul   <= '1';
            resume_state <= STATE_UPDATE_CELL;
            state        <= STATE_WAIT_MUL;
          else
            state <= STATE_PUBLISH;
          end if;

        when STATE_UPDATE_CELL =>

          left_arg     <= acc;
          right_arg    <= retained;
          launch_add   <= '1';
          resume_state <= STATE_SAVE_CELL;
          state        <= STATE_WAIT_ADD;

        when STATE_SAVE_CELL =>

          cell_ram(row_idx) <= acc;
          phase_idx         <= phase_idx + 1;
          left_arg          <= acc;
          right_arg         <= x"4000000000000000";
          launch_mul        <= '1';
          resume_state      <= STATE_ACTIVATE;
          state             <= STATE_WAIT_MUL;

        when STATE_PUBLISH =>

          h_out_enable <= '1';
          h_out        <= acc;
          if row_idx = last_l then
            ready <= '1';
            state <= STATE_IDLE;
          else
            row_idx <= row_idx + 1;
            state   <= STATE_BEGIN_ROW;
          end if;

        when STATE_WAIT_MUL =>

          if product_ready = '1' then
            if accumulate = '1' then
              accumulate <= '0';
              left_arg   <= acc;
              right_arg  <= product;
              launch_add <= '1';
              state      <= STATE_WAIT_ADD;
            else
              acc   <= product;
              state <= resume_state;
            end if;
          end if;

        when STATE_WAIT_ADD =>

          if sum_ready = '1' then
            acc   <= sum;
            state <= resume_state;
          end if;

      end case;

    end if;

  end process p_control;

end architecture accelerator_controller_architecture;
