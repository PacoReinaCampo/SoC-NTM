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

entity accelerator_tensor_matrix_product is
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

    DATA_A_IN_I_ENABLE : in std_logic;
    DATA_A_IN_J_ENABLE : in std_logic;
    DATA_A_IN_K_ENABLE : in std_logic;
    DATA_B_IN_I_ENABLE : in std_logic;
    DATA_B_IN_J_ENABLE : in std_logic;

    DATA_I_ENABLE : out std_logic;
    DATA_J_ENABLE : out std_logic;
    DATA_K_ENABLE : out std_logic;

    DATA_OUT_I_ENABLE : out std_logic;
    DATA_OUT_J_ENABLE : out std_logic;

    -- DATA
    SIZE_A_I_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_A_J_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_A_K_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_B_I_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_B_J_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);

    DATA_A_IN : in  std_logic_vector(DATA_SIZE-1 downto 0);
    DATA_B_IN : in  std_logic_vector(DATA_SIZE-1 downto 0);
    DATA_OUT  : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture accelerator_tensor_matrix_product_architecture of accelerator_tensor_matrix_product is

  -- Per-head dot products A[i,j,:] * B[i,:].
  subtype word_t is std_logic_vector(63 downto 0);
  type state_t is (
    IDLE, LOAD_INPUTS, DOT_PRODUCT, NEXT_TERM, PUBLISH,
    WAIT_MUL, WAIT_ADD
  );
  signal state, resume_state : state_t;
  signal active : std_logic_vector(1 downto 0);
  signal last_l : natural range 0 to 3;
  signal last_m : natural range 0 to 15;
  signal last_r : natural range 0 to 3;
  signal load_mat0 : natural range 0 to 3;
  signal load_mat1 : natural range 0 to 15;
  signal load_mat2 : natural range 0 to 3;
  signal load_vec0 : natural range 0 to 3;
  signal load_vec1 : natural range 0 to 3;
  signal head_idx, col_idx : natural range 0 to 3;
  signal m_idx : natural range 0 to 15;
  type words_16 is array (0 to 15) of word_t;
  signal vec_ram : words_16;
  type words_256 is array (0 to 255) of word_t;
  signal mat_ram : words_256;

  signal acc, left_arg, right_arg : std_logic_vector(63 downto 0);
  signal launch_add, launch_mul, accumulate : std_logic;
  signal sum_ready, product_ready : std_logic;
  signal sum, product : std_logic_vector(63 downto 0);
  component accelerator_scalar_float_adder is
    generic (
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
      );
    port(
      -- GLOBAL
      CLK : in std_logic;
      RST : in std_logic;

      -- CONTROL
      START : in  std_logic;
      READY : out std_logic;

      OPERATION : in std_logic;

      -- DATA
      DATA_A_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
      DATA_B_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

      DATA_OUT     : out std_logic_vector(DATA_SIZE-1 downto 0);
      OVERFLOW_OUT : out std_logic
      );
  end component;
  component accelerator_scalar_float_multiplier is
    generic (
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
      );
    port(
      -- GLOBAL
      CLK : in std_logic;
      RST : in std_logic;

      -- CONTROL
      START : in  std_logic;
      READY : out std_logic;

      -- DATA
      DATA_A_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
      DATA_B_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

      DATA_OUT     : out std_logic_vector(DATA_SIZE-1 downto 0);
      OVERFLOW_OUT : out std_logic
      );
  end component;
begin

  add_unit : accelerator_scalar_float_adder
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

  mul_unit : accelerator_scalar_float_multiplier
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
  DATA_I_ENABLE <= active(0) when load_mat1 = 0 and load_mat2 = 0 else '0';
  DATA_J_ENABLE <= active(0) when load_mat2 = 0 else '0';
  DATA_K_ENABLE <= active(0);

  process(CLK)
  begin
    if rising_edge(CLK) then
      if active(0) = '1' and DATA_A_IN_K_ENABLE = '1' and (load_mat1 /= 0 or load_mat2 /= 0 or DATA_A_IN_I_ENABLE = '1') and (load_mat2 /= 0 or DATA_A_IN_J_ENABLE = '1') then
        mat_ram((load_mat0 * 16 + load_mat1) * 4 + load_mat2) <= DATA_A_IN;
      end if;
      if active(1) = '1' and DATA_B_IN_J_ENABLE = '1' and (load_vec1 /= 0 or DATA_B_IN_I_ENABLE = '1') then
        vec_ram(load_vec0 * 4 + load_vec1) <= DATA_B_IN;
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
      DATA_OUT_I_ENABLE <= '0';
      DATA_OUT_J_ENABLE <= '0';
      DATA_OUT <= x"0000000000000000";
    elsif rising_edge(CLK) then
      READY <= '0';
      launch_mul <= '0';
      launch_add <= '0';
      DATA_OUT_I_ENABLE <= '0';
      DATA_OUT_J_ENABLE <= '0';
      case state is
        when IDLE =>
          if START = '1' then
            last_l <= to_integer(unsigned(SIZE_A_K_IN)) - 1;
            last_m <= to_integer(unsigned(SIZE_A_J_IN)) - 1;
            last_r <= to_integer(unsigned(SIZE_A_I_IN)) - 1;
            active <= (others => '1');
            load_mat0 <= 0;
            load_mat1 <= 0;
            load_mat2 <= 0;
            load_vec0 <= 0;
            load_vec1 <= 0;
            head_idx <= 0;
            col_idx <= 0;
            m_idx <= 0;
            acc <= x"0000000000000000";
            state <= LOAD_INPUTS;
          end if;
        when LOAD_INPUTS =>
          if active(0) = '1' and DATA_A_IN_K_ENABLE = '1' and (load_mat1 /= 0 or load_mat2 /= 0 or DATA_A_IN_I_ENABLE = '1') and (load_mat2 /= 0 or DATA_A_IN_J_ENABLE = '1') then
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
          if active(1) = '1' and DATA_B_IN_J_ENABLE = '1' and (load_vec1 /= 0 or DATA_B_IN_I_ENABLE = '1') then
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
            state <= DOT_PRODUCT;
          end if;
        when DOT_PRODUCT =>
          left_arg <= mat_ram((head_idx * 16 + m_idx) * 4 + col_idx);
          right_arg <= vec_ram(head_idx * 4 + col_idx);
          launch_mul <= '1';
          resume_state <= NEXT_TERM;
          state <= WAIT_MUL;
          accumulate <= '1';
        when NEXT_TERM =>
          if col_idx = last_l then
            col_idx <= 0;
            state <= PUBLISH;
          else
            col_idx <= col_idx + 1;
            state <= DOT_PRODUCT;
          end if;
        when PUBLISH =>
          DATA_OUT <= acc;
          acc <= x"0000000000000000";
          DATA_OUT_J_ENABLE <= '1';
          if m_idx = 0 then
            DATA_OUT_I_ENABLE <= '1';
          end if;
          if m_idx = last_m then
            m_idx <= 0;
            if head_idx = last_r then
              READY <= '1';
              state <= IDLE;
            else
              head_idx <= head_idx + 1;
              state <= DOT_PRODUCT;
            end if;
          else
            m_idx <= m_idx + 1;
            state <= DOT_PRODUCT;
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
