library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ntm_accelerator_vectors.all;

-- Bind the shared procedures fixture to typed transactions.
entity ntm_accelerator_mpsoc_apb4_types_design is
  port (
    clk, rst_n, start : in std_logic;
    request : in request_t;
    ready : out std_logic;
    actual : out sample_t
  );
end entity;

architecture sim of ntm_accelerator_mpsoc_apb4_types_design is
begin
  fixture : entity work.ntm_accelerator_mpsoc_apb4_design
    port map (clk, rst_n, start, request.op, request.a, request.b, ready, actual.result, actual.flag);
  monitor_i : entity work.ntm_accelerator_mpsoc_types_monitor port map (clk, rst_n, start, ready);
end architecture;
