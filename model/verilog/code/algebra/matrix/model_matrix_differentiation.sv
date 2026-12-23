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

// Control the matrix differentiation operation through the START and READY handshake.
module model_matrix_differentiation #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the matrix differentiation.
  input      start,
  output reg ready,

  // Interface value for control.
  input control,

  // Transfer strobes for the data input.
  input data_in_i_enable,
  input data_in_j_enable,

  // Enable transfers on the data i path.
  output reg data_i_enable,
  output reg data_j_enable,

  // Transfer strobes for the data output.
  output reg data_out_i_enable,
  output reg data_out_j_enable,

  // DATA
  // Dimension limits for the matrix differentiation.
  input      [CONTROL_SIZE-1:0] size_i_in,
  input      [CONTROL_SIZE-1:0] size_j_in,
  input      [   DATA_SIZE-1:0] length_i_in,
  input      [   DATA_SIZE-1:0] length_j_in,
  input      [   DATA_SIZE-1:0] data_in,
  output reg [   DATA_SIZE-1:0] data_out
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [3:0] {
    STATE_STARTER,
    STATE_INPUT_I,
    STATE_INPUT_J,
    STATE_ENDER_I,
    STATE_ENDER_J,
    STATE_CLEAN_I,
    STATE_CLEAN_J,
    STATE_OPERATION_I,
    STATE_OPERATION_J
  } differentiation_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  differentiation_ctrl_fsm_t differentiation_ctrl_fsm_int = STATE_STARTER;

  // Buffer
  // Local storage for matrix input internal.
  matrix_buffer_t matrix_in_int;

  // Intermediate matrix result used by the next step.
  matrix_buffer_t matrix_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_i_loop;
  reg [CONTROL_SIZE-1:0] index_j_loop;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = differentiation(DATA_IN)

  // CONTROL
  // Advance the control state for the matrix differentiation.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      data_i_enable <= 1'b0;
      data_j_enable <= 1'b0;

      data_out_i_enable <= 1'b0;
      data_out_j_enable <= 1'b0;

      // Control Internal
      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;

    end else begin

      case (differentiation_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;

          if (start == 1'b1) begin
            // Control Outputs
            data_i_enable <= 1'b1;
            data_j_enable <= 1'b1;

            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_INPUT_I;
          end else begin
            // Control Outputs
            data_i_enable <= 1'b0;
            data_j_enable <= 1'b0;
          end

        end
        STATE_INPUT_I: begin  // STEP 1

          if ((data_in_i_enable == 1'b1) && (data_in_j_enable == 1'b1)) begin
            // Data Inputs
            matrix_in_int[matrix_index(index_i_loop, index_j_loop)] <= data_in;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_ENDER_J;
          end

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;

        end
        STATE_INPUT_J: begin  // STEP 2

          if (data_in_j_enable == 1'b1) begin
            // Data Inputs
            matrix_in_int[matrix_index(index_i_loop, index_j_loop)] <= data_in;

            // FSM Control
            if (index_j_loop == size_j_in - ONE_CONTROL) begin
              differentiation_ctrl_fsm_int <= STATE_ENDER_I;
            end else begin
              differentiation_ctrl_fsm_int <= STATE_ENDER_J;
            end
          end

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;

        end
        STATE_ENDER_I: begin  // STEP 3

          if ((index_i_loop == size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL)) begin
            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;

            // Data Internal
            matrix_out_int <= function_matrix_differentiation(
              control, size_i_in, size_j_in, length_i_in, length_j_in, matrix_in_int
            );

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_CLEAN_I;
          end else if ((index_i_loop < size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL)) begin
            // Control Outputs
            data_i_enable <= 1'b1;
            data_j_enable <= 1'b1;

            // Control Internal
            index_i_loop <= index_i_loop + ONE_CONTROL;
            index_j_loop <= ZERO_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_INPUT_I;
          end

        end
        STATE_ENDER_J: begin  // STEP 4

          if (index_j_loop < size_j_in - ONE_CONTROL) begin
            // Control Outputs
            data_j_enable <= 1'b1;

            // Control Internal
            index_j_loop <= index_j_loop + ONE_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_INPUT_J;
          end

        end
        STATE_CLEAN_I: begin  // STEP 5

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;

          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;

          // FSM Control
          differentiation_ctrl_fsm_int <= STATE_OPERATION_J;

        end
        STATE_CLEAN_J: begin  // STEP 6

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;

          data_out_j_enable <= 1'b0;

          // FSM Control
          if (index_j_loop == size_j_in - ONE_CONTROL) begin
            differentiation_ctrl_fsm_int <= STATE_OPERATION_I;
          end else begin
            differentiation_ctrl_fsm_int <= STATE_OPERATION_J;
          end

        end
        STATE_OPERATION_I: begin  // STEP 7

          if ((index_i_loop == size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL)) begin
            // Data Outputs
            data_out <= matrix_out_int[matrix_index(index_j_loop, index_i_loop)];

            // Control Outputs
            ready <= 1'b1;

            data_out_i_enable <= 1'b1;
            data_out_j_enable <= 1'b1;

            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_STARTER;
          end else if ((index_i_loop < size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL)) begin
            // Data Outputs
            data_out <= matrix_out_int[matrix_index(index_j_loop, index_i_loop)];

            // Control Outputs
            data_out_i_enable <= 1'b1;
            data_out_j_enable <= 1'b1;

            // Control Internal
            index_i_loop <= index_i_loop + ONE_CONTROL;
            index_j_loop <= ZERO_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_CLEAN_I;
          end

        end
        STATE_OPERATION_J: begin  // STEP 8

          if (index_j_loop < size_j_in - ONE_CONTROL) begin
            // Data Outputs
            data_out <= matrix_out_int[matrix_index(index_j_loop, index_i_loop)];

            // Control Outputs
            data_out_j_enable <= 1'b1;

            // Control Internal
            index_j_loop <= index_j_loop + ONE_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_CLEAN_J;
          end

        end
        default: begin
          // FSM Control
          differentiation_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

endmodule
