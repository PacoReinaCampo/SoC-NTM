`timescale 1ns / 1ps

// Use the MPSOC APB4 source list, including the shared clock and checks.
module ntm_accelerator_mpsoc_apb4_classes_testbench;
  import ntm_accelerator_vectors_pkg::*;
  import ntm_accelerator_mpsoc_apb4_data_pkg::*;
  import ntm_accelerator_classes_pkg::*;

  // Clock for the NTM accelerator MPSoC APB4 classes testbench.
  wire clk;
  // Track completion of the current operation.
  bit  finished = 0;
  // Supply the test clock to the simulation.
  ntm_accelerator_mpsoc_classes_clock u_clock (
    finished,
    clk
  );

  // Bundle the signals shared by the test and the design.
  ntm_accelerator_if u_bus_if (clk);
  // Bind the selected implementation to the test interface.
  ntm_accelerator_mpsoc_apb4_classes_design u_binding (u_bus_if);

  // Apply the input sequence to the test fixture.
  initial begin : p_stimulus
    // Components that drive and observe the interface.
    ntm_driver     driver;
    ntm_monitor    monitor;
    ntm_scoreboard scoreboard;
    vector_t       v;
    driver     = new(u_bus_if);
    monitor    = new(u_bus_if);
    scoreboard = new();
    u_bus_if.reset_dut();
    for (int i = 0; i < COUNT; i++) begin
      v = get_vector(i);
      driver.drive(v);
      scoreboard.compare(v, monitor.observe(v), TOLERANCE);
      u_bus_if.retire();
    end
    if (scoreboard.checked != COUNT) $fatal(1, "Incomplete scoreboard");
    $display("PASS ntm_accelerator_mpsoc_apb4_classes %0d vectors", COUNT);
    finished = 1;
  end
endmodule
