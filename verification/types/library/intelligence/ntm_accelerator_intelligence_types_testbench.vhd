-- Compile the DUT, procedures/vhdl/library/ntm_accelerator_vectors.vhd,
-- procedures/vhdl/application/intelligence/ntm_accelerator_intelligence_design.vhd
-- and types/application/intelligence/ntm_accelerator_intelligence_types_design.vhd first.

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ntm_accelerator_vectors_pkg.all;
  use work.ntm_accelerator_intelligence_data_pkg.all;

-- Drive the ntm accelerator intelligence types tests and monitor the responses.

entity ntm_accelerator_intelligence_types_testbench is
end entity ntm_accelerator_intelligence_types_testbench;

-- Simulation logic for the NTM accelerator intelligence types testbench.

architecture sim of ntm_accelerator_intelligence_types_testbench is

  -- Clock, reset and transfer signals for the NTM accelerator intelligence types testbench.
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
  u_binding : entity work.ntm_accelerator_intelligence_types_design
    port map (clk, rst_n, start, request, ready, actual);

  -- Apply the input sequence to the test fixture.
  p_stimulus : process
  begin

    for cycle in 1 to 3 loop

      wait until falling_edge(clk);

    end loop;

    -- Check ready against its expected value.
    a_reset_ready : assert ready = '0' report "READY during reset" severity failure;
    rst_n <= '1';
    wait until falling_edge(clk);

    for i in vectors'range loop

      transact(clk, start, ready, request, vectors(i).request);
      check_sample(i, vectors(i).expected, actual, tolerance);
      retire(clk, ready);

    end loop;

    report "PASS ntm_accelerator_intelligence_types " & integer'image(vectors'length) & " vectors";
    finished <= true;
    wait;

  end process p_stimulus;

end architecture sim;
