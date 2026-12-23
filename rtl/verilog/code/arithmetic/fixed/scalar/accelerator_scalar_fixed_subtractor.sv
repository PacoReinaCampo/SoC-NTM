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

// Control the scalar fixed subtractor operation through the START and READY handshake.
module accelerator_scalar_fixed_subtractor #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the scalar fixed subtractor.
  input      start,
  output reg ready,

  // Operation selector for the scalar fixed subtractor.
  input operation,

  // DATA
  // Input operands for the scalar fixed subtractor.
  input [DATA_SIZE-1:0] data_a_in,
  input [DATA_SIZE-1:0] data_b_in,

  // Result and status from the scalar fixed subtractor.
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
  localparam logic [MANTISSA_SIZE+1:0] ZERO_MANTISSA = '0;
  localparam logic [MANTISSA_SIZE+1:0] ONE_MANTISSA = (MANTISSA_SIZE + 2)'(1);

  // Zero and unit values for the exponent field.
  localparam logic [EXPONENT_SIZE:0] ZERO_EXPONENT = '0;
  localparam logic [EXPONENT_SIZE:0] ONE_EXPONENT = (EXPONENT_SIZE + 1)'(1);

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Legal phases of the adder control sequence.
  typedef enum logic [1:0] {
    STATE_STARTER,
    STATE_ALIGNMENT,
    STATE_ADDITION,
    STATE_NORMALIZATION
  } adder_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  adder_ctrl_fsm_t adder_ctrl_fsm_int = STATE_STARTER;

  // Data Internal
  reg [MANTISSA_SIZE+1:0] data_a_in_mantissa_int;
  reg [MANTISSA_SIZE+1:0] data_b_in_mantissa_int;

  // Input operands for the exponent internal.
  reg [EXPONENT_SIZE:0] data_a_in_exponent_int;
  reg [EXPONENT_SIZE:0] data_b_in_exponent_int;

  // Input operands for the sign internal.
  reg data_a_in_sign_int;
  reg data_b_in_sign_int;

  // Result from the mantissa internal.
  reg [MANTISSA_SIZE+1:0] data_out_mantissa_int;

  // Result from the exponent internal.
  reg [EXPONENT_SIZE:0] data_out_exponent_int;

  // Result from the sign internal.
  reg data_out_sign_int;

  // Advance the control state for the scalar fixed subtractor.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      overflow_out <= 1'b0;

      // Control Outputs
      ready <= 1'b0;

      // Data Internal
      data_a_in_mantissa_int <= ZERO_MANTISSA;
      data_b_in_mantissa_int <= ZERO_MANTISSA;

      data_a_in_exponent_int <= ZERO_EXPONENT;
      data_b_in_exponent_int <= ZERO_EXPONENT;

      data_a_in_sign_int <= 1'b0;
      data_b_in_sign_int <= 1'b0;

      data_out_mantissa_int <= ZERO_MANTISSA;

      data_out_exponent_int <= ZERO_EXPONENT;

      data_out_sign_int <= 1'b0;

    end else begin
      case (adder_ctrl_fsm_int)
        STATE_STARTER: begin
          // Control Outputs
          ready <= 1'b0;

          if (start == 1'b1) begin
            // Data Internal
            data_a_in_mantissa_int <= {2'b01, data_a_in[MANTISSA_SIZE-1:0]};
            data_b_in_mantissa_int <= {2'b01, data_b_in[MANTISSA_SIZE-1:0]};

            data_a_in_exponent_int <= {1'b0, data_a_in[DATA_SIZE-2:MANTISSA_SIZE]};
            data_b_in_exponent_int <= {1'b0, data_b_in[DATA_SIZE-2:MANTISSA_SIZE]};

            data_a_in_sign_int <= data_a_in[DATA_SIZE-1];

            if (operation == 1'b1) begin
              data_b_in_sign_int <= ~data_b_in[DATA_SIZE-1];
            end else begin
              data_b_in_sign_int <= data_b_in[DATA_SIZE-1];
            end

            // FSM Control
            adder_ctrl_fsm_int <= STATE_ALIGNMENT;
          end

        end
        STATE_ALIGNMENT: begin

          if (data_a_in_exponent_int > data_b_in_exponent_int) begin
            if ($signed(
                data_a_in_exponent_int
              ) - $signed(
                data_b_in_exponent_int
              ) > (EXPONENT_SIZE + 1)'(MANTISSA_SIZE)) begin
              // Data Internal
              data_out_mantissa_int <= data_a_in_mantissa_int;

              data_out_exponent_int <= data_a_in_exponent_int;

              data_out_sign_int <= data_a_in_sign_int;

              // Control Outputs
              ready <= 1'b1;

              // FSM Control
              adder_ctrl_fsm_int <= STATE_STARTER;
            end else begin
              // Data Internal
              data_b_in_mantissa_int <= data_b_in_mantissa_int >> (data_a_in_exponent_int - data_b_in_exponent_int);

              data_out_exponent_int <= data_a_in_exponent_int;

              // FSM Control
              adder_ctrl_fsm_int <= STATE_ADDITION;
            end
          end else if (data_a_in_exponent_int < data_b_in_exponent_int) begin
            if ($signed(
                data_b_in_exponent_int
              ) - $signed(
                data_a_in_exponent_int
              ) > (EXPONENT_SIZE + 1)'(MANTISSA_SIZE)) begin
              // Data Internal
              data_out_mantissa_int <= data_b_in_mantissa_int;

              data_out_exponent_int <= data_b_in_exponent_int;

              data_out_sign_int <= data_b_in_sign_int;

              // Control Outputs
              ready <= 1'b1;

              // FSM Control
              adder_ctrl_fsm_int <= STATE_STARTER;
            end else begin
              // Data Internal
              data_a_in_mantissa_int <= data_a_in_mantissa_int >> (data_b_in_exponent_int - data_a_in_exponent_int);

              data_out_exponent_int <= data_b_in_exponent_int;

              // FSM Control
              adder_ctrl_fsm_int <= STATE_ADDITION;
            end
          end else begin
            // Data Internal
            data_out_exponent_int <= data_a_in_exponent_int;

            // FSM Control
            adder_ctrl_fsm_int <= STATE_ADDITION;
          end

        end
        STATE_ADDITION: begin

          if ((data_a_in_sign_int ^ data_b_in_sign_int) == 1'b0) begin
            // Data Internal
            data_out_mantissa_int <= (data_a_in_mantissa_int + data_b_in_mantissa_int);

            data_out_sign_int <= data_a_in_sign_int;
          end else if (data_a_in_mantissa_int < data_b_in_mantissa_int) begin
            // Data Internal
            data_out_mantissa_int <= (data_b_in_mantissa_int - data_a_in_mantissa_int);

            data_out_sign_int <= data_b_in_sign_int;
          end else begin
            // Data Internal
            data_out_mantissa_int <= (data_a_in_mantissa_int - data_b_in_mantissa_int);

            data_out_sign_int <= data_a_in_sign_int;
          end

          // FSM Control
          adder_ctrl_fsm_int <= STATE_NORMALIZATION;

        end
        STATE_NORMALIZATION: begin

          if (data_out_mantissa_int == '0) begin
            // Data Internal
            data_out_mantissa_int <= ZERO_MANTISSA;
            data_out_exponent_int <= ZERO_EXPONENT;

            // Control Outputs
            ready <= 1'b1;

            // FSM Control
            adder_ctrl_fsm_int <= STATE_STARTER;
          end else if (data_out_mantissa_int[MANTISSA_SIZE+1] == 1'b1) begin
            // Data Internal
            data_out_mantissa_int <= {1'b0, data_out_mantissa_int[MANTISSA_SIZE+1:1]};
            data_out_exponent_int <= data_out_exponent_int + ONE_EXPONENT;

            // Control Outputs
            ready <= 1'b1;

            // FSM Control
            adder_ctrl_fsm_int <= STATE_STARTER;
          end else if (data_out_mantissa_int[MANTISSA_SIZE] == 1'b0) begin
            // Data Internal
            data_out_mantissa_int <= {data_out_mantissa_int[MANTISSA_SIZE:0], 1'b0};
            data_out_exponent_int <= data_out_exponent_int - ONE_EXPONENT;
          end else begin
            // Control Outputs
            ready <= 1'b1;

            // FSM Control
            adder_ctrl_fsm_int <= STATE_STARTER;
          end

        end
        default: begin
          // FSM Control
          adder_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

  // Data Outputs
  assign data_out = {
    data_out_sign_int, data_out_exponent_int[EXPONENT_SIZE-1:0], data_out_mantissa_int[MANTISSA_SIZE-1:0]
  };

endmodule
