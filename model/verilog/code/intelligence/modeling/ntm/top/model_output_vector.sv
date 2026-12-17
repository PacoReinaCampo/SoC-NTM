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

module model_output_vector #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input P_IN_I_ENABLE,
  input P_IN_Y_ENABLE,
  input P_IN_K_ENABLE,

  output reg P_OUT_I_ENABLE,
  output reg P_OUT_Y_ENABLE,
  output reg P_OUT_K_ENABLE,

  input R_IN_I_ENABLE,
  input R_IN_K_ENABLE,

  output reg R_OUT_I_ENABLE,
  output reg R_OUT_K_ENABLE,

  input Q_IN_Y_ENABLE,
  input Q_IN_L_ENABLE,

  output reg Q_OUT_Y_ENABLE,
  output reg Q_OUT_L_ENABLE,

  input H_IN_ENABLE,

  output reg H_OUT_ENABLE,

  output reg Y_OUT_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_Y_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,
  input [CONTROL_SIZE-1:0] SIZE_R_IN,

  input [DATA_SIZE-1:0] P_IN,
  input [DATA_SIZE-1:0] R_IN,

  input [DATA_SIZE-1:0] Q_IN,
  input [DATA_SIZE-1:0] H_IN,

  output reg [DATA_SIZE-1:0] Y_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_ntm_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // P_IN [R,Y,W], R_IN [Y,L]
  // Q_IN [Y,L],   H_IN [L]

  // Outputs:
  // Y_OUT [Y]

  // States:
  // INPUT_R_STATE, CLEAN_IN_R_STATE
  // INPUT_Y_STATE, CLEAN_IN_Y_STATE
  // INPUT_L_STATE, CLEAN_IN_L_STATE
  // INPUT_W_STATE, CLEAN_IN_W_STATE

  // OUTPUT_Y_STATE, CLEAN_OUT_Y_STATE

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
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
    STARTER_R_IN_STATE,
    INPUT_R_IN_I_STATE,
    INPUT_R_IN_K_STATE,
    CLEAN_R_IN_I_STATE,
    CLEAN_R_IN_K_STATE
  } controller_r_in_fsm;

  typedef enum logic [2:0] {
    STARTER_Q_IN_STATE,
    INPUT_Q_IN_Y_STATE,
    INPUT_Q_IN_L_STATE,
    CLEAN_Q_IN_Y_STATE,
    CLEAN_Q_IN_L_STATE
  } controller_q_in_fsm;

  typedef enum logic [1:0] {
    STARTER_H_IN_STATE,
    INPUT_H_IN_L_STATE,
    CLEAN_H_IN_L_STATE
  } controller_h_in_fsm;

  typedef enum logic [1:0] {
    STARTER_Y_OUT_STATE,
    CLEAN_Y_OUT_Y_STATE,
    OUTPUT_Y_OUT_Y_STATE
  } controller_y_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_p_in_fsm                     controller_p_in_fsm_int = STARTER_P_IN_STATE;
  controller_r_in_fsm                     controller_r_in_fsm_int = STARTER_R_IN_STATE;
  controller_q_in_fsm                     controller_q_in_fsm_int = STARTER_Q_IN_STATE;
  controller_h_in_fsm                     controller_h_in_fsm_int = STARTER_H_IN_STATE;

  controller_y_out_fsm                    controller_y_out_fsm_int = STARTER_Y_OUT_STATE;

  // Buffer
  tensor_buffer                           tensor_p_in_int;
  matrix_buffer                           matrix_r_in_int;
  matrix_buffer                           matrix_q_in_int;
  vector_buffer                           vector_h_in_int;

  vector_buffer                           vector_y_out_int;

  // Control Internal
  reg                  [CONTROL_SIZE-1:0] index_i_p_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_y_p_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_k_p_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_i_r_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_k_r_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_y_q_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_l_q_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_l_h_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_y_y_out_loop;

  reg                                     data_p_in_enable_int;
  reg                                     data_r_in_enable_int;
  reg                                     data_q_in_enable_int;
  reg                                     data_h_in_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // y(t;y) = P(i;y;k)·r(t;i;k) + Q(y;l)·h(t;l)

  // CONTROL
  always @(posedge CLK or negedge RST) begin : p_in_fsm
    if (RST == 1'b0) begin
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
            controller_p_in_fsm_int <= INPUT_P_IN_I_STATE;
          end else begin
            // Control Outputs
            P_OUT_I_ENABLE <= 1'b0;
            P_OUT_Y_ENABLE <= 1'b0;
            P_OUT_K_ENABLE <= 1'b0;
          end

        end
        INPUT_P_IN_I_STATE, INPUT_P_IN_Y_STATE, INPUT_P_IN_K_STATE: begin

          if ((P_IN_I_ENABLE == 1'b1 || controller_p_in_fsm_int == INPUT_P_IN_Y_STATE || controller_p_in_fsm_int == INPUT_P_IN_K_STATE) &&
              (P_IN_Y_ENABLE == 1'b1 || controller_p_in_fsm_int == INPUT_P_IN_K_STATE) &&
              (P_IN_K_ENABLE == 1'b1)) begin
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
          P_OUT_I_ENABLE <= 1'b0;
          P_OUT_Y_ENABLE <= 1'b0;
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

  always @(posedge CLK or negedge RST) begin : q_in_fsm
    if (RST == 1'b0) begin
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

  always @(posedge CLK or negedge RST) begin : y_out_fsm
    if (RST == 1'b0) begin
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
          Y_OUT_ENABLE <= 1'b0;
          if (START == 1'b1) begin
            READY <= 1'b0;
          end else if (READY == 1'b0 && data_p_in_enable_int == 1'b1 && data_r_in_enable_int == 1'b1 && data_q_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1) begin
            // Control Internal
            vector_y_out_int         <= function_model_output_vector(SIZE_Y_IN, SIZE_L_IN, SIZE_W_IN, SIZE_R_IN, tensor_p_in_int, matrix_r_in_int, matrix_q_in_int, vector_h_in_int);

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

endmodule
