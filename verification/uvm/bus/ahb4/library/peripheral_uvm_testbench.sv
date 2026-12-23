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
    u_bus_if.hclk,
    u_bus_if.hresetn,

    u_bus_if.hsel,
    u_bus_if.haddr,
    u_bus_if.hwdata,
    u_bus_if.hrdata,
    u_bus_if.hwrite,
    u_bus_if.hsize,
    u_bus_if.hburst,
    u_bus_if.hprot,
    u_bus_if.htrans,
    u_bus_if.hmastlock,
    u_bus_if.hreadyout,
    u_bus_if.hready,
    u_bus_if.hresp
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
    u_bus_if.hresetn <= 1'b1;
    #50;
    u_bus_if.hresetn <= 1'b0;
  end

  // Generate Clock
  always begin : p_clock
    #5 u_bus_if.hclk = ~u_bus_if.hclk;
  end

  // Handle the update virtual interface.
  initial begin : p_update_vif
    u_bus_if.hclk <= 1'b1;
  end

endmodule
