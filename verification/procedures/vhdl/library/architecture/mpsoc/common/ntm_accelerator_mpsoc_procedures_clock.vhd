library ieee;
use ieee.std_logic_1164.all;

entity ntm_accelerator_mpsoc_procedures_clock is
  port (finished : in boolean; clk : out std_logic := '0');
end entity;

architecture sim of ntm_accelerator_mpsoc_procedures_clock is
begin
  clk <= not clk after 5 ns when not finished else '0';
  watchdog : process(clk)
  begin
    assert finished or now <= 5 ms report "Architecture test timed out" severity failure;
  end process;
end architecture;
