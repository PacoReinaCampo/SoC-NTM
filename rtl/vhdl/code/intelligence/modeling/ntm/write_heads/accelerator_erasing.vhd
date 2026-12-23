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

-- Apply the head-weighted erase mask to the previous memory contents.

entity accelerator_erasing is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the erasing.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the erasing.
    start : in    std_logic;
    ready : out   std_logic;

    m_in_j_enable : in    std_logic; -- for j in 0 to N-1
    m_in_k_enable : in    std_logic; -- for k in 0 to W-1

    w_in_i_enable : in    std_logic; -- for i in 0 to R-1
    w_in_j_enable : in    std_logic; -- for j in 0 to N-1

    e_in_enable : in    std_logic; -- for k in 0 to W-1

    w_out_i_enable : out   std_logic; -- for i in 0 to R-1
    w_out_j_enable : out   std_logic; -- for j in 0 to N-1

    e_out_enable : out   std_logic; -- for k in 0 to W-1

    m_out_j_enable : out   std_logic; -- for j in 0 to N-1
    m_out_k_enable : out   std_logic; -- for k in 0 to W-1

    -- DATA
    -- Dimension limits for the erasing.
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the M channel.
    m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    e_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the M channel.
    m_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_erasing;

-- Internal datapath and control for the erasing.

