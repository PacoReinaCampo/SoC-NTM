library ieee;
  use ieee.std_logic_1164.all;

-- One bus request must retire exactly once before the next request.
-- Sample start and ready on rising edges and clear the pending flag during reset.

entity ntm_accelerator_mpsoc_osvvm_monitor is
  port (
    -- Clock, reset and transfer signals for the NTM accelerator MPSoC OSVVM monitor.
    clk   : in    std_logic;
    rst_n : in    std_logic;
    start : in    std_logic;
    ready : in    std_logic);
end entity ntm_accelerator_mpsoc_osvvm_monitor;

-- Simulation logic for the NTM accelerator MPSoC OSVVM monitor.

architecture sim of ntm_accelerator_mpsoc_osvvm_monitor is

begin

  -- Handle the monitor transfer.
  p_monitor_transfer : process (clk)

    -- Local storage for pending.
    variable pending : boolean := false;

  begin

    if rising_edge(clk) then
      if rst_n = '0' then
        pending := false;
      elsif start = '1' then
        -- Check request overlap during simulation.
        a_request_overlap : assert not pending report "Overlapping bus request" severity failure;
        pending := true;
      elsif ready = '1' then
        -- Check response pending during simulation.
        a_response_pending : assert pending report "Unexpected bus response" severity failure;
        pending := false;
      end if;
    end if;

  end process p_monitor_transfer;

end architecture sim;
