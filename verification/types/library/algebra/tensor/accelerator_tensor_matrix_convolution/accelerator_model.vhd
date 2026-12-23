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

-- Compute the unsigned reference sum used to check the registered adder.

entity accelerator_model is
  generic (
    -- Data word width in bits.
    DATA_SIZE : positive := 4
  );
  port (
    -- Clock and reset for the model.
    clk : in    std_logic;
    rst : in    std_logic;

    -- Input operands for the model.
    data_a_in : in    unsigned(DATA_SIZE - 1 downto 0);
    data_b_in : in    unsigned(DATA_SIZE - 1 downto 0);
    data_out  : out   unsigned(DATA_SIZE downto 0)
  );
end entity accelerator_model;

-- Compute the reference sum with space for the carry bit.

architecture accelerator_model_architecture of accelerator_model is

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Form the expected sum for comparison with the implementation.
  p_reference_sum : process (clk, rst) is

    -- Carry propagated between adjacent operand bits.
    variable carry_int : std_logic;

  begin

    if (rst = '0') then
      data_out <= (others => '0');
    elsif (rising_edge(clk)) then
      data_out <= ('0' & data_a_in) + ('0' & data_b_in);
    end if;

  end process p_reference_sum;

end architecture accelerator_model_architecture;
