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

-- Control the tensor matrix product operation through the START and READY handshake.

entity accelerator_tensor_matrix_product is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the tensor matrix product.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the tensor matrix product.
    start : in    std_logic;
    ready : out   std_logic;

    -- Transfer strobes for the operand A input.
    data_a_in_i_enable : in    std_logic;
    data_a_in_j_enable : in    std_logic;
    data_a_in_k_enable : in    std_logic;
    data_b_in_i_enable : in    std_logic;
    data_b_in_j_enable : in    std_logic;

    -- Enable transfers on the data i path.
    data_i_enable : out   std_logic;
    data_j_enable : out   std_logic;
    data_k_enable : out   std_logic;

    -- Transfer strobes for the data output.
    data_out_i_enable : out   std_logic;
    data_out_j_enable : out   std_logic;

    -- DATA
    -- Dimension limits for the tensor matrix product.
    size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input operands for the tensor matrix product.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_tensor_matrix_product;

-- Internal datapath and control for the tensor matrix product.

architecture accelerator_tensor_matrix_product_architecture of accelerator_tensor_matrix_product is

  -- Per-head dot products A[i,j,:] * B[i,:].

  subtype word_t is std_logic_vector(63 downto 0);

  -- Legal phases of the tensor matrix product sequence.

  type state_t is (
    STATE_IDLE, STATE_LOAD_INPUTS, STATE_DOT_PRODUCT, STATE_NEXT_TERM, STATE_PUBLISH,
    STATE_WAIT_MUL, STATE_WAIT_ADD
  );

  -- Indexed storage for words 16.

  type words_16_t is array(0 to 15) of word_t;

  -- Indexed storage for words 256.

  type words_256_t is array(0 to 255) of word_t;

  -- Current control phase and working data.
  signal state        : state_t;
  signal resume_state : state_t;
  signal active       : std_logic_vector(1 downto 0);
  signal last_l       : natural range 0 to 3;
  signal last_m       : natural range 0 to 15;
  signal last_r       : natural range 0 to 3;
  signal load_mat0    : natural range 0 to 3;
  signal load_mat1    : natural range 0 to 15;
  signal load_mat2    : natural range 0 to 3;
  signal load_vec0    : natural range 0 to 3;
  signal load_vec1    : natural range 0 to 3;
  signal head_idx     : natural range 0 to 3;
  signal col_idx      : natural range 0 to 3;
  signal m_idx        : natural range 0 to 15;

  -- Local storage for vec ram.
  signal vec_ram : words_16_t;

  -- Local storage for mat ram.
  signal mat_ram : words_256_t;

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

  component accelerator_scalar_float_adder is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar float adder.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar float adder.
      start : in    std_logic;
      ready : out   std_logic;

      -- Operation selector for the scalar float adder.
      operation : in    std_logic;

      -- DATA
      -- Input operands for the scalar float adder.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the scalar float adder.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component accelerator_scalar_float_multiplier is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the scalar float multiplier.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the scalar float multiplier.
      start : in    std_logic;
      ready : out   std_logic;

      -- DATA
      -- Input operands for the scalar float multiplier.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result and status from the scalar float multiplier.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

