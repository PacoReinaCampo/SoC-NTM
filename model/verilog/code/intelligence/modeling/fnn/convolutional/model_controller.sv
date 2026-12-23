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
module model_controller #(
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
  output reg h_out_enable,

  // Enable transfers on the h path.
  output reg h_enable,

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

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // CONTROL
  // Sequence the w input state machine.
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

  // Sequence the h output state machine.
  always @(posedge clk or negedge rst) begin : p_h_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      h_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      h_enable <= 1'b0;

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

          h_enable <= 1'b0;

        end
        STATE_CLEAN_H_OUT_L: begin  // STEP 1

          if (index_l_h_out_loop == ZERO_CONTROL) begin
            if (data_w_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1 && data_u_in_enable_int == 1'b1 &&
                data_v_in_enable_int == 1'b1 && data_d_in_enable_int == 1'b1 && data_b_in_enable_int == 1'b1 &&
                data_x_in_enable_int == 1'b1 && data_r_in_enable_int == 1'b1 && data_xi_in_enable_int == 1'b1 &&
                data_rho_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1) begin
              // Data Internal
              vector_h_out_int <= function_model_fnn_convolutional_controller(
                size_x_in,
                size_w_in,
                size_l_in,
                size_r_in,
                size_s_in,
                size_m_in,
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
              controller_h_out_fsm_int <= STATE_OUTPUT_H_OUT_L;
            end
          end else begin
            // FSM Control
            controller_h_out_fsm_int <= STATE_OUTPUT_H_OUT_L;
          end

          // Control Outputs
          h_enable <= 1'b0;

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
          h_out <= vector_h_out_int[index_l_h_out_loop];

          // Control Outputs
          h_enable <= 1'b1;

        end
        default: begin
          // FSM Control
          controller_h_out_fsm_int <= STATE_STARTER_H_OUT;
        end
      endcase
    end
  end

endmodule
