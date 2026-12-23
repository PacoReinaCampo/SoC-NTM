// Bundle uvm if signals for the connected modules.
interface peripheral_uvm_if;

  // Control flags
  bit has_checks = 1;
  bit has_coverage = 1;

  // Actual Signals
  logic mclk;
  logic rst;

  // Working values for wen.
  logic [ 1:0] wen;
  logic        cen;
  logic [15:0] addr;
  // Four-state data net for the bus interface.
  wire  [ 7:0] din;
  // Local storage for dout.
  logic [ 7:0] dout;

  // Local storage for rw.
  logic rw;

  assign din = rw ? dout : 8'bz;

  // Coverage and assertions to be implemented here.

endinterface : peripheral_uvm_if