begin

  -- Connect the add unit to its local interface.
  u_add_unit : accelerator_scalar_float_adder
    port map (
      clk          => clk,
      rst          => rst,
      start        => launch_add,
      ready        => sum_ready,
      operation    => '0',
      data_a_in    => left_arg,
      data_b_in    => right_arg,
      data_out     => sum,
      overflow_out => open
    );

  -- Connect the mul unit to its local interface.
  u_mul_unit : accelerator_scalar_float_multiplier
    port map (
      clk          => clk,
      rst          => rst,
      start        => launch_mul,
      ready        => product_ready,
      data_a_in    => left_arg,
      data_b_in    => right_arg,
      data_out     => product,
      overflow_out => open
    );

  -- Each bank accepts one word on its innermost enable. Outer enables mark boundaries.
  data_i_enable <= active(0) when load_mat1 = 0 and load_mat2 = 0 else '0';
  data_j_enable <= active(0) when load_mat2 = 0 else '0';
  data_k_enable <= active(0);

  -- Capture incoming values for subsequent processing.
  p_store_inputs : process (clk)
  begin

    if rising_edge(clk) then
      if active(0) = '1' and data_a_in_k_enable = '1' and (load_mat1 /= 0 or load_mat2 /= 0 or data_a_in_i_enable = '1') and (load_mat2 /= 0 or data_a_in_j_enable = '1') then
        mat_ram((load_mat0 * 16 + load_mat1) * 4 + load_mat2) <= data_a_in;
      end if;
      if active(1) = '1' and data_b_in_j_enable = '1' and (load_vec1 /= 0 or data_b_in_i_enable = '1') then
        vec_ram(load_vec0 * 4 + load_vec1) <= data_b_in;
      end if;
    end if;

  end process p_store_inputs;

  -- Sequence the scalar float multiplier operations.
  p_control : process (clk, rst)
  begin

    if rst = '0' then
      state             <= STATE_IDLE;
      active            <= (others => '0');
      ready             <= '0';
      launch_mul        <= '0';
      launch_add        <= '0';
      accumulate        <= '0';
      data_out_i_enable <= '0';
      data_out_j_enable <= '0';
      data_out          <= x"0000000000000000";
    elsif rising_edge(clk) then
      ready             <= '0';
      launch_mul        <= '0';
      launch_add        <= '0';
      data_out_i_enable <= '0';
      data_out_j_enable <= '0';

      case state is

        when STATE_IDLE =>

          if start = '1' then
            last_l    <= to_integer(unsigned(size_a_k_in)) - 1;
            last_m    <= to_integer(unsigned(size_a_j_in)) - 1;
            last_r    <= to_integer(unsigned(size_a_i_in)) - 1;
            active    <= (others => '1');
            load_mat0 <= 0;
            load_mat1 <= 0;
            load_mat2 <= 0;
            load_vec0 <= 0;
            load_vec1 <= 0;
            head_idx  <= 0;
            col_idx   <= 0;
            m_idx     <= 0;
            acc       <= x"0000000000000000";
            state     <= STATE_LOAD_INPUTS;
          end if;

        when STATE_LOAD_INPUTS =>

          if active(0) = '1' and data_a_in_k_enable = '1' and (load_mat1 /= 0 or load_mat2 /= 0 or data_a_in_i_enable = '1') and (load_mat2 /= 0 or data_a_in_j_enable = '1') then
            if load_mat2 = last_l then
              load_mat2 <= 0;
              if load_mat1 = last_m then
                load_mat1 <= 0;
                if load_mat0 = last_r then
                  load_mat0 <= 0;
                  active(0) <= '0';
                else
                  load_mat0 <= load_mat0 + 1;
                end if;
              else
                load_mat1 <= load_mat1 + 1;
              end if;
            else
              load_mat2 <= load_mat2 + 1;
            end if;
          end if;
          if active(1) = '1' and data_b_in_j_enable = '1' and (load_vec1 /= 0 or data_b_in_i_enable = '1') then
            if load_vec1 = last_l then
              load_vec1 <= 0;
              if load_vec0 = last_r then
                load_vec0 <= 0;
                active(1) <= '0';
              else
                load_vec0 <= load_vec0 + 1;
              end if;
            else
              load_vec1 <= load_vec1 + 1;
            end if;
          end if;
          if active = "00" then
            state <= STATE_DOT_PRODUCT;
          end if;

        when STATE_DOT_PRODUCT =>

          left_arg     <= mat_ram((head_idx * 16 + m_idx) * 4 + col_idx);
          right_arg    <= vec_ram(head_idx * 4 + col_idx);
          launch_mul   <= '1';
          resume_state <= STATE_NEXT_TERM;
          state        <= STATE_WAIT_MUL;
          accumulate   <= '1';

        when STATE_NEXT_TERM =>

          if col_idx = last_l then
            col_idx <= 0;
            state   <= STATE_PUBLISH;
          else
            col_idx <= col_idx + 1;
            state   <= STATE_DOT_PRODUCT;
          end if;

        when STATE_PUBLISH =>

          data_out          <= acc;
          acc               <= x"0000000000000000";
          data_out_j_enable <= '1';
          if m_idx = 0 then
            data_out_i_enable <= '1';
          end if;
          if m_idx = last_m then
            m_idx <= 0;
            if head_idx = last_r then
              ready <= '1';
              state <= STATE_IDLE;
            else
              head_idx <= head_idx + 1;
              state    <= STATE_DOT_PRODUCT;
            end if;
          else
            m_idx <= m_idx + 1;
            state <= STATE_DOT_PRODUCT;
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

end architecture accelerator_tensor_matrix_product_architecture;
