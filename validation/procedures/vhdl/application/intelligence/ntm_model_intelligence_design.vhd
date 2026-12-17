library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ntm_model_vectors.all;

package ntm_model_intelligence_data is
  -- XI = U * H. Both rows of U are [a, a] and H = [b, b]. Start with a zero hidden state.
  constant tolerance : natural := 0;
  constant vectors : vector_array_t := (
    (('0', x"3FF0000000000000", x"0000000000000000"), (x"0000000000000000", '0')),
    (('0', x"3FF0000000000000", x"3FF0000000000000"), (x"4000000000000000", '0')),
    (('0', x"3FF0000000000000", x"3FE0000000000000"), (x"3FF0000000000000", '0')),
    (('0', x"3FF0000000000000", x"BFF0000000000000"), (x"C000000000000000", '0')),
    (('0', x"3FF0000000000000", x"4000000000000000"), (x"4010000000000000", '0')),
    (('0', x"4000000000000000", x"3FE0000000000000"), (x"4000000000000000", '0')),
    (('0', x"3FE0000000000000", x"4000000000000000"), (x"4000000000000000", '0')),
    (('0', x"BFF0000000000000", x"3FF0000000000000"), (x"C000000000000000", '0')),
    (('0', x"C000000000000000", x"BFE0000000000000"), (x"4000000000000000", '0')),
    (('0', x"3FD0000000000000", x"3FE0000000000000"), (x"3FD0000000000000", '0'))
  );
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ntm_model_intelligence_design is
  port (
    clk, rst_n, start, op : in std_logic;
    a, b : in std_logic_vector(63 downto 0);
    ready : out std_logic;
    result : out std_logic_vector(63 downto 0);
    flag : out std_logic
  );
end entity;

architecture sim of ntm_model_intelligence_design is
  signal valid, complete, seen : std_logic;
  signal xi : std_logic_vector(63 downto 0);
begin
  dut : entity work.model_interface_vector
    port map (CLK => clk, RST => rst_n, START => start, READY => complete,
              U_IN_S_ENABLE => '1', U_IN_L_ENABLE => '1', H_IN_ENABLE => '1',
              U_OUT_S_ENABLE => open, U_OUT_L_ENABLE => open, H_OUT_ENABLE => open,
              XI_OUT_ENABLE => valid, SIZE_S_IN => x"2", SIZE_L_IN => x"2",
              U_IN => a, H_IN => b, XI_OUT => xi);

  flag <= '0';
  collect : process (clk)
  begin
    if rising_edge(clk) then
      ready <= '0';
      if rst_n = '0' or start = '1' then
        seen <= '0';
        result <= (others => '0');
      elsif valid = '1' then
        assert seen = complete report "Unexpected XI completion" severity failure;
        assert seen = '0' or result = xi
          report "XI rows differ for U=" & to_hstring(a) & " H=" & to_hstring(b) &
                 ": first=" & to_hstring(result) & " second=" & to_hstring(xi) severity failure;
        seen <= '1';
        result <= xi;
        ready <= complete;
      else
        assert complete = '0' report "Missing XI element" severity failure;
      end if;
    end if;
  end process;
end architecture;
