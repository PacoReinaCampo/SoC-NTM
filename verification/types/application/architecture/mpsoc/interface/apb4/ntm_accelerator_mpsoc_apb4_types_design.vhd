library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ntm_accelerator_vectors_pkg.all;

-- Bind the shared procedures fixture to typed transactions.
-- Bind the mpsoc apb4 types stimulus and response signals to the design under test.

entity ntm_accelerator_mpsoc_apb4_types_design is
  port (
    -- Clock, reset and transfer signals for the NTM accelerator MPSoC APB4 types design.
    clk     : in    std_logic;
    rst_n   : in    std_logic;
    start   : in    std_logic;
    request : in    request_t;
    ready   : out   std_logic;
    actual  : out   sample_t
  );
end entity ntm_accelerator_mpsoc_apb4_types_design;

-- Simulation logic for the NTM accelerator MPSoC APB4 types design.

architecture sim of ntm_accelerator_mpsoc_apb4_types_design is

begin

  -- Connect test vectors to the design fixture.
  u_fixture : entity work.ntm_accelerator_mpsoc_apb4_design
    port map (clk, rst_n, start, request.op, request.a, request.b, ready, actual.result, actual.flag);

  -- Observe transactions for protocol and result checks.
  u_monitor : entity work.ntm_accelerator_mpsoc_types_monitor port map (clk, rst_n, start, ready);

end architecture sim;
