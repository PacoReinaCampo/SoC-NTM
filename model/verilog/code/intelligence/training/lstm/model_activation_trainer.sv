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

module model_activation_trainer #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input       START,
  output wire READY,

  input X_IN_T_ENABLE,
  input X_IN_X_ENABLE,

  output reg X_OUT_T_ENABLE,
  output reg X_OUT_X_ENABLE,

  input R_IN_T_ENABLE,
  input R_IN_I_ENABLE,
  input R_IN_K_ENABLE,

  output reg R_OUT_T_ENABLE,
  output reg R_OUT_I_ENABLE,
  output reg R_OUT_K_ENABLE,

  input RHO_IN_T_ENABLE,
  input RHO_IN_I_ENABLE,
  input RHO_IN_M_ENABLE,

  output reg RHO_OUT_T_ENABLE,
  output reg RHO_OUT_I_ENABLE,
  output reg RHO_OUT_M_ENABLE,

  input XI_IN_T_ENABLE,
  input XI_IN_S_ENABLE,

  output reg XI_OUT_T_ENABLE,
  output reg XI_OUT_S_ENABLE,

  input H_IN_T_ENABLE,
  input H_IN_L_ENABLE,

  output reg H_OUT_T_ENABLE,
  output reg H_OUT_L_ENABLE,

  input A_IN_T_ENABLE,
  input A_IN_L_ENABLE,

  output reg A_OUT_T_ENABLE,
  output reg A_OUT_L_ENABLE,

  input I_IN_T_ENABLE,
  input I_IN_L_ENABLE,

  output reg I_OUT_T_ENABLE,
  output reg I_OUT_L_ENABLE,

  input S_IN_T_ENABLE,
  input S_IN_L_ENABLE,

  output reg S_OUT_T_ENABLE,
  output reg S_OUT_L_ENABLE,

  output reg W_OUT_L_ENABLE,
  output reg W_OUT_X_ENABLE,

  output reg K_OUT_L_ENABLE,
  output reg K_OUT_I_ENABLE,
  output reg K_OUT_K_ENABLE,

  output reg D_OUT_L_ENABLE,
  output reg D_OUT_I_ENABLE,
  output reg D_OUT_M_ENABLE,

  output reg U_OUT_L_ENABLE,
  output reg U_OUT_P_ENABLE,

  output reg V_OUT_L_ENABLE,
  output reg V_OUT_S_ENABLE,

  output reg B_OUT_L_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_T_IN,
  input [CONTROL_SIZE-1:0] SIZE_X_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_S_IN,
  input [CONTROL_SIZE-1:0] SIZE_M_IN,

  input [DATA_SIZE-1:0] X_IN,
  input [DATA_SIZE-1:0] R_IN,
  input [DATA_SIZE-1:0] RHO_IN,
  input [DATA_SIZE-1:0] XI_IN,
  input [DATA_SIZE-1:0] H_IN,

  input [DATA_SIZE-1:0] A_IN,
  input [DATA_SIZE-1:0] I_IN,
  input [DATA_SIZE-1:0] S_IN,

  output reg [DATA_SIZE-1:0] W_OUT,
  output reg [DATA_SIZE-1:0] D_OUT,
  output reg [DATA_SIZE-1:0] K_OUT,
  output reg [DATA_SIZE-1:0] U_OUT,
  output reg [DATA_SIZE-1:0] V_OUT,
  output reg [DATA_SIZE-1:0] B_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_lstm_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STARTER_X_IN_STATE,
    INPUT_X_IN_T_STATE,
    INPUT_X_IN_X_STATE,
    CLEAN_X_IN_T_STATE,
    CLEAN_X_IN_X_STATE
  } controller_x_in_fsm;

  typedef enum logic [2:0] {
    STARTER_R_IN_STATE,
    INPUT_R_IN_T_STATE,
    INPUT_R_IN_I_STATE,
    INPUT_R_IN_K_STATE,
    CLEAN_R_IN_T_STATE,
    CLEAN_R_IN_I_STATE,
    CLEAN_R_IN_K_STATE
  } controller_r_in_fsm;

  typedef enum logic [2:0] {
    STARTER_RHO_IN_STATE,
    INPUT_RHO_IN_T_STATE,
    INPUT_RHO_IN_I_STATE,
    INPUT_RHO_IN_M_STATE,
    CLEAN_RHO_IN_T_STATE,
    CLEAN_RHO_IN_I_STATE,
    CLEAN_RHO_IN_M_STATE
  } controller_rho_in_fsm;

  typedef enum logic [2:0] {
    STARTER_XI_IN_STATE,
    INPUT_XI_IN_T_STATE,
    INPUT_XI_IN_S_STATE,
    CLEAN_XI_IN_T_STATE,
    CLEAN_XI_IN_S_STATE
  } controller_xi_in_fsm;

  typedef enum logic [2:0] {
    STARTER_H_IN_STATE,
    INPUT_H_IN_T_STATE,
    INPUT_H_IN_L_STATE,
    CLEAN_H_IN_T_STATE,
    CLEAN_H_IN_L_STATE
  } controller_h_in_fsm;

  typedef enum logic [2:0] {
    STARTER_A_IN_STATE,
    INPUT_A_IN_T_STATE,
    INPUT_A_IN_L_STATE,
    CLEAN_A_IN_T_STATE,
    CLEAN_A_IN_L_STATE
  } controller_a_in_fsm;

  typedef enum logic [2:0] {
    STARTER_I_IN_STATE,
    INPUT_I_IN_T_STATE,
    INPUT_I_IN_L_STATE,
    CLEAN_I_IN_T_STATE,
    CLEAN_I_IN_L_STATE
  } controller_i_in_fsm;

  typedef enum logic [2:0] {
    STARTER_S_IN_STATE,
    INPUT_S_IN_T_STATE,
    INPUT_S_IN_L_STATE,
    CLEAN_S_IN_T_STATE,
    CLEAN_S_IN_L_STATE
  } controller_s_in_fsm;

  typedef enum logic [2:0] {
    STARTER_K_OUT_STATE,
    CLEAN_K_OUT_L_STATE,
    CLEAN_K_OUT_I_STATE,
    CLEAN_K_OUT_K_STATE,
    OUTPUT_K_OUT_L_STATE,
    OUTPUT_K_OUT_I_STATE,
    OUTPUT_K_OUT_K_STATE
  } controller_k_out_fsm;

  typedef enum logic [2:0] {
    STARTER_D_OUT_STATE,
    CLEAN_D_OUT_L_STATE,
    CLEAN_D_OUT_I_STATE,
    CLEAN_D_OUT_M_STATE,
    OUTPUT_D_OUT_L_STATE,
    OUTPUT_D_OUT_I_STATE,
    OUTPUT_D_OUT_M_STATE
  } controller_d_out_fsm;

  typedef enum logic [2:0] {
    STARTER_W_OUT_STATE,
    CLEAN_W_OUT_L_STATE,
    CLEAN_W_OUT_X_STATE,
    OUTPUT_W_OUT_L_STATE,
    OUTPUT_W_OUT_X_STATE
  } controller_w_out_fsm;

  typedef enum logic [2:0] {
    STARTER_V_OUT_STATE,
    CLEAN_V_OUT_L_STATE,
    CLEAN_V_OUT_S_STATE,
    OUTPUT_V_OUT_L_STATE,
    OUTPUT_V_OUT_S_STATE
  } controller_v_out_fsm;

  typedef enum logic [2:0] {
    STARTER_U_OUT_STATE,
    CLEAN_U_OUT_L_STATE,
    CLEAN_U_OUT_P_STATE,
    OUTPUT_U_OUT_L_STATE,
    OUTPUT_U_OUT_P_STATE
  } controller_u_out_fsm;

  typedef enum logic [2:0] {
    STARTER_B_OUT_STATE,
    CLEAN_B_OUT_T_STATE,
    CLEAN_B_OUT_L_STATE,
    OUTPUT_B_OUT_T_STATE,
    OUTPUT_B_OUT_L_STATE
  } controller_b_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_x_in_fsm                      controller_x_in_fsm_int = STARTER_X_IN_STATE;
  controller_r_in_fsm                      controller_r_in_fsm_int = STARTER_R_IN_STATE;
  controller_rho_in_fsm                    controller_rho_in_fsm_int = STARTER_RHO_IN_STATE;
  controller_xi_in_fsm                     controller_xi_in_fsm_int = STARTER_XI_IN_STATE;
  controller_h_in_fsm                      controller_h_in_fsm_int = STARTER_H_IN_STATE;

  controller_a_in_fsm                      controller_a_in_fsm_int = STARTER_A_IN_STATE;
  controller_i_in_fsm                      controller_i_in_fsm_int = STARTER_I_IN_STATE;
  controller_s_in_fsm                      controller_s_in_fsm_int = STARTER_S_IN_STATE;

  controller_w_out_fsm                     controller_w_out_fsm_int = STARTER_W_OUT_STATE;
  controller_k_out_fsm                     controller_k_out_fsm_int = STARTER_K_OUT_STATE;
  controller_d_out_fsm                     controller_d_out_fsm_int = STARTER_D_OUT_STATE;
  controller_u_out_fsm                     controller_u_out_fsm_int = STARTER_U_OUT_STATE;
  controller_v_out_fsm                     controller_v_out_fsm_int = STARTER_V_OUT_STATE;
  controller_b_out_fsm                     controller_b_out_fsm_int = STARTER_B_OUT_STATE;

  // Buffer
  matrix_buffer                            matrix_x_in_int;
  tensor_buffer                            tensor_r_in_int;
  tensor_buffer                            tensor_rho_in_int;
  matrix_buffer                            matrix_xi_in_int;
  matrix_buffer                            matrix_h_in_int;

  matrix_buffer                            matrix_a_in_int;
  matrix_buffer                            matrix_i_in_int;
  matrix_buffer                            matrix_s_in_int;

  matrix_buffer                            matrix_w_out_int;
  tensor_buffer                            tensor_k_out_int;
  tensor_buffer                            tensor_d_out_int;
  matrix_buffer                            matrix_u_out_int;
  matrix_buffer                            matrix_v_out_int;
  vector_buffer                            vector_b_out_int;

  // Control Internal
  reg                   [CONTROL_SIZE-1:0] index_t_x_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_x_x_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_t_r_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_i_r_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_k_r_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_t_rho_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_i_rho_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_m_rho_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_t_xi_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_s_xi_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_t_h_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_l_h_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_t_a_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_l_a_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_t_i_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_l_i_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_t_s_in_loop;
  reg                   [CONTROL_SIZE-1:0] index_l_s_in_loop;

  reg                   [CONTROL_SIZE-1:0] index_l_w_out_loop;
  reg                   [CONTROL_SIZE-1:0] index_x_w_out_loop;

  reg                   [CONTROL_SIZE-1:0] index_l_k_out_loop;
  reg                   [CONTROL_SIZE-1:0] index_i_k_out_loop;
  reg                   [CONTROL_SIZE-1:0] index_k_k_out_loop;

  reg                   [CONTROL_SIZE-1:0] index_l_d_out_loop;
  reg                   [CONTROL_SIZE-1:0] index_i_d_out_loop;
  reg                   [CONTROL_SIZE-1:0] index_m_d_out_loop;

  reg                   [CONTROL_SIZE-1:0] index_l_u_out_loop;
  reg                   [CONTROL_SIZE-1:0] index_p_u_out_loop;

  reg                   [CONTROL_SIZE-1:0] index_l_v_out_loop;
  reg                   [CONTROL_SIZE-1:0] index_s_v_out_loop;

  reg                   [CONTROL_SIZE-1:0] index_l_b_out_loop;

  reg                                      data_x_in_enable_int;
  reg                                      data_r_in_enable_int;
  reg                                      data_rho_in_enable_int;
  reg                                      data_xi_in_enable_int;
  reg                                      data_h_in_enable_int;

  reg                                      data_a_in_enable_int;
  reg                                      data_i_in_enable_int;
  reg                                      data_s_in_enable_int;

  // Resolve independent process drivers as in std_logic.
  reg                                      ready_w_out_driver;
  reg                                      ready_k_out_driver;
  reg                                      ready_d_out_driver;
  reg                                      ready_u_out_driver;
  reg                                      ready_v_out_driver;
  reg                                      ready_b_out_driver;
  assign READY = ready_w_out_driver && ready_k_out_driver && ready_d_out_driver && ready_u_out_driver && ready_v_out_driver && ready_b_out_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // CONTROL
  always @(posedge CLK or negedge RST) begin : x_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      X_OUT_T_ENABLE       <= 1'b0;
      X_OUT_X_ENABLE       <= 1'b0;

      // Control Internal
      index_t_x_in_loop    <= ZERO_CONTROL;
      index_x_x_in_loop    <= ZERO_CONTROL;

      data_x_in_enable_int <= 1'b0;

    end else begin

      case (controller_x_in_fsm_int)
        STARTER_X_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            X_OUT_T_ENABLE          <= 1'b1;
            X_OUT_X_ENABLE          <= 1'b1;

            // Control Internal
            index_t_x_in_loop       <= ZERO_CONTROL;
            index_x_x_in_loop       <= ZERO_CONTROL;

            data_x_in_enable_int    <= 1'b0;

            // FSM Control
            controller_x_in_fsm_int <= INPUT_X_IN_T_STATE;
          end else begin
            // Control Outputs
            X_OUT_T_ENABLE <= 1'b0;
            X_OUT_X_ENABLE <= 1'b0;
          end

        end
        INPUT_X_IN_T_STATE: begin  // STEP 1

          if ((X_IN_T_ENABLE == 1'b1) && (X_IN_X_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_x_in_int[matrix_index(index_t_x_in_loop, index_x_x_in_loop)] <= X_IN;

            // FSM Control
            controller_x_in_fsm_int                                             <= CLEAN_X_IN_X_STATE;
          end

          // Control Outputs
          X_OUT_T_ENABLE <= 1'b0;
          X_OUT_X_ENABLE <= 1'b0;

        end
        INPUT_X_IN_X_STATE: begin  // STEP 2

          if (X_IN_X_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_x_in_int[matrix_index(index_t_x_in_loop, index_x_x_in_loop)] <= X_IN;

            // FSM Control
            if (index_x_x_in_loop == SIZE_X_IN - ONE_CONTROL) begin
              controller_x_in_fsm_int <= CLEAN_X_IN_T_STATE;
            end else begin
              controller_x_in_fsm_int <= CLEAN_X_IN_X_STATE;
            end
          end

          // Control Outputs
          X_OUT_X_ENABLE <= 1'b0;

        end
        CLEAN_X_IN_T_STATE: begin  // STEP 3

          if ((index_t_x_in_loop == SIZE_T_IN - ONE_CONTROL) && (index_x_x_in_loop == SIZE_X_IN - ONE_CONTROL)) begin
            // Control Outputs
            X_OUT_T_ENABLE          <= 1'b1;
            X_OUT_X_ENABLE          <= 1'b1;

            // Control Internal
            index_t_x_in_loop       <= ZERO_CONTROL;
            index_x_x_in_loop       <= ZERO_CONTROL;

            data_x_in_enable_int    <= 1'b1;

            // FSM Control
            controller_x_in_fsm_int <= STARTER_X_IN_STATE;
          end else if ((index_t_x_in_loop < SIZE_T_IN - ONE_CONTROL) && (index_x_x_in_loop == SIZE_X_IN - ONE_CONTROL)) begin
            // Control Outputs
            X_OUT_T_ENABLE          <= 1'b1;
            X_OUT_X_ENABLE          <= 1'b1;

            // Control Internal
            index_t_x_in_loop       <= index_t_x_in_loop + ONE_CONTROL;
            index_x_x_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= INPUT_X_IN_T_STATE;
          end

        end
        CLEAN_X_IN_X_STATE: begin  // STEP 4

          if (index_x_x_in_loop < SIZE_X_IN - ONE_CONTROL) begin
            // Control Outputs
            X_OUT_X_ENABLE          <= 1'b1;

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
      R_OUT_T_ENABLE       <= 1'b0;
      R_OUT_I_ENABLE       <= 1'b0;
      R_OUT_K_ENABLE       <= 1'b0;

      // Control Internal
      index_t_r_in_loop    <= ZERO_CONTROL;
      index_i_r_in_loop    <= ZERO_CONTROL;
      index_k_r_in_loop    <= ZERO_CONTROL;

      data_r_in_enable_int <= 1'b0;

    end else begin

      case (controller_r_in_fsm_int)
        STARTER_R_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            R_OUT_T_ENABLE          <= 1'b1;
            R_OUT_I_ENABLE          <= 1'b1;
            R_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_t_r_in_loop       <= ZERO_CONTROL;
            index_i_r_in_loop       <= ZERO_CONTROL;
            index_k_r_in_loop       <= ZERO_CONTROL;

            data_r_in_enable_int    <= 1'b0;

            // FSM Control
            controller_r_in_fsm_int <= INPUT_R_IN_T_STATE;
          end else begin
            // Control Outputs
            R_OUT_T_ENABLE <= 1'b0;
            R_OUT_I_ENABLE <= 1'b0;
            R_OUT_K_ENABLE <= 1'b0;
          end

        end
        INPUT_R_IN_T_STATE, INPUT_R_IN_I_STATE, INPUT_R_IN_K_STATE: begin

          if ((R_IN_T_ENABLE == 1'b1 || controller_r_in_fsm_int == INPUT_R_IN_I_STATE || controller_r_in_fsm_int == INPUT_R_IN_K_STATE) &&
              (R_IN_I_ENABLE == 1'b1 || controller_r_in_fsm_int == INPUT_R_IN_K_STATE) &&
              (R_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_r_in_int[tensor_index(index_t_r_in_loop, index_i_r_in_loop, index_k_r_in_loop)] <= R_IN;

            // FSM Control
            if ((index_i_r_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_k_r_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
              controller_r_in_fsm_int <= CLEAN_R_IN_T_STATE;
            end else if (index_k_r_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_r_in_fsm_int <= CLEAN_R_IN_I_STATE;
            end else begin
              controller_r_in_fsm_int <= CLEAN_R_IN_K_STATE;
            end
          end

          // Control Outputs
          R_OUT_T_ENABLE <= 1'b0;
          R_OUT_I_ENABLE <= 1'b0;
          R_OUT_K_ENABLE <= 1'b0;

        end
        CLEAN_R_IN_T_STATE: begin  // STEP 3

          if ((index_t_r_in_loop == SIZE_T_IN - ONE_CONTROL) && (index_i_r_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_k_r_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            R_OUT_T_ENABLE          <= 1'b1;
            R_OUT_I_ENABLE          <= 1'b1;
            R_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_t_r_in_loop       <= ZERO_CONTROL;
            index_i_r_in_loop       <= ZERO_CONTROL;
            index_k_r_in_loop       <= ZERO_CONTROL;

            data_r_in_enable_int    <= 1'b1;

            // FSM Control
            controller_r_in_fsm_int <= STARTER_R_IN_STATE;
          end else if ((index_t_r_in_loop < SIZE_T_IN - ONE_CONTROL) && (index_i_r_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_k_r_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            R_OUT_T_ENABLE          <= 1'b1;
            R_OUT_I_ENABLE          <= 1'b1;
            R_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_t_r_in_loop       <= index_t_r_in_loop + ONE_CONTROL;
            index_i_r_in_loop       <= ZERO_CONTROL;
            index_k_r_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_r_in_fsm_int <= INPUT_R_IN_T_STATE;
          end

        end
        CLEAN_R_IN_I_STATE: begin  // STEP 3

          if ((index_i_r_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_k_r_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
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
      RHO_OUT_T_ENABLE       <= 1'b0;
      RHO_OUT_I_ENABLE       <= 1'b0;
      RHO_OUT_M_ENABLE       <= 1'b0;

      // Control Internal
      index_t_rho_in_loop    <= ZERO_CONTROL;
      index_i_rho_in_loop    <= ZERO_CONTROL;
      index_m_rho_in_loop    <= ZERO_CONTROL;

      data_rho_in_enable_int <= 1'b0;

    end else begin

      case (controller_rho_in_fsm_int)
        STARTER_RHO_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            RHO_OUT_T_ENABLE          <= 1'b1;
            RHO_OUT_I_ENABLE          <= 1'b1;
            RHO_OUT_M_ENABLE          <= 1'b1;

            // Control Internal
            index_t_rho_in_loop       <= ZERO_CONTROL;
            index_i_rho_in_loop       <= ZERO_CONTROL;
            index_m_rho_in_loop       <= ZERO_CONTROL;

            data_rho_in_enable_int    <= 1'b0;

            // FSM Control
            controller_rho_in_fsm_int <= INPUT_RHO_IN_T_STATE;
          end else begin
            // Control Outputs
            RHO_OUT_T_ENABLE <= 1'b0;
            RHO_OUT_I_ENABLE <= 1'b0;
            RHO_OUT_M_ENABLE <= 1'b0;
          end

        end
        INPUT_RHO_IN_T_STATE, INPUT_RHO_IN_I_STATE, INPUT_RHO_IN_M_STATE: begin

          if ((RHO_IN_T_ENABLE == 1'b1 || controller_rho_in_fsm_int == INPUT_RHO_IN_I_STATE || controller_rho_in_fsm_int == INPUT_RHO_IN_M_STATE) &&
              (RHO_IN_I_ENABLE == 1'b1 || controller_rho_in_fsm_int == INPUT_RHO_IN_M_STATE) &&
              (RHO_IN_M_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_rho_in_int[tensor_index(index_t_rho_in_loop, index_i_rho_in_loop, index_m_rho_in_loop)] <= RHO_IN;

            // FSM Control
            if ((index_i_rho_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_m_rho_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
              controller_rho_in_fsm_int <= CLEAN_RHO_IN_T_STATE;
            end else if (index_m_rho_in_loop == SIZE_M_IN - ONE_CONTROL) begin
              controller_rho_in_fsm_int <= CLEAN_RHO_IN_I_STATE;
            end else begin
              controller_rho_in_fsm_int <= CLEAN_RHO_IN_M_STATE;
            end
          end

          // Control Outputs
          RHO_OUT_T_ENABLE <= 1'b0;
          RHO_OUT_I_ENABLE <= 1'b0;
          RHO_OUT_M_ENABLE <= 1'b0;

        end
        CLEAN_RHO_IN_T_STATE: begin  // STEP 3

          if ((index_t_rho_in_loop == SIZE_T_IN - ONE_CONTROL) && (index_i_rho_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_m_rho_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Control Outputs
            RHO_OUT_T_ENABLE          <= 1'b1;
            RHO_OUT_I_ENABLE          <= 1'b1;
            RHO_OUT_M_ENABLE          <= 1'b1;

            // Control Internal
            index_t_rho_in_loop       <= ZERO_CONTROL;
            index_i_rho_in_loop       <= ZERO_CONTROL;
            index_m_rho_in_loop       <= ZERO_CONTROL;

            data_rho_in_enable_int    <= 1'b1;

            // FSM Control
            controller_rho_in_fsm_int <= STARTER_RHO_IN_STATE;
          end else if ((index_t_rho_in_loop < SIZE_T_IN - ONE_CONTROL) && (index_i_rho_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_m_rho_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Control Outputs
            RHO_OUT_T_ENABLE          <= 1'b1;
            RHO_OUT_I_ENABLE          <= 1'b1;
            RHO_OUT_M_ENABLE          <= 1'b1;

            // Control Internal
            index_t_rho_in_loop       <= index_t_rho_in_loop + ONE_CONTROL;
            index_i_rho_in_loop       <= ZERO_CONTROL;
            index_m_rho_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_rho_in_fsm_int <= INPUT_RHO_IN_T_STATE;
          end

        end
        CLEAN_RHO_IN_I_STATE: begin  // STEP 3

          if ((index_i_rho_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_m_rho_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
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
      XI_OUT_T_ENABLE       <= 1'b0;
      XI_OUT_S_ENABLE       <= 1'b0;

      // Control Internal
      index_t_xi_in_loop    <= ZERO_CONTROL;
      index_s_xi_in_loop    <= ZERO_CONTROL;

      data_xi_in_enable_int <= 1'b0;

    end else begin

      case (controller_xi_in_fsm_int)
        STARTER_XI_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            XI_OUT_T_ENABLE          <= 1'b1;
            XI_OUT_S_ENABLE          <= 1'b1;

            // Control Internal
            index_t_xi_in_loop       <= ZERO_CONTROL;
            index_s_xi_in_loop       <= ZERO_CONTROL;

            data_xi_in_enable_int    <= 1'b0;

            // FSM Control
            controller_xi_in_fsm_int <= INPUT_XI_IN_T_STATE;
          end else begin
            // Control Outputs
            XI_OUT_T_ENABLE <= 1'b0;
            XI_OUT_S_ENABLE <= 1'b0;
          end

        end
        INPUT_XI_IN_T_STATE: begin  // STEP 1

          if ((XI_IN_T_ENABLE == 1'b1) && (XI_IN_S_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_xi_in_int[matrix_index(index_t_xi_in_loop, index_s_xi_in_loop)] <= XI_IN;

            // FSM Control
            controller_xi_in_fsm_int                                               <= CLEAN_XI_IN_S_STATE;
          end

          // Control Outputs
          XI_OUT_T_ENABLE <= 1'b0;
          XI_OUT_S_ENABLE <= 1'b0;

        end
        INPUT_XI_IN_S_STATE: begin  // STEP 2

          if (XI_IN_S_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_xi_in_int[matrix_index(index_t_xi_in_loop, index_s_xi_in_loop)] <= XI_IN;

            // FSM Control
            if (index_s_xi_in_loop == SIZE_S_IN - ONE_CONTROL) begin
              controller_xi_in_fsm_int <= CLEAN_XI_IN_T_STATE;
            end else begin
              controller_xi_in_fsm_int <= CLEAN_XI_IN_S_STATE;
            end
          end

          // Control Outputs
          XI_OUT_S_ENABLE <= 1'b0;

        end
        CLEAN_XI_IN_T_STATE: begin  // STEP 3

          if ((index_t_xi_in_loop == SIZE_T_IN - ONE_CONTROL) && (index_s_xi_in_loop == SIZE_S_IN - ONE_CONTROL)) begin
            // Control Outputs
            XI_OUT_T_ENABLE          <= 1'b1;
            XI_OUT_S_ENABLE          <= 1'b1;

            // Control Internal
            index_t_xi_in_loop       <= ZERO_CONTROL;
            index_s_xi_in_loop       <= ZERO_CONTROL;

            data_xi_in_enable_int    <= 1'b1;

            // FSM Control
            controller_xi_in_fsm_int <= STARTER_XI_IN_STATE;
          end else if ((index_t_xi_in_loop < SIZE_T_IN - ONE_CONTROL) && (index_s_xi_in_loop == SIZE_S_IN - ONE_CONTROL)) begin
            // Control Outputs
            XI_OUT_T_ENABLE          <= 1'b1;
            XI_OUT_S_ENABLE          <= 1'b1;

            // Control Internal
            index_t_xi_in_loop       <= index_t_xi_in_loop + ONE_CONTROL;
            index_s_xi_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_xi_in_fsm_int <= INPUT_XI_IN_T_STATE;
          end

        end
        CLEAN_XI_IN_S_STATE: begin  // STEP 4

          if (index_s_xi_in_loop < SIZE_S_IN - ONE_CONTROL) begin
            // Control Outputs
            XI_OUT_S_ENABLE          <= 1'b1;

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
      H_OUT_T_ENABLE       <= 1'b0;
      H_OUT_L_ENABLE       <= 1'b0;

      // Control Internal
      index_t_h_in_loop    <= ZERO_CONTROL;
      index_l_h_in_loop    <= ZERO_CONTROL;

      data_h_in_enable_int <= 1'b0;

    end else begin

      case (controller_h_in_fsm_int)
        STARTER_H_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            H_OUT_T_ENABLE          <= 1'b1;
            H_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_h_in_loop       <= ZERO_CONTROL;
            index_l_h_in_loop       <= ZERO_CONTROL;

            data_h_in_enable_int    <= 1'b0;

            // FSM Control
            controller_h_in_fsm_int <= INPUT_H_IN_T_STATE;
          end else begin
            // Control Outputs
            H_OUT_T_ENABLE <= 1'b0;
            H_OUT_L_ENABLE <= 1'b0;
          end

        end
        INPUT_H_IN_T_STATE: begin  // STEP 1

          if ((H_IN_T_ENABLE == 1'b1) && (H_IN_L_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_h_in_int[matrix_index(index_t_h_in_loop, index_l_h_in_loop)] <= H_IN;

            // FSM Control
            controller_h_in_fsm_int                                             <= CLEAN_H_IN_L_STATE;
          end

          // Control Outputs
          H_OUT_T_ENABLE <= 1'b0;
          H_OUT_L_ENABLE <= 1'b0;

        end
        INPUT_H_IN_L_STATE: begin  // STEP 2

          if (H_IN_L_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_h_in_int[matrix_index(index_t_h_in_loop, index_l_h_in_loop)] <= H_IN;

            // FSM Control
            if (index_l_h_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_h_in_fsm_int <= CLEAN_H_IN_T_STATE;
            end else begin
              controller_h_in_fsm_int <= CLEAN_H_IN_L_STATE;
            end
          end

          // Control Outputs
          H_OUT_L_ENABLE <= 1'b0;

        end
        CLEAN_H_IN_T_STATE: begin  // STEP 3

          if ((index_t_h_in_loop == SIZE_T_IN - ONE_CONTROL) && (index_l_h_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            H_OUT_T_ENABLE          <= 1'b1;
            H_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_h_in_loop       <= ZERO_CONTROL;
            index_l_h_in_loop       <= ZERO_CONTROL;

            data_h_in_enable_int    <= 1'b1;

            // FSM Control
            controller_h_in_fsm_int <= STARTER_H_IN_STATE;
          end else if ((index_t_h_in_loop < SIZE_T_IN - ONE_CONTROL) && (index_l_h_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            H_OUT_T_ENABLE          <= 1'b1;
            H_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_h_in_loop       <= index_t_h_in_loop + ONE_CONTROL;
            index_l_h_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_h_in_fsm_int <= INPUT_H_IN_T_STATE;
          end

        end
        CLEAN_H_IN_L_STATE: begin  // STEP 4

          if (index_l_h_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            H_OUT_L_ENABLE          <= 1'b1;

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

  // da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)
  always @(posedge CLK or negedge RST) begin : a_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      A_OUT_T_ENABLE       <= 1'b0;
      A_OUT_L_ENABLE       <= 1'b0;

      // Control Internal
      index_t_a_in_loop    <= ZERO_CONTROL;
      index_l_a_in_loop    <= ZERO_CONTROL;

      data_a_in_enable_int <= 1'b0;

    end else begin

      case (controller_a_in_fsm_int)
        STARTER_A_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            A_OUT_T_ENABLE          <= 1'b1;
            A_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_a_in_loop       <= ZERO_CONTROL;
            index_l_a_in_loop       <= ZERO_CONTROL;

            data_a_in_enable_int    <= 1'b0;

            // FSM Control
            controller_a_in_fsm_int <= INPUT_A_IN_T_STATE;
          end else begin
            // Control Outputs
            A_OUT_T_ENABLE <= 1'b0;
            A_OUT_L_ENABLE <= 1'b0;
          end

        end
        INPUT_A_IN_T_STATE: begin  // STEP 1

          if ((A_IN_T_ENABLE == 1'b1) && (A_IN_L_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_a_in_int[matrix_index(index_t_a_in_loop, index_l_a_in_loop)] <= A_IN;

            // FSM Control
            controller_a_in_fsm_int                                             <= CLEAN_A_IN_L_STATE;
          end

          // Control Outputs
          A_OUT_T_ENABLE <= 1'b0;
          A_OUT_L_ENABLE <= 1'b0;

        end
        INPUT_A_IN_L_STATE: begin  // STEP 2

          if (A_IN_L_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_a_in_int[matrix_index(index_t_a_in_loop, index_l_a_in_loop)] <= A_IN;

            // FSM Control
            if (index_l_a_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_a_in_fsm_int <= CLEAN_A_IN_T_STATE;
            end else begin
              controller_a_in_fsm_int <= CLEAN_A_IN_L_STATE;
            end
          end

          // Control Outputs
          A_OUT_L_ENABLE <= 1'b0;

        end
        CLEAN_A_IN_T_STATE: begin  // STEP 3

          if ((index_t_a_in_loop == SIZE_T_IN - ONE_CONTROL) && (index_l_a_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            A_OUT_T_ENABLE          <= 1'b1;
            A_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_a_in_loop       <= ZERO_CONTROL;
            index_l_a_in_loop       <= ZERO_CONTROL;

            data_a_in_enable_int    <= 1'b1;

            // FSM Control
            controller_a_in_fsm_int <= STARTER_A_IN_STATE;
          end else if ((index_t_a_in_loop < SIZE_T_IN - ONE_CONTROL) && (index_l_a_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            A_OUT_T_ENABLE          <= 1'b1;
            A_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_a_in_loop       <= index_t_a_in_loop + ONE_CONTROL;
            index_l_a_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_a_in_fsm_int <= INPUT_A_IN_T_STATE;
          end

        end
        CLEAN_A_IN_L_STATE: begin  // STEP 4

          if (index_l_a_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            A_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_l_a_in_loop       <= index_l_a_in_loop + ONE_CONTROL;

            // FSM Control
            controller_a_in_fsm_int <= INPUT_A_IN_L_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_a_in_fsm_int <= STARTER_A_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : i_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      I_OUT_T_ENABLE       <= 1'b0;
      I_OUT_L_ENABLE       <= 1'b0;

      // Control Internal
      index_t_i_in_loop    <= ZERO_CONTROL;
      index_l_i_in_loop    <= ZERO_CONTROL;

      data_i_in_enable_int <= 1'b0;

    end else begin

      case (controller_i_in_fsm_int)
        STARTER_I_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            I_OUT_T_ENABLE          <= 1'b1;
            I_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_i_in_loop       <= ZERO_CONTROL;
            index_l_i_in_loop       <= ZERO_CONTROL;

            data_i_in_enable_int    <= 1'b0;

            // FSM Control
            controller_i_in_fsm_int <= INPUT_I_IN_T_STATE;
          end else begin
            // Control Outputs
            I_OUT_T_ENABLE <= 1'b0;
            I_OUT_L_ENABLE <= 1'b0;
          end

        end
        INPUT_I_IN_T_STATE: begin  // STEP 1

          if ((I_IN_T_ENABLE == 1'b1) && (I_IN_L_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_i_in_int[matrix_index(index_t_i_in_loop, index_l_i_in_loop)] <= I_IN;

            // FSM Control
            controller_i_in_fsm_int                                             <= CLEAN_I_IN_L_STATE;
          end

          // Control Outputs
          I_OUT_T_ENABLE <= 1'b0;
          I_OUT_L_ENABLE <= 1'b0;

        end
        INPUT_I_IN_L_STATE: begin  // STEP 2

          if (I_IN_L_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_i_in_int[matrix_index(index_t_i_in_loop, index_l_i_in_loop)] <= I_IN;

            // FSM Control
            if (index_l_i_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_i_in_fsm_int <= CLEAN_I_IN_T_STATE;
            end else begin
              controller_i_in_fsm_int <= CLEAN_I_IN_L_STATE;
            end
          end

          // Control Outputs
          I_OUT_L_ENABLE <= 1'b0;

        end
        CLEAN_I_IN_T_STATE: begin  // STEP 3

          if ((index_t_i_in_loop == SIZE_T_IN - ONE_CONTROL) && (index_l_i_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            I_OUT_T_ENABLE          <= 1'b1;
            I_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_i_in_loop       <= ZERO_CONTROL;
            index_l_i_in_loop       <= ZERO_CONTROL;

            data_i_in_enable_int    <= 1'b1;

            // FSM Control
            controller_i_in_fsm_int <= STARTER_I_IN_STATE;
          end else if ((index_t_i_in_loop < SIZE_T_IN - ONE_CONTROL) && (index_l_i_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            I_OUT_T_ENABLE          <= 1'b1;
            I_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_i_in_loop       <= index_t_i_in_loop + ONE_CONTROL;
            index_l_i_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_i_in_fsm_int <= INPUT_I_IN_T_STATE;
          end

        end
        CLEAN_I_IN_L_STATE: begin  // STEP 4

          if (index_l_i_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            I_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_l_i_in_loop       <= index_l_i_in_loop + ONE_CONTROL;

            // FSM Control
            controller_i_in_fsm_int <= INPUT_I_IN_L_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_i_in_fsm_int <= STARTER_I_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : s_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      S_OUT_T_ENABLE       <= 1'b0;
      S_OUT_L_ENABLE       <= 1'b0;

      // Control Internal
      index_t_s_in_loop    <= ZERO_CONTROL;
      index_l_s_in_loop    <= ZERO_CONTROL;

      data_s_in_enable_int <= 1'b0;

    end else begin

      case (controller_s_in_fsm_int)
        STARTER_S_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            S_OUT_T_ENABLE          <= 1'b1;
            S_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_s_in_loop       <= ZERO_CONTROL;
            index_l_s_in_loop       <= ZERO_CONTROL;

            data_s_in_enable_int    <= 1'b0;

            // FSM Control
            controller_s_in_fsm_int <= INPUT_S_IN_T_STATE;
          end else begin
            // Control Outputs
            S_OUT_T_ENABLE <= 1'b0;
            S_OUT_L_ENABLE <= 1'b0;
          end

        end
        INPUT_S_IN_T_STATE: begin  // STEP 1

          if ((S_IN_T_ENABLE == 1'b1) && (S_IN_L_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_s_in_int[matrix_index(index_t_s_in_loop, index_l_s_in_loop)] <= S_IN;

            // FSM Control
            controller_s_in_fsm_int                                             <= CLEAN_S_IN_L_STATE;
          end

          // Control Outputs
          S_OUT_T_ENABLE <= 1'b0;
          S_OUT_L_ENABLE <= 1'b0;

        end
        INPUT_S_IN_L_STATE: begin  // STEP 2

          if (S_IN_L_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_s_in_int[matrix_index(index_t_s_in_loop, index_l_s_in_loop)] <= S_IN;

            // FSM Control
            if (index_l_s_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_s_in_fsm_int <= CLEAN_S_IN_T_STATE;
            end else begin
              controller_s_in_fsm_int <= CLEAN_S_IN_L_STATE;
            end
          end

          // Control Outputs
          S_OUT_L_ENABLE <= 1'b0;

        end
        CLEAN_S_IN_T_STATE: begin  // STEP 3

          if ((index_t_s_in_loop == SIZE_T_IN - ONE_CONTROL) && (index_l_s_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            S_OUT_T_ENABLE          <= 1'b1;
            S_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_s_in_loop       <= ZERO_CONTROL;
            index_l_s_in_loop       <= ZERO_CONTROL;

            data_s_in_enable_int    <= 1'b1;

            // FSM Control
            controller_s_in_fsm_int <= STARTER_S_IN_STATE;
          end else if ((index_t_s_in_loop < SIZE_T_IN - ONE_CONTROL) && (index_l_s_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            S_OUT_T_ENABLE          <= 1'b1;
            S_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_s_in_loop       <= index_t_s_in_loop + ONE_CONTROL;
            index_l_s_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_s_in_fsm_int <= INPUT_S_IN_T_STATE;
          end

        end
        CLEAN_S_IN_L_STATE: begin  // STEP 4

          if (index_l_s_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            S_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_l_s_in_loop       <= index_l_s_in_loop + ONE_CONTROL;

            // FSM Control
            controller_s_in_fsm_int <= INPUT_S_IN_L_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_s_in_fsm_int <= STARTER_S_IN_STATE;
        end
      endcase
    end
  end

  // dW(l;x) = summation(do(t;l) · x(t;x))[t in 0 to T]
  always @(posedge CLK or negedge RST) begin : w_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      W_OUT              <= ZERO_DATA;

      // Control Outputs
      ready_w_out_driver <= 1'b0;

      W_OUT_L_ENABLE     <= 1'b0;
      W_OUT_X_ENABLE     <= 1'b0;

      // Control Internal
      index_l_w_out_loop <= ZERO_CONTROL;
      index_x_w_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_w_out_fsm_int)
        STARTER_W_OUT_STATE: begin  // STEP 0
          W_OUT_L_ENABLE <= 1'b0;
          W_OUT_X_ENABLE <= 1'b0;
          if (START == 1'b1) begin
            ready_w_out_driver <= 1'b0;
          end else if (ready_w_out_driver == 1'b0 && data_x_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1 && data_i_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1) begin
            // Data Internal
            matrix_w_out_int         <= function_model_lstm_activation_w_trainer(SIZE_T_IN, SIZE_X_IN, SIZE_L_IN, matrix_x_in_int, matrix_a_in_int, matrix_i_in_int, matrix_s_in_int);

            // Control Internal
            index_l_w_out_loop       <= ZERO_CONTROL;
            index_x_w_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= CLEAN_W_OUT_L_STATE;
          end

        end
        CLEAN_W_OUT_L_STATE: begin  // STEP 1
          // Control Outputs
          W_OUT_L_ENABLE           <= 1'b0;
          W_OUT_X_ENABLE           <= 1'b0;

          // FSM Control
          controller_w_out_fsm_int <= OUTPUT_W_OUT_X_STATE;

        end
        CLEAN_W_OUT_X_STATE: begin  // STEP 2

          // Control Outputs
          W_OUT_X_ENABLE <= 1'b0;

          // FSM Control
          if (index_x_w_out_loop == SIZE_X_IN - ONE_CONTROL) begin
            controller_w_out_fsm_int <= OUTPUT_W_OUT_L_STATE;
          end else begin
            controller_w_out_fsm_int <= OUTPUT_W_OUT_X_STATE;
          end

        end
        OUTPUT_W_OUT_L_STATE: begin  // STEP 3

          if ((index_l_w_out_loop == SIZE_L_IN - ONE_CONTROL) && (index_x_w_out_loop == SIZE_X_IN - ONE_CONTROL)) begin
            // Data Outputs
            W_OUT                    <= matrix_w_out_int[matrix_index(index_l_w_out_loop, index_x_w_out_loop)];

            // Control Outputs
            ready_w_out_driver       <= 1'b1;

            W_OUT_L_ENABLE           <= 1'b1;
            W_OUT_X_ENABLE           <= 1'b1;

            // Control Internal
            index_l_w_out_loop       <= ZERO_CONTROL;
            index_x_w_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STARTER_W_OUT_STATE;
          end else if ((index_l_w_out_loop < SIZE_L_IN - ONE_CONTROL) && (index_x_w_out_loop == SIZE_X_IN - ONE_CONTROL)) begin
            // Data Outputs
            W_OUT                    <= matrix_w_out_int[matrix_index(index_l_w_out_loop, index_x_w_out_loop)];

            // Control Outputs
            W_OUT_L_ENABLE           <= 1'b1;
            W_OUT_X_ENABLE           <= 1'b1;

            // Control Internal
            index_l_w_out_loop       <= index_l_w_out_loop + ONE_CONTROL;
            index_x_w_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= CLEAN_W_OUT_L_STATE;
          end

        end
        OUTPUT_W_OUT_X_STATE: begin  // STEP 4

          if (index_x_w_out_loop < SIZE_X_IN - ONE_CONTROL) begin
            // Control Outputs
            W_OUT_X_ENABLE           <= 1'b1;

            // Control Internal
            index_x_w_out_loop       <= index_x_w_out_loop + ONE_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= CLEAN_W_OUT_X_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_w_out_fsm_int <= STARTER_W_OUT_STATE;
        end
      endcase
    end
  end

  // dK(l;i;k) = summation(do(t;l) · r(t;i;k))[t in 0 to T-1]
  always @(posedge CLK or negedge RST) begin : k_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      K_OUT              <= ZERO_DATA;

      // Control Outputs
      ready_k_out_driver <= 1'b0;

      K_OUT_L_ENABLE     <= 1'b0;
      K_OUT_I_ENABLE     <= 1'b0;
      K_OUT_K_ENABLE     <= 1'b0;

      // Control Internal
      index_l_k_out_loop <= ZERO_CONTROL;
      index_i_k_out_loop <= ZERO_CONTROL;
      index_k_k_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_k_out_fsm_int)
        STARTER_K_OUT_STATE: begin  // STEP 0
          K_OUT_L_ENABLE <= 1'b0;
          K_OUT_I_ENABLE <= 1'b0;
          K_OUT_K_ENABLE <= 1'b0;
          if (START == 1'b1) begin
            ready_k_out_driver <= 1'b0;
          end else if (ready_k_out_driver == 1'b0 && data_r_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1 && data_i_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1) begin
            // Data Internal
            tensor_k_out_int         <= function_model_lstm_activation_k_trainer(SIZE_T_IN, SIZE_W_IN, SIZE_L_IN, SIZE_R_IN, tensor_r_in_int, matrix_a_in_int, matrix_i_in_int, matrix_s_in_int);

            // Control Internal
            index_l_k_out_loop       <= ZERO_CONTROL;
            index_i_k_out_loop       <= ZERO_CONTROL;
            index_k_k_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_k_out_fsm_int <= CLEAN_K_OUT_L_STATE;
          end

        end
        CLEAN_K_OUT_L_STATE: begin  // STEP 1

          // Control Outputs
          K_OUT_L_ENABLE           <= 1'b0;
          K_OUT_I_ENABLE           <= 1'b0;
          K_OUT_K_ENABLE           <= 1'b0;

          // FSM Control
          controller_k_out_fsm_int <= OUTPUT_K_OUT_K_STATE;

        end
        CLEAN_K_OUT_I_STATE: begin  // STEP 2

          // Control Outputs
          K_OUT_I_ENABLE <= 1'b0;
          K_OUT_K_ENABLE <= 1'b0;

          // FSM Control
          if (index_k_k_out_loop == SIZE_W_IN - ONE_CONTROL) begin
            controller_k_out_fsm_int <= OUTPUT_K_OUT_I_STATE;
          end else begin
            controller_k_out_fsm_int <= OUTPUT_K_OUT_K_STATE;
          end

        end
        CLEAN_K_OUT_K_STATE: begin  // STEP 2

          // Control Outputs
          K_OUT_K_ENABLE <= 1'b0;

          // FSM Control
          if ((index_i_k_out_loop == SIZE_R_IN - ONE_CONTROL) && (index_k_k_out_loop == SIZE_W_IN - ONE_CONTROL)) begin
            controller_k_out_fsm_int <= OUTPUT_K_OUT_L_STATE;
          end else if (index_k_k_out_loop == SIZE_W_IN - ONE_CONTROL) begin
            controller_k_out_fsm_int <= OUTPUT_K_OUT_I_STATE;
          end else begin
            controller_k_out_fsm_int <= OUTPUT_K_OUT_K_STATE;
          end

        end
        OUTPUT_K_OUT_L_STATE: begin  // STEP 3

          if ((index_l_k_out_loop == SIZE_L_IN - ONE_CONTROL) && (index_i_k_out_loop == SIZE_R_IN - ONE_CONTROL) && (index_k_k_out_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Data Outputs
            K_OUT                    <= tensor_k_out_int[tensor_index(index_l_k_out_loop, index_i_k_out_loop, index_k_k_out_loop)];

            // Control Outputs
            ready_k_out_driver       <= 1'b1;

            K_OUT_L_ENABLE           <= 1'b1;
            K_OUT_I_ENABLE           <= 1'b1;
            K_OUT_K_ENABLE           <= 1'b1;

            // Control Internal
            index_l_k_out_loop       <= ZERO_CONTROL;
            index_i_k_out_loop       <= ZERO_CONTROL;
            index_k_k_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_k_out_fsm_int <= STARTER_K_OUT_STATE;
          end else if ((index_l_k_out_loop < SIZE_L_IN - ONE_CONTROL) && (index_i_k_out_loop == SIZE_R_IN - ONE_CONTROL) && (index_k_k_out_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Data Outputs
            K_OUT                    <= tensor_k_out_int[tensor_index(index_l_k_out_loop, index_i_k_out_loop, index_k_k_out_loop)];

            // Control Outputs
            K_OUT_L_ENABLE           <= 1'b1;
            K_OUT_I_ENABLE           <= 1'b1;
            K_OUT_K_ENABLE           <= 1'b1;

            // Control Internal
            index_l_k_out_loop       <= index_l_k_out_loop + ONE_CONTROL;
            index_i_k_out_loop       <= ZERO_CONTROL;
            index_k_k_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_k_out_fsm_int <= CLEAN_K_OUT_L_STATE;
          end

        end
        OUTPUT_K_OUT_I_STATE: begin  // STEP 3

          if ((index_i_k_out_loop < SIZE_R_IN - ONE_CONTROL) && (index_k_k_out_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Data Outputs
            K_OUT                    <= tensor_k_out_int[tensor_index(index_l_k_out_loop, index_i_k_out_loop, index_k_k_out_loop)];

            // Control Outputs
            K_OUT_I_ENABLE           <= 1'b1;
            K_OUT_K_ENABLE           <= 1'b1;

            // Control Internal
            index_i_k_out_loop       <= index_i_k_out_loop + ONE_CONTROL;
            index_k_k_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_k_out_fsm_int <= CLEAN_K_OUT_I_STATE;
          end

        end
        OUTPUT_K_OUT_K_STATE: begin  // STEP 4

          if (index_k_k_out_loop < SIZE_W_IN - ONE_CONTROL) begin
            // Data Outputs
            K_OUT                    <= tensor_k_out_int[tensor_index(index_l_k_out_loop, index_i_k_out_loop, index_k_k_out_loop)];

            // Control Outputs
            K_OUT_K_ENABLE           <= 1'b1;

            // Control Internal
            index_k_k_out_loop       <= index_k_k_out_loop + ONE_CONTROL;

            // FSM Control
            controller_k_out_fsm_int <= CLEAN_K_OUT_K_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_k_out_fsm_int <= STARTER_K_OUT_STATE;
        end
      endcase
    end
  end

  // dD(l;i;m) = summation(do(t;l) · rho(t;i;m))[t in 0 to T-1]
  always @(posedge CLK or negedge RST) begin : d_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      D_OUT              <= ZERO_DATA;

      // Control Outputs
      ready_d_out_driver <= 1'b0;

      D_OUT_L_ENABLE     <= 1'b0;
      D_OUT_I_ENABLE     <= 1'b0;
      D_OUT_M_ENABLE     <= 1'b0;

      // Control Internal
      index_l_d_out_loop <= ZERO_CONTROL;
      index_i_d_out_loop <= ZERO_CONTROL;
      index_m_d_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_d_out_fsm_int)
        STARTER_D_OUT_STATE: begin  // STEP 0
          D_OUT_L_ENABLE <= 1'b0;
          D_OUT_I_ENABLE <= 1'b0;
          D_OUT_M_ENABLE <= 1'b0;
          if (START == 1'b1) begin
            ready_d_out_driver <= 1'b0;
          end else if (ready_d_out_driver == 1'b0 && data_rho_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1 && data_i_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1) begin
            // Data Internal
            tensor_d_out_int         <= function_model_lstm_activation_d_trainer(SIZE_T_IN, SIZE_L_IN, SIZE_R_IN, SIZE_M_IN, tensor_rho_in_int, matrix_a_in_int, matrix_i_in_int, matrix_s_in_int);

            // Control Internal
            index_l_d_out_loop       <= ZERO_CONTROL;
            index_i_d_out_loop       <= ZERO_CONTROL;
            index_m_d_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_d_out_fsm_int <= CLEAN_D_OUT_L_STATE;
          end

        end
        CLEAN_D_OUT_L_STATE: begin  // STEP 1

          // Control Outputs
          D_OUT_L_ENABLE           <= 1'b0;
          D_OUT_I_ENABLE           <= 1'b0;
          D_OUT_M_ENABLE           <= 1'b0;

          // FSM Control
          controller_d_out_fsm_int <= OUTPUT_D_OUT_M_STATE;

        end
        CLEAN_D_OUT_I_STATE: begin  // STEP 2

          // Control Outputs
          D_OUT_I_ENABLE <= 1'b0;
          D_OUT_M_ENABLE <= 1'b0;

          // FSM Control
          if (index_m_d_out_loop == SIZE_M_IN - ONE_CONTROL) begin
            controller_d_out_fsm_int <= OUTPUT_D_OUT_I_STATE;
          end else begin
            controller_d_out_fsm_int <= OUTPUT_D_OUT_M_STATE;
          end

        end
        CLEAN_D_OUT_M_STATE: begin  // STEP 2

          // Control Outputs
          D_OUT_M_ENABLE <= 1'b0;

          // FSM Control
          if ((index_i_d_out_loop == SIZE_R_IN - ONE_CONTROL) && (index_m_d_out_loop == SIZE_M_IN - ONE_CONTROL)) begin
            controller_d_out_fsm_int <= OUTPUT_D_OUT_L_STATE;
          end else if (index_m_d_out_loop == SIZE_M_IN - ONE_CONTROL) begin
            controller_d_out_fsm_int <= OUTPUT_D_OUT_I_STATE;
          end else begin
            controller_d_out_fsm_int <= OUTPUT_D_OUT_M_STATE;
          end

        end
        OUTPUT_D_OUT_L_STATE: begin  // STEP 3

          if ((index_l_d_out_loop == SIZE_L_IN - ONE_CONTROL) && (index_i_d_out_loop == SIZE_R_IN - ONE_CONTROL) && (index_m_d_out_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Data Outputs
            D_OUT                    <= tensor_d_out_int[tensor_index(index_l_d_out_loop, index_i_d_out_loop, index_m_d_out_loop)];

            // Control Outputs
            ready_d_out_driver       <= 1'b1;

            D_OUT_L_ENABLE           <= 1'b1;
            D_OUT_I_ENABLE           <= 1'b1;
            D_OUT_M_ENABLE           <= 1'b1;

            // Control Internal
            index_l_d_out_loop       <= ZERO_CONTROL;
            index_i_d_out_loop       <= ZERO_CONTROL;
            index_m_d_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_d_out_fsm_int <= STARTER_D_OUT_STATE;
          end else if ((index_l_d_out_loop < SIZE_L_IN - ONE_CONTROL) && (index_i_d_out_loop == SIZE_R_IN - ONE_CONTROL) && (index_m_d_out_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Data Outputs
            D_OUT                    <= tensor_d_out_int[tensor_index(index_l_d_out_loop, index_i_d_out_loop, index_m_d_out_loop)];

            // Control Outputs
            D_OUT_L_ENABLE           <= 1'b1;
            D_OUT_I_ENABLE           <= 1'b1;
            D_OUT_M_ENABLE           <= 1'b1;

            // Control Internal
            index_l_d_out_loop       <= index_l_d_out_loop + ONE_CONTROL;
            index_i_d_out_loop       <= ZERO_CONTROL;
            index_m_d_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_d_out_fsm_int <= CLEAN_D_OUT_L_STATE;
          end

        end
        OUTPUT_D_OUT_I_STATE: begin  // STEP 3

          if ((index_i_d_out_loop < SIZE_R_IN - ONE_CONTROL) && (index_m_d_out_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Data Outputs
            D_OUT                    <= tensor_d_out_int[tensor_index(index_l_d_out_loop, index_i_d_out_loop, index_m_d_out_loop)];

            // Control Outputs
            D_OUT_I_ENABLE           <= 1'b1;
            D_OUT_M_ENABLE           <= 1'b1;

            // Control Internal
            index_i_d_out_loop       <= index_i_d_out_loop + ONE_CONTROL;
            index_m_d_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_d_out_fsm_int <= CLEAN_D_OUT_I_STATE;
          end

        end
        OUTPUT_D_OUT_M_STATE: begin  // STEP 4

          if (index_m_d_out_loop < SIZE_M_IN - ONE_CONTROL) begin
            // Data Outputs
            D_OUT                    <= tensor_d_out_int[tensor_index(index_l_d_out_loop, index_i_d_out_loop, index_m_d_out_loop)];

            // Control Outputs
            D_OUT_M_ENABLE           <= 1'b1;

            // Control Internal
            index_m_d_out_loop       <= index_m_d_out_loop + ONE_CONTROL;

            // FSM Control
            controller_d_out_fsm_int <= CLEAN_D_OUT_M_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_d_out_fsm_int <= STARTER_D_OUT_STATE;
        end
      endcase
    end
  end

  // dU(l;m) = summation(do(t+1;l) · h(t;m))[t in 0 to T-1]
  always @(posedge CLK or negedge RST) begin : u_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      U_OUT              <= ZERO_DATA;

      // Control Outputs
      ready_u_out_driver <= 1'b0;

      U_OUT_L_ENABLE     <= 1'b0;
      U_OUT_P_ENABLE     <= 1'b0;

      // Control Internal
      index_l_u_out_loop <= ZERO_CONTROL;
      index_p_u_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_u_out_fsm_int)
        STARTER_U_OUT_STATE: begin  // STEP 0
          U_OUT_L_ENABLE <= 1'b0;
          U_OUT_P_ENABLE <= 1'b0;
          if (START == 1'b1) begin
            ready_u_out_driver <= 1'b0;
          end else if (ready_u_out_driver == 1'b0 && data_h_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1 && data_i_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1) begin
            // Data Internal
            matrix_u_out_int         <= function_model_lstm_activation_u_trainer(SIZE_T_IN, SIZE_L_IN, matrix_h_in_int, matrix_a_in_int, matrix_i_in_int, matrix_s_in_int);

            // Control Internal
            index_l_u_out_loop       <= ZERO_CONTROL;
            index_p_u_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_u_out_fsm_int <= CLEAN_U_OUT_L_STATE;
          end

        end
        CLEAN_U_OUT_L_STATE: begin  // STEP 1
          // Control Outputs
          U_OUT_L_ENABLE           <= 1'b0;
          U_OUT_P_ENABLE           <= 1'b0;

          // FSM Control
          controller_u_out_fsm_int <= OUTPUT_U_OUT_P_STATE;

        end
        CLEAN_U_OUT_P_STATE: begin  // STEP 2

          // Control Outputs
          U_OUT_P_ENABLE <= 1'b0;

          // FSM Control
          if (index_p_u_out_loop == SIZE_L_IN - ONE_CONTROL) begin
            controller_u_out_fsm_int <= OUTPUT_U_OUT_L_STATE;
          end else begin
            controller_u_out_fsm_int <= OUTPUT_U_OUT_P_STATE;
          end

        end
        OUTPUT_U_OUT_L_STATE: begin  // STEP 3

          if ((index_l_u_out_loop == SIZE_L_IN - ONE_CONTROL) && (index_p_u_out_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Data Outputs
            U_OUT                    <= matrix_u_out_int[matrix_index(index_l_u_out_loop, index_p_u_out_loop)];

            // Control Outputs
            ready_u_out_driver       <= 1'b1;

            U_OUT_L_ENABLE           <= 1'b1;
            U_OUT_P_ENABLE           <= 1'b1;

            // Control Internal
            index_l_u_out_loop       <= ZERO_CONTROL;
            index_p_u_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_u_out_fsm_int <= STARTER_U_OUT_STATE;
          end else if ((index_l_u_out_loop < SIZE_L_IN - ONE_CONTROL) && (index_p_u_out_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Data Outputs
            U_OUT                    <= matrix_u_out_int[matrix_index(index_l_u_out_loop, index_p_u_out_loop)];

            // Control Outputs
            U_OUT_L_ENABLE           <= 1'b1;
            U_OUT_P_ENABLE           <= 1'b1;

            // Control Internal
            index_l_u_out_loop       <= index_l_u_out_loop + ONE_CONTROL;
            index_p_u_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_u_out_fsm_int <= CLEAN_U_OUT_L_STATE;
          end

        end
        OUTPUT_U_OUT_P_STATE: begin  // STEP 4

          if (index_p_u_out_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Data Outputs
            U_OUT                    <= matrix_u_out_int[matrix_index(index_l_u_out_loop, index_p_u_out_loop)];

            // Control Outputs
            U_OUT_P_ENABLE           <= 1'b1;

            // Control Internal
            index_p_u_out_loop       <= index_p_u_out_loop + ONE_CONTROL;

            // FSM Control
            controller_u_out_fsm_int <= CLEAN_U_OUT_P_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_u_out_fsm_int <= STARTER_U_OUT_STATE;
        end
      endcase
    end
  end

  // dV(l;s) = summation(do(t;l) · xi(t;s))[t in 0 to T]
  always @(posedge CLK or negedge RST) begin : v_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      V_OUT              <= ZERO_DATA;

      // Control Outputs
      ready_v_out_driver <= 1'b0;

      V_OUT_L_ENABLE     <= 1'b0;
      V_OUT_S_ENABLE     <= 1'b0;

      // Control Internal
      index_l_v_out_loop <= ZERO_CONTROL;
      index_s_v_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_v_out_fsm_int)
        STARTER_V_OUT_STATE: begin  // STEP 0
          V_OUT_L_ENABLE <= 1'b0;
          V_OUT_S_ENABLE <= 1'b0;
          if (START == 1'b1) begin
            ready_v_out_driver <= 1'b0;
          end else if (ready_v_out_driver == 1'b0 && data_xi_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1 && data_i_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1) begin
            // Data Internal
            matrix_v_out_int         <= function_model_lstm_activation_v_trainer(SIZE_T_IN, SIZE_L_IN, SIZE_S_IN, matrix_xi_in_int, matrix_a_in_int, matrix_i_in_int, matrix_s_in_int);

            // Control Internal
            index_l_v_out_loop       <= ZERO_CONTROL;
            index_s_v_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_v_out_fsm_int <= CLEAN_V_OUT_L_STATE;
          end

        end
        CLEAN_V_OUT_L_STATE: begin  // STEP 1

          // Control Outputs
          V_OUT_L_ENABLE           <= 1'b0;
          V_OUT_S_ENABLE           <= 1'b0;

          // FSM Control
          controller_v_out_fsm_int <= OUTPUT_V_OUT_S_STATE;

        end
        CLEAN_V_OUT_S_STATE: begin  // STEP 2

          // Control Outputs
          V_OUT_S_ENABLE <= 1'b0;

          // FSM Control
          if (index_s_v_out_loop == SIZE_S_IN - ONE_CONTROL) begin
            controller_v_out_fsm_int <= OUTPUT_V_OUT_L_STATE;
          end else begin
            controller_v_out_fsm_int <= OUTPUT_V_OUT_S_STATE;
          end

        end
        OUTPUT_V_OUT_L_STATE: begin  // STEP 3

          if ((index_l_v_out_loop == SIZE_L_IN - ONE_CONTROL) && (index_s_v_out_loop == SIZE_S_IN - ONE_CONTROL)) begin
            // Data Outputs
            V_OUT                    <= matrix_v_out_int[matrix_index(index_l_v_out_loop, index_s_v_out_loop)];

            // Control Outputs
            ready_v_out_driver       <= 1'b1;

            V_OUT_L_ENABLE           <= 1'b1;
            V_OUT_S_ENABLE           <= 1'b1;

            // Control Internal
            index_l_v_out_loop       <= ZERO_CONTROL;
            index_s_v_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_v_out_fsm_int <= STARTER_V_OUT_STATE;
          end else if ((index_l_v_out_loop < SIZE_L_IN - ONE_CONTROL) && (index_s_v_out_loop == SIZE_S_IN - ONE_CONTROL)) begin
            // Data Outputs
            V_OUT                    <= matrix_v_out_int[matrix_index(index_l_v_out_loop, index_s_v_out_loop)];

            // Control Outputs
            V_OUT_L_ENABLE           <= 1'b1;
            V_OUT_S_ENABLE           <= 1'b1;

            // Control Internal
            index_l_v_out_loop       <= index_l_v_out_loop + ONE_CONTROL;
            index_s_v_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_v_out_fsm_int <= CLEAN_V_OUT_L_STATE;
          end

        end
        OUTPUT_V_OUT_S_STATE: begin  // STEP 4

          if (index_s_v_out_loop < SIZE_S_IN - ONE_CONTROL) begin
            // Data Outputs
            V_OUT                    <= matrix_v_out_int[matrix_index(index_l_v_out_loop, index_s_v_out_loop)];

            // Control Outputs
            V_OUT_S_ENABLE           <= 1'b1;

            // Control Internal
            index_s_v_out_loop       <= index_s_v_out_loop + ONE_CONTROL;

            // FSM Control
            controller_v_out_fsm_int <= CLEAN_V_OUT_S_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_v_out_fsm_int <= STARTER_V_OUT_STATE;
        end
      endcase
    end
  end

  // db(l) = summation(do(t;l))[t in 0 to T]
  always @(posedge CLK or negedge RST) begin : b_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      B_OUT              <= ZERO_DATA;

      // Control Outputs
      ready_b_out_driver <= 1'b0;

      B_OUT_L_ENABLE     <= 1'b0;

      // Control Internal
      index_l_b_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_b_out_fsm_int)
        STARTER_B_OUT_STATE: begin  // STEP 0
          B_OUT_L_ENABLE <= 1'b0;
          if (START == 1'b1) begin
            ready_b_out_driver <= 1'b0;
          end else if (ready_b_out_driver == 1'b0 && data_h_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1 && data_i_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1) begin
            // Control Internal
            vector_b_out_int         <= function_model_lstm_activation_b_trainer(SIZE_T_IN, SIZE_L_IN, matrix_a_in_int, matrix_i_in_int, matrix_s_in_int);

            // Control Internal
            index_l_b_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= CLEAN_B_OUT_L_STATE;
          end

        end
        CLEAN_B_OUT_L_STATE: begin  // STEP 1
          // Control Outputs
          B_OUT_L_ENABLE           <= 1'b0;

          // FSM Control
          controller_b_out_fsm_int <= OUTPUT_B_OUT_L_STATE;

        end
        OUTPUT_B_OUT_L_STATE: begin  // STEP 2

          if (index_l_b_out_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Data Outputs
            B_OUT                    <= vector_b_out_int[index_l_b_out_loop];

            // Control Outputs
            ready_b_out_driver       <= 1'b1;

            B_OUT_L_ENABLE           <= 1'b1;

            // Control Internal
            index_l_b_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= STARTER_B_OUT_STATE;
          end else if (index_l_b_out_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Data Outputs
            B_OUT                    <= vector_b_out_int[index_l_b_out_loop];

            // Control Outputs
            B_OUT_L_ENABLE           <= 1'b1;

            // Control Internal
            index_l_b_out_loop       <= index_l_b_out_loop + ONE_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= CLEAN_B_OUT_L_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_b_out_fsm_int <= STARTER_B_OUT_STATE;
        end
      endcase
    end
  end

endmodule
