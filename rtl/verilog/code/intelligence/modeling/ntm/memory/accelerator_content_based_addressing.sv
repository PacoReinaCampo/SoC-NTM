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

module accelerator_content_based_addressing #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input K_IN_ENABLE,

  output reg K_OUT_ENABLE,

  input M_IN_I_ENABLE,
  input M_IN_J_ENABLE,

  output reg M_OUT_I_ENABLE,
  output reg M_OUT_J_ENABLE,

  output reg C_OUT_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_I_IN,
  input [CONTROL_SIZE-1:0] SIZE_J_IN,

  input [DATA_SIZE-1:0] K_IN,
  input [DATA_SIZE-1:0] BETA_IN,
  input [DATA_SIZE-1:0] M_IN,

  output reg [DATA_SIZE-1:0] C_OUT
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
  typedef enum logic [1:0] {
    STARTER_K_IN_STATE,
    INPUT_K_IN_J_STATE,
    CLEAN_K_IN_J_STATE
  } controller_k_in_fsm;

  typedef enum logic [2:0] {
    STARTER_M_IN_STATE,
    INPUT_M_IN_I_STATE,
    INPUT_M_IN_J_STATE,
    CLEAN_M_IN_I_STATE,
    CLEAN_M_IN_J_STATE
  } controller_m_in_fsm;

  // Ops
  typedef enum logic [1:0] {
    STARTER_VECTOR_FLOAT_MULTIPLIER_STATE,
    INPUT_VECTOR_FLOAT_MULTIPLIER_STATE,
    CLEAN_VECTOR_FLOAT_MULTIPLIER_STATE
  } controller_vector_float_multiplier_fsm;

  typedef enum logic [1:0] {
    STARTER_VECTOR_COSINE_SIMILARITY_STATE,
    INPUT_VECTOR_COSINE_SIMILARITY_STATE,
    CLEAN_VECTOR_COSINE_SIMILARITY_STATE
  } controller_vector_cosine_similarity_fsm;

  typedef enum logic [1:0] {
    STARTER_VECTOR_EXPONENTIATOR_STATE,
    INPUT_VECTOR_EXPONENTIATOR_STATE,
    CLEAN_VECTOR_EXPONENTIATOR_STATE
  } controller_vector_exponentiator_fsm;

  typedef enum logic [1:0] {
    STARTER_VECTOR_SOFTMAX_STATE,
    INPUT_VECTOR_SOFTMAX_STATE,
    CLEAN_VECTOR_SOFTMAX_STATE
  } controller_vector_softmax_fsm;

  // Output
  typedef enum logic [1:0] {
    STARTER_C_OUT_STATE,
    CLEAN_C_OUT_I_STATE,
    OUTPUT_C_OUT_I_STATE
  } controller_c_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  controller_k_in_fsm                                        controller_k_in_fsm_int = STARTER_K_IN_STATE;
  controller_m_in_fsm                                        controller_m_in_fsm_int = STARTER_M_IN_STATE;

  // Ops
  controller_vector_float_multiplier_fsm                     controller_vector_float_multiplier_fsm_int = STARTER_VECTOR_FLOAT_MULTIPLIER_STATE;
  controller_vector_cosine_similarity_fsm                    controller_vector_cosine_similarity_fsm_int = STARTER_VECTOR_COSINE_SIMILARITY_STATE;
  controller_vector_exponentiator_fsm                        controller_vector_exponentiator_fsm_int = STARTER_VECTOR_EXPONENTIATOR_STATE;
  controller_vector_softmax_fsm                              controller_vector_softmax_fsm_int = STARTER_VECTOR_SOFTMAX_STATE;

  // Output
  controller_c_out_fsm                                       controller_c_out_fsm_int = STARTER_C_OUT_STATE;

  // Buffer
  // Input
  vector_buffer                                              vector_k_in_int;
  matrix_buffer                                              matrix_m_in_int;

  // Ops
  wire vector_buffer                                         vector_operation_int;
  matrix_buffer                                              matrix_operation_int;

  // Output
  vector_buffer                                              vector_c_out_int;

  // Control Internal - Index
  // Input
  reg                                     [CONTROL_SIZE-1:0] index_j_k_in_loop;

  reg                                     [CONTROL_SIZE-1:0] index_i_m_in_loop;
  reg                                     [CONTROL_SIZE-1:0] index_j_m_in_loop;

  // Ops
  reg                                     [CONTROL_SIZE-1:0] index_vector_float_multiplier_loop;
  reg                                     [CONTROL_SIZE-1:0] index_vector_cosine_similarity_loop;
  reg                                     [CONTROL_SIZE-1:0] index_vector_exponentiator_loop;
  reg                                     [CONTROL_SIZE-1:0] index_vector_softmax_loop;

  // Output
  reg                                     [CONTROL_SIZE-1:0] index_i_c_out_loop;

  // Control Internal - Enable
  // Input
  reg                                                        data_k_in_enable_int;
  reg                                                        data_m_in_enable_int;

  // Ops
  reg                                                        data_vector_float_multiplier_enable_int;
  reg                                                        data_vector_cosine_similarity_enable_int;
  reg                                                        data_vector_exponentiator_enable_int;
  reg                                                        data_vector_softmax_enable_int;

  // VECTOR MULTIPLIER
  // CONTROL
  reg                                                        start_vector_float_multiplier;
  wire                                                       ready_vector_float_multiplier;

  reg                                                        data_a_in_enable_vector_float_multiplier;
  reg                                                        data_b_in_enable_vector_float_multiplier;

  wire                                                       data_out_enable_vector_float_multiplier;

  // DATA
  reg                                     [CONTROL_SIZE-1:0] size_in_vector_float_multiplier;
  reg                                     [   DATA_SIZE-1:0] data_a_in_vector_float_multiplier;
  reg                                     [   DATA_SIZE-1:0] data_b_in_vector_float_multiplier;
  wire                                    [   DATA_SIZE-1:0] data_out_vector_float_multiplier;

  // VECTOR EXPONENTIATOR
  // CONTROL
  reg                                                        start_vector_exponentiator;
  wire                                                       ready_vector_exponentiator;

  reg                                                        data_in_enable_vector_exponentiator;

  wire                                                       data_out_enable_vector_exponentiator;

  // DATA
  reg                                     [CONTROL_SIZE-1:0] size_in_vector_exponentiator;
  reg                                     [   DATA_SIZE-1:0] data_in_vector_exponentiator;
  wire                                    [   DATA_SIZE-1:0] data_out_vector_exponentiator;

  // VECTOR COSINE SIMILARITY
  // CONTROL
  reg                                                        start_vector_cosine_similarity;
  wire                                                       ready_vector_cosine_similarity;

  reg                                                        data_a_in_enable_vector_cosine_similarity;
  reg                                                        data_b_in_enable_vector_cosine_similarity;

  wire                                                       data_out_enable_vector_cosine_similarity;

  // DATA
  reg                                     [CONTROL_SIZE-1:0] length_in_vector_cosine_similarity;
  reg                                     [   DATA_SIZE-1:0] data_a_in_vector_cosine_similarity;
  reg                                     [   DATA_SIZE-1:0] data_b_in_vector_cosine_similarity;
  wire                                    [   DATA_SIZE-1:0] data_out_vector_cosine_similarity;

  // VECTOR SOFTMAX
  // CONTROL
  reg                                                        start_vector_softmax;
  wire                                                       ready_vector_softmax;

  reg                                                        data_in_enable_vector_softmax;

  wire                                                       data_enable_vector_softmax;

  wire                                                       data_out_enable_vector_softmax;

  // DATA
  reg                                     [CONTROL_SIZE-1:0] size_in_vector_softmax;
  reg                                     [   DATA_SIZE-1:0] data_in_vector_softmax;
  wire                                    [   DATA_SIZE-1:0] data_out_vector_softmax;

  // Resolve independent process drivers as in std_logic.
  vector_buffer                                              vector_operation_int_vector_float_multiplier_driver;
  vector_buffer                                              vector_operation_int_vector_cosine_similarity_driver;
  vector_buffer                                              vector_operation_int_vector_exponentiator_driver;
  vector_buffer                                              vector_operation_int_vector_softmax_driver;
  assign vector_operation_int = vector_operation_int_vector_float_multiplier_driver;
  assign vector_operation_int = vector_operation_int_vector_cosine_similarity_driver;
  assign vector_operation_int = vector_operation_int_vector_exponentiator_driver;
  assign vector_operation_int = vector_operation_int_vector_softmax_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // C(M[i,·],k,beta)[i] = softmax(exponentiation(cosine_similarity(k,M[i,·])·beta))[i]

  // INPUT CONTROL
  always @(posedge CLK or negedge RST) begin : k_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      K_OUT_ENABLE         <= 1'b0;

      // Control Internal
      index_j_k_in_loop    <= ZERO_CONTROL;

      data_k_in_enable_int <= 1'b0;

    end else begin
      case (controller_k_in_fsm_int)
        STARTER_K_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            K_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_j_k_in_loop       <= ZERO_CONTROL;

            data_k_in_enable_int    <= 1'b0;

            // FSM Control
            controller_k_in_fsm_int <= INPUT_K_IN_J_STATE;
          end else begin
            // Control Outputs
            K_OUT_ENABLE <= 1'b0;
          end

        end
        INPUT_K_IN_J_STATE: begin  // STEP 1

          if (K_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_k_in_int[index_j_k_in_loop] <= K_IN;

            // FSM Control
            controller_k_in_fsm_int            <= CLEAN_K_IN_J_STATE;
          end

          // Control Outputs
          K_OUT_ENABLE <= 1'b0;

        end
        CLEAN_K_IN_J_STATE: begin  // STEP 2

          if (index_j_k_in_loop == SIZE_J_IN - ONE_CONTROL) begin
            // Control Outputs
            K_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_j_k_in_loop       <= ZERO_CONTROL;

            data_k_in_enable_int    <= 1'b1;

            // FSM Control
            controller_k_in_fsm_int <= STARTER_K_IN_STATE;
          end else if (index_j_k_in_loop < SIZE_J_IN - ONE_CONTROL) begin
            // Control Outputs
            K_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_j_k_in_loop       <= index_j_k_in_loop + ONE_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= INPUT_K_IN_J_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_k_in_fsm_int <= STARTER_K_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : m_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      M_OUT_I_ENABLE       <= 1'b0;
      M_OUT_J_ENABLE       <= 1'b0;

      // Control Internal
      index_i_m_in_loop    <= ZERO_CONTROL;
      index_j_m_in_loop    <= ZERO_CONTROL;

      data_m_in_enable_int <= 1'b0;

    end else begin
      case (controller_m_in_fsm_int)
        STARTER_M_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            M_OUT_I_ENABLE          <= 1'b1;
            M_OUT_J_ENABLE          <= 1'b1;

            // Control Internal
            index_i_m_in_loop       <= ZERO_CONTROL;
            index_j_m_in_loop       <= ZERO_CONTROL;

            data_m_in_enable_int    <= 1'b0;

            // FSM Control
            controller_m_in_fsm_int <= INPUT_M_IN_I_STATE;
          end else begin
            // Control Outputs
            M_OUT_I_ENABLE <= 1'b0;
            M_OUT_J_ENABLE <= 1'b0;
          end

        end
        INPUT_M_IN_I_STATE: begin  // STEP 1

          if ((M_IN_I_ENABLE == 1'b1) && (M_IN_J_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_m_in_int[matrix_index(index_i_m_in_loop, index_j_m_in_loop)] <= M_IN;

            // FSM Control
            controller_m_in_fsm_int                                             <= CLEAN_M_IN_J_STATE;
          end

          // Control Outputs
          M_OUT_I_ENABLE <= 1'b0;
          M_OUT_J_ENABLE <= 1'b0;

        end
        INPUT_M_IN_J_STATE: begin  // STEP 2

          if (M_IN_J_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_m_in_int[matrix_index(index_i_m_in_loop, index_j_m_in_loop)] <= M_IN;

            // FSM Control
            if (index_j_m_in_loop == SIZE_J_IN - ONE_CONTROL) begin
              controller_m_in_fsm_int <= CLEAN_M_IN_I_STATE;
            end else begin
              controller_m_in_fsm_int <= CLEAN_M_IN_J_STATE;
            end
          end

          // Control Outputs
          M_OUT_J_ENABLE <= 1'b0;

        end
        CLEAN_M_IN_I_STATE: begin  // STEP 3

          if ((index_i_m_in_loop == SIZE_I_IN - ONE_CONTROL) && (index_j_m_in_loop == SIZE_J_IN - ONE_CONTROL)) begin
            // Control Outputs
            M_OUT_I_ENABLE          <= 1'b1;
            M_OUT_J_ENABLE          <= 1'b1;

            // Control Internal
            index_i_m_in_loop       <= ZERO_CONTROL;
            index_j_m_in_loop       <= ZERO_CONTROL;

            data_m_in_enable_int    <= 1'b1;

            // FSM Control
            controller_m_in_fsm_int <= STARTER_M_IN_STATE;
          end else if ((index_i_m_in_loop < SIZE_I_IN - ONE_CONTROL) && (index_j_m_in_loop == SIZE_J_IN - ONE_CONTROL)) begin
            // Control Outputs
            M_OUT_I_ENABLE          <= 1'b1;
            M_OUT_J_ENABLE          <= 1'b1;

            // Control Internal
            index_i_m_in_loop       <= index_i_m_in_loop + ONE_CONTROL;
            index_j_m_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_m_in_fsm_int <= INPUT_M_IN_I_STATE;
          end

        end
        CLEAN_M_IN_J_STATE: begin  // STEP 4

          if (index_j_m_in_loop < SIZE_J_IN - ONE_CONTROL) begin
            // Control Outputs
            M_OUT_J_ENABLE          <= 1'b1;

            // Control Internal
            index_j_m_in_loop       <= index_j_m_in_loop + ONE_CONTROL;

            // FSM Control
            controller_m_in_fsm_int <= INPUT_M_IN_J_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_m_in_fsm_int <= STARTER_M_IN_STATE;
        end
      endcase
    end
  end

  // OPS CONTROL
  always @(posedge CLK or negedge RST) begin : vector_float_multiplier_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_float_multiplier <= 1'b0;
      data_b_in_enable_vector_float_multiplier <= 1'b0;

      data_vector_float_multiplier_enable_int  <= 1'b0;

      index_vector_float_multiplier_loop       <= ZERO_CONTROL;

    end else begin
      case (controller_vector_float_multiplier_fsm_int)
        STARTER_VECTOR_FLOAT_MULTIPLIER_STATE: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_float_multiplier <= 1'b0;
          data_b_in_enable_vector_float_multiplier <= 1'b0;

          data_vector_float_multiplier_enable_int  <= 1'b0;

          if (data_k_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_float_multiplier            <= SIZE_I_IN;

            // Control Internal
            index_vector_float_multiplier_loop         <= ZERO_CONTROL;

            // FSM Control
            controller_vector_float_multiplier_fsm_int <= INPUT_VECTOR_FLOAT_MULTIPLIER_STATE;
          end

        end
        INPUT_VECTOR_FLOAT_MULTIPLIER_STATE: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_float_multiplier <= vector_operation_int[index_vector_float_multiplier_loop];
          data_b_in_vector_float_multiplier <= vector_operation_int[index_vector_float_multiplier_loop];

          // Control Internal
          if (index_vector_float_multiplier_loop == ZERO_CONTROL) begin
            start_vector_float_multiplier <= 1'b1;
          end

          data_a_in_enable_vector_float_multiplier   <= 1'b1;
          data_b_in_enable_vector_float_multiplier   <= 1'b1;

          // FSM Control
          controller_vector_float_multiplier_fsm_int <= CLEAN_VECTOR_FLOAT_MULTIPLIER_STATE;

        end
        CLEAN_VECTOR_FLOAT_MULTIPLIER_STATE: begin  // STEP 7

          if (data_out_enable_vector_float_multiplier == 1'b1 && data_out_enable_vector_float_multiplier == 1'b1) begin
            if (index_vector_float_multiplier_loop == SIZE_I_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_multiplier_driver[index_vector_float_multiplier_loop] <= data_out_vector_float_multiplier;

              // Control Internal
              data_vector_float_multiplier_enable_int                                                 <= 1'b1;

              index_vector_float_multiplier_loop                                                      <= ZERO_CONTROL;

              // FSM Control
              controller_vector_float_multiplier_fsm_int                                              <= STARTER_VECTOR_FLOAT_MULTIPLIER_STATE;
            end else if (index_vector_float_multiplier_loop < SIZE_I_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_multiplier_driver[index_vector_float_multiplier_loop] <= data_out_vector_float_multiplier;

              // Control Internal
              index_vector_float_multiplier_loop                                                      <= index_vector_float_multiplier_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_float_multiplier_fsm_int                                              <= INPUT_VECTOR_FLOAT_MULTIPLIER_STATE;
            end
          end else begin
            // Control Internal
            start_vector_float_multiplier            <= 1'b0;

            data_a_in_enable_vector_float_multiplier <= 1'b0;
            data_b_in_enable_vector_float_multiplier <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_float_multiplier_fsm_int <= STARTER_VECTOR_FLOAT_MULTIPLIER_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : vector_cosine_similarity_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_cosine_similarity <= 1'b0;
      data_b_in_enable_vector_cosine_similarity <= 1'b0;

      data_vector_cosine_similarity_enable_int  <= 1'b0;

      index_vector_cosine_similarity_loop       <= ZERO_CONTROL;

    end else begin
      case (controller_vector_cosine_similarity_fsm_int)
        STARTER_VECTOR_COSINE_SIMILARITY_STATE: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_cosine_similarity <= 1'b0;
          data_b_in_enable_vector_cosine_similarity <= 1'b0;

          data_vector_cosine_similarity_enable_int  <= 1'b0;

          if (data_k_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1) begin
            // Data Inputs
            length_in_vector_cosine_similarity          <= SIZE_I_IN;

            // Control Internal
            index_vector_cosine_similarity_loop         <= ZERO_CONTROL;

            // FSM Control
            controller_vector_cosine_similarity_fsm_int <= INPUT_VECTOR_COSINE_SIMILARITY_STATE;
          end

        end
        INPUT_VECTOR_COSINE_SIMILARITY_STATE: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_cosine_similarity <= vector_operation_int[index_vector_cosine_similarity_loop];
          data_b_in_vector_cosine_similarity <= vector_operation_int[index_vector_cosine_similarity_loop];

          // Control Internal
          if (index_vector_cosine_similarity_loop == ZERO_CONTROL) begin
            start_vector_cosine_similarity <= 1'b1;
          end

          data_a_in_enable_vector_cosine_similarity   <= 1'b1;
          data_b_in_enable_vector_cosine_similarity   <= 1'b1;

          // FSM Control
          controller_vector_cosine_similarity_fsm_int <= CLEAN_VECTOR_COSINE_SIMILARITY_STATE;

        end
        CLEAN_VECTOR_COSINE_SIMILARITY_STATE: begin  // STEP 7

          if (data_out_enable_vector_cosine_similarity == 1'b1 && data_out_enable_vector_cosine_similarity == 1'b1) begin
            if (index_vector_cosine_similarity_loop == SIZE_I_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_cosine_similarity_driver[index_vector_cosine_similarity_loop] <= data_out_vector_cosine_similarity;

              // Control Internal
              data_vector_cosine_similarity_enable_int                                                  <= 1'b1;

              index_vector_cosine_similarity_loop                                                       <= ZERO_CONTROL;

              // FSM Control
              controller_vector_cosine_similarity_fsm_int                                               <= STARTER_VECTOR_COSINE_SIMILARITY_STATE;
            end else if (index_vector_cosine_similarity_loop < SIZE_I_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_cosine_similarity_driver[index_vector_cosine_similarity_loop] <= data_out_vector_cosine_similarity;

              // Control Internal
              index_vector_cosine_similarity_loop                                                       <= index_vector_cosine_similarity_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_cosine_similarity_fsm_int                                               <= INPUT_VECTOR_COSINE_SIMILARITY_STATE;
            end
          end else begin
            // Control Internal
            start_vector_cosine_similarity            <= 1'b0;

            data_a_in_enable_vector_cosine_similarity <= 1'b0;
            data_b_in_enable_vector_cosine_similarity <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_cosine_similarity_fsm_int <= STARTER_VECTOR_COSINE_SIMILARITY_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : vector_exponentiator_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_in_enable_vector_exponentiator  <= 1'b0;

      data_vector_exponentiator_enable_int <= 1'b0;

      index_vector_exponentiator_loop      <= ZERO_CONTROL;

    end else begin
      case (controller_vector_exponentiator_fsm_int)
        STARTER_VECTOR_EXPONENTIATOR_STATE: begin  // STEP 0
          // Control Internal
          data_in_enable_vector_exponentiator  <= 1'b0;

          data_vector_exponentiator_enable_int <= 1'b0;

          if (data_k_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_exponentiator            <= SIZE_I_IN;

            // Control Internal
            index_vector_exponentiator_loop         <= ZERO_CONTROL;

            // FSM Control
            controller_vector_exponentiator_fsm_int <= INPUT_VECTOR_EXPONENTIATOR_STATE;
          end

        end
        INPUT_VECTOR_EXPONENTIATOR_STATE: begin  // STEP 5

          // Data Inputs
          data_in_vector_exponentiator <= vector_operation_int[index_vector_exponentiator_loop];

          // Control Internal
          if (index_vector_exponentiator_loop == ZERO_CONTROL) begin
            start_vector_exponentiator <= 1'b1;
          end

          data_in_enable_vector_exponentiator     <= 1'b1;

          // FSM Control
          controller_vector_exponentiator_fsm_int <= CLEAN_VECTOR_EXPONENTIATOR_STATE;

        end
        CLEAN_VECTOR_EXPONENTIATOR_STATE: begin  // STEP 7

          if (data_out_enable_vector_exponentiator == 1'b1 && data_out_enable_vector_exponentiator == 1'b1) begin
            if (index_vector_exponentiator_loop == SIZE_I_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_exponentiator_driver[index_vector_exponentiator_loop] <= data_out_vector_exponentiator;

              // Control Internal
              data_vector_exponentiator_enable_int                                              <= 1'b1;

              index_vector_exponentiator_loop                                                   <= ZERO_CONTROL;

              // FSM Control
              controller_vector_exponentiator_fsm_int                                           <= STARTER_VECTOR_EXPONENTIATOR_STATE;
            end else if (index_vector_exponentiator_loop < SIZE_I_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_exponentiator_driver[index_vector_exponentiator_loop] <= data_out_vector_exponentiator;

              // Control Internal
              index_vector_exponentiator_loop                                                   <= index_vector_exponentiator_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_exponentiator_fsm_int                                           <= INPUT_VECTOR_EXPONENTIATOR_STATE;
            end
          end else begin
            // Control Internal
            start_vector_exponentiator          <= 1'b0;

            data_in_enable_vector_exponentiator <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_exponentiator_fsm_int <= STARTER_VECTOR_EXPONENTIATOR_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : vector_softmax_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_in_enable_vector_softmax  <= 1'b0;

      data_vector_softmax_enable_int <= 1'b0;

      index_vector_softmax_loop      <= ZERO_CONTROL;

    end else begin
      case (controller_vector_softmax_fsm_int)
        STARTER_VECTOR_SOFTMAX_STATE: begin  // STEP 0
          // Control Internal
          data_in_enable_vector_softmax  <= 1'b0;

          data_vector_softmax_enable_int <= 1'b0;

          if (data_k_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_softmax            <= SIZE_I_IN;

            // Control Internal
            index_vector_softmax_loop         <= ZERO_CONTROL;

            // FSM Control
            controller_vector_softmax_fsm_int <= INPUT_VECTOR_SOFTMAX_STATE;
          end

        end
        INPUT_VECTOR_SOFTMAX_STATE: begin  // STEP 5

          // Data Inputs
          data_in_vector_softmax <= vector_operation_int[index_vector_softmax_loop];

          // Control Internal
          if (index_vector_softmax_loop == ZERO_CONTROL) begin
            start_vector_softmax <= 1'b1;
          end

          data_in_enable_vector_softmax     <= 1'b1;

          // FSM Control
          controller_vector_softmax_fsm_int <= CLEAN_VECTOR_SOFTMAX_STATE;

        end
        CLEAN_VECTOR_SOFTMAX_STATE: begin  // STEP 7

          if (data_out_enable_vector_softmax == 1'b1 && data_out_enable_vector_softmax == 1'b1) begin
            if (index_vector_softmax_loop == SIZE_I_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_softmax_driver[index_vector_softmax_loop] <= data_out_vector_softmax;

              // Control Internal
              data_vector_softmax_enable_int                                        <= 1'b1;

              index_vector_softmax_loop                                             <= ZERO_CONTROL;

              // FSM Control
              controller_vector_softmax_fsm_int                                     <= STARTER_VECTOR_SOFTMAX_STATE;
            end else if (index_vector_softmax_loop < SIZE_I_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_softmax_driver[index_vector_softmax_loop] <= data_out_vector_softmax;

              // Control Internal
              index_vector_softmax_loop                                             <= index_vector_softmax_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_softmax_fsm_int                                     <= INPUT_VECTOR_SOFTMAX_STATE;
            end
          end else begin
            // Control Internal
            start_vector_softmax          <= 1'b0;

            data_in_enable_vector_softmax <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_softmax_fsm_int <= STARTER_VECTOR_SOFTMAX_STATE;
        end
      endcase
    end
  end

  // OUTPUT CONTROL
  always @(posedge CLK or negedge RST) begin : c_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      C_OUT              <= ZERO_DATA;

      // Control Outputs
      READY              <= 1'b0;

      C_OUT_ENABLE       <= 1'b0;

      // Control Internal
      index_i_c_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_c_out_fsm_int)
        STARTER_C_OUT_STATE: begin  // STEP 0
          if (data_k_in_enable_int == 1'b1 && data_m_in_enable_int == 1'b1) begin
            // Control Internal
            index_i_c_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_c_out_fsm_int <= CLEAN_C_OUT_I_STATE;
          end

        end
        CLEAN_C_OUT_I_STATE: begin  // STEP 1
          // Control Outputs
          C_OUT_ENABLE             <= 1'b0;

          // FSM Control
          controller_c_out_fsm_int <= OUTPUT_C_OUT_I_STATE;

        end
        OUTPUT_C_OUT_I_STATE: begin  // STEP 2

          if (index_i_c_out_loop == SIZE_I_IN - ONE_CONTROL) begin
            // Data Outputs
            C_OUT                    <= vector_c_out_int[index_i_c_out_loop];

            // Control Outputs
            READY                    <= 1'b1;

            C_OUT_ENABLE             <= 1'b1;

            // Control Internal
            index_i_c_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_c_out_fsm_int <= STARTER_C_OUT_STATE;
          end else if (index_i_c_out_loop < SIZE_I_IN - ONE_CONTROL) begin
            // Data Outputs
            C_OUT                    <= vector_c_out_int[index_i_c_out_loop];

            // Control Outputs
            C_OUT_ENABLE             <= 1'b1;

            // Control Internal
            index_i_c_out_loop       <= index_i_c_out_loop + ONE_CONTROL;

            // FSM Control
            controller_c_out_fsm_int <= CLEAN_C_OUT_I_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_c_out_fsm_int <= STARTER_C_OUT_STATE;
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
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_float_multiplier),
    .READY(ready_vector_float_multiplier),

    .DATA_A_IN_ENABLE(data_a_in_enable_vector_float_multiplier),
    .DATA_B_IN_ENABLE(data_b_in_enable_vector_float_multiplier),

    .DATA_OUT_ENABLE(data_out_enable_vector_float_multiplier),

    // DATA
    .SIZE_IN  (size_in_vector_float_multiplier),
    .DATA_A_IN(data_a_in_vector_float_multiplier),
    .DATA_B_IN(data_b_in_vector_float_multiplier),
    .DATA_OUT (data_out_vector_float_multiplier)
  );

  // VECTOR EXPONENTIATOR
  accelerator_vector_exponentiator_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_exponentiator_function (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_exponentiator),
    .READY(ready_vector_exponentiator),

    .DATA_IN_ENABLE(data_in_enable_vector_exponentiator),

    .DATA_OUT_ENABLE(data_out_enable_vector_exponentiator),

    // DATA
    .SIZE_IN (size_in_vector_exponentiator),
    .DATA_IN (data_in_vector_exponentiator),
    .DATA_OUT(data_out_vector_exponentiator)
  );

  // VECTOR COSINE SIMILARITY
  accelerator_vector_cosine_similarity #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_cosine_similarity (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_cosine_similarity),
    .READY(ready_vector_cosine_similarity),

    .DATA_A_IN_ENABLE(data_a_in_enable_vector_cosine_similarity),
    .DATA_B_IN_ENABLE(data_b_in_enable_vector_cosine_similarity),

    .DATA_OUT_ENABLE(data_out_enable_vector_cosine_similarity),

    // DATA
    .LENGTH_IN(length_in_vector_cosine_similarity),
    .DATA_A_IN(data_a_in_vector_cosine_similarity),
    .DATA_B_IN(data_b_in_vector_cosine_similarity),
    .DATA_OUT (data_out_vector_cosine_similarity)
  );

  // VECTOR SOFTMAX
  accelerator_vector_softmax #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_softmax (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_softmax),
    .READY(ready_vector_softmax),

    .DATA_IN_ENABLE(data_in_enable_vector_softmax),

    .DATA_ENABLE(data_enable_vector_softmax),

    .DATA_OUT_ENABLE(data_out_enable_vector_softmax),

    // DATA
    .SIZE_IN(size_in_vector_softmax),

    .DATA_IN (data_in_vector_softmax),
    .DATA_OUT(data_out_vector_softmax)
  );

endmodule
