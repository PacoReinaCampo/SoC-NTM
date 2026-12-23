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

// Apply the head-weighted additions to the memory matrix.
module model_writing #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the writing.
  input      start,
  output reg ready,

  // Transfer strobes for the M input.
  input m_in_j_enable,
  input m_in_k_enable,

  // Transfer strobes for the W input.
  input w_in_i_enable,
  input w_in_j_enable,

  // Transfer strobes for the A input.
  input a_in_enable,

  // Transfer strobes for the W output.
  output reg  w_out_i_enable,
  output wire w_out_j_enable,

  // Transfer strobes for the A output.
  output reg a_out_enable,

  // Transfer strobes for the M output.
  output wire m_out_j_enable,
  output wire m_out_k_enable,

  // DATA
  // Dimension limits for the writing.
  input [CONTROL_SIZE-1:0] size_r_in,
  input [CONTROL_SIZE-1:0] size_n_in,
  input [CONTROL_SIZE-1:0] size_w_in,

  // Input data for the W channel.
  input [DATA_SIZE-1:0] w_in,
  input [DATA_SIZE-1:0] m_in,
  input [DATA_SIZE-1:0] a_in,

  // Output data for the M channel.
  output reg [DATA_SIZE-1:0] m_out
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_ntm_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // M_IN [N,W]
  // W_IN [N]
  // A_IN [W]

  // Outputs:
  // M_OUT [N,W]

  // States:
  // INPUT_N_STATE, CLEAN_IN_N_STATE
  // INPUT_W_STATE, CLEAN_IN_W_STATE

  // OUTPUT_N_STATE, CLEAN_OUT_N_STATE
  // OUTPUT_W_STATE, CLEAN_OUT_W_STATE

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STATE_STARTER_W_IN,
    STATE_INPUT_W_IN_I,
    STATE_INPUT_W_IN_J,
    STATE_CLEAN_W_IN_I,
    STATE_CLEAN_W_IN_J
  } controller_w_in_fsm_t;

  // Legal phases of the controller m in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_M_IN,
    STATE_INPUT_M_IN_J,
    STATE_INPUT_M_IN_K,
    STATE_CLEAN_M_IN_J,
    STATE_CLEAN_M_IN_K
  } controller_m_in_fsm_t;

  // Legal phases of the controller a in sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_A_IN,
    STATE_INPUT_A_IN,
    STATE_CLEAN_A_IN
  } controller_a_in_fsm_t;

  // Legal phases of the controller m output sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_M_OUT,
    STATE_CLEAN_M_OUT_J,
    STATE_CLEAN_M_OUT_K,
    STATE_OUTPUT_M_OUT_J,
    STATE_OUTPUT_M_OUT_K
  } controller_m_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_w_in_fsm_t controller_w_in_fsm_int = STATE_STARTER_W_IN;
  controller_m_in_fsm_t controller_m_in_fsm_int = STATE_STARTER_M_IN;
  controller_a_in_fsm_t controller_a_in_fsm_int = STATE_STARTER_A_IN;

  // Current phase of the controller m output.
  controller_m_out_fsm_t controller_m_out_fsm_int = STATE_STARTER_M_OUT;

  // Buffer
  // Buffer the matrix W input for the current operation.
  matrix_buffer_t matrix_w_in_int;
  matrix_buffer_t matrix_m_in_int;
  vector_buffer_t vector_a_in_int;

  // Buffer the matrix M output for the current operation.
  matrix_buffer_t matrix_m_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_i_w_in_loop;
  reg [CONTROL_SIZE-1:0] index_j_w_in_loop;

  // Position counters for j m input loop.
  reg [CONTROL_SIZE-1:0] index_j_m_in_loop;
  reg [CONTROL_SIZE-1:0] index_k_m_in_loop;

  // Position counters for k a input loop.
  reg [CONTROL_SIZE-1:0] index_k_a_in_loop;

  // Position counters for j m output loop.
  reg [CONTROL_SIZE-1:0] index_j_m_out_loop;
  reg [CONTROL_SIZE-1:0] index_k_m_out_loop;

  // Enable transfers on the data w in path.
  reg data_w_in_enable_int;
  reg data_m_in_enable_int;
  reg data_a_in_enable_int;

  // Input requests and output strobes share the same port.
  reg m_out_j_enable_m_in_driver;
  reg m_out_j_enable_m_out_driver;
  assign m_out_j_enable = m_out_j_enable_m_in_driver || m_out_j_enable_m_out_driver;
  // Transfer strobes for the M output.
  reg m_out_k_enable_m_in_driver;
  reg m_out_k_enable_m_out_driver;
  assign m_out_k_enable = m_out_k_enable_m_in_driver || m_out_k_enable_m_out_driver;
  // Transfer strobes for the W output along dimension J.
  reg w_out_j_enable_w_in_driver;
  assign w_out_j_enable = w_out_j_enable_w_in_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // M(t;j;k) = M(t;j;k) + w(t;i;j)·a(t;k)

  // CONTROL
  // Sequence the w input state machine.
  always @(posedge clk or negedge rst) begin : p_w_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      w_out_i_enable             <= 1'b0;
      w_out_j_enable_w_in_driver <= 1'b0;

      // Control Internal
      index_i_w_in_loop <= ZERO_CONTROL;
      index_j_w_in_loop <= ZERO_CONTROL;

      data_w_in_enable_int <= 1'b0;

    end else begin

      case (controller_w_in_fsm_int)
        STATE_STARTER_W_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            w_out_i_enable             <= 1'b1;
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_i_w_in_loop <= ZERO_CONTROL;
            index_j_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= 1'b0;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_I;
          end else begin
            // Control Outputs
            w_out_i_enable             <= 1'b0;
            w_out_j_enable_w_in_driver <= 1'b0;
          end

        end
        STATE_INPUT_W_IN_I: begin  // STEP 1

          if ((w_in_i_enable == 1'b1) && (w_in_j_enable == 1'b1)) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_i_w_in_loop, index_j_w_in_loop)] <= w_in;

            // FSM Control
            controller_w_in_fsm_int <= STATE_CLEAN_W_IN_J;
          end

          // Control Outputs
          w_out_i_enable             <= 1'b0;
          w_out_j_enable_w_in_driver <= 1'b0;

        end
        STATE_INPUT_W_IN_J: begin  // STEP 2

          if (w_in_j_enable == 1'b1) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_i_w_in_loop, index_j_w_in_loop)] <= w_in;

            // FSM Control
            if (index_j_w_in_loop == size_n_in - ONE_CONTROL) begin
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_I;
            end else begin
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_J;
            end
          end

          // Control Outputs
          w_out_j_enable_w_in_driver <= 1'b0;

        end
        STATE_CLEAN_W_IN_I: begin  // STEP 3

          if ((index_i_w_in_loop == size_r_in - ONE_CONTROL) && (index_j_w_in_loop == size_n_in - ONE_CONTROL)) begin
            // Control Outputs
            w_out_i_enable             <= 1'b1;
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_i_w_in_loop <= ZERO_CONTROL;
            index_j_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= 1'b1;

            // FSM Control
            controller_w_in_fsm_int <= STATE_STARTER_W_IN;
          end else
            if ((index_i_w_in_loop < size_r_in - ONE_CONTROL) && (index_j_w_in_loop == size_n_in - ONE_CONTROL)) begin
            // Control Outputs
            w_out_i_enable             <= 1'b1;
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_i_w_in_loop <= index_i_w_in_loop + ONE_CONTROL;
            index_j_w_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_I;
          end

        end
        STATE_CLEAN_W_IN_J: begin  // STEP 4

          if (index_j_w_in_loop < size_n_in - ONE_CONTROL) begin
            // Control Outputs
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_j_w_in_loop <= index_j_w_in_loop + ONE_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_J;
          end

        end
        default: begin
          // FSM Control
          controller_w_in_fsm_int <= STATE_STARTER_W_IN;
        end
      endcase
    end
  end

  // Sequence the m input state machine.
  always @(posedge clk or negedge rst) begin : p_m_in_fsm
    if (rst == 1'b0) begin
      m_out_j_enable_m_in_driver <= 1'b0;
      m_out_k_enable_m_in_driver <= 1'b0;

      // Control Internal
      index_j_m_in_loop <= ZERO_CONTROL;
      index_k_m_in_loop <= ZERO_CONTROL;

      data_m_in_enable_int <= 1'b0;

    end else begin

      case (controller_m_in_fsm_int)
        STATE_STARTER_M_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            m_out_j_enable_m_in_driver <= 1'b1;
            m_out_k_enable_m_in_driver <= 1'b1;

            // Control Internal
            index_j_m_in_loop <= ZERO_CONTROL;
            index_k_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= 1'b0;

            // FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_J;
          end else begin
            // Control Outputs
            m_out_j_enable_m_in_driver <= 1'b0;
            m_out_k_enable_m_in_driver <= 1'b0;
          end

        end
        STATE_INPUT_M_IN_J: begin  // STEP 1

          if ((m_in_j_enable == 1'b1) && (m_in_k_enable == 1'b1)) begin
            // Data Inputs
            matrix_m_in_int[matrix_index(index_j_m_in_loop, index_k_m_in_loop)] <= m_in;

            // FSM Control
            controller_m_in_fsm_int <= STATE_CLEAN_M_IN_K;
          end

          // Control Outputs
          m_out_j_enable_m_in_driver <= 1'b0;
          m_out_k_enable_m_in_driver <= 1'b0;

        end
        STATE_INPUT_M_IN_K: begin  // STEP 2

          if (m_in_k_enable == 1'b1) begin
            // Data Inputs
            matrix_m_in_int[matrix_index(index_j_m_in_loop, index_k_m_in_loop)] <= m_in;

            // FSM Control
            if (index_k_m_in_loop == size_w_in - ONE_CONTROL) begin
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_J;
            end else begin
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_K;
            end
          end

          // Control Outputs
          m_out_k_enable_m_in_driver <= 1'b0;

        end
        STATE_CLEAN_M_IN_J: begin  // STEP 3

          if ((index_j_m_in_loop == size_n_in - ONE_CONTROL) && (index_k_m_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            m_out_j_enable_m_in_driver <= 1'b1;
            m_out_k_enable_m_in_driver <= 1'b1;

            // Control Internal
            index_j_m_in_loop <= ZERO_CONTROL;
            index_k_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= 1'b1;

            // FSM Control
            controller_m_in_fsm_int <= STATE_STARTER_M_IN;
          end else
            if ((index_j_m_in_loop < size_n_in - ONE_CONTROL) && (index_k_m_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            m_out_j_enable_m_in_driver <= 1'b1;
            m_out_k_enable_m_in_driver <= 1'b1;

            // Control Internal
            index_j_m_in_loop <= index_j_m_in_loop + ONE_CONTROL;
            index_k_m_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_J;
          end

        end
        STATE_CLEAN_M_IN_K: begin  // STEP 4

          if (index_k_m_in_loop < size_w_in - ONE_CONTROL) begin
            // Control Outputs
            m_out_k_enable_m_in_driver <= 1'b1;

            // Control Internal
            index_k_m_in_loop <= index_k_m_in_loop + ONE_CONTROL;

            // FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_K;
          end

        end
        default: begin
          // FSM Control
          controller_m_in_fsm_int <= STATE_STARTER_M_IN;
        end
      endcase
    end
  end

  // Sequence the a input state machine.
  always @(posedge clk or negedge rst) begin : p_a_in_fsm
    if (rst == 1'b0) begin
      a_out_enable <= 1'b0;

      // Control Internal
      index_k_a_in_loop <= ZERO_CONTROL;

      data_a_in_enable_int <= 1'b0;

    end else begin

      case (controller_a_in_fsm_int)
        STATE_STARTER_A_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            a_out_enable <= 1'b1;

            // Control Internal
            index_k_a_in_loop <= ZERO_CONTROL;

            data_a_in_enable_int <= 1'b0;

            // FSM Control
            controller_a_in_fsm_int <= STATE_INPUT_A_IN;
          end else begin
            // Control Outputs
            a_out_enable <= 1'b0;
          end

        end
        STATE_INPUT_A_IN: begin  // STEP 1

          if (a_in_enable == 1'b1) begin
            // Data Inputs
            vector_a_in_int[index_k_a_in_loop] <= a_in;

            // FSM Control
            controller_a_in_fsm_int <= STATE_CLEAN_A_IN;
          end

          // Control Outputs
          a_out_enable <= 1'b0;

        end
        STATE_CLEAN_A_IN: begin  // STEP 2

          if (index_k_a_in_loop < size_w_in - ONE_CONTROL) begin
            // Control Outputs
            a_out_enable <= 1'b1;

            // Control Internal
            index_k_a_in_loop <= index_k_a_in_loop + ONE_CONTROL;

            // FSM Control
            controller_a_in_fsm_int <= STATE_INPUT_A_IN;
          end else begin
            data_a_in_enable_int    <= 1'b1;
            controller_a_in_fsm_int <= STATE_STARTER_A_IN;
          end

        end
        default: begin
          // FSM Control
          controller_a_in_fsm_int <= STATE_STARTER_A_IN;
        end
      endcase
    end
  end

  // Sequence the m output state machine.
  always @(posedge clk or negedge rst) begin : p_m_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      m_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      m_out_j_enable_m_out_driver <= 1'b0;
      m_out_k_enable_m_out_driver <= 1'b0;

      // Control Internal
      index_j_m_out_loop <= ZERO_CONTROL;
      index_k_m_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_m_out_fsm_int)
        STATE_STARTER_M_OUT: begin  // STEP 0
          m_out_j_enable_m_out_driver <= 1'b0;
          m_out_k_enable_m_out_driver <= 1'b0;
          if (start == 1'b1) begin
            ready <= 1'b0;
          end else if (ready == 1'b0 && data_w_in_enable_int == 1'b1 && data_m_in_enable_int == 1'b1 &&
                       data_a_in_enable_int == 1'b1) begin
            // Control Internal
            matrix_m_out_int <= function_model_writing(
              size_r_in, size_n_in, size_w_in, matrix_m_in_int, vector_a_in_int, matrix_w_in_int
            );

            // Control Internal
            index_j_m_out_loop <= ZERO_CONTROL;
            index_k_m_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_m_out_fsm_int <= STATE_CLEAN_M_OUT_J;
          end

        end
        STATE_CLEAN_M_OUT_J: begin  // STEP 1
          // Control Outputs
          m_out_j_enable_m_out_driver <= 1'b0;
          m_out_k_enable_m_out_driver <= 1'b0;

          // FSM Control
          controller_m_out_fsm_int <= STATE_OUTPUT_M_OUT_K;

        end
        STATE_CLEAN_M_OUT_K: begin  // STEP 2

          // Control Outputs
          m_out_k_enable_m_out_driver <= 1'b0;

          // FSM Control
          if (index_k_m_out_loop == size_w_in - ONE_CONTROL) begin
            controller_m_out_fsm_int <= STATE_OUTPUT_M_OUT_J;
          end else begin
            controller_m_out_fsm_int <= STATE_OUTPUT_M_OUT_K;
          end

        end
        STATE_OUTPUT_M_OUT_J: begin  // STEP 3

          if ((index_j_m_out_loop == size_n_in - ONE_CONTROL) && (index_k_m_out_loop == size_w_in - ONE_CONTROL)) begin
            // Data Outputs
            m_out <= matrix_m_out_int[matrix_index(index_j_m_out_loop, index_k_m_out_loop)];

            // Control Outputs
            ready <= 1'b1;

            m_out_j_enable_m_out_driver <= 1'b1;
            m_out_k_enable_m_out_driver <= 1'b1;

            // Control Internal
            index_j_m_out_loop <= ZERO_CONTROL;
            index_k_m_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_m_out_fsm_int <= STATE_STARTER_M_OUT;
          end else
            if ((index_j_m_out_loop < size_n_in - ONE_CONTROL) && (index_k_m_out_loop == size_w_in - ONE_CONTROL)) begin
            // Data Outputs
            m_out <= matrix_m_out_int[matrix_index(index_j_m_out_loop, index_k_m_out_loop)];

            // Control Outputs
            m_out_j_enable_m_out_driver <= 1'b1;
            m_out_k_enable_m_out_driver <= 1'b1;

            // Control Internal
            index_j_m_out_loop <= index_j_m_out_loop + ONE_CONTROL;
            index_k_m_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_m_out_fsm_int <= STATE_CLEAN_M_OUT_J;
          end

        end
        STATE_OUTPUT_M_OUT_K: begin  // STEP 4

          if (index_k_m_out_loop < size_w_in - ONE_CONTROL) begin
            // Data Outputs
            m_out <= matrix_m_out_int[matrix_index(index_j_m_out_loop, index_k_m_out_loop)];

            // Control Outputs
            m_out_k_enable_m_out_driver <= 1'b1;

            // Control Internal
            index_k_m_out_loop <= index_k_m_out_loop + ONE_CONTROL;

            // FSM Control
            controller_m_out_fsm_int <= STATE_CLEAN_M_OUT_K;
          end

        end
        default: begin
          // FSM Control
          controller_m_out_fsm_int <= STATE_STARTER_M_OUT;
        end
      endcase
    end
  end

endmodule
