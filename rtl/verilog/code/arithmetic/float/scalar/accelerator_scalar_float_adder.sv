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

module accelerator_scalar_float_adder #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input OPERATION,

  // DATA
  input [DATA_SIZE-1:0] DATA_A_IN,
  input [DATA_SIZE-1:0] DATA_B_IN,

  output reg [DATA_SIZE-1:0] DATA_OUT,
  output reg                 OVERFLOW_OUT
);

  // Binary64 add/subtract. Keep three low bits for guard, round and sticky.
  // Align in bounded steps to avoid a long combinational barrel shifter.
  typedef enum logic [2:0] {IDLE, ORDER_MAG, ALIGN_EXP, COMBINE, NORMALIZE, PACK, WRITE_RESULT, FINISH} state_t;
  state_t state;
  reg [63:0] a, b;
  reg [56:0] large_sig, small_sig, magnitude;
  reg [11:0] exponent, distance_q;
  reg negative, subtract;
  wire [10:0] ea = a[62:52] == 0 ? 11'd1 : a[62:52];
  wire [10:0] eb = b[62:52] == 0 ? 11'd1 : b[62:52];
  wire [56:0] ma = {1'b0, |a[62:52], a[51:0], 3'b000};
  wire [56:0] mb = {1'b0, |b[62:52], b[51:0], 3'b000};
  wire [10:0] field = magnitude[55] ? exponent[10:0] : 11'd0;
  wire round_up = magnitude[2] && (magnitude[3] || |magnitude[1:0]);
  reg [62:0] result_q;
  wire [62:0] rounded = {field, magnitude[54:3]} + {62'b0, round_up};

  always @(posedge CLK or negedge RST) begin
    if (!RST) begin
      state <= IDLE;
      READY <= 0;
      DATA_OUT <= 0;
      OVERFLOW_OUT <= 0;
    end else begin
      READY <= 0;
      case (state)
        IDLE: if (START) begin
          a <= DATA_A_IN;
          b <= {DATA_B_IN[63] ^ OPERATION, DATA_B_IN[62:0]};
          OVERFLOW_OUT <= 0;
          state <= ORDER_MAG;
        end
        ORDER_MAG: begin
          subtract <= a[63] ^ b[63];
          if (&a[62:52] || &b[62:52]) begin
            if ((&a[62:52] && |a[51:0]) || (&b[62:52] && |b[51:0]) ||
                (&a[62:52] && &b[62:52] && a[63] != b[63]))
              DATA_OUT <= 64'h7ff8000000000000;
            else DATA_OUT <= &a[62:52] ? a : b;
            state <= FINISH;
          end else begin
            if (a[62:0] >= b[62:0]) begin
              large_sig <= ma;
              small_sig <= mb;
              negative <= a[63];
              exponent <= {1'b0, ea};
              distance_q <= ea - eb;
            end else begin
              large_sig <= mb;
              small_sig <= ma;
              negative <= b[63];
              exponent <= {1'b0, eb};
              distance_q <= eb - ea;
            end
            state <= ALIGN_EXP;
          end
        end
        ALIGN_EXP: begin
          if (distance_q == 0 || small_sig == 0) state <= COMBINE;
          else if (distance_q >= 56) begin
            small_sig <= 1;
            state <= COMBINE;
          end else if (distance_q >= 8) begin
            small_sig <= {8'b0, small_sig[56:9], |small_sig[8:0]};
            distance_q <= distance_q - 8;
          end else begin
            small_sig <= {1'b0, small_sig[56:2], |small_sig[1:0]};
            distance_q <= distance_q - 1;
          end
        end
        COMBINE: begin
          magnitude <= subtract ? large_sig - small_sig : large_sig + small_sig;
          state <= NORMALIZE;
        end
        NORMALIZE: begin
          if (magnitude == 0) begin
            DATA_OUT <= {negative && !subtract, 63'b0};
            state <= FINISH;
          end else if (magnitude[56]) begin
            magnitude <= {1'b0, magnitude[56:2], |magnitude[1:0]};
            exponent <= exponent + 1;
            state <= PACK;
          end else if (!magnitude[55] && exponent > 1) begin
            magnitude <= magnitude << 1;
            exponent <= exponent - 1;
          end else state <= PACK;
        end
        PACK: begin
          result_q <= rounded;
          state <= WRITE_RESULT;
        end
        WRITE_RESULT: begin
          if (exponent >= 2047 || &result_q[62:52]) begin
            DATA_OUT <= {negative, 11'h7ff, 52'b0};
            OVERFLOW_OUT <= 1;
          end else DATA_OUT <= {negative, result_q};
          state <= FINISH;
        end
        FINISH: begin
          READY <= 1;
          state <= IDLE;
        end
        default: state <= IDLE;
      endcase
    end
  end
endmodule
