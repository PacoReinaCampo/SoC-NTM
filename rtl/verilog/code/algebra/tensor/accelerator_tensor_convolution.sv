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

// Control the tensor convolution operation through the START and READY handshake.
module accelerator_tensor_convolution #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the tensor convolution.
  input      start,
  output reg ready,

  // Transfer strobes for the operand A input.
  input data_a_in_i_enable,
  input data_a_in_j_enable,
  input data_a_in_k_enable,
  input data_b_in_i_enable,
  input data_b_in_j_enable,
  input data_b_in_k_enable,

  // Enable transfers on the data i path.
  output reg data_i_enable,
  output reg data_j_enable,
  output reg data_k_enable,

  // Transfer strobes for the data output.
  output reg data_out_i_enable,
  output reg data_out_j_enable,
  output reg data_out_k_enable,

  // DATA
  // Dimension limits for the tensor convolution.
  input [CONTROL_SIZE-1:0] size_a_i_in,
  input [CONTROL_SIZE-1:0] size_a_j_in,
  input [CONTROL_SIZE-1:0] size_a_k_in,
  input [CONTROL_SIZE-1:0] size_b_i_in,
  input [CONTROL_SIZE-1:0] size_b_j_in,
  input [CONTROL_SIZE-1:0] size_b_k_in,

  // Input operands for the tensor convolution.
  input      [DATA_SIZE-1:0] data_a_in,
  input      [DATA_SIZE-1:0] data_b_in,
  output reg [DATA_SIZE-1:0] data_out
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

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
    STATE_SCALAR_MULTIPLIER_I,
    STATE_SCALAR_MULTIPLIER_J,
    STATE_SCALAR_MULTIPLIER_K,
    STATE_SCALAR_ADDER_I,
    STATE_SCALAR_ADDER_J,
    STATE_SCALAR_ADDER_K
  } convolution_ctrl_fsm_t;

  // Buffer

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  convolution_ctrl_fsm_t convolution_ctrl_fsm_int = STATE_STARTER;

  // Buffer
  // Working values for tensor a internal.
  tensor_buffer_t tensor_a_int;
  tensor_buffer_t tensor_b_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_i_loop;
  reg [CONTROL_SIZE-1:0] index_j_loop;
  reg [CONTROL_SIZE-1:0] index_k_loop;
  reg [CONTROL_SIZE-1:0] index_m_loop;
  reg [CONTROL_SIZE-1:0] index_n_loop;
  reg [CONTROL_SIZE-1:0] index_p_loop;

  // Input operands for the i convolution internal.
  reg data_a_in_i_convolution_int;
  reg data_a_in_j_convolution_int;
  reg data_a_in_k_convolution_int;
  reg data_b_in_i_convolution_int;
  reg data_b_in_j_convolution_int;
  reg data_b_in_k_convolution_int;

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
  reg [DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  reg [DATA_SIZE-1:0] data_b_in_scalar_float_adder;

  // Result and status from the scalar float adder.
  wire [DATA_SIZE-1:0] data_out_scalar_float_adder;
  wire                 overflow_out_scalar_float_adder;

  // SCALAR MULTIPLIER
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

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = DATA_A_IN · DATA_B_IN

  // CONTROL
  // Advance the control state for the tensor convolution.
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
      start_scalar_float_adder      <= 1'b0;
      start_scalar_float_multiplier <= 1'b0;

      operation_scalar_float_adder <= 1'b0;

      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;
      index_k_loop <= ZERO_CONTROL;
      index_m_loop <= ZERO_CONTROL;
      index_n_loop <= ZERO_CONTROL;
      index_p_loop <= ZERO_CONTROL;

      data_a_in_i_convolution_int <= 1'b0;
      data_a_in_j_convolution_int <= 1'b0;
      data_a_in_k_convolution_int <= 1'b0;
      data_b_in_i_convolution_int <= 1'b0;
      data_b_in_j_convolution_int <= 1'b0;
      data_b_in_k_convolution_int <= 1'b0;

      // Data Internal
      data_a_in_scalar_float_adder <= ZERO_DATA;
      data_b_in_scalar_float_adder <= ZERO_DATA;

      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;

    end else begin
      case (convolution_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;
          data_out_k_enable <= 1'b0;

          if (start == 1'b1) begin
            if ((size_a_i_in == size_b_i_in) && (size_a_k_in == size_b_j_in)) begin
              // Control Outputs
              data_i_enable <= 1'b1;
              data_j_enable <= 1'b1;
              data_k_enable <= 1'b1;

              // Control Internal
              index_i_loop <= ZERO_CONTROL;
              index_j_loop <= ZERO_CONTROL;
              index_k_loop <= ZERO_CONTROL;
              index_m_loop <= ZERO_CONTROL;
              index_n_loop <= ZERO_CONTROL;
              index_p_loop <= ZERO_CONTROL;

              // FSM Control
              convolution_ctrl_fsm_int <= STATE_INPUT_I;
            end else begin
              // Control Outputs
              ready <= 1'b1;
            end
          end else begin
            // Control Outputs
            ready <= 1'b0;

            data_i_enable <= 1'b0;
            data_j_enable <= 1'b0;
            data_k_enable <= 1'b0;
          end

        end
        STATE_INPUT_I: begin  // STEP 1

          if ((data_a_in_i_enable == 1'b1) && (data_a_in_j_enable == 1'b1) && (data_a_in_k_enable == 1'b1)) begin
            // Data Inputs
            tensor_a_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= data_a_in;

            // Control Internal
            data_a_in_i_convolution_int <= 1'b1;
            data_a_in_j_convolution_int <= 1'b1;
            data_a_in_k_convolution_int <= 1'b1;
          end

          if ((data_b_in_i_enable == 1'b1) && (data_b_in_j_enable == 1'b1) && (data_b_in_k_enable == 1'b1)) begin
            // Data Inputs
            tensor_b_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= data_b_in;

            // Control Internal
            data_b_in_i_convolution_int <= 1'b1;
            data_b_in_j_convolution_int <= 1'b1;
            data_b_in_k_convolution_int <= 1'b1;
          end

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;
          data_k_enable <= 1'b0;

          if (data_a_in_i_convolution_int == 1'b1 && data_a_in_j_convolution_int == 1'b1 &&
              data_a_in_k_convolution_int == 1'b1 && data_b_in_i_convolution_int == 1'b1 &&
              data_b_in_j_convolution_int == 1'b1 && data_b_in_k_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_i_convolution_int <= 1'b0;
            data_a_in_j_convolution_int <= 1'b0;
            data_a_in_k_convolution_int <= 1'b0;
            data_b_in_i_convolution_int <= 1'b0;
            data_b_in_j_convolution_int <= 1'b0;
            data_b_in_k_convolution_int <= 1'b0;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_ENDER_K;
          end

        end
        STATE_INPUT_J: begin  // STEP 2

          if ((data_a_in_j_enable == 1'b1) && (data_a_in_k_enable == 1'b1)) begin
            // Data Inputs
            tensor_a_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= data_a_in;

            // Control Internal
            data_a_in_j_convolution_int <= 1'b1;
            data_a_in_k_convolution_int <= 1'b1;
          end

          if ((data_b_in_j_enable == 1'b1) && (data_b_in_k_enable == 1'b1)) begin
            // Data Inputs
            tensor_b_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= data_b_in;

            // Control Internal
            data_b_in_j_convolution_int <= 1'b1;
            data_b_in_k_convolution_int <= 1'b1;
          end

          // Control Outputs
          data_j_enable <= 1'b0;
          data_k_enable <= 1'b0;

          if (data_a_in_j_convolution_int == 1'b1 && data_a_in_k_convolution_int == 1'b1 &&
              data_b_in_j_convolution_int == 1'b1 && data_b_in_k_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_j_convolution_int <= 1'b0;
            data_a_in_k_convolution_int <= 1'b0;
            data_b_in_j_convolution_int <= 1'b0;
            data_b_in_k_convolution_int <= 1'b0;

            // FSM Control
            if (index_k_loop == size_b_k_in - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= STATE_ENDER_J;
            end else begin
              convolution_ctrl_fsm_int <= STATE_ENDER_K;
            end
          end

        end
        STATE_INPUT_K: begin  // STEP 3

          if (data_a_in_k_enable == 1'b1) begin
            // Data Inputs
            tensor_a_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= data_a_in;

            // Control Internal
            data_a_in_k_convolution_int <= 1'b1;
          end

          if (data_b_in_k_enable == 1'b1) begin
            // Data Inputs
            tensor_b_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= data_b_in;

            // Control Internal
            data_b_in_k_convolution_int <= 1'b1;
          end

          // Control Outputs
          data_k_enable <= 1'b0;

          if (data_a_in_k_convolution_int == 1'b1 && data_b_in_k_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_k_convolution_int <= 1'b0;
            data_b_in_k_convolution_int <= 1'b0;

            // FSM Control
            if (index_j_loop == size_a_j_in - ONE_CONTROL && index_k_loop == size_b_k_in - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= STATE_ENDER_I;
            end else if (index_k_loop == size_b_k_in - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= STATE_ENDER_J;
            end else begin
              convolution_ctrl_fsm_int <= STATE_ENDER_K;
            end
          end

        end
        STATE_ENDER_I: begin  // STEP 4

          if ((index_i_loop == size_a_i_in - ONE_CONTROL) && (index_j_loop == size_a_j_in - ONE_CONTROL) &&
              (index_k_loop == size_b_k_in - ONE_CONTROL)) begin
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN_I;
          end else if ((index_i_loop < size_a_i_in - ONE_CONTROL) && (index_j_loop == size_a_j_in - ONE_CONTROL) &&
                       (index_k_loop == size_b_k_in - ONE_CONTROL)) begin
            data_i_enable <= 1'b1;
            data_j_enable <= 1'b1;
            data_k_enable <= 1'b1;

            // Control Internal
            index_i_loop <= index_i_loop + ONE_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT_I;
          end

        end
        STATE_ENDER_J: begin  // STEP 5

          if ((index_j_loop < size_a_j_in - ONE_CONTROL) && (index_k_loop == size_b_k_in - ONE_CONTROL)) begin
            data_j_enable <= 1'b1;
            data_k_enable <= 1'b1;

            // Control Internal
            index_j_loop <= index_j_loop + ONE_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT_J;
          end

        end
        STATE_ENDER_K: begin  // STEP 6

          if (index_k_loop < size_b_k_in - ONE_CONTROL) begin
            data_k_enable <= 1'b1;

            // Control Internal
            index_k_loop <= index_k_loop + ONE_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT_K;
          end

        end
        STATE_CLEAN_I: begin  // STEP 7

          // Data Inputs
          data_a_in_scalar_float_multiplier <= tensor_a_int[tensor_index(index_m_loop, index_n_loop, index_p_loop)];
          data_b_in_scalar_float_multiplier <= tensor_b_int[tensor_index(
            index_i_loop-index_m_loop, index_j_loop-index_n_loop, index_k_loop-index_p_loop
          )];

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;
          data_k_enable <= 1'b0;

          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;
          data_out_k_enable <= 1'b0;

          // Control Internal
          start_scalar_float_multiplier <= 1'b1;

          // FSM Control
          if ((index_j_loop == size_a_j_in - ONE_CONTROL) && (index_k_loop == size_b_k_in - ONE_CONTROL)) begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_I;
          end else if (index_k_loop == size_b_k_in - ONE_CONTROL) begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_J;
          end else begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_K;
          end

        end
        STATE_CLEAN_J: begin  // STEP 8

          // Data Inputs
          data_a_in_scalar_float_multiplier <= tensor_a_int[tensor_index(index_m_loop, index_n_loop, index_p_loop)];
          data_b_in_scalar_float_multiplier <= tensor_b_int[tensor_index(
            index_i_loop-index_m_loop, index_j_loop-index_n_loop, index_k_loop-index_p_loop
          )];

          // Control Outputs
          data_j_enable <= 1'b0;
          data_k_enable <= 1'b0;

          data_out_j_enable <= 1'b0;
          data_out_k_enable <= 1'b0;

          // Control Internal
          start_scalar_float_multiplier <= 1'b1;

          // FSM Control
          if ((index_j_loop == size_a_j_in - ONE_CONTROL) && (index_k_loop == size_b_k_in - ONE_CONTROL)) begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_I;
          end else if (index_k_loop == size_b_k_in - ONE_CONTROL) begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_J;
          end else begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_K;
          end

        end
        STATE_CLEAN_K: begin  // STEP 9

          // Data Inputs
          data_a_in_scalar_float_multiplier <= tensor_a_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];
          data_b_in_scalar_float_multiplier <= tensor_b_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];

          // Control Outputs
          data_k_enable <= 1'b0;

          data_out_k_enable <= 1'b0;

          // Control Internal
          start_scalar_float_multiplier <= 1'b1;

          // FSM Control
          if ((index_j_loop == size_a_j_in - ONE_CONTROL) && (index_k_loop == size_b_k_in - ONE_CONTROL)) begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_I;
          end else if (index_k_loop == size_b_k_in - ONE_CONTROL) begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_J;
          end else begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_K;
          end

        end
        STATE_SCALAR_MULTIPLIER_I: begin  // STEP 10

          if (ready_scalar_float_multiplier == 1'b1) begin
            // Control Internal
            start_scalar_float_adder <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (index_m_loop == ZERO_CONTROL) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_SCALAR_ADDER_I;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        STATE_SCALAR_MULTIPLIER_J: begin  // STEP 11

          if (ready_scalar_float_multiplier == 1'b1) begin
            // Control Internal
            start_scalar_float_adder <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (index_n_loop == ZERO_CONTROL) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_SCALAR_ADDER_J;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        STATE_SCALAR_MULTIPLIER_K: begin  // STEP 12

          if (ready_scalar_float_multiplier == 1'b1) begin
            // Control Internal
            start_scalar_float_adder <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (index_p_loop == ZERO_CONTROL) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_SCALAR_ADDER_K;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER_I: begin  // STEP 13

          if (ready_scalar_float_adder == 1'b1) begin
            if ((index_i_loop == size_a_i_in - ONE_CONTROL) && (index_j_loop == size_a_j_in - ONE_CONTROL) &&
                (index_k_loop == size_b_k_in - ONE_CONTROL)) begin
              if (index_m_loop == index_i_loop) begin
                // Data Outputs
                data_out <= data_out_scalar_float_adder;

                // Control Outputs
                data_out_i_enable <= 1'b1;
                data_out_j_enable <= 1'b1;
                data_out_k_enable <= 1'b1;

                ready <= 1'b1;

                // Control Internal
                index_i_loop <= ZERO_CONTROL;
                index_j_loop <= ZERO_CONTROL;
                index_k_loop <= ZERO_CONTROL;
                index_m_loop <= ZERO_CONTROL;

                // FSM Control
                convolution_ctrl_fsm_int <= STATE_STARTER;
              end else begin
                // Control Internal
                index_m_loop <= index_m_loop + ONE_CONTROL;

                // FSM Control
                convolution_ctrl_fsm_int <= STATE_CLEAN_I;
              end
            end else if ((index_i_loop < size_a_i_in - ONE_CONTROL) && (index_j_loop == size_a_j_in - ONE_CONTROL) &&
                         (index_k_loop == size_b_k_in - ONE_CONTROL)) begin
              if (index_m_loop == index_i_loop) begin
                // Data Outputs
                data_out <= data_out_scalar_float_adder;

                // Control Outputs
                data_out_i_enable <= 1'b1;
                data_out_j_enable <= 1'b1;
                data_out_k_enable <= 1'b1;

                // Control Internal
                index_i_loop <= index_i_loop + ONE_CONTROL;
                index_j_loop <= ZERO_CONTROL;
                index_k_loop <= ZERO_CONTROL;
                index_m_loop <= ZERO_CONTROL;
              end else begin
                // Control Internal
                index_m_loop <= index_m_loop + ONE_CONTROL;
              end

              // FSM Control
              convolution_ctrl_fsm_int <= STATE_CLEAN_I;
            end
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER_J: begin  // STEP 14

          if (ready_scalar_float_adder == 1'b1) begin
            if ((index_j_loop < size_a_j_in - ONE_CONTROL) && (index_k_loop == size_b_k_in - ONE_CONTROL)) begin
              if (index_n_loop == index_j_loop) begin
                // Data Outputs
                data_out <= data_out_scalar_float_adder;

                // Control Outputs
                data_out_j_enable <= 1'b1;
                data_out_k_enable <= 1'b1;

                // Control Internal
                index_j_loop <= index_j_loop + ONE_CONTROL;
                index_k_loop <= ZERO_CONTROL;
                index_n_loop <= ZERO_CONTROL;
              end else begin
                // Control Internal
                index_n_loop <= index_n_loop + ONE_CONTROL;
              end

              // FSM Control
              convolution_ctrl_fsm_int <= STATE_CLEAN_J;
            end
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER_K: begin  // STEP 15

          if (ready_scalar_float_adder == 1'b1) begin
            if (index_k_loop < size_b_k_in - ONE_CONTROL) begin
              if (index_p_loop == index_k_loop) begin
                // Data Outputs
                data_out <= data_out_scalar_float_adder;

                // Control Outputs
                data_out_k_enable <= 1'b1;

                // Control Internal
                index_k_loop <= index_k_loop + ONE_CONTROL;
                index_p_loop <= ZERO_CONTROL;
              end else begin
                // Control Internal
                index_p_loop <= index_p_loop + ONE_CONTROL;
              end

              // FSM Control
              convolution_ctrl_fsm_int <= STATE_CLEAN_K;
            end
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          convolution_ctrl_fsm_int <= STATE_STARTER;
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

endmodule
