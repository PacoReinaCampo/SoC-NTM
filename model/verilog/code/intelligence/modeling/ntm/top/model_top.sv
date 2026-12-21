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

module model_top #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4,
  parameter integer SIZE_T = 3,
  parameter USE_LSTM = 0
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

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_ntm_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // W_IN [L,X],  X_IN [X]
  // K_IN [R,L,W]
  // D_IN [R,L,M]
  // V_IN [L,S]
  // U_IN [L,L]
  // B_IN [L]

  // P_IN [R,Y,W]
  // Q_IN [Y,L]

  // Outputs:
  // Y_OUT [Y]

  // Each input channel requests a sample, waits for its enables and advances independently.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [1:0] {IDLE_STATE, INPUT_STATE, REQUEST_STATE} input_fsm;

  typedef enum logic [1:0] {
    STARTER_Y_OUT_STATE,
    CLEAN_Y_OUT_Y_STATE,
    OUTPUT_Y_OUT_Y_STATE
  } controller_y_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Size
  wire                 [CONTROL_SIZE-1:0] SIZE_M_IN;
  wire                 [CONTROL_SIZE-1:0] SIZE_S_IN;

  // Finite State Machine
  input_fsm                               controller_w_in_fsm_int = IDLE_STATE;
  input_fsm                               controller_k_in_fsm_int = IDLE_STATE;
  input_fsm                               controller_u_in_fsm_int = IDLE_STATE;
  input_fsm                               controller_v_in_fsm_int = IDLE_STATE;
  input_fsm                               controller_d_in_fsm_int = IDLE_STATE;
  input_fsm                               controller_b_in_fsm_int = IDLE_STATE;

  input_fsm                               controller_x_in_fsm_int = IDLE_STATE;

  input_fsm                               controller_p_in_fsm_int = IDLE_STATE;
  input_fsm                               controller_q_in_fsm_int = IDLE_STATE;

  controller_y_out_fsm                    controller_y_out_fsm_int = STARTER_Y_OUT_STATE;

  reg computing;

  // Buffer
  matrix_buffer                           matrix_w_in_int;
  tensor_buffer                           tensor_k_in_int;
  matrix_buffer                           matrix_u_in_int;
  ntm_v_buffer                            matrix_v_in_int;
  ntm_d_buffer                            tensor_d_in_int;
  vector_buffer                           vector_b_in_int;

  vector_buffer                           vector_x_in_int;

  tensor_buffer                           tensor_p_in_int;
  matrix_buffer                           matrix_q_in_int;

  vector_buffer                           vector_y_out_int;

  // Control Internal
  reg                  [CONTROL_SIZE-1:0] index_l_w_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_x_w_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_i_k_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_l_k_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_k_k_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_l_u_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_p_u_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_l_v_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_s_v_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_i_d_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_l_d_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_m_d_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_l_b_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_x_x_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_i_p_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_y_p_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_k_p_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_y_q_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_l_q_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_y_y_out_loop;

  reg                                     data_w_in_enable_int;
  reg                                     data_k_in_enable_int;
  reg                                     data_u_in_enable_int;
  reg                                     data_v_in_enable_int;
  reg                                     data_d_in_enable_int;
  reg                                     data_b_in_enable_int;

  reg                                     data_x_in_enable_int;

  reg                                     data_p_in_enable_int;
  reg                                     data_q_in_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // SIZE
  // ARITHMETIC M: [RHO] = N + W + 3
  assign SIZE_M_IN = SIZE_N_IN + SIZE_W_IN + (CONTROL_SIZE)'(3);

  // ARITHMETIC S: [XI] = 2·W
  assign SIZE_S_IN = SIZE_W_IN + SIZE_W_IN;

  // W_IN [L,X], X varies fastest
  initial begin
    if (SIZE_T < 2 || SIZE_T > 65535) $fatal(1, "SIZE_T must be in 2..65535");
  end

  always @(posedge CLK or negedge RST) begin : w_in_fsm
    if (RST == 1'b0) begin
      controller_w_in_fsm_int <= IDLE_STATE;
      W_OUT_X_ENABLE <= 1'b0;
      W_OUT_L_ENABLE <= 1'b0;
      data_w_in_enable_int <= 1'b0;
      index_x_w_in_loop <= ZERO_CONTROL;
      index_l_w_in_loop <= ZERO_CONTROL;
    end else begin
      W_OUT_X_ENABLE <= 1'b0;
      W_OUT_L_ENABLE <= 1'b0;

      case (controller_w_in_fsm_int)
        IDLE_STATE: begin
          if (START == 1'b1) begin
            index_x_w_in_loop <= ZERO_CONTROL;
            index_l_w_in_loop <= ZERO_CONTROL;
            W_OUT_X_ENABLE <= 1'b1;
            W_OUT_L_ENABLE <= 1'b1;
            data_w_in_enable_int <= 1'b0;
            controller_w_in_fsm_int <= INPUT_STATE;
          end
        end

        INPUT_STATE: begin
          if ((W_IN_L_ENABLE == 1'b1 || index_x_w_in_loop != ZERO_CONTROL) && (W_IN_X_ENABLE == 1'b1)) begin
            matrix_w_in_int[matrix_index(index_l_w_in_loop, index_x_w_in_loop)] <= W_IN;
            controller_w_in_fsm_int <= REQUEST_STATE;
          end
        end

        REQUEST_STATE: begin
          if (index_x_w_in_loop < SIZE_X_IN - ONE_CONTROL) begin
            index_x_w_in_loop <= index_x_w_in_loop + ONE_CONTROL;
            W_OUT_X_ENABLE <= 1'b1;
            controller_w_in_fsm_int <= INPUT_STATE;
          end else if (index_l_w_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            index_l_w_in_loop <= index_l_w_in_loop + ONE_CONTROL;
            index_x_w_in_loop <= ZERO_CONTROL;
            W_OUT_L_ENABLE <= 1'b1;
            W_OUT_X_ENABLE <= 1'b1;
            controller_w_in_fsm_int <= INPUT_STATE;
          end else begin
            data_w_in_enable_int <= 1'b1;
            controller_w_in_fsm_int <= IDLE_STATE;
          end
        end
        default: controller_w_in_fsm_int <= IDLE_STATE;
      endcase
    end
  end

  // K_IN [I,L,K]
  always @(posedge CLK or negedge RST) begin : k_in_fsm
    if (RST == 1'b0) begin
      controller_k_in_fsm_int <= IDLE_STATE;
      K_OUT_I_ENABLE <= 1'b0;
      K_OUT_L_ENABLE <= 1'b0;
      K_OUT_K_ENABLE <= 1'b0;
      data_k_in_enable_int <= 1'b0;
      index_i_k_in_loop <= ZERO_CONTROL;
      index_l_k_in_loop <= ZERO_CONTROL;
      index_k_k_in_loop <= ZERO_CONTROL;
    end else begin
      K_OUT_I_ENABLE <= 1'b0;
      K_OUT_L_ENABLE <= 1'b0;
      K_OUT_K_ENABLE <= 1'b0;

      case (controller_k_in_fsm_int)
        IDLE_STATE: begin
          if (START == 1'b1) begin
            index_i_k_in_loop <= ZERO_CONTROL;
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;
            K_OUT_I_ENABLE <= 1'b1;
            K_OUT_L_ENABLE <= 1'b1;
            K_OUT_K_ENABLE <= 1'b1;
            data_k_in_enable_int <= 1'b0;
            controller_k_in_fsm_int <= INPUT_STATE;
          end
        end

        INPUT_STATE: begin
          if ((K_IN_I_ENABLE == 1'b1 || index_l_k_in_loop != ZERO_CONTROL || index_k_k_in_loop != ZERO_CONTROL) && (K_IN_L_ENABLE == 1'b1 || index_k_k_in_loop != ZERO_CONTROL) && (K_IN_K_ENABLE == 1'b1)) begin
            tensor_k_in_int[tensor_index(index_i_k_in_loop, index_l_k_in_loop, index_k_k_in_loop)] <= K_IN;
            controller_k_in_fsm_int <= REQUEST_STATE;
          end
        end

        REQUEST_STATE: begin
          if (index_k_k_in_loop < SIZE_W_IN - ONE_CONTROL) begin
            index_k_k_in_loop <= index_k_k_in_loop + ONE_CONTROL;
            K_OUT_K_ENABLE <= 1'b1;
            controller_k_in_fsm_int <= INPUT_STATE;
          end else if (index_l_k_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            index_l_k_in_loop <= index_l_k_in_loop + ONE_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;
            K_OUT_L_ENABLE <= 1'b1;
            K_OUT_K_ENABLE <= 1'b1;
            controller_k_in_fsm_int <= INPUT_STATE;
          end else if (index_i_k_in_loop < SIZE_R_IN - ONE_CONTROL) begin
            index_i_k_in_loop <= index_i_k_in_loop + ONE_CONTROL;
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;
            K_OUT_I_ENABLE <= 1'b1;
            K_OUT_L_ENABLE <= 1'b1;
            K_OUT_K_ENABLE <= 1'b1;
            controller_k_in_fsm_int <= INPUT_STATE;
          end else begin
            data_k_in_enable_int <= 1'b1;
            controller_k_in_fsm_int <= IDLE_STATE;
          end
        end
        default: controller_k_in_fsm_int <= IDLE_STATE;
      endcase
    end
  end

  // U_IN [L,P]
  always @(posedge CLK or negedge RST) begin : u_in_fsm
    if (RST == 1'b0) begin
      controller_u_in_fsm_int <= IDLE_STATE;
      U_OUT_L_ENABLE <= 1'b0;
      U_OUT_P_ENABLE <= 1'b0;
      data_u_in_enable_int <= 1'b0;
      index_l_u_in_loop <= ZERO_CONTROL;
      index_p_u_in_loop <= ZERO_CONTROL;
    end else begin
      U_OUT_L_ENABLE <= 1'b0;
      U_OUT_P_ENABLE <= 1'b0;

      case (controller_u_in_fsm_int)
        IDLE_STATE: begin
          if (START == 1'b1) begin
            index_l_u_in_loop <= ZERO_CONTROL;
            index_p_u_in_loop <= ZERO_CONTROL;
            U_OUT_L_ENABLE <= 1'b1;
            U_OUT_P_ENABLE <= 1'b1;
            data_u_in_enable_int <= 1'b0;
            controller_u_in_fsm_int <= INPUT_STATE;
          end
        end

        INPUT_STATE: begin
          if ((U_IN_L_ENABLE == 1'b1 || index_p_u_in_loop != ZERO_CONTROL) && (U_IN_P_ENABLE == 1'b1)) begin
            matrix_u_in_int[matrix_index(index_l_u_in_loop, index_p_u_in_loop)] <= U_IN;
            controller_u_in_fsm_int <= REQUEST_STATE;
          end
        end

        REQUEST_STATE: begin
          if (index_p_u_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            index_p_u_in_loop <= index_p_u_in_loop + ONE_CONTROL;
            U_OUT_P_ENABLE <= 1'b1;
            controller_u_in_fsm_int <= INPUT_STATE;
          end else if (index_l_u_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            index_l_u_in_loop <= index_l_u_in_loop + ONE_CONTROL;
            index_p_u_in_loop <= ZERO_CONTROL;
            U_OUT_L_ENABLE <= 1'b1;
            U_OUT_P_ENABLE <= 1'b1;
            controller_u_in_fsm_int <= INPUT_STATE;
          end else begin
            data_u_in_enable_int <= 1'b1;
            controller_u_in_fsm_int <= IDLE_STATE;
          end
        end
        default: controller_u_in_fsm_int <= IDLE_STATE;
      endcase
    end
  end

  // V_IN [L,S]
  always @(posedge CLK or negedge RST) begin : v_in_fsm
    if (RST == 1'b0) begin
      controller_v_in_fsm_int <= IDLE_STATE;
      V_OUT_L_ENABLE <= 1'b0;
      V_OUT_S_ENABLE <= 1'b0;
      data_v_in_enable_int <= 1'b0;
      index_l_v_in_loop <= ZERO_CONTROL;
      index_s_v_in_loop <= ZERO_CONTROL;
    end else begin
      V_OUT_L_ENABLE <= 1'b0;
      V_OUT_S_ENABLE <= 1'b0;

      case (controller_v_in_fsm_int)
        IDLE_STATE: begin
          if (START == 1'b1) begin
            index_l_v_in_loop <= ZERO_CONTROL;
            index_s_v_in_loop <= ZERO_CONTROL;
            V_OUT_L_ENABLE <= 1'b1;
            V_OUT_S_ENABLE <= 1'b1;
            data_v_in_enable_int <= 1'b0;
            controller_v_in_fsm_int <= INPUT_STATE;
          end
        end

        INPUT_STATE: begin
          if ((V_IN_L_ENABLE == 1'b1 || index_s_v_in_loop != ZERO_CONTROL) && (V_IN_S_ENABLE == 1'b1)) begin
            matrix_v_in_int[ntm_v_index(index_l_v_in_loop, index_s_v_in_loop)] <= V_IN;
            controller_v_in_fsm_int <= REQUEST_STATE;
          end
        end

        REQUEST_STATE: begin
          if (index_s_v_in_loop < SIZE_S_IN - ONE_CONTROL) begin
            index_s_v_in_loop <= index_s_v_in_loop + ONE_CONTROL;
            V_OUT_S_ENABLE <= 1'b1;
            controller_v_in_fsm_int <= INPUT_STATE;
          end else if (index_l_v_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            index_l_v_in_loop <= index_l_v_in_loop + ONE_CONTROL;
            index_s_v_in_loop <= ZERO_CONTROL;
            V_OUT_L_ENABLE <= 1'b1;
            V_OUT_S_ENABLE <= 1'b1;
            controller_v_in_fsm_int <= INPUT_STATE;
          end else begin
            data_v_in_enable_int <= 1'b1;
            controller_v_in_fsm_int <= IDLE_STATE;
          end
        end
        default: controller_v_in_fsm_int <= IDLE_STATE;
      endcase
    end
  end

  // D_IN [I,L,M]
  always @(posedge CLK or negedge RST) begin : d_in_fsm
    if (RST == 1'b0) begin
      controller_d_in_fsm_int <= IDLE_STATE;
      D_OUT_I_ENABLE <= 1'b0;
      D_OUT_L_ENABLE <= 1'b0;
      D_OUT_M_ENABLE <= 1'b0;
      data_d_in_enable_int <= 1'b0;
      index_i_d_in_loop <= ZERO_CONTROL;
      index_l_d_in_loop <= ZERO_CONTROL;
      index_m_d_in_loop <= ZERO_CONTROL;
    end else begin
      D_OUT_I_ENABLE <= 1'b0;
      D_OUT_L_ENABLE <= 1'b0;
      D_OUT_M_ENABLE <= 1'b0;

      case (controller_d_in_fsm_int)
        IDLE_STATE: begin
          if (START == 1'b1) begin
            index_i_d_in_loop <= ZERO_CONTROL;
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;
            D_OUT_I_ENABLE <= 1'b1;
            D_OUT_L_ENABLE <= 1'b1;
            D_OUT_M_ENABLE <= 1'b1;
            data_d_in_enable_int <= 1'b0;
            controller_d_in_fsm_int <= INPUT_STATE;
          end
        end

        INPUT_STATE: begin
          if ((D_IN_I_ENABLE == 1'b1 || index_l_d_in_loop != ZERO_CONTROL || index_m_d_in_loop != ZERO_CONTROL) && (D_IN_L_ENABLE == 1'b1 || index_m_d_in_loop != ZERO_CONTROL) && (D_IN_M_ENABLE == 1'b1)) begin
            tensor_d_in_int[ntm_d_index(index_i_d_in_loop, index_l_d_in_loop, index_m_d_in_loop)] <= D_IN;
            controller_d_in_fsm_int <= REQUEST_STATE;
          end
        end

        REQUEST_STATE: begin
          if (index_m_d_in_loop < SIZE_M_IN - ONE_CONTROL) begin
            index_m_d_in_loop <= index_m_d_in_loop + ONE_CONTROL;
            D_OUT_M_ENABLE <= 1'b1;
            controller_d_in_fsm_int <= INPUT_STATE;
          end else if (index_l_d_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            index_l_d_in_loop <= index_l_d_in_loop + ONE_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;
            D_OUT_L_ENABLE <= 1'b1;
            D_OUT_M_ENABLE <= 1'b1;
            controller_d_in_fsm_int <= INPUT_STATE;
          end else if (index_i_d_in_loop < SIZE_R_IN - ONE_CONTROL) begin
            index_i_d_in_loop <= index_i_d_in_loop + ONE_CONTROL;
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;
            D_OUT_I_ENABLE <= 1'b1;
            D_OUT_L_ENABLE <= 1'b1;
            D_OUT_M_ENABLE <= 1'b1;
            controller_d_in_fsm_int <= INPUT_STATE;
          end else begin
            data_d_in_enable_int <= 1'b1;
            controller_d_in_fsm_int <= IDLE_STATE;
          end
        end
        default: controller_d_in_fsm_int <= IDLE_STATE;
      endcase
    end
  end

  // B_IN [L]
  always @(posedge CLK or negedge RST) begin : b_in_fsm
    if (RST == 1'b0) begin
      controller_b_in_fsm_int <= IDLE_STATE;
      B_OUT_ENABLE <= 1'b0;
      data_b_in_enable_int <= 1'b0;
      index_l_b_in_loop <= ZERO_CONTROL;
    end else begin
      B_OUT_ENABLE <= 1'b0;

      case (controller_b_in_fsm_int)
        IDLE_STATE: begin
          if (START == 1'b1) begin
            index_l_b_in_loop <= ZERO_CONTROL;
            B_OUT_ENABLE <= 1'b1;
            data_b_in_enable_int <= 1'b0;
            controller_b_in_fsm_int <= INPUT_STATE;
          end
        end

        INPUT_STATE: begin
          if ((B_IN_ENABLE == 1'b1)) begin
            vector_b_in_int[index_l_b_in_loop] <= B_IN;
            controller_b_in_fsm_int <= REQUEST_STATE;
          end
        end

        REQUEST_STATE: begin
          if (index_l_b_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            index_l_b_in_loop <= index_l_b_in_loop + ONE_CONTROL;
            B_OUT_ENABLE <= 1'b1;
            controller_b_in_fsm_int <= INPUT_STATE;
          end else begin
            data_b_in_enable_int <= 1'b1;
            controller_b_in_fsm_int <= IDLE_STATE;
          end
        end
        default: controller_b_in_fsm_int <= IDLE_STATE;
      endcase
    end
  end

  // X_IN [X]
  always @(posedge CLK or negedge RST) begin : x_in_fsm
    if (RST == 1'b0) begin
      controller_x_in_fsm_int <= IDLE_STATE;
      X_OUT_ENABLE <= 1'b0;
      data_x_in_enable_int <= 1'b0;
      index_x_x_in_loop <= ZERO_CONTROL;
    end else begin
      X_OUT_ENABLE <= 1'b0;

      case (controller_x_in_fsm_int)
        IDLE_STATE: begin
          if (START == 1'b1) begin
            index_x_x_in_loop <= ZERO_CONTROL;
            X_OUT_ENABLE <= 1'b1;
            data_x_in_enable_int <= 1'b0;
            controller_x_in_fsm_int <= INPUT_STATE;
          end
        end

        INPUT_STATE: begin
          if ((X_IN_ENABLE == 1'b1)) begin
            vector_x_in_int[index_x_x_in_loop] <= X_IN;
            controller_x_in_fsm_int <= REQUEST_STATE;
          end
        end

        REQUEST_STATE: begin
          if (index_x_x_in_loop < SIZE_X_IN - ONE_CONTROL) begin
            index_x_x_in_loop <= index_x_x_in_loop + ONE_CONTROL;
            X_OUT_ENABLE <= 1'b1;
            controller_x_in_fsm_int <= INPUT_STATE;
          end else begin
            data_x_in_enable_int <= 1'b1;
            controller_x_in_fsm_int <= IDLE_STATE;
          end
        end
        default: controller_x_in_fsm_int <= IDLE_STATE;
      endcase
    end
  end

  // P_IN [I,Y,K]
  always @(posedge CLK or negedge RST) begin : p_in_fsm
    if (RST == 1'b0) begin
      controller_p_in_fsm_int <= IDLE_STATE;
      P_OUT_I_ENABLE <= 1'b0;
      P_OUT_Y_ENABLE <= 1'b0;
      P_OUT_K_ENABLE <= 1'b0;
      data_p_in_enable_int <= 1'b0;
      index_i_p_in_loop <= ZERO_CONTROL;
      index_y_p_in_loop <= ZERO_CONTROL;
      index_k_p_in_loop <= ZERO_CONTROL;
    end else begin
      P_OUT_I_ENABLE <= 1'b0;
      P_OUT_Y_ENABLE <= 1'b0;
      P_OUT_K_ENABLE <= 1'b0;

      case (controller_p_in_fsm_int)
        IDLE_STATE: begin
          if (START == 1'b1) begin
            index_i_p_in_loop <= ZERO_CONTROL;
            index_y_p_in_loop <= ZERO_CONTROL;
            index_k_p_in_loop <= ZERO_CONTROL;
            P_OUT_I_ENABLE <= 1'b1;
            P_OUT_Y_ENABLE <= 1'b1;
            P_OUT_K_ENABLE <= 1'b1;
            data_p_in_enable_int <= 1'b0;
            controller_p_in_fsm_int <= INPUT_STATE;
          end
        end

        INPUT_STATE: begin
          if ((P_IN_I_ENABLE == 1'b1 || index_y_p_in_loop != ZERO_CONTROL || index_k_p_in_loop != ZERO_CONTROL) && (P_IN_Y_ENABLE == 1'b1 || index_k_p_in_loop != ZERO_CONTROL) && (P_IN_K_ENABLE == 1'b1)) begin
            tensor_p_in_int[tensor_index(index_i_p_in_loop, index_y_p_in_loop, index_k_p_in_loop)] <= P_IN;
            controller_p_in_fsm_int <= REQUEST_STATE;
          end
        end

        REQUEST_STATE: begin
          if (index_k_p_in_loop < SIZE_W_IN - ONE_CONTROL) begin
            index_k_p_in_loop <= index_k_p_in_loop + ONE_CONTROL;
            P_OUT_K_ENABLE <= 1'b1;
            controller_p_in_fsm_int <= INPUT_STATE;
          end else if (index_y_p_in_loop < SIZE_Y_IN - ONE_CONTROL) begin
            index_y_p_in_loop <= index_y_p_in_loop + ONE_CONTROL;
            index_k_p_in_loop <= ZERO_CONTROL;
            P_OUT_Y_ENABLE <= 1'b1;
            P_OUT_K_ENABLE <= 1'b1;
            controller_p_in_fsm_int <= INPUT_STATE;
          end else if (index_i_p_in_loop < SIZE_R_IN - ONE_CONTROL) begin
            index_i_p_in_loop <= index_i_p_in_loop + ONE_CONTROL;
            index_y_p_in_loop <= ZERO_CONTROL;
            index_k_p_in_loop <= ZERO_CONTROL;
            P_OUT_I_ENABLE <= 1'b1;
            P_OUT_Y_ENABLE <= 1'b1;
            P_OUT_K_ENABLE <= 1'b1;
            controller_p_in_fsm_int <= INPUT_STATE;
          end else begin
            data_p_in_enable_int <= 1'b1;
            controller_p_in_fsm_int <= IDLE_STATE;
          end
        end
        default: controller_p_in_fsm_int <= IDLE_STATE;
      endcase
    end
  end

  // Q_IN [Y,L]
  always @(posedge CLK or negedge RST) begin : q_in_fsm
    if (RST == 1'b0) begin
      controller_q_in_fsm_int <= IDLE_STATE;
      Q_OUT_Y_ENABLE <= 1'b0;
      Q_OUT_L_ENABLE <= 1'b0;
      data_q_in_enable_int <= 1'b0;
      index_y_q_in_loop <= ZERO_CONTROL;
      index_l_q_in_loop <= ZERO_CONTROL;
    end else begin
      Q_OUT_Y_ENABLE <= 1'b0;
      Q_OUT_L_ENABLE <= 1'b0;

      case (controller_q_in_fsm_int)
        IDLE_STATE: begin
          if (START == 1'b1) begin
            index_y_q_in_loop <= ZERO_CONTROL;
            index_l_q_in_loop <= ZERO_CONTROL;
            Q_OUT_Y_ENABLE <= 1'b1;
            Q_OUT_L_ENABLE <= 1'b1;
            data_q_in_enable_int <= 1'b0;
            controller_q_in_fsm_int <= INPUT_STATE;
          end
        end

        INPUT_STATE: begin
          if ((Q_IN_Y_ENABLE == 1'b1 || index_l_q_in_loop != ZERO_CONTROL) && (Q_IN_L_ENABLE == 1'b1)) begin
            matrix_q_in_int[matrix_index(index_y_q_in_loop, index_l_q_in_loop)] <= Q_IN;
            controller_q_in_fsm_int <= REQUEST_STATE;
          end
        end

        REQUEST_STATE: begin
          if (index_l_q_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            index_l_q_in_loop <= index_l_q_in_loop + ONE_CONTROL;
            Q_OUT_L_ENABLE <= 1'b1;
            controller_q_in_fsm_int <= INPUT_STATE;
          end else if (index_y_q_in_loop < SIZE_Y_IN - ONE_CONTROL) begin
            index_y_q_in_loop <= index_y_q_in_loop + ONE_CONTROL;
            index_l_q_in_loop <= ZERO_CONTROL;
            Q_OUT_Y_ENABLE <= 1'b1;
            Q_OUT_L_ENABLE <= 1'b1;
            controller_q_in_fsm_int <= INPUT_STATE;
          end else begin
            data_q_in_enable_int <= 1'b1;
            controller_q_in_fsm_int <= IDLE_STATE;
          end
        end
        default: controller_q_in_fsm_int <= IDLE_STATE;
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : y_out_fsm
    if (RST == 1'b0) begin
      controller_y_out_fsm_int <= STARTER_Y_OUT_STATE;
      computing <= 1'b0;

      // Data Outputs
      Y_OUT              <= ZERO_DATA;

      // Control Outputs
      READY              <= 1'b0;

      Y_OUT_ENABLE       <= 1'b0;

      // Control Internal
      index_y_y_out_loop <= ZERO_CONTROL;

    end else begin

      READY <= 1'b0;
      Y_OUT_ENABLE <= 1'b0;

      case (controller_y_out_fsm_int)
        STARTER_Y_OUT_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            computing <= 1'b1;
          end else if (computing == 1'b1 && data_w_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1 && data_u_in_enable_int == 1'b1 &&
                 data_v_in_enable_int == 1'b1 && data_d_in_enable_int == 1'b1 && data_b_in_enable_int == 1'b1 &&
                 data_x_in_enable_int == 1'b1 && data_p_in_enable_int == 1'b1 && data_q_in_enable_int == 1'b1) begin
            computing <= 1'b0;
            // Control Internal
            vector_y_out_int <= function_model_top(
              SIZE_T, SIZE_X_IN, SIZE_Y_IN, SIZE_N_IN, SIZE_W_IN, SIZE_L_IN, SIZE_R_IN, matrix_w_in_int, tensor_k_in_int, matrix_u_in_int, matrix_v_in_int, tensor_d_in_int, vector_b_in_int, vector_x_in_int, tensor_p_in_int, matrix_q_in_int, USE_LSTM
            );

            // Control Internal
            index_y_y_out_loop <= ZERO_CONTROL;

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

endmodule
