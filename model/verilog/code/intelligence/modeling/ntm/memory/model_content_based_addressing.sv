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

module model_content_based_addressing #(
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

  typedef enum logic [1:0] {
    STARTER_C_OUT_STATE,
    CLEAN_C_OUT_I_STATE,
    OUTPUT_C_OUT_I_STATE
  } controller_c_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_k_in_fsm                     controller_k_in_fsm_int = STARTER_K_IN_STATE;
  controller_m_in_fsm                     controller_m_in_fsm_int = STARTER_M_IN_STATE;

  controller_c_out_fsm                    controller_c_out_fsm_int = STARTER_C_OUT_STATE;

  // Buffer
  vector_buffer                           vector_k_in_int;
  matrix_buffer                           matrix_m_in_int;

  vector_buffer                           vector_c_out_int;

  // Control Internal
  reg                  [CONTROL_SIZE-1:0] index_j_k_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_i_m_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_j_m_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_i_c_out_loop;

  reg                                     data_k_in_enable_int;
  reg                                     data_m_in_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // C(M[i,·],k,beta)[i] = softmax(exponentiation(cosine_similarity(k,M[i,·])·beta))[i]

  // CONTROL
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
            vector_c_out_int         <= function_model_vector_content_based_addressing(SIZE_I_IN, SIZE_J_IN, vector_k_in_int, BETA_IN, matrix_m_in_int);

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

endmodule
