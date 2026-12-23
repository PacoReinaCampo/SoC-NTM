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

// Control the vector convolution operation through the START and READY handshake.
module model_vector_convolution #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the vector convolution.
  input      start,
  output reg ready,

  // Transfer strobes for the operand A input.
  input data_a_in_enable,
  input data_b_in_enable,

  // Enable transfers on the data path.
  output reg data_enable,

  // Transfer strobes for the data output.
  output reg data_out_enable,

  // DATA
  // Length of the input sequence.
  input      [CONTROL_SIZE-1:0] length_in,
  input      [   DATA_SIZE-1:0] data_a_in,
  input      [   DATA_SIZE-1:0] data_b_in,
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
  } convolution_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  convolution_ctrl_fsm_t convolution_ctrl_fsm_int = STATE_STARTER;

  // Buffer
  // Working values for vector a internal.
  vector_buffer_t vector_a_int;
  vector_buffer_t vector_b_int;

  // Intermediate vector result used by the next step.
  vector_buffer_t vector_out_int;

  // Data Internal
  reg [CONTROL_SIZE-1:0] index_loop;

  // Input operands for the convolution internal.
  reg data_a_in_convolution_int;
  reg data_b_in_convolution_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = DATA_A_IN * DATA_B_IN

  // CONTROL
  // Advance the control state for the vector convolution.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      data_out_enable <= 1'b0;

      // Control Internal
      data_a_in_convolution_int <= 1'b0;
      data_b_in_convolution_int <= 1'b0;

      index_loop <= ZERO_CONTROL;

    end else begin

      case (convolution_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          data_enable <= 1'b0;

          data_out_enable <= 1'b0;

          if (start == 1'b1) begin
            // Control Outputs
            data_enable <= 1'b1;

            // Control Internal
            index_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT;
          end else begin
            // Control Outputs
            data_enable <= 1'b0;
          end

        end
        STATE_INPUT: begin  // STEP 1

          if (data_a_in_enable == 1'b1) begin
            // Data Inputs
            vector_a_int[index_loop] <= data_a_in;

            // Control Internal
            data_a_in_convolution_int <= 1'b1;
          end

          if (data_b_in_enable == 1'b1) begin
            // Data Inputs
            vector_b_int[index_loop] <= data_b_in;

            // Control Internal
            data_b_in_convolution_int <= 1'b1;
          end

          if (data_a_in_convolution_int == 1'b1 && data_b_in_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_convolution_int <= 1'b0;
            data_b_in_convolution_int <= 1'b0;

            // Data Internal
            vector_out_int <= function_vector_convolution(length_in, vector_a_int, vector_b_int);

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_ENDER;
          end

          // Control Outputs
          data_enable <= 1'b0;

        end
        STATE_ENDER: begin  // STEP 2

          if (index_loop == length_in - ONE_CONTROL) begin
            // Control Internal
            index_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN;
          end else begin
            // Control Internal
            index_loop <= index_loop + ONE_CONTROL;

            // Control Outputs
            data_enable <= 1'b1;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT;
          end

        end
        STATE_CLEAN: begin  // STEP 3

          // Control Outputs
          data_enable <= 1'b0;

          data_out_enable <= 1'b0;

          // FSM Control
          convolution_ctrl_fsm_int <= STATE_OPERATION;

        end
        STATE_OPERATION: begin  // STEP 4

          if (index_loop == length_in - ONE_CONTROL) begin
            // Control Outputs
            ready <= 1'b1;

            // Control Internal
            index_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_STARTER;
          end else begin
            // Control Internal
            index_loop <= index_loop + ONE_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN;
          end

          // Data Outputs
          data_out <= vector_out_int[index_loop];

          // Control Outputs
          data_out_enable <= 1'b1;

        end
        default: begin
          // FSM Control
          convolution_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

endmodule
