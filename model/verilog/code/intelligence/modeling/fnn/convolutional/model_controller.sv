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

module model_controller #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input W_IN_L_ENABLE,
  input W_IN_X_ENABLE,

  output reg W_OUT_L_ENABLE,
  output reg W_OUT_X_ENABLE,

  input K_IN_I_ENABLE,
  input K_IN_L_ENABLE,
  input K_IN_K_ENABLE,

  output reg K_OUT_I_ENABLE,
  output reg K_OUT_L_ENABLE,
  output reg K_OUT_K_ENABLE,

  input D_IN_I_ENABLE,
  input D_IN_L_ENABLE,
  input D_IN_M_ENABLE,

  output reg D_OUT_I_ENABLE,
  output reg D_OUT_L_ENABLE,
  output reg D_OUT_M_ENABLE,

  input U_IN_L_ENABLE,
  input U_IN_P_ENABLE,

  output reg U_OUT_L_ENABLE,
  output reg U_OUT_P_ENABLE,

  input V_IN_L_ENABLE,
  input V_IN_S_ENABLE,

  output reg V_OUT_L_ENABLE,
  output reg V_OUT_S_ENABLE,

  input B_IN_ENABLE,

  output reg B_OUT_ENABLE,

  input X_IN_ENABLE,

  output reg X_OUT_ENABLE,

  input R_IN_I_ENABLE,
  input R_IN_K_ENABLE,

  output reg R_OUT_I_ENABLE,
  output reg R_OUT_K_ENABLE,

  input RHO_IN_I_ENABLE,
  input RHO_IN_M_ENABLE,

  output reg RHO_OUT_I_ENABLE,
  output reg RHO_OUT_M_ENABLE,

  input XI_IN_ENABLE,

  output reg XI_OUT_ENABLE,

  input H_IN_ENABLE,

  output reg H_OUT_ENABLE,

  output reg H_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_X_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_S_IN,
  input [CONTROL_SIZE-1:0] SIZE_M_IN,

  input [DATA_SIZE-1:0] W_IN,
  input [DATA_SIZE-1:0] D_IN,
  input [DATA_SIZE-1:0] K_IN,
  input [DATA_SIZE-1:0] U_IN,
  input [DATA_SIZE-1:0] V_IN,
  input [DATA_SIZE-1:0] B_IN,

  input [DATA_SIZE-1:0] X_IN,
  input [DATA_SIZE-1:0] R_IN,
  input [DATA_SIZE-1:0] RHO_IN,
  input [DATA_SIZE-1:0] XI_IN,
  input [DATA_SIZE-1:0] H_IN,

  output reg [DATA_SIZE-1:0] H_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_fnn_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // W_IN [L,X],   X_IN   [X]
  // K_IN [R,L,W], R_IN   [R,W]
  // D_IN [R,L,M], RHO_IN [R,M]
  // V_IN [L,S],   XI_IN  [S]
  // U_IN [L,L],   H_IN   [L]
  // B_IN [L]

  // Outputs:
  // H_OUT [L]

  // States:
  // INPUT_R_STATE, CLEAN_IN_R_STATE
  // INPUT_L_STATE, CLEAN_IN_L_STATE
  // INPUT_M_STATE, CLEAN_IN_M_STATE
  // INPUT_P_STATE, CLEAN_IN_P_STATE
  // INPUT_S_STATE, CLEAN_IN_S_STATE
  // INPUT_W_STATE, CLEAN_IN_W_STATE
  // INPUT_X_STATE, CLEAN_IN_X_STATE

  // OUTPUT_L_STATE, CLEAN_OUT_L_STATE

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STARTER_W_IN_STATE,
    INPUT_W_IN_L_STATE,
    INPUT_W_IN_X_STATE,
    CLEAN_W_IN_L_STATE,
    CLEAN_W_IN_X_STATE
  } controller_w_in_fsm;

  typedef enum logic [2:0] {
    STARTER_K_IN_STATE,
    INPUT_K_IN_I_STATE,
    INPUT_K_IN_L_STATE,
    INPUT_K_IN_K_STATE,
    CLEAN_K_IN_I_STATE,
    CLEAN_K_IN_L_STATE,
    CLEAN_K_IN_K_STATE
  } controller_k_in_fsm;

  typedef enum logic [2:0] {
    STARTER_U_IN_STATE,
    INPUT_U_IN_L_STATE,
    INPUT_U_IN_P_STATE,
    CLEAN_U_IN_L_STATE,
    CLEAN_U_IN_P_STATE
  } controller_u_in_fsm;

  typedef enum logic [2:0] {
    STARTER_V_IN_STATE,
    INPUT_V_IN_L_STATE,
    INPUT_V_IN_S_STATE,
    CLEAN_V_IN_L_STATE,
    CLEAN_V_IN_S_STATE
  } controller_v_in_fsm;

  typedef enum logic [2:0] {
    STARTER_D_IN_STATE,
    INPUT_D_IN_I_STATE,
    INPUT_D_IN_L_STATE,
    INPUT_D_IN_M_STATE,
    CLEAN_D_IN_I_STATE,
    CLEAN_D_IN_L_STATE,
    CLEAN_D_IN_M_STATE
  } controller_d_in_fsm;

  typedef enum logic [1:0] {
    STARTER_B_IN_STATE,
    INPUT_B_IN_L_STATE,
    CLEAN_B_IN_L_STATE
  } controller_b_in_fsm;

  typedef enum logic [1:0] {
    STARTER_X_IN_STATE,
    INPUT_X_IN_X_STATE,
    CLEAN_X_IN_X_STATE
  } controller_x_in_fsm;

  typedef enum logic [2:0] {
    STARTER_R_IN_STATE,
    INPUT_R_IN_I_STATE,
    INPUT_R_IN_K_STATE,
    CLEAN_R_IN_I_STATE,
    CLEAN_R_IN_K_STATE
  } controller_r_in_fsm;

  typedef enum logic [2:0] {
    STARTER_RHO_IN_STATE,
    INPUT_RHO_IN_I_STATE,
    INPUT_RHO_IN_M_STATE,
    CLEAN_RHO_IN_I_STATE,
    CLEAN_RHO_IN_M_STATE
  } controller_rho_in_fsm;

  typedef enum logic [1:0] {
    STARTER_XI_IN_STATE,
    INPUT_XI_IN_S_STATE,
    CLEAN_XI_IN_S_STATE
  } controller_xi_in_fsm;

  typedef enum logic [1:0] {
    STARTER_H_IN_STATE,
    CLEAN_H_IN_L_STATE,
    INPUT_H_IN_L_STATE
  } controller_h_in_fsm;

  typedef enum logic [1:0] {
    STARTER_H_OUT_STATE,
    CLEAN_H_OUT_L_STATE,
    OUTPUT_H_OUT_L_STATE
  } controller_h_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_w_in_fsm                      controller_w_in_fsm_int = STARTER_W_IN_STATE;
  controller_k_in_fsm                      controller_k_in_fsm_int = STARTER_K_IN_STATE;
  controller_u_in_fsm                      controller_u_in_fsm_int = STARTER_U_IN_STATE;
  controller_v_in_fsm                      controller_v_in_fsm_int = STARTER_V_IN_STATE;
  controller_d_in_fsm                      controller_d_in_fsm_int = STARTER_D_IN_STATE;
  controller_b_in_fsm                      controller_b_in_fsm_int = STARTER_B_IN_STATE;

  controller_x_in_fsm                      controller_x_in_fsm_int = STARTER_X_IN_STATE;
  controller_r_in_fsm                      controller_r_in_fsm_int = STARTER_R_IN_STATE;
  controller_xi_in_fsm                     controller_xi_in_fsm_int = STARTER_XI_IN_STATE;
  controller_rho_in_fsm                    controller_rho_in_fsm_int = STARTER_RHO_IN_STATE;
  controller_h_in_fsm                      controller_h_in_fsm_int = STARTER_H_IN_STATE;

  controller_h_out_fsm                     controller_h_out_fsm_int = STARTER_H_OUT_STATE;

  // Buffer
  matrix_buffer                            matrix_w_in_int;
  tensor_buffer                            tensor_k_in_int;
  matrix_buffer                            matrix_u_in_int;
  matrix_buffer                            matrix_v_in_int;
  tensor_buffer                            tensor_d_in_int;
  vector_buffer                            vector_b_in_int;

  vector_buffer                            vector_x_in_int;
  matrix_buffer                            matrix_r_in_int;
  vector_buffer                            vector_xi_in_int;
  matrix_buffer                            matrix_rho_in_int;
  vector_buffer                            vector_h_in_int;

  vector_buffer                            vector_h_out_int;

  // Control Internal
  reg                   [CONTROL_SIZE-1:0] index_l_w_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_x_w_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_i_k_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_l_k_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_k_k_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_l_u_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_p_u_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_l_v_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_s_v_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_i_d_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_l_d_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_m_d_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_l_b_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_x_x_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_i_r_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_k_r_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_i_rho_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_m_rho_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_s_xi_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_l_h_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_l_h_out_loop;

  reg                                      data_w_in_enable_int;
  reg                                      data_k_in_enable_int;
  reg                                      data_u_in_enable_int;
  reg                                      data_v_in_enable_int;
  reg                                      data_d_in_enable_int;
  reg                                      data_b_in_enable_int;

  reg                                      data_x_in_enable_int;
  reg                                      data_r_in_enable_int;
  reg                                      data_xi_in_enable_int;
  reg                                      data_rho_in_enable_int;
  reg                                      data_h_in_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // CONTROL
  always @(posedge CLK or negedge RST) begin : w_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      W_OUT_L_ENABLE       <= 1'b0;
      W_OUT_X_ENABLE       <= 1'b0;

      // Control Internal
      index_l_w_in_loop    <= ZERO_CONTROL;
      index_x_w_in_loop    <= ZERO_CONTROL;

      data_w_in_enable_int <= 1'b0;

    end else begin

      case (controller_w_in_fsm_int)
        STARTER_W_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            W_OUT_L_ENABLE          <= 1'b1;
            W_OUT_X_ENABLE          <= 1'b1;

            // Control Internal
            index_l_w_in_loop       <= ZERO_CONTROL;
            index_x_w_in_loop       <= ZERO_CONTROL;

            data_w_in_enable_int    <= 1'b0;

            // FSM Control
            controller_w_in_fsm_int <= INPUT_W_IN_L_STATE;
          end else begin
            // Control Outputs
            W_OUT_L_ENABLE <= 1'b0;
            W_OUT_X_ENABLE <= 1'b0;
          end

        end
        INPUT_W_IN_L_STATE: begin  // STEP 1

          if ((W_IN_L_ENABLE == 1'b1) && (W_IN_X_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_l_w_in_loop, index_x_w_in_loop)] <= W_IN;

            // FSM Control
            controller_w_in_fsm_int                                             <= CLEAN_W_IN_X_STATE;
          end

          // Control Outputs
          W_OUT_L_ENABLE <= 1'b0;
          W_OUT_X_ENABLE <= 1'b0;

        end
        INPUT_W_IN_X_STATE: begin  // STEP 2

          if (W_IN_X_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_l_w_in_loop, index_x_w_in_loop)] <= W_IN;

            // FSM Control
            if (index_x_w_in_loop == SIZE_X_IN - ONE_CONTROL) begin
              controller_w_in_fsm_int <= CLEAN_W_IN_L_STATE;
            end else begin
              controller_w_in_fsm_int <= CLEAN_W_IN_X_STATE;
            end
          end

          // Control Outputs
          W_OUT_X_ENABLE <= 1'b0;

        end
        CLEAN_W_IN_L_STATE: begin  // STEP 3

          if ((index_l_w_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_x_w_in_loop == SIZE_X_IN - ONE_CONTROL)) begin
            // Control Outputs
            W_OUT_L_ENABLE          <= 1'b1;
            W_OUT_X_ENABLE          <= 1'b1;

            // Control Internal
            index_l_w_in_loop       <= ZERO_CONTROL;
            index_x_w_in_loop       <= ZERO_CONTROL;

            data_w_in_enable_int    <= 1'b1;

            // FSM Control
            controller_w_in_fsm_int <= STARTER_W_IN_STATE;
          end else if ((index_l_w_in_loop < SIZE_L_IN - ONE_CONTROL) && (index_x_w_in_loop == SIZE_X_IN - ONE_CONTROL)) begin
            // Control Outputs
            W_OUT_L_ENABLE          <= 1'b1;
            W_OUT_X_ENABLE          <= 1'b1;

            // Control Internal
            index_l_w_in_loop       <= index_l_w_in_loop + ONE_CONTROL;
            index_x_w_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= INPUT_W_IN_L_STATE;
          end

        end
        CLEAN_W_IN_X_STATE: begin  // STEP 4

          if (index_x_w_in_loop < SIZE_X_IN - ONE_CONTROL) begin
            // Control Outputs
            W_OUT_X_ENABLE          <= 1'b1;

            // Control Internal
            index_x_w_in_loop       <= index_x_w_in_loop + ONE_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= INPUT_W_IN_X_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_w_in_fsm_int <= STARTER_W_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : k_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      K_OUT_I_ENABLE       <= 1'b0;
      K_OUT_L_ENABLE       <= 1'b0;
      K_OUT_K_ENABLE       <= 1'b0;

      // Control Internal
      index_i_k_in_loop    <= ZERO_CONTROL;
      index_l_k_in_loop    <= ZERO_CONTROL;
      index_k_k_in_loop    <= ZERO_CONTROL;

      data_k_in_enable_int <= 1'b0;

    end else begin

      case (controller_k_in_fsm_int)
        STARTER_K_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            K_OUT_I_ENABLE          <= 1'b1;
            K_OUT_L_ENABLE          <= 1'b1;
            K_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_i_k_in_loop       <= ZERO_CONTROL;
            index_l_k_in_loop       <= ZERO_CONTROL;
            index_k_k_in_loop       <= ZERO_CONTROL;

            data_k_in_enable_int    <= 1'b0;

            // FSM Control
            controller_k_in_fsm_int <= INPUT_K_IN_I_STATE;
          end else begin
            // Control Outputs
            K_OUT_I_ENABLE <= 1'b0;
            K_OUT_L_ENABLE <= 1'b0;
            K_OUT_K_ENABLE <= 1'b0;
          end

        end
        INPUT_K_IN_I_STATE: begin  // STEP 1

          if ((K_IN_I_ENABLE == 1'b1) && (K_IN_L_ENABLE == 1'b1) && (K_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_k_in_int[tensor_index(index_i_k_in_loop, index_l_k_in_loop, index_k_k_in_loop)] <= K_IN;

            // FSM Control
            controller_k_in_fsm_int                                                                <= CLEAN_K_IN_K_STATE;
          end

          // Control Outputs
          K_OUT_I_ENABLE <= 1'b0;
          K_OUT_L_ENABLE <= 1'b0;
          K_OUT_K_ENABLE <= 1'b0;

        end
        INPUT_K_IN_L_STATE: begin  // STEP 2

          if ((K_IN_L_ENABLE == 1'b1) && (K_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_k_in_int[tensor_index(index_i_k_in_loop, index_l_k_in_loop, index_k_k_in_loop)] <= K_IN;

            // FSM Control
            if (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_k_in_fsm_int <= CLEAN_K_IN_L_STATE;
            end else begin
              controller_k_in_fsm_int <= CLEAN_K_IN_K_STATE;
            end
          end

          // Control Outputs
          K_OUT_L_ENABLE <= 1'b0;
          K_OUT_K_ENABLE <= 1'b0;

        end
        INPUT_K_IN_K_STATE: begin  // STEP 3

          if (K_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_k_in_int[tensor_index(index_i_k_in_loop, index_l_k_in_loop, index_k_k_in_loop)] <= K_IN;

            // FSM Control
            if ((index_l_k_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
              controller_k_in_fsm_int <= CLEAN_K_IN_I_STATE;
            end else if (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_k_in_fsm_int <= CLEAN_K_IN_L_STATE;
            end else begin
              controller_k_in_fsm_int <= CLEAN_K_IN_K_STATE;
            end
          end

          // Control Outputs
          K_OUT_K_ENABLE <= 1'b0;

        end
        CLEAN_K_IN_I_STATE: begin  // STEP 3

          if ((index_i_k_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_l_k_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            K_OUT_I_ENABLE          <= 1'b1;
            K_OUT_L_ENABLE          <= 1'b1;
            K_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_i_k_in_loop       <= ZERO_CONTROL;
            index_l_k_in_loop       <= ZERO_CONTROL;
            index_k_k_in_loop       <= ZERO_CONTROL;

            data_k_in_enable_int    <= 1'b1;

            // FSM Control
            controller_k_in_fsm_int <= STARTER_K_IN_STATE;
          end else if ((index_i_k_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_l_k_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            K_OUT_I_ENABLE          <= 1'b1;
            K_OUT_L_ENABLE          <= 1'b1;
            K_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_i_k_in_loop       <= index_i_k_in_loop + ONE_CONTROL;
            index_l_k_in_loop       <= ZERO_CONTROL;
            index_k_k_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= INPUT_K_IN_I_STATE;
          end

        end
        CLEAN_K_IN_L_STATE: begin  // STEP 3

          if ((index_l_k_in_loop < SIZE_L_IN - ONE_CONTROL) && (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            K_OUT_L_ENABLE          <= 1'b1;
            K_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_l_k_in_loop       <= index_l_k_in_loop + ONE_CONTROL;
            index_k_k_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= INPUT_K_IN_L_STATE;
          end

        end
        CLEAN_K_IN_K_STATE: begin  // STEP 4

          if (index_k_k_in_loop < SIZE_W_IN - ONE_CONTROL) begin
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

  always @(posedge CLK or negedge RST) begin : u_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      U_OUT_L_ENABLE       <= 1'b0;
      U_OUT_P_ENABLE       <= 1'b0;

      // Control Internal
      index_l_u_in_loop    <= ZERO_CONTROL;
      index_p_u_in_loop    <= ZERO_CONTROL;

      data_u_in_enable_int <= 1'b0;

    end else begin

      case (controller_u_in_fsm_int)
        STARTER_U_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            U_OUT_L_ENABLE          <= 1'b1;
            U_OUT_P_ENABLE          <= 1'b1;

            // Control Internal
            index_l_u_in_loop       <= ZERO_CONTROL;
            index_p_u_in_loop       <= ZERO_CONTROL;

            data_u_in_enable_int    <= 1'b0;

            // FSM Control
            controller_u_in_fsm_int <= INPUT_U_IN_L_STATE;
          end else begin
            // Control Outputs
            U_OUT_L_ENABLE <= 1'b0;
            U_OUT_P_ENABLE <= 1'b0;
          end

        end
        INPUT_U_IN_L_STATE: begin  // STEP 1

          if ((U_IN_L_ENABLE == 1'b1) && (U_IN_P_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_u_in_int[matrix_index(index_l_u_in_loop, index_p_u_in_loop)] <= U_IN;

            // FSM Control
            controller_u_in_fsm_int                                             <= CLEAN_U_IN_P_STATE;
          end

          // Control Outputs
          U_OUT_L_ENABLE <= 1'b0;
          U_OUT_P_ENABLE <= 1'b0;

        end
        INPUT_U_IN_P_STATE: begin  // STEP 2

          if (U_IN_P_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_u_in_int[matrix_index(index_l_u_in_loop, index_p_u_in_loop)] <= U_IN;

            // FSM Control
            if (index_p_u_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_u_in_fsm_int <= CLEAN_U_IN_L_STATE;
            end else begin
              controller_u_in_fsm_int <= CLEAN_U_IN_P_STATE;
            end
          end

          // Control Outputs
          U_OUT_P_ENABLE <= 1'b0;

        end
        CLEAN_U_IN_L_STATE: begin  // STEP 3

          if ((index_l_u_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_p_u_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            U_OUT_L_ENABLE          <= 1'b1;
            U_OUT_P_ENABLE          <= 1'b1;

            // Control Internal
            index_l_u_in_loop       <= ZERO_CONTROL;
            index_p_u_in_loop       <= ZERO_CONTROL;

            data_u_in_enable_int    <= 1'b1;

            // FSM Control
            controller_u_in_fsm_int <= STARTER_U_IN_STATE;
          end else if ((index_l_u_in_loop < SIZE_L_IN - ONE_CONTROL) && (index_p_u_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            U_OUT_L_ENABLE          <= 1'b1;
            U_OUT_P_ENABLE          <= 1'b1;

            // Control Internal
            index_l_u_in_loop       <= index_l_u_in_loop + ONE_CONTROL;
            index_p_u_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_u_in_fsm_int <= INPUT_U_IN_L_STATE;
          end

        end
        CLEAN_U_IN_P_STATE: begin  // STEP 4

          if (index_p_u_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            U_OUT_P_ENABLE          <= 1'b1;

            // Control Internal
            index_p_u_in_loop       <= index_p_u_in_loop + ONE_CONTROL;

            // FSM Control
            controller_u_in_fsm_int <= INPUT_U_IN_P_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_u_in_fsm_int <= STARTER_U_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : v_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      V_OUT_L_ENABLE       <= 1'b0;
      V_OUT_S_ENABLE       <= 1'b0;

      // Control Internal
      index_l_v_in_loop    <= ZERO_CONTROL;
      index_s_v_in_loop    <= ZERO_CONTROL;

      data_v_in_enable_int <= 1'b0;

    end else begin

      case (controller_v_in_fsm_int)
        STARTER_V_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            V_OUT_L_ENABLE          <= 1'b1;
            V_OUT_S_ENABLE          <= 1'b1;

            // Control Internal
            index_l_v_in_loop       <= ZERO_CONTROL;
            index_s_v_in_loop       <= ZERO_CONTROL;

            data_v_in_enable_int    <= 1'b0;

            // FSM Control
            controller_v_in_fsm_int <= INPUT_V_IN_L_STATE;
          end else begin
            // Control Outputs
            V_OUT_L_ENABLE <= 1'b0;
            V_OUT_S_ENABLE <= 1'b0;
          end

        end
        INPUT_V_IN_L_STATE: begin  // STEP 1

          if ((V_IN_L_ENABLE == 1'b1) && (V_IN_S_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_v_in_int[matrix_index(index_l_v_in_loop, index_s_v_in_loop)] <= V_IN;

            // FSM Control
            controller_v_in_fsm_int                                             <= CLEAN_V_IN_S_STATE;
          end

          // Control Outputs
          V_OUT_L_ENABLE <= 1'b0;
          V_OUT_S_ENABLE <= 1'b0;

        end
        INPUT_V_IN_S_STATE: begin  // STEP 2

          if (V_IN_S_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_v_in_int[matrix_index(index_l_v_in_loop, index_s_v_in_loop)] <= V_IN;

            // FSM Control
            if (index_s_v_in_loop == SIZE_S_IN - ONE_CONTROL) begin
              controller_v_in_fsm_int <= CLEAN_V_IN_L_STATE;
            end else begin
              controller_v_in_fsm_int <= CLEAN_V_IN_S_STATE;
            end
          end

          // Control Outputs
          V_OUT_S_ENABLE <= 1'b0;

        end
        CLEAN_V_IN_L_STATE: begin  // STEP 3

          if ((index_l_v_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_s_v_in_loop == SIZE_S_IN - ONE_CONTROL)) begin
            // Control Outputs
            V_OUT_L_ENABLE          <= 1'b1;
            V_OUT_S_ENABLE          <= 1'b1;

            // Control Internal
            index_l_v_in_loop       <= ZERO_CONTROL;
            index_s_v_in_loop       <= ZERO_CONTROL;

            data_v_in_enable_int    <= 1'b1;

            // FSM Control
            controller_v_in_fsm_int <= STARTER_V_IN_STATE;
          end else if ((index_l_v_in_loop < SIZE_L_IN - ONE_CONTROL) && (index_s_v_in_loop == SIZE_S_IN - ONE_CONTROL)) begin
            // Control Outputs
            V_OUT_L_ENABLE          <= 1'b1;
            V_OUT_S_ENABLE          <= 1'b1;

            // Control Internal
            index_l_v_in_loop       <= index_l_v_in_loop + ONE_CONTROL;
            index_s_v_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_v_in_fsm_int <= INPUT_V_IN_L_STATE;
          end

        end
        CLEAN_V_IN_S_STATE: begin  // STEP 4

          if (index_s_v_in_loop < SIZE_S_IN - ONE_CONTROL) begin
            // Control Outputs
            V_OUT_S_ENABLE          <= 1'b1;

            // Control Internal
            index_s_v_in_loop       <= index_s_v_in_loop + ONE_CONTROL;

            // FSM Control
            controller_v_in_fsm_int <= INPUT_V_IN_S_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_v_in_fsm_int <= STARTER_V_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : d_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      D_OUT_I_ENABLE       <= 1'b0;
      D_OUT_L_ENABLE       <= 1'b0;
      D_OUT_M_ENABLE       <= 1'b0;

      // Control Internal
      index_i_d_in_loop    <= ZERO_CONTROL;
      index_l_d_in_loop    <= ZERO_CONTROL;
      index_m_d_in_loop    <= ZERO_CONTROL;

      data_d_in_enable_int <= 1'b0;

    end else begin

      case (controller_d_in_fsm_int)
        STARTER_D_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            D_OUT_I_ENABLE          <= 1'b1;
            D_OUT_L_ENABLE          <= 1'b1;
            D_OUT_M_ENABLE          <= 1'b1;

            // Control Internal
            index_i_d_in_loop       <= ZERO_CONTROL;
            index_l_d_in_loop       <= ZERO_CONTROL;
            index_m_d_in_loop       <= ZERO_CONTROL;

            data_d_in_enable_int    <= 1'b0;

            // FSM Control
            controller_d_in_fsm_int <= INPUT_D_IN_I_STATE;
          end else begin
            // Control Outputs
            D_OUT_I_ENABLE <= 1'b0;
            D_OUT_L_ENABLE <= 1'b0;
            D_OUT_M_ENABLE <= 1'b0;
          end

        end
        INPUT_D_IN_I_STATE: begin  // STEP 1

          if ((D_IN_I_ENABLE == 1'b1) && (D_IN_L_ENABLE == 1'b1) && (D_IN_M_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_d_in_int[tensor_index(index_i_d_in_loop, index_l_d_in_loop, index_m_d_in_loop)] <= D_IN;

            // FSM Control
            controller_d_in_fsm_int                                                                <= CLEAN_D_IN_M_STATE;
          end

          // Control Outputs
          D_OUT_I_ENABLE <= 1'b0;
          D_OUT_L_ENABLE <= 1'b0;
          D_OUT_M_ENABLE <= 1'b0;

        end
        INPUT_D_IN_L_STATE: begin  // STEP 2

          if ((D_IN_L_ENABLE == 1'b1) && (D_IN_M_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_d_in_int[tensor_index(index_i_d_in_loop, index_l_d_in_loop, index_m_d_in_loop)] <= D_IN;

            // FSM Control
            if (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL) begin
              controller_d_in_fsm_int <= CLEAN_D_IN_L_STATE;
            end else begin
              controller_d_in_fsm_int <= CLEAN_D_IN_M_STATE;
            end
          end

          // Control Outputs
          D_OUT_L_ENABLE <= 1'b0;
          D_OUT_M_ENABLE <= 1'b0;

        end
        INPUT_D_IN_M_STATE: begin  // STEP 3

          if (D_IN_M_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_d_in_int[tensor_index(index_i_d_in_loop, index_l_d_in_loop, index_m_d_in_loop)] <= D_IN;

            // FSM Control
            if ((index_l_d_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
              controller_d_in_fsm_int <= CLEAN_D_IN_I_STATE;
            end else if (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL) begin
              controller_d_in_fsm_int <= CLEAN_D_IN_L_STATE;
            end else begin
              controller_d_in_fsm_int <= CLEAN_D_IN_M_STATE;
            end
          end

          // Control Outputs
          D_OUT_M_ENABLE <= 1'b0;

        end
        CLEAN_D_IN_I_STATE: begin  // STEP 3

          if ((index_i_d_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_l_d_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Control Outputs
            D_OUT_I_ENABLE          <= 1'b1;
            D_OUT_L_ENABLE          <= 1'b1;
            D_OUT_M_ENABLE          <= 1'b1;

            // Control Internal
            index_i_d_in_loop       <= ZERO_CONTROL;
            index_l_d_in_loop       <= ZERO_CONTROL;
            index_m_d_in_loop       <= ZERO_CONTROL;

            data_d_in_enable_int    <= 1'b1;

            // FSM Control
            controller_d_in_fsm_int <= STARTER_D_IN_STATE;
          end else if ((index_i_d_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_l_d_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Control Outputs
            D_OUT_I_ENABLE          <= 1'b1;
            D_OUT_L_ENABLE          <= 1'b1;
            D_OUT_M_ENABLE          <= 1'b1;

            // Control Internal
            index_i_d_in_loop       <= index_i_d_in_loop + ONE_CONTROL;
            index_l_d_in_loop       <= ZERO_CONTROL;
            index_m_d_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_d_in_fsm_int <= INPUT_D_IN_I_STATE;
          end

        end
        CLEAN_D_IN_L_STATE: begin  // STEP 3

          if ((index_l_d_in_loop < SIZE_L_IN - ONE_CONTROL) && (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Control Outputs
            D_OUT_L_ENABLE          <= 1'b1;
            D_OUT_M_ENABLE          <= 1'b1;

            // Control Internal
            index_l_d_in_loop       <= index_l_d_in_loop + ONE_CONTROL;
            index_m_d_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_d_in_fsm_int <= INPUT_D_IN_L_STATE;
          end

        end
        CLEAN_D_IN_M_STATE: begin  // STEP 4

          if (index_m_d_in_loop < SIZE_M_IN - ONE_CONTROL) begin
            // Control Outputs
            D_OUT_M_ENABLE          <= 1'b1;

            // Control Internal
            index_m_d_in_loop       <= index_m_d_in_loop + ONE_CONTROL;

            // FSM Control
            controller_d_in_fsm_int <= INPUT_D_IN_M_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_d_in_fsm_int <= STARTER_D_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : b_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      B_OUT_ENABLE         <= 1'b0;

      // Control Internal
      index_l_b_in_loop    <= ZERO_CONTROL;

      data_b_in_enable_int <= 1'b0;

    end else begin

      case (controller_b_in_fsm_int)
        STARTER_B_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            B_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_l_b_in_loop       <= ZERO_CONTROL;

            data_b_in_enable_int    <= 1'b0;

            // FSM Control
            controller_b_in_fsm_int <= INPUT_B_IN_L_STATE;
          end else begin
            // Control Outputs
            B_OUT_ENABLE <= 1'b0;
          end

        end
        INPUT_B_IN_L_STATE: begin  // STEP 1

          if (B_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_b_in_int[index_l_b_in_loop] <= B_IN;

            // FSM Control
            controller_b_in_fsm_int            <= CLEAN_B_IN_L_STATE;
          end

          // Control Outputs
          B_OUT_ENABLE <= 1'b0;

        end
        CLEAN_B_IN_L_STATE: begin  // STEP 2

          if (index_l_b_in_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            B_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_l_b_in_loop       <= ZERO_CONTROL;

            data_b_in_enable_int    <= 1'b1;

            // FSM Control
            controller_b_in_fsm_int <= STARTER_B_IN_STATE;
          end else if (index_l_b_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            B_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_l_b_in_loop       <= index_l_b_in_loop + ONE_CONTROL;

            // FSM Control
            controller_b_in_fsm_int <= INPUT_B_IN_L_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_b_in_fsm_int <= STARTER_B_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : x_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      X_OUT_ENABLE         <= 1'b0;

      // Control Internal
      index_x_x_in_loop    <= ZERO_CONTROL;

      data_x_in_enable_int <= 1'b0;

    end else begin

      case (controller_x_in_fsm_int)
        STARTER_X_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            X_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_x_x_in_loop       <= ZERO_CONTROL;

            data_x_in_enable_int    <= 1'b0;

            // FSM Control
            controller_x_in_fsm_int <= INPUT_X_IN_X_STATE;
          end else begin
            // Control Outputs
            X_OUT_ENABLE <= 1'b0;
          end

        end
        INPUT_X_IN_X_STATE: begin  // STEP 1

          if (X_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_x_in_int[index_x_x_in_loop] <= X_IN;

            // FSM Control
            controller_x_in_fsm_int            <= CLEAN_X_IN_X_STATE;
          end

          // Control Outputs
          X_OUT_ENABLE <= 1'b0;

        end
        CLEAN_X_IN_X_STATE: begin  // STEP 2

          if (index_x_x_in_loop == SIZE_X_IN - ONE_CONTROL) begin
            // Control Outputs
            X_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_x_x_in_loop       <= ZERO_CONTROL;

            data_x_in_enable_int    <= 1'b1;

            // FSM Control
            controller_x_in_fsm_int <= STARTER_X_IN_STATE;
          end else if (index_x_x_in_loop < SIZE_X_IN - ONE_CONTROL) begin
            // Control Outputs
            X_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_x_x_in_loop       <= index_x_x_in_loop + ONE_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= INPUT_X_IN_X_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_x_in_fsm_int <= STARTER_X_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : r_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      R_OUT_I_ENABLE       <= 1'b0;
      R_OUT_K_ENABLE       <= 1'b0;

      // Control Internal
      index_i_r_in_loop    <= ZERO_CONTROL;
      index_k_r_in_loop    <= ZERO_CONTROL;

      data_r_in_enable_int <= 1'b0;

    end else begin

      case (controller_r_in_fsm_int)
        STARTER_R_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            R_OUT_I_ENABLE          <= 1'b1;
            R_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_i_r_in_loop       <= ZERO_CONTROL;
            index_k_r_in_loop       <= ZERO_CONTROL;

            data_r_in_enable_int    <= 1'b0;

            // FSM Control
            controller_r_in_fsm_int <= INPUT_R_IN_I_STATE;
          end else begin
            // Control Outputs
            R_OUT_I_ENABLE <= 1'b0;
            R_OUT_K_ENABLE <= 1'b0;
          end

        end
        INPUT_R_IN_I_STATE: begin  // STEP 1

          if ((R_IN_I_ENABLE == 1'b1) && (R_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_r_in_int[matrix_index(index_i_r_in_loop, index_k_r_in_loop)] <= R_IN;

            // FSM Control
            controller_r_in_fsm_int                                             <= CLEAN_R_IN_K_STATE;
          end

          // Control Outputs
          R_OUT_I_ENABLE <= 1'b0;
          R_OUT_K_ENABLE <= 1'b0;

        end
        INPUT_R_IN_K_STATE: begin  // STEP 2

          if (R_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_r_in_int[matrix_index(index_i_r_in_loop, index_k_r_in_loop)] <= R_IN;

            // FSM Control
            if (index_k_r_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_r_in_fsm_int <= CLEAN_R_IN_I_STATE;
            end else begin
              controller_r_in_fsm_int <= CLEAN_R_IN_K_STATE;
            end
          end

          // Control Outputs
          R_OUT_K_ENABLE <= 1'b0;

        end
        CLEAN_R_IN_I_STATE: begin  // STEP 3

          if ((index_i_r_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_k_r_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            R_OUT_I_ENABLE          <= 1'b1;
            R_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_i_r_in_loop       <= ZERO_CONTROL;
            index_k_r_in_loop       <= ZERO_CONTROL;

            data_r_in_enable_int    <= 1'b1;

            // FSM Control
            controller_r_in_fsm_int <= STARTER_R_IN_STATE;
          end else if ((index_i_r_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_k_r_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            R_OUT_I_ENABLE          <= 1'b1;
            R_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_i_r_in_loop       <= index_i_r_in_loop + ONE_CONTROL;
            index_k_r_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_r_in_fsm_int <= INPUT_R_IN_I_STATE;
          end

        end
        CLEAN_R_IN_K_STATE: begin  // STEP 4

          if (index_k_r_in_loop < SIZE_W_IN - ONE_CONTROL) begin
            // Control Outputs
            R_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_k_r_in_loop       <= index_k_r_in_loop + ONE_CONTROL;

            // FSM Control
            controller_r_in_fsm_int <= INPUT_R_IN_K_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_r_in_fsm_int <= STARTER_R_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : rho_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      RHO_OUT_I_ENABLE       <= 1'b0;
      RHO_OUT_M_ENABLE       <= 1'b0;

      // Control Internal
      index_i_rho_in_loop    <= ZERO_CONTROL;
      index_m_rho_in_loop    <= ZERO_CONTROL;

      data_rho_in_enable_int <= 1'b0;

    end else begin

      case (controller_rho_in_fsm_int)
        STARTER_RHO_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            RHO_OUT_I_ENABLE          <= 1'b1;
            RHO_OUT_M_ENABLE          <= 1'b1;

            // Control Internal
            index_i_rho_in_loop       <= ZERO_CONTROL;
            index_m_rho_in_loop       <= ZERO_CONTROL;

            data_rho_in_enable_int    <= 1'b0;

            // FSM Control
            controller_rho_in_fsm_int <= INPUT_RHO_IN_I_STATE;
          end else begin
            // Control Outputs
            RHO_OUT_I_ENABLE <= 1'b0;
            RHO_OUT_M_ENABLE <= 1'b0;
          end

        end
        INPUT_RHO_IN_I_STATE: begin  // STEP 1

          if ((RHO_IN_I_ENABLE == 1'b1) && (RHO_IN_M_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_rho_in_int[matrix_index(index_i_rho_in_loop, index_m_rho_in_loop)] <= RHO_IN;

            // FSM Control
            controller_rho_in_fsm_int                                                 <= CLEAN_RHO_IN_M_STATE;
          end

          // Control Outputs
          RHO_OUT_I_ENABLE <= 1'b0;
          RHO_OUT_M_ENABLE <= 1'b0;

        end
        INPUT_RHO_IN_M_STATE: begin  // STEP 2

          if (RHO_IN_M_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_rho_in_int[matrix_index(index_i_rho_in_loop, index_m_rho_in_loop)] <= RHO_IN;

            // FSM Control
            if (index_m_rho_in_loop == SIZE_M_IN - ONE_CONTROL) begin
              controller_rho_in_fsm_int <= CLEAN_RHO_IN_I_STATE;
            end else begin
              controller_rho_in_fsm_int <= CLEAN_RHO_IN_M_STATE;
            end
          end

          // Control Outputs
          RHO_OUT_M_ENABLE <= 1'b0;

        end
        CLEAN_RHO_IN_I_STATE: begin  // STEP 3

          if ((index_i_rho_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_m_rho_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Control Outputs
            RHO_OUT_I_ENABLE          <= 1'b1;
            RHO_OUT_M_ENABLE          <= 1'b1;

            // Control Internal
            index_i_rho_in_loop       <= ZERO_CONTROL;
            index_m_rho_in_loop       <= ZERO_CONTROL;

            data_rho_in_enable_int    <= 1'b1;

            // FSM Control
            controller_rho_in_fsm_int <= STARTER_RHO_IN_STATE;
          end else if ((index_i_rho_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_m_rho_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Control Outputs
            RHO_OUT_I_ENABLE          <= 1'b1;
            RHO_OUT_M_ENABLE          <= 1'b1;

            // Control Internal
            index_i_rho_in_loop       <= index_i_rho_in_loop + ONE_CONTROL;
            index_m_rho_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_rho_in_fsm_int <= INPUT_RHO_IN_I_STATE;
          end

        end
        CLEAN_RHO_IN_M_STATE: begin  // STEP 4

          if (index_m_rho_in_loop < SIZE_M_IN - ONE_CONTROL) begin
            // Control Outputs
            RHO_OUT_M_ENABLE          <= 1'b1;

            // Control Internal
            index_m_rho_in_loop       <= index_m_rho_in_loop + ONE_CONTROL;

            // FSM Control
            controller_rho_in_fsm_int <= INPUT_RHO_IN_M_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_rho_in_fsm_int <= STARTER_RHO_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : xi_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      XI_OUT_ENABLE         <= 1'b0;

      // Control Internal
      index_s_xi_in_loop    <= ZERO_CONTROL;

      data_xi_in_enable_int <= 1'b0;

    end else begin

      case (controller_xi_in_fsm_int)
        STARTER_XI_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            XI_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_s_xi_in_loop       <= ZERO_CONTROL;

            data_xi_in_enable_int    <= 1'b0;

            // FSM Control
            controller_xi_in_fsm_int <= INPUT_XI_IN_S_STATE;
          end else begin
            // Control Outputs
            XI_OUT_ENABLE <= 1'b0;
          end

        end
        INPUT_XI_IN_S_STATE: begin  // STEP 1

          if (XI_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_xi_in_int[index_s_xi_in_loop] <= XI_IN;

            // FSM Control
            controller_xi_in_fsm_int             <= CLEAN_XI_IN_S_STATE;
          end

          // Control Outputs
          XI_OUT_ENABLE <= 1'b0;

        end
        CLEAN_XI_IN_S_STATE: begin  // STEP 2

          if (index_s_xi_in_loop == SIZE_S_IN - ONE_CONTROL) begin
            // Control Outputs
            XI_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_s_xi_in_loop       <= ZERO_CONTROL;

            data_xi_in_enable_int    <= 1'b1;

            // FSM Control
            controller_xi_in_fsm_int <= STARTER_XI_IN_STATE;
          end else if (index_s_xi_in_loop < SIZE_S_IN - ONE_CONTROL) begin
            // Control Outputs
            XI_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_s_xi_in_loop       <= index_s_xi_in_loop + ONE_CONTROL;

            // FSM Control
            controller_xi_in_fsm_int <= INPUT_XI_IN_S_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_xi_in_fsm_int <= STARTER_XI_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : h_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      H_OUT_ENABLE         <= 1'b0;

      // Control Internal
      index_l_h_in_loop    <= ZERO_CONTROL;

      data_h_in_enable_int <= 1'b0;

    end else begin

      case (controller_h_in_fsm_int)
        STARTER_H_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            H_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_l_h_in_loop       <= ZERO_CONTROL;

            data_h_in_enable_int    <= 1'b0;

            // FSM Control
            controller_h_in_fsm_int <= INPUT_H_IN_L_STATE;
          end else begin
            // Control Outputs
            H_OUT_ENABLE <= 1'b0;
          end

        end
        INPUT_H_IN_L_STATE: begin  // STEP 1

          if (H_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_h_in_int[index_l_h_in_loop] <= H_IN;

            // FSM Control
            controller_h_in_fsm_int            <= CLEAN_H_IN_L_STATE;
          end

          // Control Outputs
          H_OUT_ENABLE <= 1'b0;

        end
        CLEAN_H_IN_L_STATE: begin  // STEP 2

          if (index_l_h_in_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            H_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_l_h_in_loop       <= ZERO_CONTROL;

            data_h_in_enable_int    <= 1'b1;

            // FSM Control
            controller_h_in_fsm_int <= STARTER_H_IN_STATE;
          end else if (index_l_h_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            H_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_l_h_in_loop       <= index_l_h_in_loop + ONE_CONTROL;

            // FSM Control
            controller_h_in_fsm_int <= INPUT_H_IN_L_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_h_in_fsm_int <= STARTER_H_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : h_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      H_OUT              <= ZERO_DATA;

      // Control Outputs
      READY              <= 1'b0;

      H_ENABLE           <= 1'b0;

      // Control Internal
      index_l_h_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_h_out_fsm_int)
        STARTER_H_OUT_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Internal
            index_l_h_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= CLEAN_H_OUT_L_STATE;
          end

          // Control Outputs
          READY    <= 1'b0;

          H_ENABLE <= 1'b0;

        end
        CLEAN_H_OUT_L_STATE: begin  // STEP 1

          if (index_l_h_out_loop == ZERO_CONTROL) begin
            if (data_w_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1 && data_u_in_enable_int == 1'b1 && data_v_in_enable_int == 1'b1 && data_d_in_enable_int == 1'b1 && data_b_in_enable_int == 1'b1 && data_x_in_enable_int == 1'b1 && data_r_in_enable_int == 1'b1 && data_xi_in_enable_int == 1'b1 && data_rho_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1) begin
              // Data Internal
              vector_h_out_int <= function_model_fnn_convolutional_controller(
                SIZE_X_IN,
                SIZE_W_IN,
                SIZE_L_IN,
                SIZE_R_IN,
                SIZE_S_IN,
                SIZE_M_IN,
                matrix_w_in_int,
                tensor_k_in_int,
                matrix_u_in_int,
                matrix_v_in_int,
                tensor_d_in_int,
                vector_b_in_int,
                vector_x_in_int,
                matrix_r_in_int,
                vector_xi_in_int,
                matrix_rho_in_int,
                vector_h_in_int
              );

              // FSM Control
              controller_h_out_fsm_int <= OUTPUT_H_OUT_L_STATE;
            end
          end else begin
            // FSM Control
            controller_h_out_fsm_int <= OUTPUT_H_OUT_L_STATE;
          end

          // Control Outputs
          H_ENABLE <= 1'b0;

        end
        OUTPUT_H_OUT_L_STATE: begin  // STEP 2

          if (index_l_h_out_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            READY                    <= 1'b1;

            // Control Internal
            index_l_h_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STARTER_H_OUT_STATE;
          end else begin
            // Control Internal
            index_l_h_out_loop       <= index_l_h_out_loop + ONE_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= CLEAN_H_OUT_L_STATE;
          end

          // Data Outputs
          H_OUT    <= vector_h_out_int[index_l_h_out_loop];

          // Control Outputs
          H_ENABLE <= 1'b1;

        end
        default: begin
          // FSM Control
          controller_h_out_fsm_int <= STARTER_H_OUT_STATE;
        end
      endcase
    end
  end

endmodule
