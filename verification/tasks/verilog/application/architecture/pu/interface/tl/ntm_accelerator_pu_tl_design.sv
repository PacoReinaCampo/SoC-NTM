`timescale 1ns / 1ps

// Define the expected responses and stimulus for the pu tl tests.
package ntm_accelerator_pu_tl_data_pkg;
  import ntm_accelerator_vectors_pkg::*;
  import ntm_accelerator_pu_steps_pkg::*;
  // A, B, command (start / subtract), done, result at byte offsets 0, 4, 8, 12, 16.
  // A[35:32] overrides the full mask for PutPartial or Get. A[36] injects corruption.
  localparam int COUNT = 56 + ARCH_COUNT;
  localparam int TOLERANCE = 0;

  // Return the stimulus and expected response for the given index.
  function automatic vector_t get_vector(
  // Index of the current sample.
                                         input int index);
    if (index >= COUNT - ARCH_COUNT) return arch_step(index - (COUNT - ARCH_COUNT), 1'b0);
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
      11:      return {1'b0, 64'h0000000000000020, 64'h0000000000000000, 64'h0000000000000000, 1'b1};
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
      24:      return {1'b0, 64'h0000000000000014, 64'h0000000000000000, 64'h0000000000222222, 1'b0};
      25:      return {1'b1, 64'h0000000000000018, 64'h0000000000000001, 64'h0000000000000000, 1'b1};
      26:      return {1'b0, 64'h0000000000000008, 64'h0000000000000000, 64'h0000000000000000, 1'b1};
      27:      return {1'b1, 64'h0000000000000010, 64'h000000000000007b, 64'h0000000000000000, 1'b1};
      28:      return {1'b0, 64'h0000000000000010, 64'h0000000000000000, 64'h000000000000fffc, 1'b0};
      29:      return {1'b1, 64'h0000000000000008, 64'h0000000000000001, 64'h0000000000000000, 1'b0};
      30:      return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000001, 1'b0};
      31:      return {1'b1, 64'h0000000000000008, 64'h0000000000000008, 64'h0000000000000000, 1'b0};
      32:      return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      33:      return {1'b1, 64'h0000000000000008, 64'h0000000000000005, 64'h0000000000000000, 1'b0};
      34:      return {1'b1, 64'h0000000000000008, 64'h0000000000000001, 64'h0000000000000000, 1'b1};
      35:      return {1'b1, 64'h0000000000000014, 64'h0000000000001111, 64'h0000000000000000, 1'b1};
      36:      return {1'b0, 64'h0000000000000014, 64'h0000000000000000, 64'h0000000000222222, 1'b0};
      37:      return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000002, 1'b0};
      38:      return {1'b0, 64'h000000000000001c, 64'h0000000000000000, 64'h00000000000001ff, 1'b0};
      39:      return {1'b1, 64'h0000000000000008, 64'h0000000000000010, 64'h0000000000000000, 1'b0};
      40:      return {1'b0, 64'h000000000000001c, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      41:      return {1'b0, 64'h000000000000000c, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      42:      return {1'b1, 64'h0000000000000014, 64'h0000000000001111, 64'h0000000000000000, 1'b0};
      43:      return {1'b0, 64'h0000000000000014, 64'h0000000000000000, 64'h0000000000001111, 1'b0};
      44:      return {1'b1, 64'h0000000000000070, 64'h0000000011223344, 64'h0000000000000000, 1'b0};
      45:      return {1'b1, 64'h0000000000000074, 64'h0000000055667788, 64'h0000000000000000, 1'b0};
      46:      return {1'b1, 64'h0000000500000070, 64'h00000000deadbeef, 64'h0000000000000000, 1'b0};
      47:      return {1'b1, 64'h0000000000000071, 64'h0000000000000000, 64'h0000000000000000, 1'b1};
      48:      return {1'b0, 64'h0000000000000070, 64'h0000000000000000, 64'h0000000011ad33ef, 1'b0};
      49:      return {1'b0, 64'h0000000000000074, 64'h0000000000000000, 64'h0000000055667788, 1'b0};
      50:      return {1'b1, 64'h0000001000000070, 64'h0000000000000000, 64'h0000000000000000, 1'b1};
      51:      return {1'b0, 64'h0000000000000070, 64'h0000000000000000, 64'h0000000011ad33ef, 1'b0};
      52:      return {1'b0, 64'h0000000300000070, 64'h0000000000000000, 64'h0000000000000000, 1'b1};
      53:      return {1'b1, 64'h0000000000000078, 64'h0000000000000001, 64'h0000000000000000, 1'b1};
      54:      return {1'b0, 64'h0000000000000078, 64'h0000000000000000, 64'h0000000000000000, 1'b1};
      55:      return {1'b0, 64'h0000000000000030, 64'h0000000000000000, 64'h0000000000001357, 1'b0};
      default: $fatal(1, "Invalid tl vector %0d", index);
    endcase
  endfunction
endpackage

// Bind the pu tl stimulus and response signals to the design under test.
module ntm_accelerator_pu_tl_design (
  // Clock, reset and transfer signals for the NTM accelerator PU tl design.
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
  // Working values for a ready.
  wire        a_ready;
  wire        d_valid;
  wire [ 2:0] d_opcode;
  wire [ 1:0] d_param;
  wire [ 2:0] d_size;
  wire [ 3:0] d_source;
  wire        d_sink;
  wire        d_denied;
  wire [31:0] d_data;
  wire        d_corrupt;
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
  integer        phase;
  logic   [46:0] held;
  // Working values for response.
  wire    [46:0] response = {d_opcode, d_param, d_size, d_source, d_sink, d_denied, d_data, d_corrupt};
  wire    [ 3:0] lanes = a[35:32] == 0 ? 4'hf : a[35:32];


  // Connect the design under test to the verification signals.
  accelerator_pu_tl u_dut (
    .clk      (clk),
    .rst      (!rst_n),
    .a_valid  (phase == 1),
    .a_opcode (!op ? 3'd4 : lanes == 4'hf ? 3'd0 : 3'd1),
    .a_param  (3'b0),
    .a_size   (3'd2),
    .a_source (4'd3),
    .a_address(a[31:0]),
    .a_mask   (lanes),
    .a_data   (b[31:0]),
    .a_corrupt(a[36]),
    .a_ready  (a_ready),
    .d_valid  (d_valid),
    .d_opcode (d_opcode),
    .d_param  (d_param),
    .d_size   (d_size),
    .d_source (d_source),
    .d_sink   (d_sink),
    .d_denied (d_denied),
    .d_data   (d_data),
    .d_corrupt(d_corrupt),
    .irq      (irq),
    .d_ready  (phase == 3)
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
      if (issue) phase <= 1;
      else if (phase == 1 && a_ready) phase <= 2;
      else if (phase == 2 && d_valid) begin
        held  <= response;
        phase <= 3;
      end else if (phase == 3) begin
        if (d_valid !== 1 || response !== held || d_param !== 0 || d_sink !== 0)
          $fatal(1, "Invalid or unstable TileLink D channel");
        if (d_source !== 3 || d_opcode !== (op ? 0 : 1) || d_size !== 2 || d_corrupt !== (d_denied && !op))
          $fatal(1, "Invalid TileLink response");
        flag   <= d_denied;
        result <= d_data;
        ready  <= 1;
        phase  <= 0;
      end
    end
  end
endmodule
