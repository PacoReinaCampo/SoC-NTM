// Bundle uvm if signals for the connected modules.
interface peripheral_uvm_if;

  // Control flags
  bit has_checks = 1;
  bit has_coverage = 1;

  // Actual Signals
  logic clk;
  logic rst;

  // Local storage for adri i.
  logic [31:0] adri_i;
  // Four-state data net for the bus interface.
  wire  [31:0] d_i;
  // Dimension limits for the peripheral UVM if.
  logic [ 3:0] size_i;
  logic        we_i;
  logic [ 1:0] type_i;
  logic [ 2:0] prot_i;
  logic        lock_i;
  logic        stb_i;

  // Completion, error status and read response sent to the initiator.
  logic        ack_o;
  logic        err_o;
  logic [31:0] q_o;

  // Identify the read and write events for the monitor.
  logic sig_read;
  logic sig_write;

  // Local storage for rw.
  logic rw;

  assign d_i = rw ? q_o : 32'bz;

  // Coverage and assertions to be implemented here.

endinterface : peripheral_uvm_if
