-- Compile the DUT, procedures/vhdl/library/ntm_accelerator_vectors.vhd,
-- procedures/vhdl/application/intelligence/ntm_accelerator_intelligence_design.vhd,
-- osvvm/library/ntm_accelerator_coverage_pkg.vhd
-- and osvvm/application/intelligence/ntm_accelerator_intelligence_osvvm_design.vhd first.

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ntm_accelerator_vectors_pkg.all;
  use work.ntm_accelerator_intelligence_data_pkg.all;

library osvvm;
  use osvvm.CoveragePkg.all;
  use work.ntm_accelerator_coverage_pkg.all;

-- Drive the ntm accelerator intelligence osvvm tests and monitor the responses.

entity ntm_accelerator_intelligence_osvvm_testbench is
end entity ntm_accelerator_intelligence_osvvm_testbench;

-- Simulation logic for the NTM accelerator intelligence OSVVM testbench.

architecture sim of ntm_accelerator_intelligence_osvvm_testbench is

  -- Clock, reset and transfer signals for the NTM accelerator intelligence OSVVM testbench.
  signal clk      : std_logic := '0';
  signal rst_n    : std_logic := '0';
  signal start    : std_logic := '0';
  signal ready    : std_logic;
  signal request  : request_t := idle;
  signal actual   : sample_t;
  signal finished : boolean   := false;

begin

  clk <= not clk after 5 ns when not finished else '0';

  -- Bind the selected implementation to the test interface.
  u_binding : entity work.ntm_accelerator_intelligence_osvvm_design
    port map (clk, rst_n, start, request, ready, actual);

  -- Apply the input sequence to the test fixture.
  p_stimulus : process

    -- Working values for coverage.
    variable coverage   : CoverageIDType;
    variable functional : CoverageIDType;

  begin

    for cycle in 1 to 3 loop

      wait until falling_edge(clk);

    end loop;

    -- Check ready against its expected value.
    a_reset_ready : assert ready = '0' report "READY during reset" severity failure;
    rst_n      <= '1';
    wait until falling_edge(clk);
    coverage   := create_coverage("ntm_accelerator_intelligence", vectors'length);
    functional := create_cross("intelligence_input_signs");

    for i in vectors'range loop

      transact(clk, start, ready, request, vectors(i).request);
      check_sample(i, vectors(i).expected, actual, tolerance);
      ICover(coverage, i);
      sample_cross(functional, request.a(63), request.b(63));
      retire(clk, ready);

    end loop;

    -- Require the requested functional coverage before finishing.
    a_functional_coverage : assert IsCovered(functional) report "Incomplete functional cross" severity failure;
    -- Verify that the test covered its vector set.
    a_vector_coverage : assert IsCovered(coverage) report "Incomplete intelligence coverage" severity failure;
    report "PASS ntm_accelerator_intelligence_osvvm " & integer'image(vectors'length) & " vectors";
    finished <= true;
    wait;

  end process p_stimulus;

end architecture sim;
