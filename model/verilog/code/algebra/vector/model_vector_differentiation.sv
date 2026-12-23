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

// Control the vector differentiation operation through the START and READY handshake.
module model_vector_differentiation #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the vector differentiation.
  input      start,
  output reg ready,

  // Transfer strobes for the data input.
  input data_in_enable,

  // Enable transfers on the data path.
  output reg data_enable,

  // Transfer strobes for the data output.
  output reg data_out_enable,

  // DATA
  // Number of elements in the input.
  input      [CONTROL_SIZE-1:0] size_in,
  input      [   DATA_SIZE-1:0] length_in,
  input      [   DATA_SIZE-1:0] data_in,
  output reg [   DATA_SIZE-1:0] data_out
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_ENDER,
    STATE_CLEAN,
    STATE_OPERATION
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
  // Local storage for vector input internal.
  vector_buffer_t vector_in_int;

  // Intermediate vector result used by the next step.
  vector_buffer_t vector_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_loop;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = differentiation(DATA_IN)

  // CONTROL
  // Advance the control state for the vector differentiation.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      data_out_enable <= 1'b0;

      // Control Internal
      index_loop <= ZERO_CONTROL;

    end else begin

      case (differentiation_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          data_out_enable <= 1'b0;

          if (start == 1'b1) begin
            // Control Outputs
            data_enable <= 1'b1;

            // Control Internal
            index_loop <= ZERO_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_INPUT;
          end else begin
            // Control Outputs
            data_enable <= 1'b0;
          end

        end
        STATE_INPUT: begin  // STEP 1

          if (data_in_enable == 1'b1) begin
            // Data Inputs
            vector_in_int[index_loop] <= data_in;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_ENDER;
          end

          // Control Outputs
          data_enable <= 1'b0;

        end
        STATE_ENDER: begin  // STEP 2

          if (index_loop == size_in - ONE_CONTROL) begin
            // Control Internal
            index_loop <= ZERO_CONTROL;

            // Data Internal
            vector_out_int <= function_vector_differentiation(size_in, length_in, vector_in_int);

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_CLEAN;
          end else begin
            // Control Internal
            index_loop <= index_loop + ONE_CONTROL;

            // Control Outputs
            data_enable <= 1'b1;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_INPUT;
          end

        end
        STATE_CLEAN: begin  // STEP 3

          // Control Outputs
          data_enable <= 1'b0;

          data_out_enable <= 1'b0;

          // FSM Control
          differentiation_ctrl_fsm_int <= STATE_OPERATION;

        end
        STATE_OPERATION: begin  // STEP 4

          if (index_loop == size_in - ONE_CONTROL) begin
            // Control Outputs
            ready <= 1'b1;

            // Control Internal
            index_loop <= ZERO_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_STARTER;
          end else begin
            // Control Internal
            index_loop <= index_loop + ONE_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_CLEAN;
          end

          // Data Outputs
          data_out <= vector_out_int[index_loop];

          // Control Outputs
          data_out_enable <= 1'b1;

        end
        default: begin
          // FSM Control
          differentiation_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

endmodule
