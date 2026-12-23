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
module accelerator_content_based_addressing #(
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

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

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

  // OUTPUT_I_STATE, CLEAN_OUT_I_STATE

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  // Legal phases of the controller k in sequence.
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

  // Ops
  // Legal phases of the controller vector float multiplier sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_VECTOR_FLOAT_MULTIPLIER,
    STATE_INPUT_VECTOR_FLOAT_MULTIPLIER,
    STATE_CLEAN_VECTOR_FLOAT_MULTIPLIER
  } controller_vector_float_multiplier_fsm_t;

  // Legal phases of the controller vector cosine similarity sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_VECTOR_COSINE_SIMILARITY,
    STATE_INPUT_VECTOR_COSINE_SIMILARITY,
    STATE_CLEAN_VECTOR_COSINE_SIMILARITY
  } controller_vector_cosine_similarity_fsm_t;

  // Legal phases of the controller vector exponentiator sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_VECTOR_EXPONENTIATOR,
    STATE_INPUT_VECTOR_EXPONENTIATOR,
    STATE_CLEAN_VECTOR_EXPONENTIATOR
  } controller_vector_exponentiator_fsm_t;

  // Legal phases of the controller vector softmax sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_VECTOR_SOFTMAX,
    STATE_INPUT_VECTOR_SOFTMAX,
    STATE_CLEAN_VECTOR_SOFTMAX
  } controller_vector_softmax_fsm_t;

  // Output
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
  // Input
  // Current phase of the controller k in.
  controller_k_in_fsm_t controller_k_in_fsm_int = STATE_STARTER_K_IN;
  controller_m_in_fsm_t controller_m_in_fsm_int = STATE_STARTER_M_IN;

  // Ops
  // Working values for vector multiplier state.
  controller_vector_float_multiplier_fsm_t vector_multiplier_state = STATE_STARTER_VECTOR_FLOAT_MULTIPLIER;
  controller_vector_cosine_similarity_fsm_t vector_cosine_state = STATE_STARTER_VECTOR_COSINE_SIMILARITY;
  controller_vector_exponentiator_fsm_t controller_vector_exponentiator_fsm_int = STATE_STARTER_VECTOR_EXPONENTIATOR;
  controller_vector_softmax_fsm_t controller_vector_softmax_fsm_int = STATE_STARTER_VECTOR_SOFTMAX;

  // Output
  // Current phase of the controller c output.
  controller_c_out_fsm_t controller_c_out_fsm_int = STATE_STARTER_C_OUT;

  // Buffer
  // Input
  // Buffer the vector K input for the current operation.
  vector_buffer_t vector_k_in_int;
  matrix_buffer_t matrix_m_in_int;

  // Ops
  // Intermediate data for the vector calculation.
  wire vector_buffer_t vector_operation_int;
  matrix_buffer_t      matrix_operation_int;

  // Output
  // Buffer the vector C output for the current operation.
  vector_buffer_t vector_c_out_int;

  // Control Internal - Index
  // Input
  // Position counters for j k input loop.
  reg [CONTROL_SIZE-1:0] index_j_k_in_loop;

  // Position counters for i m input loop.
  reg [CONTROL_SIZE-1:0] index_i_m_in_loop;
  reg [CONTROL_SIZE-1:0] index_j_m_in_loop;

  // Ops
  // Position counters for vector float multiplier loop.
  reg [CONTROL_SIZE-1:0] index_vector_float_multiplier_loop;
  reg [CONTROL_SIZE-1:0] index_vector_cosine_similarity_loop;
  reg [CONTROL_SIZE-1:0] index_vector_exponentiator_loop;
  reg [CONTROL_SIZE-1:0] index_vector_softmax_loop;

  // Output
  // Position counters for i c output loop.
  reg [CONTROL_SIZE-1:0] index_i_c_out_loop;

  // Control Internal - Enable
  // Input
  // Enable transfers on the data k in path.
  reg data_k_in_enable_int;
  reg data_m_in_enable_int;

  // Ops
  // Enable transfers on the data vector float multiplier path.
  reg data_vector_float_multiplier_enable_int;
  reg data_vector_cosine_similarity_enable_int;
  reg data_vector_exponentiator_enable_int;
  reg data_vector_softmax_enable_int;

  // VECTOR MULTIPLIER
  // CONTROL
  // Request a new operation from the vector float multiplier.
  reg  start_vector_float_multiplier;
  // Completion indication from the vector float multiplier.
  wire ready_vector_float_multiplier;

  // Transfer strobes for the operand A input.
  reg data_a_in_enable_vector_float_multiplier;
  reg data_b_in_enable_vector_float_multiplier;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_float_multiplier;

  // DATA
  // Dimension limits for the content based addressing.
  reg  [CONTROL_SIZE-1:0] size_in_vector_float_multiplier;
  reg  [   DATA_SIZE-1:0] data_a_in_vector_float_multiplier;
  reg  [   DATA_SIZE-1:0] data_b_in_vector_float_multiplier;
  // Result from the vector float multiplier.
  wire [   DATA_SIZE-1:0] data_out_vector_float_multiplier;

  // VECTOR EXPONENTIATOR
  // CONTROL
  // Request a new operation from the vector exponentiator.
  reg  start_vector_exponentiator;
  // Completion indication from the vector exponentiator.
  wire ready_vector_exponentiator;

  // Transfer strobes for the data input.
  reg data_in_enable_vector_exponentiator;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_exponentiator;

  // DATA
  // Dimension limits for the content based addressing.
  reg  [CONTROL_SIZE-1:0] size_in_vector_exponentiator;
  reg  [   DATA_SIZE-1:0] data_in_vector_exponentiator;
  // Result from the vector exponentiator.
  wire [   DATA_SIZE-1:0] data_out_vector_exponentiator;

  // VECTOR COSINE SIMILARITY
  // CONTROL
  // Request a new operation from the vector cosine similarity.
  reg  start_vector_cosine_similarity;
  // Completion indication from the vector cosine similarity.
  wire ready_vector_cosine_similarity;

  // Transfer strobes for the operand A input.
  reg data_a_in_enable_vector_cosine_similarity;
  reg data_b_in_enable_vector_cosine_similarity;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_cosine_similarity;

  // DATA
  // Working values for length input vector cosine similarity.
  reg  [CONTROL_SIZE-1:0] length_in_vector_cosine_similarity;
  reg  [   DATA_SIZE-1:0] data_a_in_vector_cosine_similarity;
  reg  [   DATA_SIZE-1:0] data_b_in_vector_cosine_similarity;
  // Result from the vector cosine similarity.
  wire [   DATA_SIZE-1:0] data_out_vector_cosine_similarity;

  // VECTOR SOFTMAX
  // CONTROL
  // Request a new operation from the vector softmax.
  reg  start_vector_softmax;
  // Completion indication from the vector softmax.
  wire ready_vector_softmax;

  // Transfer strobes for the data input.
  reg data_in_enable_vector_softmax;

  // Enable transfers on the data path.
  wire data_enable_vector_softmax;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_softmax;

  // DATA
  // Dimension limits for the content based addressing.
  reg  [CONTROL_SIZE-1:0] size_in_vector_softmax;
  reg  [   DATA_SIZE-1:0] data_in_vector_softmax;
  // Result from the vector softmax.
  wire [   DATA_SIZE-1:0] data_out_vector_softmax;

  // Resolve independent process drivers as in std_logic.
  vector_buffer_t vector_operation_int_vector_float_multiplier_driver;
  vector_buffer_t vector_operation_int_vector_cosine_similarity_driver;
  vector_buffer_t vector_operation_int_vector_exponentiator_driver;
  vector_buffer_t vector_operation_int_vector_softmax_driver;
  assign vector_operation_int = vector_operation_int_vector_float_multiplier_driver;
  assign vector_operation_int = vector_operation_int_vector_cosine_similarity_driver;
  assign vector_operation_int = vector_operation_int_vector_exponentiator_driver;
  assign vector_operation_int = vector_operation_int_vector_softmax_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // C(M[i,·],k,beta)[i] = softmax(exponentiation(cosine_similarity(k,M[i,·])·beta))[i]

  // INPUT CONTROL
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

  // OPS CONTROL
  always @(posedge clk or negedge rst) begin : p_vector_float_multiplier_fsm
    if (rst == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_float_multiplier <= 1'b0;
      data_b_in_enable_vector_float_multiplier <= 1'b0;

      data_vector_float_multiplier_enable_int <= 1'b0;

      index_vector_float_multiplier_loop <= ZERO_CONTROL;

    end else begin
      case (vector_multiplier_state)
        STATE_STARTER_VECTOR_FLOAT_MULTIPLIER: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_float_multiplier <= 1'b0;
          data_b_in_enable_vector_float_multiplier <= 1'b0;

          data_vector_float_multiplier_enable_int <= 1'b0;

          if (data_k_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_float_multiplier <= size_i_in;

            // Control Internal
            index_vector_float_multiplier_loop <= ZERO_CONTROL;

            // FSM Control
            vector_multiplier_state <= STATE_INPUT_VECTOR_FLOAT_MULTIPLIER;
          end

        end
        STATE_INPUT_VECTOR_FLOAT_MULTIPLIER: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_float_multiplier <= vector_operation_int[index_vector_float_multiplier_loop];
          data_b_in_vector_float_multiplier <= vector_operation_int[index_vector_float_multiplier_loop];

          // Control Internal
          if (index_vector_float_multiplier_loop == ZERO_CONTROL) begin
            start_vector_float_multiplier <= 1'b1;
          end

          data_a_in_enable_vector_float_multiplier <= 1'b1;
          data_b_in_enable_vector_float_multiplier <= 1'b1;

          // FSM Control
          vector_multiplier_state <= STATE_CLEAN_VECTOR_FLOAT_MULTIPLIER;

        end
        STATE_CLEAN_VECTOR_FLOAT_MULTIPLIER: begin  // STEP 7

          if (data_out_enable_vector_float_multiplier == 1'b1 && data_out_enable_vector_float_multiplier == 1'b1) begin
            if (index_vector_float_multiplier_loop == size_i_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_multiplier_driver[index_vector_float_multiplier_loop] <=
                data_out_vector_float_multiplier;

              // Control Internal
              data_vector_float_multiplier_enable_int <= 1'b1;

              index_vector_float_multiplier_loop <= ZERO_CONTROL;

              // FSM Control
              vector_multiplier_state <= STATE_STARTER_VECTOR_FLOAT_MULTIPLIER;
            end else if (index_vector_float_multiplier_loop < size_i_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_multiplier_driver[index_vector_float_multiplier_loop] <=
                data_out_vector_float_multiplier;

              // Control Internal
              index_vector_float_multiplier_loop <= index_vector_float_multiplier_loop + ONE_CONTROL;

              // FSM Control
              vector_multiplier_state <= STATE_INPUT_VECTOR_FLOAT_MULTIPLIER;
            end
          end else begin
            // Control Internal
            start_vector_float_multiplier <= 1'b0;

            data_a_in_enable_vector_float_multiplier <= 1'b0;
            data_b_in_enable_vector_float_multiplier <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          vector_multiplier_state <= STATE_STARTER_VECTOR_FLOAT_MULTIPLIER;
        end
      endcase
    end
  end

  // Sequence the vector cosine similarity state machine.
  always @(posedge clk or negedge rst) begin : p_vector_cosine_similarity_fsm
    if (rst == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_cosine_similarity <= 1'b0;
      data_b_in_enable_vector_cosine_similarity <= 1'b0;

      data_vector_cosine_similarity_enable_int <= 1'b0;

      index_vector_cosine_similarity_loop <= ZERO_CONTROL;

    end else begin
      case (vector_cosine_state)
        STATE_STARTER_VECTOR_COSINE_SIMILARITY: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_cosine_similarity <= 1'b0;
          data_b_in_enable_vector_cosine_similarity <= 1'b0;

          data_vector_cosine_similarity_enable_int <= 1'b0;

          if (data_k_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1) begin
            // Data Inputs
            length_in_vector_cosine_similarity <= size_i_in;

            // Control Internal
            index_vector_cosine_similarity_loop <= ZERO_CONTROL;

            // FSM Control
            vector_cosine_state <= STATE_INPUT_VECTOR_COSINE_SIMILARITY;
          end

        end
        STATE_INPUT_VECTOR_COSINE_SIMILARITY: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_cosine_similarity <= vector_operation_int[index_vector_cosine_similarity_loop];
          data_b_in_vector_cosine_similarity <= vector_operation_int[index_vector_cosine_similarity_loop];

          // Control Internal
          if (index_vector_cosine_similarity_loop == ZERO_CONTROL) begin
            start_vector_cosine_similarity <= 1'b1;
          end

          data_a_in_enable_vector_cosine_similarity <= 1'b1;
          data_b_in_enable_vector_cosine_similarity <= 1'b1;

          // FSM Control
          vector_cosine_state <= STATE_CLEAN_VECTOR_COSINE_SIMILARITY;

        end
        STATE_CLEAN_VECTOR_COSINE_SIMILARITY: begin  // STEP 7

          if (data_out_enable_vector_cosine_similarity == 1'b1 &&
              data_out_enable_vector_cosine_similarity == 1'b1) begin
            if (index_vector_cosine_similarity_loop == size_i_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_cosine_similarity_driver[index_vector_cosine_similarity_loop] <=
                data_out_vector_cosine_similarity;

              // Control Internal
              data_vector_cosine_similarity_enable_int <= 1'b1;

              index_vector_cosine_similarity_loop <= ZERO_CONTROL;

              // FSM Control
              vector_cosine_state <= STATE_STARTER_VECTOR_COSINE_SIMILARITY;
            end else if (index_vector_cosine_similarity_loop < size_i_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_cosine_similarity_driver[index_vector_cosine_similarity_loop] <=
                data_out_vector_cosine_similarity;

              // Control Internal
              index_vector_cosine_similarity_loop <= index_vector_cosine_similarity_loop + ONE_CONTROL;

              // FSM Control
              vector_cosine_state <= STATE_INPUT_VECTOR_COSINE_SIMILARITY;
            end
          end else begin
            // Control Internal
            start_vector_cosine_similarity <= 1'b0;

            data_a_in_enable_vector_cosine_similarity <= 1'b0;
            data_b_in_enable_vector_cosine_similarity <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          vector_cosine_state <= STATE_STARTER_VECTOR_COSINE_SIMILARITY;
        end
      endcase
    end
  end

  // Sequence the vector exponentiator state machine.
  always @(posedge clk or negedge rst) begin : p_vector_exponentiator_fsm
    if (rst == 1'b0) begin
      // Control Internal
      data_in_enable_vector_exponentiator <= 1'b0;

      data_vector_exponentiator_enable_int <= 1'b0;

      index_vector_exponentiator_loop <= ZERO_CONTROL;

    end else begin
      case (controller_vector_exponentiator_fsm_int)
        STATE_STARTER_VECTOR_EXPONENTIATOR: begin  // STEP 0
          // Control Internal
          data_in_enable_vector_exponentiator <= 1'b0;

          data_vector_exponentiator_enable_int <= 1'b0;

          if (data_k_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_exponentiator <= size_i_in;

            // Control Internal
            index_vector_exponentiator_loop <= ZERO_CONTROL;

            // FSM Control
            controller_vector_exponentiator_fsm_int <= STATE_INPUT_VECTOR_EXPONENTIATOR;
          end

        end
        STATE_INPUT_VECTOR_EXPONENTIATOR: begin  // STEP 5

          // Data Inputs
          data_in_vector_exponentiator <= vector_operation_int[index_vector_exponentiator_loop];

          // Control Internal
          if (index_vector_exponentiator_loop == ZERO_CONTROL) begin
            start_vector_exponentiator <= 1'b1;
          end

          data_in_enable_vector_exponentiator <= 1'b1;

          // FSM Control
          controller_vector_exponentiator_fsm_int <= STATE_CLEAN_VECTOR_EXPONENTIATOR;

        end
        STATE_CLEAN_VECTOR_EXPONENTIATOR: begin  // STEP 7

          if (data_out_enable_vector_exponentiator == 1'b1 && data_out_enable_vector_exponentiator == 1'b1) begin
            if (index_vector_exponentiator_loop == size_i_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_exponentiator_driver[index_vector_exponentiator_loop] <=
                data_out_vector_exponentiator;

              // Control Internal
              data_vector_exponentiator_enable_int <= 1'b1;

              index_vector_exponentiator_loop <= ZERO_CONTROL;

              // FSM Control
              controller_vector_exponentiator_fsm_int <= STATE_STARTER_VECTOR_EXPONENTIATOR;
            end else if (index_vector_exponentiator_loop < size_i_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_exponentiator_driver[index_vector_exponentiator_loop] <=
                data_out_vector_exponentiator;

              // Control Internal
              index_vector_exponentiator_loop <= index_vector_exponentiator_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_exponentiator_fsm_int <= STATE_INPUT_VECTOR_EXPONENTIATOR;
            end
          end else begin
            // Control Internal
            start_vector_exponentiator <= 1'b0;

            data_in_enable_vector_exponentiator <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_exponentiator_fsm_int <= STATE_STARTER_VECTOR_EXPONENTIATOR;
        end
      endcase
    end
  end

  // Sequence the vector softmax state machine.
  always @(posedge clk or negedge rst) begin : p_vector_softmax_fsm
    if (rst == 1'b0) begin
      // Control Internal
      data_in_enable_vector_softmax <= 1'b0;

      data_vector_softmax_enable_int <= 1'b0;

      index_vector_softmax_loop <= ZERO_CONTROL;

    end else begin
      case (controller_vector_softmax_fsm_int)
        STATE_STARTER_VECTOR_SOFTMAX: begin  // STEP 0
          // Control Internal
          data_in_enable_vector_softmax <= 1'b0;

          data_vector_softmax_enable_int <= 1'b0;

          if (data_k_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_softmax <= size_i_in;

            // Control Internal
            index_vector_softmax_loop <= ZERO_CONTROL;

            // FSM Control
            controller_vector_softmax_fsm_int <= STATE_INPUT_VECTOR_SOFTMAX;
          end

        end
        STATE_INPUT_VECTOR_SOFTMAX: begin  // STEP 5

          // Data Inputs
          data_in_vector_softmax <= vector_operation_int[index_vector_softmax_loop];

          // Control Internal
          if (index_vector_softmax_loop == ZERO_CONTROL) begin
            start_vector_softmax <= 1'b1;
          end

          data_in_enable_vector_softmax <= 1'b1;

          // FSM Control
          controller_vector_softmax_fsm_int <= STATE_CLEAN_VECTOR_SOFTMAX;

        end
        STATE_CLEAN_VECTOR_SOFTMAX: begin  // STEP 7

          if (data_out_enable_vector_softmax == 1'b1 && data_out_enable_vector_softmax == 1'b1) begin
            if (index_vector_softmax_loop == size_i_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_softmax_driver[index_vector_softmax_loop] <= data_out_vector_softmax;

              // Control Internal
              data_vector_softmax_enable_int <= 1'b1;

              index_vector_softmax_loop <= ZERO_CONTROL;

              // FSM Control
              controller_vector_softmax_fsm_int <= STATE_STARTER_VECTOR_SOFTMAX;
            end else if (index_vector_softmax_loop < size_i_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_softmax_driver[index_vector_softmax_loop] <= data_out_vector_softmax;

              // Control Internal
              index_vector_softmax_loop <= index_vector_softmax_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_softmax_fsm_int <= STATE_INPUT_VECTOR_SOFTMAX;
            end
          end else begin
            // Control Internal
            start_vector_softmax <= 1'b0;

            data_in_enable_vector_softmax <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_softmax_fsm_int <= STATE_STARTER_VECTOR_SOFTMAX;
        end
      endcase
    end
  end

  // OUTPUT CONTROL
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

  // VECTOR MULTIPLIER
  accelerator_vector_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_float_multiplier (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_float_multiplier),
    .ready(ready_vector_float_multiplier),

    .data_a_in_enable(data_a_in_enable_vector_float_multiplier),
    .data_b_in_enable(data_b_in_enable_vector_float_multiplier),

    .data_out_enable(data_out_enable_vector_float_multiplier),

    // DATA
    .size_in  (size_in_vector_float_multiplier),
    .data_a_in(data_a_in_vector_float_multiplier),
    .data_b_in(data_b_in_vector_float_multiplier),
    .data_out (data_out_vector_float_multiplier)
  );

  // VECTOR EXPONENTIATOR
  accelerator_vector_exponentiator_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_exponentiator_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_exponentiator),
    .ready(ready_vector_exponentiator),

    .data_in_enable(data_in_enable_vector_exponentiator),

    .data_out_enable(data_out_enable_vector_exponentiator),

    // DATA
    .size_in (size_in_vector_exponentiator),
    .data_in (data_in_vector_exponentiator),
    .data_out(data_out_vector_exponentiator)
  );

  // VECTOR COSINE SIMILARITY
  accelerator_vector_cosine_similarity #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_cosine_similarity (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_cosine_similarity),
    .ready(ready_vector_cosine_similarity),

    .data_a_in_enable(data_a_in_enable_vector_cosine_similarity),
    .data_b_in_enable(data_b_in_enable_vector_cosine_similarity),

    .data_out_enable(data_out_enable_vector_cosine_similarity),

    // DATA
    .length_in(length_in_vector_cosine_similarity),
    .data_a_in(data_a_in_vector_cosine_similarity),
    .data_b_in(data_b_in_vector_cosine_similarity),
    .data_out (data_out_vector_cosine_similarity)
  );

  // VECTOR SOFTMAX
  accelerator_vector_softmax #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_softmax (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_softmax),
    .ready(ready_vector_softmax),

    .data_in_enable(data_in_enable_vector_softmax),

    .data_enable(data_enable_vector_softmax),

    .data_out_enable(data_out_enable_vector_softmax),

    // DATA
    .size_in(size_in_vector_softmax),

    .data_in (data_in_vector_softmax),
    .data_out(data_out_vector_softmax)
  );

endmodule