architecture accelerator_erasing_architecture of accelerator_erasing is

  -- M[j,k] * (1 - sum_i W[i,j] * E[k]).

  -- Bit representation of one data word.

  subtype word_t is std_logic_vector(63 downto 0);

  -- Legal phases of the erasing sequence.

  type state_t is (
    STATE_IDLE, STATE_LOAD_INPUTS, STATE_BEGIN_WORD, STATE_HEAD_MAC, STATE_NEXT_HEAD,
    STATE_APPLY_WORD, STATE_PUBLISH, STATE_WAIT_MUL, STATE_WAIT_ADD
  );

  -- Indexed storage for words 4.

  type words_4_t is array(0 to 3) of word_t;

  -- Indexed storage for words 16.

  type words_16_t is array(0 to 15) of word_t;

  -- Current control phase and working data.
  signal state         : state_t;
  signal resume_state  : state_t;
  signal active        : std_logic_vector(2 downto 0);
  signal last_n        : natural range 0 to 3;
  signal last_r        : natural range 0 to 3;
  signal last_w        : natural range 0 to 3;
  signal load_memory0  : natural range 0 to 3;
  signal load_memory1  : natural range 0 to 3;
  signal load_weights0 : natural range 0 to 3;
  signal load_weights1 : natural range 0 to 3;
  signal load_update0  : natural range 0 to 3;
  signal head_idx      : natural range 0 to 3;
  signal row_idx       : natural range 0 to 3;
  signal key_idx       : natural range 0 to 3;

  -- Local storage for update ram.
  signal update_ram : words_4_t;

  -- Working values for memory ram.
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
  w_out_i_enable <= active(1) when load_weights1 = 0 else '0';
  w_out_j_enable <= active(1);
  e_out_enable   <= active(2);

  -- Capture incoming values for subsequent processing.
  p_store_inputs : process (clk)
  begin

    if rising_edge(clk) then
      if active(0) = '1' and m_in_k_enable = '1' and (load_memory1 /= 0 or m_in_j_enable = '1') then
        memory_ram(load_memory0 * 4 + load_memory1) <= m_in;
      end if;
      if active(1) = '1' and w_in_j_enable = '1' and (load_weights1 /= 0 or w_in_i_enable = '1') then
        weights_ram(load_weights0 * 4 + load_weights1) <= w_in;
      end if;
      if active(2) = '1' and e_in_enable = '1' then
        update_ram(load_update0) <= e_in;
      end if;
    end if;

  end process p_store_inputs;

  -- Sequence the erasing operations.
  p_control : process (clk, rst)
  begin

    if rst = '0' then
      state          <= STATE_IDLE;
      active         <= (others => '0');
      ready          <= '0';
      launch_mul     <= '0';
      launch_add     <= '0';
      accumulate     <= '0';
      m_out_j_enable <= '0';
      m_out_k_enable <= '0';
      m_out          <= x"0000000000000000";
    elsif rising_edge(clk) then
      ready          <= '0';
      launch_mul     <= '0';
      launch_add     <= '0';
      m_out_j_enable <= '0';
      m_out_k_enable <= '0';

      case state is

        when STATE_IDLE =>

          if start = '1' then
            last_n        <= to_integer(unsigned(size_n_in)) - 1;
            last_r        <= to_integer(unsigned(size_r_in)) - 1;
            last_w        <= to_integer(unsigned(size_w_in)) - 1;
            active        <= (others => '1');
            load_memory0  <= 0;
            load_memory1  <= 0;
            load_weights0 <= 0;
            load_weights1 <= 0;
            load_update0  <= 0;
            head_idx      <= 0;
            row_idx       <= 0;
            key_idx       <= 0;
            acc           <= x"0000000000000000";
            state         <= STATE_LOAD_INPUTS;
          end if;

        when STATE_LOAD_INPUTS =>

          if active(0) = '1' and m_in_k_enable = '1' and (load_memory1 /= 0 or m_in_j_enable = '1') then
            if load_memory1 = last_w then
              load_memory1 <= 0;
              if load_memory0 = last_n then
                load_memory0 <= 0;
                active(0)    <= '0';
              else
                load_memory0 <= load_memory0 + 1;
              end if;
            else
              load_memory1 <= load_memory1 + 1;
            end if;
          end if;
          if active(1) = '1' and w_in_j_enable = '1' and (load_weights1 /= 0 or w_in_i_enable = '1') then
            if load_weights1 = last_n then
              load_weights1 <= 0;
              if load_weights0 = last_r then
                load_weights0 <= 0;
                active(1)     <= '0';
              else
                load_weights0 <= load_weights0 + 1;
              end if;
            else
              load_weights1 <= load_weights1 + 1;
            end if;
          end if;
          if active(2) = '1' and e_in_enable = '1' then
            if load_update0 = last_w then
              load_update0 <= 0;
              active(2)    <= '0';
            else
              load_update0 <= load_update0 + 1;
            end if;
          end if;
          if active = "000" then
            state <= STATE_BEGIN_WORD;
          end if;

        when STATE_BEGIN_WORD =>

          acc   <= x"3FF0000000000000";
          state <= STATE_HEAD_MAC;

        when STATE_HEAD_MAC =>

          left_arg     <= (not weights_ram(head_idx * 4 + row_idx)(63)) & weights_ram(head_idx * 4 + row_idx)(62 downto 0);
          right_arg    <= update_ram(key_idx);
          launch_mul   <= '1';
          resume_state <= STATE_NEXT_HEAD;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_NEXT_HEAD =>

          if head_idx = last_r then
            head_idx <= 0;
            state    <= STATE_APPLY_WORD;
          else
            head_idx <= head_idx + 1;
            state    <= STATE_HEAD_MAC;
          end if;

        when STATE_APPLY_WORD =>

          left_arg     <= memory_ram(row_idx * 4 + key_idx);
          right_arg    <= acc;
          launch_mul   <= '1';
          resume_state <= STATE_PUBLISH;
          state        <= STATE_WAIT_MUL;

        when STATE_PUBLISH =>

          m_out          <= acc;
          m_out_k_enable <= '1';
          if key_idx = 0 then
            m_out_j_enable <= '1';
          end if;
          if key_idx = last_w then
            key_idx <= 0;
            if row_idx = last_n then
              ready <= '1';
              state <= STATE_IDLE;
            else
              row_idx <= row_idx + 1;
              state   <= STATE_BEGIN_WORD;
            end if;
          else
            key_idx <= key_idx + 1;
            state   <= STATE_BEGIN_WORD;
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

end architecture accelerator_erasing_architecture;
