library ieee;
use ieee.std_logic_1164.all;

-- One bus request must retire exactly once before the next request.
entity ntm_accelerator_mpsoc_osvvm_monitor is
  port (clk, rst_n, start, ready : in std_logic);
end entity;

architecture sim of ntm_accelerator_mpsoc_osvvm_monitor is
begin
  process(clk)
    variable pending : boolean := false;
  begin
    if rising_edge(clk) then
      if rst_n = '0' then
        pending := false;
      elsif start = '1' then
        assert not pending report "Overlapping bus request" severity failure;
        pending := true;
      elsif ready = '1' then
        assert pending report "Unexpected bus response" severity failure;
        pending := false;
      end if;
    end if;
  end process;
end architecture;
