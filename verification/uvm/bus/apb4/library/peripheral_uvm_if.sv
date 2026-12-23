// Bundle uvm if signals for the connected modules.
interface peripheral_uvm_if;

  // Control flags
  bit has_checks = 1;
  bit has_coverage = 1;

  // Actual Signals
  logic pclk;
  logic presetn;

  // Working values for paddr.
  logic [15:0] paddr;
  logic [ 1:0] pstrb;
  logic        pwrite;
  logic        pready;
  logic        psel;
  // Four-state data net for the bus interface.
  wire  [ 7:0] pwdata;
  // Read response and completion from the APB target.
  logic [ 7:0] prdata;
  logic        penable;
  logic        pslverr;

  // Local storage for rw.
  logic rw;

  assign pwdata = rw ? prdata : 8'bz;

  // Coverage and assertions to be implemented here.

endinterface : peripheral_uvm_if
