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

// Combine read-head data and the controller state into the output vector.
module model_output_vector #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the output vector.
  input      start,
  output reg ready,

  // Transfer strobes for the P input.
  input p_in_i_enable,
  input p_in_y_enable,
  input p_in_k_enable,

  // Transfer strobes for the P output.
  output reg p_out_i_enable,
  output reg p_out_y_enable,
  output reg p_out_k_enable,

  // Transfer strobes for the R input.
  input r_in_i_enable,
  input r_in_k_enable,

  // Transfer strobes for the R output.
  output reg r_out_i_enable,
  output reg r_out_k_enable,

  // Transfer strobes for the Q input.
  input q_in_y_enable,
  input q_in_l_enable,

  // Transfer strobes for the Q output.
  output reg q_out_y_enable,
  output reg q_out_l_enable,

  // Transfer strobes for the H input.
  input h_in_enable,

  // Transfer strobes for the H output.
  output reg h_out_enable,

  // Transfer strobes for the Y output.
  output reg y_out_enable,

  // DATA
  // Dimension limits for the output vector.
  input [CONTROL_SIZE-1:0] size_y_in,
  input [CONTROL_SIZE-1:0] size_l_in,
  input [CONTROL_SIZE-1:0] size_w_in,
  input [CONTROL_SIZE-1:0] size_r_in,

  // Input data for the P channel.
  input [DATA_SIZE-1:0] p_in,
  input [DATA_SIZE-1:0] r_in,

  // Input data for the Q channel.
  input [DATA_SIZE-1:0] q_in,
  input [DATA_SIZE-1:0] h_in,

  // Output data for the Y channel.
  output reg [DATA_SIZE-1:0] y_out
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_ntm_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // P_IN [R,Y,W], R_IN [Y,L]
  // Q_IN [Y,L],   H_IN [L]

  // Outputs:
  // Y_OUT [Y]

  // States:
  // INPUT_R_STATE, CLEAN_IN_R_STATE
  // INPUT_Y_STATE, CLEAN_IN_Y_STATE
  // INPUT_L_STATE, CLEAN_IN_L_STATE
  // INPUT_W_STATE, CLEAN_IN_W_STATE

  // OUTPUT_Y_STATE, CLEAN_OUT_Y_STATE

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STATE_STARTER_P_IN,
    STATE_INPUT_P_IN_I,
    STATE_INPUT_P_IN_Y,
    STATE_INPUT_P_IN_K,
    STATE_CLEAN_P_IN_I,
    STATE_CLEAN_P_IN_Y,
    STATE_CLEAN_P_IN_K
  } controller_p_in_fsm_t;

  // Legal phases of the controller r in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_R_IN,
    STATE_INPUT_R_IN_I,
    STATE_INPUT_R_IN_K,
    STATE_CLEAN_R_IN_I,
    STATE_CLEAN_R_IN_K
  } controller_r_in_fsm_t;

  // Legal phases of the controller q in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_Q_IN,
    STATE_INPUT_Q_IN_Y,
    STATE_INPUT_Q_IN_L,
    STATE_CLEAN_Q_IN_Y,
    STATE_CLEAN_Q_IN_L
  } controller_q_in_fsm_t;

  // Legal phases of the controller h in sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_H_IN,
    STATE_INPUT_H_IN_L,
    STATE_CLEAN_H_IN_L
  } controller_h_in_fsm_t;

  // Legal phases of the controller y output sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_Y_OUT,
    STATE_CLEAN_Y_OUT_Y,
    STATE_OUTPUT_Y_OUT_Y
  } controller_y_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_p_in_fsm_t controller_p_in_fsm_int = STATE_STARTER_P_IN;
  controller_r_in_fsm_t controller_r_in_fsm_int = STATE_STARTER_R_IN;
  controller_q_in_fsm_t controller_q_in_fsm_int = STATE_STARTER_Q_IN;
  controller_h_in_fsm_t controller_h_in_fsm_int = STATE_STARTER_H_IN;

  // Current phase of the controller y output.
  controller_y_out_fsm_t controller_y_out_fsm_int = STATE_STARTER_Y_OUT;

  // Buffer
  // Buffer the tensor P input for the current operation.
  tensor_buffer_t tensor_p_in_int;
  matrix_buffer_t matrix_r_in_int;
  matrix_buffer_t matrix_q_in_int;
  vector_buffer_t vector_h_in_int;

  // Buffer the vector Y output for the current operation.
  vector_buffer_t vector_y_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_i_p_in_loop;
  reg [CONTROL_SIZE-1:0] index_y_p_in_loop;
  reg [CONTROL_SIZE-1:0] index_k_p_in_loop;

  // Position counters for i r input loop.
  reg [CONTROL_SIZE-1:0] index_i_r_in_loop;
  reg [CONTROL_SIZE-1:0] index_k_r_in_loop;

  // Position counters for y q input loop.
  reg [CONTROL_SIZE-1:0] index_y_q_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_q_in_loop;

  // Position counters for l h input loop.
  reg [CONTROL_SIZE-1:0] index_l_h_in_loop;

  // Position counters for y y output loop.
  reg [CONTROL_SIZE-1:0] index_y_y_out_loop;

  // Enable transfers on the data p in path.
  reg data_p_in_enable_int;
  reg data_r_in_enable_int;
  reg data_q_in_enable_int;
  reg data_h_in_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // y(t;y) = P(i;y;k)·r(t;i;k) + Q(y;l)·h(t;l)

  // CONTROL
  // Sequence the in state machine.
  always @(posedge clk or negedge rst) begin : p_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      p_out_i_enable <= 1'b0;
      p_out_y_enable <= 1'b0;
      p_out_k_enable <= 1'b0;

      // Control Internal
      index_i_p_in_loop <= ZERO_CONTROL;
      index_y_p_in_loop <= ZERO_CONTROL;
      index_k_p_in_loop <= ZERO_CONTROL;

      data_p_in_enable_int <= 1'b0;

    end else begin

      case (controller_p_in_fsm_int)
        STATE_STARTER_P_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            p_out_i_enable <= 1'b1;
            p_out_y_enable <= 1'b1;
            p_out_k_enable <= 1'b1;

            // Control Internal
            index_i_p_in_loop <= ZERO_CONTROL;
            index_y_p_in_loop <= ZERO_CONTROL;
            index_k_p_in_loop <= ZERO_CONTROL;

            data_p_in_enable_int <= 1'b0;

            // FSM Control
            controller_p_in_fsm_int <= STATE_INPUT_P_IN_I;
          end else begin
            // Control Outputs
            p_out_i_enable <= 1'b0;
            p_out_y_enable <= 1'b0;
            p_out_k_enable <= 1'b0;
          end

        end
        STATE_INPUT_P_IN_I, STATE_INPUT_P_IN_Y, STATE_INPUT_P_IN_K: begin

          if ((p_in_i_enable == 1'b1 || controller_p_in_fsm_int == STATE_INPUT_P_IN_Y ||
               controller_p_in_fsm_int == STATE_INPUT_P_IN_K) &&
              (p_in_y_enable == 1'b1 || controller_p_in_fsm_int == STATE_INPUT_P_IN_K) && (p_in_k_enable == 1'b1)) begin
            // Data Inputs
            tensor_p_in_int[tensor_index(index_i_p_in_loop, index_y_p_in_loop, index_k_p_in_loop)] <= p_in;

            // FSM Control
            if ((index_y_p_in_loop == size_y_in - ONE_CONTROL) && (index_k_p_in_loop == size_w_in - ONE_CONTROL)) begin
              controller_p_in_fsm_int <= STATE_CLEAN_P_IN_I;
            end else if (index_k_p_in_loop == size_w_in - ONE_CONTROL) begin
              controller_p_in_fsm_int <= STATE_CLEAN_P_IN_Y;
            end else begin
              controller_p_in_fsm_int <= STATE_CLEAN_P_IN_K;
            end
          end

          // Control Outputs
          p_out_i_enable <= 1'b0;
          p_out_y_enable <= 1'b0;
          p_out_k_enable <= 1'b0;

        end
        STATE_CLEAN_P_IN_I: begin  // STEP 3

          if ((index_i_p_in_loop == size_r_in - ONE_CONTROL) && (index_y_p_in_loop == size_y_in - ONE_CONTROL) &&
              (index_k_p_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            p_out_i_enable <= 1'b1;
            p_out_y_enable <= 1'b1;
            p_out_k_enable <= 1'b1;

            // Control Internal
            index_i_p_in_loop <= ZERO_CONTROL;
            index_y_p_in_loop <= ZERO_CONTROL;
            index_k_p_in_loop <= ZERO_CONTROL;

            data_p_in_enable_int <= 1'b1;

            // FSM Control
            controller_p_in_fsm_int <= STATE_STARTER_P_IN;
          end else if ((index_i_p_in_loop < size_r_in - ONE_CONTROL) && (index_y_p_in_loop == size_y_in - ONE_CONTROL)
                       && (index_k_p_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            p_out_i_enable <= 1'b1;
            p_out_y_enable <= 1'b1;
            p_out_k_enable <= 1'b1;

            // Control Internal
            index_i_p_in_loop <= index_i_p_in_loop + ONE_CONTROL;
            index_y_p_in_loop <= ZERO_CONTROL;
            index_k_p_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_p_in_fsm_int <= STATE_INPUT_P_IN_I;
          end

        end
        STATE_CLEAN_P_IN_Y: begin  // STEP 3

          if ((index_y_p_in_loop < size_y_in - ONE_CONTROL) && (index_k_p_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            p_out_y_enable <= 1'b1;
            p_out_k_enable <= 1'b1;

            // Control Internal
            index_y_p_in_loop <= index_y_p_in_loop + ONE_CONTROL;
            index_k_p_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_p_in_fsm_int <= STATE_INPUT_P_IN_Y;
          end

        end
        STATE_CLEAN_P_IN_K: begin  // STEP 4

          if (index_k_p_in_loop < size_w_in - ONE_CONTROL) begin
            // Control Outputs
            p_out_k_enable <= 1'b1;

            // Control Internal
            index_k_p_in_loop <= index_k_p_in_loop + ONE_CONTROL;

            // FSM Control
            controller_p_in_fsm_int <= STATE_INPUT_P_IN_K;
          end

        end
        default: begin
          // FSM Control
          controller_p_in_fsm_int <= STATE_STARTER_P_IN;
        end
      endcase
    end
  end

  // Sequence the r input state machine.
  always @(posedge clk or negedge rst) begin : p_r_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      r_out_i_enable <= 1'b0;
      r_out_k_enable <= 1'b0;

      // Control Internal
      index_i_r_in_loop <= ZERO_CONTROL;
      index_k_r_in_loop <= ZERO_CONTROL;

      data_r_in_enable_int <= 1'b0;

    end else begin

      case (controller_r_in_fsm_int)
        STATE_STARTER_R_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            r_out_i_enable <= 1'b1;
            r_out_k_enable <= 1'b1;

            // Control Internal
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= 1'b0;

            // FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_I;
          end else begin
            // Control Outputs
            r_out_i_enable <= 1'b0;
            r_out_k_enable <= 1'b0;
          end

        end
        STATE_INPUT_R_IN_I: begin  // STEP 1

          if ((r_in_i_enable == 1'b1) && (r_in_k_enable == 1'b1)) begin
            // Data Inputs
            matrix_r_in_int[matrix_index(index_i_r_in_loop, index_k_r_in_loop)] <= r_in;

            // FSM Control
            controller_r_in_fsm_int <= STATE_CLEAN_R_IN_K;
          end

          // Control Outputs
          r_out_i_enable <= 1'b0;
          r_out_k_enable <= 1'b0;

        end
        STATE_INPUT_R_IN_K: begin  // STEP 2

          if (r_in_k_enable == 1'b1) begin
            // Data Inputs
            matrix_r_in_int[matrix_index(index_i_r_in_loop, index_k_r_in_loop)] <= r_in;

            // FSM Control
            if (index_k_r_in_loop == size_w_in - ONE_CONTROL) begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_I;
            end else begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_K;
            end
          end

          // Control Outputs
          r_out_k_enable <= 1'b0;

        end
        STATE_CLEAN_R_IN_I: begin  // STEP 3

          if ((index_i_r_in_loop == size_r_in - ONE_CONTROL) && (index_k_r_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            r_out_i_enable <= 1'b1;
            r_out_k_enable <= 1'b1;

            // Control Internal
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= 1'b1;

            // FSM Control
            controller_r_in_fsm_int <= STATE_STARTER_R_IN;
          end else
            if ((index_i_r_in_loop < size_r_in - ONE_CONTROL) && (index_k_r_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            r_out_i_enable <= 1'b1;
            r_out_k_enable <= 1'b1;

            // Control Internal
            index_i_r_in_loop <= index_i_r_in_loop + ONE_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_I;
          end

        end
        STATE_CLEAN_R_IN_K: begin  // STEP 4

          if (index_k_r_in_loop < size_w_in - ONE_CONTROL) begin
            // Control Outputs
            r_out_k_enable <= 1'b1;

            // Control Internal
            index_k_r_in_loop <= index_k_r_in_loop + ONE_CONTROL;

            // FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_K;
          end

        end
        default: begin
          // FSM Control
          controller_r_in_fsm_int <= STATE_STARTER_R_IN;
        end
      endcase
    end
  end

  // Sequence the q input state machine.
  always @(posedge clk or negedge rst) begin : p_q_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      q_out_y_enable <= 1'b0;
      q_out_l_enable <= 1'b0;

      // Control Internal
      index_y_q_in_loop <= ZERO_CONTROL;
      index_l_q_in_loop <= ZERO_CONTROL;

      data_q_in_enable_int <= 1'b0;

    end else begin

      case (controller_q_in_fsm_int)
        STATE_STARTER_Q_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            q_out_y_enable <= 1'b1;
            q_out_l_enable <= 1'b1;

            // Control Internal
            index_y_q_in_loop <= ZERO_CONTROL;
            index_l_q_in_loop <= ZERO_CONTROL;

            data_q_in_enable_int <= 1'b0;

            // FSM Control
            controller_q_in_fsm_int <= STATE_INPUT_Q_IN_Y;
          end else begin
            // Control Outputs
            q_out_y_enable <= 1'b0;
            q_out_l_enable <= 1'b0;
          end

        end
        STATE_INPUT_Q_IN_Y: begin  // STEP 1

          if ((q_in_y_enable == 1'b1) && (q_in_l_enable == 1'b1)) begin
            // Data Inputs
            matrix_q_in_int[matrix_index(index_y_q_in_loop, index_l_q_in_loop)] <= q_in;

            // FSM Control
            controller_q_in_fsm_int <= STATE_CLEAN_Q_IN_L;
          end

          // Control Outputs
          q_out_y_enable <= 1'b0;
          q_out_l_enable <= 1'b0;

        end
        STATE_INPUT_Q_IN_L: begin  // STEP 2

          if (q_in_l_enable == 1'b1) begin
            // Data Inputs
            matrix_q_in_int[matrix_index(index_y_q_in_loop, index_l_q_in_loop)] <= q_in;

            // FSM Control
            if (index_l_q_in_loop == size_l_in - ONE_CONTROL) begin
              controller_q_in_fsm_int <= STATE_CLEAN_Q_IN_Y;
            end else begin
              controller_q_in_fsm_int <= STATE_CLEAN_Q_IN_L;
            end
          end

          // Control Outputs
          q_out_l_enable <= 1'b0;

        end
        STATE_CLEAN_Q_IN_Y: begin  // STEP 3

          if ((index_y_q_in_loop == size_y_in - ONE_CONTROL) && (index_l_q_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            q_out_y_enable <= 1'b1;
            q_out_l_enable <= 1'b1;

            // Control Internal
            index_y_q_in_loop <= ZERO_CONTROL;
            index_l_q_in_loop <= ZERO_CONTROL;

            data_q_in_enable_int <= 1'b1;

            // FSM Control
            controller_q_in_fsm_int <= STATE_STARTER_Q_IN;
          end else
            if ((index_y_q_in_loop < size_y_in - ONE_CONTROL) && (index_l_q_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            q_out_y_enable <= 1'b1;
            q_out_l_enable <= 1'b1;

            // Control Internal
            index_y_q_in_loop <= index_y_q_in_loop + ONE_CONTROL;
            index_l_q_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_q_in_fsm_int <= STATE_INPUT_Q_IN_Y;
          end

        end
        STATE_CLEAN_Q_IN_L: begin  // STEP 4

          if (index_l_q_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            q_out_l_enable <= 1'b1;

            // Control Internal
            index_l_q_in_loop <= index_l_q_in_loop + ONE_CONTROL;

            // FSM Control
            controller_q_in_fsm_int <= STATE_INPUT_Q_IN_L;
          end

        end
        default: begin
          // FSM Control
          controller_q_in_fsm_int <= STATE_STARTER_Q_IN;
        end
      endcase
    end
  end

  // Sequence the h input state machine.
  always @(posedge clk or negedge rst) begin : p_h_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      h_out_enable <= 1'b0;

      // Control Internal
      index_l_h_in_loop <= ZERO_CONTROL;

      data_h_in_enable_int <= 1'b0;

    end else begin

      case (controller_h_in_fsm_int)
        STATE_STARTER_H_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            h_out_enable <= 1'b1;

            // Control Internal
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= 1'b0;

            // FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_L;
          end else begin
            // Control Outputs
            h_out_enable <= 1'b0;
          end

        end
        STATE_INPUT_H_IN_L: begin  // STEP 1

          if (h_in_enable == 1'b1) begin
            // Data Inputs
            vector_h_in_int[index_l_h_in_loop] <= h_in;

            // FSM Control
            controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
          end

          // Control Outputs
          h_out_enable <= 1'b0;

        end
        STATE_CLEAN_H_IN_L: begin  // STEP 2

          if (index_l_h_in_loop == size_l_in - ONE_CONTROL) begin
            // Control Outputs
            h_out_enable <= 1'b1;

            // Control Internal
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= 1'b1;

            // FSM Control
            controller_h_in_fsm_int <= STATE_STARTER_H_IN;
          end else if (index_l_h_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            h_out_enable <= 1'b1;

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

  // Sequence the y output state machine.
  always @(posedge clk or negedge rst) begin : p_y_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      y_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      y_out_enable <= 1'b0;

      // Control Internal
      index_y_y_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_y_out_fsm_int)
        STATE_STARTER_Y_OUT: begin  // STEP 0
          y_out_enable <= 1'b0;
          if (start == 1'b1) begin
            ready <= 1'b0;
          end else if (ready == 1'b0 && data_p_in_enable_int == 1'b1 && data_r_in_enable_int == 1'b1 &&
                       data_q_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1) begin
            // Control Internal
            vector_y_out_int <= function_model_output_vector(
              size_y_in,
              size_l_in,
              size_w_in,
              size_r_in,
              tensor_p_in_int,
              matrix_r_in_int,
              matrix_q_in_int,
              vector_h_in_int
            );

            // Control Internal
            index_y_y_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_Y;
          end

        end
        STATE_CLEAN_Y_OUT_Y: begin  // STEP 1
          // Control Outputs
          y_out_enable <= 1'b0;

          // FSM Control
          controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_Y;

        end
        STATE_OUTPUT_Y_OUT_Y: begin  // STEP 2

          if (index_y_y_out_loop == size_y_in - ONE_CONTROL) begin
            // Data Outputs
            y_out <= vector_y_out_int[index_y_y_out_loop];

            // Control Outputs
            ready <= 1'b1;

            y_out_enable <= 1'b1;

            // Control Internal
            index_y_y_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;
          end else if (index_y_y_out_loop < size_y_in - ONE_CONTROL) begin
            // Data Outputs
            y_out <= vector_y_out_int[index_y_y_out_loop];

            // Control Outputs
            y_out_enable <= 1'b1;

            // Control Internal
            index_y_y_out_loop <= index_y_y_out_loop + ONE_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_Y;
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
