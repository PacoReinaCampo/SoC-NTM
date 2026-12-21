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
  parameter ENABLE_ACCELERATOR_TOP = 1'b1,
  parameter integer SIZE_T = 3,
  parameter USE_LSTM = 0
) (
  input wire clk, rst_n, access_en, wr,
  input wire [31:0] addr, wdata,
  input wire [3:0] strb,
  output reg [31:0] rdata,
  output reg error,
  output wire irq
);

  reg [31:0] lhs, rhs, sizes;
  reg [63:0] samples [0:8];
  reg [63:0] y_sample;
  reg [15:0] value;
  reg [8:0] push;
  reg start_ntm, start_alu, subtract, busy, done, valid, abort_op, running_ntm;
  wire [63:0] sum, y_out;
  wire [8:0] req;
  wire [18:0] enables;
  wire ready_ntm, ready_alu, y_valid;
  wire core_rst_n = rst_n && !abort_op;
  wire ntm_rst_n = core_rst_n && busy && running_ntm;
  wire [31:0] mask = {{8{strb[3]}}, {8{strb[2]}}, {8{strb[1]}}, {8{strb[0]}}};
  wire [31:0] data = wdata & mask;
  wire [3:0] slot = addr[6:3] - 4'd6;
  wire sample_sel = addr >= 32'h30 && addr < 32'h78;
  integer i;

  // Validate at START so BackBone can update dimensions in two transfers.
  reg valid_sizes;
  wire [31:0] next_sizes = (sizes & ~mask) | data;
  wire next_valid = (next_sizes[3:0] >= 1 && next_sizes[3:0] <= 4) &&
                    (next_sizes[7:4] >= 1 && next_sizes[7:4] <= 4) &&
                    (next_sizes[11:8] >= 1 && next_sizes[11:8] <= 4) &&
                    (next_sizes[15:12] >= 1 && next_sizes[15:12] <= 4) &&
                    (next_sizes[19:16] >= 1 && next_sizes[19:16] <= 4) &&
                    (next_sizes[23:20] >= 1 && next_sizes[23:20] <= 4);

  assign irq = done;
  assign req[0] = enables[0] | enables[1];
  assign req[1] = enables[2] | enables[3] | enables[4];
  assign req[2] = enables[5] | enables[6];
  assign req[3] = enables[7] | enables[8];
  assign req[4] = enables[9] | enables[10] | enables[11];
  assign req[5] = enables[12];
  assign req[6] = enables[13];
  assign req[7] = enables[14] | enables[15] | enables[16];
  assign req[8] = enables[17] | enables[18];

  always @* begin
    error = |addr[1:0];
    rdata = 0;
    case (addr)
      32'h00: rdata = lhs;
      32'h04: rdata = rhs;
      32'h08: error = !wr || (data[0] && (busy || (data[2] && (!ENABLE_ACCELERATOR_TOP || !valid_sizes))));
      32'h0c: begin rdata = {29'b0, valid, busy, done}; error = wr; end
      32'h10: begin rdata = {16'b0, value}; error = wr; end
      32'h14: begin rdata = sizes; error = wr && busy; end
      32'h18: error = !wr || !running_ntm || !busy;
      32'h1c: begin rdata = {23'b0, req}; error = wr; end
      32'h28: begin rdata = y_sample[31:0]; error = wr; end
      32'h2c: begin rdata = y_sample[63:32]; error = wr; end
      default: begin
        if (sample_sel) rdata = addr[2] ? samples[slot][63:32] : samples[slot][31:0];
        else error = 1;
      end
    endcase
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      lhs <= 0;
      rhs <= 0;
      sizes <= 32'h00222222;
      valid_sizes <= 1;
      value <= 0;
      y_sample <= 0;
      for (i = 0; i < 9; i = i + 1) samples[i] <= 0;
      push <= 0;
      start_alu <= 0;
      start_ntm <= 0;
      running_ntm <= 0;
      abort_op <= 0;
      subtract <= 0;
      busy <= 0;
      done <= 0;
      valid <= 0;
    end else begin
      start_alu <= 0;
      start_ntm <= 0;
      abort_op <= 0;
      push <= 0;

      if (busy && running_ntm) begin
        if (y_valid) begin
          y_sample <= y_out;
          valid <= 1;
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
              done <= 0;
              valid <= 0;
            end
            if (data[4]) begin
              abort_op <= 1;
              busy <= 0;
            end else if (data[0]) begin
              running_ntm <= data[2];
              start_ntm <= data[2];
              start_alu <= !data[2];
              subtract <= data[1];
              busy <= 1;
            end
          end
          32'h14: begin
            sizes <= next_sizes;
            valid_sizes <= next_valid;
          end
          32'h18: begin
            push <= data[8:0] & req;
          end
          default: if (sample_sel) begin
            if (addr[2]) samples[slot][63:32] <= (samples[slot][63:32] & ~mask) | data;
            else samples[slot][31:0] <= (samples[slot][31:0] & ~mask) | data;
          end
        endcase
      end
    end
  end

  accelerator_scalar_integer_adder arithmetic (
    .CLK(clk), .RST(core_rst_n), .START(start_alu), .READY(ready_alu), .OPERATION(subtract),
    .DATA_A_IN({32'b0, lhs}), .DATA_B_IN({32'b0, rhs}), .DATA_OUT(sum), .OVERFLOW_OUT()
  );

  generate
    if (ENABLE_ACCELERATOR_TOP) begin : ntm
      accelerator_top #(.SIZE_T(SIZE_T), .USE_LSTM(USE_LSTM)) core (
        .CLK(clk),
        .RST(ntm_rst_n),
        .START(start_ntm),
        .READY(ready_ntm),
        .W_IN_L_ENABLE(push[0]),
        .W_IN_X_ENABLE(push[0]),
        .W_OUT_L_ENABLE(enables[0]),
        .W_OUT_X_ENABLE(enables[1]),
        .K_IN_I_ENABLE(push[1]),
        .K_IN_L_ENABLE(push[1]),
        .K_IN_K_ENABLE(push[1]),
        .K_OUT_I_ENABLE(enables[2]),
        .K_OUT_L_ENABLE(enables[3]),
        .K_OUT_K_ENABLE(enables[4]),
        .U_IN_L_ENABLE(push[2]),
        .U_IN_P_ENABLE(push[2]),
        .U_OUT_L_ENABLE(enables[5]),
        .U_OUT_P_ENABLE(enables[6]),
        .V_IN_L_ENABLE(push[3]),
        .V_IN_S_ENABLE(push[3]),
        .V_OUT_L_ENABLE(enables[7]),
        .V_OUT_S_ENABLE(enables[8]),
        .D_IN_I_ENABLE(push[4]),
        .D_IN_L_ENABLE(push[4]),
        .D_IN_M_ENABLE(push[4]),
        .D_OUT_I_ENABLE(enables[9]),
        .D_OUT_L_ENABLE(enables[10]),
        .D_OUT_M_ENABLE(enables[11]),
        .B_IN_ENABLE(push[5]),
        .B_OUT_ENABLE(enables[12]),
        .X_IN_ENABLE(push[6]),
        .X_OUT_ENABLE(enables[13]),
        .P_IN_I_ENABLE(push[7]),
        .P_IN_Y_ENABLE(push[7]),
        .P_IN_K_ENABLE(push[7]),
        .P_OUT_I_ENABLE(enables[14]),
        .P_OUT_Y_ENABLE(enables[15]),
        .P_OUT_K_ENABLE(enables[16]),
        .Q_IN_Y_ENABLE(push[8]),
        .Q_IN_L_ENABLE(push[8]),
        .Q_OUT_Y_ENABLE(enables[17]),
        .Q_OUT_L_ENABLE(enables[18]),
        .Y_OUT_ENABLE(y_valid),
        .SIZE_X_IN(sizes[3:0]),
        .SIZE_Y_IN(sizes[7:4]),
        .SIZE_N_IN(sizes[11:8]),
        .SIZE_W_IN(sizes[15:12]),
        .SIZE_L_IN(sizes[19:16]),
        .SIZE_R_IN(sizes[23:20]),
        .W_IN(samples[0]),
        .K_IN(samples[1]),
        .U_IN(samples[2]),
        .V_IN(samples[3]),
        .D_IN(samples[4]),
        .B_IN(samples[5]),
        .X_IN(samples[6]),
        .P_IN(samples[7]),
        .Q_IN(samples[8]),
        .Y_OUT(y_out)
      );
    end else begin : disabled
      assign ready_ntm = 0;
      assign y_valid = 0;
      assign enables = 0;
      assign y_out = 0;
    end
  endgenerate
endmodule
