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

// Control the trainer matrix differentiation operation through the START and READY handshake.
module model_trainer_matrix_differentiation #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the trainer matrix differentiation.
  input      start,
  output reg ready,

  // Transfer strobes for the X input.
  input x_in_t_enable,
  input x_in_i_enable,
  input x_in_l_enable,

  // Transfer strobes for the X output.
  output reg x_out_t_enable,
  output reg x_out_i_enable,
  output reg x_out_l_enable,

  // Transfer strobes for the Y output.
  output reg y_out_t_enable,
  output reg y_out_i_enable,
  output reg y_out_l_enable,

  // DATA
  // Dimension limits for the trainer matrix differentiation.
  input [CONTROL_SIZE-1:0] size_t_in,
  input [CONTROL_SIZE-1:0] size_r_in,
  input [CONTROL_SIZE-1:0] size_l_in,

  // Length of the input sequence.
  input [DATA_SIZE-1:0] length_in,

  // Input data for the X channel.
  input [DATA_SIZE-1:0] x_in,

  // Output data for the Y channel.
  output reg [DATA_SIZE-1:0] y_out
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_pnn_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STATE_STARTER_X_IN,
    STATE_INPUT_X_IN_T,
    STATE_INPUT_X_IN_I,
    STATE_INPUT_X_IN_L,
    STATE_CLEAN_X_IN_T,
    STATE_CLEAN_X_IN_I,
    STATE_CLEAN_X_IN_L
  } controller_x_in_fsm_t;

  // Legal phases of the controller y output sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_Y_OUT,
    STATE_CLEAN_Y_OUT_T,
    STATE_CLEAN_Y_OUT_I,
    STATE_CLEAN_Y_OUT_L,
    STATE_OUTPUT_Y_OUT_T,
    STATE_OUTPUT_Y_OUT_I,
    STATE_OUTPUT_Y_OUT_L
  } controller_y_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_x_in_fsm_t controller_x_in_fsm_int = STATE_STARTER_X_IN;

  // Current phase of the controller y output.
  controller_y_out_fsm_t controller_y_out_fsm_int = STATE_STARTER_Y_OUT;

  // Buffer
  // Buffer the tensor X input for the current operation.
  tensor_buffer_t tensor_x_in_int;

  // Buffer the tensor Y output for the current operation.
  tensor_buffer_t tensor_y_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_t_x_in_loop;
  reg [CONTROL_SIZE-1:0] index_i_x_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_x_in_loop;

  // Position counters for t y output loop.
  reg [CONTROL_SIZE-1:0] index_t_y_out_loop;
  reg [CONTROL_SIZE-1:0] index_i_y_out_loop;
  reg [CONTROL_SIZE-1:0] index_l_y_out_loop;

  // Enable transfers on the data x in path.
  reg data_x_in_enable_int;

  // Enable transfers on the data y output path.
  reg data_y_out_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // CONTROL
  // Sequence the x input state machine.
  always @(posedge clk or negedge rst) begin : p_x_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      x_out_t_enable <= 1'b0;
      x_out_i_enable <= 1'b0;
      x_out_l_enable <= 1'b0;

      // Control Internal
      index_t_x_in_loop <= ZERO_CONTROL;
      index_i_x_in_loop <= ZERO_CONTROL;
      index_l_x_in_loop <= ZERO_CONTROL;

      data_x_in_enable_int <= 1'b0;

    end else begin

      case (controller_x_in_fsm_int)
        STATE_STARTER_X_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            x_out_t_enable <= 1'b1;
            x_out_i_enable <= 1'b1;
            x_out_l_enable <= 1'b1;

            // Control Internal
            index_t_x_in_loop <= ZERO_CONTROL;
            index_i_x_in_loop <= ZERO_CONTROL;
            index_l_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= 1'b0;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_T;
          end else begin
            // Control Outputs
            x_out_t_enable <= 1'b0;
            x_out_i_enable <= 1'b0;
            x_out_l_enable <= 1'b0;
          end

        end
        STATE_INPUT_X_IN_T: begin  // STEP 1

          if ((x_in_t_enable == 1'b1) && (x_in_i_enable == 1'b1) && (x_in_l_enable == 1'b1)) begin
            // Data Inputs
            tensor_x_in_int[tensor_index(index_t_x_in_loop, index_i_x_in_loop, index_l_x_in_loop)] <= x_in;

            // FSM Control
            controller_x_in_fsm_int <= STATE_CLEAN_X_IN_L;
          end

          // Control Outputs
          x_out_t_enable <= 1'b0;
          x_out_i_enable <= 1'b0;
          x_out_l_enable <= 1'b0;

        end
        STATE_INPUT_X_IN_I: begin  // STEP 2

          if (x_in_i_enable == 1'b1 && x_in_l_enable == 1'b1) begin
            // Data Inputs
            tensor_x_in_int[tensor_index(index_t_x_in_loop, index_i_x_in_loop, index_l_x_in_loop)] <= x_in;

            // FSM Control
            if (index_l_x_in_loop == size_l_in - ONE_CONTROL) begin
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_T;
            end else begin
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_L;
            end
          end

          // Control Outputs
          x_out_i_enable <= 1'b0;
          x_out_l_enable <= 1'b0;

        end
        STATE_INPUT_X_IN_L: begin  // STEP 3

          if (x_in_l_enable == 1'b1) begin
            // Data Inputs
            tensor_x_in_int[tensor_index(index_t_x_in_loop, index_i_x_in_loop, index_l_x_in_loop)] <= x_in;

            // FSM Control
            if ((index_i_x_in_loop == size_r_in - ONE_CONTROL) && (index_l_x_in_loop == size_l_in - ONE_CONTROL)) begin
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_T;
            end else if (index_l_x_in_loop == size_l_in - ONE_CONTROL) begin
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_I;
            end else begin
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_L;
            end
          end

          // Control Outputs
          x_out_l_enable <= 1'b0;

        end
        STATE_CLEAN_X_IN_T: begin  // STEP 4

          if ((index_t_x_in_loop == size_t_in - ONE_CONTROL) && (index_i_x_in_loop == size_r_in - ONE_CONTROL)) begin
            // Control Outputs
            x_out_t_enable <= 1'b1;
            x_out_i_enable <= 1'b1;
            x_out_l_enable <= 1'b1;

            // Control Internal
            index_t_x_in_loop <= ZERO_CONTROL;
            index_i_x_in_loop <= ZERO_CONTROL;
            index_l_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= 1'b1;

            // FSM Control
            controller_x_in_fsm_int <= STATE_STARTER_X_IN;
          end else
            if ((index_t_x_in_loop < size_t_in - ONE_CONTROL) && (index_i_x_in_loop == size_r_in - ONE_CONTROL)) begin
            // Control Outputs
            x_out_t_enable <= 1'b1;
            x_out_i_enable <= 1'b1;
            x_out_l_enable <= 1'b1;

            // Control Internal
            index_t_x_in_loop <= index_t_x_in_loop + ONE_CONTROL;
            index_i_x_in_loop <= ZERO_CONTROL;
            index_l_x_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_T;
          end

        end
        STATE_CLEAN_X_IN_I: begin  // STEP 5

          if ((index_i_x_in_loop < size_r_in - ONE_CONTROL) && (index_l_x_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            x_out_i_enable <= 1'b1;
            x_out_l_enable <= 1'b1;

            // Control Internal
            index_i_x_in_loop <= index_i_x_in_loop + ONE_CONTROL;
            index_l_x_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_I;
          end

        end
        STATE_CLEAN_X_IN_L: begin  // STEP 6

          if (index_l_x_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            x_out_l_enable <= 1'b1;

            // Control Internal
            index_l_x_in_loop <= index_l_x_in_loop + ONE_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_L;
          end

        end
        default: begin
          // FSM Control
          controller_x_in_fsm_int <= STATE_STARTER_X_IN;
        end
      endcase
    end
  end

  // Sequence the y output state machine.
  always @(posedge clk or negedge rst) begin : p_y_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      y_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      y_out_t_enable <= 1'b0;
      y_out_i_enable <= 1'b0;
      y_out_l_enable <= 1'b0;

      // Control Internal
      data_y_out_enable_int <= 1'b0;

      index_t_y_out_loop <= ZERO_CONTROL;
      index_i_y_out_loop <= ZERO_CONTROL;
      index_l_y_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_y_out_fsm_int)
        STATE_STARTER_Y_OUT: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Internal
            index_t_y_out_loop <= ZERO_CONTROL;
            index_i_y_out_loop <= ZERO_CONTROL;
            index_l_y_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_T;
          end

          // Control Outputs
          ready <= 1'b0;

          y_out_t_enable <= 1'b0;
          y_out_i_enable <= 1'b0;
          y_out_l_enable <= 1'b0;

        end
        STATE_CLEAN_Y_OUT_T: begin  // STEP 1
          if (index_t_y_out_loop == ZERO_CONTROL && index_l_y_out_loop == ZERO_CONTROL) begin
            if (data_x_in_enable_int == 1'b1) begin
              // Data Internal
              tensor_y_out_int <= function_trainer_matrix_differentiation(
                size_t_in, size_r_in, size_l_in, length_in, tensor_x_in_int
              );

              // Control Internal
              data_y_out_enable_int <= 1'b0;

              index_t_y_out_loop <= ZERO_CONTROL;
              index_i_y_out_loop <= ZERO_CONTROL;
              index_l_y_out_loop <= ZERO_CONTROL;

              // FSM Control
              controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_L;
            end
          end else begin
            // FSM Control
            controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_L;
          end

          // Control Outputs
          y_out_t_enable <= 1'b0;
          y_out_i_enable <= 1'b0;
          y_out_l_enable <= 1'b0;

        end
        STATE_CLEAN_Y_OUT_I: begin  // STEP 2

          // Control Outputs
          y_out_i_enable <= 1'b0;
          y_out_l_enable <= 1'b0;

          // FSM Control
          if (index_l_y_out_loop == size_l_in - ONE_CONTROL) begin
            controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_I;
          end else begin
            controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_L;
          end

        end
        STATE_CLEAN_Y_OUT_L: begin  // STEP 3

          // Control Outputs
          y_out_l_enable <= 1'b0;

          // FSM Control
          if ((index_i_y_out_loop == size_l_in - ONE_CONTROL) && (index_l_y_out_loop == size_l_in - ONE_CONTROL)) begin
            controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_T;
          end else if (index_l_y_out_loop == size_l_in - ONE_CONTROL) begin
            controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_I;
          end else begin
            controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_L;
          end

        end
        STATE_OUTPUT_Y_OUT_T: begin  // STEP 4

          if ((index_t_y_out_loop == size_t_in - ONE_CONTROL) && (index_i_y_out_loop == size_r_in - ONE_CONTROL)) begin
            // Data Outputs
            y_out <= tensor_y_out_int[tensor_index(index_t_y_out_loop, index_i_y_out_loop, index_l_y_out_loop)];

            // Control Outputs
            ready <= 1'b1;

            y_out_t_enable <= 1'b1;
            y_out_i_enable <= 1'b1;
            y_out_l_enable <= 1'b1;

            // Control Internal
            data_y_out_enable_int <= 1'b1;

            index_t_y_out_loop <= ZERO_CONTROL;
            index_i_y_out_loop <= ZERO_CONTROL;
            index_l_y_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;
          end else
            if ((index_t_y_out_loop < size_t_in - ONE_CONTROL) && (index_i_y_out_loop == size_r_in - ONE_CONTROL)) begin
            // Data Outputs
            y_out <= tensor_y_out_int[tensor_index(index_t_y_out_loop, index_i_y_out_loop, index_l_y_out_loop)];

            // Control Outputs
            y_out_t_enable <= 1'b1;
            y_out_i_enable <= 1'b1;
            y_out_l_enable <= 1'b1;

            // Control Internal
            index_t_y_out_loop <= index_t_y_out_loop + ONE_CONTROL;
            index_i_y_out_loop <= ZERO_CONTROL;
            index_l_y_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_T;
          end

        end
        STATE_OUTPUT_Y_OUT_I: begin  // STEP 5

          if ((index_i_y_out_loop < size_r_in - ONE_CONTROL) && (index_l_y_out_loop == size_l_in - ONE_CONTROL)) begin
            // Data Outputs
            y_out <= tensor_y_out_int[tensor_index(index_t_y_out_loop, index_i_y_out_loop, index_l_y_out_loop)];

            // Control Outputs
            y_out_i_enable <= 1'b1;
            y_out_l_enable <= 1'b1;

            // Control Internal
            index_i_y_out_loop <= index_i_y_out_loop + ONE_CONTROL;
            index_l_y_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_I;
          end

        end
        STATE_OUTPUT_Y_OUT_L: begin  // STEP 6

          if (index_l_y_out_loop < size_l_in - ONE_CONTROL) begin
            // Data Outputs
            y_out <= tensor_y_out_int[tensor_index(index_t_y_out_loop, index_i_y_out_loop, index_l_y_out_loop)];

            // Control Outputs
            y_out_l_enable <= 1'b1;

            // Control Internal
            index_l_y_out_loop <= index_l_y_out_loop + ONE_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_L;
          end

        end
        default: begin
          // FSM Control
          controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;
        end
      endcase
    end
  end

endmodule
