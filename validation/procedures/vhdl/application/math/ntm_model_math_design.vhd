library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ntm_model_vectors.all;

package ntm_model_math_data is
  -- IEEE 754 binary64 cosh(x). Allow two ULPs for rounding.
  constant tolerance : natural := 2;
  constant vectors : vector_array_t := (
    (('0', x"0000000000000000", x"0000000000000000"), (x"3FF0000000000000", '0')),
    (('0', x"3FF0000000000000", x"0000000000000000"), (x"3FF8B07551D9F550", '0')),
    (('0', x"3FE0000000000000", x"0000000000000000"), (x"3FF20AC1862AE8D0", '0')),
    (('0', x"BFF0000000000000", x"0000000000000000"), (x"3FF8B07551D9F550", '0')),
    (('0', x"4000000000000000", x"0000000000000000"), (x"400E18FA0DF2D9BC", '0')),
    (('0', x"C000000000000000", x"0000000000000000"), (x"400E18FA0DF2D9BC", '0')),
    (('0', x"3FD0000000000000", x"0000000000000000"), (x"3FF080AB05CA6146", '0')),
    (('0', x"BFD0000000000000", x"0000000000000000"), (x"3FF080AB05CA6146", '0')),
    (('0', x"3FF8000000000000", x"0000000000000000"), (x"4002D1BC21E22022", '0')),
    (('0', x"BFF8000000000000", x"0000000000000000"), (x"4002D1BC21E22022", '0'))
  );
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ntm_model_math_design is
  port (
    clk, rst_n, start, op : in std_logic;
    a, b : in std_logic_vector(63 downto 0);
    ready : out std_logic;
    result : out std_logic_vector(63 downto 0);
    flag : out std_logic
  );
end entity;

architecture sim of ntm_model_math_design is
begin
  flag <= '0';

  dut : entity work.model_scalar_cosh_function
    port map (CLK => clk, RST => rst_n, START => start, READY => ready, DATA_IN => a, DATA_OUT => result);
end architecture;
