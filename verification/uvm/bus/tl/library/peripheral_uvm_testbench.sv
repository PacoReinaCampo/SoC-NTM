`define PERIPHERAL_UVM_ADDR_WIDTH 16

`include "peripheral_uvm_pkg.sv"
`include "peripheral_uvm_if.sv"

// Connect the test interface and start the UVM test.
module peripheral_uvm_testbench;
  import uvm_pkg::*;
  import peripheral_uvm_pkg::*;
  `include "peripheral_uvm_test_library.sv"

  // SystemVerilog Interface
  peripheral_uvm_if u_bus_if ();

  // Connect the design under test to the verification signals.
  peripheral_design u_dut (
    u_bus_if.clk,
    u_bus_if.rst,

    u_bus_if.adri_i,
    u_bus_if.d_i,
    u_bus_if.size_i,
    u_bus_if.we_i,
    u_bus_if.type_i,
    u_bus_if.prot_i,
    u_bus_if.lock_i,
    u_bus_if.stb_i,

    u_bus_if.ack_o,
    u_bus_if.err_o,
    u_bus_if.q_o,

    u_bus_if.sig_read,
    u_bus_if.sig_write
  );

  // Publish the interface handle to the UVM configuration database.
  initial begin : p_configure_interface
    // Passing the interface handle to lower heirarchy using set method
    uvm_config_db#(virtual peripheral_uvm_if)::set(uvm_root::get(), "*", "vif", u_bus_if);

    // Enable wave dump
    $dumpfile("dump.vcd");
    $dumpvars(0);
  end

  // Calling TestCase
  initial begin : p_run_test
    // Start the UVM test registered with the factory.
    run_test();
  end

  // Generate Reset
  initial begin : p_reset
    u_bus_if.rst <= 1'b1;
    #50;
    u_bus_if.rst <= 1'b0;
  end

  // Generate Clock
  always begin : p_clock
    #5 u_bus_if.clk = ~u_bus_if.clk;
  end

  // Apply the input sequence to the test fixture.
  initial begin : p_stimulus
    u_bus_if.clk <= 1'b1;
  end

endmodule
