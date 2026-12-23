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

-- Project the hidden state onto the shared NTM interface vector.

entity accelerator_interface_vector is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the interface vector.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the interface vector.
    start : in    std_logic;
    ready : out   std_logic;

    -- Weight
    u_in_s_enable : in    std_logic; -- for s in 0 to S-1
    u_in_l_enable : in    std_logic; -- for l in 0 to L-1

    u_out_s_enable : out   std_logic; -- for s in 0 to S-1
    u_out_l_enable : out   std_logic; -- for l in 0 to L-1

    -- Hidden State
    h_in_enable : in    std_logic; -- for l in 0 to L-1

    h_out_enable : out   std_logic; -- for l in 0 to L-1

    -- Interface
    xi_out_enable : out   std_logic; -- for s in 0 to S-1

    -- DATA
    -- Dimension limits for the interface vector.
    size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the U channel.
    u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Input data for the H channel.
    h_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the XI channel.
    xi_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_interface_vector;

-- Internal datapath and control for the interface vector.

architecture accelerator_interface_vector_architecture of accelerator_interface_vector is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- MATRIX VECTOR PRODUCT
  -- CONTROL
  -- Request and completion handshake for the matrix vector product.
  signal start_matrix_vector_product : std_logic;
  signal ready_matrix_vector_product : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_i_enable_matrix_vector_product : std_logic;
  signal data_a_in_j_enable_matrix_vector_product : std_logic;
  signal data_b_in_enable_matrix_vector_product   : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_matrix_vector_product : std_logic;
  signal data_j_enable_matrix_vector_product : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_matrix_vector_product : std_logic;

  -- DATA
  -- Dimension limits for the interface vector.
  signal size_a_i_in_matrix_vector_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_matrix_vector_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_in_matrix_vector_product   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_vector_product   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_vector_product   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_vector_product    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for hidden active.
  signal hidden_active : std_logic;
  signal hidden_col    : unsigned(CONTROL_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- xi(t;s) = U(s;l)·h(t;l)

  -- ASSIGNATIONS
  -- CONTROL
  start_matrix_vector_product <= start;

  ready <= ready_matrix_vector_product;

  data_a_in_i_enable_matrix_vector_product <= u_in_s_enable;
  data_a_in_j_enable_matrix_vector_product <= u_in_l_enable;

  data_b_in_enable_matrix_vector_product <= h_in_enable;

  u_out_s_enable <= data_i_enable_matrix_vector_product;
  u_out_l_enable <= data_j_enable_matrix_vector_product;

  -- The hidden stream may stall independently of the projection weights.
  p_control : process (clk, rst)
  begin

    if rst = '0' then
      hidden_active <= '0';
      hidden_col    <= (others => '0');
    elsif rising_edge(clk) then
      if start = '1' then
        hidden_active <= '1';
        hidden_col    <= (others => '0');
      elsif hidden_active = '1' and h_in_enable = '1' then
        if hidden_col = unsigned(size_l_in) - 1 then
          hidden_col    <= (others => '0');
          hidden_active <= '0';
        else
          hidden_col <= hidden_col + 1;
        end if;
      end if;
    end if;

  end process p_control;

  h_out_enable <= hidden_active;

  xi_out_enable <= data_out_enable_matrix_vector_product;

  -- DATA
  size_a_i_in_matrix_vector_product <= size_s_in;
  size_a_j_in_matrix_vector_product <= size_l_in;
  size_b_in_matrix_vector_product   <= size_l_in;
  data_a_in_matrix_vector_product   <= u_in;
  data_b_in_matrix_vector_product   <= h_in;

  xi_out <= data_out_matrix_vector_product;

  -- MATRIX VECTOR PRODUCT
  matrix_vector_product : entity work.accelerator_matrix_vector_product
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_matrix_vector_product,
      ready => ready_matrix_vector_product,

      DATA_A_IN_I_ENABLE => data_a_in_i_enable_matrix_vector_product,
      DATA_A_IN_J_ENABLE => data_a_in_j_enable_matrix_vector_product,
      DATA_B_IN_ENABLE   => data_b_in_enable_matrix_vector_product,

      DATA_I_ENABLE => data_i_enable_matrix_vector_product,
      DATA_J_ENABLE => data_j_enable_matrix_vector_product,

      DATA_OUT_ENABLE => data_out_enable_matrix_vector_product,

      -- DATA
      SIZE_A_I_IN => size_a_i_in_matrix_vector_product,
      SIZE_A_J_IN => size_a_j_in_matrix_vector_product,
      SIZE_B_IN   => size_b_in_matrix_vector_product,
      DATA_A_IN   => data_a_in_matrix_vector_product,
      DATA_B_IN   => data_b_in_matrix_vector_product,
      DATA_OUT    => data_out_matrix_vector_product
    );

end architecture accelerator_interface_vector_architecture;
