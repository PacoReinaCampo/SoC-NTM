`timescale 1ns/1ps

// Use the MPSOC APB4 source list, including the shared clock and checks.
module ntm_accelerator_mpsoc_apb4_uvm_testbench;
  import ntm_accelerator_vectors::*;
  import ntm_accelerator_mpsoc_apb4_data::*;
  import uvm_pkg::*;
  import ntm_accelerator_uvm_pkg::*;

  wire clk;
  ntm_accelerator_mpsoc_uvm_clock clock_i (1'b0, clk);
  ntm_accelerator_if vif (clk);
  ntm_accelerator_mpsoc_apb4_uvm_design binding_i (vif);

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
