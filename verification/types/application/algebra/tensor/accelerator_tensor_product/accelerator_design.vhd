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

-- Add unsigned operands bit by bit, retaining the final carry in the extra result bit.

entity accelerator_design is
  generic (
    -- Data word width in bits.
    DATA_SIZE : positive := 4
  );
  port (
    -- Clock and reset for the design.
    clk : in    std_logic;
    rst : in    std_logic;

    -- Input operands for the design.
    data_a_in : in    unsigned(DATA_SIZE - 1 downto 0);
    data_b_in : in    unsigned(DATA_SIZE - 1 downto 0);
    data_out  : out   unsigned(DATA_SIZE downto 0)
  );
end entity accelerator_design;

-- Propagate the carry from low to high bits and register the extended sum.

architecture accelerator_design_architecture of accelerator_design is

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Register the sum of the two operands on the active clock edge.
  p_add_operands : process (clk, rst) is

    -- Carry propagated between adjacent operand bits.
    variable carry_int : std_logic;

  begin

    if (rst = '0') then
      data_out <= (others => '0');
    elsif (rising_edge(clk)) then
      carry_int := '0';

      for index_loop in 0 to DATA_SIZE - 1 loop

        if (index_loop = 0) then
          data_out(index_loop) <= data_a_in(index_loop) xor data_b_in(index_loop);
        else
          data_out(index_loop) <= data_a_in(index_loop) xor data_b_in(index_loop) xor carry_int;
        end if;

        carry_int := (data_a_in(index_loop) and data_b_in(index_loop)) or
                     (data_a_in(index_loop) and carry_int) or
                     (data_b_in(index_loop) and carry_int);

      end loop;

      data_out(DATA_SIZE) <= carry_int;
    end if;

  end process p_add_operands;

end architecture accelerator_design_architecture;
