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

// Control the tensor inverse operation through the START and READY handshake.
module model_tensor_inverse #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the tensor inverse.
  input      start,
  output reg ready,

  // Transfer strobes for the data input.
  input data_in_i_enable,
  input data_in_j_enable,
  input data_in_k_enable,

  // Enable transfers on the data i path.
  output reg data_i_enable,
  output reg data_j_enable,
  output reg data_k_enable,

  // Transfer strobes for the data output.
  output reg data_out_i_enable,
  output reg data_out_j_enable,
  output reg data_out_k_enable,

  // DATA
  // Dimension limits for the tensor inverse.
  input      [CONTROL_SIZE-1:0] size_i_in,
  input      [CONTROL_SIZE-1:0] size_j_in,
  input      [CONTROL_SIZE-1:0] size_k_in,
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
    STATE_INPUT_K,
    STATE_ENDER_I,
    STATE_ENDER_J,
    STATE_ENDER_K,
    STATE_CLEAN_I,
    STATE_CLEAN_J,
    STATE_CLEAN_K,
    STATE_OPERATION_I,
    STATE_OPERATION_J,
    STATE_OPERATION_K
  } inverse_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  inverse_ctrl_fsm_t inverse_ctrl_fsm_int = STATE_STARTER;

  // Buffer
  // Local storage for tensor input internal.
  tensor_buffer_t tensor_in_int;

  // Intermediate tensor result used by the next step.
  tensor_buffer_t tensor_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_i_loop;
  reg [CONTROL_SIZE-1:0] index_j_loop;
  reg [CONTROL_SIZE-1:0] index_k_loop;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = inverse(DATA_IN)

  // CONTROL
  // Advance the control state for the tensor inverse.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      data_i_enable <= 1'b0;
      data_j_enable <= 1'b0;
      data_k_enable <= 1'b0;

      data_out_i_enable <= 1'b0;
      data_out_j_enable <= 1'b0;
      data_out_k_enable <= 1'b0;

      // Control Internal
      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;
      index_k_loop <= ZERO_CONTROL;

    end else begin

      case (inverse_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;
          data_out_k_enable <= 1'b0;

          if (start == 1'b1) begin
            // Control Outputs
            data_i_enable <= 1'b1;
            data_j_enable <= 1'b1;
            data_k_enable <= 1'b1;

            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            inverse_ctrl_fsm_int <= STATE_INPUT_I;
          end else begin
            // Control Outputs
            data_i_enable <= 1'b0;
            data_j_enable <= 1'b0;
            data_k_enable <= 1'b0;
          end

        end
        STATE_INPUT_I: begin  // STEP 1

          if ((data_in_i_enable == 1'b1) && (data_in_j_enable == 1'b1) && (data_in_k_enable == 1'b1)) begin
            // Data Inputs
            tensor_in_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= data_in;

            if (index_i_loop == index_j_loop && index_j_loop == index_k_loop) begin
              tensor_out_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= ONE_DATA;
            end else begin
              tensor_out_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= ZERO_DATA;
            end

            // FSM Control
            inverse_ctrl_fsm_int <= STATE_ENDER_K;
          end

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;
          data_k_enable <= 1'b0;

        end
        STATE_INPUT_J: begin  // STEP 2

          if ((data_in_j_enable == 1'b1) && (data_in_k_enable == 1'b1)) begin
            // Data Inputs
            tensor_in_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= data_in;

            if (index_i_loop == index_j_loop && index_j_loop == index_k_loop) begin
              tensor_out_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= ONE_DATA;
            end else begin
              tensor_out_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= ZERO_DATA;
            end

            // FSM Control
            if (index_k_loop == size_k_in - ONE_CONTROL) begin
              inverse_ctrl_fsm_int <= STATE_ENDER_J;
            end else begin
              inverse_ctrl_fsm_int <= STATE_ENDER_K;
            end
          end

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;
          data_k_enable <= 1'b0;

        end
        STATE_INPUT_K: begin  // STEP 3

          if (data_in_k_enable == 1'b1) begin
            // Data Inputs
            tensor_in_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= data_in;

            if (index_i_loop == index_j_loop && index_j_loop == index_k_loop) begin
              tensor_out_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= ONE_DATA;
            end else begin
              tensor_out_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= ZERO_DATA;
            end

            // FSM Control
            if ((index_j_loop == size_j_in - ONE_CONTROL) && (index_k_loop == size_k_in - ONE_CONTROL)) begin
              inverse_ctrl_fsm_int <= STATE_ENDER_I;
            end else if (index_k_loop == size_k_in - ONE_CONTROL) begin
              inverse_ctrl_fsm_int <= STATE_ENDER_J;
            end else begin
              inverse_ctrl_fsm_int <= STATE_ENDER_K;
            end
          end

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;
          data_k_enable <= 1'b0;

        end
        STATE_ENDER_I: begin  // STEP 4

          if ((index_i_loop == size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL) &&
              (index_k_loop == size_k_in - ONE_CONTROL)) begin
            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // Data Internal
            tensor_out_int <= function_tensor_inverse(size_i_in, size_j_in, size_k_in, tensor_in_int);

            // FSM Control
            inverse_ctrl_fsm_int <= STATE_CLEAN_I;
          end else if ((index_i_loop < size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL) &&
                       (index_k_loop == size_k_in - ONE_CONTROL)) begin
            // Control Outputs
            data_i_enable <= 1'b1;
            data_j_enable <= 1'b1;
            data_k_enable <= 1'b1;

            // Control Internal
            index_i_loop <= index_i_loop + ONE_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            inverse_ctrl_fsm_int <= STATE_INPUT_I;
          end

        end
        STATE_ENDER_J: begin  // STEP 5

          if ((index_j_loop < size_j_in - ONE_CONTROL) && (index_k_loop == size_k_in - ONE_CONTROL)) begin
            // Control Outputs
            data_j_enable <= 1'b1;
            data_k_enable <= 1'b1;

            // Control Internal
            index_j_loop <= index_j_loop + ONE_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            inverse_ctrl_fsm_int <= STATE_INPUT_J;
          end

        end
        STATE_ENDER_K: begin  // STEP 6

          if (index_k_loop < size_k_in - ONE_CONTROL) begin
            // Control Outputs
            data_k_enable <= 1'b1;

            // Control Internal
            index_k_loop <= index_k_loop + ONE_CONTROL;

            // FSM Control
            inverse_ctrl_fsm_int <= STATE_INPUT_K;
          end

        end
        STATE_CLEAN_I: begin  // STEP 7

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;
          data_k_enable <= 1'b0;

          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;
          data_out_k_enable <= 1'b0;

          // FSM Control
          inverse_ctrl_fsm_int <= STATE_OPERATION_K;

        end
        STATE_CLEAN_J: begin  // STEP 8

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;
          data_k_enable <= 1'b0;

          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;
          data_out_k_enable <= 1'b0;

          // FSM Control
          if (index_k_loop == size_k_in - ONE_CONTROL) begin
            inverse_ctrl_fsm_int <= STATE_OPERATION_J;
          end else begin
            inverse_ctrl_fsm_int <= STATE_OPERATION_K;
          end

        end
        STATE_CLEAN_K: begin  // STEP 9

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;
          data_k_enable <= 1'b0;

          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;
          data_out_k_enable <= 1'b0;

          // FSM Control
          if ((index_j_loop == size_j_in - ONE_CONTROL) && (index_k_loop == size_k_in - ONE_CONTROL)) begin
            inverse_ctrl_fsm_int <= STATE_OPERATION_I;
          end else if (index_k_loop == size_k_in - ONE_CONTROL) begin
            inverse_ctrl_fsm_int <= STATE_OPERATION_J;
          end else begin
            inverse_ctrl_fsm_int <= STATE_OPERATION_K;
          end

        end
        STATE_OPERATION_I: begin  // STEP 10

          if ((index_i_loop == size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL) &&
              (index_k_loop == size_k_in - ONE_CONTROL)) begin
            // Data Outputs
            data_out <= tensor_out_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];

            // Control Outputs
            ready <= 1'b1;

            data_out_i_enable <= 1'b1;
            data_out_j_enable <= 1'b1;
            data_out_k_enable <= 1'b1;

            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            inverse_ctrl_fsm_int <= STATE_STARTER;
          end else if ((index_i_loop < size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL) &&
                       (index_k_loop == size_k_in - ONE_CONTROL)) begin
            // Data Outputs
            data_out <= tensor_out_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];

            // Control Outputs
            data_out_i_enable <= 1'b1;
            data_out_j_enable <= 1'b1;
            data_out_k_enable <= 1'b1;

            // Control Internal
            index_i_loop <= index_i_loop + ONE_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            inverse_ctrl_fsm_int <= STATE_CLEAN_I;
          end

        end
        STATE_OPERATION_J: begin  // STEP 11

          if ((index_j_loop < size_j_in - ONE_CONTROL) && (index_k_loop == size_k_in - ONE_CONTROL)) begin
            // Data Outputs
            data_out <= tensor_out_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];

            // Control Outputs
            data_out_j_enable <= 1'b1;
            data_out_k_enable <= 1'b1;

            // Control Internal
            index_j_loop <= index_j_loop + ONE_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            inverse_ctrl_fsm_int <= STATE_CLEAN_J;
          end

        end
        STATE_OPERATION_K: begin  // STEP 12

          if (index_k_loop < size_k_in - ONE_CONTROL) begin
            // Data Outputs
            data_out <= tensor_out_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];

            // Control Outputs
            data_out_k_enable <= 1'b1;

            // Control Internal
            index_k_loop <= index_k_loop + ONE_CONTROL;

            // FSM Control
            inverse_ctrl_fsm_int <= STATE_CLEAN_K;
          end

        end
        default: begin
          // FSM Control
          inverse_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

endmodule
