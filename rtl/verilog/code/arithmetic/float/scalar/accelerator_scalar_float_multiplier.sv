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

// Control the scalar float multiplier operation through the START and READY handshake.
module accelerator_scalar_float_multiplier #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the scalar float multiplier.
  input      start,
  output reg ready,

  // DATA
  // Input operands for the scalar float multiplier.
  input [DATA_SIZE-1:0] data_a_in,
  input [DATA_SIZE-1:0] data_b_in,

  // Result and status from the scalar float multiplier.
  output reg [DATA_SIZE-1:0] data_out,
  output reg                 overflow_out
);

  // Binary64 multiply. Accumulate seven radix-256 partial products from
  // least to most significant, retaining all 106 bits until rounding.
  typedef enum logic [3:0] {
    STATE_IDLE,
    STATE_CLASSIFY,
    STATE_NORMALIZE,
    STATE_DIGIT,
    STATE_ACCUMULATE,
    STATE_SCALE,
    STATE_SUBNORMAL,
    STATE_PACK,
    STATE_WRITE_RESULT,
    STATE_FINISH
  } state_t;
  // Current control phase and working data.
  state_t            state;
  // First operand and associated working values.
  reg        [ 62:0] a;
  reg        [ 62:0] b;
  reg                negative;
  reg signed [ 13:0] exponent;
  reg        [ 52:0] mantissa;
  reg        [ 55:0] digits;
  reg        [ 60:0] partial;
  reg        [108:0] product;
  reg        [  2:0] count;
  // Working values for high sum.
  wire       [ 61:0] high_sum = {1'b0, partial} + {9'b0, product[108:56]};
  wire       [ 10:0] field = product[104] ? exponent[10:0] : 11'd0;
  wire               round_up = product[51] && (product[52] || |product[50:0]);
  // Local storage for result q.
  reg        [ 62:0] result_q;
  // Local storage for rounded.
  wire       [ 62:0] rounded = {field, product[103:52]} + {62'b0, round_up};

  // Sequence the scalar float multiplier operations.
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
          a            <= data_a_in[62:0];
          b            <= data_b_in[62:0];
          negative     <= data_a_in[63] ^ data_b_in[63];
          overflow_out <= 0;
          state        <= STATE_CLASSIFY;
        end
        STATE_CLASSIFY: begin
          if ((&a[62:52] && (|a[51:0] || b == 0)) || (&b[62:52] && (|b[51:0] || a == 0))) begin
            data_out <= 64'h7ff8000000000000;
            state    <= STATE_FINISH;
          end else if (&a[62:52] || &b[62:52]) begin
            data_out <= {negative, 11'h7ff, 52'b0};
            state    <= STATE_FINISH;
          end else if (a == 0 || b == 0) begin
            data_out <= {negative, 63'b0};
            state    <= STATE_FINISH;
          end else begin
            exponent <= (a[62:52] == 0 ? 14'd1 : {3'b0, a[62:52]}) + (b[62:52] == 0 ? 14'd1 : {3'b0, b[62:52]}) -
              14'd1023;
            mantissa <= {|a[62:52], a[51:0]};
            digits <= {3'b0, |b[62:52], b[51:0]};
            count <= 0;
            product <= 0;
            state <= STATE_NORMALIZE;
          end
        end
        STATE_NORMALIZE: begin
          if (!mantissa[52]) begin
            mantissa <= mantissa << 1;
            exponent <= exponent - 1;
          end else if (!digits[52]) begin
            digits   <= digits << 1;
            exponent <= exponent - 1;
          end else state <= STATE_DIGIT;
        end
        STATE_DIGIT: begin
          partial <= mantissa * digits[7:0];
          digits  <= digits >> 8;
          state   <= STATE_ACCUMULATE;
        end
        STATE_ACCUMULATE: begin
          product <= {high_sum[60:0], product[55:8]};
          count   <= count + 1;
          state   <= count == 6 ? STATE_SCALE : STATE_DIGIT;
        end
        STATE_SCALE: begin
          if (product[105]) begin
            product  <= {1'b0, product[108:2], |product[1:0]};
            exponent <= exponent + 1;
          end
          state <= STATE_SUBNORMAL;
        end
        STATE_SUBNORMAL: begin
          if (exponent < -52) begin
            data_out <= {negative, 63'b0};
            state    <= STATE_FINISH;
          end else if (exponent < 1) begin
            product  <= {1'b0, product[108:2], |product[1:0]};
            exponent <= exponent + 1;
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
