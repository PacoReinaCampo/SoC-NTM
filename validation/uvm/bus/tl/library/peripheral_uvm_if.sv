// Bundle uvm if signals for the connected modules.
interface peripheral_uvm_if;

  // Control flags
  bit has_checks = 1;
  bit has_coverage = 1;

  // Actual Signals
  logic clk;
  logic rst;

  // Address at the start of the transfer.
  logic [31:0] adr_i;
  // Four-state data net for the bus interface.
  wire  [31:0] dat_i;
  // Working values for sel i.
  logic [ 3:0] sel_i;
  logic        we_i;
  logic [ 1:0] bte_i;
  logic [ 2:0] cti_i;
  logic        cyc_i;
  logic        stb_i;

  // Completion, error status and read response sent to the initiator.
  logic        ack_o;
  logic        err_o;
  logic [31:0] dat_o;

  // Identify the read and write events for the monitor.
  logic sig_read;
  logic sig_write;

  // Local storage for rw.
  logic rw;

  assign dat_i = rw ? dat_o : 32'bz;

  // Coverage and assertions to be implemented here.

endinterface : peripheral_uvm_if
