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

// Control the activation trainer operation through the START and READY handshake.
module accelerator_activation_trainer #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the activation trainer.
  input       start,
  output wire ready,

  // Transfer strobes for the X input.
  input x_in_t_enable,
  input x_in_x_enable,

  // Transfer strobes for the X output.
  output reg x_out_t_enable,
  output reg x_out_x_enable,

  // Transfer strobes for the R input.
  input r_in_t_enable,
  input r_in_i_enable,
  input r_in_k_enable,

  // Transfer strobes for the R output.
  output reg r_out_t_enable,
  output reg r_out_i_enable,
  output reg r_out_k_enable,

  // Transfer strobes for the RHO input.
  input rho_in_t_enable,
  input rho_in_i_enable,
  input rho_in_m_enable,

  // Transfer strobes for the RHO output.
  output reg rho_out_t_enable,
  output reg rho_out_i_enable,
  output reg rho_out_m_enable,

  // Transfer strobes for the XI input.
  input xi_in_t_enable,
  input xi_in_s_enable,

  // Transfer strobes for the XI output.
  output reg xi_out_t_enable,
  output reg xi_out_s_enable,

  // Transfer strobes for the H input.
  input h_in_t_enable,
  input h_in_l_enable,

  // Transfer strobes for the H output.
  output reg h_out_t_enable,
  output reg h_out_l_enable,

  // Transfer strobes for the A input.
  input a_in_t_enable,
  input a_in_l_enable,

  // Transfer strobes for the A output.
  output reg a_out_t_enable,
  output reg a_out_l_enable,

  // Transfer strobes for the I input.
  input i_in_t_enable,
  input i_in_l_enable,

  // Transfer strobes for the I output.
  output reg i_out_t_enable,
  output reg i_out_l_enable,

  // Transfer strobes for the S input.
  input s_in_t_enable,
  input s_in_l_enable,

  // Transfer strobes for the S output.
  output reg s_out_t_enable,
  output reg s_out_l_enable,

  // Transfer strobes for the W output.
  output reg w_out_l_enable,
  output reg w_out_x_enable,

  // Transfer strobes for the K output.
  output reg k_out_l_enable,
  output reg k_out_i_enable,
  output reg k_out_k_enable,

  // Transfer strobes for the D output.
  output reg d_out_l_enable,
  output reg d_out_i_enable,
  output reg d_out_m_enable,

  // Transfer strobes for the U output.
  output reg u_out_l_enable,
  output reg u_out_p_enable,

  // Transfer strobes for the V output.
  output reg v_out_l_enable,
  output reg v_out_s_enable,

  // Transfer strobes for the B output along dimension L.
  output reg b_out_l_enable,

  // DATA
  // Dimension limits for the activation trainer.
  input [CONTROL_SIZE-1:0] size_t_in,
  input [CONTROL_SIZE-1:0] size_x_in,
  input [CONTROL_SIZE-1:0] size_w_in,
  input [CONTROL_SIZE-1:0] size_l_in,
  input [CONTROL_SIZE-1:0] size_r_in,
  input [CONTROL_SIZE-1:0] size_s_in,
  input [CONTROL_SIZE-1:0] size_m_in,

  // Input data for the X channel.
  input [DATA_SIZE-1:0] x_in,
  input [DATA_SIZE-1:0] r_in,
  input [DATA_SIZE-1:0] rho_in,
  input [DATA_SIZE-1:0] xi_in,
  input [DATA_SIZE-1:0] h_in,

  // Input data for the A channel.
  input [DATA_SIZE-1:0] a_in,
  input [DATA_SIZE-1:0] i_in,
  input [DATA_SIZE-1:0] s_in,

  // Output data for the W channel.
  output reg [DATA_SIZE-1:0] w_out,
  output reg [DATA_SIZE-1:0] d_out,
  output reg [DATA_SIZE-1:0] k_out,
  output reg [DATA_SIZE-1:0] u_out,
  output reg [DATA_SIZE-1:0] v_out,
  output reg [DATA_SIZE-1:0] b_out
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;
  import accelerator_lstm_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  // Legal phases of the controller x in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_X_IN,
    STATE_INPUT_X_IN_T,
    STATE_INPUT_X_IN_X,
    STATE_CLEAN_X_IN_T,
    STATE_CLEAN_X_IN_X
  } controller_x_in_fsm_t;

  // Legal phases of the controller r in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_R_IN,
    STATE_INPUT_R_IN_T,
    STATE_INPUT_R_IN_I,
    STATE_INPUT_R_IN_K,
    STATE_CLEAN_R_IN_T,
    STATE_CLEAN_R_IN_I,
    STATE_CLEAN_R_IN_K
  } controller_r_in_fsm_t;

  // Legal phases of the controller rho in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_RHO_IN,
    STATE_INPUT_RHO_IN_T,
    STATE_INPUT_RHO_IN_I,
    STATE_INPUT_RHO_IN_M,
    STATE_CLEAN_RHO_IN_T,
    STATE_CLEAN_RHO_IN_I,
    STATE_CLEAN_RHO_IN_M
  } controller_rho_in_fsm_t;

  // Legal phases of the controller xi in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_XI_IN,
    STATE_INPUT_XI_IN_T,
    STATE_INPUT_XI_IN_S,
    STATE_CLEAN_XI_IN_T,
    STATE_CLEAN_XI_IN_S
  } controller_xi_in_fsm_t;

  // Legal phases of the controller h in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_H_IN,
    STATE_INPUT_H_IN_T,
    STATE_INPUT_H_IN_L,
    STATE_CLEAN_H_IN_T,
    STATE_CLEAN_H_IN_L
  } controller_h_in_fsm_t;

  // Legal phases of the controller a in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_A_IN,
    STATE_INPUT_A_IN_T,
    STATE_INPUT_A_IN_L,
    STATE_CLEAN_A_IN_T,
    STATE_CLEAN_A_IN_L
  } controller_a_in_fsm_t;

  // Legal phases of the controller i in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_I_IN,
    STATE_INPUT_I_IN_T,
    STATE_INPUT_I_IN_L,
    STATE_CLEAN_I_IN_T,
    STATE_CLEAN_I_IN_L
  } controller_i_in_fsm_t;

  // Legal phases of the controller s in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_S_IN,
    STATE_INPUT_S_IN_T,
    STATE_INPUT_S_IN_L,
    STATE_CLEAN_S_IN_T,
    STATE_CLEAN_S_IN_L
  } controller_s_in_fsm_t;

  // Ops
  // Legal phases of the controller differentiation sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_DIFFERENTIATION,
    STATE_INPUT_I_DIFFERENTIATION,
    STATE_INPUT_J_DIFFERENTIATION,
    STATE_INPUT_K_DIFFERENTIATION,
    STATE_CLEAN_I_DIFFERENTIATION,
    STATE_CLEAN_J_DIFFERENTIATION,
    STATE_CLEAN_K_DIFFERENTIATION
  } controller_differentiation_fsm_t;

  // Output
  // Legal phases of the controller k output sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_K_OUT,
    STATE_CLEAN_K_OUT_L,
    STATE_CLEAN_K_OUT_I,
    STATE_CLEAN_K_OUT_K,
    STATE_OUTPUT_K_OUT_L,
    STATE_OUTPUT_K_OUT_I,
    STATE_OUTPUT_K_OUT_K
  } controller_k_out_fsm_t;

  // Legal phases of the controller d output sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_D_OUT,
    STATE_CLEAN_D_OUT_L,
    STATE_CLEAN_D_OUT_I,
    STATE_CLEAN_D_OUT_M,
    STATE_OUTPUT_D_OUT_L,
    STATE_OUTPUT_D_OUT_I,
    STATE_OUTPUT_D_OUT_M
  } controller_d_out_fsm_t;

  // Legal phases of the controller w output sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_W_OUT,
    STATE_CLEAN_W_OUT_L,
    STATE_CLEAN_W_OUT_X,
    STATE_OUTPUT_W_OUT_L,
    STATE_OUTPUT_W_OUT_X
  } controller_w_out_fsm_t;

  // Legal phases of the controller v output sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_V_OUT,
    STATE_CLEAN_V_OUT_L,
    STATE_CLEAN_V_OUT_S,
    STATE_OUTPUT_V_OUT_L,
    STATE_OUTPUT_V_OUT_S
  } controller_v_out_fsm_t;

  // Legal phases of the controller u output sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_U_OUT,
    STATE_CLEAN_U_OUT_L,
    STATE_CLEAN_U_OUT_P,
    STATE_OUTPUT_U_OUT_L,
    STATE_OUTPUT_U_OUT_P
  } controller_u_out_fsm_t;

  // Legal phases of the controller b output sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_B_OUT,
    STATE_CLEAN_B_OUT_T,
    STATE_CLEAN_B_OUT_L,
    STATE_OUTPUT_B_OUT_T,
    STATE_OUTPUT_B_OUT_L
  } controller_b_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  // Current phase of the controller x in.
  controller_x_in_fsm_t   controller_x_in_fsm_int = STATE_STARTER_X_IN;
  controller_r_in_fsm_t   controller_r_in_fsm_int = STATE_STARTER_R_IN;
  controller_rho_in_fsm_t controller_rho_in_fsm_int = STATE_STARTER_RHO_IN;
  controller_xi_in_fsm_t  controller_xi_in_fsm_int = STATE_STARTER_XI_IN;
  controller_h_in_fsm_t   controller_h_in_fsm_int = STATE_STARTER_H_IN;

  // Current phase of the controller a in.
  controller_a_in_fsm_t controller_a_in_fsm_int = STATE_STARTER_A_IN;
  controller_i_in_fsm_t controller_i_in_fsm_int = STATE_STARTER_I_IN;
  controller_s_in_fsm_t controller_s_in_fsm_int = STATE_STARTER_S_IN;

  // Ops
  // Current phase of the controller differentiation.
  controller_differentiation_fsm_t controller_differentiation_fsm_int = STATE_STARTER_DIFFERENTIATION;

  // Output
  // Current phase of the controller w output.
  controller_w_out_fsm_t controller_w_out_fsm_int = STATE_STARTER_W_OUT;
  controller_k_out_fsm_t controller_k_out_fsm_int = STATE_STARTER_K_OUT;
  controller_d_out_fsm_t controller_d_out_fsm_int = STATE_STARTER_D_OUT;
  controller_u_out_fsm_t controller_u_out_fsm_int = STATE_STARTER_U_OUT;
  controller_v_out_fsm_t controller_v_out_fsm_int = STATE_STARTER_V_OUT;
  controller_b_out_fsm_t controller_b_out_fsm_int = STATE_STARTER_B_OUT;

  // Buffer
  // Input
  // Buffer the matrix X input for the current operation.
  matrix_buffer_t matrix_x_in_int;
  tensor_buffer_t tensor_r_in_int;
  tensor_buffer_t tensor_rho_in_int;
  matrix_buffer_t matrix_xi_in_int;
  matrix_buffer_t matrix_h_in_int;

  // Buffer the matrix A input for the current operation.
  matrix_buffer_t matrix_a_in_int;
  matrix_buffer_t matrix_i_in_int;
  matrix_buffer_t matrix_s_in_int;

  // Ops
  // Intermediate data for the tensor calculation.
  tensor_buffer_t tensor_operation_int;

  // Output
  // Buffer the matrix W output for the current operation.
  matrix_buffer_t matrix_w_out_int;
  tensor_buffer_t tensor_k_out_int;
  tensor_buffer_t tensor_d_out_int;
  matrix_buffer_t matrix_u_out_int;
  matrix_buffer_t matrix_v_out_int;
  vector_buffer_t vector_b_out_int;

  // Control Internal - Index
  // Input
  // Position counters for t x input loop.
  reg [CONTROL_SIZE-1:0] index_t_x_in_loop;
  reg [CONTROL_SIZE-1:0] index_x_x_in_loop;

  // Position counters for t r input loop.
  reg [CONTROL_SIZE-1:0] index_t_r_in_loop;
  reg [CONTROL_SIZE-1:0] index_i_r_in_loop;
  reg [CONTROL_SIZE-1:0] index_k_r_in_loop;

  // Position counters for t rho input loop.
  reg [CONTROL_SIZE-1:0] index_t_rho_in_loop;
  reg [CONTROL_SIZE-1:0] index_i_rho_in_loop;
  reg [CONTROL_SIZE-1:0] index_m_rho_in_loop;

  // Position counters for t xi input loop.
  reg [CONTROL_SIZE-1:0] index_t_xi_in_loop;
  reg [CONTROL_SIZE-1:0] index_s_xi_in_loop;

  // Position counters for t h input loop.
  reg [CONTROL_SIZE-1:0] index_t_h_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_h_in_loop;

  // Position counters for t a input loop.
  reg [CONTROL_SIZE-1:0] index_t_a_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_a_in_loop;

  // Position counters for t i input loop.
  reg [CONTROL_SIZE-1:0] index_t_i_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_i_in_loop;

  // Position counters for t s input loop.
  reg [CONTROL_SIZE-1:0] index_t_s_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_s_in_loop;

  // Ops
  // Position counters for i differentiation loop.
  reg [CONTROL_SIZE-1:0] index_i_differentiation_loop;
  reg [CONTROL_SIZE-1:0] index_j_differentiation_loop;
  reg [CONTROL_SIZE-1:0] index_k_differentiation_loop;

  // Output
  // Position counters for l w output loop.
  reg [CONTROL_SIZE-1:0] index_l_w_out_loop;
  reg [CONTROL_SIZE-1:0] index_x_w_out_loop;

  // Position counters for l k output loop.
  reg [CONTROL_SIZE-1:0] index_l_k_out_loop;
  reg [CONTROL_SIZE-1:0] index_i_k_out_loop;
  reg [CONTROL_SIZE-1:0] index_k_k_out_loop;

  // Position counters for l d output loop.
  reg [CONTROL_SIZE-1:0] index_l_d_out_loop;
  reg [CONTROL_SIZE-1:0] index_i_d_out_loop;
  reg [CONTROL_SIZE-1:0] index_m_d_out_loop;

  // Position counters for l u output loop.
  reg [CONTROL_SIZE-1:0] index_l_u_out_loop;
  reg [CONTROL_SIZE-1:0] index_p_u_out_loop;

  // Position counters for l v output loop.
  reg [CONTROL_SIZE-1:0] index_l_v_out_loop;
  reg [CONTROL_SIZE-1:0] index_s_v_out_loop;

  // Position counters for l b output loop.
  reg [CONTROL_SIZE-1:0] index_l_b_out_loop;

  // Control Internal - Enable
  // Input
  // Enable transfers on the data x in path.
  reg data_x_in_enable_int;
  reg data_r_in_enable_int;
  reg data_rho_in_enable_int;
  reg data_xi_in_enable_int;
  reg data_h_in_enable_int;

  // Transfer strobes for the operand A input.
  reg data_a_in_enable_int;
  reg data_i_in_enable_int;
  reg data_s_in_enable_int;

  // Ops
  // Enable transfers on the data differentiation path.
  reg data_differentiation_enable_int;

  // DIFFERENTIATION
  // CONTROL
  // Request and completion handshake for the differentiation.
  reg start_differentiation;
  reg ready_differentiation;

  // Transfer strobes for the data input.
  reg data_in_i_enable_differentiation;
  reg data_in_j_enable_differentiation;
  reg data_in_k_enable_differentiation;

  // Enable transfers on the data i path.
  reg data_i_enable_differentiation;
  reg data_j_enable_differentiation;
  reg data_k_enable_differentiation;

  // Transfer strobes for the data output.
  reg data_out_i_enable_differentiation;
  reg data_out_j_enable_differentiation;

  // DATA
  // Dimension limits for the activation trainer.
  reg [CONTROL_SIZE-1:0] size_i_in_differentiation;
  reg [CONTROL_SIZE-1:0] size_j_in_differentiation;
  reg [CONTROL_SIZE-1:0] size_k_in_differentiation;
  reg [   DATA_SIZE-1:0] data_in_differentiation;
  reg [   DATA_SIZE-1:0] data_out_differentiation;

  // SCALAR FLOAT ADDER
  // CONTROL
  // Request a new operation from the scalar float adder.
  reg  start_scalar_float_adder;
  // Completion indication from the scalar float adder.
  wire ready_scalar_float_adder;

  // Operation selector for the scalar float adder.
  reg operation_scalar_float_adder;

  // DATA
  // Input operands for the scalar float adder.
  reg [DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  reg [DATA_SIZE-1:0] data_b_in_scalar_float_adder;

  // Result and status from the scalar float adder.
  wire [DATA_SIZE-1:0] data_out_scalar_float_adder;
  wire                 overflow_out_scalar_float_adder;

  // VECTOR SUMMATION
  // CONTROL
  // Request a new operation from the vector summation.
  reg  start_vector_summation;
  // Completion indication from the vector summation.
  wire ready_vector_summation;

  // Enable transfers on the data input length path.
  reg data_in_length_enable_vector_summation;
  reg data_in_enable_vector_summation;

  // Enable transfers on the data path.
  wire data_enable_length_vector_summation;
  wire data_enable_vector_summation;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_summation;

  // DATA
  // Dimension limits for the activation trainer.
  reg  [CONTROL_SIZE-1:0] size_in_vector_summation;
  reg  [CONTROL_SIZE-1:0] length_in_vector_summation;
  reg  [   DATA_SIZE-1:0] data_in_vector_summation;
  // Result from the vector summation.
  wire [   DATA_SIZE-1:0] data_out_vector_summation;

  // SCALAR FLOAT MULTIPLIER
  // CONTROL
  // Request a new operation from the scalar float multiplier.
  reg  start_scalar_float_multiplier;
  // Completion indication from the scalar float multiplier.
  wire ready_scalar_float_multiplier;

  // DATA
  // Input operands for the scalar float multiplier.
  reg [DATA_SIZE-1:0] data_a_in_scalar_float_multiplier;
  reg [DATA_SIZE-1:0] data_b_in_scalar_float_multiplier;

  // Result and status from the scalar float multiplier.
  wire [DATA_SIZE-1:0] data_out_scalar_float_multiplier;
  wire                 overflow_out_scalar_float_multiplier;

  // VECTOR DIFFERENTIATION
  // CONTROL
  // Request a new operation from the vector differentiation.
  reg  start_vector_differentiation;
  // Completion indication from the vector differentiation.
  wire ready_vector_differentiation;

  // Transfer strobes for the data input.
  reg data_in_enable_vector_differentiation;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_differentiation;

  // DATA
  // Dimension limits for the activation trainer.
  reg  [CONTROL_SIZE-1:0] size_in_vector_differentiation;
  reg  [   DATA_SIZE-1:0] length_in_vector_differentiation;
  reg  [   DATA_SIZE-1:0] data_in_vector_differentiation;
  // Result from the vector differentiation.
  wire [   DATA_SIZE-1:0] data_out_vector_differentiation;

  // Resolve independent process drivers as in std_logic.
  reg ready_w_out_driver;
  reg ready_k_out_driver;
  reg ready_d_out_driver;
  reg ready_u_out_driver;
  reg ready_v_out_driver;
  reg ready_b_out_driver;
  assign ready = ready_w_out_driver;
  assign ready = ready_k_out_driver;
  assign ready = ready_d_out_driver;
  assign ready = ready_u_out_driver;
  assign ready = ready_v_out_driver;
  assign ready = ready_b_out_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // INPUT CONTROL
  always @(posedge clk or negedge rst) begin : p_x_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      x_out_t_enable <= 1'b0;
      x_out_x_enable <= 1'b0;

      // Control Internal
      index_t_x_in_loop <= ZERO_CONTROL;
      index_x_x_in_loop <= ZERO_CONTROL;

      data_x_in_enable_int <= 1'b0;

    end else begin
      case (controller_x_in_fsm_int)
        STATE_STARTER_X_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            x_out_t_enable <= 1'b1;
            x_out_x_enable <= 1'b1;

            // Control Internal
            index_t_x_in_loop <= ZERO_CONTROL;
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= 1'b0;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_T;
          end else begin
            // Control Outputs
            x_out_t_enable <= 1'b0;
            x_out_x_enable <= 1'b0;
          end

        end
        STATE_INPUT_X_IN_T: begin  // STEP 1

          if ((x_in_t_enable == 1'b1) && (x_in_x_enable == 1'b1)) begin
            // Data Inputs
            matrix_x_in_int[matrix_index(index_t_x_in_loop, index_x_x_in_loop)] <= x_in;

            // FSM Control
            controller_x_in_fsm_int <= STATE_CLEAN_X_IN_X;
          end

          // Control Outputs
          x_out_t_enable <= 1'b0;
          x_out_x_enable <= 1'b0;

        end
        STATE_INPUT_X_IN_X: begin  // STEP 2

          if (x_in_x_enable == 1'b1) begin
            // Data Inputs
            matrix_x_in_int[matrix_index(index_t_x_in_loop, index_x_x_in_loop)] <= x_in;

            // FSM Control
            if (index_x_x_in_loop == size_x_in - ONE_CONTROL) begin
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_T;
            end else begin
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_X;
            end
          end

          // Control Outputs
          x_out_x_enable <= 1'b0;

        end
        STATE_CLEAN_X_IN_T: begin  // STEP 3

          if ((index_t_x_in_loop == size_t_in - ONE_CONTROL) && (index_x_x_in_loop == size_x_in - ONE_CONTROL)) begin
            // Control Outputs
            x_out_t_enable <= 1'b1;
            x_out_x_enable <= 1'b1;

            // Control Internal
            index_t_x_in_loop <= ZERO_CONTROL;
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= 1'b1;

            // FSM Control
            controller_x_in_fsm_int <= STATE_STARTER_X_IN;
          end else
            if ((index_t_x_in_loop < size_t_in - ONE_CONTROL) && (index_x_x_in_loop == size_x_in - ONE_CONTROL)) begin
            // Control Outputs
            x_out_t_enable <= 1'b1;
            x_out_x_enable <= 1'b1;

            // Control Internal
            index_t_x_in_loop <= index_t_x_in_loop + ONE_CONTROL;
            index_x_x_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_T;
          end

        end
        STATE_CLEAN_X_IN_X: begin  // STEP 4

          if (index_x_x_in_loop < size_x_in - ONE_CONTROL) begin
            // Control Outputs
            x_out_x_enable <= 1'b1;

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
      r_out_t_enable <= 1'b0;
      r_out_i_enable <= 1'b0;
      r_out_k_enable <= 1'b0;

      // Control Internal
      index_t_r_in_loop <= ZERO_CONTROL;
      index_i_r_in_loop <= ZERO_CONTROL;
      index_k_r_in_loop <= ZERO_CONTROL;

      data_r_in_enable_int <= 1'b0;

    end else begin
      case (controller_r_in_fsm_int)
        STATE_STARTER_R_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            r_out_t_enable <= 1'b1;
            r_out_i_enable <= 1'b1;
            r_out_k_enable <= 1'b1;

            // Control Internal
            index_t_r_in_loop <= ZERO_CONTROL;
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= 1'b0;

            // FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_I;
          end else begin
            // Control Outputs
            r_out_t_enable <= 1'b0;
            r_out_i_enable <= 1'b0;
            r_out_k_enable <= 1'b0;
          end

        end
        STATE_INPUT_R_IN_T: begin  // STEP 1

          if ((r_in_t_enable == 1'b1) && (r_in_i_enable == 1'b1) && (r_in_k_enable == 1'b1)) begin
            // Data Inputs
            tensor_r_in_int[tensor_index(index_t_r_in_loop, index_i_r_in_loop, index_k_r_in_loop)] <= r_in;

            // FSM Control
            controller_r_in_fsm_int <= STATE_CLEAN_R_IN_T;
          end

          // Control Outputs
          r_out_t_enable <= 1'b0;
          r_out_i_enable <= 1'b0;
          r_out_k_enable <= 1'b0;

        end
        STATE_INPUT_R_IN_I: begin  // STEP 2

          if ((r_in_i_enable == 1'b1) && (r_in_k_enable == 1'b1)) begin
            // Data Inputs
            tensor_r_in_int[tensor_index(index_t_r_in_loop, index_i_r_in_loop, index_k_r_in_loop)] <= r_in;

            // FSM Control
            if (index_k_r_in_loop == size_w_in - ONE_CONTROL) begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_T;
            end else begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_I;
            end
          end

          // Control Outputs
          r_out_i_enable <= 1'b0;
          r_out_k_enable <= 1'b0;

        end
        STATE_INPUT_R_IN_K: begin  // STEP 3

          if (r_in_k_enable == 1'b1) begin
            // Data Inputs
            tensor_r_in_int[tensor_index(index_t_r_in_loop, index_i_r_in_loop, index_k_r_in_loop)] <= r_in;

            // FSM Control
            if ((index_i_r_in_loop == size_r_in - ONE_CONTROL) && (index_k_r_in_loop == size_w_in - ONE_CONTROL)) begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_T;
            end else if (index_k_r_in_loop == size_w_in - ONE_CONTROL) begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_I;
            end else begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_K;
            end
          end

          // Control Outputs
          r_out_k_enable <= 1'b0;

        end
        STATE_CLEAN_R_IN_T: begin  // STEP 3

          if ((index_t_r_in_loop == size_t_in - ONE_CONTROL) && (index_i_r_in_loop == size_r_in - ONE_CONTROL) &&
              (index_k_r_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            r_out_t_enable <= 1'b1;
            r_out_i_enable <= 1'b1;
            r_out_k_enable <= 1'b1;

            // Control Internal
            index_t_r_in_loop <= ZERO_CONTROL;
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= 1'b1;

            // FSM Control
            controller_r_in_fsm_int <= STATE_STARTER_R_IN;
          end else if ((index_t_r_in_loop < size_t_in - ONE_CONTROL) && (index_i_r_in_loop == size_r_in - ONE_CONTROL)
                       && (index_k_r_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            r_out_t_enable <= 1'b1;
            r_out_i_enable <= 1'b1;
            r_out_k_enable <= 1'b1;

            // Control Internal
            index_t_r_in_loop <= index_t_r_in_loop + ONE_CONTROL;
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_T;
          end

        end
        STATE_CLEAN_R_IN_I: begin  // STEP 3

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
      rho_out_t_enable <= 1'b0;
      rho_out_i_enable <= 1'b0;
      rho_out_m_enable <= 1'b0;

      // Control Internal
      index_t_rho_in_loop <= ZERO_CONTROL;
      index_i_rho_in_loop <= ZERO_CONTROL;
      index_m_rho_in_loop <= ZERO_CONTROL;

      data_rho_in_enable_int <= 1'b0;

    end else begin
      case (controller_rho_in_fsm_int)
        STATE_STARTER_RHO_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            rho_out_t_enable <= 1'b1;
            rho_out_i_enable <= 1'b1;
            rho_out_m_enable <= 1'b1;

            // Control Internal
            index_t_rho_in_loop <= ZERO_CONTROL;
            index_i_rho_in_loop <= ZERO_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            data_rho_in_enable_int <= 1'b0;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_I;
          end else begin
            // Control Outputs
            rho_out_t_enable <= 1'b0;
            rho_out_i_enable <= 1'b0;
            rho_out_m_enable <= 1'b0;
          end

        end
        STATE_INPUT_RHO_IN_T: begin  // STEP 1

          if ((rho_in_t_enable == 1'b1) && (rho_in_i_enable == 1'b1) && (rho_in_m_enable == 1'b1)) begin
            // Data Inputs
            tensor_rho_in_int[tensor_index(index_t_rho_in_loop, index_i_rho_in_loop, index_m_rho_in_loop)] <= rho_in;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_T;
          end

          // Control Outputs
          rho_out_t_enable <= 1'b0;
          rho_out_i_enable <= 1'b0;
          rho_out_m_enable <= 1'b0;

        end
        STATE_INPUT_RHO_IN_I: begin  // STEP 2

          if ((rho_in_i_enable == 1'b1) && (rho_in_m_enable == 1'b1)) begin
            // Data Inputs
            tensor_rho_in_int[tensor_index(index_t_rho_in_loop, index_i_rho_in_loop, index_m_rho_in_loop)] <= rho_in;

            // FSM Control
            if (index_m_rho_in_loop == size_m_in - ONE_CONTROL) begin
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_T;
            end else begin
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_I;
            end
          end

          // Control Outputs
          rho_out_i_enable <= 1'b0;
          rho_out_m_enable <= 1'b0;

        end
        STATE_INPUT_RHO_IN_M: begin  // STEP 3

          if (rho_in_m_enable == 1'b1) begin
            // Data Inputs
            tensor_rho_in_int[tensor_index(index_t_rho_in_loop, index_i_rho_in_loop, index_m_rho_in_loop)] <= rho_in;

            // FSM Control
            if ((index_i_rho_in_loop == size_m_in - ONE_CONTROL) &&
                (index_m_rho_in_loop == size_m_in - ONE_CONTROL)) begin
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_T;
            end else if (index_m_rho_in_loop == size_m_in - ONE_CONTROL) begin
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_I;
            end else begin
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_M;
            end
          end

          // Control Outputs
          rho_out_m_enable <= 1'b0;

        end
        STATE_CLEAN_RHO_IN_T: begin  // STEP 3

          if ((index_t_rho_in_loop == size_t_in - ONE_CONTROL) && (index_i_rho_in_loop == size_m_in - ONE_CONTROL) &&
              (index_m_rho_in_loop == size_m_in - ONE_CONTROL)) begin
            // Control Outputs
            rho_out_t_enable <= 1'b1;
            rho_out_i_enable <= 1'b1;
            rho_out_m_enable <= 1'b1;

            // Control Internal
            index_t_rho_in_loop <= ZERO_CONTROL;
            index_i_rho_in_loop <= ZERO_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            data_rho_in_enable_int <= 1'b1;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_STARTER_RHO_IN;
          end else
            if ((index_t_rho_in_loop < size_t_in - ONE_CONTROL) && (index_i_rho_in_loop == size_m_in - ONE_CONTROL) &&
                (index_m_rho_in_loop == size_m_in - ONE_CONTROL)) begin
            // Control Outputs
            rho_out_t_enable <= 1'b1;
            rho_out_i_enable <= 1'b1;
            rho_out_m_enable <= 1'b1;

            // Control Internal
            index_t_rho_in_loop <= index_t_rho_in_loop + ONE_CONTROL;
            index_i_rho_in_loop <= ZERO_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_T;
          end

        end
        STATE_CLEAN_RHO_IN_I: begin  // STEP 3

          if ((index_i_rho_in_loop < size_m_in - ONE_CONTROL) && (index_m_rho_in_loop == size_m_in - ONE_CONTROL)) begin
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
      xi_out_t_enable <= 1'b0;
      xi_out_s_enable <= 1'b0;

      // Control Internal
      index_t_xi_in_loop <= ZERO_CONTROL;
      index_s_xi_in_loop <= ZERO_CONTROL;

      data_xi_in_enable_int <= 1'b0;

    end else begin
      case (controller_xi_in_fsm_int)
        STATE_STARTER_XI_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            xi_out_t_enable <= 1'b1;
            xi_out_s_enable <= 1'b1;

            // Control Internal
            index_t_xi_in_loop <= ZERO_CONTROL;
            index_s_xi_in_loop <= ZERO_CONTROL;

            data_xi_in_enable_int <= 1'b0;

            // FSM Control
            controller_xi_in_fsm_int <= STATE_INPUT_XI_IN_T;
          end else begin
            // Control Outputs
            xi_out_t_enable <= 1'b0;
            xi_out_s_enable <= 1'b0;
          end

        end
        STATE_INPUT_XI_IN_T: begin  // STEP 1

          if ((xi_in_t_enable == 1'b1) && (xi_in_s_enable == 1'b1)) begin
            // Data Inputs
            matrix_xi_in_int[matrix_index(index_t_xi_in_loop, index_s_xi_in_loop)] <= xi_in;

            // FSM Control
            controller_xi_in_fsm_int <= STATE_CLEAN_XI_IN_S;
          end

          // Control Outputs
          xi_out_t_enable <= 1'b0;
          xi_out_s_enable <= 1'b0;

        end
        STATE_INPUT_XI_IN_S: begin  // STEP 2

          if (xi_in_s_enable == 1'b1) begin
            // Data Inputs
            matrix_xi_in_int[matrix_index(index_t_xi_in_loop, index_s_xi_in_loop)] <= xi_in;

            // FSM Control
            if (index_s_xi_in_loop == size_s_in - ONE_CONTROL) begin
              controller_xi_in_fsm_int <= STATE_CLEAN_XI_IN_T;
            end else begin
              controller_xi_in_fsm_int <= STATE_CLEAN_XI_IN_S;
            end
          end

          // Control Outputs
          xi_out_s_enable <= 1'b0;

        end
        STATE_CLEAN_XI_IN_T: begin  // STEP 3

          if ((index_t_xi_in_loop == size_t_in - ONE_CONTROL) && (index_s_xi_in_loop == size_s_in - ONE_CONTROL)) begin
            // Control Outputs
            xi_out_t_enable <= 1'b1;
            xi_out_s_enable <= 1'b1;

            // Control Internal
            index_t_xi_in_loop <= ZERO_CONTROL;
            index_s_xi_in_loop <= ZERO_CONTROL;

            data_xi_in_enable_int <= 1'b1;

            // FSM Control
            controller_xi_in_fsm_int <= STATE_STARTER_XI_IN;
          end else
            if ((index_t_xi_in_loop < size_t_in - ONE_CONTROL) && (index_s_xi_in_loop == size_s_in - ONE_CONTROL)) begin
            // Control Outputs
            xi_out_t_enable <= 1'b1;
            xi_out_s_enable <= 1'b1;

            // Control Internal
            index_t_xi_in_loop <= index_t_xi_in_loop + ONE_CONTROL;
            index_s_xi_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_xi_in_fsm_int <= STATE_INPUT_XI_IN_T;
          end

        end
        STATE_CLEAN_XI_IN_S: begin  // STEP 4

          if (index_s_xi_in_loop < size_s_in - ONE_CONTROL) begin
            // Control Outputs
            xi_out_s_enable <= 1'b1;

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
      h_out_t_enable <= 1'b0;
      h_out_l_enable <= 1'b0;

      // Control Internal
      index_t_h_in_loop <= ZERO_CONTROL;
      index_l_h_in_loop <= ZERO_CONTROL;

      data_h_in_enable_int <= 1'b0;

    end else begin
      case (controller_h_in_fsm_int)
        STATE_STARTER_H_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            h_out_t_enable <= 1'b1;
            h_out_l_enable <= 1'b1;

            // Control Internal
            index_t_h_in_loop <= ZERO_CONTROL;
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= 1'b0;

            // FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_T;
          end else begin
            // Control Outputs
            h_out_t_enable <= 1'b0;
            h_out_l_enable <= 1'b0;
          end

        end
        STATE_INPUT_H_IN_T: begin  // STEP 1

          if ((h_in_t_enable == 1'b1) && (h_in_l_enable == 1'b1)) begin
            // Data Inputs
            matrix_h_in_int[matrix_index(index_t_h_in_loop, index_l_h_in_loop)] <= h_in;

            // FSM Control
            controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
          end

          // Control Outputs
          h_out_t_enable <= 1'b0;
          h_out_l_enable <= 1'b0;

        end
        STATE_INPUT_H_IN_L: begin  // STEP 2

          if (h_in_l_enable == 1'b1) begin
            // Data Inputs
            matrix_h_in_int[matrix_index(index_t_h_in_loop, index_l_h_in_loop)] <= h_in;

            // FSM Control
            if (index_l_h_in_loop == size_l_in - ONE_CONTROL) begin
              controller_h_in_fsm_int <= STATE_CLEAN_H_IN_T;
            end else begin
              controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
            end
          end

          // Control Outputs
          h_out_l_enable <= 1'b0;

        end
        STATE_CLEAN_H_IN_T: begin  // STEP 3

          if ((index_t_h_in_loop == size_t_in - ONE_CONTROL) && (index_l_h_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            h_out_t_enable <= 1'b1;
            h_out_l_enable <= 1'b1;

            // Control Internal
            index_t_h_in_loop <= ZERO_CONTROL;
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= 1'b1;

            // FSM Control
            controller_h_in_fsm_int <= STATE_STARTER_H_IN;
          end else
            if ((index_t_h_in_loop < size_t_in - ONE_CONTROL) && (index_l_h_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            h_out_t_enable <= 1'b1;
            h_out_l_enable <= 1'b1;

            // Control Internal
            index_t_h_in_loop <= index_t_h_in_loop + ONE_CONTROL;
            index_l_h_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_T;
          end

        end
        STATE_CLEAN_H_IN_L: begin  // STEP 4

          if (index_l_h_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            h_out_l_enable <= 1'b1;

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
  always @(posedge clk or negedge rst) begin : p_differentiation_fsm
    if (rst == 1'b0) begin
      // Control Internal
      data_in_i_enable_differentiation <= 1'b0;
      data_in_j_enable_differentiation <= 1'b0;
      data_in_k_enable_differentiation <= 1'b0;

      data_differentiation_enable_int <= 1'b0;

      index_i_differentiation_loop <= ZERO_CONTROL;
      index_j_differentiation_loop <= ZERO_CONTROL;
      index_k_differentiation_loop <= ZERO_CONTROL;

    end else begin
      case (controller_differentiation_fsm_int)
        STATE_STARTER_DIFFERENTIATION: begin  // STEP 0
          // Control Internal
          data_in_i_enable_differentiation <= 1'b0;
          data_in_j_enable_differentiation <= 1'b0;
          data_in_k_enable_differentiation <= 1'b0;

          data_differentiation_enable_int <= 1'b0;

          if (start == 1'b1) begin
            // Data Inputs
            size_i_in_differentiation <= size_r_in;
            size_j_in_differentiation <= size_l_in;
            size_k_in_differentiation <= size_w_in;

            // Control Internal
            index_i_differentiation_loop <= ZERO_CONTROL;
            index_j_differentiation_loop <= ZERO_CONTROL;
            index_k_differentiation_loop <= ZERO_CONTROL;

            // FSM Control
            controller_differentiation_fsm_int <= STATE_INPUT_I_DIFFERENTIATION;
          end

        end
        STATE_INPUT_I_DIFFERENTIATION: begin  // STEP 5

          // Data Inputs
          data_in_differentiation <= tensor_operation_int[tensor_index(
            index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
          )];

          // Control Internal
          if (index_i_differentiation_loop == ZERO_CONTROL && index_j_differentiation_loop == ZERO_CONTROL &&
              index_k_differentiation_loop == ZERO_CONTROL) begin
            start_differentiation <= 1'b1;
          end

          data_in_i_enable_differentiation <= 1'b1;
          data_in_j_enable_differentiation <= 1'b1;
          data_in_k_enable_differentiation <= 1'b1;

          // FSM Control
          controller_differentiation_fsm_int <= STATE_CLEAN_K_DIFFERENTIATION;

        end
        STATE_INPUT_J_DIFFERENTIATION: begin  // STEP 5

          // Data Inputs
          data_in_differentiation <= tensor_operation_int[tensor_index(
            index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
          )];

          data_in_j_enable_differentiation <= 1'b1;
          data_in_k_enable_differentiation <= 1'b1;

          // FSM Control
          if (index_k_differentiation_loop == size_w_in - ONE_CONTROL) begin
            controller_differentiation_fsm_int <= STATE_CLEAN_J_DIFFERENTIATION;
          end else begin
            controller_differentiation_fsm_int <= STATE_CLEAN_K_DIFFERENTIATION;
          end

        end
        STATE_INPUT_K_DIFFERENTIATION: begin  // STEP 6

          // Data Inputs
          data_in_differentiation <= tensor_operation_int[tensor_index(
            index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
          )];

          // Control Internal
          data_in_k_enable_differentiation <= 1'b1;

          // FSM Control
          if ((index_j_differentiation_loop == size_w_in - ONE_CONTROL) &&
              (index_k_differentiation_loop == size_w_in - ONE_CONTROL)) begin
            controller_differentiation_fsm_int <= STATE_CLEAN_I_DIFFERENTIATION;
          end else if (index_k_differentiation_loop == size_w_in - ONE_CONTROL) begin
            controller_differentiation_fsm_int <= STATE_CLEAN_J_DIFFERENTIATION;
          end else begin
            controller_differentiation_fsm_int <= STATE_CLEAN_K_DIFFERENTIATION;
          end

        end
        STATE_CLEAN_I_DIFFERENTIATION: begin  // STEP 7

          if (data_i_enable_differentiation == 1'b1 && data_j_enable_differentiation == 1'b1 &&
              data_k_enable_differentiation == 1'b1) begin
            if ((index_j_differentiation_loop == size_l_in - ONE_CONTROL) &&
                (index_k_differentiation_loop == size_w_in - ONE_CONTROL)) begin
              // Data Internal
              tensor_operation_int[tensor_index(
                index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
              )] <= data_out_differentiation;

              // Control Internal
              data_differentiation_enable_int <= 1'b1;

              index_i_differentiation_loop <= ZERO_CONTROL;
              index_j_differentiation_loop <= ZERO_CONTROL;
              index_k_differentiation_loop <= ZERO_CONTROL;

              // FSM Control
              controller_differentiation_fsm_int <= STATE_STARTER_DIFFERENTIATION;
            end else if ((index_j_differentiation_loop < size_l_in - ONE_CONTROL) &&
                         (index_k_differentiation_loop == size_w_in - ONE_CONTROL)) begin
              // Data Internal
              tensor_operation_int[tensor_index(
                index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
              )] <= data_out_differentiation;

              // Control Internal
              index_i_differentiation_loop <= index_i_differentiation_loop + ONE_CONTROL;
              index_j_differentiation_loop <= ZERO_CONTROL;
              index_k_differentiation_loop <= ZERO_CONTROL;

              // FSM Control
              controller_differentiation_fsm_int <= STATE_INPUT_J_DIFFERENTIATION;
            end
          end else begin
            // Control Internal
            start_differentiation <= 1'b0;

            data_in_i_enable_differentiation <= 1'b0;
            data_in_j_enable_differentiation <= 1'b0;
            data_in_k_enable_differentiation <= 1'b0;
          end

        end
        STATE_CLEAN_J_DIFFERENTIATION: begin  // STEP 7

          if (data_j_enable_differentiation == 1'b1 && data_k_enable_differentiation == 1'b1) begin
            if ((index_j_differentiation_loop < size_l_in - ONE_CONTROL) &&
                (index_k_differentiation_loop == size_w_in - ONE_CONTROL)) begin
              // Data Internal
              tensor_operation_int[tensor_index(
                index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
              )] <= data_out_differentiation;

              // Control Internal
              index_j_differentiation_loop <= index_j_differentiation_loop + ONE_CONTROL;
              index_k_differentiation_loop <= ZERO_CONTROL;

              // FSM Control
              controller_differentiation_fsm_int <= STATE_INPUT_J_DIFFERENTIATION;
            end
          end else begin
            // Control Internal
            start_differentiation <= 1'b0;

            data_in_i_enable_differentiation <= 1'b0;
            data_in_j_enable_differentiation <= 1'b0;
            data_in_k_enable_differentiation <= 1'b0;
          end

        end
        STATE_CLEAN_K_DIFFERENTIATION: begin  // STEP 8

          if (data_k_enable_differentiation == 1'b1) begin
            if (index_k_differentiation_loop < size_w_in - ONE_CONTROL) begin
              // Data Internal
              tensor_operation_int[tensor_index(
                index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop
              )] <= data_out_differentiation;

              // Control Internal
              index_k_differentiation_loop <= index_k_differentiation_loop + ONE_CONTROL;

              // FSM Control
              controller_differentiation_fsm_int <= STATE_INPUT_J_DIFFERENTIATION;
            end
          end else begin
            // Control Internal
            start_differentiation <= 1'b0;

            data_in_i_enable_differentiation <= 1'b0;
            data_in_j_enable_differentiation <= 1'b0;
            data_in_k_enable_differentiation <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_differentiation_fsm_int <= STATE_STARTER_DIFFERENTIATION;
        end
      endcase
    end
  end

  // OUTPUT CONTROL
  // da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)
  always @(posedge clk or negedge rst) begin : p_a_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      a_out_t_enable <= 1'b0;
      a_out_l_enable <= 1'b0;

      // Control Internal
      index_t_a_in_loop <= ZERO_CONTROL;
      index_l_a_in_loop <= ZERO_CONTROL;

      data_a_in_enable_int <= 1'b0;

    end else begin
      case (controller_a_in_fsm_int)
        STATE_STARTER_A_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            a_out_t_enable <= 1'b1;
            a_out_l_enable <= 1'b1;

            // Control Internal
            index_t_a_in_loop <= ZERO_CONTROL;
            index_l_a_in_loop <= ZERO_CONTROL;

            data_a_in_enable_int <= 1'b0;

            // FSM Control
            controller_a_in_fsm_int <= STATE_INPUT_A_IN_T;
          end else begin
            // Control Outputs
            a_out_t_enable <= 1'b0;
            a_out_l_enable <= 1'b0;
          end

        end
        STATE_INPUT_A_IN_T: begin  // STEP 1

          if ((a_in_t_enable == 1'b1) && (a_in_l_enable == 1'b1)) begin
            // Data Inputs
            matrix_a_in_int[matrix_index(index_t_a_in_loop, index_l_a_in_loop)] <= a_in;

            // FSM Control
            controller_a_in_fsm_int <= STATE_CLEAN_A_IN_L;
          end

          // Control Outputs
          a_out_t_enable <= 1'b0;
          a_out_l_enable <= 1'b0;

        end
        STATE_INPUT_A_IN_L: begin  // STEP 2

          if (a_in_l_enable == 1'b1) begin
            // Data Inputs
            matrix_a_in_int[matrix_index(index_t_a_in_loop, index_l_a_in_loop)] <= a_in;

            // FSM Control
            if (index_l_a_in_loop == size_l_in - ONE_CONTROL) begin
              controller_a_in_fsm_int <= STATE_CLEAN_A_IN_T;
            end else begin
              controller_a_in_fsm_int <= STATE_CLEAN_A_IN_L;
            end
          end

          // Control Outputs
          a_out_l_enable <= 1'b0;

        end
        STATE_CLEAN_A_IN_T: begin  // STEP 3

          if ((index_t_a_in_loop == size_t_in - ONE_CONTROL) && (index_l_a_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            a_out_t_enable <= 1'b1;
            a_out_l_enable <= 1'b1;

            // Control Internal
            index_t_a_in_loop <= ZERO_CONTROL;
            index_l_a_in_loop <= ZERO_CONTROL;

            data_a_in_enable_int <= 1'b1;

            // FSM Control
            controller_a_in_fsm_int <= STATE_STARTER_A_IN;
          end else
            if ((index_t_a_in_loop < size_t_in - ONE_CONTROL) && (index_l_a_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            a_out_t_enable <= 1'b1;
            a_out_l_enable <= 1'b1;

            // Control Internal
            index_t_a_in_loop <= index_t_a_in_loop + ONE_CONTROL;
            index_l_a_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_a_in_fsm_int <= STATE_INPUT_A_IN_T;
          end

        end
        STATE_CLEAN_A_IN_L: begin  // STEP 4

          if (index_l_a_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            a_out_l_enable <= 1'b1;

            // Control Internal
            index_l_a_in_loop <= index_l_a_in_loop + ONE_CONTROL;

            // FSM Control
            controller_a_in_fsm_int <= STATE_INPUT_A_IN_L;
          end

        end
        default: begin
          // FSM Control
          controller_a_in_fsm_int <= STATE_STARTER_A_IN;
        end
      endcase
    end
  end

  // Sequence the i input state machine.
  always @(posedge clk or negedge rst) begin : p_i_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      i_out_t_enable <= 1'b0;
      i_out_l_enable <= 1'b0;

      // Control Internal
      index_t_i_in_loop <= ZERO_CONTROL;
      index_l_i_in_loop <= ZERO_CONTROL;

      data_i_in_enable_int <= 1'b0;

    end else begin
      case (controller_i_in_fsm_int)
        STATE_STARTER_I_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            i_out_t_enable <= 1'b1;
            i_out_l_enable <= 1'b1;

            // Control Internal
            index_t_i_in_loop <= ZERO_CONTROL;
            index_l_i_in_loop <= ZERO_CONTROL;

            data_i_in_enable_int <= 1'b0;

            // FSM Control
            controller_i_in_fsm_int <= STATE_INPUT_I_IN_T;
          end else begin
            // Control Outputs
            i_out_t_enable <= 1'b0;
            i_out_l_enable <= 1'b0;
          end

        end
        STATE_INPUT_I_IN_T: begin  // STEP 1

          if ((i_in_t_enable == 1'b1) && (i_in_l_enable == 1'b1)) begin
            // Data Inputs
            matrix_i_in_int[matrix_index(index_t_i_in_loop, index_l_i_in_loop)] <= i_in;

            // FSM Control
            controller_i_in_fsm_int <= STATE_CLEAN_I_IN_L;
          end

          // Control Outputs
          i_out_t_enable <= 1'b0;
          i_out_l_enable <= 1'b0;

        end
        STATE_INPUT_I_IN_L: begin  // STEP 2

          if (i_in_l_enable == 1'b1) begin
            // Data Inputs
            matrix_i_in_int[matrix_index(index_t_i_in_loop, index_l_i_in_loop)] <= i_in;

            // FSM Control
            if (index_l_i_in_loop == size_l_in - ONE_CONTROL) begin
              controller_i_in_fsm_int <= STATE_CLEAN_I_IN_T;
            end else begin
              controller_i_in_fsm_int <= STATE_CLEAN_I_IN_L;
            end
          end

          // Control Outputs
          i_out_l_enable <= 1'b0;

        end
        STATE_CLEAN_I_IN_T: begin  // STEP 3

          if ((index_t_i_in_loop == size_t_in - ONE_CONTROL) && (index_l_i_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            i_out_t_enable <= 1'b1;
            i_out_l_enable <= 1'b1;

            // Control Internal
            index_t_i_in_loop <= ZERO_CONTROL;
            index_l_i_in_loop <= ZERO_CONTROL;

            data_i_in_enable_int <= 1'b1;

            // FSM Control
            controller_i_in_fsm_int <= STATE_STARTER_I_IN;
          end else
            if ((index_t_i_in_loop < size_t_in - ONE_CONTROL) && (index_l_i_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            i_out_t_enable <= 1'b1;
            i_out_l_enable <= 1'b1;

            // Control Internal
            index_t_i_in_loop <= index_t_i_in_loop + ONE_CONTROL;
            index_l_i_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_i_in_fsm_int <= STATE_INPUT_I_IN_T;
          end

        end
        STATE_CLEAN_I_IN_L: begin  // STEP 4

          if (index_l_i_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            i_out_l_enable <= 1'b1;

            // Control Internal
            index_l_i_in_loop <= index_l_i_in_loop + ONE_CONTROL;

            // FSM Control
            controller_i_in_fsm_int <= STATE_INPUT_I_IN_L;
          end

        end
        default: begin
          // FSM Control
          controller_i_in_fsm_int <= STATE_STARTER_I_IN;
        end
      endcase
    end
  end

  // Sequence the s input state machine.
  always @(posedge clk or negedge rst) begin : p_s_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      s_out_t_enable <= 1'b0;
      s_out_l_enable <= 1'b0;

      // Control Internal
      index_t_s_in_loop <= ZERO_CONTROL;
      index_l_s_in_loop <= ZERO_CONTROL;

      data_s_in_enable_int <= 1'b0;

    end else begin
      case (controller_s_in_fsm_int)
        STATE_STARTER_S_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            s_out_t_enable <= 1'b1;
            s_out_l_enable <= 1'b1;

            // Control Internal
            index_t_s_in_loop <= ZERO_CONTROL;
            index_l_s_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= 1'b0;

            // FSM Control
            controller_s_in_fsm_int <= STATE_INPUT_S_IN_T;
          end else begin
            // Control Outputs
            s_out_t_enable <= 1'b0;
            s_out_l_enable <= 1'b0;
          end

        end
        STATE_INPUT_S_IN_T: begin  // STEP 1

          if ((s_in_t_enable == 1'b1) && (s_in_l_enable == 1'b1)) begin
            // Data Inputs
            matrix_s_in_int[matrix_index(index_t_s_in_loop, index_l_s_in_loop)] <= s_in;

            // FSM Control
            controller_s_in_fsm_int <= STATE_CLEAN_S_IN_L;
          end

          // Control Outputs
          s_out_t_enable <= 1'b0;
          s_out_l_enable <= 1'b0;

        end
        STATE_INPUT_S_IN_L: begin  // STEP 2

          if (s_in_l_enable == 1'b1) begin
            // Data Inputs
            matrix_s_in_int[matrix_index(index_t_s_in_loop, index_l_s_in_loop)] <= s_in;

            // FSM Control
            if (index_l_s_in_loop == size_l_in - ONE_CONTROL) begin
              controller_s_in_fsm_int <= STATE_CLEAN_S_IN_T;
            end else begin
              controller_s_in_fsm_int <= STATE_CLEAN_S_IN_L;
            end
          end

          // Control Outputs
          s_out_l_enable <= 1'b0;

        end
        STATE_CLEAN_S_IN_T: begin  // STEP 3

          if ((index_t_s_in_loop == size_t_in - ONE_CONTROL) && (index_l_s_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            s_out_t_enable <= 1'b1;
            s_out_l_enable <= 1'b1;

            // Control Internal
            index_t_s_in_loop <= ZERO_CONTROL;
            index_l_s_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= 1'b1;

            // FSM Control
            controller_s_in_fsm_int <= STATE_STARTER_S_IN;
          end else
            if ((index_t_s_in_loop < size_t_in - ONE_CONTROL) && (index_l_s_in_loop == size_l_in - ONE_CONTROL)) begin
            // Control Outputs
            s_out_t_enable <= 1'b1;
            s_out_l_enable <= 1'b1;

            // Control Internal
            index_t_s_in_loop <= index_t_s_in_loop + ONE_CONTROL;
            index_l_s_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_s_in_fsm_int <= STATE_INPUT_S_IN_T;
          end

        end
        STATE_CLEAN_S_IN_L: begin  // STEP 4

          if (index_l_s_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            s_out_l_enable <= 1'b1;

            // Control Internal
            index_l_s_in_loop <= index_l_s_in_loop + ONE_CONTROL;

            // FSM Control
            controller_s_in_fsm_int <= STATE_INPUT_S_IN_L;
          end

        end
        default: begin
          // FSM Control
          controller_s_in_fsm_int <= STATE_STARTER_S_IN;
        end
      endcase
    end
  end

  // dW(l;x) = summation(do(t;l) · x(t;x))[t in 0 to T]
  always @(posedge clk or negedge rst) begin : p_w_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      w_out <= ZERO_DATA;

      // Control Outputs
      ready_w_out_driver <= 1'b0;

      w_out_l_enable <= 1'b0;
      w_out_x_enable <= 1'b0;

      // Control Internal
      index_l_w_out_loop <= ZERO_CONTROL;
      index_x_w_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_w_out_fsm_int)
        STATE_STARTER_W_OUT: begin  // STEP 0
          if (data_x_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1 &&
              data_i_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1) begin
            // Data Internal

            // Control Internal
            index_l_w_out_loop <= ZERO_CONTROL;
            index_x_w_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_L;
          end

        end
        STATE_CLEAN_W_OUT_L: begin  // STEP 1
          // Control Outputs
          w_out_l_enable <= 1'b0;
          w_out_x_enable <= 1'b0;

          // FSM Control
          controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_X;

        end
        STATE_CLEAN_W_OUT_X: begin  // STEP 2

          // Control Outputs
          w_out_x_enable <= 1'b0;

          // FSM Control
          if (index_x_w_out_loop == size_x_in - ONE_CONTROL) begin
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_L;
          end else begin
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_X;
          end

        end
        STATE_OUTPUT_W_OUT_L: begin  // STEP 3

          if ((index_l_w_out_loop == size_l_in - ONE_CONTROL) && (index_x_w_out_loop == size_x_in - ONE_CONTROL)) begin
            // Data Outputs
            w_out <= matrix_w_out_int[matrix_index(index_l_w_out_loop, index_x_w_out_loop)];

            // Control Outputs
            ready_w_out_driver <= 1'b1;

            w_out_l_enable <= 1'b1;
            w_out_x_enable <= 1'b1;

            // Control Internal
            index_l_w_out_loop <= ZERO_CONTROL;
            index_x_w_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_STARTER_W_OUT;
          end else
            if ((index_l_w_out_loop < size_l_in - ONE_CONTROL) && (index_x_w_out_loop == size_x_in - ONE_CONTROL)) begin
            // Data Outputs
            w_out <= matrix_w_out_int[matrix_index(index_l_w_out_loop, index_x_w_out_loop)];

            // Control Outputs
            w_out_l_enable <= 1'b1;
            w_out_x_enable <= 1'b1;

            // Control Internal
            index_l_w_out_loop <= index_l_w_out_loop + ONE_CONTROL;
            index_x_w_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_L;
          end

        end
        STATE_OUTPUT_W_OUT_X: begin  // STEP 4

          if (index_x_w_out_loop < size_x_in - ONE_CONTROL) begin
            // Control Outputs
            w_out_x_enable <= 1'b1;

            // Control Internal
            index_x_w_out_loop <= index_x_w_out_loop + ONE_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_X;
          end

        end
        default: begin
          // FSM Control
          controller_w_out_fsm_int <= STATE_STARTER_W_OUT;
        end
      endcase
    end
  end

  // dK(l;i;k) = summation(do(t;l) · r(t;i;k))[t in 0 to T-1]
  always @(posedge clk or negedge rst) begin : p_k_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      k_out <= ZERO_DATA;

      // Control Outputs
      ready_k_out_driver <= 1'b0;

      k_out_l_enable <= 1'b0;
      k_out_i_enable <= 1'b0;
      k_out_k_enable <= 1'b0;

      // Control Internal
      index_l_k_out_loop <= ZERO_CONTROL;
      index_i_k_out_loop <= ZERO_CONTROL;
      index_k_k_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_k_out_fsm_int)
        STATE_STARTER_K_OUT: begin  // STEP 0
          if (data_r_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1 &&
              data_i_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1) begin
            // Data Internal
            // Control Internal
            index_l_k_out_loop <= ZERO_CONTROL;
            index_i_k_out_loop <= ZERO_CONTROL;
            index_k_k_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_k_out_fsm_int <= STATE_CLEAN_K_OUT_L;
          end

        end
        STATE_CLEAN_K_OUT_L: begin  // STEP 1

          // Control Outputs
          k_out_l_enable <= 1'b0;
          k_out_i_enable <= 1'b0;
          k_out_k_enable <= 1'b0;

          // FSM Control
          controller_k_out_fsm_int <= STATE_OUTPUT_K_OUT_K;

        end
        STATE_CLEAN_K_OUT_I: begin  // STEP 2

          // Control Outputs
          k_out_i_enable <= 1'b0;
          k_out_k_enable <= 1'b0;

          // FSM Control
          if (index_k_k_out_loop == size_w_in - ONE_CONTROL) begin
            controller_k_out_fsm_int <= STATE_OUTPUT_K_OUT_I;
          end else begin
            controller_k_out_fsm_int <= STATE_OUTPUT_K_OUT_K;
          end

        end
        STATE_CLEAN_K_OUT_K: begin  // STEP 2

          // Control Outputs
          k_out_k_enable <= 1'b0;

          // FSM Control
          if ((index_l_k_out_loop == size_r_in - ONE_CONTROL) && (index_k_k_out_loop == size_w_in - ONE_CONTROL)) begin
            controller_k_out_fsm_int <= STATE_OUTPUT_K_OUT_L;
          end else if (index_k_k_out_loop == size_w_in - ONE_CONTROL) begin
            controller_k_out_fsm_int <= STATE_OUTPUT_K_OUT_I;
          end else begin
            controller_k_out_fsm_int <= STATE_OUTPUT_K_OUT_K;
          end

        end
        STATE_OUTPUT_K_OUT_L: begin  // STEP 3

          if ((index_l_k_out_loop == size_r_in - ONE_CONTROL) && (index_i_k_out_loop == size_l_in - ONE_CONTROL) &&
              (index_k_k_out_loop == size_w_in - ONE_CONTROL)) begin
            // Data Outputs
            k_out <= tensor_k_out_int[tensor_index(index_l_k_out_loop, index_i_k_out_loop, index_k_k_out_loop)];

            // Control Outputs
            ready_k_out_driver <= 1'b1;

            k_out_l_enable <= 1'b1;
            k_out_i_enable <= 1'b1;
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_l_k_out_loop <= ZERO_CONTROL;
            index_i_k_out_loop <= ZERO_CONTROL;
            index_k_k_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_k_out_fsm_int <= STATE_STARTER_K_OUT;
          end else if ((index_l_k_out_loop < size_r_in - ONE_CONTROL) && (index_i_k_out_loop == size_l_in - ONE_CONTROL)
                       && (index_k_k_out_loop == size_w_in - ONE_CONTROL)) begin
            // Data Outputs
            k_out <= tensor_k_out_int[tensor_index(index_l_k_out_loop, index_i_k_out_loop, index_k_k_out_loop)];

            // Control Outputs
            k_out_l_enable <= 1'b1;
            k_out_i_enable <= 1'b1;
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_l_k_out_loop <= index_l_k_out_loop + ONE_CONTROL;
            index_i_k_out_loop <= ZERO_CONTROL;
            index_k_k_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_k_out_fsm_int <= STATE_CLEAN_K_OUT_L;
          end

        end
        STATE_OUTPUT_K_OUT_I: begin  // STEP 3

          if ((index_i_k_out_loop < size_l_in - ONE_CONTROL) && (index_k_k_out_loop == size_w_in - ONE_CONTROL)) begin
            // Data Outputs
            k_out <= tensor_k_out_int[tensor_index(index_l_k_out_loop, index_i_k_out_loop, index_k_k_out_loop)];

            // Control Outputs
            k_out_i_enable <= 1'b1;
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_i_k_out_loop <= index_i_k_out_loop + ONE_CONTROL;
            index_k_k_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_k_out_fsm_int <= STATE_CLEAN_K_OUT_I;
          end

        end
        STATE_OUTPUT_K_OUT_K: begin  // STEP 4

          if (index_k_k_out_loop < size_w_in - ONE_CONTROL) begin
            // Data Outputs
            k_out <= tensor_k_out_int[tensor_index(index_l_k_out_loop, index_i_k_out_loop, index_k_k_out_loop)];

            // Control Outputs
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_k_k_out_loop <= index_k_k_out_loop + ONE_CONTROL;

            // FSM Control
            controller_k_out_fsm_int <= STATE_CLEAN_K_OUT_K;
          end

        end
        default: begin
          // FSM Control
          controller_k_out_fsm_int <= STATE_STARTER_K_OUT;
        end
      endcase
    end
  end

  // dD(l;i;m) = summation(do(t;l) · rho(t;i;m))[t in 0 to T-1]
  always @(posedge clk or negedge rst) begin : p_d_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      d_out <= ZERO_DATA;

      // Control Outputs
      ready_d_out_driver <= 1'b0;

      d_out_l_enable <= 1'b0;
      d_out_i_enable <= 1'b0;
      d_out_m_enable <= 1'b0;

      // Control Internal
      index_l_d_out_loop <= ZERO_CONTROL;
      index_i_d_out_loop <= ZERO_CONTROL;
      index_m_d_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_d_out_fsm_int)
        STATE_STARTER_D_OUT: begin  // STEP 0
          if (data_rho_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1 &&
              data_i_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1) begin
            // Data Internal

            // Control Internal
            index_l_d_out_loop <= ZERO_CONTROL;
            index_i_d_out_loop <= ZERO_CONTROL;
            index_m_d_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_d_out_fsm_int <= STATE_CLEAN_D_OUT_L;
          end

        end
        STATE_CLEAN_D_OUT_L: begin  // STEP 1

          // Control Outputs
          d_out_l_enable <= 1'b0;
          d_out_i_enable <= 1'b0;
          d_out_m_enable <= 1'b0;

          // FSM Control
          controller_d_out_fsm_int <= STATE_OUTPUT_D_OUT_M;

        end
        STATE_CLEAN_D_OUT_I: begin  // STEP 2

          // Control Outputs
          d_out_i_enable <= 1'b0;
          d_out_m_enable <= 1'b0;

          // FSM Control
          if (index_m_d_out_loop == size_w_in - ONE_CONTROL) begin
            controller_d_out_fsm_int <= STATE_OUTPUT_D_OUT_I;
          end else begin
            controller_d_out_fsm_int <= STATE_OUTPUT_D_OUT_M;
          end

        end
        STATE_CLEAN_D_OUT_M: begin  // STEP 2

          // Control Outputs
          d_out_m_enable <= 1'b0;

          // FSM Control
          if ((index_l_d_out_loop == size_r_in - ONE_CONTROL) && (index_m_d_out_loop == size_w_in - ONE_CONTROL)) begin
            controller_d_out_fsm_int <= STATE_OUTPUT_D_OUT_L;
          end else if (index_m_d_out_loop == size_w_in - ONE_CONTROL) begin
            controller_d_out_fsm_int <= STATE_OUTPUT_D_OUT_I;
          end else begin
            controller_d_out_fsm_int <= STATE_OUTPUT_D_OUT_M;
          end

        end
        STATE_OUTPUT_D_OUT_L: begin  // STEP 3

          if ((index_l_d_out_loop == size_r_in - ONE_CONTROL) && (index_i_d_out_loop == size_l_in - ONE_CONTROL) &&
              (index_m_d_out_loop == size_w_in - ONE_CONTROL)) begin
            // Data Outputs
            d_out <= tensor_d_out_int[tensor_index(index_l_d_out_loop, index_i_d_out_loop, index_m_d_out_loop)];

            // Control Outputs
            ready_d_out_driver <= 1'b1;

            d_out_l_enable <= 1'b1;
            d_out_i_enable <= 1'b1;
            d_out_m_enable <= 1'b1;

            // Control Internal
            index_l_d_out_loop <= ZERO_CONTROL;
            index_i_d_out_loop <= ZERO_CONTROL;
            index_m_d_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_d_out_fsm_int <= STATE_STARTER_D_OUT;
          end else if ((index_l_d_out_loop < size_r_in - ONE_CONTROL) && (index_i_d_out_loop == size_l_in - ONE_CONTROL)
                       && (index_m_d_out_loop == size_w_in - ONE_CONTROL)) begin
            // Data Outputs
            d_out <= tensor_d_out_int[tensor_index(index_l_d_out_loop, index_i_d_out_loop, index_m_d_out_loop)];

            // Control Outputs
            d_out_l_enable <= 1'b1;
            d_out_i_enable <= 1'b1;
            d_out_m_enable <= 1'b1;

            // Control Internal
            index_l_d_out_loop <= index_l_d_out_loop + ONE_CONTROL;
            index_i_d_out_loop <= ZERO_CONTROL;
            index_m_d_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_d_out_fsm_int <= STATE_CLEAN_D_OUT_L;
          end

        end
        STATE_OUTPUT_D_OUT_I: begin  // STEP 3

          if ((index_i_d_out_loop < size_l_in - ONE_CONTROL) && (index_m_d_out_loop == size_w_in - ONE_CONTROL)) begin
            // Data Outputs
            d_out <= tensor_d_out_int[tensor_index(index_l_d_out_loop, index_i_d_out_loop, index_m_d_out_loop)];

            // Control Outputs
            d_out_i_enable <= 1'b1;
            d_out_m_enable <= 1'b1;

            // Control Internal
            index_i_d_out_loop <= index_i_d_out_loop + ONE_CONTROL;
            index_m_d_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_d_out_fsm_int <= STATE_CLEAN_D_OUT_I;
          end

        end
        STATE_OUTPUT_D_OUT_M: begin  // STEP 4

          if (index_m_d_out_loop < size_w_in - ONE_CONTROL) begin
            // Data Outputs
            d_out <= tensor_d_out_int[tensor_index(index_l_d_out_loop, index_i_d_out_loop, index_m_d_out_loop)];

            // Control Outputs
            d_out_m_enable <= 1'b1;

            // Control Internal
            index_m_d_out_loop <= index_m_d_out_loop + ONE_CONTROL;

            // FSM Control
            controller_d_out_fsm_int <= STATE_CLEAN_D_OUT_M;
          end

        end
        default: begin
          // FSM Control
          controller_d_out_fsm_int <= STATE_STARTER_D_OUT;
        end
      endcase
    end
  end

  // dU(l;m) = summation(do(t+1;l) · h(t;m))[t in 0 to T-1]
  always @(posedge clk or negedge rst) begin : p_u_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      u_out <= ZERO_DATA;

      // Control Outputs
      ready_u_out_driver <= 1'b0;

      u_out_l_enable <= 1'b0;
      u_out_p_enable <= 1'b0;

      // Control Internal
      index_l_u_out_loop <= ZERO_CONTROL;
      index_p_u_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_u_out_fsm_int)
        STATE_STARTER_U_OUT: begin  // STEP 0
          if (data_h_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1 && data_i_in_enable_int == 1'b1 &&
              data_s_in_enable_int == 1'b1) begin
            // Data Internal

            // Control Internal
            index_l_u_out_loop <= ZERO_CONTROL;
            index_p_u_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_u_out_fsm_int <= STATE_CLEAN_U_OUT_L;
          end

        end
        STATE_CLEAN_U_OUT_L: begin  // STEP 1
          // Control Outputs
          u_out_l_enable <= 1'b0;
          u_out_p_enable <= 1'b0;

          // FSM Control
          controller_u_out_fsm_int <= STATE_OUTPUT_U_OUT_P;

        end
        STATE_CLEAN_U_OUT_P: begin  // STEP 2

          // Control Outputs
          u_out_p_enable <= 1'b0;

          // FSM Control
          if (index_p_u_out_loop == THREE_CONTROL - ONE_CONTROL) begin
            controller_u_out_fsm_int <= STATE_OUTPUT_U_OUT_L;
          end else begin
            controller_u_out_fsm_int <= STATE_OUTPUT_U_OUT_P;
          end

        end
        STATE_OUTPUT_U_OUT_L: begin  // STEP 3

          if ((index_l_u_out_loop == size_l_in - ONE_CONTROL) &&
              (index_p_u_out_loop == THREE_CONTROL - ONE_CONTROL)) begin
            // Data Outputs
            u_out <= matrix_u_out_int[matrix_index(index_l_u_out_loop, index_p_u_out_loop)];

            // Control Outputs
            ready_u_out_driver <= 1'b1;

            u_out_l_enable <= 1'b1;
            u_out_p_enable <= 1'b1;

            // Control Internal
            index_l_u_out_loop <= ZERO_CONTROL;
            index_p_u_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_u_out_fsm_int <= STATE_STARTER_U_OUT;
          end else if ((index_l_u_out_loop < size_l_in - ONE_CONTROL) &&
                       (index_p_u_out_loop == THREE_CONTROL - ONE_CONTROL)) begin
            // Data Outputs
            u_out <= matrix_u_out_int[matrix_index(index_l_u_out_loop, index_p_u_out_loop)];

            // Control Outputs
            u_out_l_enable <= 1'b1;
            u_out_p_enable <= 1'b1;

            // Control Internal
            index_l_u_out_loop <= index_l_u_out_loop + ONE_CONTROL;
            index_p_u_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_u_out_fsm_int <= STATE_CLEAN_U_OUT_L;
          end

        end
        STATE_OUTPUT_U_OUT_P: begin  // STEP 4

          if (index_p_u_out_loop < THREE_CONTROL - ONE_CONTROL) begin
          end else if ((index_l_u_out_loop < size_l_in - ONE_CONTROL) &&
                       (index_p_u_out_loop == THREE_CONTROL - ONE_CONTROL)) begin
            // Data Outputs
            u_out <= matrix_u_out_int[matrix_index(index_l_u_out_loop, index_p_u_out_loop)];

            // Control Outputs
            u_out_p_enable <= 1'b1;

            // Control Internal
            index_p_u_out_loop <= index_p_u_out_loop + ONE_CONTROL;

            // FSM Control
            controller_u_out_fsm_int <= STATE_CLEAN_U_OUT_P;
          end

        end
        default: begin
          // FSM Control
          controller_u_out_fsm_int <= STATE_STARTER_U_OUT;
        end
      endcase
    end
  end

  // dV(l;s) = summation(do(t;l) · xi(t;s))[t in 0 to T]
  always @(posedge clk or negedge rst) begin : p_v_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      v_out <= ZERO_DATA;

      // Control Outputs
      ready_v_out_driver <= 1'b0;

      v_out_l_enable <= 1'b0;
      v_out_s_enable <= 1'b0;

      // Control Internal
      index_l_v_out_loop <= ZERO_CONTROL;
      index_s_v_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_v_out_fsm_int)
        STATE_STARTER_V_OUT: begin  // STEP 0
          if (data_xi_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1 &&
              data_i_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1) begin
            // Data Internal

            // Control Internal
            index_l_v_out_loop <= ZERO_CONTROL;
            index_s_v_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_v_out_fsm_int <= STATE_CLEAN_V_OUT_L;
          end

        end
        STATE_CLEAN_V_OUT_L: begin  // STEP 1

          // Control Outputs
          v_out_l_enable <= 1'b0;
          v_out_s_enable <= 1'b0;

          // FSM Control
          controller_v_out_fsm_int <= STATE_OUTPUT_V_OUT_S;

        end
        STATE_CLEAN_V_OUT_S: begin  // STEP 2

          // Control Outputs
          v_out_s_enable <= 1'b0;

          // FSM Control
          if (index_s_v_out_loop == size_s_in - ONE_CONTROL) begin
            controller_v_out_fsm_int <= STATE_OUTPUT_V_OUT_L;
          end else begin
            controller_v_out_fsm_int <= STATE_OUTPUT_V_OUT_S;
          end

        end
        STATE_OUTPUT_V_OUT_L: begin  // STEP 3

          if ((index_l_v_out_loop == size_l_in - ONE_CONTROL) && (index_s_v_out_loop == size_s_in - ONE_CONTROL)) begin
            // Data Outputs
            v_out <= matrix_v_out_int[matrix_index(index_l_v_out_loop, index_s_v_out_loop)];

            // Control Outputs
            ready_v_out_driver <= 1'b1;

            v_out_l_enable <= 1'b1;
            v_out_s_enable <= 1'b1;

            // Control Internal
            index_l_v_out_loop <= ZERO_CONTROL;
            index_s_v_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_v_out_fsm_int <= STATE_STARTER_V_OUT;
          end else
            if ((index_l_v_out_loop < size_l_in - ONE_CONTROL) && (index_s_v_out_loop == size_s_in - ONE_CONTROL)) begin
            // Data Outputs
            v_out <= matrix_v_out_int[matrix_index(index_l_v_out_loop, index_s_v_out_loop)];

            // Control Outputs
            v_out_l_enable <= 1'b1;
            v_out_s_enable <= 1'b1;

            // Control Internal
            index_l_v_out_loop <= index_l_v_out_loop + ONE_CONTROL;
            index_s_v_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_v_out_fsm_int <= STATE_CLEAN_V_OUT_L;
          end

        end
        STATE_OUTPUT_V_OUT_S: begin  // STEP 4

          if (index_s_v_out_loop < size_s_in - ONE_CONTROL) begin
            // Data Outputs
            v_out <= matrix_v_out_int[matrix_index(index_l_v_out_loop, index_s_v_out_loop)];

            // Control Outputs
            v_out_s_enable <= 1'b1;

            // Control Internal
            index_s_v_out_loop <= index_s_v_out_loop + ONE_CONTROL;

            // FSM Control
            controller_v_out_fsm_int <= STATE_CLEAN_V_OUT_S;
          end

        end
        default: begin
          // FSM Control
          controller_v_out_fsm_int <= STATE_STARTER_V_OUT;
        end
      endcase
    end
  end

  // db(l) = summation(do(t;l))[t in 0 to T]
  always @(posedge clk or negedge rst) begin : p_b_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      b_out <= ZERO_DATA;

      // Control Outputs
      ready_b_out_driver <= 1'b0;

      b_out_l_enable <= 1'b0;

      // Control Internal
      index_l_b_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_b_out_fsm_int)
        STATE_STARTER_B_OUT: begin  // STEP 0
          if (data_h_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1 && data_i_in_enable_int == 1'b1 &&
              data_s_in_enable_int == 1'b1) begin
            // Data Internal

            // Control Internal
            index_l_b_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= STATE_CLEAN_B_OUT_L;
          end

        end
        STATE_CLEAN_B_OUT_L: begin  // STEP 1
          // Control Outputs
          b_out_l_enable <= 1'b0;

          // FSM Control
          controller_b_out_fsm_int <= STATE_OUTPUT_B_OUT_L;

        end
        STATE_OUTPUT_B_OUT_L: begin  // STEP 2

          if (index_l_b_out_loop == size_l_in - ONE_CONTROL) begin
            // Data Outputs
            b_out <= vector_b_out_int[index_l_b_out_loop];

            // Control Outputs
            ready_b_out_driver <= 1'b1;

            b_out_l_enable <= 1'b1;

            // Control Internal
            index_l_b_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= STATE_STARTER_B_OUT;
          end else if (index_l_b_out_loop < size_l_in - ONE_CONTROL) begin
            // Data Outputs
            b_out <= vector_b_out_int[index_l_b_out_loop];

            // Control Outputs
            b_out_l_enable <= 1'b1;

            // Control Internal
            index_l_b_out_loop <= index_l_b_out_loop + ONE_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= STATE_CLEAN_B_OUT_L;
          end

        end
        default: begin
          // FSM Control
          controller_b_out_fsm_int <= STATE_STARTER_B_OUT;
        end
      endcase
    end
  end

  // SCALAR ADDER
  accelerator_scalar_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_float_adder),
    .ready(ready_scalar_float_adder),

    .operation(operation_scalar_float_adder),

    // DATA
    .data_a_in(data_a_in_scalar_float_adder),
    .data_b_in(data_b_in_scalar_float_adder),

    .data_out    (data_out_scalar_float_adder),
    .overflow_out(overflow_out_scalar_float_adder)
  );

  // VECTOR SUMMATION
  accelerator_vector_summation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_summation (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_summation),
    .ready(ready_vector_summation),

    .data_in_length_enable(data_in_length_enable_vector_summation),
    .data_in_enable       (data_in_enable_vector_summation),

    .data_length_enable(data_enable_length_vector_summation),
    .data_enable       (data_enable_vector_summation),

    .data_out_enable(data_out_enable_vector_summation),

    // DATA
    .size_in  (size_in_vector_summation),
    .length_in(length_in_vector_summation),
    .data_in  (data_in_vector_summation),
    .data_out (data_out_vector_summation)
  );

  // SCALAR MULTIPLIER
  accelerator_scalar_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_multiplier (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_float_multiplier),
    .ready(ready_scalar_float_multiplier),

    // DATA
    .data_a_in(data_a_in_scalar_float_multiplier),
    .data_b_in(data_b_in_scalar_float_multiplier),

    .data_out    (data_out_scalar_float_multiplier),
    .overflow_out(overflow_out_scalar_float_multiplier)
  );

  // VECTOR DIFFERENTIATION
  accelerator_vector_differentiation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_differentiation (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_differentiation),
    .ready(ready_vector_differentiation),

    .data_in_enable(data_in_enable_vector_differentiation),

    .data_out_enable(data_out_enable_vector_differentiation),

    // DATA
    .size_in  (size_in_vector_differentiation),
    .length_in(length_in_vector_differentiation),
    .data_in  (data_in_vector_differentiation),
    .data_out (data_out_vector_differentiation)
  );

endmodule
