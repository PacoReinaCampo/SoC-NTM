`timescale 1ns/1ps

// Use the MPSOC AHB4 source list, including the shared clock and checks.
module ntm_accelerator_mpsoc_ahb4_classes_testbench;
  import ntm_accelerator_vectors::*;
  import ntm_accelerator_mpsoc_ahb4_data::*;
  import ntm_accelerator_classes_pkg::*;

  wire clk;
  bit finished = 0;
  ntm_accelerator_mpsoc_classes_clock clock_i (finished, clk);

  ntm_accelerator_if vif (clk);
  ntm_accelerator_mpsoc_ahb4_classes_design binding_i (vif);

  initial begin
    ntm_driver driver;
    ntm_monitor monitor;
    ntm_scoreboard scoreboard;
    vector_t v;
    driver = new(vif);
    monitor = new(vif);
    scoreboard = new();
    vif.reset_dut();
    for (int i = 0; i < COUNT; i++) begin
      v = get_vector(i);
      driver.drive(v);
      scoreboard.compare(v, monitor.observe(v), TOLERANCE);
      vif.retire();
    end
    if (scoreboard.checked != COUNT) $fatal(1, "Incomplete scoreboard");
    $display("PASS ntm_accelerator_mpsoc_ahb4_classes %0d vectors", COUNT);
    finished = 1;
  end
endmodule
