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

// Control the trainer operation through the START and READY handshake.
module model_trainer #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the trainer.
  input      start,
  output reg ready,

  // Transfer strobes for the X input.
  input x_in_t_enable,
  input x_in_x_enable,

  // Transfer strobes for the X output.
  output reg x_out_t_enable,
  output reg x_out_x_enable,

  // Transfer strobes for the H input.
  input h_in_t_enable,
  input h_in_l_enable,

  // Transfer strobes for the H output.
  output reg h_out_t_enable,
  output reg h_out_l_enable,

  // Transfer strobes for the W output.
  output reg w_out_l_enable,
  output reg w_out_x_enable,

  // Transfer strobes for the B output along dimension L.
  output reg b_out_l_enable,

  // DATA
  // Dimension limits for the trainer.
  input [CONTROL_SIZE-1:0] size_t_in,
  input [CONTROL_SIZE-1:0] size_x_in,
  input [CONTROL_SIZE-1:0] size_l_in,

  // Input data for the X channel.
  input [DATA_SIZE-1:0] x_in,
  input [DATA_SIZE-1:0] h_in,

  // Output data for the W channel.
  output reg [DATA_SIZE-1:0] w_out,
  output reg [DATA_SIZE-1:0] b_out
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
    STATE_INPUT_X_IN_X,
    STATE_CLEAN_X_IN_T,
    STATE_CLEAN_X_IN_X
  } controller_x_in_fsm_t;

  // Legal phases of the controller h in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_H_IN,
    STATE_INPUT_H_IN_T,
    STATE_INPUT_H_IN_L,
    STATE_CLEAN_H_IN_T,
    STATE_CLEAN_H_IN_L
  } controller_h_in_fsm_t;

  // Legal phases of the controller w output sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_W_OUT,
    STATE_CLEAN_W_OUT_L,
    STATE_CLEAN_W_OUT_X,
    STATE_OUTPUT_W_OUT_L,
    STATE_OUTPUT_W_OUT_X
  } controller_w_out_fsm_t;

  // Legal phases of the controller b output sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_B_OUT,
    STATE_CLEAN_B_OUT_L,
    STATE_OUTPUT_B_OUT_L
  } controller_b_out_fsm_t;

  // Legal phases of the controller output sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_OUT,
    STATE_CLEAN_OUT,
    STATE_OUTPUT_OUT
  } controller_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_x_in_fsm_t controller_x_in_fsm_int = STATE_STARTER_X_IN;
  controller_h_in_fsm_t controller_h_in_fsm_int = STATE_STARTER_H_IN;

  // Current phase of the controller w output.
  controller_w_out_fsm_t controller_w_out_fsm_int = STATE_STARTER_W_OUT;
  controller_b_out_fsm_t controller_b_out_fsm_int = STATE_STARTER_B_OUT;

  // Current phase of the controller output.
  controller_out_fsm_t controller_out_fsm_int = STATE_STARTER_OUT;

  // Buffer
  // Buffer the matrix X input for the current operation.
  matrix_buffer_t matrix_x_in_int;
  matrix_buffer_t matrix_h_in_int;

  // Buffer the matrix W output for the current operation.
  matrix_buffer_t matrix_w_out_int;
  vector_buffer_t vector_b_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_t_x_in_loop;
  reg [CONTROL_SIZE-1:0] index_x_x_in_loop;

  // Position counters for t h input loop.
  reg [CONTROL_SIZE-1:0] index_t_h_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_h_in_loop;

  // Position counters for l w output loop.
  reg [CONTROL_SIZE-1:0] index_l_w_out_loop;
  reg [CONTROL_SIZE-1:0] index_x_w_out_loop;

  // Position counters for l b output loop.
  reg [CONTROL_SIZE-1:0] index_l_b_out_loop;

  // Enable transfers on the data x in path.
  reg data_x_in_enable_int;
  reg data_h_in_enable_int;

  // Enable transfers on the data w output path.
  reg data_w_out_enable_int;
  reg data_b_out_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // CONTROL
  // Sequence the x input state machine.
  always @(posedge clk or negedge rst) begin : p_x_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      x_out_t_enable <= 1'b0;
      x_out_x_enable <= 1'b0;

      // Control Internal
      index_t_x_in_loop <= ZERO_CONTROL;
      index_x_x_in_loop <= ZERO_CONTROL;

      data_x_in_enable_int <= 1'b0;

    end else begin

      case (controller_x_in_fsm_int)
        STATE_STARTER_X_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            x_out_t_enable <= 1'b1;
            x_out_x_enable <= 1'b1;

            // Control Internal
            index_t_x_in_loop <= ZERO_CONTROL;
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= 1'b0;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_T;
          end else begin
            // Control Outputs
            x_out_t_enable <= 1'b0;
            x_out_x_enable <= 1'b0;
          end

        end
        STATE_INPUT_X_IN_T: begin  // STEP 1

          if ((x_in_t_enable == 1'b1) && (x_in_x_enable == 1'b1)) begin
            // Data Inputs
            matrix_x_in_int[matrix_index(index_t_x_in_loop, index_x_x_in_loop)] <= x_in;

            // FSM Control
            controller_x_in_fsm_int <= STATE_CLEAN_X_IN_X;
          end

          // Control Outputs
          x_out_t_enable <= 1'b0;
          x_out_x_enable <= 1'b0;

        end
        STATE_INPUT_X_IN_X: begin  // STEP 2

          if (x_in_x_enable == 1'b1) begin
            // Data Inputs
            matrix_x_in_int[matrix_index(index_t_x_in_loop, index_x_x_in_loop)] <= x_in;

            // FSM Control
            if (index_x_x_in_loop == size_x_in - ONE_CONTROL) begin
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_T;
            end else begin
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_X;
            end
          end

          // Control Outputs
          x_out_x_enable <= 1'b0;

        end
        STATE_CLEAN_X_IN_T: begin  // STEP 3

          if ((index_t_x_in_loop == size_t_in - ONE_CONTROL) && (index_x_x_in_loop == size_x_in - ONE_CONTROL)) begin
            // Control Outputs
            x_out_t_enable <= 1'b1;
            x_out_x_enable <= 1'b1;

            // Control Internal
            index_t_x_in_loop <= ZERO_CONTROL;
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= 1'b1;

            // FSM Control
            controller_x_in_fsm_int <= STATE_STARTER_X_IN;
          end else
            if ((index_t_x_in_loop < size_t_in - ONE_CONTROL) && (index_x_x_in_loop == size_x_in - ONE_CONTROL)) begin
            // Control Outputs
            x_out_t_enable <= 1'b1;
            x_out_x_enable <= 1'b1;

            // Control Internal
            index_t_x_in_loop <= index_t_x_in_loop + ONE_CONTROL;
            index_x_x_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_T;
          end

        end
        STATE_CLEAN_X_IN_X: begin  // STEP 4

          if (index_x_x_in_loop < size_x_in - ONE_CONTROL) begin
            // Control Outputs
            x_out_x_enable <= 1'b1;

            // Control Internal
            index_x_x_in_loop <= index_x_x_in_loop + ONE_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_X;
          end

        end
        default: begin
          // FSM Control
          controller_x_in_fsm_int <= STATE_STARTER_X_IN;
        end
      endcase
    end
  end

  // Sequence the h input state machine.
  always @(posedge clk or negedge rst) begin : p_h_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      h_out_t_enable <= 1'b0;
      h_out_l_enable <= 1'b0;

      // Control Internal
      index_t_h_in_loop <= ZERO_CONTROL;
      index_l_h_in_loop <= ZERO_CONTROL;

      data_h_in_enable_int <= 1'b0;

    end else begin

      case (controller_h_in_fsm_int)
        STATE_STARTER_H_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            h_out_t_enable <= 1'b1;
            h_out_l_enable <= 1'b1;

            // Control Internal
            index_t_h_in_loop <= ZERO_CONTROL;
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= 1'b0;

            // FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_T;
          end else begin
            // Control Outputs
            h_out_t_enable <= 1'b0;
            h_out_l_enable <= 1'b0;
          end

        end
        STATE_INPUT_H_IN_T: begin  // STEP 1

          if ((h_in_t_enable == 1'b1) && (h_in_l_enable == 1'b1)) begin
            // Data Inputs
            matrix_h_in_int[matrix_index(index_t_h_in_loop, index_l_h_in_loop)] <= h_in;

            // FSM Control
            controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
          end

          // Control Outputs
          h_out_t_enable <= 1'b0;
          h_out_l_enable <= 1'b0;

        end
        STATE_INPUT_H_IN_L: begin  // STEP 2

          if (h_in_l_enable == 1'b1) begin
            // Data Inputs
            matrix_h_in_int[matrix_index(index_t_h_in_loop, index_l_h_in_loop)] <= h_in;

            // FSM Control
            if (index_l_h_in_loop == size_l_in - ONE_CONTROL) begin
              controller_h_in_fsm_int <= STATE_CLEAN_H_IN_T;
            end else begin
              controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
            end
          end

          // Control Outputs
          h_out_l_enable <= 1'b0;

        end
        STATE_CLEAN_H_IN_T: begin  // STEP 3

          if ((index_t_h_in_loop == size_t_in - ONE_CONTROL) && (index_l_h_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            h_out_t_enable <= 1'b1;
            h_out_l_enable <= 1'b1;

            // Control Internal
            index_t_h_in_loop <= ZERO_CONTROL;
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= 1'b1;

            // FSM Control
            controller_h_in_fsm_int <= STATE_STARTER_H_IN;
          end else
            if ((index_t_h_in_loop < size_t_in - ONE_CONTROL) && (index_l_h_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            h_out_t_enable <= 1'b1;
            h_out_l_enable <= 1'b1;

            // Control Internal
            index_t_h_in_loop <= index_t_h_in_loop + ONE_CONTROL;
            index_l_h_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_T;
          end

        end
        STATE_CLEAN_H_IN_L: begin  // STEP 4

          if (index_l_h_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            h_out_l_enable <= 1'b1;

            // Control Internal
            index_l_h_in_loop <= index_l_h_in_loop + ONE_CONTROL;

            // FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_L;
          end

        end
        default: begin
          // FSM Control
          controller_h_in_fsm_int <= STATE_STARTER_H_IN;
        end
      endcase
    end
  end

  // dW(l;x) = summation(d*(t;l) · x(t;x))[t in 0 to T]
  always @(posedge clk or negedge rst) begin : p_w_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      w_out <= ZERO_DATA;

      // Control Outputs
      w_out_l_enable <= 1'b0;
      w_out_x_enable <= 1'b0;

      // Control Internal
      data_w_out_enable_int <= 1'b0;

      index_l_w_out_loop <= ZERO_CONTROL;
      index_x_w_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_w_out_fsm_int)
        STATE_STARTER_W_OUT: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Internal
            index_l_w_out_loop <= ZERO_CONTROL;
            index_x_w_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_L;
          end

          // Control Outputs
          w_out_l_enable <= 1'b0;
          w_out_x_enable <= 1'b0;

        end
        STATE_CLEAN_W_OUT_L: begin  // STEP 1
          if (index_l_w_out_loop == ZERO_CONTROL && index_x_w_out_loop == ZERO_CONTROL) begin
            if (data_x_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1) begin
              // Data Internal
              matrix_w_out_int <= function_model_pnn_w_trainer(
                size_t_in, size_x_in, size_l_in, matrix_x_in_int, matrix_h_in_int
              );

              // Control Internal
              data_w_out_enable_int <= 1'b0;

              index_l_w_out_loop <= ZERO_CONTROL;
              index_x_w_out_loop <= ZERO_CONTROL;

              // FSM Control
              controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_X;
            end
          end else begin
            // FSM Control
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_X;
          end

          // Control Outputs
          w_out_l_enable <= 1'b0;
          w_out_x_enable <= 1'b0;

        end
        STATE_CLEAN_W_OUT_X: begin  // STEP 2

          // Control Outputs
          w_out_x_enable <= 1'b0;

          // FSM Control
          if (index_x_w_out_loop == size_x_in - ONE_CONTROL) begin
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_L;
          end else begin
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_X;
          end

        end
        STATE_OUTPUT_W_OUT_L: begin  // STEP 3

          if ((index_l_w_out_loop == size_l_in - ONE_CONTROL) && (index_x_w_out_loop == size_x_in - ONE_CONTROL)) begin
            // Data Outputs
            w_out <= matrix_w_out_int[matrix_index(index_l_w_out_loop, index_x_w_out_loop)];

            // Control Outputs
            w_out_l_enable <= 1'b1;
            w_out_x_enable <= 1'b1;

            // Control Internal
            data_w_out_enable_int <= 1'b1;

            index_l_w_out_loop <= ZERO_CONTROL;
            index_x_w_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_STARTER_W_OUT;
          end else
            if ((index_l_w_out_loop < size_l_in - ONE_CONTROL) && (index_x_w_out_loop == size_x_in - ONE_CONTROL)) begin
            // Data Outputs
            w_out <= matrix_w_out_int[matrix_index(index_l_w_out_loop, index_x_w_out_loop)];

            // Control Outputs
            w_out_l_enable <= 1'b1;
            w_out_x_enable <= 1'b1;

            // Control Internal
            index_l_w_out_loop <= index_l_w_out_loop + ONE_CONTROL;
            index_x_w_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_L;
          end

        end
        STATE_OUTPUT_W_OUT_X: begin  // STEP 4

          if (index_x_w_out_loop < size_x_in - ONE_CONTROL) begin
            // Control Outputs
            w_out_x_enable <= 1'b1;

            // Control Internal
            index_x_w_out_loop <= index_x_w_out_loop + ONE_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_X;
          end

        end
        default: begin
          // FSM Control
          controller_w_out_fsm_int <= STATE_STARTER_W_OUT;
        end
      endcase
    end
  end

  // db(l) = summation(d*(t;l))[t in 0 to T]
  always @(posedge clk or negedge rst) begin : p_b_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      b_out <= ZERO_DATA;

      // Control Outputs
      b_out_l_enable <= 1'b0;

      // Control Internal
      data_b_out_enable_int <= 1'b0;

      index_l_b_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_b_out_fsm_int)
        STATE_STARTER_B_OUT: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Internal
            index_l_b_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= STATE_CLEAN_B_OUT_L;
          end

          // Control Outputs
          b_out_l_enable <= 1'b0;

        end
        STATE_CLEAN_B_OUT_L: begin  // STEP 1
          if (index_l_b_out_loop == ZERO_CONTROL) begin
            if (data_h_in_enable_int == 1'b1) begin
              // Control Internal
              vector_b_out_int <= function_model_pnn_b_trainer(size_t_in, size_l_in, matrix_h_in_int);

              // Control Internal
              data_b_out_enable_int <= 1'b0;

              index_l_b_out_loop <= ZERO_CONTROL;

              // FSM Control
              controller_b_out_fsm_int <= STATE_OUTPUT_B_OUT_L;
            end
          end else begin
            // FSM Control
            controller_b_out_fsm_int <= STATE_OUTPUT_B_OUT_L;
          end

          // Control Outputs
          b_out_l_enable <= 1'b0;

        end
        STATE_OUTPUT_B_OUT_L: begin  // STEP 2

          if (index_l_b_out_loop == size_l_in - ONE_CONTROL) begin
            // Control Internal
            data_b_out_enable_int <= 1'b1;

            index_l_b_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= STATE_STARTER_B_OUT;
          end else if (index_l_b_out_loop < size_l_in - ONE_CONTROL) begin
            // Control Internal
            index_l_b_out_loop <= index_l_b_out_loop + ONE_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= STATE_CLEAN_B_OUT_L;
          end

          // Data Outputs
          b_out <= vector_b_out_int[index_l_b_out_loop];

          // Control Outputs
          b_out_l_enable <= 1'b1;

        end
        default: begin
          // FSM Control
          controller_b_out_fsm_int <= STATE_STARTER_B_OUT;
        end
      endcase
    end
  end

  // Sequence the output state machine.
  always @(posedge clk or negedge rst) begin : p_out_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      ready <= 1'b0;
    end else begin

      case (controller_out_fsm_int)
        STATE_STARTER_OUT: begin  // STEP 0
          if (start == 1'b1) begin
            // FSM Control
            controller_out_fsm_int <= STATE_CLEAN_OUT;
          end

          // Control Outputs
          ready <= 1'b0;

        end
        STATE_CLEAN_OUT: begin  // STEP 1

          if (data_w_out_enable_int == 1'b1 && data_b_out_enable_int == 1'b1) begin
            // FSM Control
            controller_out_fsm_int <= STATE_OUTPUT_OUT;
          end

        end
        STATE_OUTPUT_OUT: begin  // STEP 2

          // Control Outputs
          ready <= 1'b1;

          // FSM Control
          controller_out_fsm_int <= STATE_STARTER_OUT;

        end
        default: begin
          // FSM Control
          controller_out_fsm_int <= STATE_STARTER_OUT;
        end
      endcase
    end
  end

endmodule
