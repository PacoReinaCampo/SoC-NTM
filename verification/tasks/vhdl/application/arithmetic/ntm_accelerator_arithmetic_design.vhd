library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ntm_accelerator_vectors.all;

package ntm_accelerator_arithmetic_data is
  -- Unsigned carry / borrow, including wraparound at 64 bits.
  constant tolerance : natural := 0;
  constant vectors : vector_array_t := (
    (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000000", '0')),
    (('0', x"0000000000000013", x"0000000000000017"), (x"000000000000002A", '0')),
    (('1', x"0000000000000017", x"0000000000000013"), (x"0000000000000004", '0')),
    (('1', x"0000000000000000", x"0000000000000001"), (x"FFFFFFFFFFFFFFFF", '1')),
    (('0', x"FFFFFFFFFFFFFFFF", x"0000000000000001"), (x"0000000000000000", '1')),
    (('0', x"7FFFFFFFFFFFFFFF", x"0000000000000001"), (x"8000000000000000", '0')),
    (('1', x"FFFFFFFFFFFFFFFF", x"FFFFFFFFFFFFFFFF"), (x"0000000000000000", '0')),
    (('0', x"FFFFFFFFFFFFFFFF", x"FFFFFFFFFFFFFFFF"), (x"FFFFFFFFFFFFFFFE", '1')),
    (('1', x"8000000000000000", x"0000000000000001"), (x"7FFFFFFFFFFFFFFF", '0')),
    (('1', x"0000000000000000", x"FFFFFFFFFFFFFFFF"), (x"0000000000000001", '1')),
    (('0', x"AAAAAAAAAAAAAAAA", x"5555555555555555"), (x"FFFFFFFFFFFFFFFF", '0'))
  );
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ntm_accelerator_arithmetic_design is
  port (
    clk, rst_n, start, op : in std_logic;
    a, b : in std_logic_vector(63 downto 0);
    ready : out std_logic;
    result : out std_logic_vector(63 downto 0);
    flag : out std_logic
  );
end entity;

architecture sim of ntm_accelerator_arithmetic_design is
begin
  dut : entity work.accelerator_scalar_integer_adder
    port map (CLK => clk, RST => rst_n, START => start, READY => ready, OPERATION => op,
              DATA_A_IN => a, DATA_B_IN => b, DATA_OUT => result, OVERFLOW_OUT => flag);
end architecture;
