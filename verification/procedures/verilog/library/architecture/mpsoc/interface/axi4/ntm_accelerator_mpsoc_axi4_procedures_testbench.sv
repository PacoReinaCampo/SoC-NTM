`timescale 1ns/1ps

// Use the MPSOC AXI4 source list, including the shared clock and checks.
module ntm_accelerator_mpsoc_axi4_procedures_testbench;
  import ntm_accelerator_vectors::*;
  import ntm_accelerator_mpsoc_axi4_data::*;

  wire clk;
  bit finished = 0;
  ntm_accelerator_mpsoc_procedures_clock clock_i (finished, clk);

  ntm_accelerator_if vif (clk);
  ntm_accelerator_mpsoc_axi4_design fixture (
    .clk(clk), .rst_n(vif.rst_n), .start(vif.start), .op(vif.op),
    .a(vif.a), .b(vif.b), .ready(vif.ready), .result(vif.result), .flag(vif.flag)
  );

  task automatic run_vectors();
    vector_t v;
    vif.reset_dut();
    for (int i = 0; i < COUNT; i++) begin
      v = get_vector(i);
      vif.present(v);
      check_sample(i, v, vif.snapshot(), TOLERANCE);
      vif.retire();
    end
  endtask

  initial begin
    run_vectors();
    $display("PASS ntm_accelerator_mpsoc_axi4_procedures %0d vectors", COUNT);
    finished = 1;
  end
  `ifdef NTM_DUMP
  initial begin
    $dumpfile("system.vcd");
    $dumpvars(0, ntm_accelerator_mpsoc_axi4_procedures_testbench);
  end
  `endif
endmodule
