`timescale 1ns / 1ps

// Compile the DUT, procedures/verilog/library/ntm_accelerator_vectors.sv, procedures/verilog/application/intelligence/ntm_accelerator_intelligence_design.sv first.
module ntm_accelerator_intelligence_procedures_testbench;
  import ntm_accelerator_vectors_pkg::*;
  import ntm_accelerator_intelligence_data_pkg::*;

  // Clock for the NTM accelerator intelligence procedures testbench.
  bit clk = 0;
  bit finished = 0;
  // Toggle the clock for the simulation.
  initial begin : p_clock
    while (!finished) #5 clk = ~clk;
  end

  // Bundle the signals shared by the test and the design.
  ntm_accelerator_if u_bus_if (clk);
  // Connect test vectors to the design fixture.
  ntm_accelerator_intelligence_design u_fixture (
    .clk   (clk),
    .rst_n (u_bus_if.rst_n),
    .start (u_bus_if.start),
    .op    (u_bus_if.op),
    .a     (u_bus_if.a),
    .b     (u_bus_if.b),
    .ready (u_bus_if.ready),
    .result(u_bus_if.result),
    .flag  (u_bus_if.flag)
  );

  // Apply the vectors in order and check each response.
  task automatic run_vectors();
    // Current test vector.
    vector_t v;
    u_bus_if.reset_dut();
    for (int i = 0; i < COUNT; i++) begin
      v = get_vector(i);
      u_bus_if.present(v);
      check_sample(i, v, u_bus_if.snapshot(), TOLERANCE);
      u_bus_if.retire();
    end
  endtask

  // Apply the input sequence to the test fixture.
  initial begin : p_stimulus
    // Drive the full vector set through the test interface.
    run_vectors();
    $display("PASS ntm_accelerator_intelligence_procedures %0d vectors", COUNT);
    finished = 1;
  end
`ifdef NTM_DUMP
  // Record waveforms for inspection after simulation.
  initial begin : p_dump_waveforms
    $dumpfile("system.vcd");
    $dumpvars(0, ntm_accelerator_intelligence_procedures_testbench);
  end
`endif
endmodule
