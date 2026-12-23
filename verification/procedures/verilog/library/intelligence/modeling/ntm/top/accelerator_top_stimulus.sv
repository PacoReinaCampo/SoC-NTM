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

`timescale 1ns / 1ps

// One head and one row, W=3. Check both memory readout and controller output.
// op=0: V[0]=a, P[0]=b, Y=a*b/2. op=1: B=b, Q=a, Y=a*sigmoid(b).
package ntm_accelerator_intelligence_data_pkg;
  import ntm_accelerator_vectors_pkg::*;
  // Reference value for count.
  localparam int COUNT = 14;
  localparam int TOLERANCE = 2048;  // Binary64 ulps after repeated squaring.
  function automatic vector_t get_vector(
  // Index of the current sample.
                                         input int index);
    case (index)
      0:       return {1'b0, 64'h3ff0000000000000, 64'h3ff0000000000000, 64'h3fe0000000000000, 1'b0};
      1:       return {1'b0, 64'hbfe0000000000000, 64'h4000000000000000, 64'hbfe0000000000000, 1'b0};
      2:       return {1'b0, 64'h3fd0000000000000, 64'hbff8000000000000, 64'hbfc8000000000000, 1'b0};
      3:       return {1'b0, 64'hbff0000000000000, 64'hbfd0000000000000, 64'h3fc0000000000000, 1'b0};
      4:       return {1'b0, 64'h4000000000000000, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      5:       return {1'b1, 64'h3ff0000000000000, 64'h3ff0000000000000, 64'h3fe764d4f5d5a2bd, 1'b0};
      6:       return {1'b1, 64'hbfe0000000000000, 64'h4000000000000000, 64'hbfdc2f7d5a8a79c9, 1'b0};
      7:       return {1'b1, 64'h3fd0000000000000, 64'hbff8000000000000, 64'h3fa759b8355a1bb0, 1'b0};
      8:       return {1'b1, 64'hbff0000000000000, 64'hbfd0000000000000, 64'hbfdc054cda8768fa, 1'b0};
      9:       return {1'b1, 64'h4000000000000000, 64'h0000000000000000, 64'h3ff0000000000000, 1'b0};
      // a=0 selects four LSTM updates. N=2, W=1, V=D=P=Q=1, B=b, Y=R+H.
      // Gamma is the previous hidden value. Both shift entries are equal, so
      // causal convolution produces distinct slot weights after reset.
      10:      return {1'b0, 64'b0, 64'h3fe0000000000000, 64'h3ffb410e1a3558b2, 1'b0};
      11:      return {1'b0, 64'b0, 64'h3fd0000000000000, 64'h3ff8d656b31e5026, 1'b0};
      // op=1, a=0 selects W[2,3] with X=[1,0,0], Q=[0,1] or a two-slot read.
      12:      return {1'b1, 64'b0, 64'b0, 64'h3fec2f7d5a8a79c9, 1'b0};
      13:      return {1'b1, 64'b0, 64'h3ff0000000000000, 64'h3fd0000000000000, 1'b0};
      default: $fatal(1, "Invalid frame %0d", index);
    endcase
  endfunction
endpackage

// Bind the intelligence stimulus and response signals to the design under test.
module ntm_accelerator_intelligence_design (
  // Clock, reset and transfer signals for the NTM accelerator intelligence design.
  input  wire        clk,
  input  wire        rst_n,
  input  wire        start,
  input  wire        op,
  input  wire [63:0] a,
  input  wire [63:0] b,
  output wire        ready,
  output wire [63:0] result,
  output wire        flag
);
  // Binary64 representation of one.
  localparam [63:0] ONE = 64'h3ff0000000000000;
  // Working values for valid.
  wire        valid;
  wire        complete;
  wire        v_req;
  wire        p_req;
  // Working values for v seen.
  reg         v_seen;
  reg         p_seen;
  // Select the matrix or read test and track the data requests.
  wire        matrix_case = op && a == 0 && b == 0;
  wire        read_case = op && a == 0 && b == ONE;
  wire        w_req;
  wire        row_req;
  wire        x_req;
  wire        q_req;
  // Working values for w index.
  reg  [ 2:0] w_index;
  reg         x_seen;
  reg         q_seen;
  // W is streamed in row order as [0,1,0,2,0,0].
  wire [63:0] w_data = !matrix_case ? 0 : w_index == 1 ? ONE : w_index == 3 ? 64'h4000000000000000 : 0;
  wire [63:0] x_data = matrix_case && !x_seen ? ONE : 0;
  wire [63:0] v_data = v_seen ? 0 : read_case ? ONE : !op ? a : 0;
  wire [63:0] p_data = p_seen ? 0 : read_case ? ONE : !op ? b : 0;
  wire [63:0] b_data = op && a != 0 ? b : 0;
  wire [63:0] q_data = matrix_case && q_seen ? ONE : op ? a : 0;
  wire        recurrent = !op && a == 0;
  wire        lstm_valid;
  wire        lstm_done;
  wire [63:0] fnn_y;
  wire [63:0] lstm_y;
  assign ready  = recurrent ? lstm_done : complete;
  assign result = recurrent ? lstm_y : fnn_y;
  assign flag   = 1'b0;

  // Check the observed transfer against the expected result.
  always @(posedge clk) begin : p_check_transfer
    if (!rst_n || start) begin
      w_index <= 0;
      x_seen  <= 0;
      q_seen  <= 0;
      v_seen  <= 0;
      p_seen  <= 0;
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

  // Connect the design under test to the verification signals.
  accelerator_top u_dut (
    .clk           (clk),
    .rst           (rst_n),
    .start         (start && !recurrent),
    .ready         (complete),
    .w_in_l_enable (1'b1),
    .w_out_l_enable(row_req),
    .w_in_x_enable (1'b1),
    .w_out_x_enable(w_req),
    .k_in_i_enable (1'b1),
    .k_out_i_enable(),
    .k_in_l_enable (1'b1),
    .k_out_l_enable(),
    .k_in_k_enable (1'b1),
    .k_out_k_enable(),
    .u_in_l_enable (1'b1),
    .u_out_l_enable(),
    .u_in_p_enable (1'b1),
    .u_out_p_enable(),
    .v_in_l_enable (1'b1),
    .v_out_l_enable(),
    .v_in_s_enable (1'b1),
    .v_out_s_enable(v_req),
    .d_in_i_enable (1'b1),
    .d_out_i_enable(),
    .d_in_l_enable (1'b1),
    .d_out_l_enable(),
    .d_in_m_enable (1'b1),
    .d_out_m_enable(),
    .b_in_enable   (1'b1),
    .b_out_enable  (),
    .x_in_enable   (1'b1),
    .x_out_enable  (x_req),
    .p_in_i_enable (1'b1),
    .p_out_i_enable(),
    .p_in_y_enable (1'b1),
    .p_out_y_enable(),
    .p_in_k_enable (1'b1),
    .p_out_k_enable(p_req),
    .q_in_y_enable (1'b1),
    .q_out_y_enable(),
    .q_in_l_enable (1'b1),
    .q_out_l_enable(q_req),
    .size_x_in     (matrix_case ? 4'd3 : 4'd1),
    .size_y_in     (4'd1),
    .size_n_in     (read_case ? 4'd2 : 4'd1),
    .size_w_in     (read_case ? 4'd1 : 4'd3),
    .size_l_in     (matrix_case ? 4'd2 : 4'd1),
    .size_r_in     (4'd1),
    .w_in          (w_data),
    .k_in          (64'b0),
    .u_in          (64'b0),
    .v_in          (v_data),
    .d_in          (64'b0),
    .b_in          (b_data),
    .x_in          (x_data),
    .p_in          (p_data),
    .q_in          (q_data),
    .y_out_enable  (valid),
    .y_out         (fnn_y)
  );

  // Connect the LSTM design under test to its local interface.
  accelerator_top #(
    .SIZE_T  (5),
    .USE_LSTM(1)
  ) u_lstm_dut (
    .clk           (clk),
    .rst           (rst_n),
    .start         (start && recurrent),
    .ready         (lstm_done),
    .w_in_l_enable (1'b1),
    .w_out_l_enable(),
    .w_in_x_enable (1'b1),
    .w_out_x_enable(),
    .k_in_i_enable (1'b1),
    .k_out_i_enable(),
    .k_in_l_enable (1'b1),
    .k_out_l_enable(),
    .k_in_k_enable (1'b1),
    .k_out_k_enable(),
    .u_in_l_enable (1'b1),
    .u_out_l_enable(),
    .u_in_p_enable (1'b1),
    .u_out_p_enable(),
    .v_in_l_enable (1'b1),
    .v_out_l_enable(),
    .v_in_s_enable (1'b1),
    .v_out_s_enable(),
    .d_in_i_enable (1'b1),
    .d_out_i_enable(),
    .d_in_l_enable (1'b1),
    .d_out_l_enable(),
    .d_in_m_enable (1'b1),
    .d_out_m_enable(),
    .b_in_enable   (1'b1),
    .b_out_enable  (),
    .x_in_enable   (1'b1),
    .x_out_enable  (),
    .p_in_i_enable (1'b1),
    .p_out_i_enable(),
    .p_in_y_enable (1'b1),
    .p_out_y_enable(),
    .p_in_k_enable (1'b1),
    .p_out_k_enable(),
    .q_in_y_enable (1'b1),
    .q_out_y_enable(),
    .q_in_l_enable (1'b1),
    .q_out_l_enable(),
    .size_x_in     (4'd1),
    .size_y_in     (4'd1),
    .size_n_in     (4'd2),
    .size_w_in     (4'd1),
    .size_l_in     (4'd1),
    .size_r_in     (4'd1),
    .w_in          (64'b0),
    .k_in          (64'b0),
    .u_in          (64'b0),
    .v_in          (64'h3ff0000000000000),
    .d_in          (64'h3ff0000000000000),
    .b_in          (b),
    .x_in          (64'b0),
    .p_in          (64'h3ff0000000000000),
    .q_in          (64'h3ff0000000000000),
    .y_out_enable  (lstm_valid),
    .y_out         (lstm_y)
  );
endmodule
