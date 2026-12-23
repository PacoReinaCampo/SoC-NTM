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

// Control the controller operation through the START and READY handshake.
module accelerator_controller #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the controller.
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
  output wire h_out_enable,

  // DATA
  // Dimension limits for the controller.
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

  // Output data for the H channel.
  output reg [DATA_SIZE-1:0] h_out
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

  // Legal phases of the controller h output sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_H_OUT,
    STATE_CLEAN_H_OUT_L,
    STATE_OUTPUT_H_OUT_L
  } controller_h_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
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

  // Current phase of the controller h output.
  controller_h_out_fsm_t controller_h_out_fsm_int = STATE_STARTER_H_OUT;

  // Buffer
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

  // Buffer the vector H output for the current operation.
  vector_buffer_t vector_h_out_int;

  // Control Internal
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

  // Position counters for l h output loop.
  reg [CONTROL_SIZE-1:0] index_l_h_out_loop;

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

  // ACTIVATION GATE VECTOR
  // CONTROL
  // Request a new operation from the activation gate vector.
  reg  start_activation_gate_vector;
  // Completion indication from the activation gate vector.
  wire ready_activation_gate_vector;

  // Transfer strobes for the W input.
  reg w_in_l_enable_activation_gate_vector;
  reg w_in_x_enable_activation_gate_vector;

  // Transfer strobes for the W output.
  wire w_out_l_enable_activation_gate_vector;
  wire w_out_x_enable_activation_gate_vector;

  // Transfer strobes for the K input.
  reg k_in_i_enable_activation_gate_vector;
  reg k_in_l_enable_activation_gate_vector;
  reg k_in_k_enable_activation_gate_vector;

  // Transfer strobes for the K output.
  wire k_out_i_enable_activation_gate_vector;
  wire k_out_l_enable_activation_gate_vector;
  wire k_out_k_enable_activation_gate_vector;

  // Transfer strobes for the D input.
  reg d_in_i_enable_activation_gate_vector;
  reg d_in_l_enable_activation_gate_vector;
  reg d_in_m_enable_activation_gate_vector;

  // Transfer strobes for the D output.
  wire d_out_i_enable_activation_gate_vector;
  wire d_out_l_enable_activation_gate_vector;
  wire d_out_m_enable_activation_gate_vector;

  // Transfer strobes for the U input.
  reg u_in_l_enable_activation_gate_vector;
  reg u_in_p_enable_activation_gate_vector;

  // Transfer strobes for the U output.
  wire u_out_l_enable_activation_gate_vector;
  wire u_out_p_enable_activation_gate_vector;

  // Transfer strobes for the V input.
  reg v_in_l_enable_activation_gate_vector;
  reg v_in_s_enable_activation_gate_vector;

  // Transfer strobes for the V output.
  wire v_out_l_enable_activation_gate_vector;
  wire v_out_s_enable_activation_gate_vector;

  // Transfer strobes for the B input.
  reg b_in_enable_activation_gate_vector;

  // Transfer strobes for the B output.
  wire b_out_enable_activation_gate_vector;

  // Transfer strobes for the X input.
  reg x_in_enable_activation_gate_vector;

  // Transfer strobes for the X output.
  wire x_out_enable_activation_gate_vector;

  // Transfer strobes for the R input.
  reg r_in_i_enable_activation_gate_vector;
  reg r_in_k_enable_activation_gate_vector;

  // Transfer strobes for the R output.
  wire r_out_i_enable_activation_gate_vector;
  wire r_out_k_enable_activation_gate_vector;

  // Transfer strobes for the RHO input.
  reg rho_in_i_enable_activation_gate_vector;
  reg rho_in_m_enable_activation_gate_vector;

  // Transfer strobes for the RHO output.
  wire rho_out_i_enable_activation_gate_vector;
  wire rho_out_m_enable_activation_gate_vector;

  // Transfer strobes for the XI input.
  reg xi_in_enable_activation_gate_vector;

  // Transfer strobes for the XI output.
  wire xi_out_enable_activation_gate_vector;

  // Transfer strobes for the H input.
  reg h_in_enable_activation_gate_vector;

  // Transfer strobes for the H output.
  wire h_out_enable_activation_gate_vector;

  // Transfer strobes for the A output.
  wire a_out_enable_activation_gate_vector;

  // DATA
  // Dimension limits for the controller.
  reg [CONTROL_SIZE-1:0] size_x_in_activation_gate_vector;
  reg [CONTROL_SIZE-1:0] size_w_in_activation_gate_vector;
  reg [CONTROL_SIZE-1:0] size_l_in_activation_gate_vector;
  reg [CONTROL_SIZE-1:0] size_r_in_activation_gate_vector;
  reg [CONTROL_SIZE-1:0] size_s_in_activation_gate_vector;
  reg [CONTROL_SIZE-1:0] size_m_in_activation_gate_vector;

  // Working values for w input activation gate vector.
  reg [DATA_SIZE-1:0] w_in_activation_gate_vector;
  reg [DATA_SIZE-1:0] x_in_activation_gate_vector;

  // Working values for k input activation gate vector.
  reg [DATA_SIZE-1:0] k_in_activation_gate_vector;
  reg [DATA_SIZE-1:0] r_in_activation_gate_vector;

  // Working values for u input activation gate vector.
  reg [DATA_SIZE-1:0] u_in_activation_gate_vector;
  reg [DATA_SIZE-1:0] h_in_activation_gate_vector;

  // Working values for d input activation gate vector.
  reg [DATA_SIZE-1:0] d_in_activation_gate_vector;
  reg [DATA_SIZE-1:0] rho_in_activation_gate_vector;

  // Working values for v input activation gate vector.
  reg [DATA_SIZE-1:0] v_in_activation_gate_vector;
  reg [DATA_SIZE-1:0] xi_in_activation_gate_vector;

  // Local storage for b input activation gate vector.
  reg [DATA_SIZE-1:0] b_in_activation_gate_vector;

  // Local storage for a output activation gate vector.
  wire [DATA_SIZE-1:0] a_out_activation_gate_vector;

  // INTPUT GATE VECTOR
  // CONTROL
  // Request a new operation from the input gate vector.
  reg  start_input_gate_vector;
  // Completion indication from the input gate vector.
  wire ready_input_gate_vector;

  // Transfer strobes for the W input.
  reg w_in_l_enable_input_gate_vector;
  reg w_in_x_enable_input_gate_vector;

  // Transfer strobes for the W output.
  wire w_out_l_enable_input_gate_vector;
  wire w_out_x_enable_input_gate_vector;

  // Transfer strobes for the K input.
  reg k_in_i_enable_input_gate_vector;
  reg k_in_l_enable_input_gate_vector;
  reg k_in_k_enable_input_gate_vector;

  // Transfer strobes for the K output.
  wire k_out_i_enable_input_gate_vector;
  wire k_out_l_enable_input_gate_vector;
  wire k_out_k_enable_input_gate_vector;

  // Transfer strobes for the D input.
  reg d_in_i_enable_input_gate_vector;
  reg d_in_l_enable_input_gate_vector;
  reg d_in_m_enable_input_gate_vector;

  // Transfer strobes for the D output.
  wire d_out_i_enable_input_gate_vector;
  wire d_out_l_enable_input_gate_vector;
  wire d_out_m_enable_input_gate_vector;

  // Transfer strobes for the U input.
  reg u_in_l_enable_input_gate_vector;
  reg u_in_p_enable_input_gate_vector;

  // Transfer strobes for the U output.
  wire u_out_l_enable_input_gate_vector;
  wire u_out_p_enable_input_gate_vector;

  // Transfer strobes for the V input.
  reg v_in_l_enable_input_gate_vector;
  reg v_in_s_enable_input_gate_vector;

  // Transfer strobes for the V output.
  wire v_out_l_enable_input_gate_vector;
  wire v_out_s_enable_input_gate_vector;

  // Transfer strobes for the B input.
  reg b_in_enable_input_gate_vector;

  // Transfer strobes for the B output.
  wire b_out_enable_input_gate_vector;

  // Transfer strobes for the X input.
  reg x_in_enable_input_gate_vector;

  // Transfer strobes for the X output.
  wire x_out_enable_input_gate_vector;

  // Transfer strobes for the R input.
  reg r_in_i_enable_input_gate_vector;
  reg r_in_k_enable_input_gate_vector;

  // Transfer strobes for the R output.
  wire r_out_i_enable_input_gate_vector;
  wire r_out_k_enable_input_gate_vector;

  // Transfer strobes for the RHO input.
  reg rho_in_i_enable_input_gate_vector;
  reg rho_in_m_enable_input_gate_vector;

  // Transfer strobes for the RHO output.
  wire rho_out_i_enable_input_gate_vector;
  wire rho_out_m_enable_input_gate_vector;

  // Transfer strobes for the XI input.
  reg xi_in_enable_input_gate_vector;

  // Transfer strobes for the XI output.
  wire xi_out_enable_input_gate_vector;

  // Transfer strobes for the H input.
  reg h_in_enable_input_gate_vector;

  // Transfer strobes for the H output.
  wire h_out_enable_input_gate_vector;

  // Transfer strobes for the I output.
  wire i_out_enable_input_gate_vector;

  // DATA
  // Dimension limits for the controller.
  reg [CONTROL_SIZE-1:0] size_x_in_input_gate_vector;
  reg [CONTROL_SIZE-1:0] size_w_in_input_gate_vector;
  reg [CONTROL_SIZE-1:0] size_l_in_input_gate_vector;
  reg [CONTROL_SIZE-1:0] size_r_in_input_gate_vector;
  reg [CONTROL_SIZE-1:0] size_s_in_input_gate_vector;
  reg [CONTROL_SIZE-1:0] size_m_in_input_gate_vector;

  // Working values for w input input gate vector.
  reg [DATA_SIZE-1:0] w_in_input_gate_vector;
  reg [DATA_SIZE-1:0] x_in_input_gate_vector;

  // Working values for k input input gate vector.
  reg [DATA_SIZE-1:0] k_in_input_gate_vector;
  reg [DATA_SIZE-1:0] r_in_input_gate_vector;

  // Working values for u input input gate vector.
  reg [DATA_SIZE-1:0] u_in_input_gate_vector;
  reg [DATA_SIZE-1:0] h_in_input_gate_vector;

  // Working values for d input input gate vector.
  reg [DATA_SIZE-1:0] d_in_input_gate_vector;
  reg [DATA_SIZE-1:0] rho_in_input_gate_vector;

  // Working values for v input input gate vector.
  reg [DATA_SIZE-1:0] v_in_input_gate_vector;
  reg [DATA_SIZE-1:0] xi_in_input_gate_vector;

  // Local storage for b input input gate vector.
  reg [DATA_SIZE-1:0] b_in_input_gate_vector;

  // Local storage for i output input gate vector.
  wire [DATA_SIZE-1:0] i_out_input_gate_vector;

  // OUTPUT GATE VECTOR
  // CONTROL
  // Request a new operation from the output gate vector.
  reg  start_output_gate_vector;
  // Completion indication from the output gate vector.
  wire ready_output_gate_vector;

  // Transfer strobes for the W input.
  reg w_in_l_enable_output_gate_vector;
  reg w_in_x_enable_output_gate_vector;

  // Transfer strobes for the W output.
  wire w_out_l_enable_output_gate_vector;
  wire w_out_x_enable_output_gate_vector;

  // Transfer strobes for the K input.
  reg k_in_i_enable_output_gate_vector;
  reg k_in_l_enable_output_gate_vector;
  reg k_in_k_enable_output_gate_vector;

  // Transfer strobes for the K output.
  wire k_out_i_enable_output_gate_vector;
  wire k_out_l_enable_output_gate_vector;
  wire k_out_k_enable_output_gate_vector;

  // Transfer strobes for the D input.
  reg d_in_i_enable_output_gate_vector;
  reg d_in_l_enable_output_gate_vector;
  reg d_in_m_enable_output_gate_vector;

  // Transfer strobes for the D output.
  wire d_out_i_enable_output_gate_vector;
  wire d_out_l_enable_output_gate_vector;
  wire d_out_m_enable_output_gate_vector;

  // Transfer strobes for the U input.
  reg u_in_l_enable_output_gate_vector;
  reg u_in_p_enable_output_gate_vector;

  // Transfer strobes for the U output.
  wire u_out_l_enable_output_gate_vector;
  wire u_out_p_enable_output_gate_vector;

  // Transfer strobes for the V input.
  reg v_in_l_enable_output_gate_vector;
  reg v_in_s_enable_output_gate_vector;

  // Transfer strobes for the V output.
  wire v_out_l_enable_output_gate_vector;
  wire v_out_s_enable_output_gate_vector;

  // Transfer strobes for the B input.
  reg b_in_enable_output_gate_vector;

  // Transfer strobes for the B output.
  wire b_out_enable_output_gate_vector;

  // Transfer strobes for the X input.
  reg x_in_enable_output_gate_vector;

  // Transfer strobes for the X output.
  wire x_out_enable_output_gate_vector;

  // Transfer strobes for the R input.
  reg r_in_i_enable_output_gate_vector;
  reg r_in_k_enable_output_gate_vector;

  // Transfer strobes for the R output.
  wire r_out_i_enable_output_gate_vector;
  wire r_out_k_enable_output_gate_vector;

  // Transfer strobes for the RHO input.
  reg rho_in_i_enable_output_gate_vector;
  reg rho_in_m_enable_output_gate_vector;

  // Transfer strobes for the RHO output.
  wire rho_out_i_enable_output_gate_vector;
  wire rho_out_m_enable_output_gate_vector;

  // Transfer strobes for the XI input.
  reg xi_in_enable_output_gate_vector;

  // Transfer strobes for the XI output.
  wire xi_out_enable_output_gate_vector;

  // Transfer strobes for the H input.
  reg h_in_enable_output_gate_vector;

  // Transfer strobes for the H output.
  wire h_out_enable_output_gate_vector;

  // Transfer strobes for the O output.
  wire o_out_enable_output_gate_vector;

  // DATA
  // Dimension limits for the controller.
  reg [CONTROL_SIZE-1:0] size_x_in_output_gate_vector;
  reg [CONTROL_SIZE-1:0] size_w_in_output_gate_vector;
  reg [CONTROL_SIZE-1:0] size_l_in_output_gate_vector;
  reg [CONTROL_SIZE-1:0] size_r_in_output_gate_vector;
  reg [CONTROL_SIZE-1:0] size_s_in_output_gate_vector;
  reg [CONTROL_SIZE-1:0] size_m_in_output_gate_vector;

  // Working values for w input output gate vector.
  reg [DATA_SIZE-1:0] w_in_output_gate_vector;
  reg [DATA_SIZE-1:0] x_in_output_gate_vector;

  // Working values for k input output gate vector.
  reg [DATA_SIZE-1:0] k_in_output_gate_vector;
  reg [DATA_SIZE-1:0] r_in_output_gate_vector;

  // Working values for u input output gate vector.
  reg [DATA_SIZE-1:0] u_in_output_gate_vector;
  reg [DATA_SIZE-1:0] h_in_output_gate_vector;

  // Working values for d input output gate vector.
  reg [DATA_SIZE-1:0] d_in_output_gate_vector;
  reg [DATA_SIZE-1:0] rho_in_output_gate_vector;

  // Working values for v input output gate vector.
  reg [DATA_SIZE-1:0] v_in_output_gate_vector;
  reg [DATA_SIZE-1:0] xi_in_output_gate_vector;

  // Local storage for b input output gate vector.
  reg [DATA_SIZE-1:0] b_in_output_gate_vector;

  // Local storage for o output gate vector.
  wire [DATA_SIZE-1:0] o_out_output_gate_vector;

  // FORGET GATE VECTOR
  // CONTROL
  // Request a new operation from the forget gate vector.
  reg  start_forget_gate_vector;
  // Completion indication from the forget gate vector.
  wire ready_forget_gate_vector;

  // Transfer strobes for the W input.
  reg w_in_l_enable_forget_gate_vector;
  reg w_in_x_enable_forget_gate_vector;

  // Transfer strobes for the W output.
  wire w_out_l_enable_forget_gate_vector;
  wire w_out_x_enable_forget_gate_vector;

  // Transfer strobes for the K input.
  reg k_in_i_enable_forget_gate_vector;
  reg k_in_l_enable_forget_gate_vector;
  reg k_in_k_enable_forget_gate_vector;

  // Transfer strobes for the K output.
  wire k_out_i_enable_forget_gate_vector;
  wire k_out_l_enable_forget_gate_vector;
  wire k_out_k_enable_forget_gate_vector;

  // Transfer strobes for the D input.
  reg d_in_i_enable_forget_gate_vector;
  reg d_in_l_enable_forget_gate_vector;
  reg d_in_m_enable_forget_gate_vector;

  // Transfer strobes for the D output.
  wire d_out_i_enable_forget_gate_vector;
  wire d_out_l_enable_forget_gate_vector;
  wire d_out_m_enable_forget_gate_vector;

  // Transfer strobes for the U input.
  reg u_in_l_enable_forget_gate_vector;
  reg u_in_p_enable_forget_gate_vector;

  // Transfer strobes for the U output.
  wire u_out_l_enable_forget_gate_vector;
  wire u_out_p_enable_forget_gate_vector;

  // Transfer strobes for the V input.
  reg v_in_l_enable_forget_gate_vector;
  reg v_in_s_enable_forget_gate_vector;

  // Transfer strobes for the V output.
  wire v_out_l_enable_forget_gate_vector;
  wire v_out_s_enable_forget_gate_vector;

  // Transfer strobes for the B input.
  reg b_in_enable_forget_gate_vector;

  // Transfer strobes for the B output.
  wire b_out_enable_forget_gate_vector;

  // Transfer strobes for the X input.
  reg x_in_enable_forget_gate_vector;

  // Transfer strobes for the X output.
  wire x_out_enable_forget_gate_vector;

  // Transfer strobes for the R input.
  reg r_in_i_enable_forget_gate_vector;
  reg r_in_k_enable_forget_gate_vector;

  // Transfer strobes for the R output.
  wire r_out_i_enable_forget_gate_vector;
  wire r_out_k_enable_forget_gate_vector;

  // Transfer strobes for the RHO input.
  reg rho_in_i_enable_forget_gate_vector;
  reg rho_in_m_enable_forget_gate_vector;

  // Transfer strobes for the RHO output.
  wire rho_out_i_enable_forget_gate_vector;
  wire rho_out_m_enable_forget_gate_vector;

  // Transfer strobes for the XI input.
  reg xi_in_enable_forget_gate_vector;

  // Transfer strobes for the XI output.
  wire xi_out_enable_forget_gate_vector;

  // Transfer strobes for the H input.
  reg h_in_enable_forget_gate_vector;

  // Transfer strobes for the H output.
  wire h_out_enable_forget_gate_vector;

  // Transfer strobes for the F output.
  wire f_out_enable_forget_gate_vector;

  // DATA
  // Dimension limits for the controller.
  reg [CONTROL_SIZE-1:0] size_x_in_forget_gate_vector;
  reg [CONTROL_SIZE-1:0] size_w_in_forget_gate_vector;
  reg [CONTROL_SIZE-1:0] size_l_in_forget_gate_vector;
  reg [CONTROL_SIZE-1:0] size_r_in_forget_gate_vector;
  reg [CONTROL_SIZE-1:0] size_s_in_forget_gate_vector;
  reg [CONTROL_SIZE-1:0] size_m_in_forget_gate_vector;

  // Working values for w input forget gate vector.
  reg [DATA_SIZE-1:0] w_in_forget_gate_vector;
  reg [DATA_SIZE-1:0] x_in_forget_gate_vector;

  // Working values for k input forget gate vector.
  reg [DATA_SIZE-1:0] k_in_forget_gate_vector;
  reg [DATA_SIZE-1:0] r_in_forget_gate_vector;

  // Working values for u input forget gate vector.
  reg [DATA_SIZE-1:0] u_in_forget_gate_vector;
  reg [DATA_SIZE-1:0] h_in_forget_gate_vector;

  // Working values for d input forget gate vector.
  reg [DATA_SIZE-1:0] d_in_forget_gate_vector;
  reg [DATA_SIZE-1:0] rho_in_forget_gate_vector;

  // Working values for v input forget gate vector.
  reg [DATA_SIZE-1:0] v_in_forget_gate_vector;
  reg [DATA_SIZE-1:0] xi_in_forget_gate_vector;

  // Local storage for b input forget gate vector.
  reg [DATA_SIZE-1:0] b_in_forget_gate_vector;

  // Local storage for f output forget gate vector.
  wire [DATA_SIZE-1:0] f_out_forget_gate_vector;

  // STATE GATE VECTOR
  // CONTROL
  // Request a new operation from the state gate vector.
  reg  start_state_gate_vector;
  // Completion indication from the state gate vector.
  wire ready_state_gate_vector;

  // Transfer strobes for the I input.
  reg i_in_enable_state_gate_vector;
  reg f_in_enable_state_gate_vector;
  reg a_in_enable_state_gate_vector;

  // Transfer strobes for the I output.
  wire i_out_enable_state_gate_vector;
  wire f_out_enable_state_gate_vector;
  wire a_out_enable_state_gate_vector;

  // Transfer strobes for the S input.
  reg s_in_enable_state_gate_vector;

  // Transfer strobes for the S output.
  wire s_out_enable_state_gate_vector;

  // DATA
  // Size of dimension L.
  reg [CONTROL_SIZE-1:0] size_l_in_state_gate_vector;

  // Working values for s input state gate vector.
  reg [DATA_SIZE-1:0] s_in_state_gate_vector;
  reg [DATA_SIZE-1:0] i_in_state_gate_vector;
  reg [DATA_SIZE-1:0] f_in_state_gate_vector;
  reg [DATA_SIZE-1:0] a_in_state_gate_vector;

  // Local storage for s output state gate vector.
  wire [DATA_SIZE-1:0] s_out_state_gate_vector;

  // HIDDEN GATE VECTOR
  // CONTROL
  // Request a new operation from the hidden gate vector.
  reg  start_hidden_gate_vector;
  // Completion indication from the hidden gate vector.
  wire ready_hidden_gate_vector;

  // Transfer strobes for the S input.
  reg s_in_enable_hidden_gate_vector;
  reg o_in_enable_hidden_gate_vector;

  // Transfer strobes for the S output.
  wire s_out_enable_hidden_gate_vector;
  wire o_out_enable_hidden_gate_vector;

  // Transfer strobes for the H output.
  wire h_out_enable_hidden_gate_vector;

  // DATA
  // Size of dimension L.
  reg [CONTROL_SIZE-1:0] size_l_in_hidden_gate_vector;

  // Working values for s input hidden gate vector.
  reg [DATA_SIZE-1:0] s_in_hidden_gate_vector;
  reg [DATA_SIZE-1:0] o_in_hidden_gate_vector;

  // Local storage for h output hidden gate vector.
  wire [DATA_SIZE-1:0] h_out_hidden_gate_vector;

  // Resolve independent process drivers as in std_logic.
  reg h_out_enable_h_in_driver;
  reg h_out_enable_h_out_driver;
  assign h_out_enable = h_out_enable_h_in_driver;
  assign h_out_enable = h_out_enable_h_out_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // CONTROL
  // Sequence the w input state machine.
  always @(posedge clk or negedge rst) begin : p_w_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      w_out_x_enable <= 1'b0;
      w_out_l_enable <= 1'b0;

      // Control Internal
      index_x_w_in_loop <= ZERO_CONTROL;
      index_l_w_in_loop <= ZERO_CONTROL;

      data_w_in_enable_int <= 1'b0;

    end else begin
      case (controller_w_in_fsm_int)
        STATE_STARTER_W_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            w_out_x_enable <= 1'b1;
            w_out_l_enable <= 1'b1;

            // Control Internal
            index_x_w_in_loop <= ZERO_CONTROL;
            index_l_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= 1'b0;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_X;
          end else begin
            // Control Outputs
            w_out_x_enable <= 1'b0;
            w_out_l_enable <= 1'b0;
          end

        end
        STATE_INPUT_W_IN_X: begin  // STEP 1

          if ((w_in_x_enable == 1'b1) && (w_in_l_enable == 1'b1)) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_x_w_in_loop, index_l_w_in_loop)] <= w_in;

            // FSM Control
            controller_w_in_fsm_int <= STATE_CLEAN_W_IN_L;
          end

          // Control Outputs
          w_out_x_enable <= 1'b0;
          w_out_l_enable <= 1'b0;

        end
        STATE_INPUT_W_IN_L: begin  // STEP 2

          if (w_in_l_enable == 1'b1) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_x_w_in_loop, index_l_w_in_loop)] <= w_in;

            // FSM Control
            if (index_l_w_in_loop == size_l_in - ONE_CONTROL) begin
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_X;
            end else begin
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_L;
            end
          end

          // Control Outputs
          w_out_l_enable <= 1'b0;

        end
        STATE_CLEAN_W_IN_X: begin  // STEP 3

          if ((index_x_w_in_loop == size_x_in - ONE_CONTROL) && (index_l_w_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            w_out_x_enable <= 1'b1;
            w_out_l_enable <= 1'b1;

            // Control Internal
            index_x_w_in_loop <= ZERO_CONTROL;
            index_l_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= 1'b1;

            // FSM Control
            controller_w_in_fsm_int <= STATE_STARTER_W_IN;
          end else
            if ((index_x_w_in_loop < size_x_in - ONE_CONTROL) && (index_l_w_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            w_out_x_enable <= 1'b1;
            w_out_l_enable <= 1'b1;

            // Control Internal
            index_x_w_in_loop <= index_x_w_in_loop + ONE_CONTROL;
            index_l_w_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_X;
          end

        end
        STATE_CLEAN_W_IN_L: begin  // STEP 4

          if (index_l_w_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            w_out_l_enable <= 1'b1;

            // Control Internal
            index_l_w_in_loop <= index_l_w_in_loop + ONE_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_L;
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
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_L;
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
            controller_k_in_fsm_int <= STATE_CLEAN_K_IN_I;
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
            if (index_k_k_in_loop == size_l_in - ONE_CONTROL) begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_I;
            end else begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_L;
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
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_L;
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
            controller_d_in_fsm_int <= STATE_CLEAN_D_IN_I;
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
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_I;
            end else begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_L;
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
            if ((index_l_d_in_loop == size_l_in - ONE_CONTROL) && (index_m_d_in_loop == size_w_in - ONE_CONTROL)) begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_I;
            end else if (index_m_d_in_loop == size_w_in - ONE_CONTROL) begin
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
      h_out_enable_h_in_driver <= 1'b0;

      // Control Internal
      index_l_h_in_loop <= ZERO_CONTROL;

      data_h_in_enable_int <= 1'b0;

    end else begin
      case (controller_h_in_fsm_int)
        STATE_STARTER_H_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            h_out_enable_h_in_driver <= 1'b1;

            // Control Internal
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= 1'b0;

            // FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_L;
          end else begin
            // Control Outputs
            h_out_enable_h_in_driver <= 1'b0;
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
          h_out_enable_h_in_driver <= 1'b0;

        end
        STATE_CLEAN_H_IN_L: begin  // STEP 2

          if (index_l_h_in_loop == size_l_in - ONE_CONTROL) begin
            // Control Outputs
            h_out_enable_h_in_driver <= 1'b1;

            // Control Internal
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= 1'b1;

            // FSM Control
            controller_h_in_fsm_int <= STATE_STARTER_H_IN;
          end else if (index_l_h_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            h_out_enable_h_in_driver <= 1'b1;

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

  // Sequence the h output state machine.
  always @(posedge clk or negedge rst) begin : p_h_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      h_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      h_out_enable_h_out_driver <= 1'b0;

      // Control Internal
      index_l_h_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_h_out_fsm_int)
        STATE_STARTER_H_OUT: begin  // STEP 0
          if (data_w_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1 && data_u_in_enable_int == 1'b1 &&
              data_d_in_enable_int == 1'b1 && data_b_in_enable_int == 1'b1 && data_x_in_enable_int == 1'b1 &&
              data_xi_in_enable_int == 1'b1 && data_rho_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1) begin
            // Data Internal

            // Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end

        end
        STATE_CLEAN_H_OUT_L: begin  // STEP 1
          // Control Outputs
          h_out_enable_h_out_driver <= 1'b0;

          // FSM Control
          controller_h_out_fsm_int <= STATE_OUTPUT_H_OUT_L;

        end
        STATE_OUTPUT_H_OUT_L: begin  // STEP 2

          if (index_l_h_out_loop == size_l_in - ONE_CONTROL) begin
            // Data Outputs
            h_out <= vector_h_out_int[index_l_h_out_loop];

            // Control Outputs
            ready <= 1'b1;

            h_out_enable_h_out_driver <= 1'b1;

            // Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STATE_STARTER_H_OUT;
          end else if (index_l_h_out_loop < size_l_in - ONE_CONTROL) begin
            // Data Outputs
            h_out <= vector_h_out_int[index_l_h_out_loop];

            // Control Outputs
            h_out_enable_h_out_driver <= 1'b1;

            // Control Internal
            index_l_h_out_loop <= index_l_h_out_loop + ONE_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end

        end
        default: begin
          // FSM Control
          controller_h_out_fsm_int <= STATE_STARTER_H_OUT;
        end
      endcase
    end
  end

  // ACTIVATION GATE VECTOR
  accelerator_activation_gate_vector #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_activation_gate_vector (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_activation_gate_vector),
    .ready(ready_activation_gate_vector),

    .w_in_l_enable(w_in_l_enable_activation_gate_vector),
    .w_in_x_enable(w_in_x_enable_activation_gate_vector),

    .w_out_l_enable(w_out_l_enable_activation_gate_vector),
    .w_out_x_enable(w_out_x_enable_activation_gate_vector),

    .k_in_i_enable(k_in_i_enable_activation_gate_vector),
    .k_in_l_enable(k_in_l_enable_activation_gate_vector),
    .k_in_k_enable(k_in_k_enable_activation_gate_vector),

    .k_out_i_enable(k_out_i_enable_activation_gate_vector),
    .k_out_l_enable(k_out_l_enable_activation_gate_vector),
    .k_out_k_enable(k_out_k_enable_activation_gate_vector),

    .d_in_i_enable(d_in_i_enable_activation_gate_vector),
    .d_in_l_enable(d_in_l_enable_activation_gate_vector),
    .d_in_m_enable(d_in_m_enable_activation_gate_vector),

    .d_out_i_enable(d_out_i_enable_activation_gate_vector),
    .d_out_l_enable(d_out_l_enable_activation_gate_vector),
    .d_out_m_enable(d_out_m_enable_activation_gate_vector),

    .u_in_l_enable(u_in_l_enable_activation_gate_vector),
    .u_in_p_enable(u_in_p_enable_activation_gate_vector),

    .u_out_l_enable(u_out_l_enable_activation_gate_vector),
    .u_out_p_enable(u_out_p_enable_activation_gate_vector),

    .v_in_l_enable(v_in_l_enable_activation_gate_vector),
    .v_in_s_enable(v_in_s_enable_activation_gate_vector),

    .v_out_l_enable(v_out_l_enable_activation_gate_vector),
    .v_out_s_enable(v_out_s_enable_activation_gate_vector),

    .b_in_enable(b_in_enable_activation_gate_vector),

    .b_out_enable(b_out_enable_activation_gate_vector),

    .x_in_enable(x_in_enable_activation_gate_vector),

    .x_out_enable(x_out_enable_activation_gate_vector),

    .r_in_i_enable(r_in_i_enable_activation_gate_vector),
    .r_in_k_enable(r_in_k_enable_activation_gate_vector),

    .r_out_i_enable(r_out_i_enable_activation_gate_vector),
    .r_out_k_enable(r_out_k_enable_activation_gate_vector),

    .rho_in_i_enable(rho_in_i_enable_activation_gate_vector),
    .rho_in_m_enable(rho_in_m_enable_activation_gate_vector),

    .rho_out_i_enable(rho_out_i_enable_activation_gate_vector),
    .rho_out_m_enable(rho_out_m_enable_activation_gate_vector),

    .xi_in_enable(xi_in_enable_activation_gate_vector),

    .xi_out_enable(xi_out_enable_activation_gate_vector),

    .h_in_enable(h_in_enable_activation_gate_vector),

    .h_out_enable(h_out_enable_activation_gate_vector),

    .a_out_enable(a_out_enable_activation_gate_vector),

    // DATA
    .size_x_in(size_x_in_activation_gate_vector),
    .size_w_in(size_w_in_activation_gate_vector),
    .size_l_in(size_l_in_activation_gate_vector),
    .size_r_in(size_r_in_activation_gate_vector),
    .size_s_in(size_s_in_activation_gate_vector),
    .size_m_in(size_m_in_activation_gate_vector),

    .w_in(w_in_activation_gate_vector),
    .x_in(x_in_activation_gate_vector),

    .k_in(k_in_activation_gate_vector),
    .r_in(r_in_activation_gate_vector),

    .d_in  (d_in_activation_gate_vector),
    .rho_in(rho_in_activation_gate_vector),

    .u_in(u_in_activation_gate_vector),
    .h_in(h_in_activation_gate_vector),

    .v_in (v_in_activation_gate_vector),
    .xi_in(xi_in_activation_gate_vector),

    .b_in(b_in_activation_gate_vector),

    .a_out(a_out_activation_gate_vector)
  );

  // INTPUT GATE VECTOR
  accelerator_input_gate_vector #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_input_gate_vector (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_input_gate_vector),
    .ready(ready_input_gate_vector),

    .w_in_l_enable(w_in_l_enable_input_gate_vector),
    .w_in_x_enable(w_in_x_enable_input_gate_vector),

    .w_out_l_enable(w_out_l_enable_input_gate_vector),
    .w_out_x_enable(w_out_x_enable_input_gate_vector),

    .k_in_i_enable(k_in_i_enable_input_gate_vector),
    .k_in_l_enable(k_in_l_enable_input_gate_vector),
    .k_in_k_enable(k_in_k_enable_input_gate_vector),

    .k_out_i_enable(k_out_i_enable_input_gate_vector),
    .k_out_l_enable(k_out_l_enable_input_gate_vector),
    .k_out_k_enable(k_out_k_enable_input_gate_vector),

    .d_in_i_enable(d_in_i_enable_input_gate_vector),
    .d_in_l_enable(d_in_l_enable_input_gate_vector),
    .d_in_m_enable(d_in_m_enable_input_gate_vector),

    .d_out_i_enable(d_out_i_enable_input_gate_vector),
    .d_out_l_enable(d_out_l_enable_input_gate_vector),
    .d_out_m_enable(d_out_m_enable_input_gate_vector),

    .u_in_l_enable(u_in_l_enable_input_gate_vector),
    .u_in_p_enable(u_in_p_enable_input_gate_vector),

    .u_out_l_enable(u_out_l_enable_input_gate_vector),
    .u_out_p_enable(u_out_p_enable_input_gate_vector),

    .v_in_l_enable(v_in_l_enable_input_gate_vector),
    .v_in_s_enable(v_in_s_enable_input_gate_vector),

    .v_out_l_enable(v_out_l_enable_input_gate_vector),
    .v_out_s_enable(v_out_s_enable_input_gate_vector),

    .b_in_enable(b_in_enable_input_gate_vector),

    .b_out_enable(b_out_enable_input_gate_vector),

    .x_in_enable(x_in_enable_input_gate_vector),

    .x_out_enable(x_out_enable_input_gate_vector),

    .r_in_i_enable(r_in_i_enable_input_gate_vector),
    .r_in_k_enable(r_in_k_enable_input_gate_vector),

    .r_out_i_enable(r_out_i_enable_input_gate_vector),
    .r_out_k_enable(r_out_k_enable_input_gate_vector),

    .rho_in_i_enable(rho_in_i_enable_input_gate_vector),
    .rho_in_m_enable(rho_in_m_enable_input_gate_vector),

    .rho_out_i_enable(rho_out_i_enable_input_gate_vector),
    .rho_out_m_enable(rho_out_m_enable_input_gate_vector),

    .xi_in_enable(xi_in_enable_input_gate_vector),

    .xi_out_enable(xi_out_enable_input_gate_vector),

    .h_in_enable(h_in_enable_input_gate_vector),

    .h_out_enable(h_out_enable_input_gate_vector),

    .i_out_enable(i_out_enable_input_gate_vector),

    // DATA
    .size_x_in(size_x_in_input_gate_vector),
    .size_w_in(size_w_in_input_gate_vector),
    .size_l_in(size_l_in_input_gate_vector),
    .size_r_in(size_r_in_input_gate_vector),
    .size_s_in(size_s_in_input_gate_vector),
    .size_m_in(size_m_in_input_gate_vector),

    .w_in(w_in_input_gate_vector),
    .x_in(x_in_input_gate_vector),

    .k_in(k_in_input_gate_vector),
    .r_in(r_in_input_gate_vector),

    .d_in  (d_in_input_gate_vector),
    .rho_in(rho_in_input_gate_vector),

    .u_in(u_in_input_gate_vector),
    .h_in(h_in_input_gate_vector),

    .v_in (v_in_input_gate_vector),
    .xi_in(xi_in_input_gate_vector),

    .b_in(b_in_input_gate_vector),

    .i_out(i_out_input_gate_vector)
  );

  // OUTPUT GATE VECTOR
  accelerator_output_gate_vector #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_output_gate_vector (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_output_gate_vector),
    .ready(ready_output_gate_vector),

    .w_in_l_enable(w_in_l_enable_output_gate_vector),
    .w_in_x_enable(w_in_x_enable_output_gate_vector),

    .w_out_l_enable(w_out_l_enable_output_gate_vector),
    .w_out_x_enable(w_out_x_enable_output_gate_vector),

    .k_in_i_enable(k_in_i_enable_output_gate_vector),
    .k_in_l_enable(k_in_l_enable_output_gate_vector),
    .k_in_k_enable(k_in_k_enable_output_gate_vector),

    .k_out_i_enable(k_out_i_enable_output_gate_vector),
    .k_out_l_enable(k_out_l_enable_output_gate_vector),
    .k_out_k_enable(k_out_k_enable_output_gate_vector),

    .d_in_i_enable(d_in_i_enable_output_gate_vector),
    .d_in_l_enable(d_in_l_enable_output_gate_vector),
    .d_in_m_enable(d_in_m_enable_output_gate_vector),

    .d_out_i_enable(d_out_i_enable_output_gate_vector),
    .d_out_l_enable(d_out_l_enable_output_gate_vector),
    .d_out_m_enable(d_out_m_enable_output_gate_vector),

    .u_in_l_enable(u_in_l_enable_output_gate_vector),
    .u_in_p_enable(u_in_p_enable_output_gate_vector),

    .u_out_l_enable(u_out_l_enable_output_gate_vector),
    .u_out_p_enable(u_out_p_enable_output_gate_vector),

    .v_in_l_enable(v_in_l_enable_output_gate_vector),
    .v_in_s_enable(v_in_s_enable_output_gate_vector),

    .v_out_l_enable(v_out_l_enable_output_gate_vector),
    .v_out_s_enable(v_out_s_enable_output_gate_vector),

    .b_in_enable(b_in_enable_output_gate_vector),

    .b_out_enable(b_out_enable_output_gate_vector),

    .x_in_enable(x_in_enable_output_gate_vector),

    .x_out_enable(x_out_enable_output_gate_vector),

    .r_in_i_enable(r_in_i_enable_output_gate_vector),
    .r_in_k_enable(r_in_k_enable_output_gate_vector),

    .r_out_i_enable(r_out_i_enable_output_gate_vector),
    .r_out_k_enable(r_out_k_enable_output_gate_vector),

    .rho_in_i_enable(rho_in_i_enable_output_gate_vector),
    .rho_in_m_enable(rho_in_m_enable_output_gate_vector),

    .rho_out_i_enable(rho_out_i_enable_output_gate_vector),
    .rho_out_m_enable(rho_out_m_enable_output_gate_vector),

    .xi_in_enable(xi_in_enable_output_gate_vector),

    .xi_out_enable(xi_out_enable_output_gate_vector),

    .h_in_enable(h_in_enable_output_gate_vector),

    .h_out_enable(h_out_enable_output_gate_vector),

    .o_out_enable(o_out_enable_output_gate_vector),

    // DATA
    .size_x_in(size_x_in_output_gate_vector),
    .size_w_in(size_w_in_output_gate_vector),
    .size_l_in(size_l_in_output_gate_vector),
    .size_r_in(size_r_in_output_gate_vector),
    .size_s_in(size_s_in_output_gate_vector),
    .size_m_in(size_m_in_output_gate_vector),

    .w_in(w_in_output_gate_vector),
    .x_in(x_in_output_gate_vector),

    .k_in(k_in_output_gate_vector),
    .r_in(r_in_output_gate_vector),

    .d_in  (d_in_output_gate_vector),
    .rho_in(rho_in_output_gate_vector),

    .u_in(u_in_output_gate_vector),
    .h_in(h_in_output_gate_vector),

    .v_in (v_in_output_gate_vector),
    .xi_in(xi_in_output_gate_vector),

    .b_in(b_in_output_gate_vector),

    .o_out(o_out_output_gate_vector)
  );

  // FORGET GATE VECTOR
  accelerator_forget_gate_vector #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_forget_gate_vector (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_forget_gate_vector),
    .ready(ready_forget_gate_vector),

    .w_in_l_enable(w_in_l_enable_forget_gate_vector),
    .w_in_x_enable(w_in_x_enable_forget_gate_vector),

    .w_out_l_enable(w_out_l_enable_forget_gate_vector),
    .w_out_x_enable(w_out_x_enable_forget_gate_vector),

    .k_in_i_enable(k_in_i_enable_forget_gate_vector),
    .k_in_l_enable(k_in_l_enable_forget_gate_vector),
    .k_in_k_enable(k_in_k_enable_forget_gate_vector),

    .k_out_i_enable(k_out_i_enable_forget_gate_vector),
    .k_out_l_enable(k_out_l_enable_forget_gate_vector),
    .k_out_k_enable(k_out_k_enable_forget_gate_vector),

    .d_in_i_enable(d_in_i_enable_forget_gate_vector),
    .d_in_l_enable(d_in_l_enable_forget_gate_vector),
    .d_in_m_enable(d_in_m_enable_forget_gate_vector),

    .d_out_i_enable(d_out_i_enable_forget_gate_vector),
    .d_out_l_enable(d_out_l_enable_forget_gate_vector),
    .d_out_m_enable(d_out_m_enable_forget_gate_vector),

    .u_in_l_enable(u_in_l_enable_forget_gate_vector),
    .u_in_p_enable(u_in_p_enable_forget_gate_vector),

    .u_out_l_enable(u_out_l_enable_forget_gate_vector),
    .u_out_p_enable(u_out_p_enable_forget_gate_vector),

    .v_in_l_enable(v_in_l_enable_forget_gate_vector),
    .v_in_s_enable(v_in_s_enable_forget_gate_vector),

    .v_out_l_enable(v_out_l_enable_forget_gate_vector),
    .v_out_s_enable(v_out_s_enable_forget_gate_vector),

    .b_in_enable(b_in_enable_forget_gate_vector),

    .b_out_enable(b_out_enable_forget_gate_vector),

    .x_in_enable(x_in_enable_forget_gate_vector),

    .x_out_enable(x_out_enable_forget_gate_vector),

    .r_in_i_enable(r_in_i_enable_forget_gate_vector),
    .r_in_k_enable(r_in_k_enable_forget_gate_vector),

    .r_out_i_enable(r_out_i_enable_forget_gate_vector),
    .r_out_k_enable(r_out_k_enable_forget_gate_vector),

    .rho_in_i_enable(rho_in_i_enable_forget_gate_vector),
    .rho_in_m_enable(rho_in_m_enable_forget_gate_vector),

    .rho_out_i_enable(rho_out_i_enable_forget_gate_vector),
    .rho_out_m_enable(rho_out_m_enable_forget_gate_vector),

    .xi_in_enable(xi_in_enable_forget_gate_vector),

    .xi_out_enable(xi_out_enable_forget_gate_vector),

    .h_in_enable(h_in_enable_forget_gate_vector),

    .h_out_enable(h_out_enable_forget_gate_vector),

    .f_out_enable(f_out_enable_forget_gate_vector),

    // DATA
    .size_x_in(size_x_in_forget_gate_vector),
    .size_w_in(size_w_in_forget_gate_vector),
    .size_l_in(size_l_in_forget_gate_vector),
    .size_r_in(size_r_in_forget_gate_vector),
    .size_s_in(size_s_in_forget_gate_vector),
    .size_m_in(size_m_in_forget_gate_vector),

    .w_in(w_in_forget_gate_vector),
    .x_in(x_in_forget_gate_vector),

    .k_in(k_in_forget_gate_vector),
    .r_in(r_in_forget_gate_vector),

    .d_in  (d_in_forget_gate_vector),
    .rho_in(rho_in_forget_gate_vector),

    .u_in(u_in_forget_gate_vector),
    .h_in(h_in_forget_gate_vector),

    .v_in (v_in_forget_gate_vector),
    .xi_in(xi_in_forget_gate_vector),

    .b_in(b_in_forget_gate_vector),

    .f_out(f_out_forget_gate_vector)
  );

  // STATE GATE VECTOR
  accelerator_state_gate_vector #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_state_gate_vector (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_state_gate_vector),
    .ready(ready_state_gate_vector),

    .i_in_enable(i_in_enable_state_gate_vector),
    .f_in_enable(f_in_enable_state_gate_vector),
    .a_in_enable(a_in_enable_state_gate_vector),

    .i_out_enable(i_out_enable_state_gate_vector),
    .f_out_enable(f_out_enable_state_gate_vector),
    .a_out_enable(a_out_enable_state_gate_vector),

    .s_in_enable(s_in_enable_state_gate_vector),

    .s_out_enable(s_out_enable_state_gate_vector),

    // DATA
    .size_l_in(size_l_in_state_gate_vector),

    .s_in(s_in_state_gate_vector),
    .i_in(i_in_state_gate_vector),
    .f_in(f_in_state_gate_vector),
    .a_in(a_in_state_gate_vector),

    .s_out(s_out_state_gate_vector)
  );

  // HIDDEN GATE VECTOR
  accelerator_hidden_gate_vector #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_hidden_gate_vector (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_hidden_gate_vector),
    .ready(ready_hidden_gate_vector),

    .s_in_enable(s_in_enable_hidden_gate_vector),
    .o_in_enable(o_in_enable_hidden_gate_vector),

    .s_out_enable(s_out_enable_hidden_gate_vector),
    .o_out_enable(o_out_enable_hidden_gate_vector),

    .h_out_enable(h_out_enable_hidden_gate_vector),

    // DATA
    .size_l_in(size_l_in_hidden_gate_vector),

    .s_in(s_in_hidden_gate_vector),
    .o_in(o_in_hidden_gate_vector),

    .h_out(h_out_hidden_gate_vector)
  );

endmodule
