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

entity accelerator_erasing is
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

    M_IN_J_ENABLE : in std_logic;       -- for j in 0 to N-1
    M_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    W_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1
    W_IN_J_ENABLE : in std_logic;       -- for j in 0 to N-1

    E_IN_ENABLE : in std_logic;         -- for k in 0 to W-1

    W_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1
    W_OUT_J_ENABLE : out std_logic;     -- for j in 0 to N-1

    E_OUT_ENABLE : out std_logic;       -- for k in 0 to W-1

    M_OUT_J_ENABLE : out std_logic;     -- for j in 0 to N-1
    M_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    -- DATA
    SIZE_R_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_N_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_W_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);

    M_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    E_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    W_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    M_OUT : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture accelerator_erasing_architecture of accelerator_erasing is

  -- M[j,k] * (1 - sum_i W[i,j] * E[k]).
  subtype word_t is std_logic_vector(63 downto 0);
  type state_t is (
    IDLE, LOAD_INPUTS, BEGIN_WORD, HEAD_MAC, NEXT_HEAD,
    APPLY_WORD, PUBLISH, WAIT_MUL, WAIT_ADD
  );
  signal state, resume_state : state_t;
  signal active : std_logic_vector(2 downto 0);
  signal last_n : natural range 0 to 3;
  signal last_r : natural range 0 to 3;
  signal last_w : natural range 0 to 3;
  signal load_memory0 : natural range 0 to 3;
  signal load_memory1 : natural range 0 to 3;
  signal load_weights0 : natural range 0 to 3;
  signal load_weights1 : natural range 0 to 3;
  signal load_update0 : natural range 0 to 3;
  signal head_idx, row_idx, key_idx : natural range 0 to 3;
  type words_4 is array (0 to 3) of word_t;
  signal update_ram : words_4;
  type words_16 is array (0 to 15) of word_t;
  signal memory_ram, weights_ram : words_16;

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
  W_OUT_I_ENABLE <= active(1) when load_weights1 = 0 else '0';
  W_OUT_J_ENABLE <= active(1);
  E_OUT_ENABLE <= active(2);

  process(CLK)
  begin
    if rising_edge(CLK) then
      if active(0) = '1' and M_IN_K_ENABLE = '1' and (load_memory1 /= 0 or M_IN_J_ENABLE = '1') then
        memory_ram(load_memory0 * 4 + load_memory1) <= M_IN;
      end if;
      if active(1) = '1' and W_IN_J_ENABLE = '1' and (load_weights1 /= 0 or W_IN_I_ENABLE = '1') then
        weights_ram(load_weights0 * 4 + load_weights1) <= W_IN;
      end if;
      if active(2) = '1' and E_IN_ENABLE = '1' then
        update_ram(load_update0) <= E_IN;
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
      M_OUT_J_ENABLE <= '0';
      M_OUT_K_ENABLE <= '0';
      M_OUT <= x"0000000000000000";
    elsif rising_edge(CLK) then
      READY <= '0';
      launch_mul <= '0';
      launch_add <= '0';
      M_OUT_J_ENABLE <= '0';
      M_OUT_K_ENABLE <= '0';
      case state is
        when IDLE =>
          if START = '1' then
            last_n <= to_integer(unsigned(SIZE_N_IN)) - 1;
            last_r <= to_integer(unsigned(SIZE_R_IN)) - 1;
            last_w <= to_integer(unsigned(SIZE_W_IN)) - 1;
            active <= (others => '1');
            load_memory0 <= 0;
            load_memory1 <= 0;
            load_weights0 <= 0;
            load_weights1 <= 0;
            load_update0 <= 0;
            head_idx <= 0;
            row_idx <= 0;
            key_idx <= 0;
            acc <= x"0000000000000000";
            state <= LOAD_INPUTS;
          end if;
        when LOAD_INPUTS =>
          if active(0) = '1' and M_IN_K_ENABLE = '1' and (load_memory1 /= 0 or M_IN_J_ENABLE = '1') then
            if load_memory1 = last_w then
              load_memory1 <= 0;
              if load_memory0 = last_n then
                load_memory0 <= 0;
                active(0) <= '0';
              else
                load_memory0 <= load_memory0 + 1;
              end if;
            else
              load_memory1 <= load_memory1 + 1;
            end if;
          end if;
          if active(1) = '1' and W_IN_J_ENABLE = '1' and (load_weights1 /= 0 or W_IN_I_ENABLE = '1') then
            if load_weights1 = last_n then
              load_weights1 <= 0;
              if load_weights0 = last_r then
                load_weights0 <= 0;
                active(1) <= '0';
              else
                load_weights0 <= load_weights0 + 1;
              end if;
            else
              load_weights1 <= load_weights1 + 1;
            end if;
          end if;
          if active(2) = '1' and E_IN_ENABLE = '1' then
            if load_update0 = last_w then
              load_update0 <= 0;
              active(2) <= '0';
            else
              load_update0 <= load_update0 + 1;
            end if;
          end if;
          if active = "000" then
            state <= BEGIN_WORD;
          end if;
        when BEGIN_WORD =>
          acc <= x"3FF0000000000000";
          state <= HEAD_MAC;
        when HEAD_MAC =>
          left_arg <= (not weights_ram(head_idx * 4 + row_idx)(63)) & weights_ram(head_idx * 4 + row_idx)(62 downto 0);
          right_arg <= update_ram(key_idx);
          launch_mul <= '1';
          resume_state <= NEXT_HEAD;
          state <= WAIT_MUL;
          accumulate <= '1';
        when NEXT_HEAD =>
          if head_idx = last_r then
            head_idx <= 0;
            state <= APPLY_WORD;
          else
            head_idx <= head_idx + 1;
            state <= HEAD_MAC;
          end if;
        when APPLY_WORD =>
          left_arg <= memory_ram(row_idx * 4 + key_idx);
          right_arg <= acc;
          launch_mul <= '1';
          resume_state <= PUBLISH;
          state <= WAIT_MUL;
        when PUBLISH =>
          M_OUT <= acc;
          M_OUT_K_ENABLE <= '1';
          if key_idx = 0 then
            M_OUT_J_ENABLE <= '1';
          end if;
          if key_idx = last_w then
            key_idx <= 0;
            if row_idx = last_n then
              READY <= '1';
              state <= IDLE;
            else
              row_idx <= row_idx + 1;
              state <= BEGIN_WORD;
            end if;
          else
            key_idx <= key_idx + 1;
            state <= BEGIN_WORD;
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
