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

module accelerator_addressing #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input K_IN_I_ENABLE,
  input K_IN_K_ENABLE,

  input BETA_IN_ENABLE,

  input G_IN_ENABLE,

  input S_IN_I_ENABLE,
  input S_IN_J_ENABLE,

  input GAMMA_IN_ENABLE,

  output reg K_OUT_I_ENABLE,
  output reg K_OUT_K_ENABLE,

  output reg BETA_OUT_ENABLE,

  output reg G_OUT_ENABLE,

  output reg S_OUT_I_ENABLE,
  output reg S_OUT_J_ENABLE,

  output reg GAMMA_OUT_ENABLE,

  input M_IN_J_ENABLE,
  input M_IN_K_ENABLE,

  output reg M_OUT_J_ENABLE,
  output reg M_OUT_K_ENABLE,

  input W_IN_I_ENABLE,
  input W_IN_J_ENABLE,

  output wire W_OUT_I_ENABLE,
  output wire W_OUT_J_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_N_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,

  input [DATA_SIZE-1:0] K_IN,
  input [DATA_SIZE-1:0] BETA_IN,
  input [DATA_SIZE-1:0] G_IN,
  input [DATA_SIZE-1:0] S_IN,
  input [DATA_SIZE-1:0] GAMMA_IN,

  input [DATA_SIZE-1:0] M_IN,

  input      [DATA_SIZE-1:0] W_IN,
  output reg [DATA_SIZE-1:0] W_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // K_IN [R,W]
  // BETA_IN [R]
  // G_IN [R]
  // S_IN [R,N]
  // GAMMA_IN [R]

  // Outputs:
  // W_OUT [R,N]

  // States:
  // INPUT_R_STATE, CLEAN_IN_R_STATE
  // INPUT_N_STATE, CLEAN_IN_N_STATE
  // INPUT_W_STATE, CLEAN_IN_W_STATE

  // OUTPUT_R_STATE, CLEAN_OUT_R_STATE
  // OUTPUT_N_STATE, CLEAN_OUT_N_STATE

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STARTER_K_IN_STATE,
    INPUT_K_IN_I_STATE,
    INPUT_K_IN_K_STATE,
    CLEAN_K_IN_I_STATE,
    CLEAN_K_IN_K_STATE
  } controller_k_in_fsm;

  typedef enum logic [1:0] {
    STARTER_BETA_IN_STATE,
    INPUT_BETA_IN_I_STATE,
    CLEAN_BETA_IN_I_STATE
  } controller_beta_in_fsm;

  typedef enum logic [1:0] {
    STARTER_G_IN_STATE,
    INPUT_G_IN_I_STATE,
    CLEAN_G_IN_I_STATE
  } controller_g_in_fsm;

  typedef enum logic [2:0] {
    STARTER_S_IN_STATE,
    INPUT_S_IN_I_STATE,
    INPUT_S_IN_J_STATE,
    CLEAN_S_IN_I_STATE,
    CLEAN_S_IN_J_STATE
  } controller_s_in_fsm;

  typedef enum logic [1:0] {
    STARTER_GAMMA_IN_STATE,
    INPUT_GAMMA_IN_I_STATE,
    CLEAN_GAMMA_IN_I_STATE
  } controller_gamma_in_fsm;

  typedef enum logic [2:0] {
    STARTER_M_IN_STATE,
    INPUT_M_IN_J_STATE,
    INPUT_M_IN_K_STATE,
    CLEAN_M_IN_J_STATE,
    CLEAN_M_IN_K_STATE
  } controller_m_in_fsm;

  typedef enum logic [2:0] {
    STARTER_W_IN_STATE,
    INPUT_W_IN_I_STATE,
    INPUT_W_IN_J_STATE,
    CLEAN_W_IN_I_STATE,
    CLEAN_W_IN_J_STATE
  } controller_w_in_fsm;

  typedef enum logic [2:0] {
    STARTER_W_OUT_STATE,
    CLEAN_W_OUT_I_STATE,
    CLEAN_W_OUT_K_STATE,
    OUTPUT_W_OUT_I_STATE,
    OUTPUT_W_OUT_K_STATE
  } controller_w_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_k_in_fsm                        controller_k_in_fsm_int = STARTER_K_IN_STATE;
  controller_beta_in_fsm                     controller_beta_in_fsm_int = STARTER_BETA_IN_STATE;
  controller_g_in_fsm                        controller_g_in_fsm_int = STARTER_G_IN_STATE;
  controller_s_in_fsm                        controller_s_in_fsm_int = STARTER_S_IN_STATE;
  controller_gamma_in_fsm                    controller_gamma_in_fsm_int = STARTER_GAMMA_IN_STATE;

  controller_m_in_fsm                        controller_m_in_fsm_int = STARTER_M_IN_STATE;
  controller_w_in_fsm                        controller_w_in_fsm_int = STARTER_W_IN_STATE;

  controller_w_out_fsm                       controller_w_out_fsm_int = STARTER_W_OUT_STATE;

  // Buffer
  matrix_buffer                              matrix_k_in_int;
  vector_buffer                              vector_beta_in_int;
  vector_buffer                              vector_g_in_int;
  matrix_buffer                              matrix_s_in_int;
  vector_buffer                              vector_gamma_in_int;

  matrix_buffer                              matrix_m_in_int;
  matrix_buffer                              matrix_w_in_int;

  matrix_buffer                              matrix_w_out_int;

  // Control Internal
  reg                     [CONTROL_SIZE-1:0] index_i_k_in_loop;
  reg                     [CONTROL_SIZE-1:0] index_k_k_in_loop;

  reg                     [CONTROL_SIZE-1:0] index_i_beta_in_loop;

  reg                     [CONTROL_SIZE-1:0] index_i_g_in_loop;

  reg                     [CONTROL_SIZE-1:0] index_i_s_in_loop;
  reg                     [CONTROL_SIZE-1:0] index_j_s_in_loop;

  reg                     [CONTROL_SIZE-1:0] index_i_gamma_in_loop;

  reg                     [CONTROL_SIZE-1:0] index_j_m_in_loop;
  reg                     [CONTROL_SIZE-1:0] index_k_m_in_loop;

  reg                     [CONTROL_SIZE-1:0] index_i_w_in_loop;
  reg                     [CONTROL_SIZE-1:0] index_j_w_in_loop;

  reg                     [CONTROL_SIZE-1:0] index_i_w_out_loop;
  reg                     [CONTROL_SIZE-1:0] index_k_w_out_loop;

  reg                                        data_k_in_enable_int;
  reg                                        data_beta_in_enable_int;
  reg                                        data_g_in_enable_int;
  reg                                        data_s_in_enable_int;
  reg                                        data_gamma_in_enable_int;

  reg                                        data_m_in_enable_int;
  reg                                        data_w_in_enable_int;

  // VECTOR CONTENT BASED ADDRESSING
  // CONTROL
  reg                                        start_vector_content_based_addressing;
  wire                                       ready_vector_content_based_addressing;

  reg                                        k_in_enable_vector_content_based_addressing;

  wire                                       k_out_enable_vector_content_based_addressing;

  reg                                        m_in_i_enable_vector_content_based_addressing;
  reg                                        m_in_j_enable_vector_content_based_addressing;

  wire                                       m_out_i_enable_vector_content_based_addressing;
  wire                                       m_out_j_enable_vector_content_based_addressing;

  wire                                       c_out_enable_vector_content_based_addressing;

  // DATA
  reg                     [CONTROL_SIZE-1:0] size_i_in_vector_content_based_addressing;
  reg                     [CONTROL_SIZE-1:0] size_j_in_vector_content_based_addressing;

  reg                     [   DATA_SIZE-1:0] k_in_vector_content_based_addressing;
  reg                     [   DATA_SIZE-1:0] beta_in_vector_content_based_addressing;
  reg                     [   DATA_SIZE-1:0] m_in_vector_content_based_addressing;

  wire                    [   DATA_SIZE-1:0] c_out_vector_content_based_addressing;

  // MATRIX FLOAT ADDER
  // CONTROL
  reg                                        start_matrix_float_adder;
  wire                                       ready_matrix_float_adder;

  reg                                        operation_matrix_float_adder;

  reg                                        data_a_in_i_enable_matrix_float_adder;
  reg                                        data_a_in_j_enable_matrix_float_adder;
  reg                                        data_b_in_i_enable_matrix_float_adder;
  reg                                        data_b_in_j_enable_matrix_float_adder;

  wire                                       data_out_i_enable_matrix_float_adder;
  wire                                       data_out_j_enable_matrix_float_adder;

  // DATA
  reg                     [CONTROL_SIZE-1:0] size_i_in_matrix_float_adder;
  reg                     [CONTROL_SIZE-1:0] size_j_in_matrix_float_adder;
  reg                     [   DATA_SIZE-1:0] data_a_in_matrix_float_adder;
  reg                     [   DATA_SIZE-1:0] data_b_in_matrix_float_adder;

  wire                    [   DATA_SIZE-1:0] data_out_matrix_float_adder;
  wire                                       overflow_out_matrix_float_adder;

  // MATRIX FLOAT MULTIPLIER
  // CONTROL
  reg                                        start_matrix_float_multiplier;
  wire                                       ready_matrix_float_multiplier;

  reg                                        data_a_in_i_enable_matrix_float_multiplier;
  reg                                        data_a_in_j_enable_matrix_float_multiplier;
  reg                                        data_b_in_i_enable_matrix_float_multiplier;
  reg                                        data_b_in_j_enable_matrix_float_multiplier;

  wire                                       data_out_i_enable_matrix_float_multiplier;
  wire                                       data_out_j_enable_matrix_float_multiplier;

  // DATA
  reg                     [CONTROL_SIZE-1:0] size_i_in_matrix_float_multiplier;
  reg                     [CONTROL_SIZE-1:0] size_j_in_matrix_float_multiplier;
  reg                     [   DATA_SIZE-1:0] data_a_in_matrix_float_multiplier;
  reg                     [   DATA_SIZE-1:0] data_b_in_matrix_float_multiplier;

  wire                    [   DATA_SIZE-1:0] data_out_matrix_float_multiplier;
  wire                                       overflow_out_matrix_float_multiplier;

  // MATRIX FLOAT DIVIDER
  // CONTROL
  reg                                        start_matrix_float_divider;
  wire                                       ready_matrix_float_divider;

  reg                                        data_a_in_i_enable_matrix_float_divider;
  reg                                        data_a_in_j_enable_matrix_float_divider;
  reg                                        data_b_in_i_enable_matrix_float_divider;
  reg                                        data_b_in_j_enable_matrix_float_divider;

  wire                                       data_out_i_enable_matrix_float_divider;
  wire                                       data_out_j_enable_matrix_float_divider;

  // DATA
  reg                     [CONTROL_SIZE-1:0] size_i_in_matrix_float_divider;
  reg                     [CONTROL_SIZE-1:0] size_j_in_matrix_float_divider;
  reg                     [   DATA_SIZE-1:0] data_a_in_matrix_float_divider;
  reg                     [   DATA_SIZE-1:0] data_b_in_matrix_float_divider;

  wire                    [   DATA_SIZE-1:0] data_out_matrix_float_divider;
  wire                                       overflow_out_matrix_float_divider;

  // TRANSPOSE VECTOR PRODUCT
  // CONTROL
  reg                                        start_transpose_vector_product;
  wire                                       ready_transpose_vector_product;

  reg                                        data_a_in_enable_transpose_vector_product;
  reg                                        data_b_in_enable_transpose_vector_product;

  wire                                       data_enable_transpose_vector_product;

  wire                                       data_out_i_enable_transpose_vector_product;
  wire                                       data_out_j_enable_transpose_vector_product;

  // DATA
  reg                     [CONTROL_SIZE-1:0] size_a_in_transpose_vector_product;
  reg                     [CONTROL_SIZE-1:0] size_b_in_transpose_vector_product;

  reg                     [   DATA_SIZE-1:0] data_a_in_transpose_vector_product;
  reg                     [   DATA_SIZE-1:0] data_b_in_transpose_vector_product;
  wire                    [   DATA_SIZE-1:0] data_out_transpose_vector_product;

  // VECTOR CONVOLUTION
  // CONTROL
  reg                                        start_vector_convolution;
  wire                                       ready_vector_convolution;

  reg                                        data_a_in_enable_vector_convolution;
  reg                                        data_b_in_enable_vector_convolution;

  wire                                       data_out_enable_vector_convolution;

  // DATA
  reg                     [CONTROL_SIZE-1:0] length_in_vector_convolution;
  reg                     [   DATA_SIZE-1:0] data_a_in_vector_convolution;
  reg                     [   DATA_SIZE-1:0] data_b_in_vector_convolution;
  wire                    [   DATA_SIZE-1:0] data_out_vector_convolution;

  // VECTOR SUMMATION
  // CONTROL
  reg                                        start_vector_summation;
  wire                                       ready_vector_summation;

  reg                                        data_in_enable_length_vector_summation;
  reg                                        data_in_enable_vector_summation;

  wire                                       data_enable_length_vector_summation;
  wire                                       data_enable_vector_summation;

  wire                                       data_out_enable_vector_summation;

  // DATA
  reg                     [CONTROL_SIZE-1:0] size_in_vector_summation;
  reg                     [CONTROL_SIZE-1:0] length_in_vector_summation;
  reg                     [   DATA_SIZE-1:0] data_in_vector_summation;
  wire                    [   DATA_SIZE-1:0] data_out_vector_summation;

  // Resolve independent process drivers as in std_logic.
  reg                                        w_out_i_enable_w_in_driver;
  reg                                        w_out_i_enable_w_out_driver;
  assign W_OUT_I_ENABLE = w_out_i_enable_w_in_driver;
  assign W_OUT_I_ENABLE = w_out_i_enable_w_out_driver;
  reg w_out_j_enable_m_in_driver;
  reg w_out_j_enable_w_in_driver;
  reg w_out_j_enable_w_out_driver;
  assign W_OUT_J_ENABLE = w_out_j_enable_m_in_driver;
  assign W_OUT_J_ENABLE = w_out_j_enable_w_in_driver;
  assign W_OUT_J_ENABLE = w_out_j_enable_w_out_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // wc(t;i;j) = C(M(t;j;k),k(t;i;k),beta(t;i))

  // wg(t;i;j) = g(t;i)·wc(t;i;j) + (1 - g(t;i))·w(t-1;i;j)

  // w(t;i;j) = wg(t;i;j)*s(t;i;j)

  // w(t;i;j) = exponentiation(w(t;i;j),gamma(t;i)) / summation(exponentiation(w(t;i;j),gamma(t;i)))[j in 0 to N-1]

  // CONTROL
  always @(posedge CLK or negedge RST) begin : k_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      K_OUT_I_ENABLE       <= 1'b0;
      K_OUT_K_ENABLE       <= 1'b0;

      // Control Internal
      index_i_k_in_loop    <= ZERO_CONTROL;
      index_k_k_in_loop    <= ZERO_CONTROL;

      data_k_in_enable_int <= 1'b0;

    end else begin
      case (controller_k_in_fsm_int)
        STARTER_K_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            K_OUT_I_ENABLE          <= 1'b1;
            K_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_i_k_in_loop       <= ZERO_CONTROL;
            index_k_k_in_loop       <= ZERO_CONTROL;

            data_k_in_enable_int    <= 1'b0;

            // FSM Control
            controller_k_in_fsm_int <= INPUT_K_IN_I_STATE;
          end else begin
            // Control Outputs
            K_OUT_I_ENABLE <= 1'b0;
            K_OUT_K_ENABLE <= 1'b0;
          end

        end
        INPUT_K_IN_I_STATE: begin  // STEP 1

          if ((K_IN_I_ENABLE == 1'b1) && (K_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_k_in_int[matrix_index(index_i_k_in_loop, index_k_k_in_loop)] <= K_IN;

            // FSM Control
            controller_k_in_fsm_int                                             <= CLEAN_K_IN_K_STATE;
          end

          // Control Outputs
          K_OUT_I_ENABLE <= 1'b0;
          K_OUT_K_ENABLE <= 1'b0;

        end
        INPUT_K_IN_K_STATE: begin  // STEP 2

          if (K_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_k_in_int[matrix_index(index_i_k_in_loop, index_k_k_in_loop)] <= K_IN;

            // FSM Control
            if (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_k_in_fsm_int <= CLEAN_K_IN_I_STATE;
            end else begin
              controller_k_in_fsm_int <= CLEAN_K_IN_K_STATE;
            end
          end

          // Control Outputs
          K_OUT_K_ENABLE <= 1'b0;

        end
        CLEAN_K_IN_I_STATE: begin  // STEP 3

          if ((index_i_k_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            K_OUT_I_ENABLE          <= 1'b1;
            K_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_i_k_in_loop       <= ZERO_CONTROL;
            index_k_k_in_loop       <= ZERO_CONTROL;

            data_k_in_enable_int    <= 1'b1;

            // FSM Control
            controller_k_in_fsm_int <= STARTER_K_IN_STATE;
          end else if ((index_i_k_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            K_OUT_I_ENABLE          <= 1'b1;
            K_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_i_k_in_loop       <= index_i_k_in_loop + ONE_CONTROL;
            index_k_k_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= INPUT_K_IN_I_STATE;
          end

        end
        CLEAN_K_IN_K_STATE: begin  // STEP 4

          if (index_k_k_in_loop < SIZE_N_IN - ONE_CONTROL) begin
            // Control Outputs
            K_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_k_k_in_loop       <= index_k_k_in_loop + ONE_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= INPUT_K_IN_K_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_k_in_fsm_int <= STARTER_K_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : beta_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      BETA_OUT_ENABLE         <= 1'b0;

      // Control Internal
      index_i_beta_in_loop    <= ZERO_CONTROL;

      data_beta_in_enable_int <= 1'b0;

    end else begin
      case (controller_beta_in_fsm_int)
        STARTER_BETA_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            BETA_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_i_beta_in_loop       <= ZERO_CONTROL;

            data_beta_in_enable_int    <= 1'b0;

            // FSM Control
            controller_beta_in_fsm_int <= INPUT_BETA_IN_I_STATE;
          end else begin
            // Control Outputs
            BETA_OUT_ENABLE <= 1'b0;
          end

        end
        INPUT_BETA_IN_I_STATE: begin  // STEP 1

          if (BETA_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_beta_in_int[index_i_beta_in_loop] <= BETA_IN;

            // FSM Control
            controller_beta_in_fsm_int               <= CLEAN_BETA_IN_I_STATE;
          end

          // Control Outputs
          BETA_OUT_ENABLE <= 1'b0;

        end
        CLEAN_BETA_IN_I_STATE: begin  // STEP 2

          if (index_i_beta_in_loop == SIZE_R_IN - ONE_CONTROL) begin
            // Control Outputs
            BETA_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_i_beta_in_loop       <= ZERO_CONTROL;

            data_beta_in_enable_int    <= 1'b1;

            // FSM Control
            controller_beta_in_fsm_int <= STARTER_BETA_IN_STATE;
          end else if (index_i_beta_in_loop < SIZE_R_IN - ONE_CONTROL) begin
            // Control Outputs
            BETA_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_i_beta_in_loop       <= index_i_beta_in_loop + ONE_CONTROL;

            // FSM Control
            controller_beta_in_fsm_int <= INPUT_BETA_IN_I_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_beta_in_fsm_int <= STARTER_BETA_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : g_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      G_OUT_ENABLE         <= 1'b0;

      // Control Internal
      index_i_g_in_loop    <= ZERO_CONTROL;

      data_g_in_enable_int <= 1'b0;

    end else begin
      case (controller_g_in_fsm_int)
        STARTER_G_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            G_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_i_g_in_loop       <= ZERO_CONTROL;

            data_g_in_enable_int    <= 1'b0;

            // FSM Control
            controller_g_in_fsm_int <= INPUT_G_IN_I_STATE;
          end else begin
            // Control Outputs
            G_OUT_ENABLE <= 1'b0;
          end

        end
        INPUT_G_IN_I_STATE: begin  // STEP 1

          if (G_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_g_in_int[index_i_g_in_loop] <= G_IN;

            // FSM Control
            controller_g_in_fsm_int            <= CLEAN_G_IN_I_STATE;
          end

          // Control Outputs
          G_OUT_ENABLE <= 1'b0;

        end
        CLEAN_G_IN_I_STATE: begin  // STEP 2

          if (index_i_g_in_loop == SIZE_R_IN - ONE_CONTROL) begin
            // Control Outputs
            G_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_i_g_in_loop       <= ZERO_CONTROL;

            data_g_in_enable_int    <= 1'b1;

            // FSM Control
            controller_g_in_fsm_int <= STARTER_G_IN_STATE;
          end else if (index_i_g_in_loop < SIZE_R_IN - ONE_CONTROL) begin
            // Control Outputs
            G_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_i_g_in_loop       <= index_i_g_in_loop + ONE_CONTROL;

            // FSM Control
            controller_g_in_fsm_int <= INPUT_G_IN_I_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_g_in_fsm_int <= STARTER_G_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : s_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      S_OUT_I_ENABLE       <= 1'b0;
      S_OUT_J_ENABLE       <= 1'b0;

      // Control Internal
      index_i_s_in_loop    <= ZERO_CONTROL;
      index_j_s_in_loop    <= ZERO_CONTROL;

      data_s_in_enable_int <= 1'b0;

    end else begin
      case (controller_s_in_fsm_int)
        STARTER_S_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            S_OUT_I_ENABLE          <= 1'b1;
            S_OUT_J_ENABLE          <= 1'b1;

            // Control Internal
            index_i_s_in_loop       <= ZERO_CONTROL;
            index_j_s_in_loop       <= ZERO_CONTROL;

            data_s_in_enable_int    <= 1'b0;

            // FSM Control
            controller_s_in_fsm_int <= INPUT_S_IN_I_STATE;
          end else begin
            // Control Outputs
            S_OUT_I_ENABLE <= 1'b0;
            S_OUT_J_ENABLE <= 1'b0;
          end

        end
        INPUT_S_IN_I_STATE: begin  // STEP 1

          if ((S_IN_I_ENABLE == 1'b1) && (S_IN_J_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_s_in_int[matrix_index(index_i_s_in_loop, index_j_s_in_loop)] <= S_IN;

            // FSM Control
            controller_s_in_fsm_int                                             <= CLEAN_S_IN_J_STATE;
          end

          // Control Outputs
          S_OUT_I_ENABLE <= 1'b0;
          S_OUT_J_ENABLE <= 1'b0;

        end
        INPUT_S_IN_J_STATE: begin  // STEP 2

          if (S_IN_J_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_s_in_int[matrix_index(index_i_s_in_loop, index_j_s_in_loop)] <= S_IN;

            // FSM Control
            if (index_j_s_in_loop == SIZE_N_IN - ONE_CONTROL) begin
              controller_s_in_fsm_int <= CLEAN_S_IN_I_STATE;
            end else begin
              controller_s_in_fsm_int <= CLEAN_S_IN_J_STATE;
            end
          end

          // Control Outputs
          S_OUT_J_ENABLE <= 1'b0;

        end
        CLEAN_S_IN_I_STATE: begin  // STEP 3

          if ((index_i_s_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_j_s_in_loop == SIZE_N_IN - ONE_CONTROL)) begin
            // Control Outputs
            S_OUT_I_ENABLE          <= 1'b1;
            S_OUT_J_ENABLE          <= 1'b1;

            // Control Internal
            index_i_s_in_loop       <= ZERO_CONTROL;
            index_j_s_in_loop       <= ZERO_CONTROL;

            data_s_in_enable_int    <= 1'b1;

            // FSM Control
            controller_s_in_fsm_int <= STARTER_S_IN_STATE;
          end else if ((index_i_s_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_j_s_in_loop == SIZE_N_IN - ONE_CONTROL)) begin
            // Control Outputs
            S_OUT_I_ENABLE          <= 1'b1;
            S_OUT_J_ENABLE          <= 1'b1;

            // Control Internal
            index_i_s_in_loop       <= index_i_s_in_loop + ONE_CONTROL;
            index_j_s_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_s_in_fsm_int <= INPUT_S_IN_I_STATE;
          end

        end
        CLEAN_S_IN_J_STATE: begin  // STEP 4

          if (index_j_s_in_loop < SIZE_N_IN - ONE_CONTROL) begin
            // Control Outputs
            S_OUT_J_ENABLE          <= 1'b1;

            // Control Internal
            index_j_s_in_loop       <= index_j_s_in_loop + ONE_CONTROL;

            // FSM Control
            controller_s_in_fsm_int <= INPUT_S_IN_J_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_s_in_fsm_int <= STARTER_S_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : gamma_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      GAMMA_OUT_ENABLE         <= 1'b0;

      // Control Internal
      index_i_gamma_in_loop    <= ZERO_CONTROL;

      data_gamma_in_enable_int <= 1'b0;

    end else begin
      case (controller_gamma_in_fsm_int)
        STARTER_GAMMA_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            GAMMA_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_i_gamma_in_loop       <= ZERO_CONTROL;

            data_gamma_in_enable_int    <= 1'b0;

            // FSM Control
            controller_gamma_in_fsm_int <= INPUT_GAMMA_IN_I_STATE;
          end else begin
            // Control Outputs
            GAMMA_OUT_ENABLE <= 1'b0;
          end

        end
        INPUT_GAMMA_IN_I_STATE: begin  // STEP 1

          if (GAMMA_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_gamma_in_int[index_i_gamma_in_loop] <= GAMMA_IN;

            // FSM Control
            controller_gamma_in_fsm_int                <= CLEAN_GAMMA_IN_I_STATE;
          end

          // Control Outputs
          GAMMA_OUT_ENABLE <= 1'b0;

        end
        CLEAN_GAMMA_IN_I_STATE: begin  // STEP 2

          if (index_i_gamma_in_loop == SIZE_R_IN - ONE_CONTROL) begin
            // Control Outputs
            GAMMA_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_i_gamma_in_loop       <= ZERO_CONTROL;

            data_gamma_in_enable_int    <= 1'b1;

            // FSM Control
            controller_gamma_in_fsm_int <= STARTER_GAMMA_IN_STATE;
          end else if (index_i_gamma_in_loop < SIZE_R_IN - ONE_CONTROL) begin
            // Control Outputs
            GAMMA_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_i_gamma_in_loop       <= index_i_gamma_in_loop + ONE_CONTROL;

            // FSM Control
            controller_gamma_in_fsm_int <= INPUT_GAMMA_IN_I_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_gamma_in_fsm_int <= STARTER_GAMMA_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : m_in_fsm
    if (RST == 1'b0) begin
      M_OUT_J_ENABLE       <= 1'b0;
      M_OUT_K_ENABLE       <= 1'b0;

      // Control Internal
      index_j_m_in_loop    <= ZERO_CONTROL;
      index_k_m_in_loop    <= ZERO_CONTROL;

      data_m_in_enable_int <= 1'b0;

    end else begin
      case (controller_m_in_fsm_int)
        STARTER_M_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            M_OUT_J_ENABLE          <= 1'b1;
            M_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_j_m_in_loop       <= ZERO_CONTROL;
            index_k_m_in_loop       <= ZERO_CONTROL;

            data_m_in_enable_int    <= 1'b0;

            // FSM Control
            controller_m_in_fsm_int <= INPUT_M_IN_J_STATE;
          end else begin
            // Control Outputs
            M_OUT_J_ENABLE <= 1'b0;
            M_OUT_K_ENABLE <= 1'b0;
          end

        end
        INPUT_M_IN_J_STATE: begin  // STEP 1

          if ((M_IN_J_ENABLE == 1'b1) && (M_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_m_in_int[matrix_index(index_j_m_in_loop, index_k_m_in_loop)] <= M_IN;

            // FSM Control
            controller_m_in_fsm_int                                             <= CLEAN_M_IN_K_STATE;
          end

          // Control Outputs
          M_OUT_J_ENABLE <= 1'b0;
          M_OUT_K_ENABLE <= 1'b0;

        end
        INPUT_M_IN_K_STATE: begin  // STEP 2

          if (M_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_m_in_int[matrix_index(index_j_m_in_loop, index_k_m_in_loop)] <= M_IN;

            // FSM Control
            if (index_k_m_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_m_in_fsm_int <= CLEAN_M_IN_J_STATE;
            end else begin
              controller_m_in_fsm_int <= CLEAN_M_IN_K_STATE;
            end
          end

          // Control Outputs
          M_OUT_K_ENABLE             <= 1'b0;
          w_out_j_enable_m_in_driver <= 1'b0;

        end
        CLEAN_M_IN_J_STATE: begin  // STEP 3

          if ((index_j_m_in_loop == SIZE_N_IN - ONE_CONTROL) && (index_k_m_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            M_OUT_J_ENABLE          <= 1'b1;
            M_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_j_m_in_loop       <= ZERO_CONTROL;
            index_k_m_in_loop       <= ZERO_CONTROL;

            data_m_in_enable_int    <= 1'b1;

            // FSM Control
            controller_m_in_fsm_int <= STARTER_M_IN_STATE;
          end else if ((index_j_m_in_loop < SIZE_N_IN - ONE_CONTROL) && (index_k_m_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            M_OUT_J_ENABLE          <= 1'b1;
            M_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_j_m_in_loop       <= index_j_m_in_loop + ONE_CONTROL;
            index_k_m_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_m_in_fsm_int <= INPUT_M_IN_J_STATE;
          end

        end
        CLEAN_M_IN_K_STATE: begin  // STEP 4

          if (index_k_m_in_loop < SIZE_W_IN - ONE_CONTROL) begin
            // Control Outputs
            M_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_k_m_in_loop       <= index_k_m_in_loop + ONE_CONTROL;

            // FSM Control
            controller_m_in_fsm_int <= INPUT_M_IN_K_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_m_in_fsm_int <= STARTER_M_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : w_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      w_out_i_enable_w_in_driver <= 1'b0;
      w_out_j_enable_w_in_driver <= 1'b0;

      // Control Internal
      index_i_w_in_loop          <= ZERO_CONTROL;
      index_j_w_in_loop          <= ZERO_CONTROL;

      data_w_in_enable_int       <= 1'b0;

    end else begin
      case (controller_w_in_fsm_int)
        STARTER_W_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            w_out_i_enable_w_in_driver <= 1'b1;
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_i_w_in_loop          <= ZERO_CONTROL;
            index_j_w_in_loop          <= ZERO_CONTROL;

            data_w_in_enable_int       <= 1'b0;

            // FSM Control
            controller_w_in_fsm_int    <= INPUT_W_IN_I_STATE;
          end else begin
            // Control Outputs
            w_out_i_enable_w_in_driver <= 1'b0;
            w_out_j_enable_w_in_driver <= 1'b0;
          end

        end
        INPUT_W_IN_I_STATE: begin  // STEP 1

          if ((W_IN_I_ENABLE == 1'b1) && (W_IN_J_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_i_w_in_loop, index_j_w_in_loop)] <= W_IN;

            // FSM Control
            controller_w_in_fsm_int                                             <= CLEAN_W_IN_J_STATE;
          end

          // Control Outputs
          w_out_i_enable_w_in_driver <= 1'b0;
          w_out_j_enable_w_in_driver <= 1'b0;

        end
        INPUT_W_IN_J_STATE: begin  // STEP 2

          if (W_IN_J_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_i_w_in_loop, index_j_w_in_loop)] <= W_IN;

            // FSM Control
            if (index_j_w_in_loop == SIZE_N_IN - ONE_CONTROL) begin
              controller_w_in_fsm_int <= CLEAN_W_IN_I_STATE;
            end else begin
              controller_w_in_fsm_int <= CLEAN_W_IN_J_STATE;
            end
          end

          // Control Outputs
          w_out_j_enable_w_in_driver <= 1'b0;

        end
        CLEAN_W_IN_I_STATE: begin  // STEP 3

          if ((index_i_w_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_j_w_in_loop == SIZE_N_IN - ONE_CONTROL)) begin
            // Control Outputs
            w_out_i_enable_w_in_driver <= 1'b1;
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_i_w_in_loop          <= ZERO_CONTROL;
            index_j_w_in_loop          <= ZERO_CONTROL;

            data_w_in_enable_int       <= 1'b1;

            // FSM Control
            controller_w_in_fsm_int    <= STARTER_W_IN_STATE;
          end else if ((index_i_w_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_j_w_in_loop == SIZE_N_IN - ONE_CONTROL)) begin
            // Control Outputs
            w_out_i_enable_w_in_driver <= 1'b1;
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_i_w_in_loop          <= index_i_w_in_loop + ONE_CONTROL;
            index_j_w_in_loop          <= ZERO_CONTROL;

            // FSM Control
            controller_w_in_fsm_int    <= INPUT_W_IN_I_STATE;
          end

        end
        CLEAN_W_IN_J_STATE: begin  // STEP 4

          if (index_j_w_in_loop < SIZE_N_IN - ONE_CONTROL) begin
            // Control Outputs
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_j_w_in_loop          <= index_j_w_in_loop + ONE_CONTROL;

            // FSM Control
            controller_w_in_fsm_int    <= INPUT_W_IN_J_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_w_in_fsm_int <= STARTER_W_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : w_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      W_OUT                       <= ZERO_DATA;

      // Control Outputs
      READY                       <= 1'b0;

      w_out_i_enable_w_out_driver <= 1'b0;
      w_out_j_enable_w_out_driver <= 1'b0;

      // Control Internal
      index_i_w_out_loop          <= ZERO_CONTROL;
      index_k_w_out_loop          <= ZERO_CONTROL;

    end else begin
      case (controller_w_out_fsm_int)
        STARTER_W_OUT_STATE: begin  // STEP 0
          if (data_k_in_enable_int == 1'b1 && data_beta_in_enable_int == 1'b1 && data_g_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1 && data_gamma_in_enable_int == 1'b1 && data_m_in_enable_int == 1'b1 && data_w_in_enable_int == 1'b1) begin
            // Data Internal

            // Control Internal
            index_i_w_out_loop       <= ZERO_CONTROL;
            index_k_w_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= CLEAN_W_OUT_I_STATE;
          end

        end
        CLEAN_W_OUT_I_STATE: begin  // STEP 1
          // Control Outputs
          w_out_i_enable_w_out_driver <= 1'b0;
          w_out_j_enable_w_out_driver <= 1'b0;

          // FSM Control
          controller_w_out_fsm_int    <= OUTPUT_W_OUT_K_STATE;

        end
        CLEAN_W_OUT_K_STATE: begin  // STEP 2

          // Control Outputs
          w_out_j_enable_w_out_driver <= 1'b0;

          // FSM Control
          if (index_k_w_out_loop == SIZE_W_IN - ONE_CONTROL) begin
            controller_w_out_fsm_int <= OUTPUT_W_OUT_I_STATE;
          end else begin
            controller_w_out_fsm_int <= OUTPUT_W_OUT_K_STATE;
          end

        end
        OUTPUT_W_OUT_I_STATE: begin  // STEP 3

          if ((index_i_w_out_loop == SIZE_R_IN - ONE_CONTROL) && (index_k_w_out_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Data Outputs
            W_OUT                       <= matrix_w_out_int[matrix_index(index_i_w_out_loop, index_k_w_out_loop)];

            // Control Outputs
            READY                       <= 1'b1;

            w_out_i_enable_w_out_driver <= 1'b1;
            w_out_j_enable_w_out_driver <= 1'b1;

            // Control Internal
            index_i_w_out_loop          <= ZERO_CONTROL;
            index_k_w_out_loop          <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int    <= STARTER_W_OUT_STATE;
          end else if ((index_i_w_out_loop < SIZE_R_IN - ONE_CONTROL) && (index_k_w_out_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Data Outputs
            W_OUT                       <= matrix_w_out_int[matrix_index(index_i_w_out_loop, index_k_w_out_loop)];

            // Control Outputs
            w_out_i_enable_w_out_driver <= 1'b1;
            w_out_j_enable_w_out_driver <= 1'b1;

            // Control Internal
            index_i_w_out_loop          <= index_i_w_out_loop + ONE_CONTROL;
            index_k_w_out_loop          <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int    <= CLEAN_W_OUT_I_STATE;
          end

        end
        OUTPUT_W_OUT_K_STATE: begin  // STEP 4

          if (index_k_w_out_loop < SIZE_W_IN - ONE_CONTROL) begin
            // Data Outputs
            W_OUT                       <= matrix_w_out_int[matrix_index(index_i_w_out_loop, index_k_w_out_loop)];

            // Control Outputs
            w_out_j_enable_w_out_driver <= 1'b1;

            // Control Internal
            index_k_w_out_loop          <= index_k_w_out_loop + ONE_CONTROL;

            // FSM Control
            controller_w_out_fsm_int    <= CLEAN_W_OUT_K_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_w_out_fsm_int <= STARTER_W_OUT_STATE;
        end
      endcase
    end
  end

  // VECTOR CONTENT BASED ADDRESSING
  accelerator_content_based_addressing #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) content_based_addressing (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_content_based_addressing),
    .READY(ready_vector_content_based_addressing),

    .K_IN_ENABLE(k_in_enable_vector_content_based_addressing),

    .K_OUT_ENABLE(k_out_enable_vector_content_based_addressing),

    .M_IN_I_ENABLE(m_in_i_enable_vector_content_based_addressing),
    .M_IN_J_ENABLE(m_in_j_enable_vector_content_based_addressing),

    .M_OUT_I_ENABLE(m_out_i_enable_vector_content_based_addressing),
    .M_OUT_J_ENABLE(m_out_j_enable_vector_content_based_addressing),

    .C_OUT_ENABLE(c_out_enable_vector_content_based_addressing),

    // DATA
    .SIZE_I_IN(size_i_in_vector_content_based_addressing),
    .SIZE_J_IN(size_j_in_vector_content_based_addressing),

    .K_IN   (k_in_vector_content_based_addressing),
    .BETA_IN(beta_in_vector_content_based_addressing),
    .M_IN   (m_in_vector_content_based_addressing),

    .C_OUT(c_out_vector_content_based_addressing)
  );

  // MATRIX FLOAT ADDER
  accelerator_matrix_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_float_adder (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_matrix_float_adder),
    .READY(ready_matrix_float_adder),

    .OPERATION(operation_matrix_float_adder),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_matrix_float_adder),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_matrix_float_adder),
    .DATA_B_IN_I_ENABLE(data_b_in_i_enable_matrix_float_adder),
    .DATA_B_IN_J_ENABLE(data_b_in_j_enable_matrix_float_adder),

    .DATA_OUT_I_ENABLE(data_out_i_enable_matrix_float_adder),
    .DATA_OUT_J_ENABLE(data_out_j_enable_matrix_float_adder),

    // DATA
    .SIZE_I_IN(size_i_in_matrix_float_adder),
    .SIZE_J_IN(size_j_in_matrix_float_adder),
    .DATA_A_IN(data_a_in_matrix_float_adder),
    .DATA_B_IN(data_b_in_matrix_float_adder),

    .DATA_OUT    (data_out_matrix_float_adder),
    .OVERFLOW_OUT(overflow_out_matrix_float_adder)
  );

  // MATRIX FLOAT MULTIPLIER
  accelerator_matrix_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_float_multiplier (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_matrix_float_multiplier),
    .READY(ready_matrix_float_multiplier),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_matrix_float_multiplier),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_matrix_float_multiplier),
    .DATA_B_IN_I_ENABLE(data_b_in_i_enable_matrix_float_multiplier),
    .DATA_B_IN_J_ENABLE(data_b_in_j_enable_matrix_float_multiplier),

    .DATA_OUT_I_ENABLE(data_out_i_enable_matrix_float_multiplier),
    .DATA_OUT_J_ENABLE(data_out_j_enable_matrix_float_multiplier),

    // DATA
    .SIZE_I_IN(size_i_in_matrix_float_multiplier),
    .SIZE_J_IN(size_j_in_matrix_float_multiplier),
    .DATA_A_IN(data_a_in_matrix_float_multiplier),
    .DATA_B_IN(data_b_in_matrix_float_multiplier),

    .DATA_OUT    (data_out_matrix_float_multiplier),
    .OVERFLOW_OUT(overflow_out_matrix_float_multiplier)
  );

  // MATRIX FLOAT DIVIDER
  accelerator_matrix_float_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_float_divider (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_matrix_float_divider),
    .READY(ready_matrix_float_divider),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_matrix_float_divider),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_matrix_float_divider),
    .DATA_B_IN_I_ENABLE(data_b_in_i_enable_matrix_float_divider),
    .DATA_B_IN_J_ENABLE(data_b_in_j_enable_matrix_float_divider),

    .DATA_OUT_I_ENABLE(data_out_i_enable_matrix_float_divider),
    .DATA_OUT_J_ENABLE(data_out_j_enable_matrix_float_divider),

    // DATA
    .SIZE_I_IN(size_i_in_matrix_float_divider),
    .SIZE_J_IN(size_j_in_matrix_float_divider),
    .DATA_A_IN(data_a_in_matrix_float_divider),
    .DATA_B_IN(data_b_in_matrix_float_divider),

    .DATA_OUT    (data_out_matrix_float_divider),
    .OVERFLOW_OUT(overflow_out_matrix_float_divider)
  );

  // The unbound matrix power component has no drivers or consumers.

  // TRANSPOSE VECTOR PRODUCT
  accelerator_transpose_vector_product #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) transpose_vector_product (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_transpose_vector_product),
    .READY(ready_transpose_vector_product),

    .DATA_A_IN_ENABLE(data_a_in_enable_transpose_vector_product),
    .DATA_B_IN_ENABLE(data_b_in_enable_transpose_vector_product),

    .DATA_ENABLE(data_enable_transpose_vector_product),

    .DATA_OUT_I_ENABLE(data_out_i_enable_transpose_vector_product),
    .DATA_OUT_J_ENABLE(data_out_j_enable_transpose_vector_product),

    // DATA
    .SIZE_A_IN(size_a_in_transpose_vector_product),
    .SIZE_B_IN(size_b_in_transpose_vector_product),

    .DATA_A_IN(data_a_in_transpose_vector_product),
    .DATA_B_IN(data_b_in_transpose_vector_product),
    .DATA_OUT (data_out_transpose_vector_product)
  );

  // VECTOR CONVOLUTION
  accelerator_vector_convolution #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_convolution (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_convolution),
    .READY(ready_vector_convolution),

    .DATA_A_IN_ENABLE(data_a_in_enable_vector_convolution),
    .DATA_B_IN_ENABLE(data_b_in_enable_vector_convolution),

    .DATA_OUT_ENABLE(data_out_enable_vector_convolution),

    // DATA
    .LENGTH_IN(length_in_vector_convolution),
    .DATA_A_IN(data_a_in_vector_convolution),
    .DATA_B_IN(data_b_in_vector_convolution),
    .DATA_OUT (data_out_vector_convolution)
  );

  // VECTOR SUMMATION
  accelerator_vector_summation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_summation (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_summation),
    .READY(ready_vector_summation),

    .DATA_IN_LENGTH_ENABLE(data_in_enable_length_vector_summation),
    .DATA_IN_ENABLE       (data_in_enable_vector_summation),

    .DATA_LENGTH_ENABLE(data_enable_length_vector_summation),
    .DATA_ENABLE       (data_enable_vector_summation),

    .DATA_OUT_ENABLE(data_out_enable_vector_summation),

    // DATA
    .SIZE_IN  (size_in_vector_summation),
    .LENGTH_IN(length_in_vector_summation),
    .DATA_IN  (data_in_vector_summation),
    .DATA_OUT (data_out_vector_summation)
  );

endmodule
