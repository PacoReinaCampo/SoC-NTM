library ieee;
  use ieee.std_logic_1164.all;

-- Generate the clock and reset for the mpsoc procedures test.

entity ntm_accelerator_mpsoc_procedures_clock is
  port (
    -- Interface values for finished.
    finished : in    boolean;
    clk      : out   std_logic := '0'
  );
end entity ntm_accelerator_mpsoc_procedures_clock;

-- Simulation logic for the NTM accelerator MPSoC procedures clock.

architecture sim of ntm_accelerator_mpsoc_procedures_clock is

begin

  clk <= not clk after 5 ns when not finished else '0';

  -- Stop the simulation if the test exceeds its time limit.
  p_watchdog : process (clk)
  begin

    -- Check simulation timeout during simulation.
    a_simulation_timeout : assert finished or now <= 5 ms report "Architecture test timed out" severity failure;

  end process p_watchdog;

end architecture sim;
