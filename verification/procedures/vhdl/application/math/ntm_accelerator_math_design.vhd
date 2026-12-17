library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ntm_accelerator_vectors.all;

package ntm_accelerator_math_data is
  -- RTL series for cosh(x), sum of x^(2k)/(2k)! for k = 0..4. Allow two ULPs for rounding.
  constant tolerance : natural := 2;
  constant vectors : vector_array_t := (
    (('0', x"0000000000000000", x"0000000000000000"), (x"3FF0000000000000", '0')),
    (('0', x"3FF0000000000000", x"0000000000000000"), (x"3FF8B07507507508", '0')),
    (('0', x"3FE0000000000000", x"0000000000000000"), (x"3FF20AC186186186", '0')),
    (('0', x"BFF0000000000000", x"0000000000000000"), (x"3FF8B07507507508", '0')),
    (('0', x"4000000000000000", x"0000000000000000"), (x"400E186186186186", '0')),
    (('0', x"C000000000000000", x"0000000000000000"), (x"400E186186186186", '0')),
    (('0', x"3FD0000000000000", x"0000000000000000"), (x"3FF080AB05CA5CA6", '0')),
    (('0', x"BFD0000000000000", x"0000000000000000"), (x"3FF080AB05CA5CA6", '0')),
    (('0', x"3FF8000000000000", x"0000000000000000"), (x"4002D1B3A83A83A8", '0')),
    (('0', x"BFF8000000000000", x"0000000000000000"), (x"4002D1B3A83A83A8", '0'))
  );
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ntm_accelerator_math_design is
  port (
    clk, rst_n, start, op : in std_logic;
    a, b : in std_logic_vector(63 downto 0);
    ready : out std_logic;
    result : out std_logic_vector(63 downto 0);
    flag : out std_logic
  );
end entity;

architecture sim of ntm_accelerator_math_design is
begin
  flag <= '0';

  dut : entity work.accelerator_scalar_cosh_function
    port map (CLK => clk, RST => rst_n, START => start, READY => ready, DATA_IN => a, DATA_OUT => result);
end architecture;
