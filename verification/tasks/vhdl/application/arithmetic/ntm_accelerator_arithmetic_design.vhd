library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ntm_accelerator_vectors_pkg.all;

-- Define the expected responses and stimulus for the arithmetic tests.
package ntm_accelerator_arithmetic_data_pkg is

  -- Unsigned carry / borrow, including wraparound at 64 bits.
  constant TOLERANCE : natural := 0;

  -- Each entry pairs a request with the expected result and status flag.
  constant VECTORS : vector_array_t := ((('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"0000000000000013", x"0000000000000017"), (x"000000000000002A", '0')), (('1', x"0000000000000017", x"0000000000000013"), (x"0000000000000004", '0')), (('1', x"0000000000000000", x"0000000000000001"), (x"FFFFFFFFFFFFFFFF", '1')), (('0', x"FFFFFFFFFFFFFFFF", x"0000000000000001"), (x"0000000000000000", '1')), (('0', x"7FFFFFFFFFFFFFFF", x"0000000000000001"), (x"8000000000000000", '0')), (('1', x"FFFFFFFFFFFFFFFF", x"FFFFFFFFFFFFFFFF"), (x"0000000000000000", '0')), (('0', x"FFFFFFFFFFFFFFFF", x"FFFFFFFFFFFFFFFF"), (x"FFFFFFFFFFFFFFFE", '1')), (('1', x"8000000000000000", x"0000000000000001"), (x"7FFFFFFFFFFFFFFF", '0')), (('1', x"0000000000000000", x"FFFFFFFFFFFFFFFF"), (x"0000000000000001", '1')), (('0', x"AAAAAAAAAAAAAAAA", x"5555555555555555"), (x"FFFFFFFFFFFFFFFF", '0')));

end package ntm_accelerator_arithmetic_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Bind the arithmetic stimulus and response signals to the design under test.

entity ntm_accelerator_arithmetic_design is
  port (
    -- Clock, reset and transfer signals for the NTM accelerator arithmetic design.
    clk    : in    std_logic;
    rst_n  : in    std_logic;
    start  : in    std_logic;
    op     : in    std_logic;
    a      : in    std_logic_vector(63 downto 0);
    b      : in    std_logic_vector(63 downto 0);
    ready  : out   std_logic;
    result : out   std_logic_vector(63 downto 0);
    flag   : out   std_logic
  );
end entity ntm_accelerator_arithmetic_design;

-- Simulation logic for the NTM accelerator arithmetic design.

architecture sim of ntm_accelerator_arithmetic_design is

begin

  -- Connect the design under test to the verification signals.
  u_dut : entity work.accelerator_scalar_integer_adder
    port map (
      clk          => clk,
      rst          => rst_n,
      start        => start,
      ready        => ready,
      operation    => op,
      data_a_in    => a,
      data_b_in    => b,
      data_out     => result,
      overflow_out => flag
    );

end architecture sim;
