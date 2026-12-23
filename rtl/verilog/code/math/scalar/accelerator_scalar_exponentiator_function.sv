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

// Control the scalar exponentiator function operation through the START and READY handshake.
module accelerator_scalar_exponentiator_function #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the scalar exponentiator function.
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
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  // Coefficients used to evaluate the scalar exponentiator function series.
  localparam logic [DATA_SIZE-1:0] COEFF_0 = 64'h3ff0000000000000;
  localparam logic [DATA_SIZE-1:0] COEFF_1 = 64'h3ff0000000000000;
  localparam logic [DATA_SIZE-1:0] COEFF_2 = 64'h4000000000000000;
  localparam logic [DATA_SIZE-1:0] COEFF_3 = 64'h4018000000000000;
  localparam logic [DATA_SIZE-1:0] COEFF_4 = 64'h4038000000000000;

  // Reference value for exponentiator coefficients.
  localparam logic [5*DATA_SIZE-1:0] EXPONENTIATOR_COEFFICIENTS = {COEFF_4, COEFF_3, COEFF_2, COEFF_1, COEFF_0};

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Legal phases of the controller control sequence.
  typedef enum logic [1:0] {
    STATE_STARTER,
    STATE_SCALAR_MULTIPLIER,
    STATE_SCALAR_DIVIDER,
    STATE_SCALAR_ADDER
  } controller_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_ctrl_fsm_t controller_ctrl_fsm_int = STATE_STARTER;

  // Data Internal
  reg [DATA_SIZE-1:0] index_adder_loop;
  reg [DATA_SIZE-1:0] index_multiplier_loop;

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

  // SCALAR MULTIPLIER
  // CONTROL
  // Request a new operation from the scalar float multiplier.
  reg  start_scalar_float_multiplier;
  // Completion indication from the scalar float multiplier.
  wire ready_scalar_float_multiplier;

  // DATA
  // Input operands for the scalar float multiplier.
  reg  [DATA_SIZE-1:0] data_a_in_scalar_float_multiplier;
  reg  [DATA_SIZE-1:0] data_b_in_scalar_float_multiplier;
  // Result from the scalar float multiplier.
  wire [DATA_SIZE-1:0] data_out_scalar_float_multiplier;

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

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = exponentiator(DATA_IN)

  // CONTROL
  // Advance the control state for the scalar exponentiator function.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      // Data Internal
      data_a_in_scalar_float_adder <= ZERO_DATA;
      data_b_in_scalar_float_adder <= ZERO_DATA;

      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;

      data_a_in_scalar_float_divider <= ZERO_DATA;
      data_b_in_scalar_float_divider <= ZERO_DATA;

      // Control Internal
      start_scalar_float_adder      <= 1'b0;
      start_scalar_float_multiplier <= 1'b0;
      start_scalar_float_divider    <= 1'b0;

      operation_scalar_float_adder <= 1'b0;

      index_adder_loop      <= ZERO_UDATA;
      index_multiplier_loop <= ZERO_UDATA;

    end else begin
      case (controller_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          if (start == 1'b1) begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b1;

            index_adder_loop      <= ZERO_UDATA;
            index_multiplier_loop <= ZERO_UDATA;

            // Data Input
            data_a_in_scalar_float_multiplier <= ONE_DATA;
            data_b_in_scalar_float_multiplier <= ONE_DATA;

            // FSM Control
            controller_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER;
          end

        end
        STATE_SCALAR_MULTIPLIER: begin  // STEP 1

          // Exponential Part

          if (ready_scalar_float_multiplier == 1'b1) begin
            if (index_multiplier_loop == index_adder_loop) begin
              // Control Internal
              start_scalar_float_divider <= 1'b1;

              // Data Internal
              data_a_in_scalar_float_divider <= data_out_scalar_float_multiplier;
              data_b_in_scalar_float_divider <= EXPONENTIATOR_COEFFICIENTS[index_adder_loop*DATA_SIZE+:DATA_SIZE];

              // FSM Control
              controller_ctrl_fsm_int <= STATE_SCALAR_DIVIDER;
            end else begin
              // Data Internal
              data_a_in_scalar_float_multiplier <= data_in;

              if (index_multiplier_loop == ZERO_UDATA) begin
                data_b_in_scalar_float_multiplier <= ONE_DATA;
              end else begin
                data_b_in_scalar_float_multiplier <= data_out_scalar_float_multiplier;
              end

              // Control Internal
              start_scalar_float_multiplier <= 1'b1;

              index_multiplier_loop <= index_multiplier_loop + ONE_UDATA;
            end
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        STATE_SCALAR_DIVIDER: begin  // STEP 2

          if (ready_scalar_float_divider == 1'b1) begin
            // Control Internal
            start_scalar_float_adder <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_divider;

            if (index_adder_loop == ZERO_UDATA) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            controller_ctrl_fsm_int <= STATE_SCALAR_ADDER;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
            start_scalar_float_divider    <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER: begin  // STEP 3

          if (ready_scalar_float_adder == 1'b1) begin
            if (index_adder_loop == FOUR_UDATA) begin
              // Data Outputs
              data_out <= data_out_scalar_float_adder;

              // Control Outputs
              ready <= 1'b1;

              // Control Internal
              index_adder_loop <= ZERO_UDATA;

              // FSM Control
              controller_ctrl_fsm_int <= STATE_STARTER;
            end else begin
              // Control Internal
              start_scalar_float_multiplier <= 1'b1;

              index_adder_loop <= index_adder_loop + ONE_UDATA;

              // Data Input
              data_a_in_scalar_float_multiplier <= ONE_DATA;
              data_b_in_scalar_float_multiplier <= ONE_DATA;

              // FSM Control
              controller_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER;
            end

            // Control Internal
            index_multiplier_loop <= ZERO_UDATA;
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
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

  // SCALAR MULTIPLIER
  accelerator_scalar_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_multiplier (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_float_multiplier),
    .ready(ready_scalar_float_multiplier),

    // DATA
    .data_a_in(data_a_in_scalar_float_multiplier),
    .data_b_in(data_b_in_scalar_float_multiplier),
    .data_out (data_out_scalar_float_multiplier)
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

endmodule
