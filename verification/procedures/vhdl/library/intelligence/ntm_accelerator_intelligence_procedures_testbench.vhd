-- Compile the DUT, procedures/vhdl/library/ntm_accelerator_vectors.vhd,
-- procedures/vhdl/application/intelligence/ntm_accelerator_intelligence_design.vhd first.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ntm_accelerator_vectors.all;
use work.ntm_accelerator_intelligence_data.all;

entity ntm_accelerator_intelligence_procedures_testbench is
end entity;

architecture sim of ntm_accelerator_intelligence_procedures_testbench is
  signal clk, rst_n, start : std_logic := '0';
  signal ready : std_logic;
  signal request : request_t := idle;
  signal actual : sample_t;
  signal finished : boolean := false;
begin
  clk <= not clk after 5 ns when not finished else '0';
  fixture : entity work.ntm_accelerator_intelligence_design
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
    report "PASS ntm_accelerator_intelligence_procedures " & integer'image(vectors'length) & " vectors";
    finished <= true;
    wait;
  end process;
end architecture;
