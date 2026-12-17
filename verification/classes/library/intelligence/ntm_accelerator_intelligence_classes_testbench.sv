`timescale 1ns/1ps

// Compile the DUT, tasks/verilog/library/ntm_accelerator_vectors.sv, tasks/verilog/application/intelligence/ntm_accelerator_intelligence_design.sv,
// classes/library/ntm_accelerator_classes_pkg.sv and classes/application/intelligence/ntm_accelerator_intelligence_classes_design.sv first.
module ntm_accelerator_intelligence_classes_testbench;
  import ntm_accelerator_vectors::*;
  import ntm_accelerator_intelligence_data::*;
  import ntm_accelerator_classes_pkg::*;

  bit clk = 0;
  bit finished = 0;
  initial while (!finished) #5 clk = ~clk;

  ntm_accelerator_if vif (clk);
  ntm_accelerator_intelligence_classes_design binding_i (vif);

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
    $display("PASS ntm_accelerator_intelligence_classes %0d vectors", COUNT);
    finished = 1;
  end
endmodule
