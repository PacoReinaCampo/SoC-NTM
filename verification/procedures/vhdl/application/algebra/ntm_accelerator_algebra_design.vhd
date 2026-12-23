library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ntm_accelerator_vectors_pkg.all;

-- Define the expected responses and stimulus for the algebra tests.
package ntm_accelerator_algebra_data_pkg is

  -- Row-major 2 x 2 matrices, most significant 16-bit element first.
  constant TOLERANCE : natural := 0;

  -- Each entry pairs a request with the expected result and status flag.
  constant VECTORS : vector_array_t := ((('0', x"0001000200030004", x"0000000000000000"), (x"0001000300020004", '0')), (('0', x"DEADBEEF12345678", x"0000000000000000"), (x"DEAD1234BEEF5678", '0')), (('0', x"FFFF0000AAAA5555", x"0000000000000000"), (x"FFFFAAAA00005555", '0')), (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"0001000000000001", x"0000000000000000"), (x"0001000000000001", '0')), (('0', x"0000000080000000", x"0000000000000000"), (x"0000800000000000", '0')), (('0', x"0000800000000000", x"0000000000000000"), (x"0000000080000000", '0')), (('0', x"7FFF8000FFFF0000", x"0000000000000000"), (x"7FFFFFFF80000000", '0')));

end package ntm_accelerator_algebra_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Bind the algebra stimulus and response signals to the design under test.

entity ntm_accelerator_algebra_design is
  port (
    -- Clock, reset and transfer signals for the NTM accelerator algebra design.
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
end entity ntm_accelerator_algebra_design;

-- Simulation logic for the NTM accelerator algebra design.

architecture sim of ntm_accelerator_algebra_design is

  -- Working values for request i.
  signal request_i : std_logic;
  signal request_j : std_logic;
  signal valid_i   : std_logic;
  signal valid_j   : std_logic;
  signal complete  : std_logic;
  signal data_in   : std_logic_vector(63 downto 0);
  signal data_out  : std_logic_vector(63 downto 0);
  signal sent      : natural range 0 to 4 := 0;
  signal received  : natural range 0 to 4 := 0;

begin

  -- Connect the design under test to the verification signals.
  u_dut : entity work.accelerator_matrix_transpose
    port map (
      clk               => clk,
      rst               => rst_n,
      start             => start,
      ready             => complete,
      data_in_i_enable  => request_i,
      data_in_j_enable  => request_j,
      data_i_enable     => request_i,
      data_j_enable     => request_j,
      data_out_i_enable => valid_i,
      data_out_j_enable => valid_j,
      size_i_in         => x"2",
      size_j_in         => x"2",
      data_in           => data_in,
      data_out          => data_out
    );

  flag    <= '0';
  data_in <= x"000000000000" & a(63 - 16 * (sent mod 4) downto 48 - 16 * (sent mod 4));

  -- Handle the collect.
  p_collect : process (clk)
  begin

    if rising_edge(clk) then
      ready <= '0';
      if rst_n = '0' or start = '1' then
        sent     <= 0;
        received <= 0;
        result   <= (others => '0');
      else
        if request_j = '1' then
          sent <= sent + 1;
        end if;
        if valid_j = '1' then
          -- Check data output downto valid i to unsigned received during simulation.
          a_data_out_downto_valid_i_to_unsigned_received : assert unsigned(data_out(63 downto 16)) = 0 and valid_i = to_unsigned(received, 3)(0)
            report "Invalid transpose element or row boundary" severity failure;
          result   <= result(47 downto 0) & data_out(15 downto 0);
          received <= received + 1;
        end if;
        if complete = '1' then
          -- Check valid_j against its expected value.
          a_valid_j_received_sent : assert valid_j = '1' and received = 3 and sent = 4 report "Invalid transpose length" severity failure;
          ready <= '1';
        end if;
      end if;
    end if;

  end process p_collect;

end architecture sim;
