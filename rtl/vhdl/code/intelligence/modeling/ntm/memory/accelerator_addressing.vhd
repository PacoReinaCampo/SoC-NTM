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

entity accelerator_addressing is
  generic (
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
    );
  port (
    -- GLOBAL
    CLK : in std_logic;
    RST : in std_logic;

    -- CONTROL
    START : in  std_logic;
    READY : out std_logic;

    K_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1
    K_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    BETA_IN_ENABLE : in std_logic;      -- for i in 0 to R-1

    G_IN_ENABLE : in std_logic;         -- for i in 0 to R-1

    S_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1
    S_IN_J_ENABLE : in std_logic;       -- for j in 0 to N-1

    GAMMA_IN_ENABLE : in std_logic;     -- for i in 0 to R-1

    K_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1
    K_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    BETA_OUT_ENABLE : out std_logic;    -- for i in 0 to R-1

    G_OUT_ENABLE : out std_logic;       -- for i in 0 to R-1

    S_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1
    S_OUT_J_ENABLE : out std_logic;     -- for j in 0 to N-1

    GAMMA_OUT_ENABLE : out std_logic;   -- for i in 0 to R-1

    M_IN_J_ENABLE : in std_logic;       -- for j in 0 to N-1
    M_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    M_OUT_J_ENABLE : out std_logic;     -- for j in 0 to N-1
    M_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    W_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1
    W_IN_J_ENABLE : in std_logic;       -- for j in 0 to N-1

    W_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1
    W_OUT_J_ENABLE : out std_logic;     -- for j in 0 to N-1

    -- DATA
    SIZE_R_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_N_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_W_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);

    K_IN     : in std_logic_vector(DATA_SIZE-1 downto 0);
    BETA_IN  : in std_logic_vector(DATA_SIZE-1 downto 0);
    G_IN     : in std_logic_vector(DATA_SIZE-1 downto 0);
    S_IN     : in std_logic_vector(DATA_SIZE-1 downto 0);
    GAMMA_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    M_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    W_IN  : in  std_logic_vector(DATA_SIZE-1 downto 0);
    W_OUT : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture accelerator_addressing_architecture of accelerator_addressing is

  -- RHO = [gamma, shift[0:N], g, beta, key[0:W]].
  -- Cosine similarity, stable softmax, interpolation, causal convolution,
  -- sharpening and normalization are computed separately for each head.
  subtype word_t is std_logic_vector(63 downto 0);
  type state_t is (
    IDLE, LOAD_INPUTS, BEGIN_HEAD, UNIFORM, BEGIN_SLOT,
    DOT_MAC, DOT_NEXT, DOT_SAVE, KEY_MAC, KEY_NEXT,
    KEY_SAVE, ROW_MAC, ROW_NEXT, ROW_SAVE, SQRT_SEED,
    SQRT_SQUARE, SQRT_SCALE, SQRT_ERROR, SQRT_HALF, SQRT_REFINE,
    SQRT_CHECK, SCALE_SCORE, SAVE_SCORE, COMPARE_PEAK, NEXT_SCORE,
    SUBTRACT_PEAK, SOFTMAX_EXP, SOFTMAX_SUM, NEXT_EXP, SOFTMAX_INVERSE,
    BLEND_SCALE, BLEND_GAIN, BLEND_INIT, BLEND_PREVIOUS, BLEND_CONTENT,
    BLEND_NEXT, SHIFT_MAC, SHIFT_NEXT, SHARPEN, NORMALIZE_LOG,
    LOG_DOWN, LOG_UP, ADJUST_LOG, LOG_DIVISOR, LOG_NUMERATOR,
    LOG_DIVIDE, LOG_SQUARED, LOG_PREPARE, LOG_HORNER, LOG_COEFFICIENT,
    LOG_TERM, LOG_RESTORE, LOG_POWER, POWER_EXP, SUM_WEIGHTS,
    NEXT_WEIGHT, NORMALIZE_WEIGHTS, SAVE_GAIN, SCALE_WEIGHT, PUBLISH,
    INV_INIT, INV_NORMALIZE, INV_DOUBLE, INV_HALF, INV_ADJUST,
    REFINE, CORRECTION, NEW_ESTIMATE, CHECK_ESTIMATE, INV_RETURN,
    EXP_INIT, REDUCE_ARG, POLYNOMIAL, COEFFICIENT, SQUARE_EXP,
    NEXT_SQUARE, WAIT_MUL, WAIT_ADD
  );
  signal state, resume_state : state_t;
  signal active : std_logic_vector(6 downto 0);
  signal last_n : natural range 0 to 3;
  signal last_r : natural range 0 to 3;
  signal last_w : natural range 0 to 3;
  signal load_keys0 : natural range 0 to 3;
  signal load_keys1 : natural range 0 to 3;
  signal load_beta0 : natural range 0 to 3;
  signal load_gate0 : natural range 0 to 3;
  signal load_shift0 : natural range 0 to 3;
  signal load_shift1 : natural range 0 to 3;
  signal load_gamma0 : natural range 0 to 3;
  signal load_memory0 : natural range 0 to 3;
  signal load_memory1 : natural range 0 to 3;
  signal load_weights0 : natural range 0 to 3;
  signal load_weights1 : natural range 0 to 3;
  signal head_idx, row_idx, col_idx, key_idx : natural range 0 to 3;
  signal dot, norm_key, norm_row, inv_norm, peak, total, scalar, factor, reciprocal, reduced, log_offset, log_ratio, log_square : std_logic_vector(63 downto 0);
  signal power_idx : natural range 0 to 31;
  signal after_inv, after_exp : state_t;
  signal have_peak : std_logic;
  type words_4 is array (0 to 3) of word_t;
  signal beta_ram, gate_ram, gamma_ram, score_ram, blend_ram, weight_ram : words_4;
  type words_16 is array (0 to 15) of word_t;
  signal keys_ram, shift_ram, memory_ram, weights_ram : words_16;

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
  K_OUT_I_ENABLE <= active(0) when load_keys1 = 0 else '0';
  K_OUT_K_ENABLE <= active(0);
  BETA_OUT_ENABLE <= active(1);
  G_OUT_ENABLE <= active(2);
  S_OUT_I_ENABLE <= active(3) when load_shift1 = 0 else '0';
  S_OUT_J_ENABLE <= active(3);
  GAMMA_OUT_ENABLE <= active(4);
  M_OUT_J_ENABLE <= active(5) when load_memory1 = 0 else '0';
  M_OUT_K_ENABLE <= active(5);

  process(CLK)
  begin
    if rising_edge(CLK) then
      if active(0) = '1' and K_IN_K_ENABLE = '1' and (load_keys1 /= 0 or K_IN_I_ENABLE = '1') then
        keys_ram(load_keys0 * 4 + load_keys1) <= K_IN;
      end if;
      if active(1) = '1' and BETA_IN_ENABLE = '1' then
        beta_ram(load_beta0) <= BETA_IN;
      end if;
      if active(2) = '1' and G_IN_ENABLE = '1' then
        gate_ram(load_gate0) <= G_IN;
      end if;
      if active(3) = '1' and S_IN_J_ENABLE = '1' and (load_shift1 /= 0 or S_IN_I_ENABLE = '1') then
        shift_ram(load_shift0 * 4 + load_shift1) <= S_IN;
      end if;
      if active(4) = '1' and GAMMA_IN_ENABLE = '1' then
        gamma_ram(load_gamma0) <= GAMMA_IN;
      end if;
      if active(5) = '1' and M_IN_K_ENABLE = '1' and (load_memory1 /= 0 or M_IN_J_ENABLE = '1') then
        memory_ram(load_memory0 * 4 + load_memory1) <= M_IN;
      end if;
      if active(6) = '1' and W_IN_J_ENABLE = '1' and (load_weights1 /= 0 or W_IN_I_ENABLE = '1') then
        weights_ram(load_weights0 * 4 + load_weights1) <= W_IN;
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
      W_OUT_I_ENABLE <= '0';
      W_OUT_J_ENABLE <= '0';
      W_OUT <= x"0000000000000000";
    elsif rising_edge(CLK) then
      READY <= '0';
      launch_mul <= '0';
      launch_add <= '0';
      W_OUT_I_ENABLE <= '0';
      W_OUT_J_ENABLE <= '0';
      case state is
        when IDLE =>
          if START = '1' then
            last_n <= to_integer(unsigned(SIZE_N_IN)) - 1;
            last_r <= to_integer(unsigned(SIZE_R_IN)) - 1;
            last_w <= to_integer(unsigned(SIZE_W_IN)) - 1;
            active <= (others => '1');
            load_keys0 <= 0;
            load_keys1 <= 0;
            load_beta0 <= 0;
            load_gate0 <= 0;
            load_shift0 <= 0;
            load_shift1 <= 0;
            load_gamma0 <= 0;
            load_memory0 <= 0;
            load_memory1 <= 0;
            load_weights0 <= 0;
            load_weights1 <= 0;
            head_idx <= 0;
            row_idx <= 0;
            col_idx <= 0;
            key_idx <= 0;
            acc <= x"0000000000000000";
            state <= LOAD_INPUTS;
          end if;
        when LOAD_INPUTS =>
          if active(0) = '1' and K_IN_K_ENABLE = '1' and (load_keys1 /= 0 or K_IN_I_ENABLE = '1') then
            if load_keys1 = last_w then
              load_keys1 <= 0;
              if load_keys0 = last_r then
                load_keys0 <= 0;
                active(0) <= '0';
              else
                load_keys0 <= load_keys0 + 1;
              end if;
            else
              load_keys1 <= load_keys1 + 1;
            end if;
          end if;
          if active(1) = '1' and BETA_IN_ENABLE = '1' then
            if load_beta0 = last_r then
              load_beta0 <= 0;
              active(1) <= '0';
            else
              load_beta0 <= load_beta0 + 1;
            end if;
          end if;
          if active(2) = '1' and G_IN_ENABLE = '1' then
            if load_gate0 = last_r then
              load_gate0 <= 0;
              active(2) <= '0';
            else
              load_gate0 <= load_gate0 + 1;
            end if;
          end if;
          if active(3) = '1' and S_IN_J_ENABLE = '1' and (load_shift1 /= 0 or S_IN_I_ENABLE = '1') then
            if load_shift1 = last_n then
              load_shift1 <= 0;
              if load_shift0 = last_r then
                load_shift0 <= 0;
                active(3) <= '0';
              else
                load_shift0 <= load_shift0 + 1;
              end if;
            else
              load_shift1 <= load_shift1 + 1;
            end if;
          end if;
          if active(4) = '1' and GAMMA_IN_ENABLE = '1' then
            if load_gamma0 = last_r then
              load_gamma0 <= 0;
              active(4) <= '0';
            else
              load_gamma0 <= load_gamma0 + 1;
            end if;
          end if;
          if active(5) = '1' and M_IN_K_ENABLE = '1' and (load_memory1 /= 0 or M_IN_J_ENABLE = '1') then
            if load_memory1 = last_w then
              load_memory1 <= 0;
              if load_memory0 = last_n then
                load_memory0 <= 0;
                active(5) <= '0';
              else
                load_memory0 <= load_memory0 + 1;
              end if;
            else
              load_memory1 <= load_memory1 + 1;
            end if;
          end if;
          if active(6) = '1' and W_IN_J_ENABLE = '1' and (load_weights1 /= 0 or W_IN_I_ENABLE = '1') then
            if load_weights1 = last_n then
              load_weights1 <= 0;
              if load_weights0 = last_r then
                load_weights0 <= 0;
                active(6) <= '0';
              else
                load_weights0 <= load_weights0 + 1;
              end if;
            else
              load_weights1 <= load_weights1 + 1;
            end if;
          end if;
          if active = "0000000" then
            state <= BEGIN_HEAD;
          end if;
        when BEGIN_HEAD =>
          have_peak <= '0';
          total <= x"0000000000000000";
          -- gamma=0 gives equal weights even for zero keys and empty memory.
          if unsigned(gamma_ram(head_idx)(62 downto 0)) = 0 then
            state <= UNIFORM;
          else
            state <= BEGIN_SLOT;
          end if;
        when UNIFORM =>
          case last_n is
            when 0 => acc <= x"3FF0000000000000";
            when 1 => acc <= x"3FE0000000000000";
            when 2 => acc <= x"3FD5555555555555";
            when others => acc <= x"3FD0000000000000";
          end case;
          state <= PUBLISH;
        when BEGIN_SLOT =>
          acc <= x"0000000000000000";
          state <= DOT_MAC;
        when DOT_MAC =>
          left_arg <= keys_ram(head_idx * 4 + key_idx);
          right_arg <= memory_ram(row_idx * 4 + key_idx);
          launch_mul <= '1';
          resume_state <= DOT_NEXT;
          state <= WAIT_MUL;
          accumulate <= '1';
        when DOT_NEXT =>
          if key_idx = last_w then
            key_idx <= 0;
            state <= DOT_SAVE;
          else
            key_idx <= key_idx + 1;
            state <= DOT_MAC;
          end if;
        when DOT_SAVE =>
          dot <= acc;
          acc <= x"0000000000000000";
          state <= KEY_MAC;
        when KEY_MAC =>
          left_arg <= keys_ram(head_idx * 4 + key_idx);
          right_arg <= keys_ram(head_idx * 4 + key_idx);
          launch_mul <= '1';
          resume_state <= KEY_NEXT;
          state <= WAIT_MUL;
          accumulate <= '1';
        when KEY_NEXT =>
          if key_idx = last_w then
            key_idx <= 0;
            state <= KEY_SAVE;
          else
            key_idx <= key_idx + 1;
            state <= KEY_MAC;
          end if;
        when KEY_SAVE =>
          norm_key <= acc;
          acc <= x"0000000000000000";
          state <= ROW_MAC;
        when ROW_MAC =>
          left_arg <= memory_ram(row_idx * 4 + key_idx);
          right_arg <= memory_ram(row_idx * 4 + key_idx);
          launch_mul <= '1';
          resume_state <= ROW_NEXT;
          state <= WAIT_MUL;
          accumulate <= '1';
        when ROW_NEXT =>
          if key_idx = last_w then
            key_idx <= 0;
            state <= ROW_SAVE;
          else
            key_idx <= key_idx + 1;
            state <= ROW_MAC;
          end if;
        when ROW_SAVE =>
          if unsigned(acc(62 downto 0)) = 0 or unsigned(norm_key(62 downto 0)) = 0 or unsigned(dot(62 downto 0)) = 0 then
            acc <= x"0000000000000000";
            state <= SAVE_SCORE;
          else
            left_arg <= acc;
            right_arg <= norm_key;
            launch_mul <= '1';
            resume_state <= SQRT_SEED;
            state <= WAIT_MUL;
          end if;
        when SQRT_SEED =>
          -- Inverse square root seed followed by six Newton refinements.
          norm_row <= acc;
          inv_norm <= std_logic_vector(unsigned'(x"5FE6EB50C7B537A9") - shift_right(unsigned(acc), 1));
          power_idx <= 0;
          state <= SQRT_SQUARE;
        when SQRT_SQUARE =>
          left_arg <= inv_norm;
          right_arg <= inv_norm;
          launch_mul <= '1';
          resume_state <= SQRT_SCALE;
          state <= WAIT_MUL;
        when SQRT_SCALE =>
          left_arg <= acc;
          right_arg <= norm_row;
          launch_mul <= '1';
          resume_state <= SQRT_ERROR;
          state <= WAIT_MUL;
        when SQRT_ERROR =>
          left_arg <= x"4008000000000000";
          right_arg <= (not acc(63)) & acc(62 downto 0);
          launch_add <= '1';
          resume_state <= SQRT_HALF;
          state <= WAIT_ADD;
        when SQRT_HALF =>
          left_arg <= acc;
          right_arg <= x"3FE0000000000000";
          launch_mul <= '1';
          resume_state <= SQRT_REFINE;
          state <= WAIT_MUL;
        when SQRT_REFINE =>
          left_arg <= acc;
          right_arg <= inv_norm;
          launch_mul <= '1';
          resume_state <= SQRT_CHECK;
          state <= WAIT_MUL;
        when SQRT_CHECK =>
          if power_idx = 5 then
            left_arg <= acc;
            right_arg <= dot;
            launch_mul <= '1';
            resume_state <= SCALE_SCORE;
            state <= WAIT_MUL;
          else
            inv_norm <= acc;
            power_idx <= power_idx + 1;
            state <= SQRT_SQUARE;
          end if;
        when SCALE_SCORE =>
          left_arg <= acc;
          right_arg <= beta_ram(head_idx);
          launch_mul <= '1';
          resume_state <= SAVE_SCORE;
          state <= WAIT_MUL;
        when SAVE_SCORE =>
          score_ram(row_idx) <= acc;
          if have_peak = '0' then
            peak <= acc;
            have_peak <= '1';
            state <= NEXT_SCORE;
          else
            left_arg <= acc;
            right_arg <= (not peak(63)) & peak(62 downto 0);
            launch_add <= '1';
            resume_state <= COMPARE_PEAK;
            state <= WAIT_ADD;
          end if;
        when COMPARE_PEAK =>
          if acc(63) = '0' then
            peak <= score_ram(row_idx);
          end if;
          state <= NEXT_SCORE;
        when NEXT_SCORE =>
          if row_idx = last_n then
            row_idx <= 0;
            state <= SUBTRACT_PEAK;
          else
            row_idx <= row_idx + 1;
            state <= BEGIN_SLOT;
          end if;
        when SUBTRACT_PEAK =>
          left_arg <= score_ram(row_idx);
          right_arg <= (not peak(63)) & peak(62 downto 0);
          launch_add <= '1';
          resume_state <= SOFTMAX_EXP;
          state <= WAIT_ADD;
        when SOFTMAX_EXP =>
          after_exp <= SOFTMAX_SUM;
          state <= EXP_INIT;
        when SOFTMAX_SUM =>
          score_ram(row_idx) <= acc;
          left_arg <= total;
          right_arg <= acc;
          launch_add <= '1';
          resume_state <= NEXT_EXP;
          state <= WAIT_ADD;
        when NEXT_EXP =>
          total <= acc;
          if row_idx = last_n then
            row_idx <= 0;
            state <= SOFTMAX_INVERSE;
          else
            row_idx <= row_idx + 1;
            state <= SUBTRACT_PEAK;
          end if;
        when SOFTMAX_INVERSE =>
          factor <= total;
          after_inv <= BLEND_SCALE;
          state <= INV_INIT;
        when BLEND_SCALE =>
          left_arg <= acc;
          right_arg <= gate_ram(head_idx);
          launch_mul <= '1';
          resume_state <= BLEND_GAIN;
          state <= WAIT_MUL;
        when BLEND_GAIN =>
          scalar <= acc;
          left_arg <= x"3FF0000000000000";
          right_arg <= (not gate_ram(head_idx)(63)) & gate_ram(head_idx)(62 downto 0);
          launch_add <= '1';
          resume_state <= BLEND_INIT;
          state <= WAIT_ADD;
        when BLEND_INIT =>
          factor <= acc;
          state <= BLEND_PREVIOUS;
        when BLEND_PREVIOUS =>
          left_arg <= weights_ram(head_idx * 4 + row_idx);
          right_arg <= factor;
          launch_mul <= '1';
          resume_state <= BLEND_CONTENT;
          state <= WAIT_MUL;
        when BLEND_CONTENT =>
          left_arg <= scalar;
          right_arg <= score_ram(row_idx);
          launch_mul <= '1';
          resume_state <= BLEND_NEXT;
          state <= WAIT_MUL;
          accumulate <= '1';
        when BLEND_NEXT =>
          blend_ram(row_idx) <= acc;
          acc <= x"0000000000000000";
          total <= x"0000000000000000";
          if row_idx = last_n then
            row_idx <= 0;
            state <= SHIFT_MAC;
          else
            row_idx <= row_idx + 1;
            state <= BLEND_PREVIOUS;
          end if;
        when SHIFT_MAC =>
          left_arg <= blend_ram(col_idx);
          right_arg <= shift_ram(head_idx * 4 + (row_idx - col_idx));
          launch_mul <= '1';
          resume_state <= SHIFT_NEXT;
          state <= WAIT_MUL;
          accumulate <= '1';
        when SHIFT_NEXT =>
          if col_idx = row_idx then
            col_idx <= 0;
            state <= SHARPEN;
          else
            col_idx <= col_idx + 1;
            state <= SHIFT_MAC;
          end if;
        when SHARPEN =>
          -- For positive bases, x**gamma = exp(gamma * log(x)).
          if unsigned(acc(62 downto 0)) = 0 or gamma_ram(head_idx) = x"3FF0000000000000" then
            state <= SUM_WEIGHTS;
          else
            if gamma_ram(head_idx) = x"4000000000000000" then
              left_arg <= acc;
              right_arg <= acc;
              launch_mul <= '1';
              resume_state <= SUM_WEIGHTS;
              state <= WAIT_MUL;
            else
              if acc(63) = '1' then
                acc <= x"0000000000000000";
                state <= SUM_WEIGHTS;
              else
                log_offset <= x"0000000000000000";
                state <= NORMALIZE_LOG;
              end if;
            end if;
          end if;
        when NORMALIZE_LOG =>
          -- A non-finite intermediate cannot be normalized by repeated scaling.
          if acc(62 downto 52) = "11111111111" then
            acc <= x"0000000000000000";
            state <= SUM_WEIGHTS;
          else
            -- Reduce to [1,2), then use log(x) = 2 atanh((x-1)/(x+1)).
            if unsigned(acc(62 downto 0)) < x"3FF0000000000000" then
              left_arg <= acc;
              right_arg <= x"4000000000000000";
              launch_mul <= '1';
              resume_state <= LOG_DOWN;
              state <= WAIT_MUL;
            else
              if unsigned(acc(62 downto 0)) >= x"4000000000000000" then
                left_arg <= acc;
                right_arg <= x"3FE0000000000000";
                launch_mul <= '1';
                resume_state <= LOG_UP;
                state <= WAIT_MUL;
              else
                scalar <= acc;
                left_arg <= acc;
                right_arg <= x"3FF0000000000000";
                launch_add <= '1';
                resume_state <= LOG_DIVISOR;
                state <= WAIT_ADD;
              end if;
            end if;
          end if;
        when LOG_DOWN =>
          scalar <= acc;
          left_arg <= log_offset;
          right_arg <= x"BFE62E42FEFA39EF";
          launch_add <= '1';
          resume_state <= ADJUST_LOG;
          state <= WAIT_ADD;
        when LOG_UP =>
          scalar <= acc;
          left_arg <= log_offset;
          right_arg <= x"3FE62E42FEFA39EF";
          launch_add <= '1';
          resume_state <= ADJUST_LOG;
          state <= WAIT_ADD;
        when ADJUST_LOG =>
          log_offset <= acc;
          acc <= scalar;
          state <= NORMALIZE_LOG;
        when LOG_DIVISOR =>
          factor <= acc;
          after_inv <= LOG_NUMERATOR;
          state <= INV_INIT;
        when LOG_NUMERATOR =>
          factor <= acc;
          left_arg <= scalar;
          right_arg <= x"BFF0000000000000";
          launch_add <= '1';
          resume_state <= LOG_DIVIDE;
          state <= WAIT_ADD;
        when LOG_DIVIDE =>
          left_arg <= acc;
          right_arg <= factor;
          launch_mul <= '1';
          resume_state <= LOG_SQUARED;
          state <= WAIT_MUL;
        when LOG_SQUARED =>
          log_ratio <= acc;
          left_arg <= acc;
          right_arg <= acc;
          launch_mul <= '1';
          resume_state <= LOG_PREPARE;
          state <= WAIT_MUL;
        when LOG_PREPARE =>
          log_square <= acc;
          acc <= x"3FAD41D41D41D41D";
          power_idx <= 16;
          state <= LOG_HORNER;
        when LOG_HORNER =>
          left_arg <= acc;
          right_arg <= log_square;
          launch_mul <= '1';
          resume_state <= LOG_COEFFICIENT;
          state <= WAIT_MUL;
        when LOG_COEFFICIENT =>
          left_arg <= acc;
          case power_idx is
            when 16 => right_arg <= x"3FAF07C1F07C1F08";
            when 15 => right_arg <= x"3FB0842108421084";
            when 14 => right_arg <= x"3FB1A7B9611A7B96";
            when 13 => right_arg <= x"3FB2F684BDA12F68";
            when 12 => right_arg <= x"3FB47AE147AE147B";
            when 11 => right_arg <= x"3FB642C8590B2164";
            when 10 => right_arg <= x"3FB8618618618618";
            when 9 => right_arg <= x"3FBAF286BCA1AF28";
            when 8 => right_arg <= x"3FBE1E1E1E1E1E1E";
            when 7 => right_arg <= x"3FC1111111111111";
            when 6 => right_arg <= x"3FC3B13B13B13B14";
            when 5 => right_arg <= x"3FC745D1745D1746";
            when 4 => right_arg <= x"3FCC71C71C71C71C";
            when 3 => right_arg <= x"3FD2492492492492";
            when 2 => right_arg <= x"3FD999999999999A";
            when 1 => right_arg <= x"3FE5555555555555";
            when 0 => right_arg <= x"4000000000000000";
            when others => right_arg <= x"4000000000000000";
          end case;
          launch_add <= '1';
          state <= WAIT_ADD;
          if power_idx = 0 then
            resume_state <= LOG_TERM;
          else
            power_idx <= power_idx - 1;
            resume_state <= LOG_HORNER;
          end if;
        when LOG_TERM =>
          left_arg <= acc;
          right_arg <= log_ratio;
          launch_mul <= '1';
          resume_state <= LOG_RESTORE;
          state <= WAIT_MUL;
        when LOG_RESTORE =>
          left_arg <= acc;
          right_arg <= log_offset;
          launch_add <= '1';
          resume_state <= LOG_POWER;
          state <= WAIT_ADD;
        when LOG_POWER =>
          left_arg <= acc;
          right_arg <= gamma_ram(head_idx);
          launch_mul <= '1';
          resume_state <= POWER_EXP;
          state <= WAIT_MUL;
        when POWER_EXP =>
          after_exp <= SUM_WEIGHTS;
          state <= EXP_INIT;
        when SUM_WEIGHTS =>
          weight_ram(row_idx) <= acc;
          left_arg <= total;
          right_arg <= acc;
          launch_add <= '1';
          resume_state <= NEXT_WEIGHT;
          state <= WAIT_ADD;
        when NEXT_WEIGHT =>
          total <= acc;
          acc <= x"0000000000000000";
          if row_idx = last_n then
            row_idx <= 0;
            state <= NORMALIZE_WEIGHTS;
          else
            row_idx <= row_idx + 1;
            state <= SHIFT_MAC;
          end if;
        when NORMALIZE_WEIGHTS =>
          if unsigned(total(62 downto 0)) = 0 then
            scalar <= x"0000000000000000";
            state <= SCALE_WEIGHT;
          else
            factor <= total;
            after_inv <= SAVE_GAIN;
            state <= INV_INIT;
          end if;
        when SAVE_GAIN =>
          scalar <= acc;
          state <= SCALE_WEIGHT;
        when SCALE_WEIGHT =>
          left_arg <= scalar;
          right_arg <= weight_ram(row_idx);
          launch_mul <= '1';
          resume_state <= PUBLISH;
          state <= WAIT_MUL;
        when PUBLISH =>
          W_OUT_J_ENABLE <= '1';
          if row_idx = 0 then
            W_OUT_I_ENABLE <= '1';
          end if;
          W_OUT <= acc;
          if row_idx = last_n then
            row_idx <= 0;
            if head_idx = last_r then
              READY <= '1';
              state <= IDLE;
            else
              head_idx <= head_idx + 1;
              state <= BEGIN_HEAD;
            end if;
          else
            row_idx <= row_idx + 1;
            if unsigned(gamma_ram(head_idx)(62 downto 0)) = 0 then
              state <= UNIFORM;
            else
              state <= SCALE_WEIGHT;
            end if;
          end if;
        when INV_INIT =>
          -- Scale denominator and reciprocal seed together. Six Newton steps.
          reciprocal <= x"3FF0000000000000";
          power_idx <= 0;
          state <= INV_NORMALIZE;
        when INV_NORMALIZE =>
          if factor(62 downto 52) = "11111111111" or unsigned(factor(62 downto 0)) = 0 then
            acc <= x"0000000000000000";
            state <= after_inv;
          else
            if unsigned(factor(62 downto 0)) < x"3FF0000000000000" then
              left_arg <= factor;
              right_arg <= x"4000000000000000";
              launch_mul <= '1';
              resume_state <= INV_DOUBLE;
              state <= WAIT_MUL;
            else
              if unsigned(factor(62 downto 0)) >= x"4000000000000000" then
                left_arg <= factor;
                right_arg <= x"3FE0000000000000";
                launch_mul <= '1';
                resume_state <= INV_HALF;
                state <= WAIT_MUL;
              else
                reduced <= reciprocal;
                reciprocal <= x"3FE0000000000000";
                state <= REFINE;
              end if;
            end if;
          end if;
        when INV_DOUBLE =>
          factor <= acc;
          left_arg <= reciprocal;
          right_arg <= x"4000000000000000";
          launch_mul <= '1';
          resume_state <= INV_ADJUST;
          state <= WAIT_MUL;
        when INV_HALF =>
          factor <= acc;
          left_arg <= reciprocal;
          right_arg <= x"3FE0000000000000";
          launch_mul <= '1';
          resume_state <= INV_ADJUST;
          state <= WAIT_MUL;
        when INV_ADJUST =>
          reciprocal <= acc;
          state <= INV_NORMALIZE;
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
            left_arg <= acc;
            right_arg <= reduced;
            launch_mul <= '1';
            resume_state <= INV_RETURN;
            state <= WAIT_MUL;
          else
            reciprocal <= acc;
            power_idx <= power_idx + 1;
            state <= REFINE;
          end if;
        when INV_RETURN =>
          state <= after_inv;
        when EXP_INIT =>
          if unsigned(acc(62 downto 0)) = 0 then
            acc <= x"3FF0000000000000";
            state <= after_exp;
          else
            left_arg <= acc;
            right_arg <= x"3F50000000000000";
            launch_mul <= '1';
            resume_state <= REDUCE_ARG;
            state <= WAIT_MUL;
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
            state <= after_exp;
          else
            power_idx <= power_idx - 1;
            state <= SQUARE_EXP;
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
