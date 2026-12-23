`timescale 1ns / 1ps

// Define the expected responses and stimulus for the pu bb tests.
package ntm_accelerator_pu_bb_data_pkg;
  import ntm_accelerator_vectors_pkg::*;
  import ntm_accelerator_pu_steps_pkg::*;
  // A, B, command (start / subtract), done, result at byte offsets 0, 4, 8, 12, 16. BB has no error channel.
  // A[33:32] selects the write lanes. Zero selects both bytes.
  localparam int COUNT = 58 + ARCH_COUNT;
  localparam int TOLERANCE = 0;

  // Return the stimulus and expected response for the given index.
  function automatic vector_t get_vector(
  // Index of the current sample.
                                         input int index);
    if (index >= COUNT - ARCH_COUNT) return arch_step(index - (COUNT - ARCH_COUNT), 1'b1);
    case (index)
      0:       return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      1:       return {1'b1, 64'h0000000000000000, 64'h0000000000000013, 64'h0000000000000000, 1'b0};
      2:       return {1'b1, 64'h0000000000000004, 64'h0000000000000017, 64'h0000000000000000, 1'b0};
      3:       return {1'b0, 64'h0000000000000000, 64'h0000000000000000, 64'h0000000000000013, 1'b0};
      4:       return {1'b0, 64'h0000000000000004, 64'h0000000000000000, 64'h0000000000000017, 1'b0};
      5:       return {1'b1, 64'h0000000000000008, 64'h0000000000000001, 64'h0000000000000000, 1'b0};
      6:       return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000001, 1'b0};
      7:       return {1'b0, 64'h0000000000000010, 64'h0000000000000000, 64'h000000000000002a, 1'b0};
      8:       return {1'b1, 64'h0000000000000008, 64'h0000000000000003, 64'h0000000000000000, 1'b0};
      9:       return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000001, 1'b0};
      10:      return {1'b0, 64'h0000000000000010, 64'h0000000000000000, 64'h000000000000fffc, 1'b0};
      11:      return {1'b0, 64'h0000000000000020, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      12:      return {1'b0, 64'h0000000000000010, 64'h0000000000000000, 64'h000000000000fffc, 1'b0};
      13:      return {1'b1, 64'h0000000000000030, 64'h0000000000001357, 64'h0000000000000000, 1'b0};
      14:      return {1'b1, 64'h0000000000000034, 64'h0000000000002468, 64'h0000000000000000, 1'b0};
      15:      return {1'b0, 64'h0000000000000030, 64'h0000000000000000, 64'h0000000000001357, 1'b0};
      16:      return {1'b0, 64'h0000000000000034, 64'h0000000000000000, 64'h0000000000002468, 1'b0};
      17:      return {1'b1, 64'h0000000000000008, 64'h0000000000000005, 64'h0000000000000000, 1'b0};
      18:      return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000002, 1'b0};
      19:      return {1'b0, 64'h000000000000001c, 64'h0000000000000000, 64'h00000000000001ff, 1'b0};
      20:      return {1'b1, 64'h0000000000000018, 64'h00000000000001ff, 64'h0000000000000000, 1'b0};
      21:      return {1'b1, 64'h0000000000000008, 64'h0000000000000010, 64'h0000000000000000, 1'b0};
      22:      return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      23:      return {1'b0, 64'h000000000000001c, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      24:      return {1'b0, 64'h0000000000000014, 64'h0000000000000000, 64'h0000000000002222, 1'b0};
      25:      return {1'b1, 64'h0000000000000018, 64'h0000000000000001, 64'h0000000000000000, 1'b0};
      26:      return {1'b0, 64'h0000000000000008, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      27:      return {1'b1, 64'h0000000000000010, 64'h000000000000007b, 64'h0000000000000000, 1'b0};
      28:      return {1'b0, 64'h0000000000000010, 64'h0000000000000000, 64'h000000000000fffc, 1'b0};
      29:      return {1'b1, 64'h0000000000000008, 64'h0000000000000001, 64'h0000000000000000, 1'b0};
      30:      return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000001, 1'b0};
      31:      return {1'b1, 64'h0000000000000008, 64'h0000000000000008, 64'h0000000000000000, 1'b0};
      32:      return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      33:      return {1'b1, 64'h0000000000000008, 64'h0000000000000005, 64'h0000000000000000, 1'b0};
      34:      return {1'b1, 64'h0000000000000008, 64'h0000000000000001, 64'h0000000000000000, 1'b0};
      35:      return {1'b1, 64'h0000000000000014, 64'h0000000000001111, 64'h0000000000000000, 1'b0};
      36:      return {1'b0, 64'h0000000000000014, 64'h0000000000000000, 64'h0000000000002222, 1'b0};
      37:      return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000002, 1'b0};
      38:      return {1'b0, 64'h000000000000001c, 64'h0000000000000000, 64'h00000000000001ff, 1'b0};
      39:      return {1'b1, 64'h0000000000000008, 64'h0000000000000010, 64'h0000000000000000, 1'b0};
      40:      return {1'b0, 64'h000000000000001c, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      41:      return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      42:      return {1'b1, 64'h0000000000000014, 64'h0000000000001111, 64'h0000000000000000, 1'b0};
      43:      return {1'b0, 64'h0000000000000014, 64'h0000000000000000, 64'h0000000000001111, 1'b0};
      44:      return {1'b0, 64'h0000000000000016, 64'h0000000000000000, 64'h0000000000000022, 1'b0};
      45:      return {1'b1, 64'h0000000000000070, 64'h0000000000003344, 64'h0000000000000000, 1'b0};
      46:      return {1'b1, 64'h0000000000000072, 64'h0000000000001122, 64'h0000000000000000, 1'b0};
      47:      return {1'b1, 64'h0000000000000074, 64'h0000000000007788, 64'h0000000000000000, 1'b0};
      48:      return {1'b1, 64'h0000000000000076, 64'h0000000000005566, 64'h0000000000000000, 1'b0};
      49:      return {1'b1, 64'h0000000100000070, 64'h000000000000aabb, 64'h0000000000000000, 1'b0};
      50:      return {1'b1, 64'h0000000200000072, 64'h000000000000ccdd, 64'h0000000000000000, 1'b0};
      51:      return {1'b0, 64'h0000000000000070, 64'h0000000000000000, 64'h00000000000033bb, 1'b0};
      52:      return {1'b0, 64'h0000000000000072, 64'h0000000000000000, 64'h000000000000cc22, 1'b0};
      53:      return {1'b0, 64'h0000000000000074, 64'h0000000000000000, 64'h0000000000007788, 1'b0};
      54:      return {1'b0, 64'h0000000000000076, 64'h0000000000000000, 64'h0000000000005566, 1'b0};
      55:      return {1'b1, 64'h0000000000000078, 64'h0000000000000001, 64'h0000000000000000, 1'b0};
      56:      return {1'b0, 64'h0000000000000078, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      57:      return {1'b0, 64'h0000000000000030, 64'h0000000000000000, 64'h0000000000001357, 1'b0};
      default: $fatal(1, "Invalid bb vector %0d", index);
    endcase
  endfunction
endpackage

// Bind the pu bb stimulus and response signals to the design under test.
module ntm_accelerator_pu_bb_design (
  // Clock, reset and transfer signals for the NTM accelerator PU bb design.
  input  logic        clk,
  input  logic        rst_n,
  input  logic        start,
  input  logic        op,
  input  logic [63:0] a,
  input  logic [63:0] b,
  output logic        ready,
  output logic [63:0] result,
  output logic        flag
);
  // Working values for per dout.
  wire [15:0] per_dout;
  wire        irq;
  // Defer the marked STATUS transfer until completion. The driver enforces a timeout.
  reg         wait_irq;
  // Working values for defer status.
  wire        defer_status = a[63:61] == 3'b111 && a[31:0] == 12 && !op;
  wire        issue = (start && !defer_status) || ((start || wait_irq) && defer_status && irq);

  // Handle the drive transaction.
  always @(posedge clk) begin : p_drive_transaction
    if (!rst_n || irq) wait_irq <= 0;
    else if (start && defer_status) wait_irq <= 1;
  end
  // Current phase of the bus transfer and channel controls.
  integer       phase;
  // Working values for lanes.
  wire    [1:0] lanes = a[33:32] == 0 ? 2'b11 : a[33:32];
  wire          active = phase == 1;

  // Connect the design under test to the verification signals.
  accelerator_pu_bb u_dut (
    .mclk    (clk),
    .puc_rst (!rst_n),
    .per_addr(a[14:1]),
    .per_en  (active),
    .per_we  (op ? lanes : 2'b0),
    .per_din (b[15:0]),
    .per_dout(per_dout),
    .irq     (irq)
  );

  // Check the observed transfer against the expected result.
  always @(posedge clk) begin : p_check_transfer
    ready <= 0;
    if (!rst_n) begin
      phase  <= 0;
      result <= 0;
      flag   <= 0;
    end else begin
      if (ready && a[63] && irq !== a[62]) $fatal(1, "Unexpected aggregate IRQ");
      if (ready && !a[63] && !op && a[31:0] == 12 && irq !== result[0]) $fatal(1, "IRQ disagrees with DONE");
      if ((!active || op) && per_dout !== 0) $fatal(1, "BB drove data outside a read");
      if (issue) phase <= 1;
      else if (active) begin
        result <= op ? 0 : per_dout;
        flag   <= 1'b0;
        ready  <= 1;
        phase  <= 0;
      end
    end
  end
endmodule
