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

// Control the scalar logistic function operation through the START and READY handshake.
module accelerator_scalar_logistic_function #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the scalar logistic function.
  input      start,
  output reg ready,

  // DATA
  // Input data for the current operation.
  input      [DATA_SIZE-1:0] data_in,
  output reg [DATA_SIZE-1:0] data_out
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Legal phases of the controller control sequence.
  typedef enum logic [2:0] {
    STATE_STARTER,
    STATE_SCALAR_EXPONENTIATOR,
    STATE_SCALAR_FIRST_DIVIDER,
    STATE_SCALAR_ADDER,
    STATE_SCALAR_SECOND_DIVIDER
  } controller_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_ctrl_fsm_t controller_ctrl_fsm_int = STATE_STARTER;

  // SCALAR ADDER
  // CONTROL
  // Request a new operation from the scalar float adder.
  reg  start_scalar_float_adder;
  // Completion indication from the scalar float adder.
  wire ready_scalar_float_adder;

  // Operation selector for the scalar float adder.
  reg operation_scalar_float_adder;

  // DATA
  // Input operands for the scalar float adder.
  reg  [DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  reg  [DATA_SIZE-1:0] data_b_in_scalar_float_adder;
  // Result from the scalar float adder.
  wire [DATA_SIZE-1:0] data_out_scalar_float_adder;

  // SCALAR DIVIDER
  // CONTROL
  // Request a new operation from the scalar float divider.
  reg  start_scalar_float_divider;
  // Completion indication from the scalar float divider.
  wire ready_scalar_float_divider;

  // DATA
  // Input operands for the scalar float divider.
  reg  [DATA_SIZE-1:0] data_a_in_scalar_float_divider;
  reg  [DATA_SIZE-1:0] data_b_in_scalar_float_divider;
  // Result from the scalar float divider.
  wire [DATA_SIZE-1:0] data_out_scalar_float_divider;

  // SCALAR EXPONENTIATOR
  // CONTROL
  // Request a new operation from the scalar exponentiator function.
  reg  start_scalar_exponentiator_function;
  // Completion indication from the scalar exponentiator function.
  wire ready_scalar_exponentiator_function;

  // DATA
  // Local storage for data input scalar exponentiator function.
  reg  [DATA_SIZE-1:0] data_in_scalar_exponentiator_function;
  // Result from the scalar exponentiator function.
  wire [DATA_SIZE-1:0] data_out_scalar_exponentiator_function;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = 1/(1 + 1/exponentiation(DATA_IN))

  // CONTROL
  // Advance the control state for the scalar logistic function.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      // Control Internal
      start_scalar_float_adder <= 1'b0;

      operation_scalar_float_adder <= 1'b0;

      start_scalar_float_divider <= 1'b0;

      start_scalar_exponentiator_function <= 1'b0;

      // Data Internal
      data_a_in_scalar_float_adder <= ZERO_DATA;
      data_b_in_scalar_float_adder <= ZERO_DATA;

      data_a_in_scalar_float_divider <= ZERO_DATA;
      data_b_in_scalar_float_divider <= ZERO_DATA;

      data_in_scalar_exponentiator_function <= ZERO_DATA;

    end else begin
      case (controller_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          if (start == 1'b1) begin
            // Control Internal
            start_scalar_exponentiator_function <= 1'b1;

            // Data Inputs
            data_in_scalar_exponentiator_function <= data_in;

            // FSM Control
            controller_ctrl_fsm_int <= STATE_SCALAR_EXPONENTIATOR;
          end

        end
        STATE_SCALAR_EXPONENTIATOR: begin  // STEP 1

          if (ready_scalar_exponentiator_function == 1'b1) begin
            // Control Internal
            start_scalar_float_divider <= 1'b1;

            // Data Inputs
            data_a_in_scalar_float_divider <= ONE_DATA;
            data_b_in_scalar_float_divider <= data_out_scalar_exponentiator_function;

            // FSM Control
            controller_ctrl_fsm_int <= STATE_SCALAR_FIRST_DIVIDER;
          end else begin
            // Control Internal
            start_scalar_exponentiator_function <= 1'b0;
          end

        end
        STATE_SCALAR_FIRST_DIVIDER: begin  // STEP 3

          if (ready_scalar_float_divider == 1'b1) begin
            // Control Internal
            start_scalar_float_adder <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= ONE_DATA;
            data_b_in_scalar_float_adder <= data_out_scalar_float_divider;

            // FSM Control
            controller_ctrl_fsm_int <= STATE_SCALAR_ADDER;
          end else begin
            // Control Internal
            start_scalar_float_divider <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER: begin  // STEP 4

          if (ready_scalar_float_adder == 1'b1) begin
            // Control Internal
            start_scalar_float_divider <= 1'b1;

            // Data Inputs
            data_a_in_scalar_float_divider <= ONE_DATA;
            data_b_in_scalar_float_divider <= data_out_scalar_float_adder;

            // FSM Control
            controller_ctrl_fsm_int <= STATE_SCALAR_SECOND_DIVIDER;
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        STATE_SCALAR_SECOND_DIVIDER: begin  // STEP 5

          if (ready_scalar_float_divider == 1'b1) begin
            // Data Outputs
            data_out <= data_out_scalar_float_divider;

            // Control Outputs
            ready <= 1'b1;

            // FSM Control
            controller_ctrl_fsm_int <= STATE_STARTER;
          end else begin
            // Control Internal
            start_scalar_float_divider <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

  // SCALAR ADDER
  accelerator_scalar_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_float_adder),
    .ready(ready_scalar_float_adder),

    .operation(operation_scalar_float_adder),

    // DATA
    .data_a_in(data_a_in_scalar_float_adder),
    .data_b_in(data_b_in_scalar_float_adder),
    .data_out (data_out_scalar_float_adder)
  );

  // SCALAR DIVIDER
  accelerator_scalar_float_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_divider (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_float_divider),
    .ready(ready_scalar_float_divider),

    // DATA
    .data_a_in(data_a_in_scalar_float_divider),
    .data_b_in(data_b_in_scalar_float_divider),
    .data_out (data_out_scalar_float_divider)
  );

  // SCALAR EXPONENTIATOR
  accelerator_scalar_exponentiator_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_exponentiator_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_exponentiator_function),
    .ready(ready_scalar_exponentiator_function),

    // DATA
    .data_in (data_in_scalar_exponentiator_function),
    .data_out(data_out_scalar_exponentiator_function)
  );

endmodule
