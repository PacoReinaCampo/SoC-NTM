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

entity accelerator_controller is
  generic (
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4;
    USE_LSTM : boolean := true
    );
  port (
    -- GLOBAL
    CLK : in std_logic;
    RST : in std_logic;

    -- CONTROL
    START : in  std_logic;
    READY : out std_logic;

    W_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    W_IN_X_ENABLE : in std_logic;       -- for x in 0 to X-1

    W_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    W_OUT_X_ENABLE : out std_logic;     -- for x in 0 to X-1

    K_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1 (read heads flow)
    K_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    K_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    K_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    K_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    K_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    D_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1 (read heads flow)
    D_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    D_IN_M_ENABLE : in std_logic;       -- for m in 0 to M-1

    D_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    D_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    D_OUT_M_ENABLE : out std_logic;     -- for m in 0 to M-1

    U_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    U_IN_P_ENABLE : in std_logic;       -- for p in 0 to L-1

    U_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    U_OUT_P_ENABLE : out std_logic;     -- for p in 0 to L-1

    V_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    V_IN_S_ENABLE : in std_logic;       -- for s in 0 to S-1

    V_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    V_OUT_S_ENABLE : out std_logic;     -- for s in 0 to S-1

    B_IN_ENABLE : in std_logic;         -- for l in 0 to L-1

    B_OUT_ENABLE : out std_logic;       -- for l in 0 to L-1

    X_IN_ENABLE : in std_logic;         -- for x in 0 to X-1

    X_OUT_ENABLE : out std_logic;       -- for x in 0 to X-1

    R_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1 (read heads flow)
    R_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    R_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    R_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    RHO_IN_I_ENABLE : in std_logic;     -- for i in 0 to R-1 (read heads flow)
    RHO_IN_M_ENABLE : in std_logic;     -- for m in 0 to M-1

    RHO_OUT_I_ENABLE : out std_logic;   -- for i in 0 to R-1 (read heads flow)
    RHO_OUT_M_ENABLE : out std_logic;   -- for m in 0 to M-1

    XI_IN_ENABLE : in std_logic;        -- for s in 0 to S-1

    XI_OUT_ENABLE : out std_logic;      -- for s in 0 to S-1

    H_IN_ENABLE : in std_logic;         -- for l in 0 to L-1

    H_OUT_ENABLE : out std_logic;       -- for l in 0 to L-1

    -- DATA
    SIZE_X_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_W_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_L_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_R_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_S_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_M_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);

    W_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    D_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    K_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    U_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    V_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    B_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    X_IN   : in std_logic_vector(DATA_SIZE-1 downto 0);
    R_IN   : in std_logic_vector(DATA_SIZE-1 downto 0);
    RHO_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    XI_IN  : in std_logic_vector(DATA_SIZE-1 downto 0);
    H_IN   : in std_logic_vector(DATA_SIZE-1 downto 0);

    H_OUT : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture accelerator_controller_architecture of accelerator_controller is

  -- The NTM supplies one set of W,K,D,V,U,B for every gate.
  -- FNN uses sigmoid(z). LSTM shares i=f=o=sigmoid(z) and uses a=tanh(z).
  -- Reset clears the cell state. Each START consumes one complete time step.
  subtype word_t is std_logic_vector(63 downto 0);
  type state_t is (
    IDLE, LOAD_INPUTS, BEGIN_ROW, INPUT_MAC, NEXT_INPUT,
    KEY_MAC, NEXT_KEY, DECODE_MAC, NEXT_DECODE, PROJECTION_MAC,
    NEXT_PROJECTION, RECURRENT_MAC, NEXT_RECURRENT, SAVE_ACTIVATION, ACTIVATE,
    REDUCE_ARG, POLYNOMIAL, COEFFICIENT, SQUARE_EXP, NEXT_SQUARE,
    DENOMINATOR, RECIPROCAL_INIT, REFINE, CORRECTION, NEW_ESTIMATE,
    CHECK_ESTIMATE, ACTIVATED, OFFSET_TANH, GATE_PRODUCT, NEXT_GATE,
    UPDATE_CELL, SAVE_CELL, PUBLISH, WAIT_MUL, WAIT_ADD
  );
  signal state, resume_state : state_t;
  signal active : std_logic_vector(10 downto 0);
  signal last_l : natural range 0 to 3;
  signal last_m : natural range 0 to 15;
  signal last_r : natural range 0 to 3;
  signal last_s : natural range 0 to 7;
  signal last_w : natural range 0 to 3;
  signal last_x : natural range 0 to 3;
  signal load_w0 : natural range 0 to 3;
  signal load_w1 : natural range 0 to 3;
  signal load_k0 : natural range 0 to 3;
  signal load_k1 : natural range 0 to 3;
  signal load_k2 : natural range 0 to 3;
  signal load_u0 : natural range 0 to 3;
  signal load_u1 : natural range 0 to 3;
  signal load_v0 : natural range 0 to 3;
  signal load_v1 : natural range 0 to 7;
  signal load_d0 : natural range 0 to 3;
  signal load_d1 : natural range 0 to 3;
  signal load_d2 : natural range 0 to 15;
  signal load_b0 : natural range 0 to 3;
  signal load_x0 : natural range 0 to 3;
  signal load_reads0 : natural range 0 to 3;
  signal load_reads1 : natural range 0 to 3;
  signal load_rho0 : natural range 0 to 3;
  signal load_rho1 : natural range 0 to 15;
  signal load_xi0 : natural range 0 to 7;
  signal load_hidden0 : natural range 0 to 3;
  signal head_idx, row_idx, col_idx, key_idx : natural range 0 to 3;
  signal m_idx : natural range 0 to 15;
  signal s_idx : natural range 0 to 7;
  signal decay, reciprocal, factor, reduced, preactivation, gate, retained : std_logic_vector(63 downto 0);
  signal power_idx : natural range 0 to 15;
  signal phase_idx : natural range 0 to 3;
  signal sign_q : std_logic;
  type words_4 is array (0 to 3) of word_t;
  signal b_ram, x_ram, hidden_ram, cell_ram : words_4;
  type words_8 is array (0 to 7) of word_t;
  signal xi_ram : words_8;
  type words_16 is array (0 to 15) of word_t;
  signal w_ram, u_ram, reads_ram : words_16;
  type words_32 is array (0 to 31) of word_t;
  signal v_ram : words_32;
  type words_64 is array (0 to 63) of word_t;
  signal k_ram, rho_ram : words_64;
  type words_256 is array (0 to 255) of word_t;
  signal d_ram : words_256;

  signal acc, left_arg, right_arg : std_logic_vector(63 downto 0);
  signal launch_add, launch_mul, accumulate : std_logic;
  signal sum_ready, product_ready : std_logic;
  signal sum, product : std_logic_vector(63 downto 0);
