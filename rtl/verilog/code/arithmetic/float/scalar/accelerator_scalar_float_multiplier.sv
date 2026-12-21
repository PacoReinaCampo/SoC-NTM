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

module accelerator_scalar_float_multiplier #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  // DATA
  input [DATA_SIZE-1:0] DATA_A_IN,
  input [DATA_SIZE-1:0] DATA_B_IN,

  output reg [DATA_SIZE-1:0] DATA_OUT,
  output reg                 OVERFLOW_OUT
);

  // Binary64 multiply. Accumulate seven radix-256 partial products from
  // least to most significant, retaining all 106 bits until rounding.
  typedef enum logic [3:0] {IDLE, CLASSIFY, NORMALIZE, DIGIT, ACCUMULATE,
                            SCALE, SUBNORMAL, PACK, WRITE_RESULT, FINISH} state_t;
  state_t state;
  reg [62:0] a, b;
  reg negative;
  reg signed [13:0] exponent;
  reg [52:0] mantissa;
  reg [55:0] digits;
  reg [60:0] partial;
  reg [108:0] product;
  reg [2:0] count;
  wire [61:0] high_sum = {1'b0, partial} + {9'b0, product[108:56]};
  wire [10:0] field = product[104] ? exponent[10:0] : 11'd0;
  wire round_up = product[51] && (product[52] || |product[50:0]);
  reg [62:0] result_q;
  wire [62:0] rounded = {field, product[103:52]} + {62'b0, round_up};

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
          a <= DATA_A_IN[62:0];
          b <= DATA_B_IN[62:0];
          negative <= DATA_A_IN[63] ^ DATA_B_IN[63];
          OVERFLOW_OUT <= 0;
          state <= CLASSIFY;
        end
        CLASSIFY: begin
          if ((&a[62:52] && (|a[51:0] || b == 0)) ||
              (&b[62:52] && (|b[51:0] || a == 0))) begin
            DATA_OUT <= 64'h7ff8000000000000;
            state <= FINISH;
          end else if (&a[62:52] || &b[62:52]) begin
            DATA_OUT <= {negative, 11'h7ff, 52'b0};
            state <= FINISH;
          end else if (a == 0 || b == 0) begin
            DATA_OUT <= {negative, 63'b0};
            state <= FINISH;
          end else begin
            exponent <= (a[62:52] == 0 ? 14'd1 : {3'b0, a[62:52]}) +
                        (b[62:52] == 0 ? 14'd1 : {3'b0, b[62:52]}) - 14'd1023;
            mantissa <= {|a[62:52], a[51:0]};
            digits <= {3'b0, |b[62:52], b[51:0]};
            count <= 0;
            product <= 0;
            state <= NORMALIZE;
          end
        end
        NORMALIZE: begin
          if (!mantissa[52]) begin
            mantissa <= mantissa << 1;
            exponent <= exponent - 1;
          end else if (!digits[52]) begin
            digits <= digits << 1;
            exponent <= exponent - 1;
          end else state <= DIGIT;
        end
        DIGIT: begin
          partial <= mantissa * digits[7:0];
          digits <= digits >> 8;
          state <= ACCUMULATE;
        end
        ACCUMULATE: begin
          product <= {high_sum[60:0], product[55:8]};
          count <= count + 1;
          state <= count == 6 ? SCALE : DIGIT;
        end
        SCALE: begin
          if (product[105]) begin
            product <= {1'b0, product[108:2], |product[1:0]};
            exponent <= exponent + 1;
          end
          state <= SUBNORMAL;
        end
        SUBNORMAL: begin
          if (exponent < -52) begin
            DATA_OUT <= {negative, 63'b0};
            state <= FINISH;
          end else if (exponent < 1) begin
            product <= {1'b0, product[108:2], |product[1:0]};
            exponent <= exponent + 1;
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
