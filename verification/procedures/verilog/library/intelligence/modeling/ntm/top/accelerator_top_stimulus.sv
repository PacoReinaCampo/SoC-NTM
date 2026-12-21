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

`timescale 1ns/1ps

// One head and one row, W=3. Check both memory readout and controller output.
// op=0: V[0]=a, P[0]=b, Y=a*b/2. op=1: B=b, Q=a, Y=a*sigmoid(b).
package ntm_accelerator_intelligence_data;
  import ntm_accelerator_vectors::*;
  localparam int COUNT = 14;
  localparam int TOLERANCE = 2048;  // Binary64 ulps after repeated squaring.
  function automatic vector_t get_vector(input int index);
    case (index)
      0: return {1'b0, 64'h3ff0000000000000, 64'h3ff0000000000000, 64'h3fe0000000000000, 1'b0};
      1: return {1'b0, 64'hbfe0000000000000, 64'h4000000000000000, 64'hbfe0000000000000, 1'b0};
      2: return {1'b0, 64'h3fd0000000000000, 64'hbff8000000000000, 64'hbfc8000000000000, 1'b0};
      3: return {1'b0, 64'hbff0000000000000, 64'hbfd0000000000000, 64'h3fc0000000000000, 1'b0};
      4: return {1'b0, 64'h4000000000000000, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      5: return {1'b1, 64'h3ff0000000000000, 64'h3ff0000000000000, 64'h3fe764d4f5d5a2bd, 1'b0};
      6: return {1'b1, 64'hbfe0000000000000, 64'h4000000000000000, 64'hbfdc2f7d5a8a79c9, 1'b0};
      7: return {1'b1, 64'h3fd0000000000000, 64'hbff8000000000000, 64'h3fa759b8355a1bb0, 1'b0};
      8: return {1'b1, 64'hbff0000000000000, 64'hbfd0000000000000, 64'hbfdc054cda8768fa, 1'b0};
      9: return {1'b1, 64'h4000000000000000, 64'h0000000000000000, 64'h3ff0000000000000, 1'b0};
      // a=0 selects four LSTM updates. N=2, W=1, V=D=P=Q=1, B=b, Y=R+H.
      // Gamma is the previous hidden value. Both shift entries are equal, so
      // causal convolution produces distinct slot weights after reset.
      10: return {1'b0, 64'b0, 64'h3fe0000000000000, 64'h3ffb410e1a3558b2, 1'b0};
      11: return {1'b0, 64'b0, 64'h3fd0000000000000, 64'h3ff8d656b31e5026, 1'b0};
      // op=1, a=0 selects W[2,3] with X=[1,0,0], Q=[0,1] or a two-slot read.
      12: return {1'b1, 64'b0, 64'b0, 64'h3fec2f7d5a8a79c9, 1'b0};
      13: return {1'b1, 64'b0, 64'h3ff0000000000000, 64'h3fd0000000000000, 1'b0};
      default: $fatal(1, "Invalid frame %0d", index);
    endcase
  endfunction
endpackage

module ntm_accelerator_intelligence_design (
  input wire clk, rst_n, start, op,
  input wire [63:0] a, b,
  output wire ready,
  output wire [63:0] result,
  output wire flag
);
  wire valid, complete, v_req, p_req;
  reg v_seen, p_seen;
  localparam [63:0] ONE = 64'h3ff0000000000000;
  wire matrix_case = op && a == 0 && b == 0;
  wire read_case = op && a == 0 && b == ONE;
  wire w_req, row_req, x_req, q_req;
  reg [2:0] w_index;
  reg x_seen, q_seen;
  // W is streamed in row order as [0,1,0,2,0,0].
  wire [63:0] w_data = !matrix_case ? 0 : w_index == 1 ? ONE : w_index == 3 ? 64'h4000000000000000 : 0;
  wire [63:0] x_data = matrix_case && !x_seen ? ONE : 0;
  wire [63:0] v_data = v_seen ? 0 : read_case ? ONE : !op ? a : 0;
  wire [63:0] p_data = p_seen ? 0 : read_case ? ONE : !op ? b : 0;
  wire [63:0] b_data = op && a != 0 ? b : 0;
  wire [63:0] q_data = matrix_case && q_seen ? ONE : op ? a : 0;
  wire recurrent = !op && a == 0;
  wire lstm_valid, lstm_done;
  wire [63:0] fnn_y, lstm_y;
  assign ready = recurrent ? lstm_done : complete;
  assign result = recurrent ? lstm_y : fnn_y;
  assign flag = 1'b0;

  always @(posedge clk) begin
    if (!rst_n || start) begin
      w_index <= 0;
      x_seen <= 0;
      q_seen <= 0;
      v_seen <= 0;
      p_seen <= 0;
    end else begin
      if (w_req) begin
        if (matrix_case && row_req !== (w_index == 0 || w_index == 3)) $fatal(1, "W row boundary");
        w_index <= w_index + 1;
      end
      if (x_req) x_seen <= 1;
      if (q_req) q_seen <= 1;
      if (complete && matrix_case && w_index != 6) $fatal(1, "W sample count");
      if (ready) $display("NTM_Y %016h", result);
      if (v_req) v_seen <= 1;
      if (p_req) p_seen <= 1;
      if (complete !== valid || lstm_done !== lstm_valid) $fatal(1, "Expected one valid Y at completion");
    end
  end

  accelerator_top dut (
    .CLK(clk),
    .RST(rst_n),
    .START(start && !recurrent),
    .READY(complete),
    .W_IN_L_ENABLE(1'b1),
    .W_OUT_L_ENABLE(row_req),
    .W_IN_X_ENABLE(1'b1),
    .W_OUT_X_ENABLE(w_req),
    .K_IN_I_ENABLE(1'b1),
    .K_OUT_I_ENABLE(),
    .K_IN_L_ENABLE(1'b1),
    .K_OUT_L_ENABLE(),
    .K_IN_K_ENABLE(1'b1),
    .K_OUT_K_ENABLE(),
    .U_IN_L_ENABLE(1'b1),
    .U_OUT_L_ENABLE(),
    .U_IN_P_ENABLE(1'b1),
    .U_OUT_P_ENABLE(),
    .V_IN_L_ENABLE(1'b1),
    .V_OUT_L_ENABLE(),
    .V_IN_S_ENABLE(1'b1),
    .V_OUT_S_ENABLE(v_req),
    .D_IN_I_ENABLE(1'b1),
    .D_OUT_I_ENABLE(),
    .D_IN_L_ENABLE(1'b1),
    .D_OUT_L_ENABLE(),
    .D_IN_M_ENABLE(1'b1),
    .D_OUT_M_ENABLE(),
    .B_IN_ENABLE(1'b1),
    .B_OUT_ENABLE(),
    .X_IN_ENABLE(1'b1),
    .X_OUT_ENABLE(x_req),
    .P_IN_I_ENABLE(1'b1),
    .P_OUT_I_ENABLE(),
    .P_IN_Y_ENABLE(1'b1),
    .P_OUT_Y_ENABLE(),
    .P_IN_K_ENABLE(1'b1),
    .P_OUT_K_ENABLE(p_req),
    .Q_IN_Y_ENABLE(1'b1),
    .Q_OUT_Y_ENABLE(),
    .Q_IN_L_ENABLE(1'b1),
    .Q_OUT_L_ENABLE(q_req),
    .SIZE_X_IN(matrix_case ? 4'd3 : 4'd1),
    .SIZE_Y_IN(4'd1),
    .SIZE_N_IN(read_case ? 4'd2 : 4'd1),
    .SIZE_W_IN(read_case ? 4'd1 : 4'd3),
    .SIZE_L_IN(matrix_case ? 4'd2 : 4'd1),
    .SIZE_R_IN(4'd1),
    .W_IN(w_data),
    .K_IN(64'b0),
    .U_IN(64'b0),
    .V_IN(v_data),
    .D_IN(64'b0),
    .B_IN(b_data),
    .X_IN(x_data),
    .P_IN(p_data),
    .Q_IN(q_data),
    .Y_OUT_ENABLE(valid),
    .Y_OUT(fnn_y)
  );

  accelerator_top #(.SIZE_T(5), .USE_LSTM(1)) lstm_dut (
    .CLK(clk),
    .RST(rst_n),
    .START(start && recurrent),
    .READY(lstm_done),
    .W_IN_L_ENABLE(1'b1),
    .W_OUT_L_ENABLE(),
    .W_IN_X_ENABLE(1'b1),
    .W_OUT_X_ENABLE(),
    .K_IN_I_ENABLE(1'b1),
    .K_OUT_I_ENABLE(),
    .K_IN_L_ENABLE(1'b1),
    .K_OUT_L_ENABLE(),
    .K_IN_K_ENABLE(1'b1),
    .K_OUT_K_ENABLE(),
    .U_IN_L_ENABLE(1'b1),
    .U_OUT_L_ENABLE(),
    .U_IN_P_ENABLE(1'b1),
    .U_OUT_P_ENABLE(),
    .V_IN_L_ENABLE(1'b1),
    .V_OUT_L_ENABLE(),
    .V_IN_S_ENABLE(1'b1),
    .V_OUT_S_ENABLE(),
    .D_IN_I_ENABLE(1'b1),
    .D_OUT_I_ENABLE(),
    .D_IN_L_ENABLE(1'b1),
    .D_OUT_L_ENABLE(),
    .D_IN_M_ENABLE(1'b1),
    .D_OUT_M_ENABLE(),
    .B_IN_ENABLE(1'b1),
    .B_OUT_ENABLE(),
    .X_IN_ENABLE(1'b1),
    .X_OUT_ENABLE(),
    .P_IN_I_ENABLE(1'b1),
    .P_OUT_I_ENABLE(),
    .P_IN_Y_ENABLE(1'b1),
    .P_OUT_Y_ENABLE(),
    .P_IN_K_ENABLE(1'b1),
    .P_OUT_K_ENABLE(),
    .Q_IN_Y_ENABLE(1'b1),
    .Q_OUT_Y_ENABLE(),
    .Q_IN_L_ENABLE(1'b1),
    .Q_OUT_L_ENABLE(),
    .SIZE_X_IN(4'd1),
    .SIZE_Y_IN(4'd1),
    .SIZE_N_IN(4'd2),
    .SIZE_W_IN(4'd1),
    .SIZE_L_IN(4'd1),
    .SIZE_R_IN(4'd1),
    .W_IN(64'b0),
    .K_IN(64'b0),
    .U_IN(64'b0),
    .V_IN(64'h3ff0000000000000),
    .D_IN(64'h3ff0000000000000),
    .B_IN(b),
    .X_IN(64'b0),
    .P_IN(64'h3ff0000000000000),
    .Q_IN(64'h3ff0000000000000),
    .Y_OUT_ENABLE(lstm_valid),
    .Y_OUT(lstm_y)
  );
endmodule
