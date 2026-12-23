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

-- Compute memory access weights for each head from its key and previous slot weights.

entity accelerator_addressing is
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
end entity accelerator_addressing;

-- Internal datapath and control for the addressing.

architecture accelerator_addressing_architecture of accelerator_addressing is

  -- RHO = [gamma, shift[0:N], g, beta, key[0:W]].
  -- Cosine similarity, stable softmax, interpolation, causal convolution,
  -- sharpening and normalization are computed separately for each head.

  subtype word_t is std_logic_vector(63 downto 0);

  -- Legal phases of the addressing sequence.

  type state_t is (
    STATE_IDLE, STATE_LOAD_INPUTS, STATE_BEGIN_HEAD, STATE_UNIFORM, STATE_BEGIN_SLOT,
    STATE_DOT_MAC, STATE_DOT_NEXT, STATE_DOT_SAVE, STATE_KEY_MAC, STATE_KEY_NEXT,
    STATE_KEY_SAVE, STATE_ROW_MAC, STATE_ROW_NEXT, STATE_ROW_SAVE, STATE_SQRT_SEED,
    STATE_SQRT_SQUARE, STATE_SQRT_SCALE, STATE_SQRT_ERROR, STATE_SQRT_HALF, STATE_SQRT_REFINE,
    STATE_SQRT_CHECK, STATE_SCALE_SCORE, STATE_SAVE_SCORE, STATE_COMPARE_PEAK, STATE_NEXT_SCORE,
    STATE_SUBTRACT_PEAK, STATE_SOFTMAX_EXP, STATE_SOFTMAX_SUM, STATE_NEXT_EXP, STATE_SOFTMAX_INVERSE,
    STATE_BLEND_SCALE, STATE_BLEND_GAIN, STATE_BLEND_INIT, STATE_BLEND_PREVIOUS, STATE_BLEND_CONTENT,
    STATE_BLEND_NEXT, STATE_SHIFT_MAC, STATE_SHIFT_NEXT, STATE_SHARPEN, STATE_NORMALIZE_LOG,
    STATE_LOG_DOWN, STATE_LOG_UP, STATE_ADJUST_LOG, STATE_LOG_DIVISOR, STATE_LOG_NUMERATOR,
    STATE_LOG_DIVIDE, STATE_LOG_SQUARED, STATE_LOG_PREPARE, STATE_LOG_HORNER, STATE_LOG_COEFFICIENT,
    STATE_LOG_TERM, STATE_LOG_RESTORE, STATE_LOG_POWER, STATE_POWER_EXP, STATE_SUM_WEIGHTS,
    STATE_NEXT_WEIGHT, STATE_NORMALIZE_WEIGHTS, STATE_SAVE_GAIN, STATE_SCALE_WEIGHT, STATE_PUBLISH,
    STATE_INV_INIT, STATE_INV_NORMALIZE, STATE_INV_DOUBLE, STATE_INV_HALF, STATE_INV_ADJUST,
    STATE_REFINE, STATE_CORRECTION, STATE_NEW_ESTIMATE, STATE_CHECK_ESTIMATE, STATE_INV_RETURN,
    STATE_EXP_INIT, STATE_REDUCE_ARG, STATE_POLYNOMIAL, STATE_COEFFICIENT, STATE_SQUARE_EXP,
    STATE_NEXT_SQUARE, STATE_WAIT_MUL, STATE_WAIT_ADD
  );

  -- Indexed storage for words 4.

  type words_4_t is array(0 to 3) of word_t;

  -- Indexed storage for words 16.

  type words_16_t is array(0 to 15) of word_t;

  -- Current control phase and working data.
  signal state         : state_t;
  signal resume_state  : state_t;
  signal active        : std_logic_vector(6 downto 0);
  signal last_n        : natural range 0 to 3;
  signal last_r        : natural range 0 to 3;
  signal last_w        : natural range 0 to 3;
  signal load_keys0    : natural range 0 to 3;
  signal load_keys1    : natural range 0 to 3;
  signal load_beta0    : natural range 0 to 3;
  signal load_gate0    : natural range 0 to 3;
  signal load_shift0   : natural range 0 to 3;
  signal load_shift1   : natural range 0 to 3;
  signal load_gamma0   : natural range 0 to 3;
  signal load_memory0  : natural range 0 to 3;
  signal load_memory1  : natural range 0 to 3;
  signal load_weights0 : natural range 0 to 3;
  signal load_weights1 : natural range 0 to 3;
  signal head_idx      : natural range 0 to 3;
  signal row_idx       : natural range 0 to 3;
  signal col_idx       : natural range 0 to 3;
  signal key_idx       : natural range 0 to 3;
  signal dot           : std_logic_vector(63 downto 0);
  signal norm_key      : std_logic_vector(63 downto 0);
  signal norm_row      : std_logic_vector(63 downto 0);
  signal inv_norm      : std_logic_vector(63 downto 0);
  signal peak          : std_logic_vector(63 downto 0);
  signal total         : std_logic_vector(63 downto 0);
  signal scalar        : std_logic_vector(63 downto 0);
  signal factor        : std_logic_vector(63 downto 0);
  signal reciprocal    : std_logic_vector(63 downto 0);
  signal reduced       : std_logic_vector(63 downto 0);
  signal log_offset    : std_logic_vector(63 downto 0);
  signal log_ratio     : std_logic_vector(63 downto 0);
  signal log_square    : std_logic_vector(63 downto 0);
  signal power_idx     : natural range 0 to 31;
  signal after_inv     : state_t;
  signal after_exp     : state_t;
  signal have_peak     : std_logic;

  -- Working values for beta ram.
  signal beta_ram   : words_4_t;
  signal gate_ram   : words_4_t;
  signal gamma_ram  : words_4_t;
  signal score_ram  : words_4_t;
  signal blend_ram  : words_4_t;
  signal weight_ram : words_4_t;

  -- Working values for keys ram.
  signal keys_ram    : words_16_t;
  signal shift_ram   : words_16_t;
  signal memory_ram  : words_16_t;
  signal weights_ram : words_16_t;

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
  k_out_i_enable   <= active(0) when load_keys1 = 0 else '0';
  k_out_k_enable   <= active(0);
  beta_out_enable  <= active(1);
  g_out_enable     <= active(2);
  s_out_i_enable   <= active(3) when load_shift1 = 0 else '0';
  s_out_j_enable   <= active(3);
  gamma_out_enable <= active(4);
  m_out_j_enable   <= active(5) when load_memory1 = 0 else '0';
  m_out_k_enable   <= active(5);

  -- Capture incoming values for subsequent processing.
  p_store_inputs : process (clk)
  begin

    if rising_edge(clk) then
      if active(0) = '1' and k_in_k_enable = '1' and (load_keys1 /= 0 or k_in_i_enable = '1') then
        keys_ram(load_keys0 * 4 + load_keys1) <= k_in;
      end if;
      if active(1) = '1' and beta_in_enable = '1' then
        beta_ram(load_beta0) <= beta_in;
      end if;
      if active(2) = '1' and g_in_enable = '1' then
        gate_ram(load_gate0) <= g_in;
      end if;
      if active(3) = '1' and s_in_j_enable = '1' and (load_shift1 /= 0 or s_in_i_enable = '1') then
        shift_ram(load_shift0 * 4 + load_shift1) <= s_in;
      end if;
      if active(4) = '1' and gamma_in_enable = '1' then
        gamma_ram(load_gamma0) <= gamma_in;
      end if;
      if active(5) = '1' and m_in_k_enable = '1' and (load_memory1 /= 0 or m_in_j_enable = '1') then
        memory_ram(load_memory0 * 4 + load_memory1) <= m_in;
      end if;
      if active(6) = '1' and w_in_j_enable = '1' and (load_weights1 /= 0 or w_in_i_enable = '1') then
        weights_ram(load_weights0 * 4 + load_weights1) <= w_in;
      end if;
    end if;

  end process p_store_inputs;

  -- Sequence the addressing operations.
  p_control : process (clk, rst)
  begin

    if rst = '0' then
      state          <= STATE_IDLE;
      active         <= (others => '0');
      ready          <= '0';
      launch_mul     <= '0';
      launch_add     <= '0';
      accumulate     <= '0';
      w_out_i_enable <= '0';
      w_out_j_enable <= '0';
      w_out          <= x"0000000000000000";
    elsif rising_edge(clk) then
      ready          <= '0';
      launch_mul     <= '0';
      launch_add     <= '0';
      w_out_i_enable <= '0';
      w_out_j_enable <= '0';

      case state is

        when STATE_IDLE =>

          if start = '1' then
            last_n        <= to_integer(unsigned(size_n_in)) - 1;
            last_r        <= to_integer(unsigned(size_r_in)) - 1;
            last_w        <= to_integer(unsigned(size_w_in)) - 1;
            active        <= (others => '1');
            load_keys0    <= 0;
            load_keys1    <= 0;
            load_beta0    <= 0;
            load_gate0    <= 0;
            load_shift0   <= 0;
            load_shift1   <= 0;
            load_gamma0   <= 0;
            load_memory0  <= 0;
            load_memory1  <= 0;
            load_weights0 <= 0;
            load_weights1 <= 0;
            head_idx      <= 0;
            row_idx       <= 0;
            col_idx       <= 0;
            key_idx       <= 0;
            acc           <= x"0000000000000000";
            state         <= STATE_LOAD_INPUTS;
          end if;

        when STATE_LOAD_INPUTS =>

          if active(0) = '1' and k_in_k_enable = '1' and (load_keys1 /= 0 or k_in_i_enable = '1') then
            if load_keys1 = last_w then
              load_keys1 <= 0;
              if load_keys0 = last_r then
                load_keys0 <= 0;
                active(0)  <= '0';
              else
                load_keys0 <= load_keys0 + 1;
              end if;
            else
              load_keys1 <= load_keys1 + 1;
            end if;
          end if;
          if active(1) = '1' and beta_in_enable = '1' then
            if load_beta0 = last_r then
              load_beta0 <= 0;
              active(1)  <= '0';
            else
              load_beta0 <= load_beta0 + 1;
            end if;
          end if;
          if active(2) = '1' and g_in_enable = '1' then
            if load_gate0 = last_r then
              load_gate0 <= 0;
              active(2)  <= '0';
            else
              load_gate0 <= load_gate0 + 1;
            end if;
          end if;
          if active(3) = '1' and s_in_j_enable = '1' and (load_shift1 /= 0 or s_in_i_enable = '1') then
            if load_shift1 = last_n then
              load_shift1 <= 0;
              if load_shift0 = last_r then
                load_shift0 <= 0;
                active(3)   <= '0';
              else
                load_shift0 <= load_shift0 + 1;
              end if;
            else
              load_shift1 <= load_shift1 + 1;
            end if;
          end if;
          if active(4) = '1' and gamma_in_enable = '1' then
            if load_gamma0 = last_r then
              load_gamma0 <= 0;
              active(4)   <= '0';
            else
              load_gamma0 <= load_gamma0 + 1;
            end if;
          end if;
          if active(5) = '1' and m_in_k_enable = '1' and (load_memory1 /= 0 or m_in_j_enable = '1') then
            if load_memory1 = last_w then
              load_memory1 <= 0;
              if load_memory0 = last_n then
                load_memory0 <= 0;
                active(5)    <= '0';
              else
                load_memory0 <= load_memory0 + 1;
              end if;
            else
              load_memory1 <= load_memory1 + 1;
            end if;
          end if;
          if active(6) = '1' and w_in_j_enable = '1' and (load_weights1 /= 0 or w_in_i_enable = '1') then
            if load_weights1 = last_n then
              load_weights1 <= 0;
              if load_weights0 = last_r then
                load_weights0 <= 0;
                active(6)     <= '0';
              else
                load_weights0 <= load_weights0 + 1;
              end if;
            else
              load_weights1 <= load_weights1 + 1;
            end if;
          end if;
          if active = "0000000" then
            state <= STATE_BEGIN_HEAD;
          end if;

        when STATE_BEGIN_HEAD =>

          have_peak <= '0';
          total     <= x"0000000000000000";
          -- gamma=0 gives equal weights even for zero keys and empty memory.
          if unsigned(gamma_ram(head_idx)(62 downto 0)) = 0 then
            state <= STATE_UNIFORM;
          else
            state <= STATE_BEGIN_SLOT;
          end if;

        when STATE_UNIFORM =>

          case last_n is

            when 0 => acc <= x"3FF0000000000000";

            when 1 => acc <= x"3FE0000000000000";

            when 2 => acc <= x"3FD5555555555555";

            when others => acc <= x"3FD0000000000000";

          end case;

          state <= STATE_PUBLISH;

        when STATE_BEGIN_SLOT =>

          acc   <= x"0000000000000000";
          state <= STATE_DOT_MAC;

        when STATE_DOT_MAC =>

          left_arg     <= keys_ram(head_idx * 4 + key_idx);
          right_arg    <= memory_ram(row_idx * 4 + key_idx);
          launch_mul   <= '1';
          resume_state <= STATE_DOT_NEXT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_DOT_NEXT =>

          if key_idx = last_w then
            key_idx <= 0;
            state   <= STATE_DOT_SAVE;
          else
            key_idx <= key_idx + 1;
            state   <= STATE_DOT_MAC;
          end if;

        when STATE_DOT_SAVE =>

          dot   <= acc;
          acc   <= x"0000000000000000";
          state <= STATE_KEY_MAC;

        when STATE_KEY_MAC =>

          left_arg     <= keys_ram(head_idx * 4 + key_idx);
          right_arg    <= keys_ram(head_idx * 4 + key_idx);
          launch_mul   <= '1';
          resume_state <= STATE_KEY_NEXT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_KEY_NEXT =>

          if key_idx = last_w then
            key_idx <= 0;
            state   <= STATE_KEY_SAVE;
          else
            key_idx <= key_idx + 1;
            state   <= STATE_KEY_MAC;
          end if;

        when STATE_KEY_SAVE =>

          norm_key <= acc;
          acc      <= x"0000000000000000";
          state    <= STATE_ROW_MAC;

        when STATE_ROW_MAC =>

          left_arg     <= memory_ram(row_idx * 4 + key_idx);
          right_arg    <= memory_ram(row_idx * 4 + key_idx);
          launch_mul   <= '1';
          resume_state <= STATE_ROW_NEXT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_ROW_NEXT =>

          if key_idx = last_w then
            key_idx <= 0;
            state   <= STATE_ROW_SAVE;
          else
            key_idx <= key_idx + 1;
            state   <= STATE_ROW_MAC;
          end if;

        when STATE_ROW_SAVE =>

          if unsigned(acc(62 downto 0)) = 0 or unsigned(norm_key(62 downto 0)) = 0 or unsigned(dot(62 downto 0)) = 0 then
            acc   <= x"0000000000000000";
            state <= STATE_SAVE_SCORE;
          else
            left_arg     <= acc;
            right_arg    <= norm_key;
            launch_mul   <= '1';
            resume_state <= STATE_SQRT_SEED;
            state        <= STATE_WAIT_MUL;
          end if;

        when STATE_SQRT_SEED =>

          -- Inverse square root seed followed by six Newton refinements.
          norm_row  <= acc;
          inv_norm  <= std_logic_vector(unsigned'(x"5FE6EB50C7B537A9") - shift_right(unsigned(acc), 1));
          power_idx <= 0;
          state     <= STATE_SQRT_SQUARE;

        when STATE_SQRT_SQUARE =>

          left_arg     <= inv_norm;
          right_arg    <= inv_norm;
          launch_mul   <= '1';
          resume_state <= STATE_SQRT_SCALE;
          state        <= STATE_WAIT_MUL;

        when STATE_SQRT_SCALE =>

          left_arg     <= acc;
          right_arg    <= norm_row;
          launch_mul   <= '1';
          resume_state <= STATE_SQRT_ERROR;
          state        <= STATE_WAIT_MUL;

        when STATE_SQRT_ERROR =>

          left_arg     <= x"4008000000000000";
          right_arg    <= (not acc(63)) & acc(62 downto 0);
          launch_add   <= '1';
          resume_state <= STATE_SQRT_HALF;
          state        <= STATE_WAIT_ADD;

        when STATE_SQRT_HALF =>

          left_arg     <= acc;
          right_arg    <= x"3FE0000000000000";
          launch_mul   <= '1';
          resume_state <= STATE_SQRT_REFINE;
          state        <= STATE_WAIT_MUL;

        when STATE_SQRT_REFINE =>

          left_arg     <= acc;
          right_arg    <= inv_norm;
          launch_mul   <= '1';
          resume_state <= STATE_SQRT_CHECK;
          state        <= STATE_WAIT_MUL;

        when STATE_SQRT_CHECK =>

          if power_idx = 5 then
            left_arg     <= acc;
            right_arg    <= dot;
            launch_mul   <= '1';
            resume_state <= STATE_SCALE_SCORE;
            state        <= STATE_WAIT_MUL;
          else
            inv_norm  <= acc;
            power_idx <= power_idx + 1;
            state     <= STATE_SQRT_SQUARE;
          end if;

        when STATE_SCALE_SCORE =>

          left_arg     <= acc;
          right_arg    <= beta_ram(head_idx);
          launch_mul   <= '1';
          resume_state <= STATE_SAVE_SCORE;
          state        <= STATE_WAIT_MUL;

        when STATE_SAVE_SCORE =>

          score_ram(row_idx) <= acc;
          if have_peak = '0' then
            peak      <= acc;
            have_peak <= '1';
            state     <= STATE_NEXT_SCORE;
          else
            left_arg     <= acc;
            right_arg    <= (not peak(63)) & peak(62 downto 0);
            launch_add   <= '1';
            resume_state <= STATE_COMPARE_PEAK;
            state        <= STATE_WAIT_ADD;
          end if;

        when STATE_COMPARE_PEAK =>

          if acc(63) = '0' then
            peak <= score_ram(row_idx);
          end if;
          state <= STATE_NEXT_SCORE;

        when STATE_NEXT_SCORE =>

          if row_idx = last_n then
            row_idx <= 0;
            state   <= STATE_SUBTRACT_PEAK;
          else
            row_idx <= row_idx + 1;
            state   <= STATE_BEGIN_SLOT;
          end if;

        when STATE_SUBTRACT_PEAK =>

          left_arg     <= score_ram(row_idx);
          right_arg    <= (not peak(63)) & peak(62 downto 0);
          launch_add   <= '1';
          resume_state <= STATE_SOFTMAX_EXP;
          state        <= STATE_WAIT_ADD;

        when STATE_SOFTMAX_EXP =>

          after_exp <= STATE_SOFTMAX_SUM;
          state     <= STATE_EXP_INIT;

        when STATE_SOFTMAX_SUM =>

          score_ram(row_idx) <= acc;
          left_arg           <= total;
          right_arg          <= acc;
          launch_add         <= '1';
          resume_state       <= STATE_NEXT_EXP;
          state              <= STATE_WAIT_ADD;

        when STATE_NEXT_EXP =>

          total <= acc;
          if row_idx = last_n then
            row_idx <= 0;
            state   <= STATE_SOFTMAX_INVERSE;
          else
            row_idx <= row_idx + 1;
            state   <= STATE_SUBTRACT_PEAK;
          end if;

        when STATE_SOFTMAX_INVERSE =>

          factor    <= total;
          after_inv <= STATE_BLEND_SCALE;
          state     <= STATE_INV_INIT;

        when STATE_BLEND_SCALE =>

          left_arg     <= acc;
          right_arg    <= gate_ram(head_idx);
          launch_mul   <= '1';
          resume_state <= STATE_BLEND_GAIN;
          state        <= STATE_WAIT_MUL;

        when STATE_BLEND_GAIN =>

          scalar       <= acc;
          left_arg     <= x"3FF0000000000000";
          right_arg    <= (not gate_ram(head_idx)(63)) & gate_ram(head_idx)(62 downto 0);
          launch_add   <= '1';
          resume_state <= STATE_BLEND_INIT;
          state        <= STATE_WAIT_ADD;

        when STATE_BLEND_INIT =>

          factor <= acc;
          state  <= STATE_BLEND_PREVIOUS;

        when STATE_BLEND_PREVIOUS =>

          left_arg     <= weights_ram(head_idx * 4 + row_idx);
          right_arg    <= factor;
          launch_mul   <= '1';
          resume_state <= STATE_BLEND_CONTENT;
          state        <= STATE_WAIT_MUL;

        when STATE_BLEND_CONTENT =>

          left_arg     <= scalar;
          right_arg    <= score_ram(row_idx);
          launch_mul   <= '1';
          resume_state <= STATE_BLEND_NEXT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_BLEND_NEXT =>

          blend_ram(row_idx) <= acc;
          acc                <= x"0000000000000000";
          total              <= x"0000000000000000";
          if row_idx = last_n then
            row_idx <= 0;
            state   <= STATE_SHIFT_MAC;
          else
            row_idx <= row_idx + 1;
            state   <= STATE_BLEND_PREVIOUS;
          end if;

        when STATE_SHIFT_MAC =>

          left_arg     <= blend_ram(col_idx);
          right_arg    <= shift_ram(head_idx * 4 + (row_idx - col_idx));
          launch_mul   <= '1';
          resume_state <= STATE_SHIFT_NEXT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_SHIFT_NEXT =>

          if col_idx = row_idx then
            col_idx <= 0;
            state   <= STATE_SHARPEN;
          else
            col_idx <= col_idx + 1;
            state   <= STATE_SHIFT_MAC;
          end if;

        when STATE_SHARPEN =>

          -- For positive bases, x**gamma = exp(gamma * log(x)).
          if unsigned(acc(62 downto 0)) = 0 or gamma_ram(head_idx) = x"3FF0000000000000" then
            state <= STATE_SUM_WEIGHTS;
          else
            if gamma_ram(head_idx) = x"4000000000000000" then
              left_arg     <= acc;
              right_arg    <= acc;
              launch_mul   <= '1';
              resume_state <= STATE_SUM_WEIGHTS;
              state        <= STATE_WAIT_MUL;
            else
              if acc(63) = '1' then
                acc   <= x"0000000000000000";
                state <= STATE_SUM_WEIGHTS;
              else
                log_offset <= x"0000000000000000";
                state      <= STATE_NORMALIZE_LOG;
              end if;
            end if;
          end if;

        when STATE_NORMALIZE_LOG =>

          -- A non-finite intermediate cannot be normalized by repeated scaling.
          if acc(62 downto 52) = "11111111111" then
            acc   <= x"0000000000000000";
            state <= STATE_SUM_WEIGHTS;
          else
            -- Reduce to [1,2), then use log(x) = 2 atanh((x-1)/(x+1)).
            if unsigned(acc(62 downto 0)) < x"3FF0000000000000" then
              left_arg     <= acc;
              right_arg    <= x"4000000000000000";
              launch_mul   <= '1';
              resume_state <= STATE_LOG_DOWN;
              state        <= STATE_WAIT_MUL;
            else
              if unsigned(acc(62 downto 0)) >= x"4000000000000000" then
                left_arg     <= acc;
                right_arg    <= x"3FE0000000000000";
                launch_mul   <= '1';
                resume_state <= STATE_LOG_UP;
                state        <= STATE_WAIT_MUL;
              else
                scalar       <= acc;
                left_arg     <= acc;
                right_arg    <= x"3FF0000000000000";
                launch_add   <= '1';
                resume_state <= STATE_LOG_DIVISOR;
                state        <= STATE_WAIT_ADD;
              end if;
            end if;
          end if;

        when STATE_LOG_DOWN =>

          scalar       <= acc;
          left_arg     <= log_offset;
          right_arg    <= x"BFE62E42FEFA39EF";
          launch_add   <= '1';
          resume_state <= STATE_ADJUST_LOG;
          state        <= STATE_WAIT_ADD;

        when STATE_LOG_UP =>

          scalar       <= acc;
          left_arg     <= log_offset;
          right_arg    <= x"3FE62E42FEFA39EF";
          launch_add   <= '1';
          resume_state <= STATE_ADJUST_LOG;
          state        <= STATE_WAIT_ADD;

        when STATE_ADJUST_LOG =>

          log_offset <= acc;
          acc        <= scalar;
          state      <= STATE_NORMALIZE_LOG;

        when STATE_LOG_DIVISOR =>

          factor    <= acc;
          after_inv <= STATE_LOG_NUMERATOR;
          state     <= STATE_INV_INIT;

        when STATE_LOG_NUMERATOR =>

          factor       <= acc;
          left_arg     <= scalar;
          right_arg    <= x"BFF0000000000000";
          launch_add   <= '1';
          resume_state <= STATE_LOG_DIVIDE;
          state        <= STATE_WAIT_ADD;

        when STATE_LOG_DIVIDE =>

          left_arg     <= acc;
          right_arg    <= factor;
          launch_mul   <= '1';
          resume_state <= STATE_LOG_SQUARED;
          state        <= STATE_WAIT_MUL;

        when STATE_LOG_SQUARED =>

          log_ratio    <= acc;
          left_arg     <= acc;
          right_arg    <= acc;
          launch_mul   <= '1';
          resume_state <= STATE_LOG_PREPARE;
          state        <= STATE_WAIT_MUL;

        when STATE_LOG_PREPARE =>

          log_square <= acc;
          acc        <= x"3FAD41D41D41D41D";
          power_idx  <= 16;
          state      <= STATE_LOG_HORNER;

        when STATE_LOG_HORNER =>

          left_arg     <= acc;
          right_arg    <= log_square;
          launch_mul   <= '1';
          resume_state <= STATE_LOG_COEFFICIENT;
          state        <= STATE_WAIT_MUL;

        when STATE_LOG_COEFFICIENT =>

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
          state      <= STATE_WAIT_ADD;
          if power_idx = 0 then
            resume_state <= STATE_LOG_TERM;
          else
            power_idx    <= power_idx - 1;
            resume_state <= STATE_LOG_HORNER;
          end if;

        when STATE_LOG_TERM =>

          left_arg     <= acc;
          right_arg    <= log_ratio;
          launch_mul   <= '1';
          resume_state <= STATE_LOG_RESTORE;
          state        <= STATE_WAIT_MUL;

        when STATE_LOG_RESTORE =>

          left_arg     <= acc;
          right_arg    <= log_offset;
          launch_add   <= '1';
          resume_state <= STATE_LOG_POWER;
          state        <= STATE_WAIT_ADD;

        when STATE_LOG_POWER =>

          left_arg     <= acc;
          right_arg    <= gamma_ram(head_idx);
          launch_mul   <= '1';
          resume_state <= STATE_POWER_EXP;
          state        <= STATE_WAIT_MUL;

        when STATE_POWER_EXP =>

          after_exp <= STATE_SUM_WEIGHTS;
          state     <= STATE_EXP_INIT;

        when STATE_SUM_WEIGHTS =>

          weight_ram(row_idx) <= acc;
          left_arg            <= total;
          right_arg           <= acc;
          launch_add          <= '1';
          resume_state        <= STATE_NEXT_WEIGHT;
          state               <= STATE_WAIT_ADD;

        when STATE_NEXT_WEIGHT =>

          total <= acc;
          acc   <= x"0000000000000000";
          if row_idx = last_n then
            row_idx <= 0;
            state   <= STATE_NORMALIZE_WEIGHTS;
          else
            row_idx <= row_idx + 1;
            state   <= STATE_SHIFT_MAC;
          end if;

        when STATE_NORMALIZE_WEIGHTS =>

          if unsigned(total(62 downto 0)) = 0 then
            scalar <= x"0000000000000000";
            state  <= STATE_SCALE_WEIGHT;
          else
            factor    <= total;
            after_inv <= STATE_SAVE_GAIN;
            state     <= STATE_INV_INIT;
          end if;

        when STATE_SAVE_GAIN =>

          scalar <= acc;
          state  <= STATE_SCALE_WEIGHT;

        when STATE_SCALE_WEIGHT =>

          left_arg     <= scalar;
          right_arg    <= weight_ram(row_idx);
          launch_mul   <= '1';
          resume_state <= STATE_PUBLISH;
          state        <= STATE_WAIT_MUL;

        when STATE_PUBLISH =>

          w_out_j_enable <= '1';
          if row_idx = 0 then
            w_out_i_enable <= '1';
          end if;
          w_out <= acc;
          if row_idx = last_n then
            row_idx <= 0;
            if head_idx = last_r then
              ready <= '1';
              state <= STATE_IDLE;
            else
              head_idx <= head_idx + 1;
              state    <= STATE_BEGIN_HEAD;
            end if;
          else
            row_idx <= row_idx + 1;
            if unsigned(gamma_ram(head_idx)(62 downto 0)) = 0 then
              state <= STATE_UNIFORM;
            else
              state <= STATE_SCALE_WEIGHT;
            end if;
          end if;

        when STATE_INV_INIT =>

          -- Scale denominator and reciprocal seed together. Six Newton steps.
          reciprocal <= x"3FF0000000000000";
          power_idx  <= 0;
          state      <= STATE_INV_NORMALIZE;

        when STATE_INV_NORMALIZE =>

          if factor(62 downto 52) = "11111111111" or unsigned(factor(62 downto 0)) = 0 then
            acc   <= x"0000000000000000";
            state <= after_inv;
          else
            if unsigned(factor(62 downto 0)) < x"3FF0000000000000" then
              left_arg     <= factor;
              right_arg    <= x"4000000000000000";
              launch_mul   <= '1';
              resume_state <= STATE_INV_DOUBLE;
              state        <= STATE_WAIT_MUL;
            else
              if unsigned(factor(62 downto 0)) >= x"4000000000000000" then
                left_arg     <= factor;
                right_arg    <= x"3FE0000000000000";
                launch_mul   <= '1';
                resume_state <= STATE_INV_HALF;
                state        <= STATE_WAIT_MUL;
              else
                reduced    <= reciprocal;
                reciprocal <= x"3FE0000000000000";
                state      <= STATE_REFINE;
              end if;
            end if;
          end if;

        when STATE_INV_DOUBLE =>

          factor       <= acc;
          left_arg     <= reciprocal;
          right_arg    <= x"4000000000000000";
          launch_mul   <= '1';
          resume_state <= STATE_INV_ADJUST;
          state        <= STATE_WAIT_MUL;

        when STATE_INV_HALF =>

          factor       <= acc;
          left_arg     <= reciprocal;
          right_arg    <= x"3FE0000000000000";
          launch_mul   <= '1';
          resume_state <= STATE_INV_ADJUST;
          state        <= STATE_WAIT_MUL;

        when STATE_INV_ADJUST =>

          reciprocal <= acc;
          state      <= STATE_INV_NORMALIZE;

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
            left_arg     <= acc;
            right_arg    <= reduced;
            launch_mul   <= '1';
            resume_state <= STATE_INV_RETURN;
            state        <= STATE_WAIT_MUL;
          else
            reciprocal <= acc;
            power_idx  <= power_idx + 1;
            state      <= STATE_REFINE;
          end if;

        when STATE_INV_RETURN =>

          state <= after_inv;

        when STATE_EXP_INIT =>

          if unsigned(acc(62 downto 0)) = 0 then
            acc   <= x"3FF0000000000000";
            state <= after_exp;
          else
            left_arg     <= acc;
            right_arg    <= x"3F50000000000000";
            launch_mul   <= '1';
            resume_state <= STATE_REDUCE_ARG;
            state        <= STATE_WAIT_MUL;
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
            state <= after_exp;
          else
            power_idx <= power_idx - 1;
            state     <= STATE_SQUARE_EXP;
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

end architecture accelerator_addressing_architecture;
