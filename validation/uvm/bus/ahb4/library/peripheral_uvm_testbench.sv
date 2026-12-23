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
    u_bus_if.sig_clock,
    u_bus_if.sig_reset,
    u_bus_if.sig_addr,
    u_bus_if.sig_size,
    u_bus_if.sig_read,
    u_bus_if.sig_write,
    u_bus_if.sig_start,
    u_bus_if.sig_bip,
    u_bus_if.sig_data_in,
    u_bus_if.sig_data_out,
    u_bus_if.sig_wait,
    u_bus_if.sig_error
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
  initial begin : p_stimulus
    u_bus_if.sig_reset <= 1'b1;
    #50;
    u_bus_if.sig_reset <= 1'b0;
  end

  // Generate Clock
  always begin : p_clock
    #5 u_bus_if.sig_clock = ~u_bus_if.sig_clock;
  end

  // Handle the update virtual interface.
  initial begin : p_update_vif
    u_bus_if.sig_clock <= 1'b1;
  end

endmodule
