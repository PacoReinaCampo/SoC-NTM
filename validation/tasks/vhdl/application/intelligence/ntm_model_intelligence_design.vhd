library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ntm_model_vectors_pkg.all;

-- Define the expected responses and stimulus for the intelligence tests.
package ntm_model_intelligence_data_pkg is

  -- XI = U * H. Both rows of U are [a, a] and H = [b, b]. Start with a zero hidden state.
  constant TOLERANCE : natural := 0;

  -- Each entry pairs a request with the expected result and status flag.
  constant VECTORS : vector_array_t := ((('0', x"3FF0000000000000", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"3FF0000000000000", x"3FF0000000000000"), (x"4000000000000000", '0')), (('0', x"3FF0000000000000", x"3FE0000000000000"), (x"3FF0000000000000", '0')), (('0', x"3FF0000000000000", x"BFF0000000000000"), (x"C000000000000000", '0')), (('0', x"3FF0000000000000", x"4000000000000000"), (x"4010000000000000", '0')), (('0', x"4000000000000000", x"3FE0000000000000"), (x"4000000000000000", '0')), (('0', x"3FE0000000000000", x"4000000000000000"), (x"4000000000000000", '0')), (('0', x"BFF0000000000000", x"3FF0000000000000"), (x"C000000000000000", '0')), (('0', x"C000000000000000", x"BFE0000000000000"), (x"4000000000000000", '0')), (('0', x"3FD0000000000000", x"3FE0000000000000"), (x"3FD0000000000000", '0')));

end package ntm_model_intelligence_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Bind the intelligence stimulus and response signals to the design under test.

entity ntm_model_intelligence_design is
  port (
    -- Clock, reset and transfer signals for the NTM model intelligence design.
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
end entity ntm_model_intelligence_design;

-- Simulation logic for the NTM model intelligence design.

architecture sim of ntm_model_intelligence_design is

  -- Working values for valid.
  signal valid    : std_logic;
  signal complete : std_logic;
  signal seen     : std_logic;
  signal xi       : std_logic_vector(63 downto 0);

begin

  -- Connect the design under test to the verification signals.
  u_dut : entity work.model_interface_vector
    port map (
      clk            => clk,
      rst            => rst_n,
      start          => start,
      ready          => complete,
      u_in_s_enable  => '1',
      u_in_l_enable  => '1',
      h_in_enable    => '1',
      u_out_s_enable => open,
      u_out_l_enable => open,
      h_out_enable   => open,
      xi_out_enable  => valid,
      size_s_in      => x"2",
      size_l_in      => x"2",
      u_in           => a,
      h_in           => b,
      xi_out         => xi
    );

  flag <= '0';

  -- Handle the collect.
  p_collect : process (clk)
  begin

    if rising_edge(clk) then
      ready <= '0';
      if rst_n = '0' or start = '1' then
        seen   <= '0';
        result <= (others => '0');
      elsif valid = '1' then
        -- Check seen against its expected value.
        a_seen_complete : assert seen = complete report "Unexpected XI completion" severity failure;
        -- Check seen against its expected value.
        a_seen_result_xi : assert seen = '0' or result = xi
          report "XI rows differ for U=" & to_hstring(a) & " H=" & to_hstring(b) &
                 ": first=" & to_hstring(result) & " second=" & to_hstring(xi) severity failure;
        seen   <= '1';
        result <= xi;
        ready  <= complete;
      else
        -- Check complete against its expected value.
        a_complete : assert complete = '0' report "Missing XI element" severity failure;
      end if;
    end if;

  end process p_collect;

end architecture sim;
