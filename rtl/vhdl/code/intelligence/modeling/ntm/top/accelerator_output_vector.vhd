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

-- Combine read-head data and the controller state into the output vector.

entity accelerator_output_vector is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the output vector.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the output vector.
    start : in    std_logic;
    ready : out   std_logic;

    p_in_i_enable : in    std_logic; -- for i in 0 to R-1
    p_in_y_enable : in    std_logic; -- for y in 0 to Y-1
    p_in_k_enable : in    std_logic; -- for k in 0 to W-1

    p_out_i_enable : out   std_logic; -- for i in 0 to R-1
    p_out_y_enable : out   std_logic; -- for y in 0 to Y-1
    p_out_k_enable : out   std_logic; -- for k in 0 to W-1

    r_in_i_enable : in    std_logic; -- for i in 0 to R-1
    r_in_k_enable : in    std_logic; -- for j in 0 to W-1

    r_out_i_enable : out   std_logic; -- for i in 0 to R-1
    r_out_k_enable : out   std_logic; -- for j in 0 to W-1

    q_in_y_enable : in    std_logic; -- for y in 0 to Y-1
    q_in_l_enable : in    std_logic; -- for l in 0 to L-1

    q_out_y_enable : out   std_logic; -- for y in 0 to Y-1
    q_out_l_enable : out   std_logic; -- for l in 0 to L-1

    h_in_enable : in    std_logic; -- for l in 0 to L-1

    h_out_enable : out   std_logic; -- for l in 0 to L-1

    y_out_enable : out   std_logic; -- for y in 0 to Y-1

    -- DATA
    -- Dimension limits for the output vector.
    size_y_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the P channel.
    p_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    r_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Input data for the Q channel.
    q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    h_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the Y channel.
    y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_output_vector;

-- Internal datapath and control for the output vector.

