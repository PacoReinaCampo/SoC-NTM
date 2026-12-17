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

module accelerator_top #(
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

  input U_IN_L_ENABLE,
  input U_IN_P_ENABLE,

  output reg U_OUT_L_ENABLE,
  output reg U_OUT_P_ENABLE,

  input V_IN_L_ENABLE,
  input V_IN_S_ENABLE,

  output reg V_OUT_L_ENABLE,
  output reg V_OUT_S_ENABLE,

  input D_IN_I_ENABLE,
  input D_IN_L_ENABLE,
  input D_IN_M_ENABLE,

  output reg D_OUT_I_ENABLE,
  output reg D_OUT_L_ENABLE,
  output reg D_OUT_M_ENABLE,

  input B_IN_ENABLE,

  output reg B_OUT_ENABLE,

  input X_IN_ENABLE,

  output reg X_OUT_ENABLE,

  input P_IN_I_ENABLE,
  input P_IN_Y_ENABLE,
  input P_IN_K_ENABLE,

  output reg P_OUT_I_ENABLE,
  output reg P_OUT_Y_ENABLE,
  output reg P_OUT_K_ENABLE,

  input Q_IN_Y_ENABLE,
  input Q_IN_L_ENABLE,

  output reg Q_OUT_Y_ENABLE,
  output reg Q_OUT_L_ENABLE,

  output reg Y_OUT_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_X_IN,
  input [CONTROL_SIZE-1:0] SIZE_Y_IN,
  input [CONTROL_SIZE-1:0] SIZE_N_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,
  input [CONTROL_SIZE-1:0] SIZE_R_IN,

  input [DATA_SIZE-1:0] W_IN,
  input [DATA_SIZE-1:0] K_IN,
  input [DATA_SIZE-1:0] U_IN,
  input [DATA_SIZE-1:0] V_IN,
  input [DATA_SIZE-1:0] D_IN,
  input [DATA_SIZE-1:0] B_IN,

  input [DATA_SIZE-1:0] X_IN,

  input [DATA_SIZE-1:0] P_IN,
  input [DATA_SIZE-1:0] Q_IN,

  output reg [DATA_SIZE-1:0] Y_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;
  import accelerator_lstm_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // W_IN [L,X], X_IN [X]
  // K_IN [R,L,W]
  // D_IN [R,L,M]
  // V_IN [L,S]
  // U_IN [L,L]
  // B_IN [L]

  // P_IN [R,Y,W]
  // Q_IN [Y,L]

  // Outputs:
  // Y_OUT [Y]

  // States:
  // INPUT_R_STATE, CLEAN_IN_R_STATE
  // INPUT_Y_STATE, CLEAN_IN_Y_STATE
  // INPUT_L_STATE, CLEAN_IN_L_STATE
  // INPUT_M_STATE, CLEAN_IN_M_STATE
  // INPUT_P_STATE, CLEAN_IN_P_STATE
  // INPUT_S_STATE, CLEAN_IN_S_STATE
  // INPUT_W_STATE, CLEAN_IN_W_STATE
  // INPUT_X_STATE, CLEAN_IN_X_STATE

  // OUTPUT_Y_STATE, CLEAN_OUT_Y_STATE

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
    STARTER_P_IN_STATE,
    INPUT_P_IN_I_STATE,
    INPUT_P_IN_Y_STATE,
    INPUT_P_IN_K_STATE,
    CLEAN_P_IN_I_STATE,
    CLEAN_P_IN_Y_STATE,
    CLEAN_P_IN_K_STATE
  } controller_p_in_fsm;

  typedef enum logic [2:0] {
    STARTER_Q_IN_STATE,
    INPUT_Q_IN_Y_STATE,
    INPUT_Q_IN_L_STATE,
    CLEAN_Q_IN_Y_STATE,
    CLEAN_Q_IN_L_STATE
  } controller_q_in_fsm;

  // Ops
  typedef enum logic [2:0] {
    STARTER_TENSOR_MATRIX_PRODUCT_STATE,
    INPUT_I_TENSOR_MATRIX_PRODUCT_STATE,
    INPUT_J_TENSOR_MATRIX_PRODUCT_STATE,
    INPUT_K_TENSOR_MATRIX_PRODUCT_STATE,
    CLEAN_I_TENSOR_MATRIX_PRODUCT_STATE,
    CLEAN_J_TENSOR_MATRIX_PRODUCT_STATE,
    CLEAN_K_TENSOR_MATRIX_PRODUCT_STATE
  } controller_tensor_matrix_product_fsm;

  typedef enum logic [2:0] {
    STARTER_MATRIX_VECTOR_PRODUCT_STATE,
    INPUT_I_MATRIX_VECTOR_PRODUCT_STATE,
    INPUT_J_MATRIX_VECTOR_PRODUCT_STATE,
    CLEAN_I_MATRIX_VECTOR_PRODUCT_STATE,
    CLEAN_J_MATRIX_VECTOR_PRODUCT_STATE
  } controller_matrix_vector_product_fsm;

  // Output
  typedef enum logic [1:0] {
    STARTER_Y_OUT_STATE,
    CLEAN_Y_OUT_Y_STATE,
    OUTPUT_Y_OUT_Y_STATE
  } controller_y_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Size
  wire                                 [CONTROL_SIZE-1:0] SIZE_M_IN;
  wire                                 [CONTROL_SIZE-1:0] SIZE_S_IN;

  // Finite State Machine
  // Input
  controller_w_in_fsm                                     controller_w_in_fsm_int = STARTER_W_IN_STATE;
  controller_k_in_fsm                                     controller_k_in_fsm_int = STARTER_K_IN_STATE;
  controller_u_in_fsm                                     controller_u_in_fsm_int = STARTER_U_IN_STATE;
  controller_v_in_fsm                                     controller_v_in_fsm_int = STARTER_V_IN_STATE;
  controller_d_in_fsm                                     controller_d_in_fsm_int = STARTER_D_IN_STATE;
  controller_b_in_fsm                                     controller_b_in_fsm_int = STARTER_B_IN_STATE;

  controller_x_in_fsm                                     controller_x_in_fsm_int = STARTER_X_IN_STATE;

  controller_p_in_fsm                                     controller_p_in_fsm_int = STARTER_P_IN_STATE;
  controller_q_in_fsm                                     controller_q_in_fsm_int = STARTER_Q_IN_STATE;

  // Ops
  controller_tensor_matrix_product_fsm                    controller_tensor_matrix_product_fsm_int = STARTER_TENSOR_MATRIX_PRODUCT_STATE;
  controller_matrix_vector_product_fsm                    controller_matrix_vector_product_fsm_int = STARTER_MATRIX_VECTOR_PRODUCT_STATE;

  // Output
  controller_y_out_fsm                                    controller_y_out_fsm_int = STARTER_Y_OUT_STATE;

  // Buffer
  // Input
  matrix_buffer                                           matrix_w_in_int;
  tensor_buffer                                           tensor_k_in_int;
  matrix_buffer                                           matrix_u_in_int;
  matrix_buffer                                           matrix_v_in_int;
  tensor_buffer                                           tensor_d_in_int;
  vector_buffer                                           vector_b_in_int;

  vector_buffer                                           vector_x_in_int;

  tensor_buffer                                           tensor_p_in_int;
  matrix_buffer                                           matrix_q_in_int;

  // Ops
  tensor_buffer                                           tensor_operation_int;
  matrix_buffer                                           matrix_operation_int;
  vector_buffer                                           vector_operation_int;

  // Output
  vector_buffer                                           vector_y_out_int;

  // Control Internal - Index
  // Input
  reg                                  [CONTROL_SIZE-1:0] index_l_w_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_x_w_in_loop;

  reg                                  [CONTROL_SIZE-1:0] index_i_k_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_l_k_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_k_k_in_loop;

  reg                                  [CONTROL_SIZE-1:0] index_l_u_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_p_u_in_loop;

  reg                                  [CONTROL_SIZE-1:0] index_l_v_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_s_v_in_loop;

  reg                                  [CONTROL_SIZE-1:0] index_i_d_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_l_d_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_m_d_in_loop;

  reg                                  [CONTROL_SIZE-1:0] index_l_b_in_loop;

  reg                                  [CONTROL_SIZE-1:0] index_x_x_in_loop;

  reg                                  [CONTROL_SIZE-1:0] index_i_p_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_y_p_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_k_p_in_loop;

  reg                                  [CONTROL_SIZE-1:0] index_y_q_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_l_q_in_loop;

  // Ops
  reg                                  [CONTROL_SIZE-1:0] index_i_matrix_vector_product_loop;
  reg                                  [CONTROL_SIZE-1:0] index_j_matrix_vector_product_loop;

  reg                                  [CONTROL_SIZE-1:0] index_i_tensor_matrix_product_loop;
  reg                                  [CONTROL_SIZE-1:0] index_j_tensor_matrix_product_loop;
  reg                                  [CONTROL_SIZE-1:0] index_k_tensor_matrix_product_loop;

  // Output
  reg                                  [CONTROL_SIZE-1:0] index_y_y_out_loop;

  // Control Internal - Enable
  // Input
  reg                                                     data_w_in_enable_int;
  reg                                                     data_k_in_enable_int;
  reg                                                     data_u_in_enable_int;
  reg                                                     data_v_in_enable_int;
  reg                                                     data_d_in_enable_int;
  reg                                                     data_b_in_enable_int;

  reg                                                     data_x_in_enable_int;

  reg                                                     data_p_in_enable_int;
  reg                                                     data_q_in_enable_int;

  // Ops
  reg                                                     data_tensor_matrix_product_enable_int;
  reg                                                     data_matrix_vector_product_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // CONTROLLER
  //////////////////////////////////////////////////////////////////////////////

  // CONTROLLER
  // CONTROL
  reg                                                     start_controller;
  wire                                                    ready_controller;

  reg                                                     w_in_l_enable_controller;
  reg                                                     w_in_x_enable_controller;

  wire                                                    w_out_l_enable_controller;
  wire                                                    w_out_x_enable_controller;

  reg                                                     k_in_i_enable_controller;
  reg                                                     k_in_l_enable_controller;
  reg                                                     k_in_k_enable_controller;

  wire                                                    k_out_i_enable_controller;
  wire                                                    k_out_l_enable_controller;
  wire                                                    k_out_k_enable_controller;

  reg                                                     d_in_i_enable_controller;
  reg                                                     d_in_l_enable_controller;
  reg                                                     d_in_m_enable_controller;

  wire                                                    d_out_i_enable_controller;
  wire                                                    d_out_l_enable_controller;
  wire                                                    d_out_m_enable_controller;

  reg                                                     u_in_l_enable_controller;
  reg                                                     u_in_p_enable_controller;

  wire                                                    u_out_l_enable_controller;
  wire                                                    u_out_p_enable_controller;

  reg                                                     v_in_l_enable_controller;
  reg                                                     v_in_s_enable_controller;

  wire                                                    v_out_l_enable_controller;
  wire                                                    v_out_s_enable_controller;

  reg                                                     b_in_enable_controller;

  wire                                                    b_out_enable_controller;

  reg                                                     x_in_enable_controller;

  wire                                                    x_out_enable_controller;

  reg                                                     r_in_i_enable_controller;
  reg                                                     r_in_k_enable_controller;

  wire                                                    r_out_i_enable_controller;
  wire                                                    r_out_k_enable_controller;

  reg                                                     rho_in_i_enable_controller;
  reg                                                     rho_in_m_enable_controller;

  wire                                                    rho_out_i_enable_controller;
  wire                                                    rho_out_m_enable_controller;

  reg                                                     xi_in_enable_controller;

  wire                                                    xi_out_enable_controller;

  reg                                                     h_in_enable_controller;

  wire                                                    h_out_enable_controller;

  // DATA
  reg                                  [CONTROL_SIZE-1:0] size_x_in_controller;
  reg                                  [CONTROL_SIZE-1:0] size_w_in_controller;
  reg                                  [CONTROL_SIZE-1:0] size_l_in_controller;
  reg                                  [CONTROL_SIZE-1:0] size_r_in_controller;
  reg                                  [CONTROL_SIZE-1:0] size_s_in_controller;
  reg                                  [CONTROL_SIZE-1:0] size_m_in_controller;

  reg                                  [   DATA_SIZE-1:0] w_in_controller;
  reg                                  [   DATA_SIZE-1:0] d_in_controller;
  reg                                  [   DATA_SIZE-1:0] k_in_controller;
  reg                                  [   DATA_SIZE-1:0] u_in_controller;
  reg                                  [   DATA_SIZE-1:0] v_in_controller;
  reg                                  [   DATA_SIZE-1:0] b_in_controller;

  reg                                  [   DATA_SIZE-1:0] x_in_controller;
  reg                                  [   DATA_SIZE-1:0] r_in_controller;
  reg                                  [   DATA_SIZE-1:0] rho_in_controller;
  reg                                  [   DATA_SIZE-1:0] xi_in_controller;
  reg                                  [   DATA_SIZE-1:0] h_in_controller;

  wire                                 [   DATA_SIZE-1:0] h_out_controller;

  // OUTPUT VECTOR
  // CONTROL
  reg                                                     start_output_vector;
  wire                                                    ready_output_vector;

  reg                                                     p_in_i_enable_output_vector;
  reg                                                     p_in_y_enable_output_vector;
  reg                                                     p_in_k_enable_output_vector;

  wire                                                    p_out_i_enable_output_vector;
  wire                                                    p_out_y_enable_output_vector;
  wire                                                    p_out_k_enable_output_vector;

  reg                                                     r_in_i_enable_output_vector;
  reg                                                     r_in_k_enable_output_vector;

  wire                                                    r_out_i_enable_output_vector;
  wire                                                    r_out_k_enable_output_vector;

  reg                                                     q_in_y_enable_output_vector;
  reg                                                     q_in_l_enable_output_vector;

  wire                                                    q_out_y_enable_output_vector;
  wire                                                    q_out_l_enable_output_vector;

  reg                                                     h_in_enable_output_vector;

  wire                                                    h_out_enable_output_vector;

  wire                                                    y_in_enable_output_vector;

  // DATA
  reg                                  [CONTROL_SIZE-1:0] size_y_in_output_vector;
  reg                                  [CONTROL_SIZE-1:0] size_l_in_output_vector;
  reg                                  [CONTROL_SIZE-1:0] size_w_in_output_vector;
  reg                                  [CONTROL_SIZE-1:0] size_r_in_output_vector;

  reg                                  [   DATA_SIZE-1:0] p_in_output_vector;
  reg                                  [   DATA_SIZE-1:0] r_in_output_vector;

  reg                                  [   DATA_SIZE-1:0] q_in_output_vector;
  reg                                  [   DATA_SIZE-1:0] h_in_output_vector;

  wire                                 [   DATA_SIZE-1:0] y_out_output_vector;

  // INTERFACE VECTOR
  // CONTROL
  reg                                                     start_interface_vector;
  wire                                                    ready_interface_vector;

  // Weight
  reg                                                     u_in_s_enable_interface_vector;
  reg                                                     u_in_l_enable_interface_vector;

  wire                                                    u_out_s_enable_interface_vector;
  wire                                                    u_out_l_enable_interface_vector;

  // Hidden State
  reg                                                     h_in_enable_interface_vector;

  wire                                                    h_out_enable_interface_vector;

  // Interface
  wire                                                    xi_out_enable_interface_vector;

  // DATA
  reg                                  [CONTROL_SIZE-1:0] size_s_in_interface_vector;
  reg                                  [CONTROL_SIZE-1:0] size_l_in_interface_vector;

  reg                                  [   DATA_SIZE-1:0] u_in_interface_vector;

  reg                                  [   DATA_SIZE-1:0] h_in_interface_vector;

  wire                                 [   DATA_SIZE-1:0] xi_out_interface_vector;

  // MATRIX VECTOR PRODUCT
  // CONTROL
  reg                                                     start_matrix_vector_product;
  wire                                                    ready_matrix_vector_product;

  reg                                                     data_a_in_i_enable_matrix_vector_product;
  reg                                                     data_a_in_j_enable_matrix_vector_product;
  reg                                                     data_b_in_enable_matrix_vector_product;

  wire                                                    data_i_enable_matrix_vector_product;
  wire                                                    data_j_enable_matrix_vector_product;

  wire                                                    data_out_enable_matrix_vector_product;

  // DATA
  reg                                  [CONTROL_SIZE-1:0] size_a_i_in_matrix_vector_product;
  reg                                  [CONTROL_SIZE-1:0] size_a_j_in_matrix_vector_product;
  reg                                  [CONTROL_SIZE-1:0] size_b_in_matrix_vector_product;
  reg                                  [   DATA_SIZE-1:0] data_a_in_matrix_vector_product;
  reg                                  [   DATA_SIZE-1:0] data_b_in_matrix_vector_product;
  wire                                 [   DATA_SIZE-1:0] data_out_matrix_vector_product;

  // INTERFACE MATRIX
  // CONTROL
  reg                                                     start_interface_matrix;
  wire                                                    ready_interface_matrix;

  // Weight
  reg                                                     u_in_m_enable_interface_matrix;
  reg                                                     u_in_l_enable_interface_matrix;
  reg                                                     u_in_i_enable_interface_matrix;

  wire                                                    u_out_m_enable_interface_matrix;
  wire                                                    u_out_l_enable_interface_matrix;
  wire                                                    u_out_i_enable_interface_matrix;

  // Hidden State
  reg                                                     h_in_i_enable_interface_matrix;
  reg                                                     h_in_l_enable_interface_matrix;

  wire                                                    h_out_i_enable_interface_matrix;
  wire                                                    h_out_l_enable_interface_matrix;

  // Interface
  wire                                                    rho_out_i_enable_interface_matrix;
  wire                                                    rho_out_m_enable_interface_matrix;

  // DATA
  reg                                  [CONTROL_SIZE-1:0] size_m_in_interface_matrix;
  reg                                  [CONTROL_SIZE-1:0] size_r_in_interface_matrix;
  reg                                  [CONTROL_SIZE-1:0] size_l_in_interface_matrix;

  reg                                  [   DATA_SIZE-1:0] u_in_interface_matrix;

  reg                                  [   DATA_SIZE-1:0] h_in_interface_matrix;

  wire                                 [   DATA_SIZE-1:0] rho_out_interface_matrix;

  // TENSOR MATRIX PRODUCT
  // CONTROL
  reg                                                     start_tensor_matrix_product;
  wire                                                    ready_tensor_matrix_product;

  reg                                                     data_a_in_i_enable_tensor_matrix_product;
  reg                                                     data_a_in_j_enable_tensor_matrix_product;
  reg                                                     data_a_in_k_enable_tensor_matrix_product;
  reg                                                     data_b_in_i_enable_tensor_matrix_product;
  reg                                                     data_b_in_j_enable_tensor_matrix_product;

  wire                                                    data_i_enable_tensor_matrix_product;
  wire                                                    data_j_enable_tensor_matrix_product;
  wire                                                    data_k_enable_tensor_matrix_product;

  wire                                                    data_out_i_enable_tensor_matrix_product;
  wire                                                    data_out_j_enable_tensor_matrix_product;

  // DATA
  reg                                  [CONTROL_SIZE-1:0] size_a_i_in_tensor_matrix_product;
  reg                                  [CONTROL_SIZE-1:0] size_a_j_in_tensor_matrix_product;
  reg                                  [CONTROL_SIZE-1:0] size_a_k_in_tensor_matrix_product;
  reg                                  [CONTROL_SIZE-1:0] size_b_i_in_tensor_matrix_product;
  reg                                  [CONTROL_SIZE-1:0] size_b_j_in_tensor_matrix_product;
  reg                                  [   DATA_SIZE-1:0] data_a_in_tensor_matrix_product;
  reg                                  [   DATA_SIZE-1:0] data_b_in_tensor_matrix_product;
  wire                                 [   DATA_SIZE-1:0] data_out_tensor_matrix_product;

  //////////////////////////////////////////////////////////////////////////////
  // READ HEADS
  //////////////////////////////////////////////////////////////////////////////

  // READING
  // CONTROL
  reg                                                     start_reading;
  wire                                                    ready_reading;

  reg                                                     m_in_j_enable_reading;
  reg                                                     m_in_k_enable_reading;

  reg                                                     w_in_i_enable_reading;
  reg                                                     w_in_j_enable_reading;

  wire                                                    m_out_j_enable_reading;
  wire                                                    m_out_k_enable_reading;

  wire                                                    w_out_i_enable_reading;
  wire                                                    w_out_j_enable_reading;

  wire                                                    r_out_i_enable_reading;
  wire                                                    r_out_k_enable_reading;

  // DATA
  reg                                  [CONTROL_SIZE-1:0] size_r_in_reading;
  reg                                  [CONTROL_SIZE-1:0] size_n_in_reading;
  reg                                  [CONTROL_SIZE-1:0] size_w_in_reading;

  reg                                  [   DATA_SIZE-1:0] w_in_reading;
  reg                                  [   DATA_SIZE-1:0] m_in_reading;
  wire                                 [   DATA_SIZE-1:0] r_out_reading;

  //////////////////////////////////////////////////////////////////////////////
  // WRITE HEADS
  //////////////////////////////////////////////////////////////////////////////

  // WRITING
  // CONTROL
  reg                                                     start_writing;
  wire                                                    ready_writing;

  reg                                                     m_in_j_enable_writing;
  reg                                                     m_in_k_enable_writing;

  reg                                                     w_in_i_enable_writing;
  reg                                                     w_in_j_enable_writing;

  reg                                                     a_in_enable_writing;

  wire                                                    w_out_i_enable_writing;
  wire                                                    w_out_j_enable_writing;

  wire                                                    a_out_enable_writing;

  wire                                                    m_out_j_enable_writing;
  wire                                                    m_out_k_enable_writing;

  // DATA
  reg                                  [CONTROL_SIZE-1:0] size_r_in_writing;
  reg                                  [CONTROL_SIZE-1:0] size_n_in_writing;
  reg                                  [CONTROL_SIZE-1:0] size_w_in_writing;

  reg                                  [   DATA_SIZE-1:0] m_in_writing;
  reg                                  [   DATA_SIZE-1:0] a_in_writing;
  reg                                  [   DATA_SIZE-1:0] w_in_writing;
  wire                                 [   DATA_SIZE-1:0] m_out_writing;

  // ERASING
  // CONTROL
  reg                                                     start_erasing;
  wire                                                    ready_erasing;

  reg                                                     m_in_j_enable_erasing;
  reg                                                     m_in_k_enable_erasing;

  reg                                                     w_in_i_enable_erasing;
  reg                                                     w_in_j_enable_erasing;

  reg                                                     e_in_enable_erasing;

  wire                                                    w_out_i_enable_erasing;
  wire                                                    w_out_j_enable_erasing;

  wire                                                    e_out_enable_erasing;

  wire                                                    m_out_j_enable_erasing;
  wire                                                    m_out_k_enable_erasing;

  // DATA
  reg                                  [CONTROL_SIZE-1:0] size_r_in_erasing;
  reg                                  [CONTROL_SIZE-1:0] size_n_in_erasing;
  reg                                  [CONTROL_SIZE-1:0] size_w_in_erasing;

  reg                                  [   DATA_SIZE-1:0] m_in_erasing;
  reg                                  [   DATA_SIZE-1:0] e_in_erasing;
  reg                                  [   DATA_SIZE-1:0] w_in_erasing;
  wire                                 [   DATA_SIZE-1:0] m_out_erasing;

  //////////////////////////////////////////////////////////////////////////////
  // MEMORY
  //////////////////////////////////////////////////////////////////////////////

  // ADDRESSING
  // CONTROL
  reg                                                     start_addressing;
  wire                                                    ready_addressing;

  reg                                                     k_in_i_enable_addressing;
  reg                                                     k_in_k_enable_addressing;

  reg                                                     beta_in_enable_addressing;

  reg                                                     g_in_enable_addressing;

  reg                                                     s_in_i_enable_addressing;
  reg                                                     s_in_j_enable_addressing;

  reg                                                     gamma_in_enable_addressing;

  wire                                                    k_out_i_enable_addressing;
  wire                                                    k_out_k_enable_addressing;

  wire                                                    beta_out_enable_addressing;

  wire                                                    g_out_enable_addressing;

  wire                                                    s_out_i_enable_addressing;
  wire                                                    s_out_j_enable_addressing;

  wire                                                    gamma_out_enable_addressing;

  reg                                                     m_in_j_enable_addressing;
  reg                                                     m_in_k_enable_addressing;

  wire                                                    m_out_j_enable_addressing;
  wire                                                    m_out_k_enable_addressing;

  reg                                                     w_in_i_enable_addressing;
  reg                                                     w_in_j_enable_addressing;

  wire                                                    w_out_i_enable_addressing;
  wire                                                    w_out_j_enable_addressing;

  // DATA
  reg                                  [CONTROL_SIZE-1:0] size_r_in_addressing;
  reg                                  [CONTROL_SIZE-1:0] size_n_in_addressing;
  reg                                  [CONTROL_SIZE-1:0] size_w_in_addressing;

  reg                                  [   DATA_SIZE-1:0] k_in_addressing;
  reg                                  [   DATA_SIZE-1:0] beta_in_addressing;
  reg                                  [   DATA_SIZE-1:0] g_in_addressing;
  reg                                  [   DATA_SIZE-1:0] s_in_addressing;
  reg                                  [   DATA_SIZE-1:0] gamma_in_addressing;

  reg                                  [   DATA_SIZE-1:0] m_in_addressing;

  reg                                  [   DATA_SIZE-1:0] w_in_addressing;
  wire                                 [   DATA_SIZE-1:0] w_out_addressing;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // SIZE
  // ARITHMETIC M: [RHO] = N + W + 3
  assign SIZE_M_IN = SIZE_N_IN + SIZE_W_IN + (CONTROL_SIZE)'(3);

  // ARITHMETIC S: [XI] = 2·W
  assign SIZE_S_IN = SIZE_W_IN + SIZE_W_IN;

  // CONTROL
  always @(posedge CLK or negedge RST) begin : w_in_fsm
    if (RST == 1'b0) begin
      controller_w_in_fsm_int <= STARTER_W_IN_STATE;

      // Control Outputs
      W_OUT_X_ENABLE       <= 1'b0;
      W_OUT_L_ENABLE       <= 1'b0;

      // Control Internal
      index_x_w_in_loop    <= ZERO_CONTROL;
      index_l_w_in_loop    <= ZERO_CONTROL;

      data_w_in_enable_int <= 1'b0;

    end else begin
      case (controller_w_in_fsm_int)
        STARTER_W_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            W_OUT_X_ENABLE          <= 1'b1;
            W_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_x_w_in_loop       <= ZERO_CONTROL;
            index_l_w_in_loop       <= ZERO_CONTROL;

            data_w_in_enable_int    <= 1'b0;

            // FSM Control
            controller_w_in_fsm_int <= INPUT_W_IN_X_STATE;
          end else begin
            // Control Outputs
            W_OUT_X_ENABLE <= 1'b0;
            W_OUT_L_ENABLE <= 1'b0;
          end

        end
        INPUT_W_IN_X_STATE: begin  // STEP 1

          if ((W_IN_X_ENABLE == 1'b1) && (W_IN_L_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_x_w_in_loop, index_l_w_in_loop)] <= W_IN;

            // FSM Control
            controller_w_in_fsm_int                                             <= CLEAN_W_IN_L_STATE;
          end

          // Control Outputs
          W_OUT_X_ENABLE <= 1'b0;
          W_OUT_L_ENABLE <= 1'b0;

        end
        INPUT_W_IN_L_STATE: begin  // STEP 2

          if (W_IN_L_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_x_w_in_loop, index_l_w_in_loop)] <= W_IN;

            // FSM Control
            if (index_l_w_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_w_in_fsm_int <= CLEAN_W_IN_X_STATE;
            end else begin
              controller_w_in_fsm_int <= CLEAN_W_IN_L_STATE;
            end
          end

          // Control Outputs
          W_OUT_L_ENABLE <= 1'b0;

        end
        CLEAN_W_IN_X_STATE: begin  // STEP 3

          if ((index_x_w_in_loop == SIZE_X_IN - ONE_CONTROL) && (index_l_w_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            W_OUT_X_ENABLE          <= 1'b1;
            W_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_x_w_in_loop       <= ZERO_CONTROL;
            index_l_w_in_loop       <= ZERO_CONTROL;

            data_w_in_enable_int    <= 1'b1;

            // FSM Control
            controller_w_in_fsm_int <= STARTER_W_IN_STATE;
          end else if ((index_x_w_in_loop < SIZE_X_IN - ONE_CONTROL) && (index_l_w_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            W_OUT_X_ENABLE          <= 1'b1;
            W_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_x_w_in_loop       <= index_x_w_in_loop + ONE_CONTROL;
            index_l_w_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= INPUT_W_IN_X_STATE;
          end

        end
        CLEAN_W_IN_L_STATE: begin  // STEP 4

          if (index_l_w_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            W_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_l_w_in_loop       <= index_l_w_in_loop + ONE_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= INPUT_W_IN_L_STATE;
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
      controller_k_in_fsm_int <= STARTER_K_IN_STATE;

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
            controller_k_in_fsm_int <= INPUT_K_IN_L_STATE;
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
            controller_k_in_fsm_int                                                                <= CLEAN_K_IN_I_STATE;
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
            if (index_k_k_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_k_in_fsm_int <= CLEAN_K_IN_I_STATE;
            end else begin
              controller_k_in_fsm_int <= CLEAN_K_IN_L_STATE;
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
      controller_u_in_fsm_int <= STARTER_U_IN_STATE;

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
      controller_v_in_fsm_int <= STARTER_V_IN_STATE;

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
      controller_d_in_fsm_int <= STARTER_D_IN_STATE;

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
            controller_d_in_fsm_int <= INPUT_D_IN_L_STATE;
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
            controller_d_in_fsm_int                                                                <= CLEAN_D_IN_I_STATE;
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
            if (index_m_d_in_loop == SIZE_N_IN - ONE_CONTROL) begin
              controller_d_in_fsm_int <= CLEAN_D_IN_I_STATE;
            end else begin
              controller_d_in_fsm_int <= CLEAN_D_IN_L_STATE;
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
            if ((index_l_d_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_m_d_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
              controller_d_in_fsm_int <= CLEAN_D_IN_I_STATE;
            end else if (index_m_d_in_loop == SIZE_W_IN - ONE_CONTROL) begin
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
      controller_b_in_fsm_int <= STARTER_B_IN_STATE;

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
      controller_x_in_fsm_int <= STARTER_X_IN_STATE;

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

  always @(posedge CLK or negedge RST) begin : p_in_fsm
    if (RST == 1'b0) begin
      controller_p_in_fsm_int <= STARTER_P_IN_STATE;

      // Control Outputs
      P_OUT_I_ENABLE       <= 1'b0;
      P_OUT_Y_ENABLE       <= 1'b0;
      P_OUT_K_ENABLE       <= 1'b0;

      // Control Internal
      index_i_p_in_loop    <= ZERO_CONTROL;
      index_y_p_in_loop    <= ZERO_CONTROL;
      index_k_p_in_loop    <= ZERO_CONTROL;

      data_p_in_enable_int <= 1'b0;

    end else begin
      case (controller_p_in_fsm_int)
        STARTER_P_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            P_OUT_I_ENABLE          <= 1'b1;
            P_OUT_Y_ENABLE          <= 1'b1;
            P_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_i_p_in_loop       <= ZERO_CONTROL;
            index_y_p_in_loop       <= ZERO_CONTROL;
            index_k_p_in_loop       <= ZERO_CONTROL;

            data_p_in_enable_int    <= 1'b0;

            // FSM Control
            controller_p_in_fsm_int <= INPUT_P_IN_Y_STATE;
          end else begin
            // Control Outputs
            P_OUT_I_ENABLE <= 1'b0;
            P_OUT_Y_ENABLE <= 1'b0;
            P_OUT_K_ENABLE <= 1'b0;
          end

        end
        INPUT_P_IN_I_STATE: begin  // STEP 1

          if ((P_IN_I_ENABLE == 1'b1) && (P_IN_Y_ENABLE == 1'b1) && (P_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_p_in_int[tensor_index(index_i_p_in_loop, index_y_p_in_loop, index_k_p_in_loop)] <= P_IN;

            // FSM Control
            controller_p_in_fsm_int                                                                <= CLEAN_P_IN_I_STATE;
          end

          // Control Outputs
          P_OUT_I_ENABLE <= 1'b0;
          P_OUT_Y_ENABLE <= 1'b0;
          P_OUT_K_ENABLE <= 1'b0;

        end
        INPUT_P_IN_Y_STATE: begin  // STEP 2

          if ((P_IN_Y_ENABLE == 1'b1) && (P_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_p_in_int[tensor_index(index_i_p_in_loop, index_y_p_in_loop, index_k_p_in_loop)] <= P_IN;

            // FSM Control
            if (index_k_p_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_p_in_fsm_int <= CLEAN_P_IN_I_STATE;
            end else begin
              controller_p_in_fsm_int <= CLEAN_P_IN_Y_STATE;
            end
          end

          // Control Outputs
          P_OUT_Y_ENABLE <= 1'b0;
          P_OUT_K_ENABLE <= 1'b0;

        end
        INPUT_P_IN_K_STATE: begin  // STEP 3

          if (P_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_p_in_int[tensor_index(index_i_p_in_loop, index_y_p_in_loop, index_k_p_in_loop)] <= P_IN;

            // FSM Control
            if ((index_y_p_in_loop == SIZE_Y_IN - ONE_CONTROL) && (index_k_p_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
              controller_p_in_fsm_int <= CLEAN_P_IN_I_STATE;
            end else if (index_k_p_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_p_in_fsm_int <= CLEAN_P_IN_Y_STATE;
            end else begin
              controller_p_in_fsm_int <= CLEAN_P_IN_K_STATE;
            end
          end

          // Control Outputs
          P_OUT_K_ENABLE <= 1'b0;

        end
        CLEAN_P_IN_I_STATE: begin  // STEP 3

          if ((index_i_p_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_y_p_in_loop == SIZE_Y_IN - ONE_CONTROL) && (index_k_p_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            P_OUT_I_ENABLE          <= 1'b1;
            P_OUT_Y_ENABLE          <= 1'b1;
            P_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_i_p_in_loop       <= ZERO_CONTROL;
            index_y_p_in_loop       <= ZERO_CONTROL;
            index_k_p_in_loop       <= ZERO_CONTROL;

            data_p_in_enable_int    <= 1'b1;

            // FSM Control
            controller_p_in_fsm_int <= STARTER_P_IN_STATE;
          end else if ((index_i_p_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_y_p_in_loop == SIZE_Y_IN - ONE_CONTROL) && (index_k_p_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            P_OUT_I_ENABLE          <= 1'b1;
            P_OUT_Y_ENABLE          <= 1'b1;
            P_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_i_p_in_loop       <= index_i_p_in_loop + ONE_CONTROL;
            index_y_p_in_loop       <= ZERO_CONTROL;
            index_k_p_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_p_in_fsm_int <= INPUT_P_IN_I_STATE;
          end

        end
        CLEAN_P_IN_Y_STATE: begin  // STEP 3

          if ((index_y_p_in_loop < SIZE_Y_IN - ONE_CONTROL) && (index_k_p_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            P_OUT_Y_ENABLE          <= 1'b1;
            P_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_y_p_in_loop       <= index_y_p_in_loop + ONE_CONTROL;
            index_k_p_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_p_in_fsm_int <= INPUT_P_IN_Y_STATE;
          end

        end
        CLEAN_P_IN_K_STATE: begin  // STEP 4

          if (index_k_p_in_loop < SIZE_W_IN - ONE_CONTROL) begin
            // Control Outputs
            P_OUT_K_ENABLE          <= 1'b1;

            // Control Internal
            index_k_p_in_loop       <= index_k_p_in_loop + ONE_CONTROL;

            // FSM Control
            controller_p_in_fsm_int <= INPUT_P_IN_K_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_p_in_fsm_int <= STARTER_P_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : q_in_fsm
    if (RST == 1'b0) begin
      controller_q_in_fsm_int <= STARTER_Q_IN_STATE;

      // Control Outputs
      Q_OUT_Y_ENABLE       <= 1'b0;
      Q_OUT_L_ENABLE       <= 1'b0;

      // Control Internal
      index_y_q_in_loop    <= ZERO_CONTROL;
      index_l_q_in_loop    <= ZERO_CONTROL;

      data_q_in_enable_int <= 1'b0;

    end else begin
      case (controller_q_in_fsm_int)
        STARTER_Q_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            Q_OUT_Y_ENABLE          <= 1'b1;
            Q_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_y_q_in_loop       <= ZERO_CONTROL;
            index_l_q_in_loop       <= ZERO_CONTROL;

            data_q_in_enable_int    <= 1'b0;

            // FSM Control
            controller_q_in_fsm_int <= INPUT_Q_IN_Y_STATE;
          end else begin
            // Control Outputs
            Q_OUT_Y_ENABLE <= 1'b0;
            Q_OUT_L_ENABLE <= 1'b0;
          end

        end
        INPUT_Q_IN_Y_STATE: begin  // STEP 1

          if ((Q_IN_Y_ENABLE == 1'b1) && (Q_IN_L_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_q_in_int[matrix_index(index_y_q_in_loop, index_l_q_in_loop)] <= Q_IN;

            // FSM Control
            controller_q_in_fsm_int                                             <= CLEAN_Q_IN_L_STATE;
          end

          // Control Outputs
          Q_OUT_Y_ENABLE <= 1'b0;
          Q_OUT_L_ENABLE <= 1'b0;

        end
        INPUT_Q_IN_L_STATE: begin  // STEP 2

          if (Q_IN_L_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_q_in_int[matrix_index(index_y_q_in_loop, index_l_q_in_loop)] <= Q_IN;

            // FSM Control
            if (index_l_q_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_q_in_fsm_int <= CLEAN_Q_IN_Y_STATE;
            end else begin
              controller_q_in_fsm_int <= CLEAN_Q_IN_L_STATE;
            end
          end

          // Control Outputs
          Q_OUT_L_ENABLE <= 1'b0;

        end
        CLEAN_Q_IN_Y_STATE: begin  // STEP 3

          if ((index_y_q_in_loop == SIZE_Y_IN - ONE_CONTROL) && (index_l_q_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            Q_OUT_Y_ENABLE          <= 1'b1;
            Q_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_y_q_in_loop       <= ZERO_CONTROL;
            index_l_q_in_loop       <= ZERO_CONTROL;

            data_q_in_enable_int    <= 1'b1;

            // FSM Control
            controller_q_in_fsm_int <= STARTER_Q_IN_STATE;
          end else if ((index_y_q_in_loop < SIZE_Y_IN - ONE_CONTROL) && (index_l_q_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            Q_OUT_Y_ENABLE          <= 1'b1;
            Q_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_y_q_in_loop       <= index_y_q_in_loop + ONE_CONTROL;
            index_l_q_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_q_in_fsm_int <= INPUT_Q_IN_Y_STATE;
          end

        end
        CLEAN_Q_IN_L_STATE: begin  // STEP 4

          if (index_l_q_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            Q_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_l_q_in_loop       <= index_l_q_in_loop + ONE_CONTROL;

            // FSM Control
            controller_q_in_fsm_int <= INPUT_Q_IN_L_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_q_in_fsm_int <= STARTER_Q_IN_STATE;
        end
      endcase
    end
  end

  // INTERFACE_VECTOR_STATE

  // xi(t;s) = U(s;l)·h(t;l)
  always @(posedge CLK or negedge RST) begin : matrix_vector_product_fsm
    if (RST == 1'b0) begin
      controller_matrix_vector_product_fsm_int <= STARTER_MATRIX_VECTOR_PRODUCT_STATE;

      // Control Internal
      data_a_in_i_enable_matrix_vector_product <= 1'b0;
      data_a_in_j_enable_matrix_vector_product <= 1'b0;
      data_b_in_enable_matrix_vector_product   <= 1'b0;

      data_matrix_vector_product_enable_int    <= 1'b0;

      index_i_matrix_vector_product_loop       <= ZERO_CONTROL;
      index_j_matrix_vector_product_loop       <= ZERO_CONTROL;

    end else begin
      case (controller_matrix_vector_product_fsm_int)
        STARTER_MATRIX_VECTOR_PRODUCT_STATE: begin  // STEP 0
          // Control Internal
          data_a_in_i_enable_matrix_vector_product <= 1'b0;
          data_a_in_j_enable_matrix_vector_product <= 1'b0;
          data_b_in_enable_matrix_vector_product   <= 1'b0;

          data_matrix_vector_product_enable_int    <= 1'b0;

          if (data_p_in_enable_int == 1'b1 && data_w_in_enable_int == 1'b1) begin
            // Data Inputs
            size_a_i_in_matrix_vector_product        <= SIZE_L_IN;
            size_a_j_in_matrix_vector_product        <= SIZE_R_IN;
            size_b_in_matrix_vector_product          <= SIZE_L_IN;

            // Control Internal
            index_i_matrix_vector_product_loop       <= ZERO_CONTROL;
            index_j_matrix_vector_product_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_matrix_vector_product_fsm_int <= INPUT_I_MATRIX_VECTOR_PRODUCT_STATE;
          end

        end
        INPUT_I_MATRIX_VECTOR_PRODUCT_STATE: begin  // STEP 5

          // Data Inputs
          data_a_in_matrix_vector_product <= matrix_operation_int[matrix_index(index_i_matrix_vector_product_loop, index_j_matrix_vector_product_loop)];
          data_b_in_matrix_vector_product <= vector_operation_int[index_j_matrix_vector_product_loop];

          // Control Internal
          if (index_i_matrix_vector_product_loop == ZERO_CONTROL && index_j_matrix_vector_product_loop == ZERO_CONTROL) begin
            start_matrix_vector_product <= 1'b1;
          end

          data_a_in_i_enable_matrix_vector_product <= 1'b1;
          data_a_in_j_enable_matrix_vector_product <= 1'b1;
          data_b_in_enable_matrix_vector_product   <= 1'b1;

          // FSM Control
          controller_matrix_vector_product_fsm_int <= CLEAN_J_MATRIX_VECTOR_PRODUCT_STATE;

        end
        INPUT_J_MATRIX_VECTOR_PRODUCT_STATE: begin  // STEP 6

          // Data Inputs
          data_a_in_matrix_vector_product          <= matrix_operation_int[matrix_index(index_i_matrix_vector_product_loop, index_j_matrix_vector_product_loop)];
          data_b_in_matrix_vector_product          <= vector_operation_int[index_j_matrix_vector_product_loop];

          // Control Internal
          data_a_in_j_enable_matrix_vector_product <= 1'b1;

          // FSM Control
          if (index_j_matrix_vector_product_loop == SIZE_R_IN - ONE_CONTROL) begin
            controller_matrix_vector_product_fsm_int <= CLEAN_I_MATRIX_VECTOR_PRODUCT_STATE;
          end else begin
            controller_matrix_vector_product_fsm_int <= CLEAN_J_MATRIX_VECTOR_PRODUCT_STATE;
          end

        end
        CLEAN_I_MATRIX_VECTOR_PRODUCT_STATE: begin  // STEP 7

          if (data_i_enable_matrix_vector_product == 1'b1 && data_j_enable_matrix_vector_product == 1'b1) begin
            if ((index_i_matrix_vector_product_loop == SIZE_L_IN - ONE_CONTROL) && (index_j_matrix_vector_product_loop == SIZE_R_IN - ONE_CONTROL)) begin
              // Data Internal
              vector_operation_int[index_i_matrix_vector_product_loop] <= data_out_matrix_vector_product;

              // Control Internal
              data_matrix_vector_product_enable_int                    <= 1'b1;

              index_i_matrix_vector_product_loop                       <= ZERO_CONTROL;
              index_j_matrix_vector_product_loop                       <= ZERO_CONTROL;

              // FSM Control
              controller_matrix_vector_product_fsm_int                 <= STARTER_MATRIX_VECTOR_PRODUCT_STATE;
            end else if ((index_i_matrix_vector_product_loop < SIZE_L_IN - ONE_CONTROL) && (index_j_matrix_vector_product_loop == SIZE_R_IN - ONE_CONTROL)) begin
              // Data Internal
              vector_operation_int[index_i_matrix_vector_product_loop] <= data_out_matrix_vector_product;

              // Control Internal
              index_i_matrix_vector_product_loop                       <= index_i_matrix_vector_product_loop + ONE_CONTROL;
              index_j_matrix_vector_product_loop                       <= ZERO_CONTROL;

              // FSM Control
              controller_matrix_vector_product_fsm_int                 <= INPUT_I_MATRIX_VECTOR_PRODUCT_STATE;
            end
          end else begin
            // Control Internal
            start_matrix_vector_product              <= 1'b0;

            data_a_in_i_enable_matrix_vector_product <= 1'b0;
            data_a_in_j_enable_matrix_vector_product <= 1'b0;
            data_b_in_enable_matrix_vector_product   <= 1'b0;
          end

        end
        CLEAN_J_MATRIX_VECTOR_PRODUCT_STATE: begin  // STEP 8

          if (data_i_enable_matrix_vector_product == 1'b1) begin
            if (index_j_matrix_vector_product_loop < SIZE_R_IN - ONE_CONTROL) begin
              // Control Internal
              index_j_matrix_vector_product_loop       <= index_j_matrix_vector_product_loop + ONE_CONTROL;

              // FSM Control
              controller_matrix_vector_product_fsm_int <= INPUT_I_MATRIX_VECTOR_PRODUCT_STATE;
            end
          end else begin
            // Control Internal
            start_matrix_vector_product              <= 1'b0;

            data_a_in_i_enable_matrix_vector_product <= 1'b0;
            data_a_in_j_enable_matrix_vector_product <= 1'b0;
            data_b_in_enable_matrix_vector_product   <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_matrix_vector_product_fsm_int <= STARTER_MATRIX_VECTOR_PRODUCT_STATE;
        end
      endcase
    end
  end

  // INTERFACE_MATRIX_STATE

  // rho(t;i;m) = U(i;m;l)·h(t;i;l)
  always @(posedge CLK or negedge RST) begin : tensor_matrix_product_fsm
    if (RST == 1'b0) begin
      controller_tensor_matrix_product_fsm_int <= STARTER_TENSOR_MATRIX_PRODUCT_STATE;

      // Control Internal
      data_a_in_i_enable_tensor_matrix_product <= 1'b0;
      data_a_in_j_enable_tensor_matrix_product <= 1'b0;
      data_a_in_k_enable_tensor_matrix_product <= 1'b0;
      data_b_in_i_enable_tensor_matrix_product <= 1'b0;
      data_b_in_j_enable_tensor_matrix_product <= 1'b0;

      data_tensor_matrix_product_enable_int    <= 1'b0;

      index_i_tensor_matrix_product_loop       <= ZERO_CONTROL;
      index_j_tensor_matrix_product_loop       <= ZERO_CONTROL;
      index_k_tensor_matrix_product_loop       <= ZERO_CONTROL;

    end else begin
      case (controller_tensor_matrix_product_fsm_int)
        STARTER_TENSOR_MATRIX_PRODUCT_STATE: begin  // STEP 0
          // Control Internal
          data_a_in_i_enable_tensor_matrix_product <= 1'b0;
          data_a_in_j_enable_tensor_matrix_product <= 1'b0;
          data_a_in_k_enable_tensor_matrix_product <= 1'b0;
          data_b_in_i_enable_tensor_matrix_product <= 1'b0;
          data_b_in_j_enable_tensor_matrix_product <= 1'b0;

          data_tensor_matrix_product_enable_int    <= 1'b0;

          if (data_p_in_enable_int == 1'b1 && data_w_in_enable_int == 1'b1) begin
            // Data Inputs
            size_a_i_in_tensor_matrix_product        <= SIZE_R_IN;
            size_a_j_in_tensor_matrix_product        <= SIZE_L_IN;
            size_a_k_in_tensor_matrix_product        <= SIZE_W_IN;
            size_b_i_in_tensor_matrix_product        <= SIZE_R_IN;
            size_b_j_in_tensor_matrix_product        <= SIZE_L_IN;

            // Control Internal
            index_i_tensor_matrix_product_loop       <= ZERO_CONTROL;
            index_j_tensor_matrix_product_loop       <= ZERO_CONTROL;
            index_k_tensor_matrix_product_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_tensor_matrix_product_fsm_int <= INPUT_I_TENSOR_MATRIX_PRODUCT_STATE;
          end

        end
        INPUT_I_TENSOR_MATRIX_PRODUCT_STATE: begin  // STEP 5

          // Data Inputs
          data_a_in_tensor_matrix_product <= tensor_operation_int[tensor_index(index_i_tensor_matrix_product_loop, index_j_tensor_matrix_product_loop, index_k_tensor_matrix_product_loop)];
          data_b_in_tensor_matrix_product <= tensor_operation_int[tensor_index(index_i_tensor_matrix_product_loop, index_j_tensor_matrix_product_loop, index_k_tensor_matrix_product_loop)];

          // Control Internal
          if (index_i_tensor_matrix_product_loop == ZERO_CONTROL && index_j_tensor_matrix_product_loop == ZERO_CONTROL && index_k_tensor_matrix_product_loop == ZERO_CONTROL) begin
            start_tensor_matrix_product <= 1'b1;
          end

          data_a_in_i_enable_tensor_matrix_product <= 1'b1;
          data_a_in_j_enable_tensor_matrix_product <= 1'b1;
          data_a_in_k_enable_tensor_matrix_product <= 1'b1;
          data_b_in_i_enable_tensor_matrix_product <= 1'b1;
          data_b_in_j_enable_tensor_matrix_product <= 1'b1;

          // FSM Control
          controller_tensor_matrix_product_fsm_int <= CLEAN_K_TENSOR_MATRIX_PRODUCT_STATE;

        end
        INPUT_J_TENSOR_MATRIX_PRODUCT_STATE: begin  // STEP 5

          // Data Inputs
          data_a_in_tensor_matrix_product          <= tensor_operation_int[tensor_index(index_i_tensor_matrix_product_loop, index_j_tensor_matrix_product_loop, index_k_tensor_matrix_product_loop)];
          data_b_in_tensor_matrix_product          <= tensor_operation_int[tensor_index(index_i_tensor_matrix_product_loop, index_j_tensor_matrix_product_loop, index_k_tensor_matrix_product_loop)];

          data_a_in_j_enable_tensor_matrix_product <= 1'b1;
          data_a_in_k_enable_tensor_matrix_product <= 1'b1;
          data_b_in_j_enable_tensor_matrix_product <= 1'b1;

          // FSM Control
          if (index_k_tensor_matrix_product_loop == SIZE_W_IN - ONE_CONTROL) begin
            controller_tensor_matrix_product_fsm_int <= CLEAN_J_TENSOR_MATRIX_PRODUCT_STATE;
          end else begin
            controller_tensor_matrix_product_fsm_int <= CLEAN_K_TENSOR_MATRIX_PRODUCT_STATE;
          end

        end
        INPUT_K_TENSOR_MATRIX_PRODUCT_STATE: begin  // STEP 6

          // Data Inputs
          data_a_in_tensor_matrix_product          <= tensor_operation_int[tensor_index(index_i_tensor_matrix_product_loop, index_j_tensor_matrix_product_loop, index_k_tensor_matrix_product_loop)];
          data_b_in_tensor_matrix_product          <= tensor_operation_int[tensor_index(index_i_tensor_matrix_product_loop, index_j_tensor_matrix_product_loop, index_k_tensor_matrix_product_loop)];

          // Control Internal
          data_a_in_k_enable_tensor_matrix_product <= 1'b1;

          // FSM Control
          if ((index_j_tensor_matrix_product_loop == SIZE_W_IN - ONE_CONTROL) && (index_k_tensor_matrix_product_loop == SIZE_W_IN - ONE_CONTROL)) begin
            controller_tensor_matrix_product_fsm_int <= CLEAN_I_TENSOR_MATRIX_PRODUCT_STATE;
          end else if (index_k_tensor_matrix_product_loop == SIZE_W_IN - ONE_CONTROL) begin
            controller_tensor_matrix_product_fsm_int <= CLEAN_J_TENSOR_MATRIX_PRODUCT_STATE;
          end else begin
            controller_tensor_matrix_product_fsm_int <= CLEAN_K_TENSOR_MATRIX_PRODUCT_STATE;
          end

        end
        CLEAN_I_TENSOR_MATRIX_PRODUCT_STATE: begin  // STEP 7

          if (data_i_enable_tensor_matrix_product == 1'b1 && data_j_enable_tensor_matrix_product == 1'b1 && data_k_enable_tensor_matrix_product == 1'b1) begin
            if ((index_j_tensor_matrix_product_loop == SIZE_L_IN - ONE_CONTROL) && (index_k_tensor_matrix_product_loop == SIZE_W_IN - ONE_CONTROL)) begin
              // Data Internal
              tensor_operation_int[tensor_index(index_i_tensor_matrix_product_loop, index_j_tensor_matrix_product_loop, index_k_tensor_matrix_product_loop)] <= data_out_tensor_matrix_product;

              // Control Internal
              data_tensor_matrix_product_enable_int                                                                                                          <= 1'b1;

              index_i_tensor_matrix_product_loop                                                                                                             <= ZERO_CONTROL;
              index_j_tensor_matrix_product_loop                                                                                                             <= ZERO_CONTROL;
              index_k_tensor_matrix_product_loop                                                                                                             <= ZERO_CONTROL;

              // FSM Control
              controller_tensor_matrix_product_fsm_int                                                                                                       <= STARTER_TENSOR_MATRIX_PRODUCT_STATE;
            end else if ((index_j_tensor_matrix_product_loop < SIZE_L_IN - ONE_CONTROL) && (index_k_tensor_matrix_product_loop == SIZE_W_IN - ONE_CONTROL)) begin
              // Data Internal
              tensor_operation_int[tensor_index(index_i_tensor_matrix_product_loop, index_j_tensor_matrix_product_loop, index_k_tensor_matrix_product_loop)] <= data_out_tensor_matrix_product;

              // Control Internal
              index_i_tensor_matrix_product_loop                                                                                                             <= index_i_tensor_matrix_product_loop + ONE_CONTROL;
              index_j_tensor_matrix_product_loop                                                                                                             <= ZERO_CONTROL;
              index_k_tensor_matrix_product_loop                                                                                                             <= ZERO_CONTROL;

              // FSM Control
              controller_tensor_matrix_product_fsm_int                                                                                                       <= INPUT_J_TENSOR_MATRIX_PRODUCT_STATE;
            end
          end else begin
            // Control Internal
            start_tensor_matrix_product              <= 1'b0;

            data_a_in_i_enable_tensor_matrix_product <= 1'b0;
            data_a_in_j_enable_tensor_matrix_product <= 1'b0;
            data_a_in_k_enable_tensor_matrix_product <= 1'b0;
            data_b_in_i_enable_tensor_matrix_product <= 1'b0;
            data_b_in_j_enable_tensor_matrix_product <= 1'b0;
          end

        end
        CLEAN_J_TENSOR_MATRIX_PRODUCT_STATE: begin  // STEP 7

          if (data_j_enable_tensor_matrix_product == 1'b1 && data_k_enable_tensor_matrix_product == 1'b1) begin
            if ((index_j_tensor_matrix_product_loop < SIZE_L_IN - ONE_CONTROL) && (index_k_tensor_matrix_product_loop == SIZE_W_IN - ONE_CONTROL)) begin
              // Data Internal
              tensor_operation_int[tensor_index(index_i_tensor_matrix_product_loop, index_j_tensor_matrix_product_loop, index_k_tensor_matrix_product_loop)] <= data_out_tensor_matrix_product;

              // Control Internal
              index_j_tensor_matrix_product_loop                                                                                                             <= index_j_tensor_matrix_product_loop + ONE_CONTROL;
              index_k_tensor_matrix_product_loop                                                                                                             <= ZERO_CONTROL;

              // FSM Control
              controller_tensor_matrix_product_fsm_int                                                                                                       <= INPUT_J_TENSOR_MATRIX_PRODUCT_STATE;
            end
          end else begin
            // Control Internal
            start_tensor_matrix_product              <= 1'b0;

            data_a_in_i_enable_tensor_matrix_product <= 1'b0;
            data_a_in_j_enable_tensor_matrix_product <= 1'b0;
            data_a_in_k_enable_tensor_matrix_product <= 1'b0;
            data_b_in_i_enable_tensor_matrix_product <= 1'b0;
            data_b_in_j_enable_tensor_matrix_product <= 1'b0;
          end

        end
        CLEAN_K_TENSOR_MATRIX_PRODUCT_STATE: begin  // STEP 8

          if (data_k_enable_tensor_matrix_product == 1'b1) begin
            if (index_k_tensor_matrix_product_loop < SIZE_W_IN - ONE_CONTROL) begin
              // Data Internal
              tensor_operation_int[tensor_index(index_i_tensor_matrix_product_loop, index_j_tensor_matrix_product_loop, index_k_tensor_matrix_product_loop)] <= data_out_tensor_matrix_product;

              // Control Internal
              index_k_tensor_matrix_product_loop                                                                                                             <= index_k_tensor_matrix_product_loop + ONE_CONTROL;

              // FSM Control
              controller_tensor_matrix_product_fsm_int                                                                                                       <= INPUT_J_TENSOR_MATRIX_PRODUCT_STATE;
            end
          end else begin
            // Control Internal
            start_tensor_matrix_product              <= 1'b0;

            data_a_in_i_enable_tensor_matrix_product <= 1'b0;
            data_a_in_j_enable_tensor_matrix_product <= 1'b0;
            data_a_in_k_enable_tensor_matrix_product <= 1'b0;
            data_b_in_i_enable_tensor_matrix_product <= 1'b0;
            data_b_in_j_enable_tensor_matrix_product <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_tensor_matrix_product_fsm_int <= STARTER_TENSOR_MATRIX_PRODUCT_STATE;
        end
      endcase
    end
  end

  // WRITE_HEADS_STATE

  // M(t;j;k) = M(t;j;k)·(1 - w(t;i;j)·e(t;k))

  // M(t;j;k) = M(t;j;k) + w(t;i;j)·a(t;k)

  // READ_HEADS_STATE

  // r(t;i;k) = summation(w(t;i;j)·M(t;j;k))[j in 1 to N]

  // MEMORY_STATE

  // wc(t;i;j) = C(M(t;j;k),k(t;i;k),beta(t;i))
  // wg(t;i;j) = g(t;i)·wc(t;i;j) + (1 - g(t;i))·w(t-1;i;j)
  // w(t;i;j) = wg(t;i;j)*s(t;i;k)
  // w(t;i;j) = exponentiation(w(t;i;j),gamma(t;i)) / summation(exponentiation(w(t;i;j),gamma(t;i)))[j in 0 to N-1]

  // CONTROLLER_BODY_STATE

  // FNN Convolutional mode: h(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))
  // FNN Standard mode:      h(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))

  // OUTPUT_VECTOR_STATE

  // y(t;y) = P(i;y;k)·r(t;i;k) + Q(y;l)·h(t;l)
  always @(posedge CLK or negedge RST) begin : y_out_fsm
    if (RST == 1'b0) begin
      controller_y_out_fsm_int <= STARTER_Y_OUT_STATE;

      // Data Outputs
      Y_OUT              <= ZERO_DATA;

      // Control Outputs
      READY              <= 1'b0;

      Y_OUT_ENABLE       <= 1'b0;

      // Control Internal
      index_y_y_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_y_out_fsm_int)
        STARTER_Y_OUT_STATE: begin  // STEP 0
          READY <= 1'b0;
          Y_OUT_ENABLE <= 1'b0;
          if (data_w_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1 && data_u_in_enable_int == 1'b1 && data_d_in_enable_int == 1'b1 && data_b_in_enable_int == 1'b1 && data_x_in_enable_int == 1'b1 && data_p_in_enable_int == 1'b1 && data_q_in_enable_int == 1'b1) begin
            // Data Internal

            // Control Internal
            index_y_y_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= CLEAN_Y_OUT_Y_STATE;
          end

        end
        CLEAN_Y_OUT_Y_STATE: begin  // STEP 1
          // Control Outputs
          Y_OUT_ENABLE             <= 1'b0;

          // FSM Control
          controller_y_out_fsm_int <= OUTPUT_Y_OUT_Y_STATE;

        end
        OUTPUT_Y_OUT_Y_STATE: begin  // STEP 2

          if (index_y_y_out_loop == SIZE_Y_IN - ONE_CONTROL) begin
            // Data Outputs
            Y_OUT                    <= vector_y_out_int[index_y_y_out_loop];

            // Control Outputs
            READY                    <= 1'b1;

            Y_OUT_ENABLE             <= 1'b1;

            // Control Internal
            index_y_y_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STARTER_Y_OUT_STATE;
          end else if (index_y_y_out_loop < SIZE_Y_IN - ONE_CONTROL) begin
            // Data Outputs
            Y_OUT                    <= vector_y_out_int[index_y_y_out_loop];

            // Control Outputs
            Y_OUT_ENABLE             <= 1'b1;

            // Control Internal
            index_y_y_out_loop       <= index_y_y_out_loop + ONE_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= CLEAN_Y_OUT_Y_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_y_out_fsm_int <= STARTER_Y_OUT_STATE;
        end
      endcase
    end
  end

  //////////////////////////////////////////////////////////////////////////////
  // CONTROLLER
  //////////////////////////////////////////////////////////////////////////////

  // CONTROLLER
  accelerator_controller #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) controller (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_controller),
    .READY(ready_controller),

    .W_IN_L_ENABLE(w_in_l_enable_controller),
    .W_IN_X_ENABLE(w_in_x_enable_controller),

    .W_OUT_L_ENABLE(w_out_l_enable_controller),
    .W_OUT_X_ENABLE(w_out_x_enable_controller),

    .K_IN_I_ENABLE(k_in_i_enable_controller),
    .K_IN_L_ENABLE(k_in_l_enable_controller),
    .K_IN_K_ENABLE(k_in_k_enable_controller),

    .K_OUT_I_ENABLE(k_out_i_enable_controller),
    .K_OUT_L_ENABLE(k_out_l_enable_controller),
    .K_OUT_K_ENABLE(k_out_k_enable_controller),

    .D_IN_I_ENABLE(d_in_i_enable_controller),
    .D_IN_L_ENABLE(d_in_l_enable_controller),
    .D_IN_M_ENABLE(d_in_m_enable_controller),

    .D_OUT_I_ENABLE(d_out_i_enable_controller),
    .D_OUT_L_ENABLE(d_out_l_enable_controller),
    .D_OUT_M_ENABLE(d_out_m_enable_controller),

    .U_IN_L_ENABLE(u_in_l_enable_controller),
    .U_IN_P_ENABLE(u_in_p_enable_controller),

    .U_OUT_L_ENABLE(u_out_l_enable_controller),
    .U_OUT_P_ENABLE(u_out_p_enable_controller),

    .V_IN_L_ENABLE(v_in_l_enable_controller),
    .V_IN_S_ENABLE(v_in_s_enable_controller),

    .V_OUT_L_ENABLE(v_out_l_enable_controller),
    .V_OUT_S_ENABLE(v_out_s_enable_controller),

    .B_IN_ENABLE(b_in_enable_controller),

    .B_OUT_ENABLE(b_out_enable_controller),

    .X_IN_ENABLE(x_in_enable_controller),

    .X_OUT_ENABLE(x_out_enable_controller),

    .R_IN_I_ENABLE(r_in_i_enable_controller),
    .R_IN_K_ENABLE(r_in_k_enable_controller),

    .R_OUT_I_ENABLE(r_out_i_enable_controller),
    .R_OUT_K_ENABLE(r_out_k_enable_controller),

    .RHO_IN_I_ENABLE(rho_in_i_enable_controller),
    .RHO_IN_M_ENABLE(rho_in_m_enable_controller),

    .RHO_OUT_I_ENABLE(rho_out_i_enable_controller),
    .RHO_OUT_M_ENABLE(rho_out_m_enable_controller),

    .XI_IN_ENABLE(xi_in_enable_controller),

    .XI_OUT_ENABLE(xi_out_enable_controller),

    .H_IN_ENABLE(h_in_enable_controller),

    .H_OUT_ENABLE(h_out_enable_controller),

    // DATA
    .SIZE_X_IN(size_x_in_controller),
    .SIZE_W_IN(size_w_in_controller),
    .SIZE_L_IN(size_l_in_controller),
    .SIZE_R_IN(size_r_in_controller),
    .SIZE_S_IN(size_s_in_controller),
    .SIZE_M_IN(size_m_in_controller),

    .W_IN(w_in_controller),
    .D_IN(d_in_controller),
    .K_IN(k_in_controller),
    .U_IN(u_in_controller),
    .V_IN(v_in_controller),
    .B_IN(b_in_controller),

    .X_IN  (x_in_controller),
    .R_IN  (r_in_controller),
    .RHO_IN(rho_in_controller),
    .XI_IN (xi_in_controller),
    .H_IN  (h_in_controller),

    .H_OUT(h_out_controller)
  );

  // OUTPUT VECTOR
  accelerator_output_vector #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) output_vector (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_output_vector),
    .READY(ready_output_vector),

    .P_IN_I_ENABLE(p_in_i_enable_output_vector),
    .P_IN_Y_ENABLE(p_in_y_enable_output_vector),
    .P_IN_K_ENABLE(p_in_k_enable_output_vector),

    .P_OUT_I_ENABLE(p_out_i_enable_output_vector),
    .P_OUT_Y_ENABLE(p_out_y_enable_output_vector),
    .P_OUT_K_ENABLE(p_out_k_enable_output_vector),

    .R_IN_I_ENABLE(r_in_i_enable_output_vector),
    .R_IN_K_ENABLE(r_in_k_enable_output_vector),

    .R_OUT_I_ENABLE(r_out_i_enable_output_vector),
    .R_OUT_K_ENABLE(r_out_k_enable_output_vector),

    .Q_IN_Y_ENABLE(q_in_y_enable_output_vector),
    .Q_IN_L_ENABLE(q_in_l_enable_output_vector),

    .Q_OUT_Y_ENABLE(q_out_y_enable_output_vector),
    .Q_OUT_L_ENABLE(q_out_l_enable_output_vector),

    .H_IN_ENABLE(h_in_enable_output_vector),

    .H_OUT_ENABLE(h_out_enable_output_vector),

    .Y_OUT_ENABLE(y_in_enable_output_vector),

    // DATA
    .SIZE_Y_IN(size_y_in_output_vector),
    .SIZE_L_IN(size_l_in_output_vector),
    .SIZE_W_IN(size_w_in_output_vector),
    .SIZE_R_IN(size_r_in_output_vector),

    .P_IN(p_in_output_vector),
    .R_IN(r_in_output_vector),

    .Q_IN(q_in_output_vector),
    .H_IN(h_in_output_vector),

    .Y_OUT(y_out_output_vector)
  );

  // INTERFACE VECTOR
  accelerator_interface_vector #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) interface_vector (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_interface_vector),
    .READY(ready_interface_vector),

    // Weight
    .U_IN_S_ENABLE(u_in_s_enable_interface_vector),
    .U_IN_L_ENABLE(u_in_l_enable_interface_vector),

    .U_OUT_S_ENABLE(u_out_s_enable_interface_vector),
    .U_OUT_L_ENABLE(u_out_l_enable_interface_vector),

    // Hidden State
    .H_IN_ENABLE(h_in_enable_interface_vector),

    .H_OUT_ENABLE(h_out_enable_interface_vector),

    // Interface
    .XI_OUT_ENABLE(xi_out_enable_interface_vector),

    // DATA
    .SIZE_S_IN(size_s_in_interface_vector),
    .SIZE_L_IN(size_l_in_interface_vector),

    .U_IN(u_in_interface_vector),

    .H_IN(h_in_interface_vector),

    .XI_OUT(xi_out_interface_vector)
  );

  // MATRIX VECTOR PRODUCT
  accelerator_matrix_vector_product #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_vector_product (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_matrix_vector_product),
    .READY(ready_matrix_vector_product),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_matrix_vector_product),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_matrix_vector_product),
    .DATA_B_IN_ENABLE  (data_b_in_enable_matrix_vector_product),

    .DATA_I_ENABLE(data_i_enable_matrix_vector_product),
    .DATA_J_ENABLE(data_j_enable_matrix_vector_product),

    .DATA_OUT_ENABLE(data_out_enable_matrix_vector_product),

    // DATA
    .SIZE_A_I_IN(size_a_i_in_matrix_vector_product),
    .SIZE_A_J_IN(size_a_j_in_matrix_vector_product),
    .SIZE_B_IN  (size_b_in_matrix_vector_product),
    .DATA_A_IN  (data_a_in_matrix_vector_product),
    .DATA_B_IN  (data_b_in_matrix_vector_product),
    .DATA_OUT   (data_out_matrix_vector_product)
  );

  // INTERFACE MATRIX
  accelerator_interface_matrix #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) interface_matrix (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_interface_matrix),
    .READY(ready_interface_matrix),

    // Weight
    .U_IN_I_ENABLE(u_in_i_enable_interface_matrix),
    .U_IN_M_ENABLE(u_in_m_enable_interface_matrix),
    .U_IN_L_ENABLE(u_in_l_enable_interface_matrix),

    .U_OUT_I_ENABLE(u_out_i_enable_interface_matrix),
    .U_OUT_M_ENABLE(u_out_m_enable_interface_matrix),
    .U_OUT_L_ENABLE(u_out_l_enable_interface_matrix),

    // Hidden State
    .H_IN_I_ENABLE(h_in_i_enable_interface_matrix),
    .H_IN_L_ENABLE(h_in_l_enable_interface_matrix),

    .H_OUT_I_ENABLE(h_out_i_enable_interface_matrix),
    .H_OUT_L_ENABLE(h_out_l_enable_interface_matrix),

    // Interface
    .RHO_OUT_I_ENABLE(rho_out_i_enable_interface_matrix),
    .RHO_OUT_M_ENABLE(rho_out_m_enable_interface_matrix),

    // DATA
    .SIZE_M_IN(size_m_in_interface_matrix),
    .SIZE_R_IN(size_r_in_interface_matrix),
    .SIZE_L_IN(size_l_in_interface_matrix),

    .U_IN(u_in_interface_matrix),

    .H_IN(h_in_interface_matrix),

    .RHO_OUT(rho_out_interface_matrix)
  );

  // TENSOR MATRIX PRODUCT
  accelerator_tensor_matrix_product #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) tensor_matrix_product (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_tensor_matrix_product),
    .READY(ready_tensor_matrix_product),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_tensor_matrix_product),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_tensor_matrix_product),
    .DATA_A_IN_K_ENABLE(data_a_in_k_enable_tensor_matrix_product),
    .DATA_B_IN_I_ENABLE(data_b_in_i_enable_tensor_matrix_product),
    .DATA_B_IN_J_ENABLE(data_b_in_j_enable_tensor_matrix_product),

    .DATA_I_ENABLE(data_i_enable_tensor_matrix_product),
    .DATA_J_ENABLE(data_j_enable_tensor_matrix_product),
    .DATA_K_ENABLE(data_k_enable_tensor_matrix_product),

    .DATA_OUT_I_ENABLE(data_out_i_enable_tensor_matrix_product),
    .DATA_OUT_J_ENABLE(data_out_j_enable_tensor_matrix_product),

    // DATA
    .SIZE_A_I_IN(size_a_i_in_tensor_matrix_product),
    .SIZE_A_J_IN(size_a_j_in_tensor_matrix_product),
    .SIZE_A_K_IN(size_a_k_in_tensor_matrix_product),
    .SIZE_B_I_IN(size_b_i_in_tensor_matrix_product),
    .SIZE_B_J_IN(size_b_j_in_tensor_matrix_product),
    .DATA_A_IN  (data_a_in_tensor_matrix_product),
    .DATA_B_IN  (data_b_in_tensor_matrix_product),
    .DATA_OUT   (data_out_tensor_matrix_product)
  );

  //////////////////////////////////////////////////////////////////////////////
  // READ HEADS
  //////////////////////////////////////////////////////////////////////////////

  // READING
  accelerator_reading #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) reading (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_reading),
    .READY(ready_reading),

    .M_IN_J_ENABLE(m_in_j_enable_reading),
    .M_IN_K_ENABLE(m_in_k_enable_reading),

    .W_IN_I_ENABLE(w_in_i_enable_reading),
    .W_IN_J_ENABLE(w_in_j_enable_reading),

    .M_OUT_J_ENABLE(m_out_j_enable_reading),
    .M_OUT_K_ENABLE(m_out_k_enable_reading),

    .W_OUT_I_ENABLE(w_out_i_enable_reading),
    .W_OUT_J_ENABLE(w_out_j_enable_reading),

    .R_OUT_I_ENABLE(r_out_i_enable_reading),
    .R_OUT_K_ENABLE(r_out_k_enable_reading),

    // DATA
    .SIZE_R_IN(size_r_in_reading),
    .SIZE_N_IN(size_n_in_reading),
    .SIZE_W_IN(size_w_in_reading),

    .W_IN (w_in_reading),
    .M_IN (m_in_reading),
    .R_OUT(r_out_reading)
  );

  //////////////////////////////////////////////////////////////////////////////
  // WRITE HEADS
  //////////////////////////////////////////////////////////////////////////////

  // WRITING
  accelerator_writing #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) writing (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_writing),
    .READY(ready_writing),

    .M_IN_J_ENABLE(m_in_j_enable_writing),
    .M_IN_K_ENABLE(m_in_k_enable_writing),

    .W_IN_I_ENABLE(w_in_i_enable_writing),
    .W_IN_J_ENABLE(w_in_j_enable_writing),

    .A_IN_ENABLE(a_in_enable_writing),

    .W_OUT_I_ENABLE(w_out_i_enable_writing),
    .W_OUT_J_ENABLE(w_out_j_enable_writing),

    .A_OUT_ENABLE(a_out_enable_writing),

    .M_OUT_J_ENABLE(m_out_j_enable_writing),
    .M_OUT_K_ENABLE(m_out_k_enable_writing),

    // DATA
    .SIZE_R_IN(size_r_in_writing),
    .SIZE_N_IN(size_n_in_writing),
    .SIZE_W_IN(size_w_in_writing),

    .M_IN (m_in_writing),
    .A_IN (a_in_writing),
    .W_IN (w_in_writing),
    .M_OUT(m_out_writing)
  );

  // ERASING
  accelerator_erasing #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) erasing (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_erasing),
    .READY(ready_erasing),

    .M_IN_J_ENABLE(m_in_j_enable_erasing),
    .M_IN_K_ENABLE(m_in_k_enable_erasing),

    .W_IN_I_ENABLE(w_in_i_enable_erasing),
    .W_IN_J_ENABLE(w_in_j_enable_erasing),

    .E_IN_ENABLE(e_in_enable_erasing),

    .W_OUT_I_ENABLE(w_out_i_enable_erasing),
    .W_OUT_J_ENABLE(w_out_j_enable_erasing),

    .E_OUT_ENABLE(e_out_enable_erasing),

    .M_OUT_J_ENABLE(m_out_j_enable_erasing),
    .M_OUT_K_ENABLE(m_out_k_enable_erasing),

    // DATA
    .SIZE_R_IN(size_r_in_erasing),
    .SIZE_N_IN(size_n_in_erasing),
    .SIZE_W_IN(size_w_in_erasing),

    .M_IN (m_in_erasing),
    .E_IN (e_in_erasing),
    .W_IN (w_in_erasing),
    .M_OUT(m_out_erasing)
  );

  //////////////////////////////////////////////////////////////////////////////
  // MEMORY
  //////////////////////////////////////////////////////////////////////////////

  // ADDRESSING
  accelerator_addressing #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) addressing (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_addressing),
    .READY(ready_addressing),

    .K_IN_I_ENABLE(k_in_i_enable_addressing),
    .K_IN_K_ENABLE(k_in_k_enable_addressing),

    .BETA_IN_ENABLE(beta_in_enable_addressing),

    .G_IN_ENABLE(g_in_enable_addressing),

    .S_IN_I_ENABLE(s_in_i_enable_addressing),
    .S_IN_J_ENABLE(s_in_j_enable_addressing),

    .GAMMA_IN_ENABLE(gamma_in_enable_addressing),

    .K_OUT_I_ENABLE(k_out_i_enable_addressing),
    .K_OUT_K_ENABLE(k_out_k_enable_addressing),

    .BETA_OUT_ENABLE(beta_out_enable_addressing),

    .G_OUT_ENABLE(g_out_enable_addressing),

    .S_OUT_I_ENABLE(s_out_i_enable_addressing),
    .S_OUT_J_ENABLE(s_out_j_enable_addressing),

    .GAMMA_OUT_ENABLE(gamma_out_enable_addressing),

    .M_IN_J_ENABLE(m_in_j_enable_addressing),
    .M_IN_K_ENABLE(m_in_k_enable_addressing),

    .M_OUT_J_ENABLE(m_out_j_enable_addressing),
    .M_OUT_K_ENABLE(m_out_k_enable_addressing),

    .W_IN_I_ENABLE(w_in_i_enable_addressing),
    .W_IN_J_ENABLE(w_in_j_enable_addressing),

    .W_OUT_I_ENABLE(w_out_i_enable_addressing),
    .W_OUT_J_ENABLE(w_out_j_enable_addressing),

    // DATA
    .SIZE_R_IN(size_r_in_addressing),
    .SIZE_N_IN(size_n_in_addressing),
    .SIZE_W_IN(size_w_in_addressing),

    .K_IN    (k_in_addressing),
    .BETA_IN (beta_in_addressing),
    .G_IN    (g_in_addressing),
    .S_IN    (s_in_addressing),
    .GAMMA_IN(gamma_in_addressing),

    .M_IN(m_in_addressing),

    .W_IN (w_in_addressing),
    .W_OUT(w_out_addressing)
  );

endmodule
