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
    // Global Signals
    .aclk   (u_bus_if.aclk),
    .aresetn(u_bus_if.aresetn),

    // Write Address Channel
    .awid   (u_bus_if.awid),
    .awadr  (u_bus_if.awadr),
    .awlen  (u_bus_if.awlen),
    .awsize (u_bus_if.awsize),
    .awburst(u_bus_if.awburst),
    .awlock (u_bus_if.awlock),
    .awcache(u_bus_if.awcache),
    .awprot (u_bus_if.awprot),
    .awvalid(u_bus_if.awvalid),
    .awready(u_bus_if.awready),

    // Write Data Channel
    .wid   (u_bus_if.wid),
    .wrdata(u_bus_if.wrdata),
    .wstrb (u_bus_if.wstrb),
    .wlast (u_bus_if.wlast),
    .wvalid(u_bus_if.wvalid),
    .wready(u_bus_if.wready),

    // Write Response Channel
    .bid   (u_bus_if.bid),
    .bresp (u_bus_if.bresp),
    .bvalid(u_bus_if.bvalid),
    .bready(u_bus_if.bready),

    // Read Address Channel
    .arid   (u_bus_if.arid),
    .araddr (u_bus_if.araddr),
    .arlen  (u_bus_if.arlen),
    .arsize (u_bus_if.arsize),
    .arlock (u_bus_if.arlock),
    .arcache(u_bus_if.arcache),
    .arprot (u_bus_if.arprot),
    .arvalid(u_bus_if.arvalid),
    .arready(u_bus_if.arready),

    // Read Data Channel
    .rid   (u_bus_if.rid),
    .rdata (u_bus_if.rdata),
    .rresp (u_bus_if.rresp),
    .rlast (u_bus_if.rlast),
    .rvalid(u_bus_if.rvalid),
    .rready(u_bus_if.rready)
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
    u_bus_if.aresetn <= 1'b0;
    #50;
    u_bus_if.aresetn <= 1'b1;
  end

  // Generate Clock
  always begin : p_clock
    #5 u_bus_if.aclk = ~u_bus_if.aclk;
  end

  // Handle the update virtual interface.
  initial begin : p_update_vif
    u_bus_if.aclk <= 1'b0;
  end

endmodule
