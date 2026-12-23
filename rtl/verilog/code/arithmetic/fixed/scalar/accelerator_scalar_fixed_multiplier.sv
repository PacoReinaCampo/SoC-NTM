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

// Control the scalar fixed multiplier operation through the START and READY handshake.
module accelerator_scalar_fixed_multiplier #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the scalar fixed multiplier.
  input      start,
  output reg ready,

  // DATA
  // Input operands for the scalar fixed multiplier.
  input [DATA_SIZE-1:0] data_a_in,
  input [DATA_SIZE-1:0] data_b_in,

  // Result and status from the scalar fixed multiplier.
  output wire [DATA_SIZE-1:0] data_out,
  output reg                  overflow_out
);

  import accelerator_arithmetic_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  // Widths of the significand and exponent fields.
  localparam integer MANTISSA_SIZE = 52;
  localparam integer EXPONENT_SIZE = 11;

  // Zero and unit values for the mantissa field.
  localparam logic [MANTISSA_SIZE-2:0] ZERO_MANTISSA = '0;
  localparam logic [MANTISSA_SIZE-2:0] ONE_MANTISSA = (MANTISSA_SIZE - 1)'(1);

  // Zero and unit values for the exponent field.
  localparam logic [EXPONENT_SIZE:0] ZERO_EXPONENT = '0;
  localparam logic [EXPONENT_SIZE:0] ONE_EXPONENT = (EXPONENT_SIZE + 1)'(1);

  // Reference values for mantissa full.
  localparam logic [MANTISSA_SIZE-1:0] MANTISSA_FULL = '1;
  localparam logic [MANTISSA_SIZE-1:0] MANTISSA_EMPTY = '0;

  // Reference values for exponent full.
  localparam logic [EXPONENT_SIZE-1:0] EXPONENT_FULL = '1;
  localparam logic [EXPONENT_SIZE-1:0] EXPONENT_EMPTY = '0;

  // Reference value for zero product.
  localparam logic [2*MANTISSA_SIZE+1:0] ZERO_PRODUCT = '0;

  // Reference value for zero padding.
  localparam logic [MANTISSA_SIZE:0] ZERO_PADDING = '0;

  // Reference value for bias exponent.
  localparam logic [EXPONENT_SIZE:0] BIAS_EXPONENT = 12'b001111111111;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Legal phases of the multiplier control sequence.
  typedef enum logic [1:0] {
    STATE_STARTER,
    STATE_OPERATION,
    STATE_NORMALIZATION,
    STATE_ENDER
  } multiplier_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  multiplier_ctrl_fsm_t multiplier_ctrl_fsm_int = STATE_STARTER;

  // Data Internal
  wire [MANTISSA_SIZE:0] data_a_in_mantissa_int;
  wire [MANTISSA_SIZE:0] data_b_in_mantissa_int;

  // Input operands for the exponent internal.
  wire [EXPONENT_SIZE-1:0] data_a_in_exponent_int;
  wire [EXPONENT_SIZE-1:0] data_b_in_exponent_int;

  // Input operands for the sign internal.
  wire data_a_in_sign_int;
  wire data_b_in_sign_int;

  // Result from the mantissa internal.
  reg [MANTISSA_SIZE-1:0] data_out_mantissa_int;

  // Result from the exponent internal.
  reg [EXPONENT_SIZE-1:0] data_out_exponent_int;

  // Result from the sign internal.
  reg data_out_sign_int;

  // Working values for data mantissa internal.
  reg [2*MANTISSA_SIZE+1:0] data_mantissa_int;
  reg [2*MANTISSA_SIZE+1:0] data_product_int;

  // Local storage for data exponent internal.
  reg [EXPONENT_SIZE:0] data_exponent_int;

  // Local storage for data sign internal.
  reg data_sign_int;

  // Control Internal
  integer index_loop;

  // Data Internal
  assign data_a_in_mantissa_int = {1'b1, data_a_in[MANTISSA_SIZE-1:0]};
  assign data_b_in_mantissa_int = {1'b1, data_b_in[MANTISSA_SIZE-1:0]};

  assign data_a_in_exponent_int = data_a_in[DATA_SIZE-2:MANTISSA_SIZE];
  assign data_b_in_exponent_int = data_b_in[DATA_SIZE-2:MANTISSA_SIZE];

  assign data_a_in_sign_int = data_a_in[DATA_SIZE-1];
  assign data_b_in_sign_int = data_b_in[DATA_SIZE-1];

  // Advance the control state for the scalar fixed multiplier.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      overflow_out <= 1'b0;

      // Control Outputs
      ready <= 1'b0;

      // Data Internal
      data_out_mantissa_int <= MANTISSA_EMPTY;

      data_out_exponent_int <= EXPONENT_EMPTY;

      data_out_sign_int <= 1'b0;

      data_mantissa_int <= ZERO_PRODUCT;
      data_product_int  <= ZERO_PRODUCT;

      data_exponent_int <= ZERO_EXPONENT;

      data_sign_int <= 1'b0;

    end else begin
      case (multiplier_ctrl_fsm_int)
        STATE_STARTER: begin
          // Control Outputs
          ready <= 1'b0;

          if (start == 1'b1) begin
            // Data Internal
            data_product_int  <= {ZERO_PADDING, data_a_in_mantissa_int};
            data_mantissa_int <= ZERO_PRODUCT;

            data_sign_int <= data_a_in_sign_int ^ data_b_in_sign_int;

            // Control Internal
            index_loop <= 0;

            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_OPERATION;
          end

        end
        STATE_OPERATION: begin

          if (data_a_in_exponent_int == EXPONENT_FULL || data_b_in_exponent_int == EXPONENT_FULL) begin
            // Control Outputs
            ready <= 1'b1;

            // Data Internal
            data_out_exponent_int <= EXPONENT_FULL;
            data_out_mantissa_int <= MANTISSA_EMPTY;
            data_out_sign_int     <= data_sign_int;

            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_STARTER;
          end else if (data_a_in_exponent_int == EXPONENT_EMPTY || data_b_in_exponent_int == EXPONENT_EMPTY) begin
            // Control Outputs
            ready <= 1'b1;

            // Data Internal
            data_out_exponent_int <= EXPONENT_EMPTY;
            data_out_mantissa_int <= MANTISSA_EMPTY;
            data_out_sign_int     <= 1'b0;

            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_STARTER;
          end else begin
            // Data Internal
            if (data_b_in_mantissa_int[index_loop] == 1'b1) begin
              data_mantissa_int <= data_mantissa_int + data_product_int;
            end

            data_product_int <= {data_product_int[2*MANTISSA_SIZE:0], 1'b0};

            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_NORMALIZATION;
          end

        end
        STATE_NORMALIZATION: begin

          // Data Internal
          if (data_mantissa_int[2*MANTISSA_SIZE+1] == 1'b1) begin
            data_out_mantissa_int <= data_mantissa_int[2*MANTISSA_SIZE:MANTISSA_SIZE+1] +
              ({ZERO_MANTISSA, data_mantissa_int[MANTISSA_SIZE]});

            data_exponent_int <= ({1'b0, data_a_in_exponent_int}) + ({1'b0, data_b_in_exponent_int}) + ONE_EXPONENT -
              BIAS_EXPONENT;
          end else begin
            data_out_mantissa_int <= data_mantissa_int[2*MANTISSA_SIZE-1:MANTISSA_SIZE] +
              ({ZERO_MANTISSA, data_mantissa_int[MANTISSA_SIZE-1]});

            data_exponent_int <= ({1'b0, data_a_in_exponent_int}) + ({1'b0, data_b_in_exponent_int}) - BIAS_EXPONENT;
          end

          if (index_loop == MANTISSA_SIZE) begin
            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_ENDER;
          end else begin
            // Control Internal
            index_loop <= index_loop + 1;

            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_OPERATION;
          end

        end
        STATE_ENDER: begin

          // Data Internal
          if (data_exponent_int[EXPONENT_SIZE:EXPONENT_SIZE-1] == 2'b10) begin
            // Overflow
            data_out_exponent_int <= EXPONENT_FULL;
            data_out_mantissa_int <= MANTISSA_EMPTY;
            data_out_sign_int     <= data_sign_int;
          end else if (data_exponent_int[EXPONENT_SIZE:EXPONENT_SIZE-1] == 2'b11) begin
            // Underflow
            data_out_exponent_int <= EXPONENT_EMPTY;
            data_out_mantissa_int <= MANTISSA_EMPTY;
            data_out_sign_int     <= 1'b0;
          end else begin
            // Normal
            data_out_exponent_int <= data_exponent_int[EXPONENT_SIZE-1:0];
            data_out_sign_int     <= data_sign_int;
          end

          // Control Outputs
          ready <= 1'b1;

          // FSM Control
          multiplier_ctrl_fsm_int <= STATE_STARTER;

        end
        default: begin
          // FSM Control
          multiplier_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

  // Data Outputs
  assign data_out = {data_out_sign_int, data_out_exponent_int, data_out_mantissa_int};

endmodule
