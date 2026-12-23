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
module accelerator_trainer #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the trainer.
  input       start,
  output wire ready,

  // Transfer strobes for the X input.
  input x_in_t_enable,
  input x_in_x_enable,

  // Transfer strobes for the X output.
  output reg x_out_t_enable,
  output reg x_out_x_enable,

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

  // Output data for the W channel.
  output reg [DATA_SIZE-1:0] w_out,
  output reg [DATA_SIZE-1:0] b_out
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;
  import accelerator_pnn_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  // Legal phases of the controller x in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_X_IN,
    STATE_INPUT_X_IN_T,
    STATE_INPUT_X_IN_X,
    STATE_CLEAN_X_IN_T,
    STATE_CLEAN_X_IN_X
  } controller_x_in_fsm_t;

  // Ops
  // Legal phases of the controller differentiation sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_DIFFERENTIATION,
    STATE_INPUT_I_DIFFERENTIATION,
    STATE_INPUT_J_DIFFERENTIATION,
    STATE_INPUT_K_DIFFERENTIATION,
    STATE_CLEAN_I_DIFFERENTIATION,
    STATE_CLEAN_J_DIFFERENTIATION,
    STATE_CLEAN_K_DIFFERENTIATION
  } controller_differentiation_fsm_t;

  // Output
  // Legal phases of the controller w output sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_W_OUT,
    STATE_CLEAN_W_OUT_L,
    STATE_CLEAN_W_OUT_X,
    STATE_OUTPUT_W_OUT_L,
    STATE_OUTPUT_W_OUT_X
  } controller_w_out_fsm_t;

  // Legal phases of the controller b output sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_B_OUT,
    STATE_CLEAN_B_OUT_T,
    STATE_CLEAN_B_OUT_L,
    STATE_OUTPUT_B_OUT_T,
    STATE_OUTPUT_B_OUT_L
  } controller_b_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  // Current phase of the controller x in.
  controller_x_in_fsm_t controller_x_in_fsm_int = STATE_STARTER_X_IN;

  // Ops
  // Current phase of the controller differentiation.
  controller_differentiation_fsm_t controller_differentiation_fsm_int = STATE_STARTER_DIFFERENTIATION;

  // Output
  // Current phase of the controller w output.
  controller_w_out_fsm_t controller_w_out_fsm_int = STATE_STARTER_W_OUT;
  controller_b_out_fsm_t controller_b_out_fsm_int = STATE_STARTER_B_OUT;

  // Buffer
  // Input
  // Buffer the matrix X input for the current operation.
  matrix_buffer_t matrix_x_in_int;

  // Ops
  // Intermediate data for the tensor calculation.
  tensor_buffer_t tensor_operation_int;

  // Output
  // Buffer the matrix W output for the current operation.
  matrix_buffer_t matrix_w_out_int;
  vector_buffer_t vector_b_out_int;

  // Control Internal - Index
  // Input
  // Position counters for t x input loop.
  reg [CONTROL_SIZE-1:0] index_t_x_in_loop;
  reg [CONTROL_SIZE-1:0] index_x_x_in_loop;

  // Ops
  // Position counters for i differentiation loop.
  reg [CONTROL_SIZE-1:0] index_i_differentiation_loop;
  reg [CONTROL_SIZE-1:0] index_j_differentiation_loop;
  reg [CONTROL_SIZE-1:0] index_k_differentiation_loop;

  // Output
  // Position counters for l w output loop.
  reg [CONTROL_SIZE-1:0] index_l_w_out_loop;
  reg [CONTROL_SIZE-1:0] index_x_w_out_loop;

  // Position counters for l b output loop.
  reg [CONTROL_SIZE-1:0] index_l_b_out_loop;

  // Control Internal - Enable
  // Input
  // Enable transfers on the data x in path.
  reg data_x_in_enable_int;

  // Ops
  // Enable transfers on the data differentiation path.
  reg data_differentiation_enable_int;

  // DIFFERENTIATION
  // CONTROL
  // Request and completion handshake for the differentiation.
  reg start_differentiation;
  reg ready_differentiation;

  // Transfer strobes for the data input.
  reg data_in_i_enable_differentiation;
  reg data_in_j_enable_differentiation;
  reg data_in_k_enable_differentiation;

  // Enable transfers on the data i path.
  reg data_i_enable_differentiation;
  reg data_j_enable_differentiation;
  reg data_k_enable_differentiation;

  // Transfer strobes for the data output.
  reg data_out_i_enable_differentiation;
  reg data_out_j_enable_differentiation;

  // DATA
  // Dimension limits for the trainer.
  reg [CONTROL_SIZE-1:0] size_i_in_differentiation;
  reg [CONTROL_SIZE-1:0] size_j_in_differentiation;
  reg [CONTROL_SIZE-1:0] size_k_in_differentiation;
  reg [   DATA_SIZE-1:0] data_in_differentiation;
  reg [   DATA_SIZE-1:0] data_out_differentiation;

  // SCALAR FLOAT ADDER
  // CONTROL
  // Request a new operation from the scalar float adder.
  reg  start_scalar_float_adder;
  // Completion indication from the scalar float adder.
  wire ready_scalar_float_adder;

  // Operation selector for the scalar float adder.
  reg operation_scalar_float_adder;

  // DATA
  // Input operands for the scalar float adder.
  reg [DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  reg [DATA_SIZE-1:0] data_b_in_scalar_float_adder;

  // Result and status from the scalar float adder.
  wire [DATA_SIZE-1:0] data_out_scalar_float_adder;
  wire                 overflow_out_scalar_float_adder;

  // VECTOR SUMMATION
  // CONTROL
  // Request a new operation from the vector summation.
  reg  start_vector_summation;
  // Completion indication from the vector summation.
  wire ready_vector_summation;

  // Enable transfers on the data input length path.
  reg data_in_length_enable_vector_summation;
  reg data_in_enable_vector_summation;

  // Enable transfers on the data path.
  wire data_enable_length_vector_summation;
  wire data_enable_vector_summation;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_summation;

  // DATA
  // Dimension limits for the trainer.
  reg  [CONTROL_SIZE-1:0] size_in_vector_summation;
  reg  [CONTROL_SIZE-1:0] length_in_vector_summation;
  reg  [   DATA_SIZE-1:0] data_in_vector_summation;
  // Result from the vector summation.
  wire [   DATA_SIZE-1:0] data_out_vector_summation;

  // SCALAR FLOAT MULTIPLIER
  // CONTROL
  // Request a new operation from the scalar float multiplier.
  reg  start_scalar_float_multiplier;
  // Completion indication from the scalar float multiplier.
  wire ready_scalar_float_multiplier;

  // DATA
  // Input operands for the scalar float multiplier.
  reg [DATA_SIZE-1:0] data_a_in_scalar_float_multiplier;
  reg [DATA_SIZE-1:0] data_b_in_scalar_float_multiplier;

  // Result and status from the scalar float multiplier.
  wire [DATA_SIZE-1:0] data_out_scalar_float_multiplier;
  wire                 overflow_out_scalar_float_multiplier;

  // VECTOR DIFFERENTIATION
  // CONTROL
  // Request a new operation from the vector differentiation.
  reg  start_vector_differentiation;
  // Completion indication from the vector differentiation.
  wire ready_vector_differentiation;

  // Transfer strobes for the data input.
  reg data_in_enable_vector_differentiation;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_differentiation;

  // DATA
  // Dimension limits for the trainer.
  reg  [CONTROL_SIZE-1:0] size_in_vector_differentiation;
  reg  [   DATA_SIZE-1:0] length_in_vector_differentiation;
  reg  [   DATA_SIZE-1:0] data_in_vector_differentiation;
  // Result from the vector differentiation.
  wire [   DATA_SIZE-1:0] data_out_vector_differentiation;

  // Resolve independent process drivers as in std_logic.
  reg ready_w_out_driver;
  reg ready_b_out_driver;
  assign ready = ready_w_out_driver;
  assign ready = ready_b_out_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // INPUT CONTROL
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

  // OPS CONTROL
  always @(posedge clk or negedge rst) begin : p_differentiation_fsm
    if (rst == 1'b0) begin
      // Control Internal
      data_in_i_enable_differentiation <= 1'b0;
      data_in_j_enable_differentiation <= 1'b0;
      data_in_k_enable_differentiation <= 1'b0;

      data_differentiation_enable_int <= 1'b0;

      index_i_differentiation_loop <= ZERO_CONTROL;
      index_j_differentiation_loop <= ZERO_CONTROL;
      index_k_differentiation_loop <= ZERO_CONTROL;

    end else begin
      case (controller_differentiation_fsm_int)
        STATE_STARTER_DIFFERENTIATION: begin  // STEP 0
          // Control Internal
          data_in_i_enable_differentiation <= 1'b0;
          data_in_j_enable_differentiation <= 1'b0;
          data_in_k_enable_differentiation <= 1'b0;

          data_differentiation_enable_int <= 1'b0;

          if (start == 1'b1) begin
            // Data Inputs
            size_i_in_differentiation <= size_t_in;
            size_j_in_differentiation <= size_l_in;
            size_k_in_differentiation <= size_x_in;

            // Control Internal
            index_i_differentiation_loop <= ZERO_CONTROL;
            index_j_differentiation_loop <= ZERO_CONTROL;
            index_k_differentiation_loop <= ZERO_CONTROL;

            // FSM Control
            controller_differentiation_fsm_int <= STATE_INPUT_I_DIFFERENTIATION;
          end

        end
        STATE_INPUT_I_DIFFERENTIATION: begin  // STEP 5

          // Data Inputs
          data_in_differentiation <= tensor_operation_int[tensor_index(
            index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
          )];

          // Control Internal
          if (index_i_differentiation_loop == ZERO_CONTROL && index_j_differentiation_loop == ZERO_CONTROL &&
              index_k_differentiation_loop == ZERO_CONTROL) begin
            start_differentiation <= 1'b1;
          end

          data_in_i_enable_differentiation <= 1'b1;
          data_in_j_enable_differentiation <= 1'b1;
          data_in_k_enable_differentiation <= 1'b1;

          // FSM Control
          controller_differentiation_fsm_int <= STATE_CLEAN_K_DIFFERENTIATION;

        end
        STATE_INPUT_J_DIFFERENTIATION: begin  // STEP 5

          // Data Inputs
          data_in_differentiation <= tensor_operation_int[tensor_index(
            index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
          )];

          data_in_j_enable_differentiation <= 1'b1;
          data_in_k_enable_differentiation <= 1'b1;

          // FSM Control
          if (index_k_differentiation_loop == size_x_in - ONE_CONTROL) begin
            controller_differentiation_fsm_int <= STATE_CLEAN_J_DIFFERENTIATION;
          end else begin
            controller_differentiation_fsm_int <= STATE_CLEAN_K_DIFFERENTIATION;
          end

        end
        STATE_INPUT_K_DIFFERENTIATION: begin  // STEP 6

          // Data Inputs
          data_in_differentiation <= tensor_operation_int[tensor_index(
            index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
          )];

          // Control Internal
          data_in_k_enable_differentiation <= 1'b1;

          // FSM Control
          if ((index_j_differentiation_loop == size_x_in - ONE_CONTROL) &&
              (index_k_differentiation_loop == size_x_in - ONE_CONTROL)) begin
            controller_differentiation_fsm_int <= STATE_CLEAN_I_DIFFERENTIATION;
          end else if (index_k_differentiation_loop == size_x_in - ONE_CONTROL) begin
            controller_differentiation_fsm_int <= STATE_CLEAN_J_DIFFERENTIATION;
          end else begin
            controller_differentiation_fsm_int <= STATE_CLEAN_K_DIFFERENTIATION;
          end

        end
        STATE_CLEAN_I_DIFFERENTIATION: begin  // STEP 7

          if (data_i_enable_differentiation == 1'b1 && data_j_enable_differentiation == 1'b1 &&
              data_k_enable_differentiation == 1'b1) begin
            if ((index_j_differentiation_loop == size_l_in - ONE_CONTROL) &&
                (index_k_differentiation_loop == size_x_in - ONE_CONTROL)) begin
              // Data Internal
              tensor_operation_int[tensor_index(
                index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
              )] <= data_out_differentiation;

              // Control Internal
              data_differentiation_enable_int <= 1'b1;

              index_i_differentiation_loop <= ZERO_CONTROL;
              index_j_differentiation_loop <= ZERO_CONTROL;
              index_k_differentiation_loop <= ZERO_CONTROL;

              // FSM Control
              controller_differentiation_fsm_int <= STATE_STARTER_DIFFERENTIATION;
            end else if ((index_j_differentiation_loop < size_l_in - ONE_CONTROL) &&
                         (index_k_differentiation_loop == size_x_in - ONE_CONTROL)) begin
              // Data Internal
              tensor_operation_int[tensor_index(
                index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
              )] <= data_out_differentiation;

              // Control Internal
              index_i_differentiation_loop <= index_i_differentiation_loop + ONE_CONTROL;
              index_j_differentiation_loop <= ZERO_CONTROL;
              index_k_differentiation_loop <= ZERO_CONTROL;

              // FSM Control
              controller_differentiation_fsm_int <= STATE_INPUT_J_DIFFERENTIATION;
            end
          end else begin
            // Control Internal
            start_differentiation <= 1'b0;

            data_in_i_enable_differentiation <= 1'b0;
            data_in_j_enable_differentiation <= 1'b0;
            data_in_k_enable_differentiation <= 1'b0;
          end

        end
        STATE_CLEAN_J_DIFFERENTIATION: begin  // STEP 7

          if (data_j_enable_differentiation == 1'b1 && data_k_enable_differentiation == 1'b1) begin
            if ((index_j_differentiation_loop < size_l_in - ONE_CONTROL) &&
                (index_k_differentiation_loop == size_x_in - ONE_CONTROL)) begin
              // Data Internal
              tensor_operation_int[tensor_index(
                index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
              )] <= data_out_differentiation;

              // Control Internal
              index_j_differentiation_loop <= index_j_differentiation_loop + ONE_CONTROL;
              index_k_differentiation_loop <= ZERO_CONTROL;

              // FSM Control
              controller_differentiation_fsm_int <= STATE_INPUT_J_DIFFERENTIATION;
            end
          end else begin
            // Control Internal
            start_differentiation <= 1'b0;

            data_in_i_enable_differentiation <= 1'b0;
            data_in_j_enable_differentiation <= 1'b0;
            data_in_k_enable_differentiation <= 1'b0;
          end

        end
        STATE_CLEAN_K_DIFFERENTIATION: begin  // STEP 8

          if (data_k_enable_differentiation == 1'b1) begin
            if (index_k_differentiation_loop < size_x_in - ONE_CONTROL) begin
              // Data Internal
              tensor_operation_int[tensor_index(
                index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
              )] <= data_out_differentiation;

              // Control Internal
              index_k_differentiation_loop <= index_k_differentiation_loop + ONE_CONTROL;

              // FSM Control
              controller_differentiation_fsm_int <= STATE_INPUT_J_DIFFERENTIATION;
            end
          end else begin
            // Control Internal
            start_differentiation <= 1'b0;

            data_in_i_enable_differentiation <= 1'b0;
            data_in_j_enable_differentiation <= 1'b0;
            data_in_k_enable_differentiation <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_differentiation_fsm_int <= STATE_STARTER_DIFFERENTIATION;
        end
      endcase
    end
  end

  // OUTPUT CONTROL
  // dW(l;x) = summation(d*(t;l) · x(t;x))[t in 0 to T]
  always @(posedge clk or negedge rst) begin : p_w_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      w_out <= ZERO_DATA;

      // Control Outputs
      ready_w_out_driver <= 1'b0;

      w_out_l_enable <= 1'b0;
      w_out_x_enable <= 1'b0;

      // Control Internal
      index_l_w_out_loop <= ZERO_CONTROL;
      index_x_w_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_w_out_fsm_int)
        STATE_STARTER_W_OUT: begin  // STEP 0
          if (data_x_in_enable_int == 1'b1) begin
            // Data Internal

            // Control Internal
            index_l_w_out_loop <= ZERO_CONTROL;
            index_x_w_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_L;
          end

        end
        STATE_CLEAN_W_OUT_L: begin  // STEP 1
          // Control Outputs
          w_out_l_enable <= 1'b0;
          w_out_x_enable <= 1'b0;

          // FSM Control
          controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_X;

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
            ready_w_out_driver <= 1'b1;

            w_out_l_enable <= 1'b1;
            w_out_x_enable <= 1'b1;

            // Control Internal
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
      ready_b_out_driver <= 1'b0;

      b_out_l_enable <= 1'b0;

      // Control Internal
      index_l_b_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_b_out_fsm_int)
        STATE_STARTER_B_OUT: begin  // STEP 0
          if (data_x_in_enable_int == 1'b1) begin
            // Control Internal

            // Control Internal
            index_l_b_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= STATE_CLEAN_B_OUT_L;
          end

        end
        STATE_CLEAN_B_OUT_L: begin  // STEP 1
          // Control Outputs
          b_out_l_enable <= 1'b0;

          // FSM Control
          controller_b_out_fsm_int <= STATE_OUTPUT_B_OUT_L;

        end
        STATE_OUTPUT_B_OUT_L: begin  // STEP 2

          if (index_l_b_out_loop == size_l_in - ONE_CONTROL) begin
            // Data Outputs
            b_out <= vector_b_out_int[index_l_b_out_loop];

            // Control Outputs
            ready_b_out_driver <= 1'b1;

            b_out_l_enable <= 1'b1;

            // Control Internal
            index_l_b_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= STATE_STARTER_B_OUT;
          end else if (index_l_b_out_loop < size_l_in - ONE_CONTROL) begin
            // Data Outputs
            b_out <= vector_b_out_int[index_l_b_out_loop];

            // Control Outputs
            b_out_l_enable <= 1'b1;

            // Control Internal
            index_l_b_out_loop <= index_l_b_out_loop + ONE_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= STATE_CLEAN_B_OUT_L;
          end

        end
        default: begin
          // FSM Control
          controller_b_out_fsm_int <= STATE_STARTER_B_OUT;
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

    .data_out    (data_out_scalar_float_adder),
    .overflow_out(overflow_out_scalar_float_adder)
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

    .data_out    (data_out_scalar_float_multiplier),
    .overflow_out(overflow_out_scalar_float_multiplier)
  );

  // VECTOR SUMMATION
  accelerator_vector_summation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_summation (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_summation),
    .ready(ready_vector_summation),

    .data_in_length_enable(data_in_length_enable_vector_summation),
    .data_in_enable       (data_in_enable_vector_summation),

    .data_length_enable(data_enable_length_vector_summation),
    .data_enable       (data_enable_vector_summation),

    .data_out_enable(data_out_enable_vector_summation),

    // DATA
    .size_in  (size_in_vector_summation),
    .length_in(length_in_vector_summation),
    .data_in  (data_in_vector_summation),
    .data_out (data_out_vector_summation)
  );

  // VECTOR DIFFERENTIATION
  accelerator_vector_differentiation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_differentiation (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_differentiation),
    .ready(ready_vector_differentiation),

    .data_in_enable(data_in_enable_vector_differentiation),

    .data_out_enable(data_out_enable_vector_differentiation),

    // DATA
    .size_in  (size_in_vector_differentiation),
    .length_in(length_in_vector_differentiation),
    .data_in  (data_in_vector_differentiation),
    .data_out (data_out_vector_differentiation)
  );

endmodule