begin

  add_unit : entity work.accelerator_scalar_float_adder
    port map (
      CLK => CLK,
      RST => RST,
      START => launch_add,
      READY => sum_ready,
      OPERATION => '0',
      DATA_A_IN => left_arg,
      DATA_B_IN => right_arg,
      DATA_OUT => sum,
      OVERFLOW_OUT => open
    );

  mul_unit : entity work.accelerator_scalar_float_multiplier
    port map (
      CLK => CLK,
      RST => RST,
      START => launch_mul,
      READY => product_ready,
      DATA_A_IN => left_arg,
      DATA_B_IN => right_arg,
      DATA_OUT => product,
      OVERFLOW_OUT => open
    );

  -- Each bank accepts one word on its innermost enable. Outer enables mark boundaries.
  W_OUT_L_ENABLE <= active(0) when load_w1 = 0 else '0';
  W_OUT_X_ENABLE <= active(0);
  K_OUT_I_ENABLE <= active(1) when load_k1 = 0 and load_k2 = 0 else '0';
  K_OUT_L_ENABLE <= active(1) when load_k2 = 0 else '0';
  K_OUT_K_ENABLE <= active(1);
  U_OUT_L_ENABLE <= active(2) when load_u1 = 0 else '0';
  U_OUT_P_ENABLE <= active(2);
  V_OUT_L_ENABLE <= active(3) when load_v1 = 0 else '0';
  V_OUT_S_ENABLE <= active(3);
  D_OUT_I_ENABLE <= active(4) when load_d1 = 0 and load_d2 = 0 else '0';
  D_OUT_L_ENABLE <= active(4) when load_d2 = 0 else '0';
  D_OUT_M_ENABLE <= active(4);
  B_OUT_ENABLE <= active(5);
  X_OUT_ENABLE <= active(6);
  R_OUT_I_ENABLE <= active(7) when load_reads1 = 0 else '0';
  R_OUT_K_ENABLE <= active(7);
  RHO_OUT_I_ENABLE <= active(8) when load_rho1 = 0 else '0';
  RHO_OUT_M_ENABLE <= active(8);
  XI_OUT_ENABLE <= active(9);

  process(CLK)
  begin
    if rising_edge(CLK) then
      if active(0) = '1' and W_IN_X_ENABLE = '1' and (load_w1 /= 0 or W_IN_L_ENABLE = '1') then
        w_ram(load_w0 * 4 + load_w1) <= W_IN;
      end if;
      if active(1) = '1' and K_IN_K_ENABLE = '1' and (load_k1 /= 0 or load_k2 /= 0 or K_IN_I_ENABLE = '1') and (load_k2 /= 0 or K_IN_L_ENABLE = '1') then
        k_ram((load_k0 * 4 + load_k1) * 4 + load_k2) <= K_IN;
      end if;
      if active(2) = '1' and U_IN_P_ENABLE = '1' and (load_u1 /= 0 or U_IN_L_ENABLE = '1') then
        u_ram(load_u0 * 4 + load_u1) <= U_IN;
      end if;
      if active(3) = '1' and V_IN_S_ENABLE = '1' and (load_v1 /= 0 or V_IN_L_ENABLE = '1') then
        v_ram(load_v0 * 8 + load_v1) <= V_IN;
      end if;
      if active(4) = '1' and D_IN_M_ENABLE = '1' and (load_d1 /= 0 or load_d2 /= 0 or D_IN_I_ENABLE = '1') and (load_d2 /= 0 or D_IN_L_ENABLE = '1') then
        d_ram((load_d0 * 4 + load_d1) * 16 + load_d2) <= D_IN;
      end if;
      if active(5) = '1' and B_IN_ENABLE = '1' then
        b_ram(load_b0) <= B_IN;
      end if;
      if active(6) = '1' and X_IN_ENABLE = '1' then
        x_ram(load_x0) <= X_IN;
      end if;
      if active(7) = '1' and R_IN_K_ENABLE = '1' and (load_reads1 /= 0 or R_IN_I_ENABLE = '1') then
        reads_ram(load_reads0 * 4 + load_reads1) <= R_IN;
      end if;
      if active(8) = '1' and RHO_IN_M_ENABLE = '1' and (load_rho1 /= 0 or RHO_IN_I_ENABLE = '1') then
        rho_ram(load_rho0 * 16 + load_rho1) <= RHO_IN;
      end if;
      if active(9) = '1' and XI_IN_ENABLE = '1' then
        xi_ram(load_xi0) <= XI_IN;
      end if;
      if active(10) = '1' and H_IN_ENABLE = '1' then
        hidden_ram(load_hidden0) <= H_IN;
      end if;
    end if;
  end process;

  process(CLK, RST)
  begin
    if RST = '0' then
      state <= IDLE;
      active <= (others => '0');
      READY <= '0';
      launch_mul <= '0';
      launch_add <= '0';
      accumulate <= '0';
      H_OUT_ENABLE <= '0';
      H_OUT <= x"0000000000000000";
      gate <= x"0000000000000000";
      cell_ram(0) <= x"0000000000000000";
      cell_ram(1) <= x"0000000000000000";
      cell_ram(2) <= x"0000000000000000";
      cell_ram(3) <= x"0000000000000000";
    elsif rising_edge(CLK) then
      READY <= '0';
      launch_mul <= '0';
      launch_add <= '0';
      H_OUT_ENABLE <= '0';
      case state is
        when IDLE =>
          if START = '1' then
            last_l <= to_integer(unsigned(SIZE_L_IN)) - 1;
            last_m <= to_integer(unsigned(SIZE_M_IN)) - 1;
            last_r <= to_integer(unsigned(SIZE_R_IN)) - 1;
            last_s <= to_integer(unsigned(SIZE_S_IN)) - 1;
            last_w <= to_integer(unsigned(SIZE_W_IN)) - 1;
            last_x <= to_integer(unsigned(SIZE_X_IN)) - 1;
            active <= (others => '1');
            load_w0 <= 0;
            load_w1 <= 0;
            load_k0 <= 0;
            load_k1 <= 0;
            load_k2 <= 0;
            load_u0 <= 0;
            load_u1 <= 0;
            load_v0 <= 0;
            load_v1 <= 0;
            load_d0 <= 0;
            load_d1 <= 0;
            load_d2 <= 0;
            load_b0 <= 0;
            load_x0 <= 0;
            load_reads0 <= 0;
            load_reads1 <= 0;
            load_rho0 <= 0;
            load_rho1 <= 0;
            load_xi0 <= 0;
            load_hidden0 <= 0;
            head_idx <= 0;
            row_idx <= 0;
            col_idx <= 0;
            key_idx <= 0;
            m_idx <= 0;
            s_idx <= 0;
            acc <= x"0000000000000000";
            state <= LOAD_INPUTS;
          end if;
        when LOAD_INPUTS =>
          if active(0) = '1' and W_IN_X_ENABLE = '1' and (load_w1 /= 0 or W_IN_L_ENABLE = '1') then
            if load_w1 = last_x then
              load_w1 <= 0;
              if load_w0 = last_l then
                load_w0 <= 0;
                active(0) <= '0';
              else
                load_w0 <= load_w0 + 1;
              end if;
            else
              load_w1 <= load_w1 + 1;
            end if;
          end if;
          if active(1) = '1' and K_IN_K_ENABLE = '1' and (load_k1 /= 0 or load_k2 /= 0 or K_IN_I_ENABLE = '1') and (load_k2 /= 0 or K_IN_L_ENABLE = '1') then
            if load_k2 = last_w then
              load_k2 <= 0;
              if load_k1 = last_l then
                load_k1 <= 0;
                if load_k0 = last_r then
                  load_k0 <= 0;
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
          if active(2) = '1' and U_IN_P_ENABLE = '1' and (load_u1 /= 0 or U_IN_L_ENABLE = '1') then
            if load_u1 = last_l then
              load_u1 <= 0;
              if load_u0 = last_l then
                load_u0 <= 0;
                active(2) <= '0';
              else
                load_u0 <= load_u0 + 1;
              end if;
            else
              load_u1 <= load_u1 + 1;
            end if;
          end if;
          if active(3) = '1' and V_IN_S_ENABLE = '1' and (load_v1 /= 0 or V_IN_L_ENABLE = '1') then
            if load_v1 = last_s then
              load_v1 <= 0;
              if load_v0 = last_l then
                load_v0 <= 0;
                active(3) <= '0';
              else
                load_v0 <= load_v0 + 1;
              end if;
            else
              load_v1 <= load_v1 + 1;
            end if;
          end if;
          if active(4) = '1' and D_IN_M_ENABLE = '1' and (load_d1 /= 0 or load_d2 /= 0 or D_IN_I_ENABLE = '1') and (load_d2 /= 0 or D_IN_L_ENABLE = '1') then
            if load_d2 = last_m then
              load_d2 <= 0;
              if load_d1 = last_l then
                load_d1 <= 0;
                if load_d0 = last_r then
                  load_d0 <= 0;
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
          if active(5) = '1' and B_IN_ENABLE = '1' then
            if load_b0 = last_l then
              load_b0 <= 0;
              active(5) <= '0';
            else
              load_b0 <= load_b0 + 1;
            end if;
          end if;
          if active(6) = '1' and X_IN_ENABLE = '1' then
            if load_x0 = last_x then
              load_x0 <= 0;
              active(6) <= '0';
            else
              load_x0 <= load_x0 + 1;
            end if;
          end if;
          if active(7) = '1' and R_IN_K_ENABLE = '1' and (load_reads1 /= 0 or R_IN_I_ENABLE = '1') then
            if load_reads1 = last_w then
              load_reads1 <= 0;
              if load_reads0 = last_r then
                load_reads0 <= 0;
                active(7) <= '0';
              else
                load_reads0 <= load_reads0 + 1;
              end if;
            else
              load_reads1 <= load_reads1 + 1;
            end if;
          end if;
          if active(8) = '1' and RHO_IN_M_ENABLE = '1' and (load_rho1 /= 0 or RHO_IN_I_ENABLE = '1') then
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
          if active(9) = '1' and XI_IN_ENABLE = '1' then
            if load_xi0 = last_s then
              load_xi0 <= 0;
              active(9) <= '0';
            else
              load_xi0 <= load_xi0 + 1;
            end if;
          end if;
          if active(10) = '1' and H_IN_ENABLE = '1' then
            if load_hidden0 = last_l then
              load_hidden0 <= 0;
              active(10) <= '0';
            else
              load_hidden0 <= load_hidden0 + 1;
            end if;
          end if;
          if active = "00000000000" then
            state <= BEGIN_ROW;
          end if;
        when BEGIN_ROW =>
          acc <= b_ram(row_idx);
          state <= INPUT_MAC;
        when INPUT_MAC =>
          left_arg <= w_ram(row_idx * 4 + col_idx);
          right_arg <= x_ram(col_idx);
          launch_mul <= '1';
          resume_state <= NEXT_INPUT;
          state <= WAIT_MUL;
          accumulate <= '1';
        when NEXT_INPUT =>
          if col_idx = last_x then
            col_idx <= 0;
            state <= KEY_MAC;
          else
            col_idx <= col_idx + 1;
            state <= INPUT_MAC;
          end if;
        when KEY_MAC =>
          left_arg <= k_ram((head_idx * 4 + row_idx) * 4 + key_idx);
          right_arg <= reads_ram(head_idx * 4 + key_idx);
          launch_mul <= '1';
          resume_state <= NEXT_KEY;
          state <= WAIT_MUL;
          accumulate <= '1';
        when NEXT_KEY =>
          if key_idx = last_w then
            key_idx <= 0;
            state <= DECODE_MAC;
          else
            key_idx <= key_idx + 1;
            state <= KEY_MAC;
          end if;
        when DECODE_MAC =>
          left_arg <= d_ram((head_idx * 4 + row_idx) * 16 + m_idx);
          right_arg <= rho_ram(head_idx * 16 + m_idx);
          launch_mul <= '1';
          resume_state <= NEXT_DECODE;
          state <= WAIT_MUL;
          accumulate <= '1';
        when NEXT_DECODE =>
          if m_idx = last_m then
            m_idx <= 0;
            if head_idx = last_r then
              head_idx <= 0;
              state <= PROJECTION_MAC;
            else
              head_idx <= head_idx + 1;
              state <= KEY_MAC;
            end if;
          else
            m_idx <= m_idx + 1;
            state <= DECODE_MAC;
          end if;
        when PROJECTION_MAC =>
          left_arg <= v_ram(row_idx * 8 + s_idx);
          right_arg <= xi_ram(s_idx);
          launch_mul <= '1';
          resume_state <= NEXT_PROJECTION;
          state <= WAIT_MUL;
          accumulate <= '1';
        when NEXT_PROJECTION =>
          if s_idx = last_s then
            s_idx <= 0;
            state <= RECURRENT_MAC;
          else
            s_idx <= s_idx + 1;
            state <= PROJECTION_MAC;
          end if;
        when RECURRENT_MAC =>
          left_arg <= u_ram(row_idx * 4 + col_idx);
          right_arg <= hidden_ram(col_idx);
          launch_mul <= '1';
          resume_state <= NEXT_RECURRENT;
          state <= WAIT_MUL;
          accumulate <= '1';
        when NEXT_RECURRENT =>
          if col_idx = last_l then
            col_idx <= 0;
            state <= SAVE_ACTIVATION;
          else
            col_idx <= col_idx + 1;
            state <= RECURRENT_MAC;
          end if;
        when SAVE_ACTIVATION =>
          phase_idx <= 0;
          preactivation <= acc;
          state <= ACTIVATE;
        when ACTIVATE =>
          -- Stable logistic: exp(-abs(z)) by range reduction, Horner and squaring.
          sign_q <= acc(63);
          if unsigned(acc(62 downto 0)) = 0 then
            acc <= x"3FE0000000000000";
            state <= ACTIVATED;
          else
            if unsigned(acc(62 downto 0)) >= x"4087500000000000" then
              if acc(63) = '1' then
                acc <= x"0000000000000000";
              else
                acc <= x"3FF0000000000000";
              end if;
              state <= ACTIVATED;
            else
              left_arg <= '1' & acc(62 downto 0);
              right_arg <= x"3F50000000000000";
              launch_mul <= '1';
              resume_state <= REDUCE_ARG;
              state <= WAIT_MUL;
            end if;
          end if;
        when REDUCE_ARG =>
          reduced <= acc;
          acc <= x"3D6AE7F3E733B81F";
          power_idx <= 14;
          state <= POLYNOMIAL;
        when POLYNOMIAL =>
          left_arg <= acc;
          right_arg <= reduced;
          launch_mul <= '1';
          resume_state <= COEFFICIENT;
          state <= WAIT_MUL;
        when COEFFICIENT =>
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
          state <= WAIT_ADD;
          if power_idx = 0 then
            power_idx <= 9;
            resume_state <= SQUARE_EXP;
          else
            power_idx <= power_idx - 1;
            resume_state <= POLYNOMIAL;
          end if;
        when SQUARE_EXP =>
          left_arg <= acc;
          right_arg <= acc;
          launch_mul <= '1';
          resume_state <= NEXT_SQUARE;
          state <= WAIT_MUL;
        when NEXT_SQUARE =>
          if power_idx = 0 then
            state <= DENOMINATOR;
          else
            power_idx <= power_idx - 1;
            state <= SQUARE_EXP;
          end if;
        when DENOMINATOR =>
          decay <= acc;
          left_arg <= acc;
          right_arg <= x"3FF0000000000000";
          launch_add <= '1';
          resume_state <= RECIPROCAL_INIT;
          state <= WAIT_ADD;
        when RECIPROCAL_INIT =>
          -- Six Newton iterations for 1/d with d in [1,2].
          factor <= acc;
          reciprocal <= x"3FE0000000000000";
          power_idx <= 0;
          state <= REFINE;
        when REFINE =>
          left_arg <= factor;
          right_arg <= reciprocal;
          launch_mul <= '1';
          resume_state <= CORRECTION;
          state <= WAIT_MUL;
        when CORRECTION =>
          left_arg <= x"4000000000000000";
          right_arg <= (not acc(63)) & acc(62 downto 0);
          launch_add <= '1';
          resume_state <= NEW_ESTIMATE;
          state <= WAIT_ADD;
        when NEW_ESTIMATE =>
          left_arg <= acc;
          right_arg <= reciprocal;
          launch_mul <= '1';
          resume_state <= CHECK_ESTIMATE;
          state <= WAIT_MUL;
        when CHECK_ESTIMATE =>
          if power_idx = 5 then
            if sign_q = '1' then
              left_arg <= acc;
              right_arg <= decay;
              launch_mul <= '1';
              resume_state <= ACTIVATED;
              state <= WAIT_MUL;
            else
              state <= ACTIVATED;
            end if;
          else
            reciprocal <= acc;
            power_idx <= power_idx + 1;
            state <= REFINE;
          end if;
        when ACTIVATED =>
          if USE_LSTM then
            if phase_idx = 0 then
              gate <= acc;
              phase_idx <= phase_idx + 1;
              left_arg <= preactivation;
              right_arg <= x"4000000000000000";
              launch_mul <= '1';
              resume_state <= ACTIVATE;
              state <= WAIT_MUL;
            else
              -- tanh(x) = 2 sigmoid(2x) - 1.
              left_arg <= acc;
              right_arg <= x"4000000000000000";
              launch_mul <= '1';
              resume_state <= OFFSET_TANH;
              state <= WAIT_MUL;
            end if;
          else
            state <= PUBLISH;
          end if;
        when OFFSET_TANH =>
          left_arg <= acc;
          right_arg <= x"BFF0000000000000";
          launch_add <= '1';
          resume_state <= GATE_PRODUCT;
          state <= WAIT_ADD;
        when GATE_PRODUCT =>
          left_arg <= acc;
          right_arg <= gate;
          launch_mul <= '1';
          resume_state <= NEXT_GATE;
          state <= WAIT_MUL;
        when NEXT_GATE =>
          if phase_idx = 1 then
            retained <= acc;
            left_arg <= gate;
            right_arg <= cell_ram(row_idx);
            launch_mul <= '1';
            resume_state <= UPDATE_CELL;
            state <= WAIT_MUL;
          else
            state <= PUBLISH;
          end if;
        when UPDATE_CELL =>
          left_arg <= acc;
          right_arg <= retained;
          launch_add <= '1';
          resume_state <= SAVE_CELL;
          state <= WAIT_ADD;
        when SAVE_CELL =>
          cell_ram(row_idx) <= acc;
          phase_idx <= phase_idx + 1;
          left_arg <= acc;
          right_arg <= x"4000000000000000";
          launch_mul <= '1';
          resume_state <= ACTIVATE;
          state <= WAIT_MUL;
        when PUBLISH =>
          H_OUT_ENABLE <= '1';
          H_OUT <= acc;
          if row_idx = last_l then
            READY <= '1';
            state <= IDLE;
          else
            row_idx <= row_idx + 1;
            state <= BEGIN_ROW;
          end if;
        when WAIT_MUL =>
          if product_ready = '1' then
            if accumulate = '1' then
              accumulate <= '0';
              left_arg <= acc;
              right_arg <= product;
              launch_add <= '1';
              state <= WAIT_ADD;
            else
              acc <= product;
              state <= resume_state;
            end if;
          end if;
        when WAIT_ADD =>
          if sum_ready = '1' then
            acc <= sum;
            state <= resume_state;
          end if;
      end case;
    end if;
  end process;

end architecture;
