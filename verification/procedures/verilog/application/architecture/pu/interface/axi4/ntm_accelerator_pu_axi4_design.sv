`timescale 1ns / 1ps

// Define the expected responses and stimulus for the pu axi4 tests.
package ntm_accelerator_pu_axi4_data_pkg;
  import ntm_accelerator_vectors_pkg::*;
  import ntm_accelerator_pu_steps_pkg::*;
  // A, B, command (start / subtract), done, result at byte offsets 0, 4, 8, 12, 16.
  // A[35:32] overrides WSTRB. Bits 36, 37 and 38 select W before AW, two beats and WRAP.
  localparam int COUNT = 59 + ARCH_COUNT;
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
      50:      return {1'b1, 64'h0000003000000070, 64'h8877665544332211, 64'h0000000000000000, 1'b0};
      51:      return {1'b0, 64'h0000002000000070, 64'h0000000000000000, 64'h8877665544332211, 1'b0};
      52:      return {1'b0, 64'h0000006000000070, 64'h0000000000000000, 64'h0000000000000000, 1'b1};
      53:      return {1'b1, 64'h0000004000000070, 64'h0000000000000000, 64'h0000000000000000, 1'b1};
      54:      return {1'b0, 64'h0000000000000070, 64'h0000000000000000, 64'h0000000044332211, 1'b0};
      55:      return {1'b0, 64'h0000000000000074, 64'h0000000000000000, 64'h0000000088776655, 1'b0};
      56:      return {1'b1, 64'h0000000000000078, 64'h0000000000000001, 64'h0000000000000000, 1'b1};
      57:      return {1'b0, 64'h0000000000000078, 64'h0000000000000000, 64'h0000000000000000, 1'b1};
      58:      return {1'b0, 64'h0000000000000030, 64'h0000000000000000, 64'h0000000000001357, 1'b0};
      default: $fatal(1, "Invalid axi4 vector %0d", index);
    endcase
  endfunction
endpackage

// Bind the pu axi4 stimulus and response signals to the design under test.
module ntm_accelerator_pu_axi4_design (
  // Clock, reset and transfer signals for the NTM accelerator PU AXI4 design.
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
  // Legal phases of the NTM accelerator PU AXI4 design sequence.
  typedef enum {
    STATE_IDLE,
    STATE_SEND_AW,
    STATE_SEND_W,
    STATE_SEND_AR,
    STATE_STALL_RSP,
    STATE_ACCEPT_RSP
  } phase_t;
  // Write channel handshake and response signals.
  wire        awready;
  wire        wready;
  wire [ 3:0] bid;
  wire [ 1:0] bresp;
  wire        bvalid;
  wire        arready;
  wire [ 3:0] rid;
  wire [31:0] rdata;
  wire [ 1:0] rresp;
  wire        rlast;
  wire        rvalid;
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
  phase_t        phase;
  wire           aw = phase == STATE_SEND_AW;
  wire           wd = phase == STATE_SEND_W;
  wire           ar = phase == STATE_SEND_AR;
  wire           accept = phase == STATE_ACCEPT_RSP;
  // Local storage for second.
  logic          second;
  // Working values for data first.
  wire           data_first = a[36];
  wire           two_beats = a[37];
  wire    [ 1:0] burst = a[38] ? 2'd2 : 2'd1;
  wire           last = !two_beats || second;
  wire    [38:0] response = op ? {bid, bresp, 33'b0} : {rid, rresp, rlast, rdata};
  // Local storage for held.
  logic   [38:0] held;
  // Local storage for lanes.
  wire    [ 3:0] lanes = a[35:32] == 0 ? 4'hf : a[35:32];

  // Connect the design under test to the verification signals.
  accelerator_pu_axi4 u_dut (
    .aclk    (clk),
    .aresetn (rst_n),
    .awid    (4'd5),
    .awaddr  (a[31:0]),
    .awlen   ({7'b0, two_beats}),
    .awsize  (3'd2),
    .awburst (burst),
    .awlock  (1'b0),
    .awcache (4'b0),
    .awprot  (3'b0),
    .awqos   (4'b0),
    .awregion(4'b0),
    .awvalid (aw),
    .awready (awready),
    .wdata   (second ? b[63:32] : b[31:0]),
    .wstrb   (lanes),
    .wlast   (last),
    .wvalid  (wd),
    .wready  (wready),
    .bid     (bid),
    .bresp   (bresp),
    .bvalid  (bvalid),
    .bready  (op && accept),
    .arid    (4'd7),
    .araddr  (a[31:0]),
    .arlen   ({7'b0, two_beats}),
    .arsize  (3'd2),
    .arburst (burst),
    .arlock  (1'b0),
    .arcache (4'b0),
    .arprot  (3'b0),
    .arqos   (4'b0),
    .arregion(4'b0),
    .arvalid (ar),
    .arready (arready),
    .rid     (rid),
    .rdata   (rdata),
    .rresp   (rresp),
    .rlast   (rlast),
    .rvalid  (rvalid),
    .rready  (!op && accept),
    .irq     (irq)
  );

  // Check the observed transfer against the expected result.
  always @(posedge clk) begin : p_check_transfer
    ready <= 0;
    if (!rst_n) begin
      phase  <= STATE_IDLE;
      second <= 0;
      result <= 0;
      flag   <= 0;
    end else begin
      if (ready && a[63] && irq !== a[62]) $fatal(1, "Unexpected aggregate IRQ");
      if (ready && !a[63] && !op && a[31:0] == 12 && irq !== result[0]) $fatal(1, "IRQ disagrees with DONE");
      case (phase)
        STATE_IDLE:
        if (issue) begin
          second <= 0;
          result <= 0;
          flag   <= 0;
          if (!op) phase <= STATE_SEND_AR;
          else if (data_first) phase <= STATE_SEND_W;
          else phase <= STATE_SEND_AW;
        end
        STATE_SEND_AW:
        if (awready) begin
          if (!data_first) phase <= STATE_SEND_W;
          else if (two_beats) begin
            second <= 1;
            phase  <= STATE_SEND_W;
          end else phase <= STATE_STALL_RSP;
        end
        STATE_SEND_W:
        if (wready) begin
          if (data_first && !second) phase <= STATE_SEND_AW;
          else if (!last) second <= 1;
          else phase <= STATE_STALL_RSP;
        end
        STATE_SEND_AR: if (arready) phase <= STATE_STALL_RSP;
        STATE_STALL_RSP:
        if (op ? bvalid : rvalid) begin
          held  <= response;
          phase <= STATE_ACCEPT_RSP;
        end
        STATE_ACCEPT_RSP: begin
          if (response !== held || (op ? bvalid : rvalid) !== 1) $fatal(1, "Unstable AXI response under backpressure");
          if (op) begin
            if (bid !== 5 || bresp[0] !== 0) $fatal(1, "Invalid AXI write response");
            flag <= bresp[1];
          end else begin
            if (rid !== 7 || rresp[0] !== 0 || rlast !== last) $fatal(1, "Invalid AXI read response");
            if (second && flag !== rresp[1]) $fatal(1, "Unexpected AXI burst error");
            flag <= rresp[1];
            if (second) result[63:32] <= rdata;
            else result[31:0] <= rdata;
          end
          if (op || last) begin
            ready <= 1;
            phase <= STATE_IDLE;
          end else begin
            second <= 1;
            phase  <= STATE_STALL_RSP;
          end
        end
      endcase
    end
  end
endmodule
