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

// Control the vector fixed subtractor operation through the START and READY handshake.
module accelerator_vector_fixed_subtractor #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the vector fixed subtractor.
  input      start,
  output reg ready,

  // Operation selector for the vector fixed subtractor.
  input operation,

  // Transfer strobes for the operand A input.
  input data_a_in_enable,
  input data_b_in_enable,

  // Transfer strobes for the data output.
  output reg data_out_enable,

  // DATA
  // Number of elements in the input.
  input [CONTROL_SIZE-1:0] size_in,
  input [   DATA_SIZE-1:0] data_a_in,
  input [   DATA_SIZE-1:0] data_b_in,

  // Result and status from the vector fixed subtractor.
  output reg [DATA_SIZE-1:0] data_out,
  output reg                 overflow_out
);

  import accelerator_arithmetic_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Legal phases of the adder control sequence.
  typedef enum logic [1:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_ENDER
  } adder_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  adder_ctrl_fsm_t adder_ctrl_fsm_int = STATE_STARTER;

  // Data Internal
  reg [CONTROL_SIZE-1:0] index_loop;

  // Input operands for the adder internal.
  reg data_a_in_adder_int;
  reg data_b_in_adder_int;

  // ADDER
  // CONTROL
  // Request a new operation from the scalar fixed adder.
  reg  start_scalar_fixed_adder;
  // Completion indication from the scalar fixed adder.
  wire ready_scalar_fixed_adder;

  // Operation selector for the scalar fixed adder.
  reg operation_scalar_fixed_adder;

  // DATA
  // Input operands for the scalar fixed adder.
  reg [DATA_SIZE-1:0] data_a_in_scalar_fixed_adder;
  reg [DATA_SIZE-1:0] data_b_in_scalar_fixed_adder;

  // Result and status from the scalar fixed adder.
  wire [DATA_SIZE-1:0] data_out_scalar_fixed_adder;
  wire                 overflow_out_scalar_fixed_adder;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = DATA_A_IN ± DATA_B_IN = M_A_IN · 2^(E_A_IN) ± M_B_IN · 2^(E_B_IN)

  // CONTROL
  // Advance the control state for the vector fixed subtractor.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      data_out     <= ZERO_DATA;
      overflow_out <= 1'b0;

      // Control Outputs
      ready <= 1'b0;

      data_out_enable <= 1'b0;

      // Control Internal
      start_scalar_fixed_adder <= 1'b0;

      operation_scalar_fixed_adder <= 1'b0;

      index_loop <= ZERO_CONTROL;

      data_a_in_adder_int <= 1'b0;
      data_b_in_adder_int <= 1'b0;

      // Data Internal
      data_a_in_scalar_fixed_adder <= ZERO_DATA;
      data_b_in_scalar_fixed_adder <= ZERO_DATA;

    end else begin
      case (adder_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          if (start == 1'b1) begin
            // Control Outputs
            data_out_enable <= 1'b1;

            // Control Internal
            index_loop <= ZERO_CONTROL;

            // FSM Control
            adder_ctrl_fsm_int <= STATE_INPUT;
          end else begin
            // Control Outputs
            data_out_enable <= 1'b0;
          end

        end
        STATE_INPUT: begin  // STEP 1

          if (data_a_in_enable == 1'b1) begin
            // Data Inputs
            data_a_in_scalar_fixed_adder <= data_a_in;

            // Control Internal
            data_a_in_adder_int <= 1'b1;
          end

          if (data_b_in_enable == 1'b1) begin
            // Data Inputs
            data_b_in_scalar_fixed_adder <= data_b_in;

            // Control Internal
            data_b_in_adder_int <= 1'b1;
          end

          if (data_a_in_adder_int == 1'b1 && data_b_in_adder_int == 1'b1) begin
            // Control Internal
            start_scalar_fixed_adder <= 1'b1;

            data_a_in_adder_int <= 1'b0;
            data_b_in_adder_int <= 1'b0;

            operation_scalar_fixed_adder <= operation;

            // FSM Control
            adder_ctrl_fsm_int <= STATE_ENDER;
          end

          // Control Outputs
          data_out_enable <= 1'b0;

        end
        STATE_ENDER: begin  // STEP 2

          if (ready_scalar_fixed_adder == 1'b1) begin
            if (index_loop == size_in - ONE_CONTROL) begin
              // Control Outputs
              ready <= 1'b1;

              // Control Internal
              index_loop <= ZERO_CONTROL;

              // FSM Control
              adder_ctrl_fsm_int <= STATE_STARTER;
            end else begin
              // Control Internal
              index_loop <= index_loop + ONE_CONTROL;

              // FSM Control
              adder_ctrl_fsm_int <= STATE_INPUT;
            end

            // Data Outputs
            data_out <= data_out_scalar_fixed_adder;

            // Control Outputs
            data_out_enable <= 1'b1;
          end else begin
            // Control Internal
            start_scalar_fixed_adder <= 1'b0;

            data_a_in_adder_int <= 1'b0;
            data_b_in_adder_int <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          adder_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

  // SCALAR FIXED ADDER
  accelerator_scalar_fixed_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_fixed_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_fixed_adder),
    .ready(ready_scalar_fixed_adder),

    .operation(operation_scalar_fixed_adder),

    // DATA
    .data_a_in(data_a_in_scalar_fixed_adder),
    .data_b_in(data_b_in_scalar_fixed_adder),

    .data_out    (data_out_scalar_fixed_adder),
    .overflow_out(overflow_out_scalar_fixed_adder)
  );

endmodule
