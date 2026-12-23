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

// Control the matrix exponentiator function operation through the START and READY handshake.
module accelerator_matrix_exponentiator_function #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the matrix exponentiator function.
  input      start,
  output reg ready,

  // Transfer strobes for the data input.
  input data_in_i_enable,
  input data_in_j_enable,

  // Transfer strobes for the data output.
  output reg data_out_i_enable,
  output reg data_out_j_enable,

  // DATA
  // Dimension limits for the matrix exponentiator function.
  input [CONTROL_SIZE-1:0] size_i_in,
  input [CONTROL_SIZE-1:0] size_j_in,
  input [   DATA_SIZE-1:0] data_in,

  // Result from the matrix exponentiator function.
  output reg [DATA_SIZE-1:0] data_out
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Legal phases of the exponentiator control sequence.
  typedef enum logic [2:0] {
    STATE_STARTER,
    STATE_INPUT_I,
    STATE_INPUT_J,
    STATE_ENDER_I,
    STATE_ENDER_J
  } exponentiator_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  exponentiator_ctrl_fsm_t exponentiator_ctrl_fsm_int = STATE_STARTER;

  // Data Internal
  reg [CONTROL_SIZE-1:0] index_i_loop;
  reg [CONTROL_SIZE-1:0] index_j_loop;

  // SCALAR EXPONENTIATOR
  // CONTROL
  // Request a new operation from the scalar exponentiator function.
  reg  start_scalar_exponentiator_function;
  // Completion indication from the scalar exponentiator function.
  wire ready_scalar_exponentiator_function;

  // DATA
  // Working values for data input scalar exponentiator function.
  reg [DATA_SIZE-1:0] data_in_scalar_exponentiator_function;
  reg [DATA_SIZE-1:0] data_b_in_scalar_exponentiator_function;

  // Result from the scalar exponentiator function.
  wire [DATA_SIZE-1:0] data_out_scalar_exponentiator_function;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = exponentiator(DATA_IN)

  // CONTROL
  // Advance the control state for the matrix exponentiator function.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      data_out_i_enable <= 1'b0;
      data_out_j_enable <= 1'b0;

      // Control Internal
      start_scalar_exponentiator_function <= 1'b0;

      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;

      // Data Internal
      data_in_scalar_exponentiator_function <= ZERO_DATA;

    end else begin
      case (exponentiator_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          if (start == 1'b1) begin
            // Control Outputs
            data_out_i_enable <= 1'b1;
            data_out_j_enable <= 1'b1;

            // Assignations
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;

            // FSM Control
            exponentiator_ctrl_fsm_int <= STATE_INPUT_I;
          end else begin
            // Control Outputs
            data_out_i_enable <= 1'b0;
            data_out_j_enable <= 1'b0;
          end

        end
        STATE_INPUT_I: begin  // STEP 1

          if ((data_in_i_enable == 1'b1) && (data_in_j_enable == 1'b1)) begin
            // Data Inputs
            data_in_scalar_exponentiator_function <= data_in;

            // Control Internal
            start_scalar_exponentiator_function <= 1'b1;

            // FSM Control
            if (index_j_loop == size_j_in - ONE_CONTROL) begin
              exponentiator_ctrl_fsm_int <= STATE_ENDER_I;
            end else begin
              exponentiator_ctrl_fsm_int <= STATE_ENDER_J;
            end
          end

          // Control Outputs
          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;

        end
        STATE_INPUT_J: begin  // STEP 2

          if (data_in_j_enable == 1'b1) begin
            // Data Inputs
            data_in_scalar_exponentiator_function <= data_in;

            // Control Internal
            start_scalar_exponentiator_function <= 1'b1;

            // FSM Control
            if (index_j_loop == size_j_in - ONE_CONTROL) begin
              exponentiator_ctrl_fsm_int <= STATE_ENDER_I;
            end else begin
              exponentiator_ctrl_fsm_int <= STATE_ENDER_J;
            end
          end

          // Control Outputs
          data_out_j_enable <= 1'b0;

        end
        STATE_ENDER_I: begin  // STEP 3

          if (ready_scalar_exponentiator_function == 1'b1) begin
            if ((index_i_loop == size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL)) begin
              // Data Outputs
              data_out <= data_out_scalar_exponentiator_function;

              // Control Outputs
              data_out_i_enable <= 1'b1;
              data_out_j_enable <= 1'b1;

              ready <= 1'b1;

              // Control Internal
              index_i_loop <= ZERO_CONTROL;
              index_j_loop <= ZERO_CONTROL;

              // FSM Control
              exponentiator_ctrl_fsm_int <= STATE_STARTER;
            end else if ((index_i_loop < size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL)) begin
              // Data Outputs
              data_out <= data_out_scalar_exponentiator_function;

              // Control Outputs
              data_out_i_enable <= 1'b1;
              data_out_j_enable <= 1'b1;

              // Control Internal
              index_i_loop <= index_i_loop + ONE_CONTROL;
              index_j_loop <= ZERO_CONTROL;

              // FSM Control
              exponentiator_ctrl_fsm_int <= STATE_INPUT_I;
            end
          end else begin
            // Control Internal
            start_scalar_exponentiator_function <= 1'b0;
          end

        end
        STATE_ENDER_J: begin  // STEP 3

          if (ready_scalar_exponentiator_function == 1'b1) begin
            if (index_j_loop < size_j_in - ONE_CONTROL) begin
              // Data Outputs
              data_out <= data_out_scalar_exponentiator_function;

              // Control Outputs
              data_out_j_enable <= 1'b1;

              // Control Internal
              index_j_loop <= index_j_loop + ONE_CONTROL;

              // FSM Control
              exponentiator_ctrl_fsm_int <= STATE_INPUT_J;
            end
          end else begin
            // Control Internal
            start_scalar_exponentiator_function <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          exponentiator_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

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
