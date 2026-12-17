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

module accelerator_forget_gate_vector #(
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

  output reg F_OUT_ENABLE,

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

  output reg [DATA_SIZE-1:0] F_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;
  import accelerator_lstm_controller_verilog_pkg::*;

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
  // F_OUT [L]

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
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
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

  // Ops

  // K(i;l;k)*r(t;i;k)
  typedef enum logic [1:0] {
    STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION_STATE,
    ENABLER_FIRST_TENSOR_MATRIX_CONVOLUTION_STATE,
    OPERATION_FIRST_TENSOR_MATRIX_CONVOLUTION_STATE
  } controller_first_tensor_matrix_convolution_fsm;

  typedef enum logic [1:0] {
    STARTER_FIRST_VECTOR_SUMMATION_STATE,
    ENABLER_FIRST_VECTOR_SUMMATION_STATE,
    OPERATION_FIRST_VECTOR_SUMMATION_STATE
  } controller_first_vector_summation_fsm;

  // W(l;x)*x(t;x)
  typedef enum logic [1:0] {
    STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION_STATE,
    ENABLER_FIRST_MATRIX_VECTOR_CONVOLUTION_STATE,
    OPERATION_FIRST_MATRIX_VECTOR_CONVOLUTION_STATE
  } controller_first_matrix_vector_convolution_fsm;

  typedef enum logic [1:0] {
    STARTER_FIRST_VECTOR_FLOAT_ADDER_STATE,
    ENABLER_FIRST_VECTOR_FLOAT_ADDER_STATE,
    OPERATION_FIRST_VECTOR_FLOAT_ADDER_STATE
  } controller_first_vector_float_adder_fsm;

  // V(l;s)*xi(t;s)
  typedef enum logic [1:0] {
    STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION_STATE,
    ENABLER_SECOND_MATRIX_VECTOR_CONVOLUTION_STATE,
    OPERATION_SECOND_MATRIX_VECTOR_CONVOLUTION_STATE
  } controller_second_matrix_vector_convolution_fsm;

  typedef enum logic [1:0] {
    STARTER_SECOND_VECTOR_FLOAT_ADDER_STATE,
    ENABLER_SECOND_VECTOR_FLOAT_ADDER_STATE,
    OPERATION_SECOND_VECTOR_FLOAT_ADDER_STATE
  } controller_second_vector_float_adder_fsm;

  // D(i;l;m)*rho(t;i;m)
  typedef enum logic [1:0] {
    STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION_STATE,
    ENABLER_SECOND_TENSOR_MATRIX_CONVOLUTION_STATE,
    OPERATION_SECOND_TENSOR_MATRIX_CONVOLUTION_STATE
  } controller_second_tensor_matrix_convolution_fsm;

  typedef enum logic [1:0] {
    STARTER_SECOND_VECTOR_SUMMATION_STATE,
    ENABLER_SECOND_VECTOR_SUMMATION_STATE,
    OPERATION_SECOND_VECTOR_SUMMATION_STATE
  } controller_second_vector_summation_fsm;

  // b(l)
  typedef enum logic [1:0] {
    STARTER_THIRD_VECTOR_FLOAT_ADDER_STATE,
    ENABLER_THIRD_VECTOR_FLOAT_ADDER_STATE,
    OPERATION_THIRD_VECTOR_FLOAT_ADDER_STATE
  } controller_third_vector_float_adder_fsm;

  typedef enum logic [1:0] {
    STARTER_FOURTH_VECTOR_FLOAT_ADDER_STATE,
    ENABLER_FOURTH_VECTOR_FLOAT_ADDER_STATE,
    OPERATION_FOURTH_VECTOR_FLOAT_ADDER_STATE
  } controller_fourth_vector_float_adder_fsm;

  // U(l;l)*h(t-1;l)
  typedef enum logic [1:0] {
    STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION_STATE,
    ENABLER_THIRD_MATRIX_VECTOR_CONVOLUTION_STATE,
    OPERATION_THIRD_MATRIX_VECTOR_CONVOLUTION_STATE
  } controller_third_matrix_vector_convolution_fsm;

  typedef enum logic [1:0] {
    STARTER_FIVETH_VECTOR_FLOAT_ADDER_STATE,
    ENABLER_FIVETH_VECTOR_FLOAT_ADDER_STATE,
    OPERATION_FIVETH_VECTOR_FLOAT_ADDER_STATE
  } controller_fiveth_vector_float_adder_fsm;

  // logistic(f(t;l))
  typedef enum logic [1:0] {
    STARTER_VECTOR_LOGISTIC_STATE,
    ENABLER_VECTOR_LOGISTIC_STATE,
    OPERATION_VECTOR_LOGISTIC_STATE
  } controller_vector_logistic_fsm;

  // Output
  typedef enum logic [1:0] {
    STARTER_H_OUT_STATE,
    CLEAN_H_OUT_L_STATE,
    OUTPUT_H_OUT_L_STATE
  } controller_h_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  controller_w_in_fsm                                                controller_w_in_fsm_int = STARTER_W_IN_STATE;
  controller_k_in_fsm                                                controller_k_in_fsm_int = STARTER_K_IN_STATE;
  controller_u_in_fsm                                                controller_u_in_fsm_int = STARTER_U_IN_STATE;
  controller_v_in_fsm                                                controller_v_in_fsm_int = STARTER_V_IN_STATE;
  controller_d_in_fsm                                                controller_d_in_fsm_int = STARTER_D_IN_STATE;
  controller_b_in_fsm                                                controller_b_in_fsm_int = STARTER_B_IN_STATE;

  controller_x_in_fsm                                                controller_x_in_fsm_int = STARTER_X_IN_STATE;
  controller_r_in_fsm                                                controller_r_in_fsm_int = STARTER_R_IN_STATE;
  controller_xi_in_fsm                                               controller_xi_in_fsm_int = STARTER_XI_IN_STATE;
  controller_rho_in_fsm                                              controller_rho_in_fsm_int = STARTER_RHO_IN_STATE;
  controller_h_in_fsm                                                controller_h_in_fsm_int = STARTER_H_IN_STATE;

  // Ops
  controller_first_tensor_matrix_convolution_fsm                     controller_first_tensor_matrix_convolution_fsm_int = STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION_STATE;
  controller_second_tensor_matrix_convolution_fsm                    controller_second_tensor_matrix_convolution_fsm_int = STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION_STATE;
  controller_first_matrix_vector_convolution_fsm                     controller_first_matrix_vector_convolution_fsm_int = STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION_STATE;
  controller_second_matrix_vector_convolution_fsm                    controller_second_matrix_vector_convolution_fsm_int = STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION_STATE;
  controller_third_matrix_vector_convolution_fsm                     controller_third_matrix_vector_convolution_fsm_int = STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION_STATE;
  controller_first_vector_summation_fsm                              controller_first_vector_summation_fsm_int = STARTER_FIRST_VECTOR_SUMMATION_STATE;
  controller_second_vector_summation_fsm                             controller_second_vector_summation_fsm_int = STARTER_SECOND_VECTOR_SUMMATION_STATE;
  controller_first_vector_float_adder_fsm                            controller_first_vector_float_adder_fsm_int = STARTER_FIRST_VECTOR_FLOAT_ADDER_STATE;
  controller_second_vector_float_adder_fsm                           controller_second_vector_float_adder_fsm_int = STARTER_SECOND_VECTOR_FLOAT_ADDER_STATE;
  controller_third_vector_float_adder_fsm                            controller_third_vector_float_adder_fsm_int = STARTER_THIRD_VECTOR_FLOAT_ADDER_STATE;
  controller_fourth_vector_float_adder_fsm                           controller_fourth_vector_float_adder_fsm_int = STARTER_FOURTH_VECTOR_FLOAT_ADDER_STATE;
  controller_fiveth_vector_float_adder_fsm                           controller_fiveth_vector_float_adder_fsm_int = STARTER_FIVETH_VECTOR_FLOAT_ADDER_STATE;
  controller_vector_logistic_fsm                                     controller_vector_logistic_fsm_int = STARTER_VECTOR_LOGISTIC_STATE;

  // Output
  controller_h_out_fsm                                               controller_h_out_fsm_int = STARTER_H_OUT_STATE;

  // Buffer
  // Input
  matrix_buffer                                                      matrix_w_in_int;
  tensor_buffer                                                      tensor_k_in_int;
  matrix_buffer                                                      matrix_u_in_int;
  matrix_buffer                                                      matrix_v_in_int;
  tensor_buffer                                                      tensor_d_in_int;
  vector_buffer                                                      vector_b_in_int;

  vector_buffer                                                      vector_x_in_int;
  matrix_buffer                                                      matrix_r_in_int;
  vector_buffer                                                      vector_xi_in_int;
  matrix_buffer                                                      matrix_rho_in_int;
  vector_buffer                                                      vector_h_in_int;

  // Ops
  matrix_buffer                                                      matrix_one_operation_int;
  matrix_buffer                                                      matrix_two_operation_int;

  vector_buffer                                                      vector_one_operation_int;
  vector_buffer                                                      vector_two_operation_int;
  vector_buffer                                                      vector_three_operation_int;
  vector_buffer                                                      vector_four_operation_int;
  vector_buffer                                                      vector_five_operation_int;
  vector_buffer                                                      vector_six_operation_int;
  vector_buffer                                                      vector_seven_operation_int;
  vector_buffer                                                      vector_eight_operation_int;
  vector_buffer                                                      vector_nine_operation_int;
  vector_buffer                                                      vector_ten_operation_int;
  vector_buffer                                                      vector_eleven_operation_int;

  // Control Internal - Index
  // Input
  reg                                             [CONTROL_SIZE-1:0] index_l_w_in_loop;
  reg                                             [CONTROL_SIZE-1:0] index_x_w_in_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_k_in_loop;
  reg                                             [CONTROL_SIZE-1:0] index_l_k_in_loop;
  reg                                             [CONTROL_SIZE-1:0] index_k_k_in_loop;

  reg                                             [CONTROL_SIZE-1:0] index_l_u_in_loop;
  reg                                             [CONTROL_SIZE-1:0] index_p_u_in_loop;

  reg                                             [CONTROL_SIZE-1:0] index_l_v_in_loop;
  reg                                             [CONTROL_SIZE-1:0] index_s_v_in_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_d_in_loop;
  reg                                             [CONTROL_SIZE-1:0] index_l_d_in_loop;
  reg                                             [CONTROL_SIZE-1:0] index_m_d_in_loop;

  reg                                             [CONTROL_SIZE-1:0] index_l_b_in_loop;

  reg                                             [CONTROL_SIZE-1:0] index_x_x_in_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_r_in_loop;
  reg                                             [CONTROL_SIZE-1:0] index_k_r_in_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_rho_in_loop;
  reg                                             [CONTROL_SIZE-1:0] index_m_rho_in_loop;

  reg                                             [CONTROL_SIZE-1:0] index_s_xi_in_loop;

  reg                                             [CONTROL_SIZE-1:0] index_l_h_in_loop;

  // Ops
  reg                                             [CONTROL_SIZE-1:0] index_i_first_tensor_matrix_convolution_loop;
  reg                                             [CONTROL_SIZE-1:0] index_j_first_tensor_matrix_convolution_loop;
  reg                                             [CONTROL_SIZE-1:0] index_k_first_tensor_matrix_convolution_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_out_first_tensor_matrix_convolution_loop;
  reg                                             [CONTROL_SIZE-1:0] index_j_out_first_tensor_matrix_convolution_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_second_tensor_matrix_convolution_loop;
  reg                                             [CONTROL_SIZE-1:0] index_j_second_tensor_matrix_convolution_loop;
  reg                                             [CONTROL_SIZE-1:0] index_k_second_tensor_matrix_convolution_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_out_second_tensor_matrix_convolution_loop;
  reg                                             [CONTROL_SIZE-1:0] index_j_out_second_tensor_matrix_convolution_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_first_matrix_vector_convolution_loop;
  reg                                             [CONTROL_SIZE-1:0] index_j_first_matrix_vector_convolution_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_out_first_matrix_vector_convolution_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_second_matrix_vector_convolution_loop;
  reg                                             [CONTROL_SIZE-1:0] index_j_second_matrix_vector_convolution_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_out_second_matrix_vector_convolution_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_third_matrix_vector_convolution_loop;
  reg                                             [CONTROL_SIZE-1:0] index_j_third_matrix_vector_convolution_loop;

  reg                                             [CONTROL_SIZE-1:0] index_i_out_third_matrix_vector_convolution_loop;

  reg                                             [CONTROL_SIZE-1:0] index_length_first_vector_summation_loop;
  reg                                             [CONTROL_SIZE-1:0] index_first_vector_summation_loop;

  reg                                             [CONTROL_SIZE-1:0] index_out_length_first_vector_summation_loop;

  reg                                             [CONTROL_SIZE-1:0] index_length_second_vector_summation_loop;
  reg                                             [CONTROL_SIZE-1:0] index_second_vector_summation_loop;

  reg                                             [CONTROL_SIZE-1:0] index_out_length_second_vector_summation_loop;

  reg                                             [CONTROL_SIZE-1:0] index_first_vector_float_adder_loop;

  reg                                             [CONTROL_SIZE-1:0] index_second_vector_float_adder_loop;

  reg                                             [CONTROL_SIZE-1:0] index_third_vector_float_adder_loop;

  reg                                             [CONTROL_SIZE-1:0] index_fourth_vector_float_adder_loop;

  reg                                             [CONTROL_SIZE-1:0] index_fiveth_vector_float_adder_loop;

  reg                                             [CONTROL_SIZE-1:0] index_vector_logistic_loop;

  // Output
  reg                                             [CONTROL_SIZE-1:0] index_l_h_out_loop;

  // Control Internal - Enable
  // Input
  reg                                                                data_w_in_enable_int;
  reg                                                                data_k_in_enable_int;
  reg                                                                data_u_in_enable_int;
  reg                                                                data_v_in_enable_int;
  reg                                                                data_d_in_enable_int;
  reg                                                                data_b_in_enable_int;

  reg                                                                data_x_in_enable_int;
  reg                                                                data_r_in_enable_int;
  reg                                                                data_xi_in_enable_int;
  reg                                                                data_rho_in_enable_int;
  reg                                                                data_h_in_enable_int;

  // Ops
  reg                                                                data_first_tensor_matrix_convolution_enable_int;
  reg                                                                data_second_tensor_matrix_convolution_enable_int;
  reg                                                                data_first_matrix_vector_convolution_enable_int;
  reg                                                                data_second_matrix_vector_convolution_enable_int;
  reg                                                                data_third_matrix_vector_convolution_enable_int;
  reg                                                                data_first_vector_summation_enable_int;
  reg                                                                data_second_vector_summation_enable_int;
  reg                                                                data_first_vector_float_adder_enable_int;
  reg                                                                data_second_vector_float_adder_enable_int;
  reg                                                                data_third_vector_float_adder_enable_int;
  reg                                                                data_fourth_vector_float_adder_enable_int;
  reg                                                                data_fiveth_vector_float_adder_enable_int;
  reg                                                                data_vector_logistic_enable_int;

  // VECTOR ADDER
  // CONTROL
  reg                                                                start_first_vector_float_adder;
  wire                                                               ready_first_vector_float_adder;

  reg                                                                operation_first_vector_float_adder;

  reg                                                                data_a_in_enable_first_vector_float_adder;
  reg                                                                data_b_in_enable_first_vector_float_adder;

  wire                                                               data_out_enable_first_vector_float_adder;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_in_first_vector_float_adder;
  reg                                             [   DATA_SIZE-1:0] data_a_in_first_vector_float_adder;
  reg                                             [   DATA_SIZE-1:0] data_b_in_first_vector_float_adder;
  wire                                            [   DATA_SIZE-1:0] data_out_first_vector_float_adder;

  // CONTROL
  reg                                                                start_second_vector_float_adder;
  wire                                                               ready_second_vector_float_adder;

  reg                                                                operation_second_vector_float_adder;

  reg                                                                data_a_in_enable_second_vector_float_adder;
  reg                                                                data_b_in_enable_second_vector_float_adder;

  wire                                                               data_out_enable_second_vector_float_adder;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_in_second_vector_float_adder;
  reg                                             [   DATA_SIZE-1:0] data_a_in_second_vector_float_adder;
  reg                                             [   DATA_SIZE-1:0] data_b_in_second_vector_float_adder;
  wire                                            [   DATA_SIZE-1:0] data_out_second_vector_float_adder;

  // CONTROL
  reg                                                                start_third_vector_float_adder;
  wire                                                               ready_third_vector_float_adder;

  reg                                                                operation_third_vector_float_adder;

  reg                                                                data_a_in_enable_third_vector_float_adder;
  reg                                                                data_b_in_enable_third_vector_float_adder;

  wire                                                               data_out_enable_third_vector_float_adder;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_in_third_vector_float_adder;
  reg                                             [   DATA_SIZE-1:0] data_a_in_third_vector_float_adder;
  reg                                             [   DATA_SIZE-1:0] data_b_in_third_vector_float_adder;
  wire                                            [   DATA_SIZE-1:0] data_out_third_vector_float_adder;

  // CONTROL
  reg                                                                start_fourth_vector_float_adder;
  wire                                                               ready_fourth_vector_float_adder;

  reg                                                                operation_fourth_vector_float_adder;

  reg                                                                data_a_in_enable_fourth_vector_float_adder;
  reg                                                                data_b_in_enable_fourth_vector_float_adder;

  wire                                                               data_out_enable_fourth_vector_float_adder;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_in_fourth_vector_float_adder;
  reg                                             [   DATA_SIZE-1:0] data_a_in_fourth_vector_float_adder;
  reg                                             [   DATA_SIZE-1:0] data_b_in_fourth_vector_float_adder;
  wire                                            [   DATA_SIZE-1:0] data_out_fourth_vector_float_adder;

  // CONTROL
  reg                                                                start_fiveth_vector_float_adder;
  wire                                                               ready_fiveth_vector_float_adder;

  reg                                                                operation_fiveth_vector_float_adder;

  reg                                                                data_a_in_enable_fiveth_vector_float_adder;
  reg                                                                data_b_in_enable_fiveth_vector_float_adder;

  wire                                                               data_out_enable_fiveth_vector_float_adder;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_in_fiveth_vector_float_adder;
  reg                                             [   DATA_SIZE-1:0] data_a_in_fiveth_vector_float_adder;
  reg                                             [   DATA_SIZE-1:0] data_b_in_fiveth_vector_float_adder;
  wire                                            [   DATA_SIZE-1:0] data_out_fiveth_vector_float_adder;

  // VECTOR SUMMATION
  // CONTROL
  reg                                                                start_first_vector_summation;
  wire                                                               ready_first_vector_summation;

  reg                                                                data_in_enable_first_vector_summation;
  reg                                                                data_in_length_enable_first_vector_summation;

  wire                                                               data_enable_first_vector_summation;
  wire                                                               data_length_enable_first_vector_summation;

  wire                                                               data_out_enable_first_vector_summation;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_in_first_vector_summation;
  reg                                             [CONTROL_SIZE-1:0] length_in_first_vector_summation;
  reg                                             [   DATA_SIZE-1:0] data_in_first_vector_summation;
  wire                                            [   DATA_SIZE-1:0] data_out_first_vector_summation;

  // CONTROL
  reg                                                                start_second_vector_summation;
  wire                                                               ready_second_vector_summation;

  reg                                                                data_in_enable_second_vector_summation;
  reg                                                                data_in_length_enable_second_vector_summation;

  wire                                                               data_enable_second_vector_summation;
  wire                                                               data_length_enable_second_vector_summation;

  wire                                                               data_out_enable_second_vector_summation;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_in_second_vector_summation;
  reg                                             [CONTROL_SIZE-1:0] length_in_second_vector_summation;
  reg                                             [   DATA_SIZE-1:0] data_in_second_vector_summation;
  wire                                            [   DATA_SIZE-1:0] data_out_second_vector_summation;

  // TENSOR MATRIX CONVOLUTION
  // CONTROL
  reg                                                                start_first_tensor_matrix_convolution;
  wire                                                               ready_first_tensor_matrix_convolution;

  reg                                                                data_a_in_i_enable_first_tensor_matrix_convolution;
  reg                                                                data_a_in_j_enable_first_tensor_matrix_convolution;
  reg                                                                data_a_in_k_enable_first_tensor_matrix_convolution;
  reg                                                                data_b_in_i_enable_first_tensor_matrix_convolution;
  reg                                                                data_b_in_j_enable_first_tensor_matrix_convolution;

  wire                                                               data_i_enable_first_tensor_matrix_convolution;
  wire                                                               data_j_enable_first_tensor_matrix_convolution;
  wire                                                               data_k_enable_first_tensor_matrix_convolution;

  wire                                                               data_out_i_enable_first_tensor_matrix_convolution;
  wire                                                               data_out_j_enable_first_tensor_matrix_convolution;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_a_i_in_first_tensor_matrix_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_a_j_in_first_tensor_matrix_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_a_k_in_first_tensor_matrix_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_b_i_in_first_tensor_matrix_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_b_j_in_first_tensor_matrix_convolution;
  reg                                             [   DATA_SIZE-1:0] data_a_in_first_tensor_matrix_convolution;
  reg                                             [   DATA_SIZE-1:0] data_b_in_first_tensor_matrix_convolution;
  wire                                            [   DATA_SIZE-1:0] data_out_first_tensor_matrix_convolution;

  // CONTROL
  reg                                                                start_second_tensor_matrix_convolution;
  wire                                                               ready_second_tensor_matrix_convolution;

  reg                                                                data_a_in_i_enable_second_tensor_matrix_convolution;
  reg                                                                data_a_in_j_enable_second_tensor_matrix_convolution;
  reg                                                                data_a_in_k_enable_second_tensor_matrix_convolution;
  reg                                                                data_b_in_i_enable_second_tensor_matrix_convolution;
  reg                                                                data_b_in_j_enable_second_tensor_matrix_convolution;

  wire                                                               data_i_enable_second_tensor_matrix_convolution;
  wire                                                               data_j_enable_second_tensor_matrix_convolution;
  wire                                                               data_k_enable_second_tensor_matrix_convolution;

  wire                                                               data_out_i_enable_second_tensor_matrix_convolution;
  wire                                                               data_out_j_enable_second_tensor_matrix_convolution;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_a_i_in_second_tensor_matrix_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_a_j_in_second_tensor_matrix_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_a_k_in_second_tensor_matrix_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_b_i_in_second_tensor_matrix_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_b_j_in_second_tensor_matrix_convolution;
  reg                                             [   DATA_SIZE-1:0] data_a_in_second_tensor_matrix_convolution;
  reg                                             [   DATA_SIZE-1:0] data_b_in_second_tensor_matrix_convolution;
  wire                                            [   DATA_SIZE-1:0] data_out_second_tensor_matrix_convolution;

  // MATRIX VECTOR CONVOLUTION
  // CONTROL
  reg                                                                start_first_matrix_vector_convolution;
  wire                                                               ready_first_matrix_vector_convolution;

  reg                                                                data_a_in_i_enable_first_matrix_vector_convolution;
  reg                                                                data_a_in_j_enable_first_matrix_vector_convolution;
  reg                                                                data_b_in_enable_first_matrix_vector_convolution;

  wire                                                               data_i_enable_first_matrix_vector_convolution;
  wire                                                               data_j_enable_first_matrix_vector_convolution;

  wire                                                               data_out_enable_first_matrix_vector_convolution;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_a_i_in_first_matrix_vector_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_a_j_in_first_matrix_vector_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_b_in_first_matrix_vector_convolution;
  reg                                             [   DATA_SIZE-1:0] data_a_in_first_matrix_vector_convolution;
  reg                                             [   DATA_SIZE-1:0] data_b_in_first_matrix_vector_convolution;
  wire                                            [   DATA_SIZE-1:0] data_out_first_matrix_vector_convolution;

  // CONTROL
  reg                                                                start_second_matrix_vector_convolution;
  wire                                                               ready_second_matrix_vector_convolution;

  reg                                                                data_a_in_i_enable_second_matrix_vector_convolution;
  reg                                                                data_a_in_j_enable_second_matrix_vector_convolution;
  reg                                                                data_b_in_enable_second_matrix_vector_convolution;

  wire                                                               data_i_enable_second_matrix_vector_convolution;
  wire                                                               data_j_enable_second_matrix_vector_convolution;

  wire                                                               data_out_enable_second_matrix_vector_convolution;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_a_i_in_second_matrix_vector_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_a_j_in_second_matrix_vector_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_b_in_second_matrix_vector_convolution;
  reg                                             [   DATA_SIZE-1:0] data_a_in_second_matrix_vector_convolution;
  reg                                             [   DATA_SIZE-1:0] data_b_in_second_matrix_vector_convolution;
  wire                                            [   DATA_SIZE-1:0] data_out_second_matrix_vector_convolution;

  // CONTROL
  reg                                                                start_third_matrix_vector_convolution;
  wire                                                               ready_third_matrix_vector_convolution;

  reg                                                                data_a_in_i_enable_third_matrix_vector_convolution;
  reg                                                                data_a_in_j_enable_third_matrix_vector_convolution;
  reg                                                                data_b_in_enable_third_matrix_vector_convolution;

  wire                                                               data_i_enable_third_matrix_vector_convolution;
  wire                                                               data_j_enable_third_matrix_vector_convolution;

  wire                                                               data_out_enable_third_matrix_vector_convolution;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_a_i_in_third_matrix_vector_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_a_j_in_third_matrix_vector_convolution;
  reg                                             [CONTROL_SIZE-1:0] size_b_in_third_matrix_vector_convolution;
  reg                                             [   DATA_SIZE-1:0] data_a_in_third_matrix_vector_convolution;
  reg                                             [   DATA_SIZE-1:0] data_b_in_third_matrix_vector_convolution;
  wire                                            [   DATA_SIZE-1:0] data_out_third_matrix_vector_convolution;

  // VECTOR LOGISTIC
  // CONTROL
  reg                                                                start_vector_logistic;
  wire                                                               ready_vector_logistic;

  reg                                                                data_in_enable_vector_logistic;

  wire                                                               data_out_enable_vector_logistic;

  // DATA
  reg                                             [CONTROL_SIZE-1:0] size_in_vector_logistic;
  reg                                             [   DATA_SIZE-1:0] data_in_vector_logistic;
  wire                                            [   DATA_SIZE-1:0] data_out_vector_logistic;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // f(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

  // K(i;l;k)*r(t;i;k)
  // matrix_one_operation_int = first_tensor_matrix_convolution_fsm(K, r) [data_k_in_enable_int, data_r_in_enable_int]
  // vector_one_operation_int = first_vector_summation_fsm(matrix_one_operation_int) [data_first_tensor_matrix_convolution_enable_int]

  // W(l;x)*x(t;x)
  // vector_two_operation_int = first_matrix_vector_convolution_fsm(W, x) [data_w_in_enable_int, data_x_in_enable_int]
  // vector_three_operation_int = first_vector_float_adder_fsm(vector_one_operation_int, vector_two_operation_int) [data_first_vector_summation_enable_int, data_first_matrix_vector_convolution_enable_int]

  // V(l;s)*xi(t;s)
  // vector_four_operation_int = second_matrix_vector_convolution_fsm(V, xi) [data_v_in_enable_int, data_xi_in_enable_int]
  // vector_five_operation_int = second_vector_float_adder_fsm(vector_three_operation_int, vector_four_operation_int) [data_first_vector_float_adder_enable_int, data_second_matrix_vector_convolution_enable_int]

  // D(i;l;m)*rho(t;i;m)
  // matrix_two_operation_int = second_tensor_matrix_convolution_fsm(D, rho) [data_d_in_enable_int, data_rho_in_enable_int]
  // vector_six_operation_int = second_vector_summation_fsm(matrix_two_operation_int) [data_second_tensor_matrix_convolution_enable_int]

  // b(l)
  // vector_seven_operation_int = third_vector_float_adder_fsm(vector_five_operation_int, vector_six_operation_int) [data_second_vector_float_adder_enable_int, data_second_vector_summation_enable_int]
  // vector_eight_operation_int = fourth_vector_float_adder_fsm(b, vector_seven_operation_int) [data_b_in_enable_int, data_third_vector_float_adder_enable_int]

  // U(l;l)*h(t-1;l)
  // vector_nine_operation_int = third_matrix_vector_convolution_fsm(U, h) [data_u_in_enable_int, data_h_in_enable_int]
  // vector_ten_operation_int = fiveth_vector_float_adder_fsm(vector_eight_operation_int, vector_nine_operation_int) [data_third_matrix_vector_convolution_enable_int, data_fourth_vector_float_adder_enable_int]

  // logistic(f(t;l))
  // vector_eleven_operation_int = vector_logistic_fsm(vector_ten_operation_int) [data_fiveth_vector_float_adder_enable_int]

  // INPUT CONTROL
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

  // OPS CONTROL

  // K(i;l;k)*r(t;i;k)
  always @(posedge CLK or negedge RST) begin : first_tensor_matrix_convolution_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_first_tensor_matrix_convolution              <= 1'b0;

      data_a_in_i_enable_first_tensor_matrix_convolution <= 1'b0;
      data_a_in_j_enable_first_tensor_matrix_convolution <= 1'b0;
      data_a_in_k_enable_first_tensor_matrix_convolution <= 1'b0;
      data_b_in_i_enable_first_tensor_matrix_convolution <= 1'b0;
      data_b_in_j_enable_first_tensor_matrix_convolution <= 1'b0;

      data_first_tensor_matrix_convolution_enable_int    <= 1'b0;

      index_i_first_tensor_matrix_convolution_loop       <= ZERO_CONTROL;
      index_j_first_tensor_matrix_convolution_loop       <= ZERO_CONTROL;
      index_k_first_tensor_matrix_convolution_loop       <= ZERO_CONTROL;

      index_i_out_first_tensor_matrix_convolution_loop   <= ZERO_CONTROL;
      index_j_out_first_tensor_matrix_convolution_loop   <= ZERO_CONTROL;

      // Data Internal
      size_a_i_in_first_tensor_matrix_convolution        <= ZERO_CONTROL;
      size_a_j_in_first_tensor_matrix_convolution        <= ZERO_CONTROL;
      size_a_k_in_first_tensor_matrix_convolution        <= ZERO_CONTROL;
      size_b_i_in_first_tensor_matrix_convolution        <= ZERO_CONTROL;
      size_b_j_in_first_tensor_matrix_convolution        <= ZERO_CONTROL;

      data_a_in_first_tensor_matrix_convolution          <= ZERO_DATA;
      data_b_in_first_tensor_matrix_convolution          <= ZERO_DATA;

    end else begin
      case (controller_first_tensor_matrix_convolution_fsm_int)
        STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION_STATE: begin  // STEP 0
          // Control Internal
          start_first_tensor_matrix_convolution              <= 1'b0;

          data_a_in_i_enable_first_tensor_matrix_convolution <= 1'b0;
          data_a_in_j_enable_first_tensor_matrix_convolution <= 1'b0;
          data_a_in_k_enable_first_tensor_matrix_convolution <= 1'b0;
          data_b_in_i_enable_first_tensor_matrix_convolution <= 1'b0;
          data_b_in_j_enable_first_tensor_matrix_convolution <= 1'b0;

          // Data Internal
          data_a_in_first_tensor_matrix_convolution          <= ZERO_DATA;
          data_b_in_first_tensor_matrix_convolution          <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_first_tensor_matrix_convolution_enable_int    <= 1'b0;

            // FSM Control
            controller_first_tensor_matrix_convolution_fsm_int <= ENABLER_FIRST_TENSOR_MATRIX_CONVOLUTION_STATE;
          end

        end
        ENABLER_FIRST_TENSOR_MATRIX_CONVOLUTION_STATE: begin  // STEP 1

          if (data_k_in_enable_int == 1'b1 && data_r_in_enable_int == 1'b1) begin
            if (index_i_first_tensor_matrix_convolution_loop == ZERO_CONTROL && index_j_first_tensor_matrix_convolution_loop == ZERO_CONTROL && index_k_first_tensor_matrix_convolution_loop == ZERO_CONTROL) begin
              // Control Internal
              start_first_tensor_matrix_convolution            <= 1'b1;

              index_i_first_tensor_matrix_convolution_loop     <= ZERO_CONTROL;
              index_j_first_tensor_matrix_convolution_loop     <= ZERO_CONTROL;
              index_k_first_tensor_matrix_convolution_loop     <= ZERO_CONTROL;

              index_i_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_j_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

              // Data Inputs
              size_a_i_in_first_tensor_matrix_convolution      <= SIZE_R_IN;
              size_a_j_in_first_tensor_matrix_convolution      <= SIZE_L_IN;
              size_a_k_in_first_tensor_matrix_convolution      <= SIZE_W_IN;
              size_b_i_in_first_tensor_matrix_convolution      <= SIZE_R_IN;
              size_b_j_in_first_tensor_matrix_convolution      <= SIZE_W_IN;
            end

            // FSM Control
            controller_first_tensor_matrix_convolution_fsm_int <= OPERATION_FIRST_TENSOR_MATRIX_CONVOLUTION_STATE;
          end

        end
        OPERATION_FIRST_TENSOR_MATRIX_CONVOLUTION_STATE: begin  // STEP 2

          if (data_i_enable_first_tensor_matrix_convolution == 1'b1 && data_j_enable_first_tensor_matrix_convolution == 1'b1 && data_k_enable_first_tensor_matrix_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_first_tensor_matrix_convolution          <= tensor_k_in_int[tensor_index(index_i_first_tensor_matrix_convolution_loop, index_j_first_tensor_matrix_convolution_loop, index_k_first_tensor_matrix_convolution_loop)];
            data_b_in_first_tensor_matrix_convolution          <= matrix_r_in_int[matrix_index(index_i_first_tensor_matrix_convolution_loop, index_j_first_tensor_matrix_convolution_loop)];

            // Control Internal
            data_a_in_i_enable_first_tensor_matrix_convolution <= 1'b1;
            data_a_in_j_enable_first_tensor_matrix_convolution <= 1'b1;
            data_a_in_k_enable_first_tensor_matrix_convolution <= 1'b1;
            data_b_in_i_enable_first_tensor_matrix_convolution <= 1'b1;
            data_b_in_j_enable_first_tensor_matrix_convolution <= 1'b1;

            if ((index_i_first_tensor_matrix_convolution_loop == SIZE_R_IN - ONE_CONTROL) && (index_j_first_tensor_matrix_convolution_loop == SIZE_L_IN - ONE_CONTROL) && (index_k_first_tensor_matrix_convolution_loop == SIZE_W_IN - ONE_CONTROL)) begin
              index_i_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            end else if ((index_i_first_tensor_matrix_convolution_loop < SIZE_R_IN-ONE_CONTROL) && (index_j_first_tensor_matrix_convolution_loop == SIZE_L_IN-ONE_CONTROL) && (index_k_first_tensor_matrix_convolution_loop == SIZE_W_IN-ONE_CONTROL)) begin
              index_i_first_tensor_matrix_convolution_loop <= index_i_first_tensor_matrix_convolution_loop + ONE_CONTROL;
            end

            index_j_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

          end else if (data_j_enable_first_tensor_matrix_convolution == 1'b1 && data_k_enable_first_tensor_matrix_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_first_tensor_matrix_convolution          <= tensor_k_in_int[tensor_index(index_i_first_tensor_matrix_convolution_loop, index_j_first_tensor_matrix_convolution_loop, index_k_first_tensor_matrix_convolution_loop)];
            data_b_in_first_tensor_matrix_convolution          <= matrix_r_in_int[matrix_index(index_i_first_tensor_matrix_convolution_loop, index_j_first_tensor_matrix_convolution_loop)];

            // Control Internal
            data_a_in_j_enable_first_tensor_matrix_convolution <= 1'b1;
            data_a_in_k_enable_first_tensor_matrix_convolution <= 1'b1;
            data_b_in_j_enable_first_tensor_matrix_convolution <= 1'b1;

            if ((index_j_first_tensor_matrix_convolution_loop == SIZE_L_IN - ONE_CONTROL) && (index_k_first_tensor_matrix_convolution_loop == SIZE_W_IN - ONE_CONTROL)) begin
              index_j_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            end else if ((index_j_first_tensor_matrix_convolution_loop < SIZE_L_IN - ONE_CONTROL) && (index_k_first_tensor_matrix_convolution_loop == SIZE_W_IN - ONE_CONTROL)) begin
              index_j_first_tensor_matrix_convolution_loop <= index_j_first_tensor_matrix_convolution_loop + ONE_CONTROL;
            end

            index_k_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

          end else if (data_k_enable_first_tensor_matrix_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_first_tensor_matrix_convolution          <= tensor_k_in_int[tensor_index(index_i_first_tensor_matrix_convolution_loop, index_j_first_tensor_matrix_convolution_loop, index_k_first_tensor_matrix_convolution_loop)];

            // Control Internal
            data_a_in_k_enable_first_tensor_matrix_convolution <= 1'b1;

            if (index_k_first_tensor_matrix_convolution_loop < SIZE_W_IN - ONE_CONTROL) begin
              index_k_first_tensor_matrix_convolution_loop <= index_k_first_tensor_matrix_convolution_loop + ONE_CONTROL;
            end
          end else begin
            // Control Internal
            data_a_in_i_enable_first_tensor_matrix_convolution <= 1'b0;
            data_a_in_j_enable_first_tensor_matrix_convolution <= 1'b0;
            data_a_in_k_enable_first_tensor_matrix_convolution <= 1'b0;
            data_b_in_i_enable_first_tensor_matrix_convolution <= 1'b0;
            data_b_in_j_enable_first_tensor_matrix_convolution <= 1'b0;
          end

          if (data_out_i_enable_first_tensor_matrix_convolution == 1'b1 && data_out_j_enable_first_tensor_matrix_convolution == 1'b1) begin
            // Data Internal
            matrix_one_operation_int[matrix_index(index_i_out_first_tensor_matrix_convolution_loop, index_j_out_first_tensor_matrix_convolution_loop)] <= data_out_first_tensor_matrix_convolution;

            // Control Internal
            if (index_i_out_first_tensor_matrix_convolution_loop == SIZE_R_IN - ONE_CONTROL) begin
              index_i_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            end else begin
              index_i_out_first_tensor_matrix_convolution_loop <= index_i_out_first_tensor_matrix_convolution_loop + ONE_CONTROL;
            end

            index_j_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

          end else if (data_out_j_enable_first_tensor_matrix_convolution == 1'b1) begin
            // Data Internal
            matrix_one_operation_int[matrix_index(index_i_out_first_tensor_matrix_convolution_loop, index_j_out_first_tensor_matrix_convolution_loop)] <= data_out_first_tensor_matrix_convolution;

            // Control Internal
            if (index_j_out_first_tensor_matrix_convolution_loop < SIZE_W_IN - ONE_CONTROL) begin
              index_j_out_first_tensor_matrix_convolution_loop <= index_j_out_first_tensor_matrix_convolution_loop + ONE_CONTROL;
            end
          end

          // Control Internal
          start_first_tensor_matrix_convolution <= 1'b0;

          if (ready_first_tensor_matrix_convolution == 1'b1) begin
            // Control Internal
            data_first_tensor_matrix_convolution_enable_int    <= 1'b1;

            // FSM Control
            controller_first_tensor_matrix_convolution_fsm_int <= STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_first_tensor_matrix_convolution_fsm_int <= STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : first_vector_summation_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_first_vector_summation                 <= 1'b0;

      data_in_enable_first_vector_summation        <= 1'b0;
      data_in_length_enable_first_vector_summation <= 1'b0;

      data_first_vector_summation_enable_int       <= 1'b0;

      index_length_first_vector_summation_loop     <= ZERO_CONTROL;
      index_first_vector_summation_loop            <= ZERO_CONTROL;

      index_out_length_first_vector_summation_loop <= ZERO_CONTROL;

      // Data Internal
      length_in_first_vector_summation             <= ZERO_CONTROL;
      size_in_first_vector_summation               <= ZERO_CONTROL;

      data_in_first_vector_summation               <= ZERO_DATA;

    end else begin
      case (controller_first_vector_summation_fsm_int)
        STARTER_FIRST_VECTOR_SUMMATION_STATE: begin  // STEP 0
          // Control Internal
          start_first_vector_summation                 <= 1'b0;

          data_in_enable_first_vector_summation        <= 1'b0;
          data_in_length_enable_first_vector_summation <= 1'b0;

          // Data Internal
          data_in_first_vector_summation               <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_first_vector_summation_enable_int    <= 1'b0;

            // FSM Control
            controller_first_vector_summation_fsm_int <= ENABLER_FIRST_VECTOR_SUMMATION_STATE;
          end

        end
        ENABLER_FIRST_VECTOR_SUMMATION_STATE: begin  // STEP 1

          if (data_first_tensor_matrix_convolution_enable_int == 1'b1) begin
            if (index_length_first_vector_summation_loop == ZERO_CONTROL && index_first_vector_summation_loop == ZERO_CONTROL) begin
              // Control Internal
              start_first_vector_summation                 <= 1'b1;

              index_length_first_vector_summation_loop     <= ZERO_CONTROL;
              index_first_vector_summation_loop            <= ZERO_CONTROL;

              index_out_length_first_vector_summation_loop <= ZERO_CONTROL;

              // Data Inputs
              length_in_first_vector_summation             <= SIZE_L_IN;
              size_in_first_vector_summation               <= SIZE_R_IN;
            end

            // FSM Control
            controller_first_vector_summation_fsm_int <= OPERATION_FIRST_VECTOR_SUMMATION_STATE;
          end

        end
        OPERATION_FIRST_VECTOR_SUMMATION_STATE: begin  // STEP 2

          if (data_enable_first_vector_summation == 1'b1 && data_length_enable_first_vector_summation == 1'b1) begin
            // Data Inputs
            data_in_first_vector_summation               <= matrix_one_operation_int[matrix_index(index_length_first_vector_summation_loop, index_first_vector_summation_loop)];

            // Control Internal
            data_in_enable_first_vector_summation        <= 1'b1;
            data_in_length_enable_first_vector_summation <= 1'b1;

            if ((index_length_first_vector_summation_loop == SIZE_L_IN - ONE_CONTROL) && (index_first_vector_summation_loop == SIZE_R_IN - ONE_CONTROL)) begin
              index_length_first_vector_summation_loop <= ZERO_CONTROL;
            end else if ((index_length_first_vector_summation_loop < SIZE_L_IN - ONE_CONTROL) && (index_first_vector_summation_loop == SIZE_R_IN - ONE_CONTROL)) begin
              index_length_first_vector_summation_loop <= index_length_first_vector_summation_loop + ONE_CONTROL;
            end

            index_first_vector_summation_loop <= ZERO_CONTROL;

          end else if (data_length_enable_first_vector_summation == 1'b1) begin
            // Data Inputs
            data_in_first_vector_summation               <= matrix_one_operation_int[matrix_index(index_length_first_vector_summation_loop, index_first_vector_summation_loop)];

            // Control Internal
            data_in_length_enable_first_vector_summation <= 1'b1;

            if (index_first_vector_summation_loop < SIZE_R_IN - ONE_CONTROL) begin
              index_first_vector_summation_loop <= index_first_vector_summation_loop + ONE_CONTROL;
            end
          end else begin
            // Control Internal
            data_in_enable_first_vector_summation        <= 1'b0;
            data_in_length_enable_first_vector_summation <= 1'b0;
          end

          if (data_out_enable_first_vector_summation == 1'b1) begin
            // Data Internal
            vector_one_operation_int[index_out_length_first_vector_summation_loop] <= data_out_first_vector_summation;

            // Control Internal
            if (index_out_length_first_vector_summation_loop == SIZE_L_IN - ONE_CONTROL) begin
              index_out_length_first_vector_summation_loop <= ZERO_CONTROL;
            end else begin
              index_out_length_first_vector_summation_loop <= index_out_length_first_vector_summation_loop + ONE_CONTROL;
            end
          end

          // Control Internal
          start_first_vector_summation <= 1'b0;

          if (ready_first_vector_summation == 1'b1) begin
            // Control Internal
            data_first_vector_summation_enable_int    <= 1'b1;

            // FSM Control
            controller_first_vector_summation_fsm_int <= STARTER_FIRST_VECTOR_SUMMATION_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_first_vector_summation_fsm_int <= STARTER_FIRST_VECTOR_SUMMATION_STATE;
        end
      endcase
    end
  end

  // W(l;x)*x(t;x)
  always @(posedge CLK or negedge RST) begin : first_matrix_vector_convolution_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_first_matrix_vector_convolution              <= 1'b0;

      data_a_in_i_enable_first_matrix_vector_convolution <= 1'b0;
      data_a_in_j_enable_first_matrix_vector_convolution <= 1'b0;
      data_b_in_enable_first_matrix_vector_convolution   <= 1'b0;

      data_first_matrix_vector_convolution_enable_int    <= 1'b0;

      index_i_first_matrix_vector_convolution_loop       <= ZERO_CONTROL;
      index_j_first_matrix_vector_convolution_loop       <= ZERO_CONTROL;

      index_i_out_first_matrix_vector_convolution_loop   <= ZERO_CONTROL;

      // Data Internal
      size_a_i_in_first_matrix_vector_convolution        <= ZERO_CONTROL;
      size_a_j_in_first_matrix_vector_convolution        <= ZERO_CONTROL;
      size_b_in_first_matrix_vector_convolution          <= ZERO_CONTROL;

      data_a_in_first_matrix_vector_convolution          <= ZERO_DATA;
      data_b_in_first_matrix_vector_convolution          <= ZERO_DATA;

    end else begin
      case (controller_first_matrix_vector_convolution_fsm_int)
        STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION_STATE: begin  // STEP 0
          // Control Internal
          start_first_matrix_vector_convolution              <= 1'b0;

          data_a_in_i_enable_first_matrix_vector_convolution <= 1'b0;
          data_a_in_j_enable_first_matrix_vector_convolution <= 1'b0;
          data_b_in_enable_first_matrix_vector_convolution   <= 1'b0;

          // Data Internal
          data_a_in_first_matrix_vector_convolution          <= ZERO_DATA;
          data_b_in_first_matrix_vector_convolution          <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_first_matrix_vector_convolution_enable_int    <= 1'b0;

            // FSM Control
            controller_first_matrix_vector_convolution_fsm_int <= ENABLER_FIRST_MATRIX_VECTOR_CONVOLUTION_STATE;
          end

        end
        ENABLER_FIRST_MATRIX_VECTOR_CONVOLUTION_STATE: begin  // STEP 1

          if (data_w_in_enable_int == 1'b1 && data_x_in_enable_int == 1'b1) begin
            if (index_i_first_matrix_vector_convolution_loop == ZERO_CONTROL && index_j_first_matrix_vector_convolution_loop == ZERO_CONTROL) begin
              // Control Internal
              start_first_matrix_vector_convolution            <= 1'b1;

              index_i_first_matrix_vector_convolution_loop     <= ZERO_CONTROL;
              index_j_first_matrix_vector_convolution_loop     <= ZERO_CONTROL;

              index_i_out_first_matrix_vector_convolution_loop <= ZERO_CONTROL;

              // Data Inputs
              size_a_i_in_first_matrix_vector_convolution      <= SIZE_L_IN;
              size_a_j_in_first_matrix_vector_convolution      <= SIZE_X_IN;
              size_b_in_first_matrix_vector_convolution        <= SIZE_X_IN;
            end

            // FSM Control
            controller_first_matrix_vector_convolution_fsm_int <= OPERATION_FIRST_MATRIX_VECTOR_CONVOLUTION_STATE;
          end

        end
        OPERATION_FIRST_MATRIX_VECTOR_CONVOLUTION_STATE: begin  // STEP 2

          if (data_i_enable_first_matrix_vector_convolution == 1'b1 && data_j_enable_first_matrix_vector_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_first_matrix_vector_convolution          <= matrix_w_in_int[matrix_index(index_i_first_matrix_vector_convolution_loop, index_j_first_matrix_vector_convolution_loop)];
            data_b_in_first_matrix_vector_convolution          <= vector_x_in_int[index_i_first_matrix_vector_convolution_loop];

            // Control Internal
            data_a_in_i_enable_first_matrix_vector_convolution <= 1'b1;
            data_a_in_j_enable_first_matrix_vector_convolution <= 1'b1;
            data_b_in_enable_first_matrix_vector_convolution   <= 1'b1;

            if ((index_i_first_matrix_vector_convolution_loop == SIZE_L_IN - ONE_CONTROL) && (index_j_first_matrix_vector_convolution_loop == SIZE_X_IN - ONE_CONTROL)) begin
              index_i_first_matrix_vector_convolution_loop <= ZERO_CONTROL;
            end else if ((index_i_first_matrix_vector_convolution_loop < SIZE_L_IN - ONE_CONTROL) && (index_j_first_matrix_vector_convolution_loop == SIZE_X_IN - ONE_CONTROL)) begin
              index_i_first_matrix_vector_convolution_loop <= index_i_first_matrix_vector_convolution_loop + ONE_CONTROL;
            end

            index_j_first_matrix_vector_convolution_loop <= ZERO_CONTROL;

          end else if (data_j_enable_first_matrix_vector_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_first_matrix_vector_convolution          <= matrix_w_in_int[matrix_index(index_i_first_matrix_vector_convolution_loop, index_j_first_matrix_vector_convolution_loop)];

            // Control Internal
            data_a_in_j_enable_first_matrix_vector_convolution <= 1'b1;

            if (index_j_first_matrix_vector_convolution_loop < SIZE_X_IN - ONE_CONTROL) begin
              index_j_first_matrix_vector_convolution_loop <= index_j_first_matrix_vector_convolution_loop + ONE_CONTROL;
            end
          end else begin
            // Control Internal
            data_a_in_i_enable_first_matrix_vector_convolution <= 1'b0;
            data_a_in_j_enable_first_matrix_vector_convolution <= 1'b0;
            data_b_in_enable_first_matrix_vector_convolution   <= 1'b0;
          end

          if (data_out_enable_first_matrix_vector_convolution == 1'b1) begin
            // Data Internal
            vector_two_operation_int[index_i_out_first_matrix_vector_convolution_loop] <= data_out_first_matrix_vector_convolution;

            // Control Internal
            if (index_i_out_first_matrix_vector_convolution_loop == SIZE_L_IN - ONE_CONTROL) begin
              index_i_out_first_matrix_vector_convolution_loop <= ZERO_CONTROL;
            end else begin
              index_i_out_first_matrix_vector_convolution_loop <= index_i_out_first_matrix_vector_convolution_loop + ONE_CONTROL;
            end
          end

          // Control Internal
          start_first_matrix_vector_convolution <= 1'b0;

          if (ready_first_matrix_vector_convolution == 1'b1) begin
            // Control Internal
            data_first_matrix_vector_convolution_enable_int    <= 1'b1;

            // FSM Control
            controller_first_matrix_vector_convolution_fsm_int <= STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_first_matrix_vector_convolution_fsm_int <= STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : first_vector_float_adder_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_first_vector_float_adder            <= 1'b0;

      data_a_in_enable_first_vector_float_adder <= 1'b0;
      data_b_in_enable_first_vector_float_adder <= 1'b0;

      data_first_vector_float_adder_enable_int  <= 1'b0;

      index_first_vector_float_adder_loop       <= ZERO_CONTROL;

      // Data Internal
      operation_first_vector_float_adder        <= 1'b0;

      size_in_first_vector_float_adder          <= ZERO_CONTROL;

      data_a_in_first_vector_float_adder        <= ZERO_DATA;
      data_b_in_first_vector_float_adder        <= ZERO_DATA;

    end else begin
      case (controller_first_vector_float_adder_fsm_int)
        STARTER_FIRST_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 0
          // Control Internal
          start_first_vector_float_adder            <= 1'b0;

          data_a_in_enable_first_vector_float_adder <= 1'b0;
          data_b_in_enable_first_vector_float_adder <= 1'b0;

          if (ready_first_vector_float_adder == 1'b1) begin
            data_first_vector_float_adder_enable_int <= 1'b1;
          end

          // Data Internal
          data_a_in_first_vector_float_adder <= ZERO_DATA;
          data_b_in_first_vector_float_adder <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_first_vector_float_adder_enable_int    <= 1'b0;

            // FSM Control
            controller_first_vector_float_adder_fsm_int <= ENABLER_FIRST_VECTOR_FLOAT_ADDER_STATE;
          end

        end
        ENABLER_FIRST_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 1

          if (data_first_vector_summation_enable_int == 1'b1 && data_first_matrix_vector_convolution_enable_int == 1'b1) begin
            if (index_first_vector_float_adder_loop == ZERO_CONTROL) begin
              // Control Internal
              start_first_vector_float_adder      <= 1'b1;

              index_first_vector_float_adder_loop <= ZERO_CONTROL;

              // Data Inputs
              operation_first_vector_float_adder  <= 1'b0;

              size_in_first_vector_float_adder    <= SIZE_L_IN;
            end

            // FSM Control
            controller_first_vector_float_adder_fsm_int <= OPERATION_FIRST_VECTOR_FLOAT_ADDER_STATE;
          end

        end
        OPERATION_FIRST_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 2

          if (data_out_enable_first_vector_float_adder == 1'b1) begin
            if (index_first_vector_float_adder_loop == SIZE_L_IN - ONE_CONTROL) begin
              // Data Inputs
              data_a_in_first_vector_float_adder          <= vector_one_operation_int[index_first_vector_float_adder_loop];
              data_b_in_first_vector_float_adder          <= vector_two_operation_int[index_first_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_first_vector_float_adder   <= 1'b1;
              data_b_in_enable_first_vector_float_adder   <= 1'b1;

              index_first_vector_float_adder_loop         <= ZERO_CONTROL;

              // FSM Control
              controller_first_vector_float_adder_fsm_int <= STARTER_FIRST_VECTOR_FLOAT_ADDER_STATE;
            end else begin
              // Data Inputs
              data_a_in_first_vector_float_adder        <= vector_one_operation_int[index_first_vector_float_adder_loop];
              data_b_in_first_vector_float_adder        <= vector_two_operation_int[index_first_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_first_vector_float_adder <= 1'b1;
              data_b_in_enable_first_vector_float_adder <= 1'b1;

              index_first_vector_float_adder_loop       <= index_first_vector_float_adder_loop + ONE_CONTROL;
            end

            // Data Internal
            vector_three_operation_int[index_first_vector_float_adder_loop] <= data_out_first_vector_float_adder;
          end else begin
            // Control Internal
            start_first_vector_float_adder            <= 1'b0;

            data_a_in_enable_first_vector_float_adder <= 1'b0;
            data_b_in_enable_first_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_first_vector_float_adder_fsm_int <= STARTER_FIRST_VECTOR_FLOAT_ADDER_STATE;
        end
      endcase
    end
  end

  // V(l;s)*xi(t;s)
  always @(posedge CLK or negedge RST) begin : second_matrix_vector_convolution_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_second_matrix_vector_convolution              <= 1'b0;

      data_a_in_i_enable_second_matrix_vector_convolution <= 1'b0;
      data_a_in_j_enable_second_matrix_vector_convolution <= 1'b0;
      data_b_in_enable_second_matrix_vector_convolution   <= 1'b0;

      data_second_matrix_vector_convolution_enable_int    <= 1'b0;

      index_i_second_matrix_vector_convolution_loop       <= ZERO_CONTROL;
      index_j_second_matrix_vector_convolution_loop       <= ZERO_CONTROL;

      index_i_out_second_matrix_vector_convolution_loop   <= ZERO_CONTROL;

      // Data Internal
      size_a_i_in_second_matrix_vector_convolution        <= ZERO_CONTROL;
      size_a_j_in_second_matrix_vector_convolution        <= ZERO_CONTROL;
      size_b_in_second_matrix_vector_convolution          <= ZERO_CONTROL;

      data_a_in_second_matrix_vector_convolution          <= ZERO_DATA;
      data_b_in_second_matrix_vector_convolution          <= ZERO_DATA;

    end else begin
      case (controller_second_matrix_vector_convolution_fsm_int)
        STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION_STATE: begin  // STEP 0
          // Control Internal
          start_second_matrix_vector_convolution              <= 1'b0;

          data_a_in_i_enable_second_matrix_vector_convolution <= 1'b0;
          data_a_in_j_enable_second_matrix_vector_convolution <= 1'b0;
          data_b_in_enable_second_matrix_vector_convolution   <= 1'b0;

          // Data Internal
          data_a_in_second_matrix_vector_convolution          <= ZERO_DATA;
          data_b_in_second_matrix_vector_convolution          <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_second_matrix_vector_convolution_enable_int    <= 1'b0;

            // FSM Control
            controller_second_matrix_vector_convolution_fsm_int <= ENABLER_SECOND_MATRIX_VECTOR_CONVOLUTION_STATE;
          end

        end
        ENABLER_SECOND_MATRIX_VECTOR_CONVOLUTION_STATE: begin  // STEP 1

          if (data_v_in_enable_int == 1'b1 && data_xi_in_enable_int == 1'b1) begin
            if (index_i_second_matrix_vector_convolution_loop == ZERO_CONTROL && index_j_second_matrix_vector_convolution_loop == ZERO_CONTROL) begin
              // Control Internal
              start_second_matrix_vector_convolution            <= 1'b1;

              index_i_second_matrix_vector_convolution_loop     <= ZERO_CONTROL;
              index_j_second_matrix_vector_convolution_loop     <= ZERO_CONTROL;

              index_i_out_second_matrix_vector_convolution_loop <= ZERO_CONTROL;

              // Data Inputs
              size_a_i_in_second_matrix_vector_convolution      <= SIZE_L_IN;
              size_a_j_in_second_matrix_vector_convolution      <= SIZE_S_IN;
              size_b_in_second_matrix_vector_convolution        <= SIZE_S_IN;
            end

            // FSM Control
            controller_second_matrix_vector_convolution_fsm_int <= OPERATION_SECOND_MATRIX_VECTOR_CONVOLUTION_STATE;
          end

        end
        OPERATION_SECOND_MATRIX_VECTOR_CONVOLUTION_STATE: begin  // STEP 2

          if (data_i_enable_second_matrix_vector_convolution == 1'b1 && data_j_enable_second_matrix_vector_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_second_matrix_vector_convolution          <= matrix_v_in_int[matrix_index(index_i_second_matrix_vector_convolution_loop, index_j_second_matrix_vector_convolution_loop)];
            data_b_in_second_matrix_vector_convolution          <= vector_xi_in_int[index_i_second_matrix_vector_convolution_loop];

            // Control Internal
            data_a_in_i_enable_second_matrix_vector_convolution <= 1'b1;
            data_a_in_j_enable_second_matrix_vector_convolution <= 1'b1;
            data_b_in_enable_second_matrix_vector_convolution   <= 1'b1;

            if ((index_i_second_matrix_vector_convolution_loop == SIZE_L_IN - ONE_CONTROL) && (index_j_second_matrix_vector_convolution_loop == SIZE_S_IN - ONE_CONTROL)) begin
              index_i_second_matrix_vector_convolution_loop <= ZERO_CONTROL;
            end else if ((index_i_second_matrix_vector_convolution_loop < SIZE_L_IN - ONE_CONTROL) && (index_j_second_matrix_vector_convolution_loop == SIZE_S_IN - ONE_CONTROL)) begin
              index_i_second_matrix_vector_convolution_loop <= index_i_second_matrix_vector_convolution_loop + ONE_CONTROL;
            end

            index_j_second_matrix_vector_convolution_loop <= ZERO_CONTROL;

          end else if (data_j_enable_second_matrix_vector_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_second_matrix_vector_convolution          <= matrix_v_in_int[matrix_index(index_i_second_matrix_vector_convolution_loop, index_j_second_matrix_vector_convolution_loop)];

            // Control Internal
            data_a_in_j_enable_second_matrix_vector_convolution <= 1'b1;

            if (index_j_second_matrix_vector_convolution_loop < SIZE_S_IN - ONE_CONTROL) begin
              index_j_second_matrix_vector_convolution_loop <= index_j_second_matrix_vector_convolution_loop + ONE_CONTROL;
            end
          end else begin
            // Control Internal
            data_a_in_i_enable_second_matrix_vector_convolution <= 1'b0;
            data_a_in_j_enable_second_matrix_vector_convolution <= 1'b0;
            data_b_in_enable_second_matrix_vector_convolution   <= 1'b0;
          end

          if (data_out_enable_second_matrix_vector_convolution == 1'b1) begin
            // Data Internal
            vector_four_operation_int[index_i_out_second_matrix_vector_convolution_loop] <= data_out_second_matrix_vector_convolution;

            // Control Internal
            if (index_i_out_second_matrix_vector_convolution_loop == SIZE_L_IN - ONE_CONTROL) begin
              index_i_out_second_matrix_vector_convolution_loop <= ZERO_CONTROL;
            end else begin
              index_i_out_second_matrix_vector_convolution_loop <= index_i_out_second_matrix_vector_convolution_loop + ONE_CONTROL;
            end
          end

          // Control Internal
          start_second_matrix_vector_convolution <= 1'b0;

          if (ready_second_matrix_vector_convolution == 1'b1) begin
            // Control Internal
            data_second_matrix_vector_convolution_enable_int    <= 1'b1;

            // FSM Control
            controller_second_matrix_vector_convolution_fsm_int <= STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_second_matrix_vector_convolution_fsm_int <= STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : second_vector_float_adder_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_second_vector_float_adder            <= 1'b0;

      data_a_in_enable_second_vector_float_adder <= 1'b0;
      data_b_in_enable_second_vector_float_adder <= 1'b0;

      data_second_vector_float_adder_enable_int  <= 1'b0;

      index_second_vector_float_adder_loop       <= ZERO_CONTROL;

      // Data Internal
      operation_second_vector_float_adder        <= 1'b0;

      size_in_second_vector_float_adder          <= ZERO_CONTROL;

      data_a_in_second_vector_float_adder        <= ZERO_DATA;
      data_b_in_second_vector_float_adder        <= ZERO_DATA;

    end else begin
      case (controller_second_vector_float_adder_fsm_int)
        STARTER_SECOND_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 0
          // Control Internal
          start_second_vector_float_adder            <= 1'b0;

          data_a_in_enable_second_vector_float_adder <= 1'b0;
          data_b_in_enable_second_vector_float_adder <= 1'b0;

          if (ready_second_vector_float_adder == 1'b1) begin
            data_second_vector_float_adder_enable_int <= 1'b1;
          end

          // Data Internal
          data_a_in_second_vector_float_adder <= ZERO_DATA;
          data_b_in_second_vector_float_adder <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_second_vector_float_adder_enable_int    <= 1'b0;

            // FSM Control
            controller_second_vector_float_adder_fsm_int <= ENABLER_SECOND_VECTOR_FLOAT_ADDER_STATE;
          end

        end
        ENABLER_SECOND_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 1

          if (data_first_vector_float_adder_enable_int == 1'b1 && data_second_matrix_vector_convolution_enable_int == 1'b1) begin
            if (index_second_vector_float_adder_loop == ZERO_CONTROL) begin
              // Control Internal
              start_second_vector_float_adder      <= 1'b1;

              index_second_vector_float_adder_loop <= ZERO_CONTROL;

              // Data Inputs
              operation_second_vector_float_adder  <= 1'b0;

              size_in_second_vector_float_adder    <= SIZE_L_IN;
            end

            // FSM Control
            controller_second_vector_float_adder_fsm_int <= OPERATION_SECOND_VECTOR_FLOAT_ADDER_STATE;
          end

        end
        OPERATION_SECOND_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 2

          if (data_out_enable_second_vector_float_adder == 1'b1) begin
            if (index_second_vector_float_adder_loop == SIZE_L_IN - ONE_CONTROL) begin
              // Data Inputs
              data_a_in_second_vector_float_adder          <= vector_three_operation_int[index_second_vector_float_adder_loop];
              data_b_in_second_vector_float_adder          <= vector_four_operation_int[index_second_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_second_vector_float_adder   <= 1'b1;
              data_b_in_enable_second_vector_float_adder   <= 1'b1;

              index_second_vector_float_adder_loop         <= ZERO_CONTROL;

              // FSM Control
              controller_second_vector_float_adder_fsm_int <= STARTER_SECOND_VECTOR_FLOAT_ADDER_STATE;
            end else begin
              // Data Inputs
              data_a_in_second_vector_float_adder        <= vector_three_operation_int[index_second_vector_float_adder_loop];
              data_b_in_second_vector_float_adder        <= vector_four_operation_int[index_second_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_second_vector_float_adder <= 1'b1;
              data_b_in_enable_second_vector_float_adder <= 1'b1;

              index_second_vector_float_adder_loop       <= index_second_vector_float_adder_loop + ONE_CONTROL;
            end

            // Data Internal
            vector_five_operation_int[index_second_vector_float_adder_loop] <= data_out_second_vector_float_adder;
          end else begin
            // Control Internal
            start_second_vector_float_adder            <= 1'b0;

            data_a_in_enable_second_vector_float_adder <= 1'b0;
            data_b_in_enable_second_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_second_vector_float_adder_fsm_int <= STARTER_SECOND_VECTOR_FLOAT_ADDER_STATE;
        end
      endcase
    end
  end

  // D(i;l;m)*rho(t;i;m)
  always @(posedge CLK or negedge RST) begin : second_tensor_matrix_convolution_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_second_tensor_matrix_convolution              <= 1'b0;

      data_a_in_i_enable_second_tensor_matrix_convolution <= 1'b0;
      data_a_in_j_enable_second_tensor_matrix_convolution <= 1'b0;
      data_a_in_k_enable_second_tensor_matrix_convolution <= 1'b0;
      data_b_in_i_enable_second_tensor_matrix_convolution <= 1'b0;
      data_b_in_j_enable_second_tensor_matrix_convolution <= 1'b0;

      data_second_tensor_matrix_convolution_enable_int    <= 1'b0;

      index_i_second_tensor_matrix_convolution_loop       <= ZERO_CONTROL;
      index_j_second_tensor_matrix_convolution_loop       <= ZERO_CONTROL;
      index_k_second_tensor_matrix_convolution_loop       <= ZERO_CONTROL;

      index_i_out_second_tensor_matrix_convolution_loop   <= ZERO_CONTROL;
      index_j_out_second_tensor_matrix_convolution_loop   <= ZERO_CONTROL;

      // Data Internal
      size_a_i_in_second_tensor_matrix_convolution        <= ZERO_CONTROL;
      size_a_j_in_second_tensor_matrix_convolution        <= ZERO_CONTROL;
      size_a_k_in_second_tensor_matrix_convolution        <= ZERO_CONTROL;
      size_b_i_in_second_tensor_matrix_convolution        <= ZERO_CONTROL;
      size_b_j_in_second_tensor_matrix_convolution        <= ZERO_CONTROL;

      data_a_in_second_tensor_matrix_convolution          <= ZERO_DATA;
      data_b_in_second_tensor_matrix_convolution          <= ZERO_DATA;

    end else begin
      case (controller_second_tensor_matrix_convolution_fsm_int)
        STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION_STATE: begin  // STEP 0
          // Control Internal
          start_second_tensor_matrix_convolution              <= 1'b0;

          data_a_in_i_enable_second_tensor_matrix_convolution <= 1'b0;
          data_a_in_j_enable_second_tensor_matrix_convolution <= 1'b0;
          data_a_in_k_enable_second_tensor_matrix_convolution <= 1'b0;
          data_b_in_i_enable_second_tensor_matrix_convolution <= 1'b0;
          data_b_in_j_enable_second_tensor_matrix_convolution <= 1'b0;

          // Data Internal
          data_a_in_second_tensor_matrix_convolution          <= ZERO_DATA;
          data_b_in_second_tensor_matrix_convolution          <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_second_tensor_matrix_convolution_enable_int    <= 1'b0;

            // FSM Control
            controller_second_tensor_matrix_convolution_fsm_int <= ENABLER_SECOND_TENSOR_MATRIX_CONVOLUTION_STATE;
          end

        end
        ENABLER_SECOND_TENSOR_MATRIX_CONVOLUTION_STATE: begin  // STEP 1

          if (data_d_in_enable_int == 1'b1 && data_rho_in_enable_int == 1'b1) begin
            if (index_i_second_tensor_matrix_convolution_loop == ZERO_CONTROL && index_j_second_tensor_matrix_convolution_loop == ZERO_CONTROL && index_k_second_tensor_matrix_convolution_loop == ZERO_CONTROL) begin
              // Control Internal
              start_second_tensor_matrix_convolution            <= 1'b1;

              index_i_second_tensor_matrix_convolution_loop     <= ZERO_CONTROL;
              index_j_second_tensor_matrix_convolution_loop     <= ZERO_CONTROL;
              index_k_second_tensor_matrix_convolution_loop     <= ZERO_CONTROL;

              index_i_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_j_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

              // Data Inputs
              size_a_i_in_second_tensor_matrix_convolution      <= SIZE_R_IN;
              size_a_j_in_second_tensor_matrix_convolution      <= SIZE_L_IN;
              size_a_k_in_second_tensor_matrix_convolution      <= SIZE_M_IN;
              size_b_i_in_second_tensor_matrix_convolution      <= SIZE_R_IN;
              size_b_j_in_second_tensor_matrix_convolution      <= SIZE_M_IN;
            end

            // FSM Control
            controller_second_tensor_matrix_convolution_fsm_int <= OPERATION_SECOND_TENSOR_MATRIX_CONVOLUTION_STATE;
          end

        end
        OPERATION_SECOND_TENSOR_MATRIX_CONVOLUTION_STATE: begin  // STEP 2

          if (data_i_enable_second_tensor_matrix_convolution == 1'b1 && data_j_enable_second_tensor_matrix_convolution == 1'b1 && data_k_enable_second_tensor_matrix_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_second_tensor_matrix_convolution          <= tensor_d_in_int[tensor_index(index_i_second_tensor_matrix_convolution_loop, index_j_second_tensor_matrix_convolution_loop, index_k_second_tensor_matrix_convolution_loop)];
            data_b_in_second_tensor_matrix_convolution          <= matrix_rho_in_int[matrix_index(index_i_second_tensor_matrix_convolution_loop, index_j_second_tensor_matrix_convolution_loop)];

            // Control Internal
            data_a_in_i_enable_second_tensor_matrix_convolution <= 1'b1;
            data_a_in_j_enable_second_tensor_matrix_convolution <= 1'b1;
            data_a_in_k_enable_second_tensor_matrix_convolution <= 1'b1;
            data_b_in_i_enable_second_tensor_matrix_convolution <= 1'b1;
            data_b_in_j_enable_second_tensor_matrix_convolution <= 1'b1;

            if ((index_i_second_tensor_matrix_convolution_loop == SIZE_R_IN - ONE_CONTROL) && (index_j_second_tensor_matrix_convolution_loop == SIZE_L_IN - ONE_CONTROL) && (index_k_second_tensor_matrix_convolution_loop == SIZE_M_IN - ONE_CONTROL)) begin
              index_i_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            end else if ((index_i_second_tensor_matrix_convolution_loop < SIZE_R_IN-ONE_CONTROL) && (index_j_second_tensor_matrix_convolution_loop == SIZE_L_IN-ONE_CONTROL) && (index_k_second_tensor_matrix_convolution_loop == SIZE_M_IN-ONE_CONTROL)) begin
              index_i_second_tensor_matrix_convolution_loop <= index_i_second_tensor_matrix_convolution_loop + ONE_CONTROL;
            end

            index_j_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

          end else if (data_j_enable_second_tensor_matrix_convolution == 1'b1 && data_k_enable_second_tensor_matrix_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_second_tensor_matrix_convolution          <= tensor_d_in_int[tensor_index(index_i_second_tensor_matrix_convolution_loop, index_j_second_tensor_matrix_convolution_loop, index_k_second_tensor_matrix_convolution_loop)];
            data_b_in_second_tensor_matrix_convolution          <= matrix_rho_in_int[matrix_index(index_i_second_tensor_matrix_convolution_loop, index_j_second_tensor_matrix_convolution_loop)];

            // Control Internal
            data_a_in_j_enable_second_tensor_matrix_convolution <= 1'b1;
            data_a_in_k_enable_second_tensor_matrix_convolution <= 1'b1;
            data_b_in_j_enable_second_tensor_matrix_convolution <= 1'b1;

            if ((index_j_second_tensor_matrix_convolution_loop == SIZE_L_IN - ONE_CONTROL) && (index_k_second_tensor_matrix_convolution_loop == SIZE_M_IN - ONE_CONTROL)) begin
              index_j_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            end else if ((index_j_second_tensor_matrix_convolution_loop < SIZE_L_IN - ONE_CONTROL) && (index_k_second_tensor_matrix_convolution_loop == SIZE_M_IN - ONE_CONTROL)) begin
              index_j_second_tensor_matrix_convolution_loop <= index_j_second_tensor_matrix_convolution_loop + ONE_CONTROL;
            end

            index_k_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

          end else if (data_k_enable_second_tensor_matrix_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_second_tensor_matrix_convolution          <= tensor_d_in_int[tensor_index(index_i_second_tensor_matrix_convolution_loop, index_j_second_tensor_matrix_convolution_loop, index_k_second_tensor_matrix_convolution_loop)];

            // Control Internal
            data_a_in_k_enable_second_tensor_matrix_convolution <= 1'b1;

            if (index_k_second_tensor_matrix_convolution_loop < SIZE_M_IN - ONE_CONTROL) begin
              index_k_second_tensor_matrix_convolution_loop <= index_k_second_tensor_matrix_convolution_loop + ONE_CONTROL;
            end
          end else begin
            // Control Internal
            data_a_in_i_enable_second_tensor_matrix_convolution <= 1'b0;
            data_a_in_j_enable_second_tensor_matrix_convolution <= 1'b0;
            data_a_in_k_enable_second_tensor_matrix_convolution <= 1'b0;
            data_b_in_i_enable_second_tensor_matrix_convolution <= 1'b0;
            data_b_in_j_enable_second_tensor_matrix_convolution <= 1'b0;
          end

          if (data_out_i_enable_second_tensor_matrix_convolution == 1'b1 && data_out_j_enable_second_tensor_matrix_convolution == 1'b1) begin
            // Data Internal
            matrix_two_operation_int[matrix_index(index_i_out_second_tensor_matrix_convolution_loop, index_j_out_second_tensor_matrix_convolution_loop)] <= data_out_second_tensor_matrix_convolution;

            // Control Internal
            if (index_i_out_second_tensor_matrix_convolution_loop == SIZE_R_IN - ONE_CONTROL) begin
              index_i_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            end else begin
              index_i_out_second_tensor_matrix_convolution_loop <= index_i_out_second_tensor_matrix_convolution_loop + ONE_CONTROL;
            end

            index_j_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

          end else if (data_out_j_enable_second_tensor_matrix_convolution == 1'b1) begin
            // Data Internal
            matrix_two_operation_int[matrix_index(index_i_out_second_tensor_matrix_convolution_loop, index_j_out_second_tensor_matrix_convolution_loop)] <= data_out_second_tensor_matrix_convolution;

            // Control Internal
            if (index_j_out_second_tensor_matrix_convolution_loop < SIZE_M_IN - ONE_CONTROL) begin
              index_j_out_second_tensor_matrix_convolution_loop <= index_j_out_second_tensor_matrix_convolution_loop + ONE_CONTROL;
            end
          end

          // Control Internal
          start_second_tensor_matrix_convolution <= 1'b0;

          if (ready_second_tensor_matrix_convolution == 1'b1) begin
            // Control Internal
            data_second_tensor_matrix_convolution_enable_int    <= 1'b1;

            // FSM Control
            controller_second_tensor_matrix_convolution_fsm_int <= STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_second_tensor_matrix_convolution_fsm_int <= STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : second_vector_summation_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_second_vector_summation                 <= 1'b0;

      data_in_enable_second_vector_summation        <= 1'b0;
      data_in_length_enable_second_vector_summation <= 1'b0;

      data_second_vector_summation_enable_int       <= 1'b0;

      index_length_second_vector_summation_loop     <= ZERO_CONTROL;
      index_second_vector_summation_loop            <= ZERO_CONTROL;

      index_out_length_second_vector_summation_loop <= ZERO_CONTROL;

      // Data Internal
      length_in_second_vector_summation             <= ZERO_CONTROL;
      size_in_second_vector_summation               <= ZERO_CONTROL;

      data_in_second_vector_summation               <= ZERO_DATA;

    end else begin
      case (controller_second_vector_summation_fsm_int)
        STARTER_SECOND_VECTOR_SUMMATION_STATE: begin  // STEP 0
          // Control Internal
          start_second_vector_summation                 <= 1'b0;

          data_in_enable_second_vector_summation        <= 1'b0;
          data_in_length_enable_second_vector_summation <= 1'b0;

          // Data Internal
          data_in_second_vector_summation               <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_second_vector_summation_enable_int    <= 1'b0;

            // FSM Control
            controller_second_vector_summation_fsm_int <= ENABLER_SECOND_VECTOR_SUMMATION_STATE;
          end

        end
        ENABLER_SECOND_VECTOR_SUMMATION_STATE: begin  // STEP 1

          if (data_second_tensor_matrix_convolution_enable_int == 1'b1) begin
            if (index_length_second_vector_summation_loop == ZERO_CONTROL && index_second_vector_summation_loop == ZERO_CONTROL) begin
              // Control Internal
              start_second_vector_summation                 <= 1'b1;

              index_length_second_vector_summation_loop     <= ZERO_CONTROL;
              index_second_vector_summation_loop            <= ZERO_CONTROL;

              index_out_length_second_vector_summation_loop <= ZERO_CONTROL;

              // Data Inputs
              length_in_second_vector_summation             <= SIZE_L_IN;
              size_in_second_vector_summation               <= SIZE_R_IN;
            end

            // FSM Control
            controller_second_vector_summation_fsm_int <= OPERATION_SECOND_VECTOR_SUMMATION_STATE;
          end

        end
        OPERATION_SECOND_VECTOR_SUMMATION_STATE: begin  // STEP 2

          if (data_enable_second_vector_summation == 1'b1 && data_length_enable_second_vector_summation == 1'b1) begin
            // Data Inputs
            data_in_second_vector_summation               <= matrix_two_operation_int[matrix_index(index_length_second_vector_summation_loop, index_second_vector_summation_loop)];

            // Control Internal
            data_in_enable_second_vector_summation        <= 1'b1;
            data_in_length_enable_second_vector_summation <= 1'b1;

            if ((index_length_second_vector_summation_loop == SIZE_L_IN - ONE_CONTROL) && (index_second_vector_summation_loop == SIZE_R_IN - ONE_CONTROL)) begin
              index_length_second_vector_summation_loop <= ZERO_CONTROL;
            end else if ((index_length_second_vector_summation_loop < SIZE_L_IN - ONE_CONTROL) && (index_second_vector_summation_loop == SIZE_R_IN - ONE_CONTROL)) begin
              index_length_second_vector_summation_loop <= index_length_second_vector_summation_loop + ONE_CONTROL;
            end

            index_second_vector_summation_loop <= ZERO_CONTROL;

          end else if (data_length_enable_second_vector_summation == 1'b1) begin
            // Data Inputs
            data_in_second_vector_summation               <= matrix_two_operation_int[matrix_index(index_length_second_vector_summation_loop, index_second_vector_summation_loop)];

            // Control Internal
            data_in_length_enable_second_vector_summation <= 1'b1;

            if (index_second_vector_summation_loop < SIZE_R_IN - ONE_CONTROL) begin
              index_second_vector_summation_loop <= index_second_vector_summation_loop + ONE_CONTROL;
            end
          end else begin
            // Control Internal
            data_in_enable_second_vector_summation        <= 1'b0;
            data_in_length_enable_second_vector_summation <= 1'b0;
          end

          if (data_out_enable_second_vector_summation == 1'b1) begin
            // Data Internal
            vector_six_operation_int[index_out_length_second_vector_summation_loop] <= data_out_second_vector_summation;

            // Control Internal
            if (index_out_length_second_vector_summation_loop == SIZE_L_IN - ONE_CONTROL) begin
              index_out_length_second_vector_summation_loop <= ZERO_CONTROL;
            end else begin
              index_out_length_second_vector_summation_loop <= index_out_length_second_vector_summation_loop + ONE_CONTROL;
            end
          end

          // Control Internal
          start_second_vector_summation <= 1'b0;

          if (ready_second_vector_summation == 1'b1) begin
            // Control Internal
            data_second_vector_summation_enable_int    <= 1'b1;

            // FSM Control
            controller_second_vector_summation_fsm_int <= STARTER_SECOND_VECTOR_SUMMATION_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_second_vector_summation_fsm_int <= STARTER_SECOND_VECTOR_SUMMATION_STATE;
        end
      endcase
    end
  end

  // b(l)
  always @(posedge CLK or negedge RST) begin : third_vector_float_adder_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_third_vector_float_adder            <= 1'b0;

      data_a_in_enable_third_vector_float_adder <= 1'b0;
      data_b_in_enable_third_vector_float_adder <= 1'b0;

      data_third_vector_float_adder_enable_int  <= 1'b0;

      index_third_vector_float_adder_loop       <= ZERO_CONTROL;

      // Data Internal
      operation_third_vector_float_adder        <= 1'b0;

      size_in_third_vector_float_adder          <= ZERO_CONTROL;

      data_a_in_third_vector_float_adder        <= ZERO_DATA;
      data_b_in_third_vector_float_adder        <= ZERO_DATA;

    end else begin
      case (controller_third_vector_float_adder_fsm_int)
        STARTER_THIRD_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 0
          // Control Internal
          start_third_vector_float_adder            <= 1'b0;

          data_a_in_enable_third_vector_float_adder <= 1'b0;
          data_b_in_enable_third_vector_float_adder <= 1'b0;

          if (ready_third_vector_float_adder == 1'b1) begin
            data_third_vector_float_adder_enable_int <= 1'b1;
          end

          // Data Internal
          data_a_in_third_vector_float_adder <= ZERO_DATA;
          data_b_in_third_vector_float_adder <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_third_vector_float_adder_enable_int    <= 1'b0;

            // FSM Control
            controller_third_vector_float_adder_fsm_int <= ENABLER_THIRD_VECTOR_FLOAT_ADDER_STATE;
          end

        end
        ENABLER_THIRD_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 1

          if (data_second_vector_float_adder_enable_int == 1'b1 && data_second_vector_summation_enable_int == 1'b1) begin
            if (index_third_vector_float_adder_loop == ZERO_CONTROL) begin
              // Control Internal
              start_third_vector_float_adder      <= 1'b1;

              index_third_vector_float_adder_loop <= ZERO_CONTROL;

              // Data Inputs
              operation_third_vector_float_adder  <= 1'b0;

              size_in_third_vector_float_adder    <= SIZE_L_IN;
            end

            // FSM Control
            controller_third_vector_float_adder_fsm_int <= OPERATION_THIRD_VECTOR_FLOAT_ADDER_STATE;
          end

        end
        OPERATION_THIRD_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 2

          if (data_out_enable_third_vector_float_adder == 1'b1) begin
            if (index_third_vector_float_adder_loop == SIZE_L_IN - ONE_CONTROL) begin
              // Data Inputs
              data_a_in_third_vector_float_adder          <= vector_five_operation_int[index_third_vector_float_adder_loop];
              data_b_in_third_vector_float_adder          <= vector_six_operation_int[index_third_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_third_vector_float_adder   <= 1'b1;
              data_b_in_enable_third_vector_float_adder   <= 1'b1;

              index_third_vector_float_adder_loop         <= ZERO_CONTROL;

              // FSM Control
              controller_third_vector_float_adder_fsm_int <= STARTER_THIRD_VECTOR_FLOAT_ADDER_STATE;
            end else begin
              // Data Inputs
              data_a_in_third_vector_float_adder        <= vector_five_operation_int[index_third_vector_float_adder_loop];
              data_b_in_third_vector_float_adder        <= vector_six_operation_int[index_third_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_third_vector_float_adder <= 1'b1;
              data_b_in_enable_third_vector_float_adder <= 1'b1;

              index_third_vector_float_adder_loop       <= index_third_vector_float_adder_loop + ONE_CONTROL;
            end

            // Data Internal
            vector_seven_operation_int[index_third_vector_float_adder_loop] <= data_out_third_vector_float_adder;
          end else begin
            // Control Internal
            start_third_vector_float_adder            <= 1'b0;

            data_a_in_enable_third_vector_float_adder <= 1'b0;
            data_b_in_enable_third_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_third_vector_float_adder_fsm_int <= STARTER_THIRD_VECTOR_FLOAT_ADDER_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : fourth_vector_float_adder_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_fourth_vector_float_adder            <= 1'b0;

      data_a_in_enable_fourth_vector_float_adder <= 1'b0;
      data_b_in_enable_fourth_vector_float_adder <= 1'b0;

      data_fourth_vector_float_adder_enable_int  <= 1'b0;

      index_fourth_vector_float_adder_loop       <= ZERO_CONTROL;

      // Data Internal
      operation_fourth_vector_float_adder        <= 1'b0;

      size_in_fourth_vector_float_adder          <= ZERO_CONTROL;

      data_a_in_fourth_vector_float_adder        <= ZERO_DATA;
      data_b_in_fourth_vector_float_adder        <= ZERO_DATA;

    end else begin
      case (controller_fourth_vector_float_adder_fsm_int)
        STARTER_FOURTH_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 0
          // Control Internal
          start_fourth_vector_float_adder            <= 1'b0;

          data_a_in_enable_fourth_vector_float_adder <= 1'b0;
          data_b_in_enable_fourth_vector_float_adder <= 1'b0;

          if (ready_fourth_vector_float_adder == 1'b1) begin
            data_fourth_vector_float_adder_enable_int <= 1'b1;
          end

          // Data Internal
          data_a_in_fourth_vector_float_adder <= ZERO_DATA;
          data_b_in_fourth_vector_float_adder <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_fourth_vector_float_adder_enable_int    <= 1'b0;

            // FSM Control
            controller_fourth_vector_float_adder_fsm_int <= ENABLER_FOURTH_VECTOR_FLOAT_ADDER_STATE;
          end

        end
        ENABLER_FOURTH_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 1

          if (data_b_in_enable_int == 1'b1 && data_third_vector_float_adder_enable_int == 1'b1) begin
            if (index_fourth_vector_float_adder_loop == ZERO_CONTROL) begin
              // Control Internal
              start_fourth_vector_float_adder      <= 1'b1;

              index_fourth_vector_float_adder_loop <= ZERO_CONTROL;

              // Data Inputs
              operation_fourth_vector_float_adder  <= 1'b0;

              size_in_fourth_vector_float_adder    <= SIZE_L_IN;
            end

            // FSM Control
            controller_fourth_vector_float_adder_fsm_int <= OPERATION_FOURTH_VECTOR_FLOAT_ADDER_STATE;
          end

        end
        OPERATION_FOURTH_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 2

          if (data_out_enable_fourth_vector_float_adder == 1'b1) begin
            if (index_fourth_vector_float_adder_loop == SIZE_L_IN - ONE_CONTROL) begin
              // Data Inputs
              data_a_in_fourth_vector_float_adder          <= vector_b_in_int[index_fourth_vector_float_adder_loop];
              data_b_in_fourth_vector_float_adder          <= vector_seven_operation_int[index_fourth_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_fourth_vector_float_adder   <= 1'b1;
              data_b_in_enable_fourth_vector_float_adder   <= 1'b1;

              index_fourth_vector_float_adder_loop         <= ZERO_CONTROL;

              // FSM Control
              controller_fourth_vector_float_adder_fsm_int <= STARTER_FOURTH_VECTOR_FLOAT_ADDER_STATE;
            end else begin
              // Data Inputs
              data_a_in_fourth_vector_float_adder        <= vector_b_in_int[index_fourth_vector_float_adder_loop];
              data_b_in_fourth_vector_float_adder        <= vector_seven_operation_int[index_fourth_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_fourth_vector_float_adder <= 1'b1;
              data_b_in_enable_fourth_vector_float_adder <= 1'b1;

              index_fourth_vector_float_adder_loop       <= index_fourth_vector_float_adder_loop + ONE_CONTROL;
            end

            // Data Internal
            vector_eight_operation_int[index_fourth_vector_float_adder_loop] <= data_out_fourth_vector_float_adder;
          end else begin
            // Control Internal
            start_fourth_vector_float_adder            <= 1'b0;

            data_a_in_enable_fourth_vector_float_adder <= 1'b0;
            data_b_in_enable_fourth_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_fourth_vector_float_adder_fsm_int <= STARTER_FOURTH_VECTOR_FLOAT_ADDER_STATE;
        end
      endcase
    end
  end

  // U(l;l)*h(t-1;l)
  always @(posedge CLK or negedge RST) begin : third_matrix_vector_convolution_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_third_matrix_vector_convolution              <= 1'b0;

      data_a_in_i_enable_third_matrix_vector_convolution <= 1'b0;
      data_a_in_j_enable_third_matrix_vector_convolution <= 1'b0;
      data_b_in_enable_third_matrix_vector_convolution   <= 1'b0;

      data_third_matrix_vector_convolution_enable_int    <= 1'b0;

      index_i_third_matrix_vector_convolution_loop       <= ZERO_CONTROL;
      index_j_third_matrix_vector_convolution_loop       <= ZERO_CONTROL;

      index_i_out_third_matrix_vector_convolution_loop   <= ZERO_CONTROL;

      // Data Internal
      size_a_i_in_third_matrix_vector_convolution        <= ZERO_CONTROL;
      size_a_j_in_third_matrix_vector_convolution        <= ZERO_CONTROL;
      size_b_in_third_matrix_vector_convolution          <= ZERO_CONTROL;

      data_a_in_third_matrix_vector_convolution          <= ZERO_DATA;
      data_b_in_third_matrix_vector_convolution          <= ZERO_DATA;

    end else begin
      case (controller_third_matrix_vector_convolution_fsm_int)
        STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION_STATE: begin  // STEP 0
          // Control Internal
          start_third_matrix_vector_convolution              <= 1'b0;

          data_a_in_i_enable_third_matrix_vector_convolution <= 1'b0;
          data_a_in_j_enable_third_matrix_vector_convolution <= 1'b0;
          data_b_in_enable_third_matrix_vector_convolution   <= 1'b0;

          // Data Internal
          data_a_in_third_matrix_vector_convolution          <= ZERO_DATA;
          data_b_in_third_matrix_vector_convolution          <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_third_matrix_vector_convolution_enable_int    <= 1'b0;

            // FSM Control
            controller_third_matrix_vector_convolution_fsm_int <= ENABLER_THIRD_MATRIX_VECTOR_CONVOLUTION_STATE;
          end

        end
        ENABLER_THIRD_MATRIX_VECTOR_CONVOLUTION_STATE: begin  // STEP 1

          if (data_u_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1) begin
            if (index_i_third_matrix_vector_convolution_loop == ZERO_CONTROL && index_j_third_matrix_vector_convolution_loop == ZERO_CONTROL) begin
              // Control Internal
              start_third_matrix_vector_convolution            <= 1'b1;

              index_i_third_matrix_vector_convolution_loop     <= ZERO_CONTROL;
              index_j_third_matrix_vector_convolution_loop     <= ZERO_CONTROL;

              index_i_out_third_matrix_vector_convolution_loop <= ZERO_CONTROL;

              // Data Inputs
              size_a_i_in_third_matrix_vector_convolution      <= SIZE_L_IN;
              size_a_j_in_third_matrix_vector_convolution      <= SIZE_L_IN;
              size_b_in_third_matrix_vector_convolution        <= SIZE_L_IN;
            end

            // FSM Control
            controller_third_matrix_vector_convolution_fsm_int <= OPERATION_THIRD_MATRIX_VECTOR_CONVOLUTION_STATE;
          end

        end
        OPERATION_THIRD_MATRIX_VECTOR_CONVOLUTION_STATE: begin  // STEP 2

          if (data_i_enable_third_matrix_vector_convolution == 1'b1 && data_j_enable_third_matrix_vector_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_third_matrix_vector_convolution          <= matrix_u_in_int[matrix_index(index_i_third_matrix_vector_convolution_loop, index_j_third_matrix_vector_convolution_loop)];
            data_b_in_third_matrix_vector_convolution          <= vector_h_in_int[index_i_third_matrix_vector_convolution_loop];

            // Control Internal
            data_a_in_i_enable_third_matrix_vector_convolution <= 1'b1;
            data_a_in_j_enable_third_matrix_vector_convolution <= 1'b1;
            data_b_in_enable_third_matrix_vector_convolution   <= 1'b1;

            if ((index_i_third_matrix_vector_convolution_loop == SIZE_L_IN - ONE_CONTROL) && (index_j_third_matrix_vector_convolution_loop == SIZE_L_IN - ONE_CONTROL)) begin
              index_i_third_matrix_vector_convolution_loop <= ZERO_CONTROL;
            end else if ((index_i_third_matrix_vector_convolution_loop < SIZE_L_IN - ONE_CONTROL) && (index_j_third_matrix_vector_convolution_loop == SIZE_L_IN - ONE_CONTROL)) begin
              index_i_third_matrix_vector_convolution_loop <= index_i_third_matrix_vector_convolution_loop + ONE_CONTROL;
            end

            index_j_third_matrix_vector_convolution_loop <= ZERO_CONTROL;

          end else if (data_j_enable_third_matrix_vector_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_third_matrix_vector_convolution          <= matrix_u_in_int[matrix_index(index_i_third_matrix_vector_convolution_loop, index_j_third_matrix_vector_convolution_loop)];

            // Control Internal
            data_a_in_j_enable_third_matrix_vector_convolution <= 1'b1;

            if (index_j_third_matrix_vector_convolution_loop < SIZE_L_IN - ONE_CONTROL) begin
              index_j_third_matrix_vector_convolution_loop <= index_j_third_matrix_vector_convolution_loop + ONE_CONTROL;
            end
          end else begin
            // Control Internal
            data_a_in_i_enable_third_matrix_vector_convolution <= 1'b0;
            data_a_in_j_enable_third_matrix_vector_convolution <= 1'b0;
            data_b_in_enable_third_matrix_vector_convolution   <= 1'b0;
          end

          if (data_out_enable_third_matrix_vector_convolution == 1'b1) begin
            // Data Internal
            vector_nine_operation_int[index_i_out_third_matrix_vector_convolution_loop] <= data_out_third_matrix_vector_convolution;

            // Control Internal
            if (index_i_out_third_matrix_vector_convolution_loop == SIZE_L_IN - ONE_CONTROL) begin
              index_i_out_third_matrix_vector_convolution_loop <= ZERO_CONTROL;
            end else begin
              index_i_out_third_matrix_vector_convolution_loop <= index_i_out_third_matrix_vector_convolution_loop + ONE_CONTROL;
            end
          end

          // Control Internal
          start_third_matrix_vector_convolution <= 1'b0;

          if (ready_third_matrix_vector_convolution == 1'b1) begin
            // Control Internal
            data_third_matrix_vector_convolution_enable_int    <= 1'b1;

            // FSM Control
            controller_third_matrix_vector_convolution_fsm_int <= STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_third_matrix_vector_convolution_fsm_int <= STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : fiveth_vector_float_adder_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_fiveth_vector_float_adder            <= 1'b0;

      data_a_in_enable_fiveth_vector_float_adder <= 1'b0;
      data_b_in_enable_fiveth_vector_float_adder <= 1'b0;

      data_fiveth_vector_float_adder_enable_int  <= 1'b0;

      index_fiveth_vector_float_adder_loop       <= ZERO_CONTROL;

      // Data Internal
      operation_fiveth_vector_float_adder        <= 1'b0;

      size_in_fiveth_vector_float_adder          <= ZERO_CONTROL;

      data_a_in_fiveth_vector_float_adder        <= ZERO_DATA;
      data_b_in_fiveth_vector_float_adder        <= ZERO_DATA;

    end else begin
      case (controller_fiveth_vector_float_adder_fsm_int)
        STARTER_FIVETH_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 0
          // Control Internal
          start_fiveth_vector_float_adder            <= 1'b0;

          data_a_in_enable_fiveth_vector_float_adder <= 1'b0;
          data_b_in_enable_fiveth_vector_float_adder <= 1'b0;

          if (ready_fiveth_vector_float_adder == 1'b1) begin
            data_fiveth_vector_float_adder_enable_int <= 1'b1;
          end

          // Data Internal
          data_a_in_fiveth_vector_float_adder <= ZERO_DATA;
          data_b_in_fiveth_vector_float_adder <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_fiveth_vector_float_adder_enable_int    <= 1'b0;

            // FSM Control
            controller_fiveth_vector_float_adder_fsm_int <= ENABLER_FIVETH_VECTOR_FLOAT_ADDER_STATE;
          end

        end
        ENABLER_FIVETH_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 1

          if (data_third_matrix_vector_convolution_enable_int == 1'b1 && data_fourth_vector_float_adder_enable_int == 1'b1) begin
            if (index_fiveth_vector_float_adder_loop == ZERO_CONTROL) begin
              // Control Internal
              start_fiveth_vector_float_adder      <= 1'b1;

              index_fiveth_vector_float_adder_loop <= ZERO_CONTROL;

              // Data Inputs
              operation_fiveth_vector_float_adder  <= 1'b0;

              size_in_fiveth_vector_float_adder    <= SIZE_L_IN;
            end

            // FSM Control
            controller_fiveth_vector_float_adder_fsm_int <= OPERATION_FIVETH_VECTOR_FLOAT_ADDER_STATE;
          end

        end
        OPERATION_FIVETH_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 2

          if (data_out_enable_fiveth_vector_float_adder == 1'b1) begin
            if (index_fiveth_vector_float_adder_loop == SIZE_L_IN - ONE_CONTROL) begin
              // Data Inputs
              data_a_in_fiveth_vector_float_adder          <= vector_eight_operation_int[index_fiveth_vector_float_adder_loop];
              data_b_in_fiveth_vector_float_adder          <= vector_nine_operation_int[index_fiveth_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_fiveth_vector_float_adder   <= 1'b1;
              data_b_in_enable_fiveth_vector_float_adder   <= 1'b1;

              index_fiveth_vector_float_adder_loop         <= ZERO_CONTROL;

              // FSM Control
              controller_fiveth_vector_float_adder_fsm_int <= STARTER_FIVETH_VECTOR_FLOAT_ADDER_STATE;
            end else begin
              // Data Inputs
              data_a_in_fiveth_vector_float_adder        <= vector_eight_operation_int[index_fiveth_vector_float_adder_loop];
              data_b_in_fiveth_vector_float_adder        <= vector_nine_operation_int[index_fiveth_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_fiveth_vector_float_adder <= 1'b1;
              data_b_in_enable_fiveth_vector_float_adder <= 1'b1;

              index_fiveth_vector_float_adder_loop       <= index_fiveth_vector_float_adder_loop + ONE_CONTROL;
            end

            // Data Internal
            vector_ten_operation_int[index_fiveth_vector_float_adder_loop] <= data_out_fiveth_vector_float_adder;
          end else begin
            // Control Internal
            start_fiveth_vector_float_adder            <= 1'b0;

            data_a_in_enable_fiveth_vector_float_adder <= 1'b0;
            data_b_in_enable_fiveth_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_fiveth_vector_float_adder_fsm_int <= STARTER_FIVETH_VECTOR_FLOAT_ADDER_STATE;
        end
      endcase
    end
  end

  // logistic(f(t;l))
  always @(posedge CLK or negedge RST) begin : vector_logistic_fsm
    if (RST == 1'b0) begin
      // Control Internal
      start_vector_logistic           <= 1'b0;

      data_in_enable_vector_logistic  <= 1'b0;

      data_vector_logistic_enable_int <= 1'b0;

      index_vector_logistic_loop      <= ZERO_CONTROL;

      // Data Internal
      size_in_vector_logistic         <= ZERO_CONTROL;

      data_in_vector_logistic         <= ZERO_DATA;

    end else begin
      case (controller_vector_logistic_fsm_int)
        STARTER_VECTOR_LOGISTIC_STATE: begin  // STEP 0
          // Control Internal
          start_vector_logistic          <= 1'b0;

          data_in_enable_vector_logistic <= 1'b0;

          if (ready_vector_logistic == 1'b1) begin
            data_vector_logistic_enable_int <= 1'b1;
          end

          // Data Internal
          data_in_vector_logistic <= ZERO_DATA;

          if (START == 1'b1) begin
            // Control Internal
            data_vector_logistic_enable_int    <= 1'b0;

            // FSM Control
            controller_vector_logistic_fsm_int <= ENABLER_VECTOR_LOGISTIC_STATE;
          end

        end
        ENABLER_VECTOR_LOGISTIC_STATE: begin  // STEP 1

          if (data_fiveth_vector_float_adder_enable_int == 1'b1) begin
            if (index_vector_logistic_loop == ZERO_CONTROL) begin
              // Control Internal
              start_vector_logistic      <= 1'b1;

              index_vector_logistic_loop <= ZERO_CONTROL;

              // Data Inputs
              size_in_vector_logistic    <= SIZE_L_IN;
            end

            // FSM Control
            controller_vector_logistic_fsm_int <= OPERATION_VECTOR_LOGISTIC_STATE;
          end

        end
        OPERATION_VECTOR_LOGISTIC_STATE: begin  // STEP 2

          if (data_out_enable_vector_logistic == 1'b1) begin
            if (index_vector_logistic_loop == SIZE_L_IN - ONE_CONTROL) begin
              // Data Inputs
              data_in_vector_logistic            <= vector_ten_operation_int[index_vector_logistic_loop];

              // Control Internal
              data_in_enable_vector_logistic     <= 1'b1;

              index_vector_logistic_loop         <= ZERO_CONTROL;

              // FSM Control
              controller_vector_logistic_fsm_int <= STARTER_VECTOR_LOGISTIC_STATE;
            end else begin
              // Data Inputs
              data_in_vector_logistic        <= vector_two_operation_int[index_vector_logistic_loop];

              // Control Internal
              data_in_enable_vector_logistic <= 1'b1;

              index_vector_logistic_loop     <= index_vector_logistic_loop + ONE_CONTROL;
            end

            // Data Internal
            vector_eleven_operation_int[index_vector_logistic_loop] <= data_out_vector_logistic;
          end else begin
            // Control Internal
            start_vector_logistic          <= 1'b0;

            data_in_enable_vector_logistic <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_logistic_fsm_int <= STARTER_VECTOR_LOGISTIC_STATE;
        end
      endcase
    end
  end

  // OUTPUT CONTROL
  always @(posedge CLK or negedge RST) begin : h_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      F_OUT              <= ZERO_DATA;

      // Control Outputs
      READY              <= 1'b0;

      F_OUT_ENABLE       <= 1'b0;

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
          READY        <= 1'b0;

          F_OUT_ENABLE <= 1'b0;

        end
        CLEAN_H_OUT_L_STATE: begin  // STEP 1
          // Control Outputs
          F_OUT_ENABLE <= 1'b0;

          // FSM Control
          if (data_vector_logistic_enable_int == 1'b1) begin
            controller_h_out_fsm_int <= OUTPUT_H_OUT_L_STATE;
          end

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
          F_OUT        <= vector_eleven_operation_int[index_l_h_out_loop];

          // Control Outputs
          F_OUT_ENABLE <= 1'b1;

        end
        default: begin
          // FSM Control
          controller_h_out_fsm_int <= STARTER_H_OUT_STATE;
        end
      endcase
    end
  end

  // VECTOR ADDER
  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) first_vector_float_adder (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_first_vector_float_adder),
    .READY(ready_first_vector_float_adder),

    .OPERATION(operation_first_vector_float_adder),

    .DATA_A_IN_ENABLE(data_a_in_enable_first_vector_float_adder),
    .DATA_B_IN_ENABLE(data_b_in_enable_first_vector_float_adder),

    .DATA_OUT_ENABLE(data_out_enable_first_vector_float_adder),

    // DATA
    .SIZE_IN  (size_in_first_vector_float_adder),
    .DATA_A_IN(data_a_in_first_vector_float_adder),
    .DATA_B_IN(data_b_in_first_vector_float_adder),
    .DATA_OUT (data_out_first_vector_float_adder)
  );

  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) second_vector_float_adder (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_second_vector_float_adder),
    .READY(ready_second_vector_float_adder),

    .OPERATION(operation_second_vector_float_adder),

    .DATA_A_IN_ENABLE(data_a_in_enable_second_vector_float_adder),
    .DATA_B_IN_ENABLE(data_b_in_enable_second_vector_float_adder),

    .DATA_OUT_ENABLE(data_out_enable_second_vector_float_adder),

    // DATA
    .SIZE_IN  (size_in_second_vector_float_adder),
    .DATA_A_IN(data_a_in_second_vector_float_adder),
    .DATA_B_IN(data_b_in_second_vector_float_adder),
    .DATA_OUT (data_out_second_vector_float_adder)
  );

  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) third_vector_float_adder (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_third_vector_float_adder),
    .READY(ready_third_vector_float_adder),

    .OPERATION(operation_third_vector_float_adder),

    .DATA_A_IN_ENABLE(data_a_in_enable_third_vector_float_adder),
    .DATA_B_IN_ENABLE(data_b_in_enable_third_vector_float_adder),

    .DATA_OUT_ENABLE(data_out_enable_third_vector_float_adder),

    // DATA
    .SIZE_IN  (size_in_third_vector_float_adder),
    .DATA_A_IN(data_a_in_third_vector_float_adder),
    .DATA_B_IN(data_b_in_third_vector_float_adder),
    .DATA_OUT (data_out_third_vector_float_adder)
  );

  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) fourth_vector_float_adder (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_fourth_vector_float_adder),
    .READY(ready_fourth_vector_float_adder),

    .OPERATION(operation_fourth_vector_float_adder),

    .DATA_A_IN_ENABLE(data_a_in_enable_fourth_vector_float_adder),
    .DATA_B_IN_ENABLE(data_b_in_enable_fourth_vector_float_adder),

    .DATA_OUT_ENABLE(data_out_enable_fourth_vector_float_adder),

    // DATA
    .SIZE_IN  (size_in_fourth_vector_float_adder),
    .DATA_A_IN(data_a_in_fourth_vector_float_adder),
    .DATA_B_IN(data_b_in_fourth_vector_float_adder),
    .DATA_OUT (data_out_fourth_vector_float_adder)
  );

  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) fiveth_vector_float_adder (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_fiveth_vector_float_adder),
    .READY(ready_fiveth_vector_float_adder),

    .OPERATION(operation_fiveth_vector_float_adder),

    .DATA_A_IN_ENABLE(data_a_in_enable_fiveth_vector_float_adder),
    .DATA_B_IN_ENABLE(data_b_in_enable_fiveth_vector_float_adder),

    .DATA_OUT_ENABLE(data_out_enable_fiveth_vector_float_adder),

    // DATA
    .SIZE_IN  (size_in_fiveth_vector_float_adder),
    .DATA_A_IN(data_a_in_fiveth_vector_float_adder),
    .DATA_B_IN(data_b_in_fiveth_vector_float_adder),
    .DATA_OUT (data_out_fiveth_vector_float_adder)
  );

  // VECTOR SUMMATION
  accelerator_vector_summation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) first_vector_summation (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_first_vector_summation),
    .READY(ready_first_vector_summation),

    .DATA_IN_ENABLE       (data_in_enable_first_vector_summation),
    .DATA_IN_LENGTH_ENABLE(data_in_length_enable_first_vector_summation),

    .DATA_ENABLE       (data_enable_first_vector_summation),
    .DATA_LENGTH_ENABLE(data_length_enable_first_vector_summation),

    .DATA_OUT_ENABLE(data_out_enable_first_vector_summation),

    // DATA
    .SIZE_IN  (size_in_first_vector_summation),
    .LENGTH_IN(length_in_first_vector_summation),
    .DATA_IN  (data_in_first_vector_summation),
    .DATA_OUT (data_out_first_vector_summation)
  );

  accelerator_vector_summation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) second_vector_summation (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_second_vector_summation),
    .READY(ready_second_vector_summation),

    .DATA_IN_ENABLE       (data_in_enable_second_vector_summation),
    .DATA_IN_LENGTH_ENABLE(data_in_length_enable_second_vector_summation),

    .DATA_ENABLE       (data_enable_second_vector_summation),
    .DATA_LENGTH_ENABLE(data_length_enable_second_vector_summation),

    .DATA_OUT_ENABLE(data_out_enable_second_vector_summation),

    // DATA
    .SIZE_IN  (size_in_second_vector_summation),
    .LENGTH_IN(length_in_second_vector_summation),
    .DATA_IN  (data_in_second_vector_summation),
    .DATA_OUT (data_out_second_vector_summation)
  );

  // TENSOR MATRIX CONVOLUTION
  accelerator_tensor_matrix_convolution #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) first_tensor_matrix_convolution (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_first_tensor_matrix_convolution),
    .READY(ready_first_tensor_matrix_convolution),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_first_tensor_matrix_convolution),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_first_tensor_matrix_convolution),
    .DATA_A_IN_K_ENABLE(data_a_in_k_enable_first_tensor_matrix_convolution),
    .DATA_B_IN_I_ENABLE(data_b_in_i_enable_first_tensor_matrix_convolution),
    .DATA_B_IN_J_ENABLE(data_b_in_j_enable_first_tensor_matrix_convolution),

    .DATA_I_ENABLE(data_i_enable_first_tensor_matrix_convolution),
    .DATA_J_ENABLE(data_j_enable_first_tensor_matrix_convolution),
    .DATA_K_ENABLE(data_k_enable_first_tensor_matrix_convolution),

    .DATA_OUT_I_ENABLE(data_out_i_enable_first_tensor_matrix_convolution),
    .DATA_OUT_J_ENABLE(data_out_j_enable_first_tensor_matrix_convolution),

    // DATA
    .SIZE_A_I_IN(size_a_i_in_first_tensor_matrix_convolution),
    .SIZE_A_J_IN(size_a_j_in_first_tensor_matrix_convolution),
    .SIZE_A_K_IN(size_a_k_in_first_tensor_matrix_convolution),
    .SIZE_B_I_IN(size_b_i_in_first_tensor_matrix_convolution),
    .SIZE_B_J_IN(size_b_j_in_first_tensor_matrix_convolution),
    .DATA_A_IN  (data_a_in_first_tensor_matrix_convolution),
    .DATA_B_IN  (data_b_in_first_tensor_matrix_convolution),
    .DATA_OUT   (data_out_first_tensor_matrix_convolution)
  );

  accelerator_tensor_matrix_convolution #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) second_tensor_matrix_convolution (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_second_tensor_matrix_convolution),
    .READY(ready_second_tensor_matrix_convolution),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_second_tensor_matrix_convolution),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_second_tensor_matrix_convolution),
    .DATA_A_IN_K_ENABLE(data_a_in_k_enable_second_tensor_matrix_convolution),
    .DATA_B_IN_I_ENABLE(data_b_in_i_enable_second_tensor_matrix_convolution),
    .DATA_B_IN_J_ENABLE(data_b_in_j_enable_second_tensor_matrix_convolution),

    .DATA_I_ENABLE(data_i_enable_second_tensor_matrix_convolution),
    .DATA_J_ENABLE(data_j_enable_second_tensor_matrix_convolution),
    .DATA_K_ENABLE(data_k_enable_second_tensor_matrix_convolution),

    .DATA_OUT_I_ENABLE(data_out_i_enable_second_tensor_matrix_convolution),
    .DATA_OUT_J_ENABLE(data_out_j_enable_second_tensor_matrix_convolution),

    // DATA
    .SIZE_A_I_IN(size_a_i_in_second_tensor_matrix_convolution),
    .SIZE_A_J_IN(size_a_j_in_second_tensor_matrix_convolution),
    .SIZE_A_K_IN(size_a_k_in_second_tensor_matrix_convolution),
    .SIZE_B_I_IN(size_b_i_in_second_tensor_matrix_convolution),
    .SIZE_B_J_IN(size_b_j_in_second_tensor_matrix_convolution),
    .DATA_A_IN  (data_a_in_second_tensor_matrix_convolution),
    .DATA_B_IN  (data_b_in_second_tensor_matrix_convolution),
    .DATA_OUT   (data_out_second_tensor_matrix_convolution)
  );

  // MATRIX VECTOR CONVOLUTION
  accelerator_matrix_vector_convolution #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) first_matrix_vector_convolution (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_first_matrix_vector_convolution),
    .READY(ready_first_matrix_vector_convolution),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_first_matrix_vector_convolution),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_first_matrix_vector_convolution),
    .DATA_B_IN_ENABLE  (data_b_in_enable_first_matrix_vector_convolution),

    .DATA_I_ENABLE(data_i_enable_first_matrix_vector_convolution),
    .DATA_J_ENABLE(data_j_enable_first_matrix_vector_convolution),

    .DATA_OUT_ENABLE(data_out_enable_first_matrix_vector_convolution),

    // DATA
    .SIZE_A_I_IN(size_a_i_in_first_matrix_vector_convolution),
    .SIZE_A_J_IN(size_a_j_in_first_matrix_vector_convolution),
    .SIZE_B_IN  (size_b_in_first_matrix_vector_convolution),
    .DATA_A_IN  (data_a_in_first_matrix_vector_convolution),
    .DATA_B_IN  (data_b_in_first_matrix_vector_convolution),
    .DATA_OUT   (data_out_first_matrix_vector_convolution)
  );

  accelerator_matrix_vector_convolution #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) second_matrix_vector_convolution (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_second_matrix_vector_convolution),
    .READY(ready_second_matrix_vector_convolution),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_second_matrix_vector_convolution),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_second_matrix_vector_convolution),
    .DATA_B_IN_ENABLE  (data_b_in_enable_second_matrix_vector_convolution),

    .DATA_I_ENABLE(data_i_enable_second_matrix_vector_convolution),
    .DATA_J_ENABLE(data_j_enable_second_matrix_vector_convolution),

    .DATA_OUT_ENABLE(data_out_enable_second_matrix_vector_convolution),

    // DATA
    .SIZE_A_I_IN(size_a_i_in_second_matrix_vector_convolution),
    .SIZE_A_J_IN(size_a_j_in_second_matrix_vector_convolution),
    .SIZE_B_IN  (size_b_in_second_matrix_vector_convolution),
    .DATA_A_IN  (data_a_in_second_matrix_vector_convolution),
    .DATA_B_IN  (data_b_in_second_matrix_vector_convolution),
    .DATA_OUT   (data_out_second_matrix_vector_convolution)
  );

  accelerator_matrix_vector_convolution #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) third_matrix_vector_convolution (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_third_matrix_vector_convolution),
    .READY(ready_third_matrix_vector_convolution),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_third_matrix_vector_convolution),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_third_matrix_vector_convolution),
    .DATA_B_IN_ENABLE  (data_b_in_enable_third_matrix_vector_convolution),

    .DATA_I_ENABLE(data_i_enable_third_matrix_vector_convolution),
    .DATA_J_ENABLE(data_j_enable_third_matrix_vector_convolution),

    .DATA_OUT_ENABLE(data_out_enable_third_matrix_vector_convolution),

    // DATA
    .SIZE_A_I_IN(size_a_i_in_third_matrix_vector_convolution),
    .SIZE_A_J_IN(size_a_j_in_third_matrix_vector_convolution),
    .SIZE_B_IN  (size_b_in_third_matrix_vector_convolution),
    .DATA_A_IN  (data_a_in_third_matrix_vector_convolution),
    .DATA_B_IN  (data_b_in_third_matrix_vector_convolution),
    .DATA_OUT   (data_out_third_matrix_vector_convolution)
  );

  // VECTOR LOGISTIC
  accelerator_vector_logistic_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_logistic_function (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_logistic),
    .READY(ready_vector_logistic),

    .DATA_IN_ENABLE(data_in_enable_vector_logistic),

    .DATA_OUT_ENABLE(data_out_enable_vector_logistic),

    // DATA
    .SIZE_IN (size_in_vector_logistic),
    .DATA_IN (data_in_vector_logistic),
    .DATA_OUT(data_out_vector_logistic)
  );

endmodule
