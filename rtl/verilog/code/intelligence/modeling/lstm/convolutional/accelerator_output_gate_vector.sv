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

// Control the output gate vector operation through the START and READY handshake.
module accelerator_output_gate_vector #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the output gate vector.
  input      start,
  output reg ready,

  // Transfer strobes for the W input.
  input w_in_l_enable,
  input w_in_x_enable,

  // Transfer strobes for the W output.
  output reg w_out_l_enable,
  output reg w_out_x_enable,

  // Transfer strobes for the K input.
  input k_in_i_enable,
  input k_in_l_enable,
  input k_in_k_enable,

  // Transfer strobes for the K output.
  output reg k_out_i_enable,
  output reg k_out_l_enable,
  output reg k_out_k_enable,

  // Transfer strobes for the D input.
  input d_in_i_enable,
  input d_in_l_enable,
  input d_in_m_enable,

  // Transfer strobes for the D output.
  output reg d_out_i_enable,
  output reg d_out_l_enable,
  output reg d_out_m_enable,

  // Transfer strobes for the U input.
  input u_in_l_enable,
  input u_in_p_enable,

  // Transfer strobes for the U output.
  output reg u_out_l_enable,
  output reg u_out_p_enable,

  // Transfer strobes for the V input.
  input v_in_l_enable,
  input v_in_s_enable,

  // Transfer strobes for the V output.
  output reg v_out_l_enable,
  output reg v_out_s_enable,

  // Transfer strobes for the B input.
  input b_in_enable,

  // Transfer strobes for the B output.
  output reg b_out_enable,

  // Transfer strobes for the X input.
  input x_in_enable,

  // Transfer strobes for the X output.
  output reg x_out_enable,

  // Transfer strobes for the R input.
  input r_in_i_enable,
  input r_in_k_enable,

  // Transfer strobes for the R output.
  output reg r_out_i_enable,
  output reg r_out_k_enable,

  // Transfer strobes for the RHO input.
  input rho_in_i_enable,
  input rho_in_m_enable,

  // Transfer strobes for the RHO output.
  output reg rho_out_i_enable,
  output reg rho_out_m_enable,

  // Transfer strobes for the XI input.
  input xi_in_enable,

  // Transfer strobes for the XI output.
  output reg xi_out_enable,

  // Transfer strobes for the H input.
  input h_in_enable,

  // Transfer strobes for the H output.
  output reg h_out_enable,

  // Transfer strobes for the O output.
  output reg o_out_enable,

  // DATA
  // Dimension limits for the output gate vector.
  input [CONTROL_SIZE-1:0] size_x_in,
  input [CONTROL_SIZE-1:0] size_w_in,
  input [CONTROL_SIZE-1:0] size_l_in,
  input [CONTROL_SIZE-1:0] size_r_in,
  input [CONTROL_SIZE-1:0] size_s_in,
  input [CONTROL_SIZE-1:0] size_m_in,

  // Input data for the W channel.
  input [DATA_SIZE-1:0] w_in,
  input [DATA_SIZE-1:0] d_in,
  input [DATA_SIZE-1:0] k_in,
  input [DATA_SIZE-1:0] u_in,
  input [DATA_SIZE-1:0] v_in,
  input [DATA_SIZE-1:0] b_in,

  // Input data for the X channel.
  input [DATA_SIZE-1:0] x_in,
  input [DATA_SIZE-1:0] r_in,
  input [DATA_SIZE-1:0] rho_in,
  input [DATA_SIZE-1:0] xi_in,
  input [DATA_SIZE-1:0] h_in,

  // Output data for the O channel.
  output reg [DATA_SIZE-1:0] o_out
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
  // O_OUT [L]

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
  // Legal phases of the controller w in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_W_IN,
    STATE_INPUT_W_IN_L,
    STATE_INPUT_W_IN_X,
    STATE_CLEAN_W_IN_L,
    STATE_CLEAN_W_IN_X
  } controller_w_in_fsm_t;

  // Legal phases of the controller k in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_K_IN,
    STATE_INPUT_K_IN_I,
    STATE_INPUT_K_IN_L,
    STATE_INPUT_K_IN_K,
    STATE_CLEAN_K_IN_I,
    STATE_CLEAN_K_IN_L,
    STATE_CLEAN_K_IN_K
  } controller_k_in_fsm_t;

  // Legal phases of the controller u in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_U_IN,
    STATE_INPUT_U_IN_L,
    STATE_INPUT_U_IN_P,
    STATE_CLEAN_U_IN_L,
    STATE_CLEAN_U_IN_P
  } controller_u_in_fsm_t;

  // Legal phases of the controller v in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_V_IN,
    STATE_INPUT_V_IN_L,
    STATE_INPUT_V_IN_S,
    STATE_CLEAN_V_IN_L,
    STATE_CLEAN_V_IN_S
  } controller_v_in_fsm_t;

  // Legal phases of the controller d in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_D_IN,
    STATE_INPUT_D_IN_I,
    STATE_INPUT_D_IN_L,
    STATE_INPUT_D_IN_M,
    STATE_CLEAN_D_IN_I,
    STATE_CLEAN_D_IN_L,
    STATE_CLEAN_D_IN_M
  } controller_d_in_fsm_t;

  // Legal phases of the controller b in sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_B_IN,
    STATE_INPUT_B_IN_L,
    STATE_CLEAN_B_IN_L
  } controller_b_in_fsm_t;

  // Legal phases of the controller x in sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_X_IN,
    STATE_INPUT_X_IN_X,
    STATE_CLEAN_X_IN_X
  } controller_x_in_fsm_t;

  // Legal phases of the controller r in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_R_IN,
    STATE_INPUT_R_IN_I,
    STATE_INPUT_R_IN_K,
    STATE_CLEAN_R_IN_I,
    STATE_CLEAN_R_IN_K
  } controller_r_in_fsm_t;

  // Legal phases of the controller rho in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_RHO_IN,
    STATE_INPUT_RHO_IN_I,
    STATE_INPUT_RHO_IN_M,
    STATE_CLEAN_RHO_IN_I,
    STATE_CLEAN_RHO_IN_M
  } controller_rho_in_fsm_t;

  // Legal phases of the controller xi in sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_XI_IN,
    STATE_INPUT_XI_IN_S,
    STATE_CLEAN_XI_IN_S
  } controller_xi_in_fsm_t;

  // Legal phases of the controller h in sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_H_IN,
    STATE_CLEAN_H_IN_L,
    STATE_INPUT_H_IN_L
  } controller_h_in_fsm_t;

  // Ops

  // K(i;l;k)*r(t;i;k)
  // Legal phases of the first tm conv sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION,
    STATE_ENABLER_FIRST_TENSOR_MATRIX_CONVOLUTION,
    STATE_OPERATION_FIRST_TENSOR_MATRIX_CONVOLUTION
  } first_tm_conv_fsm_t;

  // Legal phases of the controller first vector summation sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_FIRST_VECTOR_SUMMATION,
    STATE_ENABLER_FIRST_VECTOR_SUMMATION,
    STATE_OPERATION_FIRST_VECTOR_SUMMATION
  } controller_first_vector_summation_fsm_t;

  // W(l;x)*x(t;x)
  // Legal phases of the first mv conv sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION,
    STATE_ENABLER_FIRST_MATRIX_VECTOR_CONVOLUTION,
    STATE_OPERATION_FIRST_MATRIX_VECTOR_CONVOLUTION
  } first_mv_conv_fsm_t;

  // Legal phases of the controller first vector float adder sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_FIRST_VECTOR_FLOAT_ADDER,
    STATE_ENABLER_FIRST_VECTOR_FLOAT_ADDER,
    STATE_OPERATION_FIRST_VECTOR_FLOAT_ADDER
  } controller_first_vector_float_adder_fsm_t;

  // V(l;s)*xi(t;s)
  // Legal phases of the second mv conv sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION,
    STATE_ENABLER_SECOND_MATRIX_VECTOR_CONVOLUTION,
    STATE_OPERATION_SECOND_MATRIX_VECTOR_CONVOLUTION
  } second_mv_conv_fsm_t;

  // Legal phases of the controller second vector float adder sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_SECOND_VECTOR_FLOAT_ADDER,
    STATE_ENABLER_SECOND_VECTOR_FLOAT_ADDER,
    STATE_OPERATION_SECOND_VECTOR_FLOAT_ADDER
  } controller_second_vector_float_adder_fsm_t;

  // D(i;l;m)*rho(t;i;m)
  // Legal phases of the second tm conv sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION,
    STATE_ENABLER_SECOND_TENSOR_MATRIX_CONVOLUTION,
    STATE_OPERATION_SECOND_TENSOR_MATRIX_CONVOLUTION
  } second_tm_conv_fsm_t;

  // Legal phases of the controller second vector summation sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_SECOND_VECTOR_SUMMATION,
    STATE_ENABLER_SECOND_VECTOR_SUMMATION,
    STATE_OPERATION_SECOND_VECTOR_SUMMATION
  } controller_second_vector_summation_fsm_t;

  // b(l)
  // Legal phases of the controller third vector float adder sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_THIRD_VECTOR_FLOAT_ADDER,
    STATE_ENABLER_THIRD_VECTOR_FLOAT_ADDER,
    STATE_OPERATION_THIRD_VECTOR_FLOAT_ADDER
  } controller_third_vector_float_adder_fsm_t;

  // Legal phases of the controller fourth vector float adder sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_FOURTH_VECTOR_FLOAT_ADDER,
    STATE_ENABLER_FOURTH_VECTOR_FLOAT_ADDER,
    STATE_OPERATION_FOURTH_VECTOR_FLOAT_ADDER
  } controller_fourth_vector_float_adder_fsm_t;

  // U(l;l)*h(t-1;l)
  // Legal phases of the third mv conv sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION,
    STATE_ENABLER_THIRD_MATRIX_VECTOR_CONVOLUTION,
    STATE_OPERATION_THIRD_MATRIX_VECTOR_CONVOLUTION
  } third_mv_conv_fsm_t;

  // Legal phases of the controller fifth vector float adder sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_FIVETH_VECTOR_FLOAT_ADDER,
    STATE_ENABLER_FIVETH_VECTOR_FLOAT_ADDER,
    STATE_OPERATION_FIVETH_VECTOR_FLOAT_ADDER
  } controller_fiveth_vector_float_adder_fsm_t;

  // logistic(o(t;l))
  // Legal phases of the controller vector logistic sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_VECTOR_LOGISTIC,
    STATE_ENABLER_VECTOR_LOGISTIC,
    STATE_OPERATION_VECTOR_LOGISTIC
  } controller_vector_logistic_fsm_t;

  // Output
  // Legal phases of the controller h output sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_H_OUT,
    STATE_CLEAN_H_OUT_L,
    STATE_OUTPUT_H_OUT_L
  } controller_h_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  // Current phase of the controller w in.
  controller_w_in_fsm_t controller_w_in_fsm_int = STATE_STARTER_W_IN;
  controller_k_in_fsm_t controller_k_in_fsm_int = STATE_STARTER_K_IN;
  controller_u_in_fsm_t controller_u_in_fsm_int = STATE_STARTER_U_IN;
  controller_v_in_fsm_t controller_v_in_fsm_int = STATE_STARTER_V_IN;
  controller_d_in_fsm_t controller_d_in_fsm_int = STATE_STARTER_D_IN;
  controller_b_in_fsm_t controller_b_in_fsm_int = STATE_STARTER_B_IN;

  // Current phase of the controller x in.
  controller_x_in_fsm_t   controller_x_in_fsm_int = STATE_STARTER_X_IN;
  controller_r_in_fsm_t   controller_r_in_fsm_int = STATE_STARTER_R_IN;
  controller_xi_in_fsm_t  controller_xi_in_fsm_int = STATE_STARTER_XI_IN;
  controller_rho_in_fsm_t controller_rho_in_fsm_int = STATE_STARTER_RHO_IN;
  controller_h_in_fsm_t   controller_h_in_fsm_int = STATE_STARTER_H_IN;

  // Ops
  // Working values for first tm conv state.
  first_tm_conv_fsm_t                        first_tm_conv_state = STATE_STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION;
  second_tm_conv_fsm_t                       second_tm_conv_state = STATE_STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION;
  first_mv_conv_fsm_t                        first_mv_conv_state = STATE_STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION;
  second_mv_conv_fsm_t                       second_mv_conv_state = STATE_STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION;
  third_mv_conv_fsm_t                        third_mv_conv_state = STATE_STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION;
  controller_first_vector_summation_fsm_t    first_vector_sum_state = STATE_STARTER_FIRST_VECTOR_SUMMATION;
  controller_second_vector_summation_fsm_t   second_vector_sum_state = STATE_STARTER_SECOND_VECTOR_SUMMATION;
  controller_first_vector_float_adder_fsm_t  first_vector_adder_state = STATE_STARTER_FIRST_VECTOR_FLOAT_ADDER;
  controller_second_vector_float_adder_fsm_t second_vector_adder_state = STATE_STARTER_SECOND_VECTOR_FLOAT_ADDER;
  controller_third_vector_float_adder_fsm_t  third_vector_adder_state = STATE_STARTER_THIRD_VECTOR_FLOAT_ADDER;
  controller_fourth_vector_float_adder_fsm_t fourth_vector_adder_state = STATE_STARTER_FOURTH_VECTOR_FLOAT_ADDER;
  controller_fiveth_vector_float_adder_fsm_t fifth_vector_adder_state = STATE_STARTER_FIVETH_VECTOR_FLOAT_ADDER;
  controller_vector_logistic_fsm_t           controller_vector_logistic_fsm_int = STATE_STARTER_VECTOR_LOGISTIC;

  // Output
  // Current phase of the controller h output.
  controller_h_out_fsm_t controller_h_out_fsm_int = STATE_STARTER_H_OUT;

  // Buffer
  // Input
  // Buffer the matrix W input for the current operation.
  matrix_buffer_t matrix_w_in_int;
  tensor_buffer_t tensor_k_in_int;
  matrix_buffer_t matrix_u_in_int;
  matrix_buffer_t matrix_v_in_int;
  tensor_buffer_t tensor_d_in_int;
  vector_buffer_t vector_b_in_int;

  // Buffer the vector X input for the current operation.
  vector_buffer_t vector_x_in_int;
  matrix_buffer_t matrix_r_in_int;
  vector_buffer_t vector_xi_in_int;
  matrix_buffer_t matrix_rho_in_int;
  vector_buffer_t vector_h_in_int;

  // Ops
  // Intermediate data for the matrix calculation.
  matrix_buffer_t matrix_one_operation_int;
  matrix_buffer_t matrix_two_operation_int;

  // Intermediate data for the vector calculation.
  vector_buffer_t vector_one_operation_int;
  vector_buffer_t vector_two_operation_int;
  vector_buffer_t vector_three_operation_int;
  vector_buffer_t vector_four_operation_int;
  vector_buffer_t vector_five_operation_int;
  vector_buffer_t vector_six_operation_int;
  vector_buffer_t vector_seven_operation_int;
  vector_buffer_t vector_eight_operation_int;
  vector_buffer_t vector_nine_operation_int;
  vector_buffer_t vector_ten_operation_int;
  vector_buffer_t vector_eleven_operation_int;

  // Control Internal - Index
  // Input
  // Position counters for l w input loop.
  reg [CONTROL_SIZE-1:0] index_l_w_in_loop;
  reg [CONTROL_SIZE-1:0] index_x_w_in_loop;

  // Position counters for i k input loop.
  reg [CONTROL_SIZE-1:0] index_i_k_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_k_in_loop;
  reg [CONTROL_SIZE-1:0] index_k_k_in_loop;

  // Position counters for l u input loop.
  reg [CONTROL_SIZE-1:0] index_l_u_in_loop;
  reg [CONTROL_SIZE-1:0] index_p_u_in_loop;

  // Position counters for l v input loop.
  reg [CONTROL_SIZE-1:0] index_l_v_in_loop;
  reg [CONTROL_SIZE-1:0] index_s_v_in_loop;

  // Position counters for i d input loop.
  reg [CONTROL_SIZE-1:0] index_i_d_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_d_in_loop;
  reg [CONTROL_SIZE-1:0] index_m_d_in_loop;

  // Position counters for l b input loop.
  reg [CONTROL_SIZE-1:0] index_l_b_in_loop;

  // Position counters for x x input loop.
  reg [CONTROL_SIZE-1:0] index_x_x_in_loop;

  // Position counters for i r input loop.
  reg [CONTROL_SIZE-1:0] index_i_r_in_loop;
  reg [CONTROL_SIZE-1:0] index_k_r_in_loop;

  // Position counters for i rho input loop.
  reg [CONTROL_SIZE-1:0] index_i_rho_in_loop;
  reg [CONTROL_SIZE-1:0] index_m_rho_in_loop;

  // Position counters for s xi input loop.
  reg [CONTROL_SIZE-1:0] index_s_xi_in_loop;

  // Position counters for l h input loop.
  reg [CONTROL_SIZE-1:0] index_l_h_in_loop;

  // Ops
  // Position counters for i first tensor matrix convolution loop.
  reg [CONTROL_SIZE-1:0] index_i_first_tensor_matrix_convolution_loop;
  reg [CONTROL_SIZE-1:0] index_j_first_tensor_matrix_convolution_loop;
  reg [CONTROL_SIZE-1:0] index_k_first_tensor_matrix_convolution_loop;

  // Position counters for i output first tensor matrix convolution loop.
  reg [CONTROL_SIZE-1:0] index_i_out_first_tensor_matrix_convolution_loop;
  reg [CONTROL_SIZE-1:0] index_j_out_first_tensor_matrix_convolution_loop;

  // Position counters for i second tensor matrix convolution loop.
  reg [CONTROL_SIZE-1:0] index_i_second_tensor_matrix_convolution_loop;
  reg [CONTROL_SIZE-1:0] index_j_second_tensor_matrix_convolution_loop;
  reg [CONTROL_SIZE-1:0] index_k_second_tensor_matrix_convolution_loop;

  // Position counters for i output second tensor matrix convolution loop.
  reg [CONTROL_SIZE-1:0] index_i_out_second_tensor_matrix_convolution_loop;
  reg [CONTROL_SIZE-1:0] index_j_out_second_tensor_matrix_convolution_loop;

  // Position counters for i first matrix vector convolution loop.
  reg [CONTROL_SIZE-1:0] index_i_first_matrix_vector_convolution_loop;
  reg [CONTROL_SIZE-1:0] index_j_first_matrix_vector_convolution_loop;

  // Position counters for i output first matrix vector convolution loop.
  reg [CONTROL_SIZE-1:0] index_i_out_first_matrix_vector_convolution_loop;

  // Position counters for i second matrix vector convolution loop.
  reg [CONTROL_SIZE-1:0] index_i_second_matrix_vector_convolution_loop;
  reg [CONTROL_SIZE-1:0] index_j_second_matrix_vector_convolution_loop;

  // Position counters for i output second matrix vector convolution loop.
  reg [CONTROL_SIZE-1:0] index_i_out_second_matrix_vector_convolution_loop;

  // Position counters for i third matrix vector convolution loop.
  reg [CONTROL_SIZE-1:0] index_i_third_matrix_vector_convolution_loop;
  reg [CONTROL_SIZE-1:0] index_j_third_matrix_vector_convolution_loop;

  // Position counters for i output third matrix vector convolution loop.
  reg [CONTROL_SIZE-1:0] index_i_out_third_matrix_vector_convolution_loop;

  // Position counters for length first vector summation loop.
  reg [CONTROL_SIZE-1:0] index_length_first_vector_summation_loop;
  reg [CONTROL_SIZE-1:0] index_first_vector_summation_loop;

  // Position counters for output length first vector summation loop.
  reg [CONTROL_SIZE-1:0] index_out_length_first_vector_summation_loop;

  // Position counters for length second vector summation loop.
  reg [CONTROL_SIZE-1:0] index_length_second_vector_summation_loop;
  reg [CONTROL_SIZE-1:0] index_second_vector_summation_loop;

  // Position counters for output length second vector summation loop.
  reg [CONTROL_SIZE-1:0] index_out_length_second_vector_summation_loop;

  // Position counters for first vector float adder loop.
  reg [CONTROL_SIZE-1:0] index_first_vector_float_adder_loop;

  // Position counters for second vector float adder loop.
  reg [CONTROL_SIZE-1:0] index_second_vector_float_adder_loop;

  // Position counters for third vector float adder loop.
  reg [CONTROL_SIZE-1:0] index_third_vector_float_adder_loop;

  // Position counters for fourth vector float adder loop.
  reg [CONTROL_SIZE-1:0] index_fourth_vector_float_adder_loop;

  // Position counters for fifth vector float adder loop.
  reg [CONTROL_SIZE-1:0] index_fiveth_vector_float_adder_loop;

  // Position counters for vector logistic loop.
  reg [CONTROL_SIZE-1:0] index_vector_logistic_loop;

  // Output
  // Position counters for l h output loop.
  reg [CONTROL_SIZE-1:0] index_l_h_out_loop;

  // Control Internal - Enable
  // Input
  // Enable transfers on the data w in path.
  reg data_w_in_enable_int;
  reg data_k_in_enable_int;
  reg data_u_in_enable_int;
  reg data_v_in_enable_int;
  reg data_d_in_enable_int;
  reg data_b_in_enable_int;

  // Enable transfers on the data x in path.
  reg data_x_in_enable_int;
  reg data_r_in_enable_int;
  reg data_xi_in_enable_int;
  reg data_rho_in_enable_int;
  reg data_h_in_enable_int;

  // Ops
  // Enable transfers on the data first tensor matrix convolution path.
  reg data_first_tensor_matrix_convolution_enable_int;
  reg data_second_tensor_matrix_convolution_enable_int;
  reg data_first_matrix_vector_convolution_enable_int;
  reg data_second_matrix_vector_convolution_enable_int;
  reg data_third_matrix_vector_convolution_enable_int;
  reg data_first_vector_summation_enable_int;
  reg data_second_vector_summation_enable_int;
  reg data_first_vector_float_adder_enable_int;
  reg data_second_vector_float_adder_enable_int;
  reg data_third_vector_float_adder_enable_int;
  reg data_fourth_vector_float_adder_enable_int;
  reg data_fiveth_vector_float_adder_enable_int;
  reg data_vector_logistic_enable_int;

  // VECTOR ADDER
  // CONTROL
  // Request a new operation from the first vector float adder.
  reg  start_first_vector_float_adder;
  // Completion indication from the first vector float adder.
  wire ready_first_vector_float_adder;

  // Operation selector for the first vector float adder.
  reg operation_first_vector_float_adder;

  // Transfer strobes for the operand A input.
  reg data_a_in_enable_first_vector_float_adder;
  reg data_b_in_enable_first_vector_float_adder;

  // Transfer strobes for the data output.
  wire data_out_enable_first_vector_float_adder;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_in_first_vector_float_adder;
  reg  [   DATA_SIZE-1:0] data_a_in_first_vector_float_adder;
  reg  [   DATA_SIZE-1:0] data_b_in_first_vector_float_adder;
  // Result from the first vector float adder.
  wire [   DATA_SIZE-1:0] data_out_first_vector_float_adder;

  // CONTROL
  // Request a new operation from the second vector float adder.
  reg  start_second_vector_float_adder;
  // Completion indication from the second vector float adder.
  wire ready_second_vector_float_adder;

  // Operation selector for the second vector float adder.
  reg operation_second_vector_float_adder;

  // Transfer strobes for the operand A input.
  reg data_a_in_enable_second_vector_float_adder;
  reg data_b_in_enable_second_vector_float_adder;

  // Transfer strobes for the data output.
  wire data_out_enable_second_vector_float_adder;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_in_second_vector_float_adder;
  reg  [   DATA_SIZE-1:0] data_a_in_second_vector_float_adder;
  reg  [   DATA_SIZE-1:0] data_b_in_second_vector_float_adder;
  // Result from the second vector float adder.
  wire [   DATA_SIZE-1:0] data_out_second_vector_float_adder;

  // CONTROL
  // Request a new operation from the third vector float adder.
  reg  start_third_vector_float_adder;
  // Completion indication from the third vector float adder.
  wire ready_third_vector_float_adder;

  // Operation selector for the third vector float adder.
  reg operation_third_vector_float_adder;

  // Transfer strobes for the operand A input.
  reg data_a_in_enable_third_vector_float_adder;
  reg data_b_in_enable_third_vector_float_adder;

  // Transfer strobes for the data output.
  wire data_out_enable_third_vector_float_adder;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_in_third_vector_float_adder;
  reg  [   DATA_SIZE-1:0] data_a_in_third_vector_float_adder;
  reg  [   DATA_SIZE-1:0] data_b_in_third_vector_float_adder;
  // Result from the third vector float adder.
  wire [   DATA_SIZE-1:0] data_out_third_vector_float_adder;

  // CONTROL
  // Request a new operation from the fourth vector float adder.
  reg  start_fourth_vector_float_adder;
  // Completion indication from the fourth vector float adder.
  wire ready_fourth_vector_float_adder;

  // Operation selector for the fourth vector float adder.
  reg operation_fourth_vector_float_adder;

  // Transfer strobes for the operand A input.
  reg data_a_in_enable_fourth_vector_float_adder;
  reg data_b_in_enable_fourth_vector_float_adder;

  // Transfer strobes for the data output.
  wire data_out_enable_fourth_vector_float_adder;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_in_fourth_vector_float_adder;
  reg  [   DATA_SIZE-1:0] data_a_in_fourth_vector_float_adder;
  reg  [   DATA_SIZE-1:0] data_b_in_fourth_vector_float_adder;
  // Result from the fourth vector float adder.
  wire [   DATA_SIZE-1:0] data_out_fourth_vector_float_adder;

  // CONTROL
  // Request a new operation from the fifth vector float adder.
  reg  start_fiveth_vector_float_adder;
  // Completion indication from the fifth vector float adder.
  wire ready_fiveth_vector_float_adder;

  // Operation selector for the fifth vector float adder.
  reg operation_fiveth_vector_float_adder;

  // Transfer strobes for the operand A input.
  reg data_a_in_enable_fiveth_vector_float_adder;
  reg data_b_in_enable_fiveth_vector_float_adder;

  // Transfer strobes for the data output.
  wire data_out_enable_fiveth_vector_float_adder;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_in_fiveth_vector_float_adder;
  reg  [   DATA_SIZE-1:0] data_a_in_fiveth_vector_float_adder;
  reg  [   DATA_SIZE-1:0] data_b_in_fiveth_vector_float_adder;
  // Result from the fifth vector float adder.
  wire [   DATA_SIZE-1:0] data_out_fiveth_vector_float_adder;

  // VECTOR SUMMATION
  // CONTROL
  // Request a new operation from the first vector summation.
  reg  start_first_vector_summation;
  // Completion indication from the first vector summation.
  wire ready_first_vector_summation;

  // Transfer strobes for the data input.
  reg data_in_enable_first_vector_summation;
  reg data_in_length_enable_first_vector_summation;

  // Enable transfers on the data path.
  wire data_enable_first_vector_summation;
  wire data_length_enable_first_vector_summation;

  // Transfer strobes for the data output.
  wire data_out_enable_first_vector_summation;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_in_first_vector_summation;
  reg  [CONTROL_SIZE-1:0] length_in_first_vector_summation;
  reg  [   DATA_SIZE-1:0] data_in_first_vector_summation;
  // Result from the first vector summation.
  wire [   DATA_SIZE-1:0] data_out_first_vector_summation;

  // CONTROL
  // Request a new operation from the second vector summation.
  reg  start_second_vector_summation;
  // Completion indication from the second vector summation.
  wire ready_second_vector_summation;

  // Transfer strobes for the data input.
  reg data_in_enable_second_vector_summation;
  reg data_in_length_enable_second_vector_summation;

  // Enable transfers on the data path.
  wire data_enable_second_vector_summation;
  wire data_length_enable_second_vector_summation;

  // Transfer strobes for the data output.
  wire data_out_enable_second_vector_summation;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_in_second_vector_summation;
  reg  [CONTROL_SIZE-1:0] length_in_second_vector_summation;
  reg  [   DATA_SIZE-1:0] data_in_second_vector_summation;
  // Result from the second vector summation.
  wire [   DATA_SIZE-1:0] data_out_second_vector_summation;

  // TENSOR MATRIX CONVOLUTION
  // CONTROL
  // Request a new operation from the first tensor matrix convolution.
  reg  start_first_tensor_matrix_convolution;
  // Completion indication from the first tensor matrix convolution.
  wire ready_first_tensor_matrix_convolution;

  // Transfer strobes for the operand A input.
  reg data_a_in_i_enable_first_tensor_matrix_convolution;
  reg data_a_in_j_enable_first_tensor_matrix_convolution;
  reg data_a_in_k_enable_first_tensor_matrix_convolution;
  reg data_b_in_i_enable_first_tensor_matrix_convolution;
  reg data_b_in_j_enable_first_tensor_matrix_convolution;

  // Enable transfers on the data i path.
  wire data_i_enable_first_tensor_matrix_convolution;
  wire data_j_enable_first_tensor_matrix_convolution;
  wire data_k_enable_first_tensor_matrix_convolution;

  // Transfer strobes for the data output.
  wire data_out_i_enable_first_tensor_matrix_convolution;
  wire data_out_j_enable_first_tensor_matrix_convolution;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_a_i_in_first_tensor_matrix_convolution;
  reg  [CONTROL_SIZE-1:0] size_a_j_in_first_tensor_matrix_convolution;
  reg  [CONTROL_SIZE-1:0] size_a_k_in_first_tensor_matrix_convolution;
  reg  [CONTROL_SIZE-1:0] size_b_i_in_first_tensor_matrix_convolution;
  reg  [CONTROL_SIZE-1:0] size_b_j_in_first_tensor_matrix_convolution;
  reg  [   DATA_SIZE-1:0] data_a_in_first_tensor_matrix_convolution;
  reg  [   DATA_SIZE-1:0] data_b_in_first_tensor_matrix_convolution;
  // Result from the first tensor matrix convolution.
  wire [   DATA_SIZE-1:0] data_out_first_tensor_matrix_convolution;

  // CONTROL
  // Request a new operation from the second tensor matrix convolution.
  reg  start_second_tensor_matrix_convolution;
  // Completion indication from the second tensor matrix convolution.
  wire ready_second_tensor_matrix_convolution;

  // Transfer strobes for the operand A input.
  reg data_a_in_i_enable_second_tensor_matrix_convolution;
  reg data_a_in_j_enable_second_tensor_matrix_convolution;
  reg data_a_in_k_enable_second_tensor_matrix_convolution;
  reg data_b_in_i_enable_second_tensor_matrix_convolution;
  reg data_b_in_j_enable_second_tensor_matrix_convolution;

  // Enable transfers on the data i path.
  wire data_i_enable_second_tensor_matrix_convolution;
  wire data_j_enable_second_tensor_matrix_convolution;
  wire data_k_enable_second_tensor_matrix_convolution;

  // Transfer strobes for the data output.
  wire data_out_i_enable_second_tensor_matrix_convolution;
  wire data_out_j_enable_second_tensor_matrix_convolution;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_a_i_in_second_tensor_matrix_convolution;
  reg  [CONTROL_SIZE-1:0] size_a_j_in_second_tensor_matrix_convolution;
  reg  [CONTROL_SIZE-1:0] size_a_k_in_second_tensor_matrix_convolution;
  reg  [CONTROL_SIZE-1:0] size_b_i_in_second_tensor_matrix_convolution;
  reg  [CONTROL_SIZE-1:0] size_b_j_in_second_tensor_matrix_convolution;
  reg  [   DATA_SIZE-1:0] data_a_in_second_tensor_matrix_convolution;
  reg  [   DATA_SIZE-1:0] data_b_in_second_tensor_matrix_convolution;
  // Result from the second tensor matrix convolution.
  wire [   DATA_SIZE-1:0] data_out_second_tensor_matrix_convolution;

  // MATRIX VECTOR CONVOLUTION
  // CONTROL
  // Request a new operation from the first matrix vector convolution.
  reg  start_first_matrix_vector_convolution;
  // Completion indication from the first matrix vector convolution.
  wire ready_first_matrix_vector_convolution;

  // Transfer strobes for the operand A input.
  reg data_a_in_i_enable_first_matrix_vector_convolution;
  reg data_a_in_j_enable_first_matrix_vector_convolution;
  reg data_b_in_enable_first_matrix_vector_convolution;

  // Enable transfers on the data i path.
  wire data_i_enable_first_matrix_vector_convolution;
  wire data_j_enable_first_matrix_vector_convolution;

  // Transfer strobes for the data output.
  wire data_out_enable_first_matrix_vector_convolution;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_a_i_in_first_matrix_vector_convolution;
  reg  [CONTROL_SIZE-1:0] size_a_j_in_first_matrix_vector_convolution;
  reg  [CONTROL_SIZE-1:0] size_b_in_first_matrix_vector_convolution;
  reg  [   DATA_SIZE-1:0] data_a_in_first_matrix_vector_convolution;
  reg  [   DATA_SIZE-1:0] data_b_in_first_matrix_vector_convolution;
  // Result from the first matrix vector convolution.
  wire [   DATA_SIZE-1:0] data_out_first_matrix_vector_convolution;

  // CONTROL
  // Request a new operation from the second matrix vector convolution.
  reg  start_second_matrix_vector_convolution;
  // Completion indication from the second matrix vector convolution.
  wire ready_second_matrix_vector_convolution;

  // Transfer strobes for the operand A input.
  reg data_a_in_i_enable_second_matrix_vector_convolution;
  reg data_a_in_j_enable_second_matrix_vector_convolution;
  reg data_b_in_enable_second_matrix_vector_convolution;

  // Enable transfers on the data i path.
  wire data_i_enable_second_matrix_vector_convolution;
  wire data_j_enable_second_matrix_vector_convolution;

  // Transfer strobes for the data output.
  wire data_out_enable_second_matrix_vector_convolution;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_a_i_in_second_matrix_vector_convolution;
  reg  [CONTROL_SIZE-1:0] size_a_j_in_second_matrix_vector_convolution;
  reg  [CONTROL_SIZE-1:0] size_b_in_second_matrix_vector_convolution;
  reg  [   DATA_SIZE-1:0] data_a_in_second_matrix_vector_convolution;
  reg  [   DATA_SIZE-1:0] data_b_in_second_matrix_vector_convolution;
  // Result from the second matrix vector convolution.
  wire [   DATA_SIZE-1:0] data_out_second_matrix_vector_convolution;

  // CONTROL
  // Request a new operation from the third matrix vector convolution.
  reg  start_third_matrix_vector_convolution;
  // Completion indication from the third matrix vector convolution.
  wire ready_third_matrix_vector_convolution;

  // Transfer strobes for the operand A input.
  reg data_a_in_i_enable_third_matrix_vector_convolution;
  reg data_a_in_j_enable_third_matrix_vector_convolution;
  reg data_b_in_enable_third_matrix_vector_convolution;

  // Enable transfers on the data i path.
  wire data_i_enable_third_matrix_vector_convolution;
  wire data_j_enable_third_matrix_vector_convolution;

  // Transfer strobes for the data output.
  wire data_out_enable_third_matrix_vector_convolution;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_a_i_in_third_matrix_vector_convolution;
  reg  [CONTROL_SIZE-1:0] size_a_j_in_third_matrix_vector_convolution;
  reg  [CONTROL_SIZE-1:0] size_b_in_third_matrix_vector_convolution;
  reg  [   DATA_SIZE-1:0] data_a_in_third_matrix_vector_convolution;
  reg  [   DATA_SIZE-1:0] data_b_in_third_matrix_vector_convolution;
  // Result from the third matrix vector convolution.
  wire [   DATA_SIZE-1:0] data_out_third_matrix_vector_convolution;

  // VECTOR LOGISTIC
  // CONTROL
  // Request a new operation from the vector logistic.
  reg  start_vector_logistic;
  // Completion indication from the vector logistic.
  wire ready_vector_logistic;

  // Transfer strobes for the data input.
  reg data_in_enable_vector_logistic;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_logistic;

  // DATA
  // Dimension limits for the output gate vector.
  reg  [CONTROL_SIZE-1:0] size_in_vector_logistic;
  reg  [   DATA_SIZE-1:0] data_in_vector_logistic;
  // Result from the vector logistic.
  wire [   DATA_SIZE-1:0] data_out_vector_logistic;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // o(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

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

  // logistic(o(t;l))
  // vector_eleven_operation_int = vector_logistic_fsm(vector_ten_operation_int) [data_fiveth_vector_float_adder_enable_int]

  // INPUT CONTROL
  always @(posedge clk or negedge rst) begin : p_w_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      w_out_l_enable <= 1'b0;
      w_out_x_enable <= 1'b0;

      // Control Internal
      index_l_w_in_loop <= ZERO_CONTROL;
      index_x_w_in_loop <= ZERO_CONTROL;

      data_w_in_enable_int <= 1'b0;

    end else begin
      case (controller_w_in_fsm_int)
        STATE_STARTER_W_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            w_out_l_enable <= 1'b1;
            w_out_x_enable <= 1'b1;

            // Control Internal
            index_l_w_in_loop <= ZERO_CONTROL;
            index_x_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= 1'b0;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_L;
          end else begin
            // Control Outputs
            w_out_l_enable <= 1'b0;
            w_out_x_enable <= 1'b0;
          end

        end
        STATE_INPUT_W_IN_L: begin  // STEP 1

          if ((w_in_l_enable == 1'b1) && (w_in_x_enable == 1'b1)) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_l_w_in_loop, index_x_w_in_loop)] <= w_in;

            // FSM Control
            controller_w_in_fsm_int <= STATE_CLEAN_W_IN_X;
          end

          // Control Outputs
          w_out_l_enable <= 1'b0;
          w_out_x_enable <= 1'b0;

        end
        STATE_INPUT_W_IN_X: begin  // STEP 2

          if (w_in_x_enable == 1'b1) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_l_w_in_loop, index_x_w_in_loop)] <= w_in;

            // FSM Control
            if (index_x_w_in_loop == size_x_in - ONE_CONTROL) begin
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_L;
            end else begin
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_X;
            end
          end

          // Control Outputs
          w_out_x_enable <= 1'b0;

        end
        STATE_CLEAN_W_IN_L: begin  // STEP 3

          if ((index_l_w_in_loop == size_l_in - ONE_CONTROL) && (index_x_w_in_loop == size_x_in - ONE_CONTROL)) begin
            // Control Outputs
            w_out_l_enable <= 1'b1;
            w_out_x_enable <= 1'b1;

            // Control Internal
            index_l_w_in_loop <= ZERO_CONTROL;
            index_x_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= 1'b1;

            // FSM Control
            controller_w_in_fsm_int <= STATE_STARTER_W_IN;
          end else
            if ((index_l_w_in_loop < size_l_in - ONE_CONTROL) && (index_x_w_in_loop == size_x_in - ONE_CONTROL)) begin
            // Control Outputs
            w_out_l_enable <= 1'b1;
            w_out_x_enable <= 1'b1;

            // Control Internal
            index_l_w_in_loop <= index_l_w_in_loop + ONE_CONTROL;
            index_x_w_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_L;
          end

        end
        STATE_CLEAN_W_IN_X: begin  // STEP 4

          if (index_x_w_in_loop < size_x_in - ONE_CONTROL) begin
            // Control Outputs
            w_out_x_enable <= 1'b1;

            // Control Internal
            index_x_w_in_loop <= index_x_w_in_loop + ONE_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_X;
          end

        end
        default: begin
          // FSM Control
          controller_w_in_fsm_int <= STATE_STARTER_W_IN;
        end
      endcase
    end
  end

  // Sequence the k input state machine.
  always @(posedge clk or negedge rst) begin : p_k_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      k_out_i_enable <= 1'b0;
      k_out_l_enable <= 1'b0;
      k_out_k_enable <= 1'b0;

      // Control Internal
      index_i_k_in_loop <= ZERO_CONTROL;
      index_l_k_in_loop <= ZERO_CONTROL;
      index_k_k_in_loop <= ZERO_CONTROL;

      data_k_in_enable_int <= 1'b0;

    end else begin
      case (controller_k_in_fsm_int)
        STATE_STARTER_K_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            k_out_i_enable <= 1'b1;
            k_out_l_enable <= 1'b1;
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_i_k_in_loop <= ZERO_CONTROL;
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= 1'b0;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_I;
          end else begin
            // Control Outputs
            k_out_i_enable <= 1'b0;
            k_out_l_enable <= 1'b0;
            k_out_k_enable <= 1'b0;
          end

        end
        STATE_INPUT_K_IN_I: begin  // STEP 1

          if ((k_in_i_enable == 1'b1) && (k_in_l_enable == 1'b1) && (k_in_k_enable == 1'b1)) begin
            // Data Inputs
            tensor_k_in_int[tensor_index(index_i_k_in_loop, index_l_k_in_loop, index_k_k_in_loop)] <= k_in;

            // FSM Control
            controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
          end

          // Control Outputs
          k_out_i_enable <= 1'b0;
          k_out_l_enable <= 1'b0;
          k_out_k_enable <= 1'b0;

        end
        STATE_INPUT_K_IN_L: begin  // STEP 2

          if ((k_in_l_enable == 1'b1) && (k_in_k_enable == 1'b1)) begin
            // Data Inputs
            tensor_k_in_int[tensor_index(index_i_k_in_loop, index_l_k_in_loop, index_k_k_in_loop)] <= k_in;

            // FSM Control
            if (index_k_k_in_loop == size_w_in - ONE_CONTROL) begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_L;
            end else begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
            end
          end

          // Control Outputs
          k_out_l_enable <= 1'b0;
          k_out_k_enable <= 1'b0;

        end
        STATE_INPUT_K_IN_K: begin  // STEP 3

          if (k_in_k_enable == 1'b1) begin
            // Data Inputs
            tensor_k_in_int[tensor_index(index_i_k_in_loop, index_l_k_in_loop, index_k_k_in_loop)] <= k_in;

            // FSM Control
            if ((index_l_k_in_loop == size_l_in - ONE_CONTROL) && (index_k_k_in_loop == size_w_in - ONE_CONTROL)) begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_I;
            end else if (index_k_k_in_loop == size_w_in - ONE_CONTROL) begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_L;
            end else begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
            end
          end

          // Control Outputs
          k_out_k_enable <= 1'b0;

        end
        STATE_CLEAN_K_IN_I: begin  // STEP 3

          if ((index_i_k_in_loop == size_r_in - ONE_CONTROL) && (index_l_k_in_loop == size_l_in - ONE_CONTROL) &&
              (index_k_k_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            k_out_i_enable <= 1'b1;
            k_out_l_enable <= 1'b1;
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_i_k_in_loop <= ZERO_CONTROL;
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= 1'b1;

            // FSM Control
            controller_k_in_fsm_int <= STATE_STARTER_K_IN;
          end else if ((index_i_k_in_loop < size_r_in - ONE_CONTROL) && (index_l_k_in_loop == size_l_in - ONE_CONTROL)
                       && (index_k_k_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            k_out_i_enable <= 1'b1;
            k_out_l_enable <= 1'b1;
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_i_k_in_loop <= index_i_k_in_loop + ONE_CONTROL;
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_I;
          end

        end
        STATE_CLEAN_K_IN_L: begin  // STEP 3

          if ((index_l_k_in_loop < size_l_in - ONE_CONTROL) && (index_k_k_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            k_out_l_enable <= 1'b1;
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_l_k_in_loop <= index_l_k_in_loop + ONE_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_L;
          end

        end
        STATE_CLEAN_K_IN_K: begin  // STEP 4

          if (index_k_k_in_loop < size_w_in - ONE_CONTROL) begin
            // Control Outputs
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_k_k_in_loop <= index_k_k_in_loop + ONE_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_K;
          end

        end
        default: begin
          // FSM Control
          controller_k_in_fsm_int <= STATE_STARTER_K_IN;
        end
      endcase
    end
  end

  // Sequence the u input state machine.
  always @(posedge clk or negedge rst) begin : p_u_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      u_out_l_enable <= 1'b0;
      u_out_p_enable <= 1'b0;

      // Control Internal
      index_l_u_in_loop <= ZERO_CONTROL;
      index_p_u_in_loop <= ZERO_CONTROL;

      data_u_in_enable_int <= 1'b0;

    end else begin
      case (controller_u_in_fsm_int)
        STATE_STARTER_U_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            u_out_l_enable <= 1'b1;
            u_out_p_enable <= 1'b1;

            // Control Internal
            index_l_u_in_loop <= ZERO_CONTROL;
            index_p_u_in_loop <= ZERO_CONTROL;

            data_u_in_enable_int <= 1'b0;

            // FSM Control
            controller_u_in_fsm_int <= STATE_INPUT_U_IN_L;
          end else begin
            // Control Outputs
            u_out_l_enable <= 1'b0;
            u_out_p_enable <= 1'b0;
          end

        end
        STATE_INPUT_U_IN_L: begin  // STEP 1

          if ((u_in_l_enable == 1'b1) && (u_in_p_enable == 1'b1)) begin
            // Data Inputs
            matrix_u_in_int[matrix_index(index_l_u_in_loop, index_p_u_in_loop)] <= u_in;

            // FSM Control
            controller_u_in_fsm_int <= STATE_CLEAN_U_IN_P;
          end

          // Control Outputs
          u_out_l_enable <= 1'b0;
          u_out_p_enable <= 1'b0;

        end
        STATE_INPUT_U_IN_P: begin  // STEP 2

          if (u_in_p_enable == 1'b1) begin
            // Data Inputs
            matrix_u_in_int[matrix_index(index_l_u_in_loop, index_p_u_in_loop)] <= u_in;

            // FSM Control
            if (index_p_u_in_loop == size_l_in - ONE_CONTROL) begin
              controller_u_in_fsm_int <= STATE_CLEAN_U_IN_L;
            end else begin
              controller_u_in_fsm_int <= STATE_CLEAN_U_IN_P;
            end
          end

          // Control Outputs
          u_out_p_enable <= 1'b0;

        end
        STATE_CLEAN_U_IN_L: begin  // STEP 3

          if ((index_l_u_in_loop == size_l_in - ONE_CONTROL) && (index_p_u_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            u_out_l_enable <= 1'b1;
            u_out_p_enable <= 1'b1;

            // Control Internal
            index_l_u_in_loop <= ZERO_CONTROL;
            index_p_u_in_loop <= ZERO_CONTROL;

            data_u_in_enable_int <= 1'b1;

            // FSM Control
            controller_u_in_fsm_int <= STATE_STARTER_U_IN;
          end else
            if ((index_l_u_in_loop < size_l_in - ONE_CONTROL) && (index_p_u_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            u_out_l_enable <= 1'b1;
            u_out_p_enable <= 1'b1;

            // Control Internal
            index_l_u_in_loop <= index_l_u_in_loop + ONE_CONTROL;
            index_p_u_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_u_in_fsm_int <= STATE_INPUT_U_IN_L;
          end

        end
        STATE_CLEAN_U_IN_P: begin  // STEP 4

          if (index_p_u_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            u_out_p_enable <= 1'b1;

            // Control Internal
            index_p_u_in_loop <= index_p_u_in_loop + ONE_CONTROL;

            // FSM Control
            controller_u_in_fsm_int <= STATE_INPUT_U_IN_P;
          end

        end
        default: begin
          // FSM Control
          controller_u_in_fsm_int <= STATE_STARTER_U_IN;
        end
      endcase
    end
  end

  // Sequence the v input state machine.
  always @(posedge clk or negedge rst) begin : p_v_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      v_out_l_enable <= 1'b0;
      v_out_s_enable <= 1'b0;

      // Control Internal
      index_l_v_in_loop <= ZERO_CONTROL;
      index_s_v_in_loop <= ZERO_CONTROL;

      data_v_in_enable_int <= 1'b0;

    end else begin
      case (controller_v_in_fsm_int)
        STATE_STARTER_V_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            v_out_l_enable <= 1'b1;
            v_out_s_enable <= 1'b1;

            // Control Internal
            index_l_v_in_loop <= ZERO_CONTROL;
            index_s_v_in_loop <= ZERO_CONTROL;

            data_v_in_enable_int <= 1'b0;

            // FSM Control
            controller_v_in_fsm_int <= STATE_INPUT_V_IN_L;
          end else begin
            // Control Outputs
            v_out_l_enable <= 1'b0;
            v_out_s_enable <= 1'b0;
          end

        end
        STATE_INPUT_V_IN_L: begin  // STEP 1

          if ((v_in_l_enable == 1'b1) && (v_in_s_enable == 1'b1)) begin
            // Data Inputs
            matrix_v_in_int[matrix_index(index_l_v_in_loop, index_s_v_in_loop)] <= v_in;

            // FSM Control
            controller_v_in_fsm_int <= STATE_CLEAN_V_IN_S;
          end

          // Control Outputs
          v_out_l_enable <= 1'b0;
          v_out_s_enable <= 1'b0;

        end
        STATE_INPUT_V_IN_S: begin  // STEP 2

          if (v_in_s_enable == 1'b1) begin
            // Data Inputs
            matrix_v_in_int[matrix_index(index_l_v_in_loop, index_s_v_in_loop)] <= v_in;

            // FSM Control
            if (index_s_v_in_loop == size_s_in - ONE_CONTROL) begin
              controller_v_in_fsm_int <= STATE_CLEAN_V_IN_L;
            end else begin
              controller_v_in_fsm_int <= STATE_CLEAN_V_IN_S;
            end
          end

          // Control Outputs
          v_out_s_enable <= 1'b0;

        end
        STATE_CLEAN_V_IN_L: begin  // STEP 3

          if ((index_l_v_in_loop == size_l_in - ONE_CONTROL) && (index_s_v_in_loop == size_s_in - ONE_CONTROL)) begin
            // Control Outputs
            v_out_l_enable <= 1'b1;
            v_out_s_enable <= 1'b1;

            // Control Internal
            index_l_v_in_loop <= ZERO_CONTROL;
            index_s_v_in_loop <= ZERO_CONTROL;

            data_v_in_enable_int <= 1'b1;

            // FSM Control
            controller_v_in_fsm_int <= STATE_STARTER_V_IN;
          end else
            if ((index_l_v_in_loop < size_l_in - ONE_CONTROL) && (index_s_v_in_loop == size_s_in - ONE_CONTROL)) begin
            // Control Outputs
            v_out_l_enable <= 1'b1;
            v_out_s_enable <= 1'b1;

            // Control Internal
            index_l_v_in_loop <= index_l_v_in_loop + ONE_CONTROL;
            index_s_v_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_v_in_fsm_int <= STATE_INPUT_V_IN_L;
          end

        end
        STATE_CLEAN_V_IN_S: begin  // STEP 4

          if (index_s_v_in_loop < size_s_in - ONE_CONTROL) begin
            // Control Outputs
            v_out_s_enable <= 1'b1;

            // Control Internal
            index_s_v_in_loop <= index_s_v_in_loop + ONE_CONTROL;

            // FSM Control
            controller_v_in_fsm_int <= STATE_INPUT_V_IN_S;
          end

        end
        default: begin
          // FSM Control
          controller_v_in_fsm_int <= STATE_STARTER_V_IN;
        end
      endcase
    end
  end

  // Sequence the d input state machine.
  always @(posedge clk or negedge rst) begin : p_d_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      d_out_i_enable <= 1'b0;
      d_out_l_enable <= 1'b0;
      d_out_m_enable <= 1'b0;

      // Control Internal
      index_i_d_in_loop <= ZERO_CONTROL;
      index_l_d_in_loop <= ZERO_CONTROL;
      index_m_d_in_loop <= ZERO_CONTROL;

      data_d_in_enable_int <= 1'b0;

    end else begin
      case (controller_d_in_fsm_int)
        STATE_STARTER_D_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            d_out_i_enable <= 1'b1;
            d_out_l_enable <= 1'b1;
            d_out_m_enable <= 1'b1;

            // Control Internal
            index_i_d_in_loop <= ZERO_CONTROL;
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;

            data_d_in_enable_int <= 1'b0;

            // FSM Control
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_I;
          end else begin
            // Control Outputs
            d_out_i_enable <= 1'b0;
            d_out_l_enable <= 1'b0;
            d_out_m_enable <= 1'b0;
          end

        end
        STATE_INPUT_D_IN_I: begin  // STEP 1

          if ((d_in_i_enable == 1'b1) && (d_in_l_enable == 1'b1) && (d_in_m_enable == 1'b1)) begin
            // Data Inputs
            tensor_d_in_int[tensor_index(index_i_d_in_loop, index_l_d_in_loop, index_m_d_in_loop)] <= d_in;

            // FSM Control
            controller_d_in_fsm_int <= STATE_CLEAN_D_IN_M;
          end

          // Control Outputs
          d_out_i_enable <= 1'b0;
          d_out_l_enable <= 1'b0;
          d_out_m_enable <= 1'b0;

        end
        STATE_INPUT_D_IN_L: begin  // STEP 2

          if ((d_in_l_enable == 1'b1) && (d_in_m_enable == 1'b1)) begin
            // Data Inputs
            tensor_d_in_int[tensor_index(index_i_d_in_loop, index_l_d_in_loop, index_m_d_in_loop)] <= d_in;

            // FSM Control
            if (index_m_d_in_loop == size_m_in - ONE_CONTROL) begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_L;
            end else begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_M;
            end
          end

          // Control Outputs
          d_out_l_enable <= 1'b0;
          d_out_m_enable <= 1'b0;

        end
        STATE_INPUT_D_IN_M: begin  // STEP 3

          if (d_in_m_enable == 1'b1) begin
            // Data Inputs
            tensor_d_in_int[tensor_index(index_i_d_in_loop, index_l_d_in_loop, index_m_d_in_loop)] <= d_in;

            // FSM Control
            if ((index_l_d_in_loop == size_l_in - ONE_CONTROL) && (index_m_d_in_loop == size_m_in - ONE_CONTROL)) begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_I;
            end else if (index_m_d_in_loop == size_m_in - ONE_CONTROL) begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_L;
            end else begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_M;
            end
          end

          // Control Outputs
          d_out_m_enable <= 1'b0;

        end
        STATE_CLEAN_D_IN_I: begin  // STEP 3

          if ((index_i_d_in_loop == size_r_in - ONE_CONTROL) && (index_l_d_in_loop == size_l_in - ONE_CONTROL) &&
              (index_m_d_in_loop == size_m_in - ONE_CONTROL)) begin
            // Control Outputs
            d_out_i_enable <= 1'b1;
            d_out_l_enable <= 1'b1;
            d_out_m_enable <= 1'b1;

            // Control Internal
            index_i_d_in_loop <= ZERO_CONTROL;
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;

            data_d_in_enable_int <= 1'b1;

            // FSM Control
            controller_d_in_fsm_int <= STATE_STARTER_D_IN;
          end else if ((index_i_d_in_loop < size_r_in - ONE_CONTROL) && (index_l_d_in_loop == size_l_in - ONE_CONTROL)
                       && (index_m_d_in_loop == size_m_in - ONE_CONTROL)) begin
            // Control Outputs
            d_out_i_enable <= 1'b1;
            d_out_l_enable <= 1'b1;
            d_out_m_enable <= 1'b1;

            // Control Internal
            index_i_d_in_loop <= index_i_d_in_loop + ONE_CONTROL;
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_I;
          end

        end
        STATE_CLEAN_D_IN_L: begin  // STEP 3

          if ((index_l_d_in_loop < size_l_in - ONE_CONTROL) && (index_m_d_in_loop == size_m_in - ONE_CONTROL)) begin
            // Control Outputs
            d_out_l_enable <= 1'b1;
            d_out_m_enable <= 1'b1;

            // Control Internal
            index_l_d_in_loop <= index_l_d_in_loop + ONE_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_L;
          end

        end
        STATE_CLEAN_D_IN_M: begin  // STEP 4

          if (index_m_d_in_loop < size_m_in - ONE_CONTROL) begin
            // Control Outputs
            d_out_m_enable <= 1'b1;

            // Control Internal
            index_m_d_in_loop <= index_m_d_in_loop + ONE_CONTROL;

            // FSM Control
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_M;
          end

        end
        default: begin
          // FSM Control
          controller_d_in_fsm_int <= STATE_STARTER_D_IN;
        end
      endcase
    end
  end

  // Sequence the b input state machine.
  always @(posedge clk or negedge rst) begin : p_b_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      b_out_enable <= 1'b0;

      // Control Internal
      index_l_b_in_loop <= ZERO_CONTROL;

      data_b_in_enable_int <= 1'b0;

    end else begin
      case (controller_b_in_fsm_int)
        STATE_STARTER_B_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            b_out_enable <= 1'b1;

            // Control Internal
            index_l_b_in_loop <= ZERO_CONTROL;

            data_b_in_enable_int <= 1'b0;

            // FSM Control
            controller_b_in_fsm_int <= STATE_INPUT_B_IN_L;
          end else begin
            // Control Outputs
            b_out_enable <= 1'b0;
          end

        end
        STATE_INPUT_B_IN_L: begin  // STEP 1

          if (b_in_enable == 1'b1) begin
            // Data Inputs
            vector_b_in_int[index_l_b_in_loop] <= b_in;

            // FSM Control
            controller_b_in_fsm_int <= STATE_CLEAN_B_IN_L;
          end

          // Control Outputs
          b_out_enable <= 1'b0;

        end
        STATE_CLEAN_B_IN_L: begin  // STEP 2

          if (index_l_b_in_loop == size_l_in - ONE_CONTROL) begin
            // Control Outputs
            b_out_enable <= 1'b1;

            // Control Internal
            index_l_b_in_loop <= ZERO_CONTROL;

            data_b_in_enable_int <= 1'b1;

            // FSM Control
            controller_b_in_fsm_int <= STATE_STARTER_B_IN;
          end else if (index_l_b_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            b_out_enable <= 1'b1;

            // Control Internal
            index_l_b_in_loop <= index_l_b_in_loop + ONE_CONTROL;

            // FSM Control
            controller_b_in_fsm_int <= STATE_INPUT_B_IN_L;
          end

        end
        default: begin
          // FSM Control
          controller_b_in_fsm_int <= STATE_STARTER_B_IN;
        end
      endcase
    end
  end

  // Sequence the x input state machine.
  always @(posedge clk or negedge rst) begin : p_x_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      x_out_enable <= 1'b0;

      // Control Internal
      index_x_x_in_loop <= ZERO_CONTROL;

      data_x_in_enable_int <= 1'b0;

    end else begin
      case (controller_x_in_fsm_int)
        STATE_STARTER_X_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            x_out_enable <= 1'b1;

            // Control Internal
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= 1'b0;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_X;
          end else begin
            // Control Outputs
            x_out_enable <= 1'b0;
          end

        end
        STATE_INPUT_X_IN_X: begin  // STEP 1

          if (x_in_enable == 1'b1) begin
            // Data Inputs
            vector_x_in_int[index_x_x_in_loop] <= x_in;

            // FSM Control
            controller_x_in_fsm_int <= STATE_CLEAN_X_IN_X;
          end

          // Control Outputs
          x_out_enable <= 1'b0;

        end
        STATE_CLEAN_X_IN_X: begin  // STEP 2

          if (index_x_x_in_loop == size_x_in - ONE_CONTROL) begin
            // Control Outputs
            x_out_enable <= 1'b1;

            // Control Internal
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= 1'b1;

            // FSM Control
            controller_x_in_fsm_int <= STATE_STARTER_X_IN;
          end else if (index_x_x_in_loop < size_x_in - ONE_CONTROL) begin
            // Control Outputs
            x_out_enable <= 1'b1;

            // Control Internal
            index_x_x_in_loop <= index_x_x_in_loop + ONE_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_X;
          end

        end
        default: begin
          // FSM Control
          controller_x_in_fsm_int <= STATE_STARTER_X_IN;
        end
      endcase
    end
  end

  // Sequence the r input state machine.
  always @(posedge clk or negedge rst) begin : p_r_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      r_out_i_enable <= 1'b0;
      r_out_k_enable <= 1'b0;

      // Control Internal
      index_i_r_in_loop <= ZERO_CONTROL;
      index_k_r_in_loop <= ZERO_CONTROL;

      data_r_in_enable_int <= 1'b0;

    end else begin
      case (controller_r_in_fsm_int)
        STATE_STARTER_R_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            r_out_i_enable <= 1'b1;
            r_out_k_enable <= 1'b1;

            // Control Internal
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= 1'b0;

            // FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_I;
          end else begin
            // Control Outputs
            r_out_i_enable <= 1'b0;
            r_out_k_enable <= 1'b0;
          end

        end
        STATE_INPUT_R_IN_I: begin  // STEP 1

          if ((r_in_i_enable == 1'b1) && (r_in_k_enable == 1'b1)) begin
            // Data Inputs
            matrix_r_in_int[matrix_index(index_i_r_in_loop, index_k_r_in_loop)] <= r_in;

            // FSM Control
            controller_r_in_fsm_int <= STATE_CLEAN_R_IN_K;
          end

          // Control Outputs
          r_out_i_enable <= 1'b0;
          r_out_k_enable <= 1'b0;

        end
        STATE_INPUT_R_IN_K: begin  // STEP 2

          if (r_in_k_enable == 1'b1) begin
            // Data Inputs
            matrix_r_in_int[matrix_index(index_i_r_in_loop, index_k_r_in_loop)] <= r_in;

            // FSM Control
            if (index_k_r_in_loop == size_w_in - ONE_CONTROL) begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_I;
            end else begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_K;
            end
          end

          // Control Outputs
          r_out_k_enable <= 1'b0;

        end
        STATE_CLEAN_R_IN_I: begin  // STEP 3

          if ((index_i_r_in_loop == size_r_in - ONE_CONTROL) && (index_k_r_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            r_out_i_enable <= 1'b1;
            r_out_k_enable <= 1'b1;

            // Control Internal
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= 1'b1;

            // FSM Control
            controller_r_in_fsm_int <= STATE_STARTER_R_IN;
          end else
            if ((index_i_r_in_loop < size_r_in - ONE_CONTROL) && (index_k_r_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            r_out_i_enable <= 1'b1;
            r_out_k_enable <= 1'b1;

            // Control Internal
            index_i_r_in_loop <= index_i_r_in_loop + ONE_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_I;
          end

        end
        STATE_CLEAN_R_IN_K: begin  // STEP 4

          if (index_k_r_in_loop < size_w_in - ONE_CONTROL) begin
            // Control Outputs
            r_out_k_enable <= 1'b1;

            // Control Internal
            index_k_r_in_loop <= index_k_r_in_loop + ONE_CONTROL;

            // FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_K;
          end

        end
        default: begin
          // FSM Control
          controller_r_in_fsm_int <= STATE_STARTER_R_IN;
        end
      endcase
    end
  end

  // Sequence the rho input state machine.
  always @(posedge clk or negedge rst) begin : p_rho_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      rho_out_i_enable <= 1'b0;
      rho_out_m_enable <= 1'b0;

      // Control Internal
      index_i_rho_in_loop <= ZERO_CONTROL;
      index_m_rho_in_loop <= ZERO_CONTROL;

      data_rho_in_enable_int <= 1'b0;

    end else begin
      case (controller_rho_in_fsm_int)
        STATE_STARTER_RHO_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            rho_out_i_enable <= 1'b1;
            rho_out_m_enable <= 1'b1;

            // Control Internal
            index_i_rho_in_loop <= ZERO_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            data_rho_in_enable_int <= 1'b0;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_I;
          end else begin
            // Control Outputs
            rho_out_i_enable <= 1'b0;
            rho_out_m_enable <= 1'b0;
          end

        end
        STATE_INPUT_RHO_IN_I: begin  // STEP 1

          if ((rho_in_i_enable == 1'b1) && (rho_in_m_enable == 1'b1)) begin
            // Data Inputs
            matrix_rho_in_int[matrix_index(index_i_rho_in_loop, index_m_rho_in_loop)] <= rho_in;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_M;
          end

          // Control Outputs
          rho_out_i_enable <= 1'b0;
          rho_out_m_enable <= 1'b0;

        end
        STATE_INPUT_RHO_IN_M: begin  // STEP 2

          if (rho_in_m_enable == 1'b1) begin
            // Data Inputs
            matrix_rho_in_int[matrix_index(index_i_rho_in_loop, index_m_rho_in_loop)] <= rho_in;

            // FSM Control
            if (index_m_rho_in_loop == size_m_in - ONE_CONTROL) begin
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_I;
            end else begin
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_M;
            end
          end

          // Control Outputs
          rho_out_m_enable <= 1'b0;

        end
        STATE_CLEAN_RHO_IN_I: begin  // STEP 3

          if ((index_i_rho_in_loop == size_r_in - ONE_CONTROL) &&
              (index_m_rho_in_loop == size_m_in - ONE_CONTROL)) begin
            // Control Outputs
            rho_out_i_enable <= 1'b1;
            rho_out_m_enable <= 1'b1;

            // Control Internal
            index_i_rho_in_loop <= ZERO_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            data_rho_in_enable_int <= 1'b1;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_STARTER_RHO_IN;
          end else if ((index_i_rho_in_loop < size_r_in - ONE_CONTROL) &&
                       (index_m_rho_in_loop == size_m_in - ONE_CONTROL)) begin
            // Control Outputs
            rho_out_i_enable <= 1'b1;
            rho_out_m_enable <= 1'b1;

            // Control Internal
            index_i_rho_in_loop <= index_i_rho_in_loop + ONE_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_I;
          end

        end
        STATE_CLEAN_RHO_IN_M: begin  // STEP 4

          if (index_m_rho_in_loop < size_m_in - ONE_CONTROL) begin
            // Control Outputs
            rho_out_m_enable <= 1'b1;

            // Control Internal
            index_m_rho_in_loop <= index_m_rho_in_loop + ONE_CONTROL;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_M;
          end

        end
        default: begin
          // FSM Control
          controller_rho_in_fsm_int <= STATE_STARTER_RHO_IN;
        end
      endcase
    end
  end

  // Sequence the xi input state machine.
  always @(posedge clk or negedge rst) begin : p_xi_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      xi_out_enable <= 1'b0;

      // Control Internal
      index_s_xi_in_loop <= ZERO_CONTROL;

      data_xi_in_enable_int <= 1'b0;

    end else begin
      case (controller_xi_in_fsm_int)
        STATE_STARTER_XI_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            xi_out_enable <= 1'b1;

            // Control Internal
            index_s_xi_in_loop <= ZERO_CONTROL;

            data_xi_in_enable_int <= 1'b0;

            // FSM Control
            controller_xi_in_fsm_int <= STATE_INPUT_XI_IN_S;
          end else begin
            // Control Outputs
            xi_out_enable <= 1'b0;
          end

        end
        STATE_INPUT_XI_IN_S: begin  // STEP 1

          if (xi_in_enable == 1'b1) begin
            // Data Inputs
            vector_xi_in_int[index_s_xi_in_loop] <= xi_in;

            // FSM Control
            controller_xi_in_fsm_int <= STATE_CLEAN_XI_IN_S;
          end

          // Control Outputs
          xi_out_enable <= 1'b0;

        end
        STATE_CLEAN_XI_IN_S: begin  // STEP 2

          if (index_s_xi_in_loop == size_s_in - ONE_CONTROL) begin
            // Control Outputs
            xi_out_enable <= 1'b1;

            // Control Internal
            index_s_xi_in_loop <= ZERO_CONTROL;

            data_xi_in_enable_int <= 1'b1;

            // FSM Control
            controller_xi_in_fsm_int <= STATE_STARTER_XI_IN;
          end else if (index_s_xi_in_loop < size_s_in - ONE_CONTROL) begin
            // Control Outputs
            xi_out_enable <= 1'b1;

            // Control Internal
            index_s_xi_in_loop <= index_s_xi_in_loop + ONE_CONTROL;

            // FSM Control
            controller_xi_in_fsm_int <= STATE_INPUT_XI_IN_S;
          end

        end
        default: begin
          // FSM Control
          controller_xi_in_fsm_int <= STATE_STARTER_XI_IN;
        end
      endcase
    end
  end

  // Sequence the h input state machine.
  always @(posedge clk or negedge rst) begin : p_h_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      h_out_enable <= 1'b0;

      // Control Internal
      index_l_h_in_loop <= ZERO_CONTROL;

      data_h_in_enable_int <= 1'b0;

    end else begin
      case (controller_h_in_fsm_int)
        STATE_STARTER_H_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            h_out_enable <= 1'b1;

            // Control Internal
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= 1'b0;

            // FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_L;
          end else begin
            // Control Outputs
            h_out_enable <= 1'b0;
          end

        end
        STATE_INPUT_H_IN_L: begin  // STEP 1

          if (h_in_enable == 1'b1) begin
            // Data Inputs
            vector_h_in_int[index_l_h_in_loop] <= h_in;

            // FSM Control
            controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
          end

          // Control Outputs
          h_out_enable <= 1'b0;

        end
        STATE_CLEAN_H_IN_L: begin  // STEP 2

          if (index_l_h_in_loop == size_l_in - ONE_CONTROL) begin
            // Control Outputs
            h_out_enable <= 1'b1;

            // Control Internal
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= 1'b1;

            // FSM Control
            controller_h_in_fsm_int <= STATE_STARTER_H_IN;
          end else if (index_l_h_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            h_out_enable <= 1'b1;

            // Control Internal
            index_l_h_in_loop <= index_l_h_in_loop + ONE_CONTROL;

            // FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_L;
          end

        end
        default: begin
          // FSM Control
          controller_h_in_fsm_int <= STATE_STARTER_H_IN;
        end
      endcase
    end
  end

  // OPS CONTROL

  // K(i;l;k)*r(t;i;k)
  // Sequence the first tensor matrix convolution state machine.
  always @(posedge clk or negedge rst) begin : p_first_tensor_matrix_convolution_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_first_tensor_matrix_convolution <= 1'b0;

      data_a_in_i_enable_first_tensor_matrix_convolution <= 1'b0;
      data_a_in_j_enable_first_tensor_matrix_convolution <= 1'b0;
      data_a_in_k_enable_first_tensor_matrix_convolution <= 1'b0;
      data_b_in_i_enable_first_tensor_matrix_convolution <= 1'b0;
      data_b_in_j_enable_first_tensor_matrix_convolution <= 1'b0;

      data_first_tensor_matrix_convolution_enable_int <= 1'b0;

      index_i_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
      index_j_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
      index_k_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

      index_i_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
      index_j_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

      // Data Internal
      size_a_i_in_first_tensor_matrix_convolution <= ZERO_CONTROL;
      size_a_j_in_first_tensor_matrix_convolution <= ZERO_CONTROL;
      size_a_k_in_first_tensor_matrix_convolution <= ZERO_CONTROL;
      size_b_i_in_first_tensor_matrix_convolution <= ZERO_CONTROL;
      size_b_j_in_first_tensor_matrix_convolution <= ZERO_CONTROL;

      data_a_in_first_tensor_matrix_convolution <= ZERO_DATA;
      data_b_in_first_tensor_matrix_convolution <= ZERO_DATA;

    end else begin
      case (first_tm_conv_state)
        STATE_STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION: begin  // STEP 0
          // Control Internal
          start_first_tensor_matrix_convolution <= 1'b0;

          data_a_in_i_enable_first_tensor_matrix_convolution <= 1'b0;
          data_a_in_j_enable_first_tensor_matrix_convolution <= 1'b0;
          data_a_in_k_enable_first_tensor_matrix_convolution <= 1'b0;
          data_b_in_i_enable_first_tensor_matrix_convolution <= 1'b0;
          data_b_in_j_enable_first_tensor_matrix_convolution <= 1'b0;

          // Data Internal
          data_a_in_first_tensor_matrix_convolution <= ZERO_DATA;
          data_b_in_first_tensor_matrix_convolution <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_first_tensor_matrix_convolution_enable_int <= 1'b0;

            // FSM Control
            first_tm_conv_state <= STATE_ENABLER_FIRST_TENSOR_MATRIX_CONVOLUTION;
          end

        end
        STATE_ENABLER_FIRST_TENSOR_MATRIX_CONVOLUTION: begin  // STEP 1

          if (data_k_in_enable_int == 1'b1 && data_r_in_enable_int == 1'b1) begin
            if (index_i_first_tensor_matrix_convolution_loop == ZERO_CONTROL &&
                index_j_first_tensor_matrix_convolution_loop == ZERO_CONTROL &&
                index_k_first_tensor_matrix_convolution_loop == ZERO_CONTROL) begin
              // Control Internal
              start_first_tensor_matrix_convolution <= 1'b1;

              index_i_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_j_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_k_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

              index_i_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_j_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

              // Data Inputs
              size_a_i_in_first_tensor_matrix_convolution <= size_r_in;
              size_a_j_in_first_tensor_matrix_convolution <= size_l_in;
              size_a_k_in_first_tensor_matrix_convolution <= size_w_in;
              size_b_i_in_first_tensor_matrix_convolution <= size_r_in;
              size_b_j_in_first_tensor_matrix_convolution <= size_w_in;
            end

            // FSM Control
            first_tm_conv_state <= STATE_OPERATION_FIRST_TENSOR_MATRIX_CONVOLUTION;
          end

        end
        STATE_OPERATION_FIRST_TENSOR_MATRIX_CONVOLUTION: begin  // STEP 2

          if (data_i_enable_first_tensor_matrix_convolution == 1'b1 && data_j_enable_first_tensor_matrix_convolution ==
              1'b1 && data_k_enable_first_tensor_matrix_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_first_tensor_matrix_convolution <= tensor_k_in_int[tensor_index(
              index_i_first_tensor_matrix_convolution_loop,
              index_j_first_tensor_matrix_convolution_loop,
              index_k_first_tensor_matrix_convolution_loop
            )];
            data_b_in_first_tensor_matrix_convolution <= matrix_r_in_int[matrix_index(
              index_i_first_tensor_matrix_convolution_loop, index_j_first_tensor_matrix_convolution_loop
            )];

            // Control Internal
            data_a_in_i_enable_first_tensor_matrix_convolution <= 1'b1;
            data_a_in_j_enable_first_tensor_matrix_convolution <= 1'b1;
            data_a_in_k_enable_first_tensor_matrix_convolution <= 1'b1;
            data_b_in_i_enable_first_tensor_matrix_convolution <= 1'b1;
            data_b_in_j_enable_first_tensor_matrix_convolution <= 1'b1;

            if ((index_i_first_tensor_matrix_convolution_loop == size_r_in - ONE_CONTROL) &&
                (index_j_first_tensor_matrix_convolution_loop == size_l_in - ONE_CONTROL) &&
                (index_k_first_tensor_matrix_convolution_loop == size_w_in - ONE_CONTROL)) begin
              index_i_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            end else if ((index_i_first_tensor_matrix_convolution_loop < size_r_in - ONE_CONTROL) &&
                         (index_j_first_tensor_matrix_convolution_loop == size_l_in - ONE_CONTROL) &&
                         (index_k_first_tensor_matrix_convolution_loop == size_w_in - ONE_CONTROL)) begin
              index_i_first_tensor_matrix_convolution_loop <= index_i_first_tensor_matrix_convolution_loop +
                ONE_CONTROL;
            end

            index_j_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

          end else if (data_j_enable_first_tensor_matrix_convolution == 1'b1 &&
                       data_k_enable_first_tensor_matrix_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_first_tensor_matrix_convolution <= tensor_k_in_int[tensor_index(
              index_i_first_tensor_matrix_convolution_loop,
              index_j_first_tensor_matrix_convolution_loop,
              index_k_first_tensor_matrix_convolution_loop
            )];
            data_b_in_first_tensor_matrix_convolution <= matrix_r_in_int[matrix_index(
              index_i_first_tensor_matrix_convolution_loop, index_j_first_tensor_matrix_convolution_loop
            )];

            // Control Internal
            data_a_in_j_enable_first_tensor_matrix_convolution <= 1'b1;
            data_a_in_k_enable_first_tensor_matrix_convolution <= 1'b1;
            data_b_in_j_enable_first_tensor_matrix_convolution <= 1'b1;

            if ((index_j_first_tensor_matrix_convolution_loop == size_l_in - ONE_CONTROL) &&
                (index_k_first_tensor_matrix_convolution_loop == size_w_in - ONE_CONTROL)) begin
              index_j_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            end else if ((index_j_first_tensor_matrix_convolution_loop < size_l_in - ONE_CONTROL) &&
                         (index_k_first_tensor_matrix_convolution_loop == size_w_in - ONE_CONTROL)) begin
              index_j_first_tensor_matrix_convolution_loop <= index_j_first_tensor_matrix_convolution_loop +
                ONE_CONTROL;
            end

            index_k_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

          end else if (data_k_enable_first_tensor_matrix_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_first_tensor_matrix_convolution <= tensor_k_in_int[tensor_index(
              index_i_first_tensor_matrix_convolution_loop,
              index_j_first_tensor_matrix_convolution_loop,
              index_k_first_tensor_matrix_convolution_loop
            )];

            // Control Internal
            data_a_in_k_enable_first_tensor_matrix_convolution <= 1'b1;

            if (index_k_first_tensor_matrix_convolution_loop < size_w_in - ONE_CONTROL) begin
              index_k_first_tensor_matrix_convolution_loop <= index_k_first_tensor_matrix_convolution_loop +
                ONE_CONTROL;
            end
          end else begin
            // Control Internal
            data_a_in_i_enable_first_tensor_matrix_convolution <= 1'b0;
            data_a_in_j_enable_first_tensor_matrix_convolution <= 1'b0;
            data_a_in_k_enable_first_tensor_matrix_convolution <= 1'b0;
            data_b_in_i_enable_first_tensor_matrix_convolution <= 1'b0;
            data_b_in_j_enable_first_tensor_matrix_convolution <= 1'b0;
          end

          if (data_out_i_enable_first_tensor_matrix_convolution == 1'b1 &&
              data_out_j_enable_first_tensor_matrix_convolution == 1'b1) begin
            // Data Internal
            matrix_one_operation_int[matrix_index(
              index_i_out_first_tensor_matrix_convolution_loop, index_j_out_first_tensor_matrix_convolution_loop
            )] <= data_out_first_tensor_matrix_convolution;

            // Control Internal
            if (index_i_out_first_tensor_matrix_convolution_loop == size_r_in - ONE_CONTROL) begin
              index_i_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            end else begin
              index_i_out_first_tensor_matrix_convolution_loop <= index_i_out_first_tensor_matrix_convolution_loop +
                ONE_CONTROL;
            end

            index_j_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

          end else if (data_out_j_enable_first_tensor_matrix_convolution == 1'b1) begin
            // Data Internal
            matrix_one_operation_int[matrix_index(
              index_i_out_first_tensor_matrix_convolution_loop, index_j_out_first_tensor_matrix_convolution_loop
            )] <= data_out_first_tensor_matrix_convolution;

            // Control Internal
            if (index_j_out_first_tensor_matrix_convolution_loop < size_w_in - ONE_CONTROL) begin
              index_j_out_first_tensor_matrix_convolution_loop <= index_j_out_first_tensor_matrix_convolution_loop +
                ONE_CONTROL;
            end
          end

          // Control Internal
          start_first_tensor_matrix_convolution <= 1'b0;

          if (ready_first_tensor_matrix_convolution == 1'b1) begin
            // Control Internal
            data_first_tensor_matrix_convolution_enable_int <= 1'b1;

            // FSM Control
            first_tm_conv_state <= STATE_STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION;
          end

        end
        default: begin
          // FSM Control
          first_tm_conv_state <= STATE_STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION;
        end
      endcase
    end
  end

  // Sequence the first vector summation state machine.
  always @(posedge clk or negedge rst) begin : p_first_vector_summation_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_first_vector_summation <= 1'b0;

      data_in_enable_first_vector_summation        <= 1'b0;
      data_in_length_enable_first_vector_summation <= 1'b0;

      data_first_vector_summation_enable_int <= 1'b0;

      index_length_first_vector_summation_loop <= ZERO_CONTROL;
      index_first_vector_summation_loop        <= ZERO_CONTROL;

      index_out_length_first_vector_summation_loop <= ZERO_CONTROL;

      // Data Internal
      length_in_first_vector_summation <= ZERO_CONTROL;
      size_in_first_vector_summation   <= ZERO_CONTROL;

      data_in_first_vector_summation <= ZERO_DATA;

    end else begin
      case (first_vector_sum_state)
        STATE_STARTER_FIRST_VECTOR_SUMMATION: begin  // STEP 0
          // Control Internal
          start_first_vector_summation <= 1'b0;

          data_in_enable_first_vector_summation        <= 1'b0;
          data_in_length_enable_first_vector_summation <= 1'b0;

          // Data Internal
          data_in_first_vector_summation <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_first_vector_summation_enable_int <= 1'b0;

            // FSM Control
            first_vector_sum_state <= STATE_ENABLER_FIRST_VECTOR_SUMMATION;
          end

        end
        STATE_ENABLER_FIRST_VECTOR_SUMMATION: begin  // STEP 1

          if (data_first_tensor_matrix_convolution_enable_int == 1'b1) begin
            if (index_length_first_vector_summation_loop == ZERO_CONTROL &&
                index_first_vector_summation_loop == ZERO_CONTROL) begin
              // Control Internal
              start_first_vector_summation <= 1'b1;

              index_length_first_vector_summation_loop <= ZERO_CONTROL;
              index_first_vector_summation_loop        <= ZERO_CONTROL;

              index_out_length_first_vector_summation_loop <= ZERO_CONTROL;

              // Data Inputs
              length_in_first_vector_summation <= size_l_in;
              size_in_first_vector_summation   <= size_r_in;
            end

            // FSM Control
            first_vector_sum_state <= STATE_OPERATION_FIRST_VECTOR_SUMMATION;
          end

        end
        STATE_OPERATION_FIRST_VECTOR_SUMMATION: begin  // STEP 2

          if (data_enable_first_vector_summation == 1'b1 && data_length_enable_first_vector_summation == 1'b1) begin
            // Data Inputs
            data_in_first_vector_summation <= matrix_one_operation_int[matrix_index(
              index_length_first_vector_summation_loop, index_first_vector_summation_loop
            )];

            // Control Internal
            data_in_enable_first_vector_summation        <= 1'b1;
            data_in_length_enable_first_vector_summation <= 1'b1;

            if ((index_length_first_vector_summation_loop == size_l_in - ONE_CONTROL) &&
                (index_first_vector_summation_loop == size_r_in - ONE_CONTROL)) begin
              index_length_first_vector_summation_loop <= ZERO_CONTROL;
            end else if ((index_length_first_vector_summation_loop < size_l_in - ONE_CONTROL) &&
                         (index_first_vector_summation_loop == size_r_in - ONE_CONTROL)) begin
              index_length_first_vector_summation_loop <= index_length_first_vector_summation_loop + ONE_CONTROL;
            end

            index_first_vector_summation_loop <= ZERO_CONTROL;

          end else if (data_length_enable_first_vector_summation == 1'b1) begin
            // Data Inputs
            data_in_first_vector_summation <= matrix_one_operation_int[matrix_index(
              index_length_first_vector_summation_loop, index_first_vector_summation_loop
            )];

            // Control Internal
            data_in_length_enable_first_vector_summation <= 1'b1;

            if (index_first_vector_summation_loop < size_r_in - ONE_CONTROL) begin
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
            if (index_out_length_first_vector_summation_loop == size_l_in - ONE_CONTROL) begin
              index_out_length_first_vector_summation_loop <= ZERO_CONTROL;
            end else begin
              index_out_length_first_vector_summation_loop <= index_out_length_first_vector_summation_loop +
                ONE_CONTROL;
            end
          end

          // Control Internal
          start_first_vector_summation <= 1'b0;

          if (ready_first_vector_summation == 1'b1) begin
            // Control Internal
            data_first_vector_summation_enable_int <= 1'b1;

            // FSM Control
            first_vector_sum_state <= STATE_STARTER_FIRST_VECTOR_SUMMATION;
          end

        end
        default: begin
          // FSM Control
          first_vector_sum_state <= STATE_STARTER_FIRST_VECTOR_SUMMATION;
        end
      endcase
    end
  end

  // W(l;x)*x(t;x)
  // Sequence the first matrix vector convolution state machine.
  always @(posedge clk or negedge rst) begin : p_first_matrix_vector_convolution_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_first_matrix_vector_convolution <= 1'b0;

      data_a_in_i_enable_first_matrix_vector_convolution <= 1'b0;
      data_a_in_j_enable_first_matrix_vector_convolution <= 1'b0;
      data_b_in_enable_first_matrix_vector_convolution   <= 1'b0;

      data_first_matrix_vector_convolution_enable_int <= 1'b0;

      index_i_first_matrix_vector_convolution_loop <= ZERO_CONTROL;
      index_j_first_matrix_vector_convolution_loop <= ZERO_CONTROL;

      index_i_out_first_matrix_vector_convolution_loop <= ZERO_CONTROL;

      // Data Internal
      size_a_i_in_first_matrix_vector_convolution <= ZERO_CONTROL;
      size_a_j_in_first_matrix_vector_convolution <= ZERO_CONTROL;
      size_b_in_first_matrix_vector_convolution   <= ZERO_CONTROL;

      data_a_in_first_matrix_vector_convolution <= ZERO_DATA;
      data_b_in_first_matrix_vector_convolution <= ZERO_DATA;

    end else begin
      case (first_mv_conv_state)
        STATE_STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION: begin  // STEP 0
          // Control Internal
          start_first_matrix_vector_convolution <= 1'b0;

          data_a_in_i_enable_first_matrix_vector_convolution <= 1'b0;
          data_a_in_j_enable_first_matrix_vector_convolution <= 1'b0;
          data_b_in_enable_first_matrix_vector_convolution   <= 1'b0;

          // Data Internal
          data_a_in_first_matrix_vector_convolution <= ZERO_DATA;
          data_b_in_first_matrix_vector_convolution <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_first_matrix_vector_convolution_enable_int <= 1'b0;

            // FSM Control
            first_mv_conv_state <= STATE_ENABLER_FIRST_MATRIX_VECTOR_CONVOLUTION;
          end

        end
        STATE_ENABLER_FIRST_MATRIX_VECTOR_CONVOLUTION: begin  // STEP 1

          if (data_w_in_enable_int == 1'b1 && data_x_in_enable_int == 1'b1) begin
            if (index_i_first_matrix_vector_convolution_loop == ZERO_CONTROL &&
                index_j_first_matrix_vector_convolution_loop == ZERO_CONTROL) begin
              // Control Internal
              start_first_matrix_vector_convolution <= 1'b1;

              index_i_first_matrix_vector_convolution_loop <= ZERO_CONTROL;
              index_j_first_matrix_vector_convolution_loop <= ZERO_CONTROL;

              index_i_out_first_matrix_vector_convolution_loop <= ZERO_CONTROL;

              // Data Inputs
              size_a_i_in_first_matrix_vector_convolution <= size_l_in;
              size_a_j_in_first_matrix_vector_convolution <= size_x_in;
              size_b_in_first_matrix_vector_convolution   <= size_x_in;
            end

            // FSM Control
            first_mv_conv_state <= STATE_OPERATION_FIRST_MATRIX_VECTOR_CONVOLUTION;
          end

        end
        STATE_OPERATION_FIRST_MATRIX_VECTOR_CONVOLUTION: begin  // STEP 2

          if (data_i_enable_first_matrix_vector_convolution == 1'b1 &&
              data_j_enable_first_matrix_vector_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_first_matrix_vector_convolution <= matrix_w_in_int[matrix_index(
              index_i_first_matrix_vector_convolution_loop, index_j_first_matrix_vector_convolution_loop
            )];
            data_b_in_first_matrix_vector_convolution <= vector_x_in_int[index_i_first_matrix_vector_convolution_loop];

            // Control Internal
            data_a_in_i_enable_first_matrix_vector_convolution <= 1'b1;
            data_a_in_j_enable_first_matrix_vector_convolution <= 1'b1;
            data_b_in_enable_first_matrix_vector_convolution   <= 1'b1;

            if ((index_i_first_matrix_vector_convolution_loop == size_l_in - ONE_CONTROL) &&
                (index_j_first_matrix_vector_convolution_loop == size_x_in - ONE_CONTROL)) begin
              index_i_first_matrix_vector_convolution_loop <= ZERO_CONTROL;
            end else if ((index_i_first_matrix_vector_convolution_loop < size_l_in - ONE_CONTROL) &&
                         (index_j_first_matrix_vector_convolution_loop == size_x_in - ONE_CONTROL)) begin
              index_i_first_matrix_vector_convolution_loop <= index_i_first_matrix_vector_convolution_loop +
                ONE_CONTROL;
            end

            index_j_first_matrix_vector_convolution_loop <= ZERO_CONTROL;

          end else if (data_j_enable_first_matrix_vector_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_first_matrix_vector_convolution <= matrix_w_in_int[matrix_index(
              index_i_first_matrix_vector_convolution_loop, index_j_first_matrix_vector_convolution_loop
            )];

            // Control Internal
            data_a_in_j_enable_first_matrix_vector_convolution <= 1'b1;

            if (index_j_first_matrix_vector_convolution_loop < size_x_in - ONE_CONTROL) begin
              index_j_first_matrix_vector_convolution_loop <= index_j_first_matrix_vector_convolution_loop +
                ONE_CONTROL;
            end
          end else begin
            // Control Internal
            data_a_in_i_enable_first_matrix_vector_convolution <= 1'b0;
            data_a_in_j_enable_first_matrix_vector_convolution <= 1'b0;
            data_b_in_enable_first_matrix_vector_convolution   <= 1'b0;
          end

          if (data_out_enable_first_matrix_vector_convolution == 1'b1) begin
            // Data Internal
            vector_two_operation_int[index_i_out_first_matrix_vector_convolution_loop] <=
              data_out_first_matrix_vector_convolution;

            // Control Internal
            if (index_i_out_first_matrix_vector_convolution_loop == size_l_in - ONE_CONTROL) begin
              index_i_out_first_matrix_vector_convolution_loop <= ZERO_CONTROL;
            end else begin
              index_i_out_first_matrix_vector_convolution_loop <= index_i_out_first_matrix_vector_convolution_loop +
                ONE_CONTROL;
            end
          end

          // Control Internal
          start_first_matrix_vector_convolution <= 1'b0;

          if (ready_first_matrix_vector_convolution == 1'b1) begin
            // Control Internal
            data_first_matrix_vector_convolution_enable_int <= 1'b1;

            // FSM Control
            first_mv_conv_state <= STATE_STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION;
          end

        end
        default: begin
          // FSM Control
          first_mv_conv_state <= STATE_STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION;
        end
      endcase
    end
  end

  // Sequence the first vector float adder state machine.
  always @(posedge clk or negedge rst) begin : p_first_vector_float_adder_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_first_vector_float_adder <= 1'b0;

      data_a_in_enable_first_vector_float_adder <= 1'b0;
      data_b_in_enable_first_vector_float_adder <= 1'b0;

      data_first_vector_float_adder_enable_int <= 1'b0;

      index_first_vector_float_adder_loop <= ZERO_CONTROL;

      // Data Internal
      operation_first_vector_float_adder <= 1'b0;

      size_in_first_vector_float_adder <= ZERO_CONTROL;

      data_a_in_first_vector_float_adder <= ZERO_DATA;
      data_b_in_first_vector_float_adder <= ZERO_DATA;

    end else begin
      case (first_vector_adder_state)
        STATE_STARTER_FIRST_VECTOR_FLOAT_ADDER: begin  // STEP 0
          // Control Internal
          start_first_vector_float_adder <= 1'b0;

          data_a_in_enable_first_vector_float_adder <= 1'b0;
          data_b_in_enable_first_vector_float_adder <= 1'b0;

          if (ready_first_vector_float_adder == 1'b1) begin
            data_first_vector_float_adder_enable_int <= 1'b1;
          end

          // Data Internal
          data_a_in_first_vector_float_adder <= ZERO_DATA;
          data_b_in_first_vector_float_adder <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_first_vector_float_adder_enable_int <= 1'b0;

            // FSM Control
            first_vector_adder_state <= STATE_ENABLER_FIRST_VECTOR_FLOAT_ADDER;
          end

        end
        STATE_ENABLER_FIRST_VECTOR_FLOAT_ADDER: begin  // STEP 1

          if (data_first_vector_summation_enable_int == 1'b1 &&
              data_first_matrix_vector_convolution_enable_int == 1'b1) begin
            if (index_first_vector_float_adder_loop == ZERO_CONTROL) begin
              // Control Internal
              start_first_vector_float_adder <= 1'b1;

              index_first_vector_float_adder_loop <= ZERO_CONTROL;

              // Data Inputs
              operation_first_vector_float_adder <= 1'b0;

              size_in_first_vector_float_adder <= size_l_in;
            end

            // FSM Control
            first_vector_adder_state <= STATE_OPERATION_FIRST_VECTOR_FLOAT_ADDER;
          end

        end
        STATE_OPERATION_FIRST_VECTOR_FLOAT_ADDER: begin  // STEP 2

          if (data_out_enable_first_vector_float_adder == 1'b1) begin
            if (index_first_vector_float_adder_loop == size_l_in - ONE_CONTROL) begin
              // Data Inputs
              data_a_in_first_vector_float_adder <= vector_one_operation_int[index_first_vector_float_adder_loop];
              data_b_in_first_vector_float_adder <= vector_two_operation_int[index_first_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_first_vector_float_adder <= 1'b1;
              data_b_in_enable_first_vector_float_adder <= 1'b1;

              index_first_vector_float_adder_loop <= ZERO_CONTROL;

              // FSM Control
              first_vector_adder_state <= STATE_STARTER_FIRST_VECTOR_FLOAT_ADDER;
            end else begin
              // Data Inputs
              data_a_in_first_vector_float_adder <= vector_one_operation_int[index_first_vector_float_adder_loop];
              data_b_in_first_vector_float_adder <= vector_two_operation_int[index_first_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_first_vector_float_adder <= 1'b1;
              data_b_in_enable_first_vector_float_adder <= 1'b1;

              index_first_vector_float_adder_loop <= index_first_vector_float_adder_loop + ONE_CONTROL;
            end

            // Data Internal
            vector_three_operation_int[index_first_vector_float_adder_loop] <= data_out_first_vector_float_adder;
          end else begin
            // Control Internal
            start_first_vector_float_adder <= 1'b0;

            data_a_in_enable_first_vector_float_adder <= 1'b0;
            data_b_in_enable_first_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          first_vector_adder_state <= STATE_STARTER_FIRST_VECTOR_FLOAT_ADDER;
        end
      endcase
    end
  end

  // V(l;s)*xi(t;s)
  // Sequence the second matrix vector convolution state machine.
  always @(posedge clk or negedge rst) begin : p_second_matrix_vector_convolution_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_second_matrix_vector_convolution <= 1'b0;

      data_a_in_i_enable_second_matrix_vector_convolution <= 1'b0;
      data_a_in_j_enable_second_matrix_vector_convolution <= 1'b0;
      data_b_in_enable_second_matrix_vector_convolution   <= 1'b0;

      data_second_matrix_vector_convolution_enable_int <= 1'b0;

      index_i_second_matrix_vector_convolution_loop <= ZERO_CONTROL;
      index_j_second_matrix_vector_convolution_loop <= ZERO_CONTROL;

      index_i_out_second_matrix_vector_convolution_loop <= ZERO_CONTROL;

      // Data Internal
      size_a_i_in_second_matrix_vector_convolution <= ZERO_CONTROL;
      size_a_j_in_second_matrix_vector_convolution <= ZERO_CONTROL;
      size_b_in_second_matrix_vector_convolution   <= ZERO_CONTROL;

      data_a_in_second_matrix_vector_convolution <= ZERO_DATA;
      data_b_in_second_matrix_vector_convolution <= ZERO_DATA;

    end else begin
      case (second_mv_conv_state)
        STATE_STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION: begin  // STEP 0
          // Control Internal
          start_second_matrix_vector_convolution <= 1'b0;

          data_a_in_i_enable_second_matrix_vector_convolution <= 1'b0;
          data_a_in_j_enable_second_matrix_vector_convolution <= 1'b0;
          data_b_in_enable_second_matrix_vector_convolution   <= 1'b0;

          // Data Internal
          data_a_in_second_matrix_vector_convolution <= ZERO_DATA;
          data_b_in_second_matrix_vector_convolution <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_second_matrix_vector_convolution_enable_int <= 1'b0;

            // FSM Control
            second_mv_conv_state <= STATE_ENABLER_SECOND_MATRIX_VECTOR_CONVOLUTION;
          end

        end
        STATE_ENABLER_SECOND_MATRIX_VECTOR_CONVOLUTION: begin  // STEP 1

          if (data_v_in_enable_int == 1'b1 && data_xi_in_enable_int == 1'b1) begin
            if (index_i_second_matrix_vector_convolution_loop == ZERO_CONTROL &&
                index_j_second_matrix_vector_convolution_loop == ZERO_CONTROL) begin
              // Control Internal
              start_second_matrix_vector_convolution <= 1'b1;

              index_i_second_matrix_vector_convolution_loop <= ZERO_CONTROL;
              index_j_second_matrix_vector_convolution_loop <= ZERO_CONTROL;

              index_i_out_second_matrix_vector_convolution_loop <= ZERO_CONTROL;

              // Data Inputs
              size_a_i_in_second_matrix_vector_convolution <= size_l_in;
              size_a_j_in_second_matrix_vector_convolution <= size_s_in;
              size_b_in_second_matrix_vector_convolution   <= size_s_in;
            end

            // FSM Control
            second_mv_conv_state <= STATE_OPERATION_SECOND_MATRIX_VECTOR_CONVOLUTION;
          end

        end
        STATE_OPERATION_SECOND_MATRIX_VECTOR_CONVOLUTION: begin  // STEP 2

          if (data_i_enable_second_matrix_vector_convolution == 1'b1 &&
              data_j_enable_second_matrix_vector_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_second_matrix_vector_convolution <= matrix_v_in_int[matrix_index(
              index_i_second_matrix_vector_convolution_loop, index_j_second_matrix_vector_convolution_loop
            )];
            data_b_in_second_matrix_vector_convolution <=
              vector_xi_in_int[index_i_second_matrix_vector_convolution_loop];

            // Control Internal
            data_a_in_i_enable_second_matrix_vector_convolution <= 1'b1;
            data_a_in_j_enable_second_matrix_vector_convolution <= 1'b1;
            data_b_in_enable_second_matrix_vector_convolution   <= 1'b1;

            if ((index_i_second_matrix_vector_convolution_loop == size_l_in - ONE_CONTROL) &&
                (index_j_second_matrix_vector_convolution_loop == size_s_in - ONE_CONTROL)) begin
              index_i_second_matrix_vector_convolution_loop <= ZERO_CONTROL;
            end else if ((index_i_second_matrix_vector_convolution_loop < size_l_in - ONE_CONTROL) &&
                         (index_j_second_matrix_vector_convolution_loop == size_s_in - ONE_CONTROL)) begin
              index_i_second_matrix_vector_convolution_loop <= index_i_second_matrix_vector_convolution_loop +
                ONE_CONTROL;
            end

            index_j_second_matrix_vector_convolution_loop <= ZERO_CONTROL;

          end else if (data_j_enable_second_matrix_vector_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_second_matrix_vector_convolution <= matrix_v_in_int[matrix_index(
              index_i_second_matrix_vector_convolution_loop, index_j_second_matrix_vector_convolution_loop
            )];

            // Control Internal
            data_a_in_j_enable_second_matrix_vector_convolution <= 1'b1;

            if (index_j_second_matrix_vector_convolution_loop < size_s_in - ONE_CONTROL) begin
              index_j_second_matrix_vector_convolution_loop <= index_j_second_matrix_vector_convolution_loop +
                ONE_CONTROL;
            end
          end else begin
            // Control Internal
            data_a_in_i_enable_second_matrix_vector_convolution <= 1'b0;
            data_a_in_j_enable_second_matrix_vector_convolution <= 1'b0;
            data_b_in_enable_second_matrix_vector_convolution   <= 1'b0;
          end

          if (data_out_enable_second_matrix_vector_convolution == 1'b1) begin
            // Data Internal
            vector_four_operation_int[index_i_out_second_matrix_vector_convolution_loop] <=
              data_out_second_matrix_vector_convolution;

            // Control Internal
            if (index_i_out_second_matrix_vector_convolution_loop == size_l_in - ONE_CONTROL) begin
              index_i_out_second_matrix_vector_convolution_loop <= ZERO_CONTROL;
            end else begin
              index_i_out_second_matrix_vector_convolution_loop <= index_i_out_second_matrix_vector_convolution_loop +
                ONE_CONTROL;
            end
          end

          // Control Internal
          start_second_matrix_vector_convolution <= 1'b0;

          if (ready_second_matrix_vector_convolution == 1'b1) begin
            // Control Internal
            data_second_matrix_vector_convolution_enable_int <= 1'b1;

            // FSM Control
            second_mv_conv_state <= STATE_STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION;
          end

        end
        default: begin
          // FSM Control
          second_mv_conv_state <= STATE_STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION;
        end
      endcase
    end
  end

  // Sequence the second vector float adder state machine.
  always @(posedge clk or negedge rst) begin : p_second_vector_float_adder_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_second_vector_float_adder <= 1'b0;

      data_a_in_enable_second_vector_float_adder <= 1'b0;
      data_b_in_enable_second_vector_float_adder <= 1'b0;

      data_second_vector_float_adder_enable_int <= 1'b0;

      index_second_vector_float_adder_loop <= ZERO_CONTROL;

      // Data Internal
      operation_second_vector_float_adder <= 1'b0;

      size_in_second_vector_float_adder <= ZERO_CONTROL;

      data_a_in_second_vector_float_adder <= ZERO_DATA;
      data_b_in_second_vector_float_adder <= ZERO_DATA;

    end else begin
      case (second_vector_adder_state)
        STATE_STARTER_SECOND_VECTOR_FLOAT_ADDER: begin  // STEP 0
          // Control Internal
          start_second_vector_float_adder <= 1'b0;

          data_a_in_enable_second_vector_float_adder <= 1'b0;
          data_b_in_enable_second_vector_float_adder <= 1'b0;

          if (ready_second_vector_float_adder == 1'b1) begin
            data_second_vector_float_adder_enable_int <= 1'b1;
          end

          // Data Internal
          data_a_in_second_vector_float_adder <= ZERO_DATA;
          data_b_in_second_vector_float_adder <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_second_vector_float_adder_enable_int <= 1'b0;

            // FSM Control
            second_vector_adder_state <= STATE_ENABLER_SECOND_VECTOR_FLOAT_ADDER;
          end

        end
        STATE_ENABLER_SECOND_VECTOR_FLOAT_ADDER: begin  // STEP 1

          if (data_first_vector_float_adder_enable_int == 1'b1 &&
              data_second_matrix_vector_convolution_enable_int == 1'b1) begin
            if (index_second_vector_float_adder_loop == ZERO_CONTROL) begin
              // Control Internal
              start_second_vector_float_adder <= 1'b1;

              index_second_vector_float_adder_loop <= ZERO_CONTROL;

              // Data Inputs
              operation_second_vector_float_adder <= 1'b0;

              size_in_second_vector_float_adder <= size_l_in;
            end

            // FSM Control
            second_vector_adder_state <= STATE_OPERATION_SECOND_VECTOR_FLOAT_ADDER;
          end

        end
        STATE_OPERATION_SECOND_VECTOR_FLOAT_ADDER: begin  // STEP 2

          if (data_out_enable_second_vector_float_adder == 1'b1) begin
            if (index_second_vector_float_adder_loop == size_l_in - ONE_CONTROL) begin
              // Data Inputs
              data_a_in_second_vector_float_adder <= vector_three_operation_int[index_second_vector_float_adder_loop];
              data_b_in_second_vector_float_adder <= vector_four_operation_int[index_second_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_second_vector_float_adder <= 1'b1;
              data_b_in_enable_second_vector_float_adder <= 1'b1;

              index_second_vector_float_adder_loop <= ZERO_CONTROL;

              // FSM Control
              second_vector_adder_state <= STATE_STARTER_SECOND_VECTOR_FLOAT_ADDER;
            end else begin
              // Data Inputs
              data_a_in_second_vector_float_adder <= vector_three_operation_int[index_second_vector_float_adder_loop];
              data_b_in_second_vector_float_adder <= vector_four_operation_int[index_second_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_second_vector_float_adder <= 1'b1;
              data_b_in_enable_second_vector_float_adder <= 1'b1;

              index_second_vector_float_adder_loop <= index_second_vector_float_adder_loop + ONE_CONTROL;
            end

            // Data Internal
            vector_five_operation_int[index_second_vector_float_adder_loop] <= data_out_second_vector_float_adder;
          end else begin
            // Control Internal
            start_second_vector_float_adder <= 1'b0;

            data_a_in_enable_second_vector_float_adder <= 1'b0;
            data_b_in_enable_second_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          second_vector_adder_state <= STATE_STARTER_SECOND_VECTOR_FLOAT_ADDER;
        end
      endcase
    end
  end

  // D(i;l;m)*rho(t;i;m)
  // Sequence the second tensor matrix convolution state machine.
  always @(posedge clk or negedge rst) begin : p_second_tensor_matrix_convolution_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_second_tensor_matrix_convolution <= 1'b0;

      data_a_in_i_enable_second_tensor_matrix_convolution <= 1'b0;
      data_a_in_j_enable_second_tensor_matrix_convolution <= 1'b0;
      data_a_in_k_enable_second_tensor_matrix_convolution <= 1'b0;
      data_b_in_i_enable_second_tensor_matrix_convolution <= 1'b0;
      data_b_in_j_enable_second_tensor_matrix_convolution <= 1'b0;

      data_second_tensor_matrix_convolution_enable_int <= 1'b0;

      index_i_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
      index_j_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
      index_k_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

      index_i_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
      index_j_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

      // Data Internal
      size_a_i_in_second_tensor_matrix_convolution <= ZERO_CONTROL;
      size_a_j_in_second_tensor_matrix_convolution <= ZERO_CONTROL;
      size_a_k_in_second_tensor_matrix_convolution <= ZERO_CONTROL;
      size_b_i_in_second_tensor_matrix_convolution <= ZERO_CONTROL;
      size_b_j_in_second_tensor_matrix_convolution <= ZERO_CONTROL;

      data_a_in_second_tensor_matrix_convolution <= ZERO_DATA;
      data_b_in_second_tensor_matrix_convolution <= ZERO_DATA;

    end else begin
      case (second_tm_conv_state)
        STATE_STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION: begin  // STEP 0
          // Control Internal
          start_second_tensor_matrix_convolution <= 1'b0;

          data_a_in_i_enable_second_tensor_matrix_convolution <= 1'b0;
          data_a_in_j_enable_second_tensor_matrix_convolution <= 1'b0;
          data_a_in_k_enable_second_tensor_matrix_convolution <= 1'b0;
          data_b_in_i_enable_second_tensor_matrix_convolution <= 1'b0;
          data_b_in_j_enable_second_tensor_matrix_convolution <= 1'b0;

          // Data Internal
          data_a_in_second_tensor_matrix_convolution <= ZERO_DATA;
          data_b_in_second_tensor_matrix_convolution <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_second_tensor_matrix_convolution_enable_int <= 1'b0;

            // FSM Control
            second_tm_conv_state <= STATE_ENABLER_SECOND_TENSOR_MATRIX_CONVOLUTION;
          end

        end
        STATE_ENABLER_SECOND_TENSOR_MATRIX_CONVOLUTION: begin  // STEP 1

          if (data_d_in_enable_int == 1'b1 && data_rho_in_enable_int == 1'b1) begin
            if (index_i_second_tensor_matrix_convolution_loop == ZERO_CONTROL &&
                index_j_second_tensor_matrix_convolution_loop == ZERO_CONTROL &&
                index_k_second_tensor_matrix_convolution_loop == ZERO_CONTROL) begin
              // Control Internal
              start_second_tensor_matrix_convolution <= 1'b1;

              index_i_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_j_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_k_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

              index_i_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_j_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

              // Data Inputs
              size_a_i_in_second_tensor_matrix_convolution <= size_r_in;
              size_a_j_in_second_tensor_matrix_convolution <= size_l_in;
              size_a_k_in_second_tensor_matrix_convolution <= size_m_in;
              size_b_i_in_second_tensor_matrix_convolution <= size_r_in;
              size_b_j_in_second_tensor_matrix_convolution <= size_m_in;
            end

            // FSM Control
            second_tm_conv_state <= STATE_OPERATION_SECOND_TENSOR_MATRIX_CONVOLUTION;
          end

        end
        STATE_OPERATION_SECOND_TENSOR_MATRIX_CONVOLUTION: begin  // STEP 2

          if (data_i_enable_second_tensor_matrix_convolution == 1'b1 && data_j_enable_second_tensor_matrix_convolution
              == 1'b1 && data_k_enable_second_tensor_matrix_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_second_tensor_matrix_convolution <= tensor_d_in_int[tensor_index(
              index_i_second_tensor_matrix_convolution_loop,
              index_j_second_tensor_matrix_convolution_loop,
              index_k_second_tensor_matrix_convolution_loop
            )];
            data_b_in_second_tensor_matrix_convolution <= matrix_rho_in_int[matrix_index(
              index_i_second_tensor_matrix_convolution_loop, index_j_second_tensor_matrix_convolution_loop
            )];

            // Control Internal
            data_a_in_i_enable_second_tensor_matrix_convolution <= 1'b1;
            data_a_in_j_enable_second_tensor_matrix_convolution <= 1'b1;
            data_a_in_k_enable_second_tensor_matrix_convolution <= 1'b1;
            data_b_in_i_enable_second_tensor_matrix_convolution <= 1'b1;
            data_b_in_j_enable_second_tensor_matrix_convolution <= 1'b1;

            if ((index_i_second_tensor_matrix_convolution_loop == size_r_in - ONE_CONTROL) &&
                (index_j_second_tensor_matrix_convolution_loop == size_l_in - ONE_CONTROL) &&
                (index_k_second_tensor_matrix_convolution_loop == size_m_in - ONE_CONTROL)) begin
              index_i_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            end else if ((index_i_second_tensor_matrix_convolution_loop < size_r_in - ONE_CONTROL) &&
                         (index_j_second_tensor_matrix_convolution_loop == size_l_in - ONE_CONTROL) &&
                         (index_k_second_tensor_matrix_convolution_loop == size_m_in - ONE_CONTROL)) begin
              index_i_second_tensor_matrix_convolution_loop <= index_i_second_tensor_matrix_convolution_loop +
                ONE_CONTROL;
            end

            index_j_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

          end else if (data_j_enable_second_tensor_matrix_convolution == 1'b1 &&
                       data_k_enable_second_tensor_matrix_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_second_tensor_matrix_convolution <= tensor_d_in_int[tensor_index(
              index_i_second_tensor_matrix_convolution_loop,
              index_j_second_tensor_matrix_convolution_loop,
              index_k_second_tensor_matrix_convolution_loop
            )];
            data_b_in_second_tensor_matrix_convolution <= matrix_rho_in_int[matrix_index(
              index_i_second_tensor_matrix_convolution_loop, index_j_second_tensor_matrix_convolution_loop
            )];

            // Control Internal
            data_a_in_j_enable_second_tensor_matrix_convolution <= 1'b1;
            data_a_in_k_enable_second_tensor_matrix_convolution <= 1'b1;
            data_b_in_j_enable_second_tensor_matrix_convolution <= 1'b1;

            if ((index_j_second_tensor_matrix_convolution_loop == size_l_in - ONE_CONTROL) &&
                (index_k_second_tensor_matrix_convolution_loop == size_m_in - ONE_CONTROL)) begin
              index_j_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            end else if ((index_j_second_tensor_matrix_convolution_loop < size_l_in - ONE_CONTROL) &&
                         (index_k_second_tensor_matrix_convolution_loop == size_m_in - ONE_CONTROL)) begin
              index_j_second_tensor_matrix_convolution_loop <= index_j_second_tensor_matrix_convolution_loop +
                ONE_CONTROL;
            end

            index_k_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

          end else if (data_k_enable_second_tensor_matrix_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_second_tensor_matrix_convolution <= tensor_d_in_int[tensor_index(
              index_i_second_tensor_matrix_convolution_loop,
              index_j_second_tensor_matrix_convolution_loop,
              index_k_second_tensor_matrix_convolution_loop
            )];

            // Control Internal
            data_a_in_k_enable_second_tensor_matrix_convolution <= 1'b1;

            if (index_k_second_tensor_matrix_convolution_loop < size_m_in - ONE_CONTROL) begin
              index_k_second_tensor_matrix_convolution_loop <= index_k_second_tensor_matrix_convolution_loop +
                ONE_CONTROL;
            end
          end else begin
            // Control Internal
            data_a_in_i_enable_second_tensor_matrix_convolution <= 1'b0;
            data_a_in_j_enable_second_tensor_matrix_convolution <= 1'b0;
            data_a_in_k_enable_second_tensor_matrix_convolution <= 1'b0;
            data_b_in_i_enable_second_tensor_matrix_convolution <= 1'b0;
            data_b_in_j_enable_second_tensor_matrix_convolution <= 1'b0;
          end

          if (data_out_i_enable_second_tensor_matrix_convolution == 1'b1 &&
              data_out_j_enable_second_tensor_matrix_convolution == 1'b1) begin
            // Data Internal
            matrix_two_operation_int[matrix_index(
              index_i_out_second_tensor_matrix_convolution_loop, index_j_out_second_tensor_matrix_convolution_loop
            )] <= data_out_second_tensor_matrix_convolution;

            // Control Internal
            if (index_i_out_second_tensor_matrix_convolution_loop == size_r_in - ONE_CONTROL) begin
              index_i_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            end else begin
              index_i_out_second_tensor_matrix_convolution_loop <= index_i_out_second_tensor_matrix_convolution_loop +
                ONE_CONTROL;
            end

            index_j_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

          end else if (data_out_j_enable_second_tensor_matrix_convolution == 1'b1) begin
            // Data Internal
            matrix_two_operation_int[matrix_index(
              index_i_out_second_tensor_matrix_convolution_loop, index_j_out_second_tensor_matrix_convolution_loop
            )] <= data_out_second_tensor_matrix_convolution;

            // Control Internal
            if (index_j_out_second_tensor_matrix_convolution_loop < size_m_in - ONE_CONTROL) begin
              index_j_out_second_tensor_matrix_convolution_loop <= index_j_out_second_tensor_matrix_convolution_loop +
                ONE_CONTROL;
            end
          end

          // Control Internal
          start_second_tensor_matrix_convolution <= 1'b0;

          if (ready_second_tensor_matrix_convolution == 1'b1) begin
            // Control Internal
            data_second_tensor_matrix_convolution_enable_int <= 1'b1;

            // FSM Control
            second_tm_conv_state <= STATE_STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION;
          end

        end
        default: begin
          // FSM Control
          second_tm_conv_state <= STATE_STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION;
        end
      endcase
    end
  end

  // Sequence the second vector summation state machine.
  always @(posedge clk or negedge rst) begin : p_second_vector_summation_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_second_vector_summation <= 1'b0;

      data_in_enable_second_vector_summation        <= 1'b0;
      data_in_length_enable_second_vector_summation <= 1'b0;

      data_second_vector_summation_enable_int <= 1'b0;

      index_length_second_vector_summation_loop <= ZERO_CONTROL;
      index_second_vector_summation_loop        <= ZERO_CONTROL;

      index_out_length_second_vector_summation_loop <= ZERO_CONTROL;

      // Data Internal
      length_in_second_vector_summation <= ZERO_CONTROL;
      size_in_second_vector_summation   <= ZERO_CONTROL;

      data_in_second_vector_summation <= ZERO_DATA;

    end else begin
      case (second_vector_sum_state)
        STATE_STARTER_SECOND_VECTOR_SUMMATION: begin  // STEP 0
          // Control Internal
          start_second_vector_summation <= 1'b0;

          data_in_enable_second_vector_summation        <= 1'b0;
          data_in_length_enable_second_vector_summation <= 1'b0;

          // Data Internal
          data_in_second_vector_summation <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_second_vector_summation_enable_int <= 1'b0;

            // FSM Control
            second_vector_sum_state <= STATE_ENABLER_SECOND_VECTOR_SUMMATION;
          end

        end
        STATE_ENABLER_SECOND_VECTOR_SUMMATION: begin  // STEP 1

          if (data_second_tensor_matrix_convolution_enable_int == 1'b1) begin
            if (index_length_second_vector_summation_loop == ZERO_CONTROL &&
                index_second_vector_summation_loop == ZERO_CONTROL) begin
              // Control Internal
              start_second_vector_summation <= 1'b1;

              index_length_second_vector_summation_loop <= ZERO_CONTROL;
              index_second_vector_summation_loop        <= ZERO_CONTROL;

              index_out_length_second_vector_summation_loop <= ZERO_CONTROL;

              // Data Inputs
              length_in_second_vector_summation <= size_l_in;
              size_in_second_vector_summation   <= size_r_in;
            end

            // FSM Control
            second_vector_sum_state <= STATE_OPERATION_SECOND_VECTOR_SUMMATION;
          end

        end
        STATE_OPERATION_SECOND_VECTOR_SUMMATION: begin  // STEP 2

          if (data_enable_second_vector_summation == 1'b1 && data_length_enable_second_vector_summation == 1'b1) begin
            // Data Inputs
            data_in_second_vector_summation <= matrix_two_operation_int[matrix_index(
              index_length_second_vector_summation_loop, index_second_vector_summation_loop
            )];

            // Control Internal
            data_in_enable_second_vector_summation        <= 1'b1;
            data_in_length_enable_second_vector_summation <= 1'b1;

            if ((index_length_second_vector_summation_loop == size_l_in - ONE_CONTROL) &&
                (index_second_vector_summation_loop == size_r_in - ONE_CONTROL)) begin
              index_length_second_vector_summation_loop <= ZERO_CONTROL;
            end else if ((index_length_second_vector_summation_loop < size_l_in - ONE_CONTROL) &&
                         (index_second_vector_summation_loop == size_r_in - ONE_CONTROL)) begin
              index_length_second_vector_summation_loop <= index_length_second_vector_summation_loop + ONE_CONTROL;
            end

            index_second_vector_summation_loop <= ZERO_CONTROL;

          end else if (data_length_enable_second_vector_summation == 1'b1) begin
            // Data Inputs
            data_in_second_vector_summation <= matrix_two_operation_int[matrix_index(
              index_length_second_vector_summation_loop, index_second_vector_summation_loop
            )];

            // Control Internal
            data_in_length_enable_second_vector_summation <= 1'b1;

            if (index_second_vector_summation_loop < size_r_in - ONE_CONTROL) begin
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
            if (index_out_length_second_vector_summation_loop == size_l_in - ONE_CONTROL) begin
              index_out_length_second_vector_summation_loop <= ZERO_CONTROL;
            end else begin
              index_out_length_second_vector_summation_loop <= index_out_length_second_vector_summation_loop +
                ONE_CONTROL;
            end
          end

          // Control Internal
          start_second_vector_summation <= 1'b0;

          if (ready_second_vector_summation == 1'b1) begin
            // Control Internal
            data_second_vector_summation_enable_int <= 1'b1;

            // FSM Control
            second_vector_sum_state <= STATE_STARTER_SECOND_VECTOR_SUMMATION;
          end

        end
        default: begin
          // FSM Control
          second_vector_sum_state <= STATE_STARTER_SECOND_VECTOR_SUMMATION;
        end
      endcase
    end
  end

  // b(l)
  // Sequence the third vector float adder state machine.
  always @(posedge clk or negedge rst) begin : p_third_vector_float_adder_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_third_vector_float_adder <= 1'b0;

      data_a_in_enable_third_vector_float_adder <= 1'b0;
      data_b_in_enable_third_vector_float_adder <= 1'b0;

      data_third_vector_float_adder_enable_int <= 1'b0;

      index_third_vector_float_adder_loop <= ZERO_CONTROL;

      // Data Internal
      operation_third_vector_float_adder <= 1'b0;

      size_in_third_vector_float_adder <= ZERO_CONTROL;

      data_a_in_third_vector_float_adder <= ZERO_DATA;
      data_b_in_third_vector_float_adder <= ZERO_DATA;

    end else begin
      case (third_vector_adder_state)
        STATE_STARTER_THIRD_VECTOR_FLOAT_ADDER: begin  // STEP 0
          // Control Internal
          start_third_vector_float_adder <= 1'b0;

          data_a_in_enable_third_vector_float_adder <= 1'b0;
          data_b_in_enable_third_vector_float_adder <= 1'b0;

          if (ready_third_vector_float_adder == 1'b1) begin
            data_third_vector_float_adder_enable_int <= 1'b1;
          end

          // Data Internal
          data_a_in_third_vector_float_adder <= ZERO_DATA;
          data_b_in_third_vector_float_adder <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_third_vector_float_adder_enable_int <= 1'b0;

            // FSM Control
            third_vector_adder_state <= STATE_ENABLER_THIRD_VECTOR_FLOAT_ADDER;
          end

        end
        STATE_ENABLER_THIRD_VECTOR_FLOAT_ADDER: begin  // STEP 1

          if (data_second_vector_float_adder_enable_int == 1'b1 &&
              data_second_vector_summation_enable_int == 1'b1) begin
            if (index_third_vector_float_adder_loop == ZERO_CONTROL) begin
              // Control Internal
              start_third_vector_float_adder <= 1'b1;

              index_third_vector_float_adder_loop <= ZERO_CONTROL;

              // Data Inputs
              operation_third_vector_float_adder <= 1'b0;

              size_in_third_vector_float_adder <= size_l_in;
            end

            // FSM Control
            third_vector_adder_state <= STATE_OPERATION_THIRD_VECTOR_FLOAT_ADDER;
          end

        end
        STATE_OPERATION_THIRD_VECTOR_FLOAT_ADDER: begin  // STEP 2

          if (data_out_enable_third_vector_float_adder == 1'b1) begin
            if (index_third_vector_float_adder_loop == size_l_in - ONE_CONTROL) begin
              // Data Inputs
              data_a_in_third_vector_float_adder <= vector_five_operation_int[index_third_vector_float_adder_loop];
              data_b_in_third_vector_float_adder <= vector_six_operation_int[index_third_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_third_vector_float_adder <= 1'b1;
              data_b_in_enable_third_vector_float_adder <= 1'b1;

              index_third_vector_float_adder_loop <= ZERO_CONTROL;

              // FSM Control
              third_vector_adder_state <= STATE_STARTER_THIRD_VECTOR_FLOAT_ADDER;
            end else begin
              // Data Inputs
              data_a_in_third_vector_float_adder <= vector_five_operation_int[index_third_vector_float_adder_loop];
              data_b_in_third_vector_float_adder <= vector_six_operation_int[index_third_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_third_vector_float_adder <= 1'b1;
              data_b_in_enable_third_vector_float_adder <= 1'b1;

              index_third_vector_float_adder_loop <= index_third_vector_float_adder_loop + ONE_CONTROL;
            end

            // Data Internal
            vector_seven_operation_int[index_third_vector_float_adder_loop] <= data_out_third_vector_float_adder;
          end else begin
            // Control Internal
            start_third_vector_float_adder <= 1'b0;

            data_a_in_enable_third_vector_float_adder <= 1'b0;
            data_b_in_enable_third_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          third_vector_adder_state <= STATE_STARTER_THIRD_VECTOR_FLOAT_ADDER;
        end
      endcase
    end
  end

  // Sequence the fourth vector float adder state machine.
  always @(posedge clk or negedge rst) begin : p_fourth_vector_float_adder_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_fourth_vector_float_adder <= 1'b0;

      data_a_in_enable_fourth_vector_float_adder <= 1'b0;
      data_b_in_enable_fourth_vector_float_adder <= 1'b0;

      data_fourth_vector_float_adder_enable_int <= 1'b0;

      index_fourth_vector_float_adder_loop <= ZERO_CONTROL;

      // Data Internal
      operation_fourth_vector_float_adder <= 1'b0;

      size_in_fourth_vector_float_adder <= ZERO_CONTROL;

      data_a_in_fourth_vector_float_adder <= ZERO_DATA;
      data_b_in_fourth_vector_float_adder <= ZERO_DATA;

    end else begin
      case (fourth_vector_adder_state)
        STATE_STARTER_FOURTH_VECTOR_FLOAT_ADDER: begin  // STEP 0
          // Control Internal
          start_fourth_vector_float_adder <= 1'b0;

          data_a_in_enable_fourth_vector_float_adder <= 1'b0;
          data_b_in_enable_fourth_vector_float_adder <= 1'b0;

          if (ready_fourth_vector_float_adder == 1'b1) begin
            data_fourth_vector_float_adder_enable_int <= 1'b1;
          end

          // Data Internal
          data_a_in_fourth_vector_float_adder <= ZERO_DATA;
          data_b_in_fourth_vector_float_adder <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_fourth_vector_float_adder_enable_int <= 1'b0;

            // FSM Control
            fourth_vector_adder_state <= STATE_ENABLER_FOURTH_VECTOR_FLOAT_ADDER;
          end

        end
        STATE_ENABLER_FOURTH_VECTOR_FLOAT_ADDER: begin  // STEP 1

          if (data_b_in_enable_int == 1'b1 && data_third_vector_float_adder_enable_int == 1'b1) begin
            if (index_fourth_vector_float_adder_loop == ZERO_CONTROL) begin
              // Control Internal
              start_fourth_vector_float_adder <= 1'b1;

              index_fourth_vector_float_adder_loop <= ZERO_CONTROL;

              // Data Inputs
              operation_fourth_vector_float_adder <= 1'b0;

              size_in_fourth_vector_float_adder <= size_l_in;
            end

            // FSM Control
            fourth_vector_adder_state <= STATE_OPERATION_FOURTH_VECTOR_FLOAT_ADDER;
          end

        end
        STATE_OPERATION_FOURTH_VECTOR_FLOAT_ADDER: begin  // STEP 2

          if (data_out_enable_fourth_vector_float_adder == 1'b1) begin
            if (index_fourth_vector_float_adder_loop == size_l_in - ONE_CONTROL) begin
              // Data Inputs
              data_a_in_fourth_vector_float_adder <= vector_b_in_int[index_fourth_vector_float_adder_loop];
              data_b_in_fourth_vector_float_adder <= vector_seven_operation_int[index_fourth_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_fourth_vector_float_adder <= 1'b1;
              data_b_in_enable_fourth_vector_float_adder <= 1'b1;

              index_fourth_vector_float_adder_loop <= ZERO_CONTROL;

              // FSM Control
              fourth_vector_adder_state <= STATE_STARTER_FOURTH_VECTOR_FLOAT_ADDER;
            end else begin
              // Data Inputs
              data_a_in_fourth_vector_float_adder <= vector_b_in_int[index_fourth_vector_float_adder_loop];
              data_b_in_fourth_vector_float_adder <= vector_seven_operation_int[index_fourth_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_fourth_vector_float_adder <= 1'b1;
              data_b_in_enable_fourth_vector_float_adder <= 1'b1;

              index_fourth_vector_float_adder_loop <= index_fourth_vector_float_adder_loop + ONE_CONTROL;
            end

            // Data Internal
            vector_eight_operation_int[index_fourth_vector_float_adder_loop] <= data_out_fourth_vector_float_adder;
          end else begin
            // Control Internal
            start_fourth_vector_float_adder <= 1'b0;

            data_a_in_enable_fourth_vector_float_adder <= 1'b0;
            data_b_in_enable_fourth_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          fourth_vector_adder_state <= STATE_STARTER_FOURTH_VECTOR_FLOAT_ADDER;
        end
      endcase
    end
  end

  // U(l;l)*h(t-1;l)
  // Sequence the third matrix vector convolution state machine.
  always @(posedge clk or negedge rst) begin : p_third_matrix_vector_convolution_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_third_matrix_vector_convolution <= 1'b0;

      data_a_in_i_enable_third_matrix_vector_convolution <= 1'b0;
      data_a_in_j_enable_third_matrix_vector_convolution <= 1'b0;
      data_b_in_enable_third_matrix_vector_convolution   <= 1'b0;

      data_third_matrix_vector_convolution_enable_int <= 1'b0;

      index_i_third_matrix_vector_convolution_loop <= ZERO_CONTROL;
      index_j_third_matrix_vector_convolution_loop <= ZERO_CONTROL;

      index_i_out_third_matrix_vector_convolution_loop <= ZERO_CONTROL;

      // Data Internal
      size_a_i_in_third_matrix_vector_convolution <= ZERO_CONTROL;
      size_a_j_in_third_matrix_vector_convolution <= ZERO_CONTROL;
      size_b_in_third_matrix_vector_convolution   <= ZERO_CONTROL;

      data_a_in_third_matrix_vector_convolution <= ZERO_DATA;
      data_b_in_third_matrix_vector_convolution <= ZERO_DATA;

    end else begin
      case (third_mv_conv_state)
        STATE_STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION: begin  // STEP 0
          // Control Internal
          start_third_matrix_vector_convolution <= 1'b0;

          data_a_in_i_enable_third_matrix_vector_convolution <= 1'b0;
          data_a_in_j_enable_third_matrix_vector_convolution <= 1'b0;
          data_b_in_enable_third_matrix_vector_convolution   <= 1'b0;

          // Data Internal
          data_a_in_third_matrix_vector_convolution <= ZERO_DATA;
          data_b_in_third_matrix_vector_convolution <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_third_matrix_vector_convolution_enable_int <= 1'b0;

            // FSM Control
            third_mv_conv_state <= STATE_ENABLER_THIRD_MATRIX_VECTOR_CONVOLUTION;
          end

        end
        STATE_ENABLER_THIRD_MATRIX_VECTOR_CONVOLUTION: begin  // STEP 1

          if (data_u_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1) begin
            if (index_i_third_matrix_vector_convolution_loop == ZERO_CONTROL &&
                index_j_third_matrix_vector_convolution_loop == ZERO_CONTROL) begin
              // Control Internal
              start_third_matrix_vector_convolution <= 1'b1;

              index_i_third_matrix_vector_convolution_loop <= ZERO_CONTROL;
              index_j_third_matrix_vector_convolution_loop <= ZERO_CONTROL;

              index_i_out_third_matrix_vector_convolution_loop <= ZERO_CONTROL;

              // Data Inputs
              size_a_i_in_third_matrix_vector_convolution <= size_l_in;
              size_a_j_in_third_matrix_vector_convolution <= size_l_in;
              size_b_in_third_matrix_vector_convolution   <= size_l_in;
            end

            // FSM Control
            third_mv_conv_state <= STATE_OPERATION_THIRD_MATRIX_VECTOR_CONVOLUTION;
          end

        end
        STATE_OPERATION_THIRD_MATRIX_VECTOR_CONVOLUTION: begin  // STEP 2

          if (data_i_enable_third_matrix_vector_convolution == 1'b1 &&
              data_j_enable_third_matrix_vector_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_third_matrix_vector_convolution <= matrix_u_in_int[matrix_index(
              index_i_third_matrix_vector_convolution_loop, index_j_third_matrix_vector_convolution_loop
            )];
            data_b_in_third_matrix_vector_convolution <= vector_h_in_int[index_i_third_matrix_vector_convolution_loop];

            // Control Internal
            data_a_in_i_enable_third_matrix_vector_convolution <= 1'b1;
            data_a_in_j_enable_third_matrix_vector_convolution <= 1'b1;
            data_b_in_enable_third_matrix_vector_convolution   <= 1'b1;

            if ((index_i_third_matrix_vector_convolution_loop == size_l_in - ONE_CONTROL) &&
                (index_j_third_matrix_vector_convolution_loop == size_l_in - ONE_CONTROL)) begin
              index_i_third_matrix_vector_convolution_loop <= ZERO_CONTROL;
            end else if ((index_i_third_matrix_vector_convolution_loop < size_l_in - ONE_CONTROL) &&
                         (index_j_third_matrix_vector_convolution_loop == size_l_in - ONE_CONTROL)) begin
              index_i_third_matrix_vector_convolution_loop <= index_i_third_matrix_vector_convolution_loop +
                ONE_CONTROL;
            end

            index_j_third_matrix_vector_convolution_loop <= ZERO_CONTROL;

          end else if (data_j_enable_third_matrix_vector_convolution == 1'b1) begin
            // Data Inputs
            data_a_in_third_matrix_vector_convolution <= matrix_u_in_int[matrix_index(
              index_i_third_matrix_vector_convolution_loop, index_j_third_matrix_vector_convolution_loop
            )];

            // Control Internal
            data_a_in_j_enable_third_matrix_vector_convolution <= 1'b1;

            if (index_j_third_matrix_vector_convolution_loop < size_l_in - ONE_CONTROL) begin
              index_j_third_matrix_vector_convolution_loop <= index_j_third_matrix_vector_convolution_loop +
                ONE_CONTROL;
            end
          end else begin
            // Control Internal
            data_a_in_i_enable_third_matrix_vector_convolution <= 1'b0;
            data_a_in_j_enable_third_matrix_vector_convolution <= 1'b0;
            data_b_in_enable_third_matrix_vector_convolution   <= 1'b0;
          end

          if (data_out_enable_third_matrix_vector_convolution == 1'b1) begin
            // Data Internal
            vector_nine_operation_int[index_i_out_third_matrix_vector_convolution_loop] <=
              data_out_third_matrix_vector_convolution;

            // Control Internal
            if (index_i_out_third_matrix_vector_convolution_loop == size_l_in - ONE_CONTROL) begin
              index_i_out_third_matrix_vector_convolution_loop <= ZERO_CONTROL;
            end else begin
              index_i_out_third_matrix_vector_convolution_loop <= index_i_out_third_matrix_vector_convolution_loop +
                ONE_CONTROL;
            end
          end

          // Control Internal
          start_third_matrix_vector_convolution <= 1'b0;

          if (ready_third_matrix_vector_convolution == 1'b1) begin
            // Control Internal
            data_third_matrix_vector_convolution_enable_int <= 1'b1;

            // FSM Control
            third_mv_conv_state <= STATE_STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION;
          end

        end
        default: begin
          // FSM Control
          third_mv_conv_state <= STATE_STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION;
        end
      endcase
    end
  end

  // Sequence the fifth vector float adder state machine.
  always @(posedge clk or negedge rst) begin : p_fiveth_vector_float_adder_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_fiveth_vector_float_adder <= 1'b0;

      data_a_in_enable_fiveth_vector_float_adder <= 1'b0;
      data_b_in_enable_fiveth_vector_float_adder <= 1'b0;

      data_fiveth_vector_float_adder_enable_int <= 1'b0;

      index_fiveth_vector_float_adder_loop <= ZERO_CONTROL;

      // Data Internal
      operation_fiveth_vector_float_adder <= 1'b0;

      size_in_fiveth_vector_float_adder <= ZERO_CONTROL;

      data_a_in_fiveth_vector_float_adder <= ZERO_DATA;
      data_b_in_fiveth_vector_float_adder <= ZERO_DATA;

    end else begin
      case (fifth_vector_adder_state)
        STATE_STARTER_FIVETH_VECTOR_FLOAT_ADDER: begin  // STEP 0
          // Control Internal
          start_fiveth_vector_float_adder <= 1'b0;

          data_a_in_enable_fiveth_vector_float_adder <= 1'b0;
          data_b_in_enable_fiveth_vector_float_adder <= 1'b0;

          if (ready_fiveth_vector_float_adder == 1'b1) begin
            data_fiveth_vector_float_adder_enable_int <= 1'b1;
          end

          // Data Internal
          data_a_in_fiveth_vector_float_adder <= ZERO_DATA;
          data_b_in_fiveth_vector_float_adder <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_fiveth_vector_float_adder_enable_int <= 1'b0;

            // FSM Control
            fifth_vector_adder_state <= STATE_ENABLER_FIVETH_VECTOR_FLOAT_ADDER;
          end

        end
        STATE_ENABLER_FIVETH_VECTOR_FLOAT_ADDER: begin  // STEP 1

          if (data_third_matrix_vector_convolution_enable_int == 1'b1 &&
              data_fourth_vector_float_adder_enable_int == 1'b1) begin
            if (index_fiveth_vector_float_adder_loop == ZERO_CONTROL) begin
              // Control Internal
              start_fiveth_vector_float_adder <= 1'b1;

              index_fiveth_vector_float_adder_loop <= ZERO_CONTROL;

              // Data Inputs
              operation_fiveth_vector_float_adder <= 1'b0;

              size_in_fiveth_vector_float_adder <= size_l_in;
            end

            // FSM Control
            fifth_vector_adder_state <= STATE_OPERATION_FIVETH_VECTOR_FLOAT_ADDER;
          end

        end
        STATE_OPERATION_FIVETH_VECTOR_FLOAT_ADDER: begin  // STEP 2

          if (data_out_enable_fiveth_vector_float_adder == 1'b1) begin
            if (index_fiveth_vector_float_adder_loop == size_l_in - ONE_CONTROL) begin
              // Data Inputs
              data_a_in_fiveth_vector_float_adder <= vector_eight_operation_int[index_fiveth_vector_float_adder_loop];
              data_b_in_fiveth_vector_float_adder <= vector_nine_operation_int[index_fiveth_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_fiveth_vector_float_adder <= 1'b1;
              data_b_in_enable_fiveth_vector_float_adder <= 1'b1;

              index_fiveth_vector_float_adder_loop <= ZERO_CONTROL;

              // FSM Control
              fifth_vector_adder_state <= STATE_STARTER_FIVETH_VECTOR_FLOAT_ADDER;
            end else begin
              // Data Inputs
              data_a_in_fiveth_vector_float_adder <= vector_eight_operation_int[index_fiveth_vector_float_adder_loop];
              data_b_in_fiveth_vector_float_adder <= vector_nine_operation_int[index_fiveth_vector_float_adder_loop];

              // Control Internal
              data_a_in_enable_fiveth_vector_float_adder <= 1'b1;
              data_b_in_enable_fiveth_vector_float_adder <= 1'b1;

              index_fiveth_vector_float_adder_loop <= index_fiveth_vector_float_adder_loop + ONE_CONTROL;
            end

            // Data Internal
            vector_ten_operation_int[index_fiveth_vector_float_adder_loop] <= data_out_fiveth_vector_float_adder;
          end else begin
            // Control Internal
            start_fiveth_vector_float_adder <= 1'b0;

            data_a_in_enable_fiveth_vector_float_adder <= 1'b0;
            data_b_in_enable_fiveth_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          fifth_vector_adder_state <= STATE_STARTER_FIVETH_VECTOR_FLOAT_ADDER;
        end
      endcase
    end
  end

  // logistic(o(t;l))
  // Sequence the vector logistic state machine.
  always @(posedge clk or negedge rst) begin : p_vector_logistic_fsm
    if (rst == 1'b0) begin
      // Control Internal
      start_vector_logistic <= 1'b0;

      data_in_enable_vector_logistic <= 1'b0;

      data_vector_logistic_enable_int <= 1'b0;

      index_vector_logistic_loop <= ZERO_CONTROL;

      // Data Internal
      size_in_vector_logistic <= ZERO_CONTROL;

      data_in_vector_logistic <= ZERO_DATA;

    end else begin
      case (controller_vector_logistic_fsm_int)
        STATE_STARTER_VECTOR_LOGISTIC: begin  // STEP 0
          // Control Internal
          start_vector_logistic <= 1'b0;

          data_in_enable_vector_logistic <= 1'b0;

          if (ready_vector_logistic == 1'b1) begin
            data_vector_logistic_enable_int <= 1'b1;
          end

          // Data Internal
          data_in_vector_logistic <= ZERO_DATA;

          if (start == 1'b1) begin
            // Control Internal
            data_vector_logistic_enable_int <= 1'b0;

            // FSM Control
            controller_vector_logistic_fsm_int <= STATE_ENABLER_VECTOR_LOGISTIC;
          end

        end
        STATE_ENABLER_VECTOR_LOGISTIC: begin  // STEP 1

          if (data_fiveth_vector_float_adder_enable_int == 1'b1) begin
            if (index_vector_logistic_loop == ZERO_CONTROL) begin
              // Control Internal
              start_vector_logistic <= 1'b1;

              index_vector_logistic_loop <= ZERO_CONTROL;

              // Data Inputs
              size_in_vector_logistic <= size_l_in;
            end

            // FSM Control
            controller_vector_logistic_fsm_int <= STATE_OPERATION_VECTOR_LOGISTIC;
          end

        end
        STATE_OPERATION_VECTOR_LOGISTIC: begin  // STEP 2

          if (data_out_enable_vector_logistic == 1'b1) begin
            if (index_vector_logistic_loop == size_l_in - ONE_CONTROL) begin
              // Data Inputs
              data_in_vector_logistic <= vector_ten_operation_int[index_vector_logistic_loop];

              // Control Internal
              data_in_enable_vector_logistic <= 1'b1;

              index_vector_logistic_loop <= ZERO_CONTROL;

              // FSM Control
              controller_vector_logistic_fsm_int <= STATE_STARTER_VECTOR_LOGISTIC;
            end else begin
              // Data Inputs
              data_in_vector_logistic <= vector_two_operation_int[index_vector_logistic_loop];

              // Control Internal
              data_in_enable_vector_logistic <= 1'b1;

              index_vector_logistic_loop <= index_vector_logistic_loop + ONE_CONTROL;
            end

            // Data Internal
            vector_eleven_operation_int[index_vector_logistic_loop] <= data_out_vector_logistic;
          end else begin
            // Control Internal
            start_vector_logistic <= 1'b0;

            data_in_enable_vector_logistic <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_logistic_fsm_int <= STATE_STARTER_VECTOR_LOGISTIC;
        end
      endcase
    end
  end

  // OUTPUT CONTROL
  always @(posedge clk or negedge rst) begin : p_h_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      o_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      o_out_enable <= 1'b0;

      // Control Internal
      index_l_h_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_h_out_fsm_int)
        STATE_STARTER_H_OUT: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end

          // Control Outputs
          ready <= 1'b0;

          o_out_enable <= 1'b0;

        end
        STATE_CLEAN_H_OUT_L: begin  // STEP 1
          // Control Outputs
          o_out_enable <= 1'b0;

          // FSM Control
          if (data_vector_logistic_enable_int == 1'b1) begin
            controller_h_out_fsm_int <= STATE_OUTPUT_H_OUT_L;
          end

        end
        STATE_OUTPUT_H_OUT_L: begin  // STEP 2

          if (index_l_h_out_loop == size_l_in - ONE_CONTROL) begin
            // Control Outputs
            ready <= 1'b1;

            // Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STATE_STARTER_H_OUT;
          end else begin
            // Control Internal
            index_l_h_out_loop <= index_l_h_out_loop + ONE_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end

          // Data Outputs
          o_out <= vector_eleven_operation_int[index_l_h_out_loop];

          // Control Outputs
          o_out_enable <= 1'b1;

        end
        default: begin
          // FSM Control
          controller_h_out_fsm_int <= STATE_STARTER_H_OUT;
        end
      endcase
    end
  end

  // VECTOR ADDER
  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_first_vector_float_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_first_vector_float_adder),
    .ready(ready_first_vector_float_adder),

    .operation(operation_first_vector_float_adder),

    .data_a_in_enable(data_a_in_enable_first_vector_float_adder),
    .data_b_in_enable(data_b_in_enable_first_vector_float_adder),

    .data_out_enable(data_out_enable_first_vector_float_adder),

    // DATA
    .size_in  (size_in_first_vector_float_adder),
    .data_a_in(data_a_in_first_vector_float_adder),
    .data_b_in(data_b_in_first_vector_float_adder),
    .data_out (data_out_first_vector_float_adder)
  );

  // Connect the second vector float adder to its local interface.
  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_second_vector_float_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_second_vector_float_adder),
    .ready(ready_second_vector_float_adder),

    .operation(operation_second_vector_float_adder),

    .data_a_in_enable(data_a_in_enable_second_vector_float_adder),
    .data_b_in_enable(data_b_in_enable_second_vector_float_adder),

    .data_out_enable(data_out_enable_second_vector_float_adder),

    // DATA
    .size_in  (size_in_second_vector_float_adder),
    .data_a_in(data_a_in_second_vector_float_adder),
    .data_b_in(data_b_in_second_vector_float_adder),
    .data_out (data_out_second_vector_float_adder)
  );

  // Connect the third vector float adder to its local interface.
  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_third_vector_float_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_third_vector_float_adder),
    .ready(ready_third_vector_float_adder),

    .operation(operation_third_vector_float_adder),

    .data_a_in_enable(data_a_in_enable_third_vector_float_adder),
    .data_b_in_enable(data_b_in_enable_third_vector_float_adder),

    .data_out_enable(data_out_enable_third_vector_float_adder),

    // DATA
    .size_in  (size_in_third_vector_float_adder),
    .data_a_in(data_a_in_third_vector_float_adder),
    .data_b_in(data_b_in_third_vector_float_adder),
    .data_out (data_out_third_vector_float_adder)
  );

  // Connect the fourth vector float adder to its local interface.
  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_fourth_vector_float_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_fourth_vector_float_adder),
    .ready(ready_fourth_vector_float_adder),

    .operation(operation_fourth_vector_float_adder),

    .data_a_in_enable(data_a_in_enable_fourth_vector_float_adder),
    .data_b_in_enable(data_b_in_enable_fourth_vector_float_adder),

    .data_out_enable(data_out_enable_fourth_vector_float_adder),

    // DATA
    .size_in  (size_in_fourth_vector_float_adder),
    .data_a_in(data_a_in_fourth_vector_float_adder),
    .data_b_in(data_b_in_fourth_vector_float_adder),
    .data_out (data_out_fourth_vector_float_adder)
  );

  // Connect the fifth vector float adder to its local interface.
  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_fiveth_vector_float_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_fiveth_vector_float_adder),
    .ready(ready_fiveth_vector_float_adder),

    .operation(operation_fiveth_vector_float_adder),

    .data_a_in_enable(data_a_in_enable_fiveth_vector_float_adder),
    .data_b_in_enable(data_b_in_enable_fiveth_vector_float_adder),

    .data_out_enable(data_out_enable_fiveth_vector_float_adder),

    // DATA
    .size_in  (size_in_fiveth_vector_float_adder),
    .data_a_in(data_a_in_fiveth_vector_float_adder),
    .data_b_in(data_b_in_fiveth_vector_float_adder),
    .data_out (data_out_fiveth_vector_float_adder)
  );

  // VECTOR SUMMATION
  accelerator_vector_summation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_first_vector_summation (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_first_vector_summation),
    .ready(ready_first_vector_summation),

    .data_in_enable       (data_in_enable_first_vector_summation),
    .data_in_length_enable(data_in_length_enable_first_vector_summation),

    .data_enable       (data_enable_first_vector_summation),
    .data_length_enable(data_length_enable_first_vector_summation),

    .data_out_enable(data_out_enable_first_vector_summation),

    // DATA
    .size_in  (size_in_first_vector_summation),
    .length_in(length_in_first_vector_summation),
    .data_in  (data_in_first_vector_summation),
    .data_out (data_out_first_vector_summation)
  );

  // Connect the second vector summation to its local interface.
  accelerator_vector_summation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_second_vector_summation (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_second_vector_summation),
    .ready(ready_second_vector_summation),

    .data_in_enable       (data_in_enable_second_vector_summation),
    .data_in_length_enable(data_in_length_enable_second_vector_summation),

    .data_enable       (data_enable_second_vector_summation),
    .data_length_enable(data_length_enable_second_vector_summation),

    .data_out_enable(data_out_enable_second_vector_summation),

    // DATA
    .size_in  (size_in_second_vector_summation),
    .length_in(length_in_second_vector_summation),
    .data_in  (data_in_second_vector_summation),
    .data_out (data_out_second_vector_summation)
  );

  // TENSOR MATRIX CONVOLUTION
  accelerator_tensor_matrix_convolution #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_first_tensor_matrix_convolution (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_first_tensor_matrix_convolution),
    .ready(ready_first_tensor_matrix_convolution),

    .data_a_in_i_enable(data_a_in_i_enable_first_tensor_matrix_convolution),
    .data_a_in_j_enable(data_a_in_j_enable_first_tensor_matrix_convolution),
    .data_a_in_k_enable(data_a_in_k_enable_first_tensor_matrix_convolution),
    .data_b_in_i_enable(data_b_in_i_enable_first_tensor_matrix_convolution),
    .data_b_in_j_enable(data_b_in_j_enable_first_tensor_matrix_convolution),

    .data_i_enable(data_i_enable_first_tensor_matrix_convolution),
    .data_j_enable(data_j_enable_first_tensor_matrix_convolution),
    .data_k_enable(data_k_enable_first_tensor_matrix_convolution),

    .data_out_i_enable(data_out_i_enable_first_tensor_matrix_convolution),
    .data_out_j_enable(data_out_j_enable_first_tensor_matrix_convolution),

    // DATA
    .size_a_i_in(size_a_i_in_first_tensor_matrix_convolution),
    .size_a_j_in(size_a_j_in_first_tensor_matrix_convolution),
    .size_a_k_in(size_a_k_in_first_tensor_matrix_convolution),
    .size_b_i_in(size_b_i_in_first_tensor_matrix_convolution),
    .size_b_j_in(size_b_j_in_first_tensor_matrix_convolution),
    .data_a_in  (data_a_in_first_tensor_matrix_convolution),
    .data_b_in  (data_b_in_first_tensor_matrix_convolution),
    .data_out   (data_out_first_tensor_matrix_convolution)
  );

  // Connect the second tensor matrix convolution to its local interface.
  accelerator_tensor_matrix_convolution #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_second_tensor_matrix_convolution (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_second_tensor_matrix_convolution),
    .ready(ready_second_tensor_matrix_convolution),

    .data_a_in_i_enable(data_a_in_i_enable_second_tensor_matrix_convolution),
    .data_a_in_j_enable(data_a_in_j_enable_second_tensor_matrix_convolution),
    .data_a_in_k_enable(data_a_in_k_enable_second_tensor_matrix_convolution),
    .data_b_in_i_enable(data_b_in_i_enable_second_tensor_matrix_convolution),
    .data_b_in_j_enable(data_b_in_j_enable_second_tensor_matrix_convolution),

    .data_i_enable(data_i_enable_second_tensor_matrix_convolution),
    .data_j_enable(data_j_enable_second_tensor_matrix_convolution),
    .data_k_enable(data_k_enable_second_tensor_matrix_convolution),

    .data_out_i_enable(data_out_i_enable_second_tensor_matrix_convolution),
    .data_out_j_enable(data_out_j_enable_second_tensor_matrix_convolution),

    // DATA
    .size_a_i_in(size_a_i_in_second_tensor_matrix_convolution),
    .size_a_j_in(size_a_j_in_second_tensor_matrix_convolution),
    .size_a_k_in(size_a_k_in_second_tensor_matrix_convolution),
    .size_b_i_in(size_b_i_in_second_tensor_matrix_convolution),
    .size_b_j_in(size_b_j_in_second_tensor_matrix_convolution),
    .data_a_in  (data_a_in_second_tensor_matrix_convolution),
    .data_b_in  (data_b_in_second_tensor_matrix_convolution),
    .data_out   (data_out_second_tensor_matrix_convolution)
  );

  // MATRIX VECTOR CONVOLUTION
  accelerator_matrix_vector_convolution #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_first_matrix_vector_convolution (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_first_matrix_vector_convolution),
    .ready(ready_first_matrix_vector_convolution),

    .data_a_in_i_enable(data_a_in_i_enable_first_matrix_vector_convolution),
    .data_a_in_j_enable(data_a_in_j_enable_first_matrix_vector_convolution),
    .data_b_in_enable  (data_b_in_enable_first_matrix_vector_convolution),

    .data_i_enable(data_i_enable_first_matrix_vector_convolution),
    .data_j_enable(data_j_enable_first_matrix_vector_convolution),

    .data_out_enable(data_out_enable_first_matrix_vector_convolution),

    // DATA
    .size_a_i_in(size_a_i_in_first_matrix_vector_convolution),
    .size_a_j_in(size_a_j_in_first_matrix_vector_convolution),
    .size_b_in  (size_b_in_first_matrix_vector_convolution),
    .data_a_in  (data_a_in_first_matrix_vector_convolution),
    .data_b_in  (data_b_in_first_matrix_vector_convolution),
    .data_out   (data_out_first_matrix_vector_convolution)
  );

  // Connect the second matrix vector convolution to its local interface.
  accelerator_matrix_vector_convolution #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_second_matrix_vector_convolution (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_second_matrix_vector_convolution),
    .ready(ready_second_matrix_vector_convolution),

    .data_a_in_i_enable(data_a_in_i_enable_second_matrix_vector_convolution),
    .data_a_in_j_enable(data_a_in_j_enable_second_matrix_vector_convolution),
    .data_b_in_enable  (data_b_in_enable_second_matrix_vector_convolution),

    .data_i_enable(data_i_enable_second_matrix_vector_convolution),
    .data_j_enable(data_j_enable_second_matrix_vector_convolution),

    .data_out_enable(data_out_enable_second_matrix_vector_convolution),

    // DATA
    .size_a_i_in(size_a_i_in_second_matrix_vector_convolution),
    .size_a_j_in(size_a_j_in_second_matrix_vector_convolution),
    .size_b_in  (size_b_in_second_matrix_vector_convolution),
    .data_a_in  (data_a_in_second_matrix_vector_convolution),
    .data_b_in  (data_b_in_second_matrix_vector_convolution),
    .data_out   (data_out_second_matrix_vector_convolution)
  );

  // Connect the third matrix vector convolution to its local interface.
  accelerator_matrix_vector_convolution #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_third_matrix_vector_convolution (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_third_matrix_vector_convolution),
    .ready(ready_third_matrix_vector_convolution),

    .data_a_in_i_enable(data_a_in_i_enable_third_matrix_vector_convolution),
    .data_a_in_j_enable(data_a_in_j_enable_third_matrix_vector_convolution),
    .data_b_in_enable  (data_b_in_enable_third_matrix_vector_convolution),

    .data_i_enable(data_i_enable_third_matrix_vector_convolution),
    .data_j_enable(data_j_enable_third_matrix_vector_convolution),

    .data_out_enable(data_out_enable_third_matrix_vector_convolution),

    // DATA
    .size_a_i_in(size_a_i_in_third_matrix_vector_convolution),
    .size_a_j_in(size_a_j_in_third_matrix_vector_convolution),
    .size_b_in  (size_b_in_third_matrix_vector_convolution),
    .data_a_in  (data_a_in_third_matrix_vector_convolution),
    .data_b_in  (data_b_in_third_matrix_vector_convolution),
    .data_out   (data_out_third_matrix_vector_convolution)
  );

  // VECTOR LOGISTIC
  accelerator_vector_logistic_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_logistic_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_logistic),
    .ready(ready_vector_logistic),

    .data_in_enable(data_in_enable_vector_logistic),

    .data_out_enable(data_out_enable_vector_logistic),

    // DATA
    .size_in (size_in_vector_logistic),
    .data_in (data_in_vector_logistic),
    .data_out(data_out_vector_logistic)
  );

endmodule
