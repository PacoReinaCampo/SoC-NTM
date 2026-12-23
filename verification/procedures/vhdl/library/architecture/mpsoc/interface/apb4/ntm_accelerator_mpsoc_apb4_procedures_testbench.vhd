-- Use the MPSOC APB4 source list, including the shared clock and checks.

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ntm_accelerator_vectors_pkg.all;
  use work.ntm_accelerator_mpsoc_apb4_data_pkg.all;

-- Drive the ntm accelerator mpsoc apb4 procedures tests and monitor the responses.

entity ntm_accelerator_mpsoc_apb4_procedures_testbench is
end entity ntm_accelerator_mpsoc_apb4_procedures_testbench;

-- Simulation logic for the NTM accelerator MPSoC APB4 procedures testbench.

architecture sim of ntm_accelerator_mpsoc_apb4_procedures_testbench is

  -- Register access and protocol state.
  signal clk      : std_logic := '0';
  signal rst_n    : std_logic := '0';
  signal start    : std_logic := '0';
  signal ready    : std_logic;
  signal request  : request_t := idle;
  signal actual   : sample_t;
  signal finished : boolean   := false;

begin

  -- Supply the test clock to the simulation.
  u_clock : entity work.ntm_accelerator_mpsoc_procedures_clock port map (finished, clk);

  -- Connect test vectors to the design fixture.
  u_fixture : entity work.ntm_accelerator_mpsoc_apb4_design
    port map (clk, rst_n, start, request.op, request.a, request.b, ready, actual.result, actual.flag);

  -- Apply the input sequence to the test fixture.
  p_stimulus : process

    -- Apply one indexed test vector and check the response.

    procedure run_vector (
      -- Index of the current element.
      i : natural
    ) is
    begin

      transact(clk, start, ready, request, vectors(i).request);
      check_sample(i, vectors(i).expected, actual, tolerance);

    end procedure;

  begin

    for cycle in 1 to 3 loop

      wait until falling_edge(clk);

    end loop;

    -- Check ready against its expected value.
    a_reset_ready : assert ready = '0' report "READY during reset" severity failure;
    rst_n <= '1';
    wait until falling_edge(clk);

    for i in vectors'range loop

      run_vector(i);
      retire(clk, ready);

    end loop;

    report "PASS ntm_accelerator_mpsoc_apb4_procedures " & integer'image(vectors'length) & " vectors";
    finished <= true;
    wait;

  end process p_stimulus;

end architecture sim;
