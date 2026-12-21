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

entity accelerator_output_vector is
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

    P_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1
    P_IN_Y_ENABLE : in std_logic;       -- for y in 0 to Y-1
    P_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    P_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1
    P_OUT_Y_ENABLE : out std_logic;     -- for y in 0 to Y-1
    P_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    R_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1
    R_IN_K_ENABLE : in std_logic;       -- for j in 0 to W-1

    R_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1
    R_OUT_K_ENABLE : out std_logic;     -- for j in 0 to W-1

    Q_IN_Y_ENABLE : in std_logic;       -- for y in 0 to Y-1
    Q_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1

    Q_OUT_Y_ENABLE : out std_logic;     -- for y in 0 to Y-1
    Q_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1

    H_IN_ENABLE : in std_logic;         -- for l in 0 to L-1

    H_OUT_ENABLE : out std_logic;       -- for l in 0 to L-1

    Y_OUT_ENABLE : out std_logic;       -- for y in 0 to Y-1

    -- DATA
    SIZE_Y_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_L_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_W_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_R_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);

    P_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    R_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    Q_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    H_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    Y_OUT : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture accelerator_output_vector_architecture of accelerator_output_vector is

  -- Y[y] = Q[y,:] * H + sum_i P[i,y,:] * R[i,:].
  subtype word_t is std_logic_vector(63 downto 0);
  type state_t is (
    IDLE, LOAD_INPUTS, DIRECT_MAC, NEXT_DIRECT, READ_MAC,
    NEXT_READ, PUBLISH, WAIT_MUL, WAIT_ADD
  );
  signal state, resume_state : state_t;
  signal active : std_logic_vector(3 downto 0);
  signal last_l : natural range 0 to 3;
  signal last_r : natural range 0 to 3;
  signal last_w : natural range 0 to 3;
  signal last_y : natural range 0 to 3;
  signal load_p0 : natural range 0 to 3;
  signal load_p1 : natural range 0 to 3;
  signal load_p2 : natural range 0 to 3;
  signal load_q0 : natural range 0 to 3;
  signal load_q1 : natural range 0 to 3;
  signal load_reads0 : natural range 0 to 3;
  signal load_reads1 : natural range 0 to 3;
  signal load_hidden0 : natural range 0 to 3;
  signal head_idx, row_idx, col_idx, key_idx : natural range 0 to 3;
  type words_4 is array (0 to 3) of word_t;
  signal hidden_ram : words_4;
  type words_16 is array (0 to 15) of word_t;
  signal q_ram, reads_ram : words_16;
  type words_64 is array (0 to 63) of word_t;
  signal p_ram : words_64;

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
  P_OUT_I_ENABLE <= active(0) when load_p1 = 0 and load_p2 = 0 else '0';
  P_OUT_Y_ENABLE <= active(0) when load_p2 = 0 else '0';
  P_OUT_K_ENABLE <= active(0);
  Q_OUT_Y_ENABLE <= active(1) when load_q1 = 0 else '0';
  Q_OUT_L_ENABLE <= active(1);
  R_OUT_I_ENABLE <= active(2) when load_reads1 = 0 else '0';
  R_OUT_K_ENABLE <= active(2);
  H_OUT_ENABLE <= active(3);

  process(CLK)
  begin
    if rising_edge(CLK) then
      if active(0) = '1' and P_IN_K_ENABLE = '1' and (load_p1 /= 0 or load_p2 /= 0 or P_IN_I_ENABLE = '1') and (load_p2 /= 0 or P_IN_Y_ENABLE = '1') then
        p_ram((load_p0 * 4 + load_p1) * 4 + load_p2) <= P_IN;
      end if;
      if active(1) = '1' and Q_IN_L_ENABLE = '1' and (load_q1 /= 0 or Q_IN_Y_ENABLE = '1') then
        q_ram(load_q0 * 4 + load_q1) <= Q_IN;
      end if;
      if active(2) = '1' and R_IN_K_ENABLE = '1' and (load_reads1 /= 0 or R_IN_I_ENABLE = '1') then
        reads_ram(load_reads0 * 4 + load_reads1) <= R_IN;
      end if;
      if active(3) = '1' and H_IN_ENABLE = '1' then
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
      Y_OUT_ENABLE <= '0';
      Y_OUT <= x"0000000000000000";
    elsif rising_edge(CLK) then
      READY <= '0';
      launch_mul <= '0';
      launch_add <= '0';
      Y_OUT_ENABLE <= '0';
      case state is
        when IDLE =>
          if START = '1' then
            last_l <= to_integer(unsigned(SIZE_L_IN)) - 1;
            last_r <= to_integer(unsigned(SIZE_R_IN)) - 1;
            last_w <= to_integer(unsigned(SIZE_W_IN)) - 1;
            last_y <= to_integer(unsigned(SIZE_Y_IN)) - 1;
            active <= (others => '1');
            load_p0 <= 0;
            load_p1 <= 0;
            load_p2 <= 0;
            load_q0 <= 0;
            load_q1 <= 0;
            load_reads0 <= 0;
            load_reads1 <= 0;
            load_hidden0 <= 0;
            head_idx <= 0;
            row_idx <= 0;
            col_idx <= 0;
            key_idx <= 0;
            acc <= x"0000000000000000";
            state <= LOAD_INPUTS;
          end if;
        when LOAD_INPUTS =>
          if active(0) = '1' and P_IN_K_ENABLE = '1' and (load_p1 /= 0 or load_p2 /= 0 or P_IN_I_ENABLE = '1') and (load_p2 /= 0 or P_IN_Y_ENABLE = '1') then
            if load_p2 = last_w then
              load_p2 <= 0;
              if load_p1 = last_y then
                load_p1 <= 0;
                if load_p0 = last_r then
                  load_p0 <= 0;
                  active(0) <= '0';
                else
                  load_p0 <= load_p0 + 1;
                end if;
              else
                load_p1 <= load_p1 + 1;
              end if;
            else
              load_p2 <= load_p2 + 1;
            end if;
          end if;
          if active(1) = '1' and Q_IN_L_ENABLE = '1' and (load_q1 /= 0 or Q_IN_Y_ENABLE = '1') then
            if load_q1 = last_l then
              load_q1 <= 0;
              if load_q0 = last_y then
                load_q0 <= 0;
                active(1) <= '0';
              else
                load_q0 <= load_q0 + 1;
              end if;
            else
              load_q1 <= load_q1 + 1;
            end if;
          end if;
          if active(2) = '1' and R_IN_K_ENABLE = '1' and (load_reads1 /= 0 or R_IN_I_ENABLE = '1') then
            if load_reads1 = last_w then
              load_reads1 <= 0;
              if load_reads0 = last_r then
                load_reads0 <= 0;
                active(2) <= '0';
              else
                load_reads0 <= load_reads0 + 1;
              end if;
            else
              load_reads1 <= load_reads1 + 1;
            end if;
          end if;
          if active(3) = '1' and H_IN_ENABLE = '1' then
            if load_hidden0 = last_l then
              load_hidden0 <= 0;
              active(3) <= '0';
            else
              load_hidden0 <= load_hidden0 + 1;
            end if;
          end if;
          if active = "0000" then
            state <= DIRECT_MAC;
          end if;
        when DIRECT_MAC =>
          left_arg <= q_ram(row_idx * 4 + col_idx);
          right_arg <= hidden_ram(col_idx);
          launch_mul <= '1';
          resume_state <= NEXT_DIRECT;
          state <= WAIT_MUL;
          accumulate <= '1';
        when NEXT_DIRECT =>
          if col_idx = last_l then
            col_idx <= 0;
            state <= READ_MAC;
          else
            col_idx <= col_idx + 1;
            state <= DIRECT_MAC;
          end if;
        when READ_MAC =>
          left_arg <= p_ram((head_idx * 4 + row_idx) * 4 + key_idx);
          right_arg <= reads_ram(head_idx * 4 + key_idx);
          launch_mul <= '1';
          resume_state <= NEXT_READ;
          state <= WAIT_MUL;
          accumulate <= '1';
        when NEXT_READ =>
          if key_idx = last_w then
            key_idx <= 0;
            if head_idx = last_r then
              head_idx <= 0;
              state <= PUBLISH;
            else
              head_idx <= head_idx + 1;
              state <= READ_MAC;
            end if;
          else
            key_idx <= key_idx + 1;
            state <= READ_MAC;
          end if;
        when PUBLISH =>
          acc <= x"0000000000000000";
          Y_OUT <= acc;
          Y_OUT_ENABLE <= '1';
          if row_idx = last_y then
            READY <= '1';
            state <= IDLE;
          else
            row_idx <= row_idx + 1;
            state <= DIRECT_MAC;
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
