-- Use the MPSOC AXI4 source list, including the shared clock and checks.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ntm_accelerator_vectors.all;
use work.ntm_accelerator_mpsoc_axi4_data.all;

entity ntm_accelerator_mpsoc_axi4_procedures_testbench is
end entity;

architecture sim of ntm_accelerator_mpsoc_axi4_procedures_testbench is
  signal clk, rst_n, start : std_logic := '0';
  signal ready : std_logic;
  signal request : request_t := idle;
  signal actual : sample_t;
  signal finished : boolean := false;
begin
  clock_i : entity work.ntm_accelerator_mpsoc_procedures_clock port map (finished, clk);
  fixture : entity work.ntm_accelerator_mpsoc_axi4_design
    port map (clk, rst_n, start, request.op, request.a, request.b, ready, actual.result, actual.flag);

  stimulus : process
    procedure run_vector(i : natural) is
    begin
      transact(clk, start, ready, request, vectors(i).request);
      check_sample(i, vectors(i).expected, actual, tolerance);
    end procedure;
  begin
    for cycle in 1 to 3 loop
      wait until falling_edge(clk);
    end loop;
    assert ready = '0' report "READY during reset" severity failure;
    rst_n <= '1';
    wait until falling_edge(clk);
    for i in vectors'range loop
      run_vector(i);
      retire(clk, ready);
    end loop;
    report "PASS ntm_accelerator_mpsoc_axi4_procedures " & integer'image(vectors'length) & " vectors";
    finished <= true;
    wait;
  end process;
end architecture;
