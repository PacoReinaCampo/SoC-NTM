////////////////////////////////////////////////////////////////////////////////
//                                            __ _      _     _               //
//                                           / _(_)    | |   | |              //
//                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |              //
//               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |              //
//              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |              //
//               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|              //
//                  | |                                                       //
//                  |_|                                                       //
//                                                                            //
//                                                                            //
//              Peripheral-NTM for MPSoC                                      //
//              Neural Turing Machine for MPSoC                               //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////
// Copyright (c) 2020-2021 by the author(s)
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
// THE SOFTWARE.
//
////////////////////////////////////////////////////////////////////////////////
// Author(s):
//   Paco Reina Campo <pacoreinacampo@queenfield.tech>

// SISD. One command stream controls one processing unit.
// PU register interface. Byte addresses, little-endian lanes, 32-bit words.
// 00/04  Scalar operands A/B. 10 returns the low 16 bits of A +/- B.
// 08     Command strobes: bit 0 start, 1 subtract, 2 select NTM, 3 acknowledge, 4 abort.
// 0C     Status: bit 0 done (IRQ), 1 busy, 2 Y valid. Acknowledge clears done and Y valid.
// 14     X,Y,N,W,L,R dimensions in consecutive nibbles, least significant first.
// 18     Push one sample per selected input. 1C holds pending requests until pushed.
// 28/2C  Last valid Y, low word first.
// 30..74 W,K,U,V,D,B,X,P,Q samples, two words each. Push and request bits use this order.
// The bus adapter checks alignment. Invalid addresses and writes to read-only words fail.
module accelerator_pu #(
  // Select the enabled datapath and its configuration.
  parameter         ENABLE_ACCELERATOR_TOP = 1'b1,
  parameter integer SIZE_T                 = 3,
  parameter         USE_LSTM               = 0
) (
  // Clock, reset and transfer signals for the PU.
  input  wire        clk,
  input  wire        rst_n,
  input  wire        access_en,
  input  wire        wr,
  input  wire [31:0] addr,
  input  wire [31:0] wdata,
  input  wire [ 3:0] strb,
  output reg  [31:0] rdata,
  output reg         error,
  output wire        irq
);

  // Working values for lhs.
  reg     [31:0] lhs;
  reg     [31:0] rhs;
  reg     [31:0] sizes;
  reg     [63:0] samples                                                         [0:8];
  reg     [63:0] y_sample;
  reg     [15:0] value;
  reg     [ 8:0] push;
  reg            start_ntm;
  reg            start_alu;
  reg            subtract;
  reg            busy;
  reg            done;
  reg            valid;
  reg            abort_op;
  reg            running_ntm;
  // Working values for sum.
  wire    [63:0] sum;
  wire    [63:0] y_out;
  wire    [ 8:0] req;
  wire    [18:0] enables;
  wire           ready_ntm;
  wire           ready_alu;
  wire           y_valid;
  wire           core_rst_n = rst_n && !abort_op;
  wire           ntm_rst_n = core_rst_n && busy && running_ntm;
  wire    [31:0] mask = {{8{strb[3]}}, {8{strb[2]}}, {8{strb[1]}}, {8{strb[0]}}};
  wire    [31:0] data = wdata & mask;
  wire    [ 3:0] slot = addr[6:3] - 4'd6;
  wire           sample_sel = addr >= 32'h30 && addr < 32'h78;
  // Index of the current element.
  integer        i;

  // Validate at START so BackBone can update dimensions in two transfers.
  reg         valid_sizes;
  // Working values for next sizes.
  wire [31:0] next_sizes = (sizes & ~mask) | data;
  wire        next_valid;
  assign
    next_valid = (next_sizes[3:0] >= 1 && next_sizes[3:0] <= 4) && (next_sizes[7:4] >= 1 && next_sizes[7:4] <= 4) &&
    (next_sizes[11:8] >= 1 && next_sizes[11:8] <= 4) && (next_sizes[15:12] >= 1 && next_sizes[15:12] <= 4) &&
    (next_sizes[19:16] >= 1 && next_sizes[19:16] <= 4) && (next_sizes[23:20] >= 1 && next_sizes[23:20] <= 4);

  assign irq    = done;
  assign req[0] = enables[0] | enables[1];
  assign req[1] = enables[2] | enables[3] | enables[4];
  assign req[2] = enables[5] | enables[6];
  assign req[3] = enables[7] | enables[8];
  assign req[4] = enables[9] | enables[10] | enables[11];
  assign req[5] = enables[12];
  assign req[6] = enables[13];
  assign req[7] = enables[14] | enables[15] | enables[16];
  assign req[8] = enables[17] | enables[18];

  // Decode the selected operation and drive the corresponding outputs.
  always @* begin : p_decode
    error = |addr[1:0];
    rdata = 0;
    case (addr)
      32'h00: rdata = lhs;
      32'h04: rdata = rhs;
      32'h08: error = !wr || (data[0] && (busy || (data[2] && (!ENABLE_ACCELERATOR_TOP || !valid_sizes))));
      32'h0c: begin
        rdata = {29'b0, valid, busy, done};
        error = wr;
      end
      32'h10: begin
        rdata = {16'b0, value};
        error = wr;
      end
      32'h14: begin
        rdata = sizes;
        error = wr && busy;
      end
      32'h18: error = !wr || !running_ntm || !busy;
      32'h1c: begin
        rdata = {23'b0, req};
        error = wr;
      end
      32'h28: begin
        rdata = y_sample[31:0];
        error = wr;
      end
      32'h2c: begin
        rdata = y_sample[63:32];
        error = wr;
      end
      default: begin
        if (sample_sel) rdata = addr[2] ? samples[slot][63:32] : samples[slot][31:0];
        else error = 1;
      end
    endcase
  end

  // Handle the register access.
  always @(posedge clk or negedge rst_n) begin : p_register_access
    if (!rst_n) begin
      lhs         <= 0;
      rhs         <= 0;
      sizes       <= 32'h00222222;
      valid_sizes <= 1;
      value       <= 0;
      y_sample    <= 0;
      for (i = 0; i < 9; i = i + 1) samples[i] <= 0;
      push        <= 0;
      start_alu   <= 0;
      start_ntm   <= 0;
      running_ntm <= 0;
      abort_op    <= 0;
      subtract    <= 0;
      busy        <= 0;
      done        <= 0;
      valid       <= 0;
    end else begin
      start_alu <= 0;
      start_ntm <= 0;
      abort_op  <= 0;
      push      <= 0;

      if (busy && running_ntm) begin
        if (y_valid) begin
          y_sample <= y_out;
          valid    <= 1;
        end
      end

      if (busy && (running_ntm ? ready_ntm : ready_alu)) begin
        if (!running_ntm) value <= sum[15:0];
        busy <= 0;
        done <= 1;
      end

      if (access_en && wr && !error) begin
        case (addr)
          32'h00: lhs <= (lhs & ~mask) | data;
          32'h04: rhs <= (rhs & ~mask) | data;
          32'h08: begin
            if (data[3] || data[4] || data[0]) begin
              done  <= 0;
              valid <= 0;
            end
            if (data[4]) begin
              abort_op <= 1;
              busy     <= 0;
            end else if (data[0]) begin
              running_ntm <= data[2];
              start_ntm   <= data[2];
              start_alu   <= !data[2];
              subtract    <= data[1];
              busy        <= 1;
            end
          end
          32'h14: begin
            sizes       <= next_sizes;
            valid_sizes <= next_valid;
          end
          32'h18: begin
            push <= data[8:0] & req;
          end
          default:
          if (sample_sel) begin
            if (addr[2]) samples[slot][63:32] <= (samples[slot][63:32] & ~mask) | data;
            else samples[slot][31:0] <= (samples[slot][31:0] & ~mask) | data;
          end
        endcase
      end
    end
  end

  // Connect the arithmetic to its local interface.
  accelerator_scalar_integer_adder arithmetic (
    .clk         (clk),
    .rst         (core_rst_n),
    .start       (start_alu),
    .ready       (ready_alu),
    .operation   (subtract),
    .data_a_in   ({32'b0, lhs}),
    .data_b_in   ({32'b0, rhs}),
    .data_out    (sum),
    .overflow_out()
  );

  generate
    // Select the NTM datapath when the accelerator is enabled.
    if (ENABLE_ACCELERATOR_TOP) begin : gen_ntm
      // Connect the core to its local interface.
      accelerator_top #(
        .SIZE_T  (SIZE_T),
        .USE_LSTM(USE_LSTM)
      ) u_core (
        .clk           (clk),
        .rst           (ntm_rst_n),
        .start         (start_ntm),
        .ready         (ready_ntm),
        .w_in_l_enable (push[0]),
        .w_in_x_enable (push[0]),
        .w_out_l_enable(enables[0]),
        .w_out_x_enable(enables[1]),
        .k_in_i_enable (push[1]),
        .k_in_l_enable (push[1]),
        .k_in_k_enable (push[1]),
        .k_out_i_enable(enables[2]),
        .k_out_l_enable(enables[3]),
        .k_out_k_enable(enables[4]),
        .u_in_l_enable (push[2]),
        .u_in_p_enable (push[2]),
        .u_out_l_enable(enables[5]),
        .u_out_p_enable(enables[6]),
        .v_in_l_enable (push[3]),
        .v_in_s_enable (push[3]),
        .v_out_l_enable(enables[7]),
        .v_out_s_enable(enables[8]),
        .d_in_i_enable (push[4]),
        .d_in_l_enable (push[4]),
        .d_in_m_enable (push[4]),
        .d_out_i_enable(enables[9]),
        .d_out_l_enable(enables[10]),
        .d_out_m_enable(enables[11]),
        .b_in_enable   (push[5]),
        .b_out_enable  (enables[12]),
        .x_in_enable   (push[6]),
        .x_out_enable  (enables[13]),
        .p_in_i_enable (push[7]),
        .p_in_y_enable (push[7]),
        .p_in_k_enable (push[7]),
        .p_out_i_enable(enables[14]),
        .p_out_y_enable(enables[15]),
        .p_out_k_enable(enables[16]),
        .q_in_y_enable (push[8]),
        .q_in_l_enable (push[8]),
        .q_out_y_enable(enables[17]),
        .q_out_l_enable(enables[18]),
        .y_out_enable  (y_valid),
        .size_x_in     (sizes[3:0]),
        .size_y_in     (sizes[7:4]),
        .size_n_in     (sizes[11:8]),
        .size_w_in     (sizes[15:12]),
        .size_l_in     (sizes[19:16]),
        .size_r_in     (sizes[23:20]),
        .w_in          (samples[0]),
        .k_in          (samples[1]),
        .u_in          (samples[2]),
        .v_in          (samples[3]),
        .d_in          (samples[4]),
        .b_in          (samples[5]),
        .x_in          (samples[6]),
        .p_in          (samples[7]),
        .q_in          (samples[8]),
        .y_out         (y_out)
      );
    end else begin : gen_disabled  // Use the fallback path when the accelerator is disabled.
      assign ready_ntm = 0;
      assign y_valid   = 0;
      assign enables   = 0;
      assign y_out     = 0;
    end
  endgenerate
endmodule