architecture accelerator_output_vector_architecture of accelerator_output_vector is

  -- Y[y] = Q[y,:] * H + sum_i P[i,y,:] * R[i,:].

  -- Bit representation of one data word.

  subtype word_t is std_logic_vector(63 downto 0);

  -- Legal phases of the output vector sequence.

  type state_t is (
    STATE_IDLE, STATE_LOAD_INPUTS, STATE_DIRECT_MAC, STATE_NEXT_DIRECT, STATE_READ_MAC,
    STATE_NEXT_READ, STATE_PUBLISH, STATE_WAIT_MUL, STATE_WAIT_ADD
  );

  -- Indexed storage for words 4.

  type words_4_t is array(0 to 3) of word_t;

  -- Indexed storage for words 16.

  type words_16_t is array(0 to 15) of word_t;

  -- Indexed storage for words 64.

  type words_64_t is array(0 to 63) of word_t;

  -- Current control phase and working data.
  signal state        : state_t;
  signal resume_state : state_t;
  signal active       : std_logic_vector(3 downto 0);
  signal last_l       : natural range 0 to 3;
  signal last_r       : natural range 0 to 3;
  signal last_w       : natural range 0 to 3;
  signal last_y       : natural range 0 to 3;
  signal load_p0      : natural range 0 to 3;
  signal load_p1      : natural range 0 to 3;
  signal load_p2      : natural range 0 to 3;
  signal load_q0      : natural range 0 to 3;
  signal load_q1      : natural range 0 to 3;
  signal load_reads0  : natural range 0 to 3;
  signal load_reads1  : natural range 0 to 3;
  signal load_hidden0 : natural range 0 to 3;
  signal head_idx     : natural range 0 to 3;
  signal row_idx      : natural range 0 to 3;
  signal col_idx      : natural range 0 to 3;
  signal key_idx      : natural range 0 to 3;

  -- Local storage for hidden ram.
  signal hidden_ram : words_4_t;

  -- Working values for q ram.
  signal q_ram     : words_16_t;
  signal reads_ram : words_16_t;

  -- Local storage for p ram.
  signal p_ram : words_64_t;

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
  p_out_i_enable <= active(0) when load_p1 = 0 and load_p2 = 0 else '0';
  p_out_y_enable <= active(0) when load_p2 = 0 else '0';
  p_out_k_enable <= active(0);
  q_out_y_enable <= active(1) when load_q1 = 0 else '0';
  q_out_l_enable <= active(1);
  r_out_i_enable <= active(2) when load_reads1 = 0 else '0';
  r_out_k_enable <= active(2);
  h_out_enable   <= active(3);

  -- Capture incoming values for subsequent processing.
  p_store_inputs : process (clk)
  begin

    if rising_edge(clk) then
      if active(0) = '1' and p_in_k_enable = '1' and (load_p1 /= 0 or load_p2 /= 0 or p_in_i_enable = '1') and (load_p2 /= 0 or p_in_y_enable = '1') then
        p_ram((load_p0 * 4 + load_p1) * 4 + load_p2) <= p_in;
      end if;
      if active(1) = '1' and q_in_l_enable = '1' and (load_q1 /= 0 or q_in_y_enable = '1') then
        q_ram(load_q0 * 4 + load_q1) <= q_in;
      end if;
      if active(2) = '1' and r_in_k_enable = '1' and (load_reads1 /= 0 or r_in_i_enable = '1') then
        reads_ram(load_reads0 * 4 + load_reads1) <= r_in;
      end if;
      if active(3) = '1' and h_in_enable = '1' then
        hidden_ram(load_hidden0) <= h_in;
      end if;
    end if;

  end process p_store_inputs;

  -- Sequence the output vector operations.
  p_control : process (clk, rst)
  begin

    if rst = '0' then
      state        <= STATE_IDLE;
      active       <= (others => '0');
      ready        <= '0';
      launch_mul   <= '0';
      launch_add   <= '0';
      accumulate   <= '0';
      y_out_enable <= '0';
      y_out        <= x"0000000000000000";
    elsif rising_edge(clk) then
      ready        <= '0';
      launch_mul   <= '0';
      launch_add   <= '0';
      y_out_enable <= '0';

      case state is

        when STATE_IDLE =>

          if start = '1' then
            last_l       <= to_integer(unsigned(size_l_in)) - 1;
            last_r       <= to_integer(unsigned(size_r_in)) - 1;
            last_w       <= to_integer(unsigned(size_w_in)) - 1;
            last_y       <= to_integer(unsigned(size_y_in)) - 1;
            active       <= (others => '1');
            load_p0      <= 0;
            load_p1      <= 0;
            load_p2      <= 0;
            load_q0      <= 0;
            load_q1      <= 0;
            load_reads0  <= 0;
            load_reads1  <= 0;
            load_hidden0 <= 0;
            head_idx     <= 0;
            row_idx      <= 0;
            col_idx      <= 0;
            key_idx      <= 0;
            acc          <= x"0000000000000000";
            state        <= STATE_LOAD_INPUTS;
          end if;

        when STATE_LOAD_INPUTS =>

          if active(0) = '1' and p_in_k_enable = '1' and (load_p1 /= 0 or load_p2 /= 0 or p_in_i_enable = '1') and (load_p2 /= 0 or p_in_y_enable = '1') then
            if load_p2 = last_w then
              load_p2 <= 0;
              if load_p1 = last_y then
                load_p1 <= 0;
                if load_p0 = last_r then
                  load_p0   <= 0;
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
          if active(1) = '1' and q_in_l_enable = '1' and (load_q1 /= 0 or q_in_y_enable = '1') then
            if load_q1 = last_l then
              load_q1 <= 0;
              if load_q0 = last_y then
                load_q0   <= 0;
                active(1) <= '0';
              else
                load_q0 <= load_q0 + 1;
              end if;
            else
              load_q1 <= load_q1 + 1;
            end if;
          end if;
          if active(2) = '1' and r_in_k_enable = '1' and (load_reads1 /= 0 or r_in_i_enable = '1') then
            if load_reads1 = last_w then
              load_reads1 <= 0;
              if load_reads0 = last_r then
                load_reads0 <= 0;
                active(2)   <= '0';
              else
                load_reads0 <= load_reads0 + 1;
              end if;
            else
              load_reads1 <= load_reads1 + 1;
            end if;
          end if;
          if active(3) = '1' and h_in_enable = '1' then
            if load_hidden0 = last_l then
              load_hidden0 <= 0;
              active(3)    <= '0';
            else
              load_hidden0 <= load_hidden0 + 1;
            end if;
          end if;
          if active = "0000" then
            state <= STATE_DIRECT_MAC;
          end if;

        when STATE_DIRECT_MAC =>

          left_arg     <= q_ram(row_idx * 4 + col_idx);
          right_arg    <= hidden_ram(col_idx);
          launch_mul   <= '1';
          resume_state <= STATE_NEXT_DIRECT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_NEXT_DIRECT =>

          if col_idx = last_l then
            col_idx <= 0;
            state   <= STATE_READ_MAC;
          else
            col_idx <= col_idx + 1;
            state   <= STATE_DIRECT_MAC;
          end if;

        when STATE_READ_MAC =>

          left_arg     <= p_ram((head_idx * 4 + row_idx) * 4 + key_idx);
          right_arg    <= reads_ram(head_idx * 4 + key_idx);
          launch_mul   <= '1';
          resume_state <= STATE_NEXT_READ;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_NEXT_READ =>

          if key_idx = last_w then
            key_idx <= 0;
            if head_idx = last_r then
              head_idx <= 0;
              state    <= STATE_PUBLISH;
            else
              head_idx <= head_idx + 1;
              state    <= STATE_READ_MAC;
            end if;
          else
            key_idx <= key_idx + 1;
            state   <= STATE_READ_MAC;
          end if;

        when STATE_PUBLISH =>

          acc          <= x"0000000000000000";
          y_out        <= acc;
          y_out_enable <= '1';
          if row_idx = last_y then
            ready <= '1';
            state <= STATE_IDLE;
          else
            row_idx <= row_idx + 1;
            state   <= STATE_DIRECT_MAC;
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

end architecture accelerator_output_vector_architecture;
