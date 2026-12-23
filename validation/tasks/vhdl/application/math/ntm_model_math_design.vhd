library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ntm_model_vectors_pkg.all;

-- Define the expected responses and stimulus for the math tests.
package ntm_model_math_data_pkg is

  -- IEEE 754 binary64 cosh(x). Allow two ULPs for rounding.
  constant TOLERANCE : natural := 2;

  -- Each entry pairs a request with the expected result and status flag.
  constant VECTORS : vector_array_t := ((('0', x"0000000000000000", x"0000000000000000"), (x"3FF0000000000000", '0')), (('0', x"3FF0000000000000", x"0000000000000000"), (x"3FF8B07551D9F550", '0')), (('0', x"3FE0000000000000", x"0000000000000000"), (x"3FF20AC1862AE8D0", '0')), (('0', x"BFF0000000000000", x"0000000000000000"), (x"3FF8B07551D9F550", '0')), (('0', x"4000000000000000", x"0000000000000000"), (x"400E18FA0DF2D9BC", '0')), (('0', x"C000000000000000", x"0000000000000000"), (x"400E18FA0DF2D9BC", '0')), (('0', x"3FD0000000000000", x"0000000000000000"), (x"3FF080AB05CA6146", '0')), (('0', x"BFD0000000000000", x"0000000000000000"), (x"3FF080AB05CA6146", '0')), (('0', x"3FF8000000000000", x"0000000000000000"), (x"4002D1BC21E22022", '0')), (('0', x"BFF8000000000000", x"0000000000000000"), (x"4002D1BC21E22022", '0')));

end package ntm_model_math_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Bind the math stimulus and response signals to the design under test.

entity ntm_model_math_design is
  port (
    -- Clock, reset and transfer signals for the NTM model math design.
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
end entity ntm_model_math_design;

-- Simulation logic for the NTM model math design.

architecture sim of ntm_model_math_design is

begin

  flag <= '0';

  -- Connect the design under test to the verification signals.
  u_dut : entity work.model_scalar_cosh_function
    port map (
      clk      => clk,
      rst      => rst_n,
      start    => start,
      ready    => ready,
      data_in  => a,
      data_out => result
    );

end architecture sim;
