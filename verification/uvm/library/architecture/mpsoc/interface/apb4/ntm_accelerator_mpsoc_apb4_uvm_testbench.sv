`timescale 1ns / 1ps

// Use the MPSOC APB4 source list, including the shared clock and checks.
module ntm_accelerator_mpsoc_apb4_uvm_testbench;
  import ntm_accelerator_vectors_pkg::*;
  import ntm_accelerator_mpsoc_apb4_data_pkg::*;
  import uvm_pkg::*;
  import ntm_accelerator_uvm_pkg::*;

  // Clock for the NTM accelerator MPSoC APB4 UVM testbench.
  wire clk;
  // Supply the test clock to the simulation.
  ntm_accelerator_mpsoc_uvm_clock u_clock (
    1'b0,
    clk
  );
  // Bundle the signals shared by the test and the design.
  ntm_accelerator_if u_bus_if (clk);
  // Bind the selected implementation to the test interface.
  ntm_accelerator_mpsoc_apb4_uvm_design u_binding (u_bus_if);

  // Start the configured test sequence.
  initial begin : p_run_test
    // Sequence handle used to issue requests.
    ntm_sequence seq;
    seq           = new("seq");
    seq.tolerance = TOLERANCE;
    for (int i = 0; i < COUNT; i++) seq.vectors.push_back(get_vector(i));
    uvm_config_db#(virtual ntm_accelerator_if)::set(null, "uvm_test_top", "vif", u_bus_if);
    uvm_config_db#(ntm_sequence)::set(null, "uvm_test_top", "seq", seq);
    run_test("ntm_accelerator_test");
  end
endmodule
