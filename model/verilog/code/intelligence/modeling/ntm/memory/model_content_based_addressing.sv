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

// Control the content based addressing operation through the START and READY handshake.
module model_content_based_addressing #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the content based addressing.
  input      start,
  output reg ready,

  // Transfer strobes for the K input.
  input k_in_enable,

  // Transfer strobes for the K output.
  output reg k_out_enable,

  // Transfer strobes for the M input.
  input m_in_i_enable,
  input m_in_j_enable,

  // Transfer strobes for the M output.
  output reg m_out_i_enable,
  output reg m_out_j_enable,

  // Transfer strobes for the C output.
  output reg c_out_enable,

  // DATA
  // Dimension limits for the content based addressing.
  input [CONTROL_SIZE-1:0] size_i_in,
  input [CONTROL_SIZE-1:0] size_j_in,

  // Input data for the K channel.
  input [DATA_SIZE-1:0] k_in,
  input [DATA_SIZE-1:0] beta_in,
  input [DATA_SIZE-1:0] m_in,

  // Output data for the C channel.
  output reg [DATA_SIZE-1:0] c_out
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_ntm_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // K_IN [J]
  // BETA_IN [1]
  // M_IN [I,J]

  // Outputs:
  // C_OUT [I]

  // States:
  // INPUT_I_STATE, CLEAN_IN_I_STATE
  // INPUT_J_STATE, CLEAN_IN_J_STATE

  // OUTPUT_I_STATE, CLEAN_OUT_J_STATE

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [1:0] {
    STATE_STARTER_K_IN,
    STATE_INPUT_K_IN_J,
    STATE_CLEAN_K_IN_J
  } controller_k_in_fsm_t;

  // Legal phases of the controller m in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_M_IN,
    STATE_INPUT_M_IN_I,
    STATE_INPUT_M_IN_J,
    STATE_CLEAN_M_IN_I,
    STATE_CLEAN_M_IN_J
  } controller_m_in_fsm_t;

  // Legal phases of the controller c output sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_C_OUT,
    STATE_CLEAN_C_OUT_I,
    STATE_OUTPUT_C_OUT_I
  } controller_c_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_k_in_fsm_t controller_k_in_fsm_int = STATE_STARTER_K_IN;
  controller_m_in_fsm_t controller_m_in_fsm_int = STATE_STARTER_M_IN;

  // Current phase of the controller c output.
  controller_c_out_fsm_t controller_c_out_fsm_int = STATE_STARTER_C_OUT;

  // Buffer
  // Buffer the vector K input for the current operation.
  vector_buffer_t vector_k_in_int;
  matrix_buffer_t matrix_m_in_int;

  // Buffer the vector C output for the current operation.
  vector_buffer_t vector_c_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_j_k_in_loop;

  // Position counters for i m input loop.
  reg [CONTROL_SIZE-1:0] index_i_m_in_loop;
  reg [CONTROL_SIZE-1:0] index_j_m_in_loop;

  // Position counters for i c output loop.
  reg [CONTROL_SIZE-1:0] index_i_c_out_loop;

  // Enable transfers on the data k in path.
  reg data_k_in_enable_int;
  reg data_m_in_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // C(M[i,·],k,beta)[i] = softmax(exponentiation(cosine_similarity(k,M[i,·])·beta))[i]

  // CONTROL
  // Sequence the k input state machine.
  always @(posedge clk or negedge rst) begin : p_k_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      k_out_enable <= 1'b0;

      // Control Internal
      index_j_k_in_loop <= ZERO_CONTROL;

      data_k_in_enable_int <= 1'b0;

    end else begin

      case (controller_k_in_fsm_int)
        STATE_STARTER_K_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            k_out_enable <= 1'b1;

            // Control Internal
            index_j_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= 1'b0;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_J;
          end else begin
            // Control Outputs
            k_out_enable <= 1'b0;
          end

        end
        STATE_INPUT_K_IN_J: begin  // STEP 1

          if (k_in_enable == 1'b1) begin
            // Data Inputs
            vector_k_in_int[index_j_k_in_loop] <= k_in;

            // FSM Control
            controller_k_in_fsm_int <= STATE_CLEAN_K_IN_J;
          end

          // Control Outputs
          k_out_enable <= 1'b0;

        end
        STATE_CLEAN_K_IN_J: begin  // STEP 2

          if (index_j_k_in_loop == size_j_in - ONE_CONTROL) begin
            // Control Outputs
            k_out_enable <= 1'b1;

            // Control Internal
            index_j_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= 1'b1;

            // FSM Control
            controller_k_in_fsm_int <= STATE_STARTER_K_IN;
          end else if (index_j_k_in_loop < size_j_in - ONE_CONTROL) begin
            // Control Outputs
            k_out_enable <= 1'b1;

            // Control Internal
            index_j_k_in_loop <= index_j_k_in_loop + ONE_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_J;
          end

        end
        default: begin
          // FSM Control
          controller_k_in_fsm_int <= STATE_STARTER_K_IN;
        end
      endcase
    end
  end

  // Sequence the m input state machine.
  always @(posedge clk or negedge rst) begin : p_m_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      m_out_i_enable <= 1'b0;
      m_out_j_enable <= 1'b0;

      // Control Internal
      index_i_m_in_loop <= ZERO_CONTROL;
      index_j_m_in_loop <= ZERO_CONTROL;

      data_m_in_enable_int <= 1'b0;

    end else begin

      case (controller_m_in_fsm_int)
        STATE_STARTER_M_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            m_out_i_enable <= 1'b1;
            m_out_j_enable <= 1'b1;

            // Control Internal
            index_i_m_in_loop <= ZERO_CONTROL;
            index_j_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= 1'b0;

            // FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_I;
          end else begin
            // Control Outputs
            m_out_i_enable <= 1'b0;
            m_out_j_enable <= 1'b0;
          end

        end
        STATE_INPUT_M_IN_I: begin  // STEP 1

          if ((m_in_i_enable == 1'b1) && (m_in_j_enable == 1'b1)) begin
            // Data Inputs
            matrix_m_in_int[matrix_index(index_i_m_in_loop, index_j_m_in_loop)] <= m_in;

            // FSM Control
            controller_m_in_fsm_int <= STATE_CLEAN_M_IN_J;
          end

          // Control Outputs
          m_out_i_enable <= 1'b0;
          m_out_j_enable <= 1'b0;

        end
        STATE_INPUT_M_IN_J: begin  // STEP 2

          if (m_in_j_enable == 1'b1) begin
            // Data Inputs
            matrix_m_in_int[matrix_index(index_i_m_in_loop, index_j_m_in_loop)] <= m_in;

            // FSM Control
            if (index_j_m_in_loop == size_j_in - ONE_CONTROL) begin
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_I;
            end else begin
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_J;
            end
          end

          // Control Outputs
          m_out_j_enable <= 1'b0;

        end
        STATE_CLEAN_M_IN_I: begin  // STEP 3

          if ((index_i_m_in_loop == size_i_in - ONE_CONTROL) && (index_j_m_in_loop == size_j_in - ONE_CONTROL)) begin
            // Control Outputs
            m_out_i_enable <= 1'b1;
            m_out_j_enable <= 1'b1;

            // Control Internal
            index_i_m_in_loop <= ZERO_CONTROL;
            index_j_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= 1'b1;

            // FSM Control
            controller_m_in_fsm_int <= STATE_STARTER_M_IN;
          end else
            if ((index_i_m_in_loop < size_i_in - ONE_CONTROL) && (index_j_m_in_loop == size_j_in - ONE_CONTROL)) begin
            // Control Outputs
            m_out_i_enable <= 1'b1;
            m_out_j_enable <= 1'b1;

            // Control Internal
            index_i_m_in_loop <= index_i_m_in_loop + ONE_CONTROL;
            index_j_m_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_I;
          end

        end
        STATE_CLEAN_M_IN_J: begin  // STEP 4

          if (index_j_m_in_loop < size_j_in - ONE_CONTROL) begin
            // Control Outputs
            m_out_j_enable <= 1'b1;

            // Control Internal
            index_j_m_in_loop <= index_j_m_in_loop + ONE_CONTROL;

            // FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_J;
          end

        end
        default: begin
          // FSM Control
          controller_m_in_fsm_int <= STATE_STARTER_M_IN;
        end
      endcase
    end
  end

  // Sequence the c output state machine.
  always @(posedge clk or negedge rst) begin : p_c_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      c_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      c_out_enable <= 1'b0;

      // Control Internal
      index_i_c_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_c_out_fsm_int)
        STATE_STARTER_C_OUT: begin  // STEP 0
          if (data_k_in_enable_int == 1'b1 && data_m_in_enable_int == 1'b1) begin
            // Control Internal
            vector_c_out_int <= function_model_vector_content_based_addressing(
              size_i_in, size_j_in, vector_k_in_int, beta_in, matrix_m_in_int
            );

            // Control Internal
            index_i_c_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_c_out_fsm_int <= STATE_CLEAN_C_OUT_I;
          end

        end
        STATE_CLEAN_C_OUT_I: begin  // STEP 1
          // Control Outputs
          c_out_enable <= 1'b0;

          // FSM Control
          controller_c_out_fsm_int <= STATE_OUTPUT_C_OUT_I;

        end
        STATE_OUTPUT_C_OUT_I: begin  // STEP 2

          if (index_i_c_out_loop == size_i_in - ONE_CONTROL) begin
            // Data Outputs
            c_out <= vector_c_out_int[index_i_c_out_loop];

            // Control Outputs
            ready <= 1'b1;

            c_out_enable <= 1'b1;

            // Control Internal
            index_i_c_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_c_out_fsm_int <= STATE_STARTER_C_OUT;
          end else if (index_i_c_out_loop < size_i_in - ONE_CONTROL) begin
            // Data Outputs
            c_out <= vector_c_out_int[index_i_c_out_loop];

            // Control Outputs
            c_out_enable <= 1'b1;

            // Control Internal
            index_i_c_out_loop <= index_i_c_out_loop + ONE_CONTROL;

            // FSM Control
            controller_c_out_fsm_int <= STATE_CLEAN_C_OUT_I;
          end

        end
        default: begin
          // FSM Control
          controller_c_out_fsm_int <= STATE_STARTER_C_OUT;
        end
      endcase
    end
  end

endmodule
