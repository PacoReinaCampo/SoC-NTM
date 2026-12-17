`timescale 1ns/1ps

// Compile the DUT, tasks/verilog/library/ntm_accelerator_vectors.sv, tasks/verilog/application/intelligence/ntm_accelerator_intelligence_design.sv,
// uvm/library/ntm_accelerator_uvm_pkg.sv and uvm/application/intelligence/ntm_accelerator_intelligence_uvm_design.sv first.
module ntm_accelerator_intelligence_uvm_testbench;
  import ntm_accelerator_vectors::*;
  import ntm_accelerator_intelligence_data::*;
  import uvm_pkg::*;
  import ntm_accelerator_uvm_pkg::*;

  bit clk = 0;
  always #5 clk = ~clk;
  ntm_accelerator_if vif (clk);
  ntm_accelerator_intelligence_uvm_design binding_i (vif);

  initial begin
    ntm_sequence seq;
    seq = new("seq");
    seq.tolerance = TOLERANCE;
    for (int i = 0; i < COUNT; i++) seq.vectors.push_back(get_vector(i));
    uvm_config_db#(virtual ntm_accelerator_if)::set(null, "uvm_test_top", "vif", vif);
    uvm_config_db#(ntm_sequence)::set(null, "uvm_test_top", "seq", seq);
    run_test("ntm_accelerator_test");
  end
endmodule
