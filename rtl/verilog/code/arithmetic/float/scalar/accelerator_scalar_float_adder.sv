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

// Control the scalar float adder operation through the START and READY handshake.
module accelerator_scalar_float_adder #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the scalar float adder.
  input      start,
  output reg ready,

  // Operation selector for the scalar float adder.
  input operation,

  // DATA
  // Input operands for the scalar float adder.
  input [DATA_SIZE-1:0] data_a_in,
  input [DATA_SIZE-1:0] data_b_in,

  // Result and status from the scalar float adder.
  output reg [DATA_SIZE-1:0] data_out,
  output reg                 overflow_out
);

  // Binary64 add/subtract. Keep three low bits for guard, round and sticky.
  // Align in bounded steps to avoid a long combinational barrel shifter.
  typedef enum logic [2:0] {
    STATE_IDLE,
    STATE_ORDER_MAG,
    STATE_ALIGN_EXP,
    STATE_COMBINE,
    STATE_NORMALIZE,
    STATE_PACK,
    STATE_WRITE_RESULT,
    STATE_FINISH
  } state_t;
  // Current control phase and working data.
  state_t        state;
  // First operand and associated working values.
  reg     [63:0] a;
  reg     [63:0] b;
  reg     [56:0] large_sig;
  reg     [56:0] small_sig;
  reg     [56:0] magnitude;
  reg     [11:0] exponent;
  reg     [11:0] distance_q;
  reg            negative;
  reg            subtract;
  // Working values for ea.
  wire    [10:0] ea = a[62:52] == 0 ? 11'd1 : a[62:52];
  wire    [10:0] eb = b[62:52] == 0 ? 11'd1 : b[62:52];
  wire    [56:0] ma = {1'b0, |a[62:52], a[51:0], 3'b000};
  wire    [56:0] mb = {1'b0, |b[62:52], b[51:0], 3'b000};
  wire    [10:0] field = magnitude[55] ? exponent[10:0] : 11'd0;
  wire           round_up = magnitude[2] && (magnitude[3] || |magnitude[1:0]);
  // Local storage for result q.
  reg     [62:0] result_q;
  // Local storage for rounded.
  wire    [62:0] rounded = {field, magnitude[54:3]} + {62'b0, round_up};

  // Sequence the scalar float adder operations.
  always @(posedge clk or negedge rst) begin : p_control
    if (!rst) begin
      state        <= STATE_IDLE;
      ready        <= 0;
      data_out     <= 0;
      overflow_out <= 0;
    end else begin
      ready <= 0;
      case (state)
        STATE_IDLE:
        if (start) begin
          a            <= data_a_in;
          b            <= {data_b_in[63] ^ operation, data_b_in[62:0]};
          overflow_out <= 0;
          state        <= STATE_ORDER_MAG;
        end
        STATE_ORDER_MAG: begin
          subtract <= a[63] ^ b[63];
          if (&a[62:52] || &b[62:52]) begin
            if ((&a[62:52] && |a[51:0]) || (&b[62:52] && |b[51:0]) || (&a[62:52] && &b[62:52] && a[63] != b[63]))
              data_out <= 64'h7ff8000000000000;
            else data_out <= &a[62:52] ? a : b;
            state <= STATE_FINISH;
          end else begin
            if (a[62:0] >= b[62:0]) begin
              large_sig  <= ma;
              small_sig  <= mb;
              negative   <= a[63];
              exponent   <= {1'b0, ea};
              distance_q <= ea - eb;
            end else begin
              large_sig  <= mb;
              small_sig  <= ma;
              negative   <= b[63];
              exponent   <= {1'b0, eb};
              distance_q <= eb - ea;
            end
            state <= STATE_ALIGN_EXP;
          end
        end
        STATE_ALIGN_EXP: begin
          if (distance_q == 0 || small_sig == 0) state <= STATE_COMBINE;
          else if (distance_q >= 56) begin
            small_sig <= 1;
            state     <= STATE_COMBINE;
          end else if (distance_q >= 8) begin
            small_sig  <= {8'b0, small_sig[56:9], |small_sig[8:0]};
            distance_q <= distance_q - 8;
          end else begin
            small_sig  <= {1'b0, small_sig[56:2], |small_sig[1:0]};
            distance_q <= distance_q - 1;
          end
        end
        STATE_COMBINE: begin
          magnitude <= subtract ? large_sig - small_sig : large_sig + small_sig;
          state     <= STATE_NORMALIZE;
        end
        STATE_NORMALIZE: begin
          if (magnitude == 0) begin
            data_out <= {negative && !subtract, 63'b0};
            state    <= STATE_FINISH;
          end else if (magnitude[56]) begin
            magnitude <= {1'b0, magnitude[56:2], |magnitude[1:0]};
            exponent  <= exponent + 1;
            state     <= STATE_PACK;
          end else if (!magnitude[55] && exponent > 1) begin
            magnitude <= magnitude << 1;
            exponent  <= exponent - 1;
          end else state <= STATE_PACK;
        end
        STATE_PACK: begin
          result_q <= rounded;
          state    <= STATE_WRITE_RESULT;
        end
        STATE_WRITE_RESULT: begin
          if (exponent >= 2047 || &result_q[62:52]) begin
            data_out     <= {negative, 11'h7ff, 52'b0};
            overflow_out <= 1;
          end else data_out <= {negative, result_q};
          state <= STATE_FINISH;
        end
        STATE_FINISH: begin
          ready <= 1;
          state <= STATE_IDLE;
        end
        default: state <= STATE_IDLE;
      endcase
    end
  end
endmodule
