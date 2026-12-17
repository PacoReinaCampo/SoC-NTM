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

module accelerator_output_vector #(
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

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;
  import accelerator_lstm_controller_verilog_pkg::*;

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
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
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
    STARTER_VECTOR_SUMMATION_STATE,
    INPUT_LENGTH_VECTOR_SUMMATION_STATE,
    INPUT_VECTOR_SUMMATION_STATE,
    CLEAN_LENGTH_VECTOR_SUMMATION_STATE,
    CLEAN_VECTOR_SUMMATION_STATE
  } controller_vector_summation_fsm;

  typedef enum logic [2:0] {
    STARTER_MATRIX_VECTOR_PRODUCT_STATE,
    INPUT_I_MATRIX_VECTOR_PRODUCT_STATE,
    INPUT_J_MATRIX_VECTOR_PRODUCT_STATE,
    CLEAN_I_MATRIX_VECTOR_PRODUCT_STATE,
    CLEAN_J_MATRIX_VECTOR_PRODUCT_STATE
  } controller_matrix_vector_product_fsm;

  typedef enum logic [1:0] {
    STARTER_VECTOR_FLOAT_ADDER_STATE,
    INPUT_VECTOR_FLOAT_ADDER_STATE,
    CLEAN_VECTOR_FLOAT_ADDER_STATE
  } controller_vector_float_adder_fsm;

  // Output
  typedef enum logic [1:0] {
    STARTER_Y_OUT_STATE,
    CLEAN_Y_OUT_Y_STATE,
    OUTPUT_Y_OUT_Y_STATE
  } controller_y_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  controller_p_in_fsm                                     controller_p_in_fsm_int = STARTER_P_IN_STATE;
  controller_r_in_fsm                                     controller_r_in_fsm_int = STARTER_R_IN_STATE;
  controller_q_in_fsm                                     controller_q_in_fsm_int = STARTER_Q_IN_STATE;
  controller_h_in_fsm                                     controller_h_in_fsm_int = STARTER_H_IN_STATE;

  // Ops
  controller_tensor_matrix_product_fsm                    controller_tensor_matrix_product_fsm_int = STARTER_TENSOR_MATRIX_PRODUCT_STATE;
  controller_vector_summation_fsm                         controller_vector_summation_fsm_int = STARTER_VECTOR_SUMMATION_STATE;
  controller_matrix_vector_product_fsm                    controller_matrix_vector_product_fsm_int = STARTER_MATRIX_VECTOR_PRODUCT_STATE;
  controller_vector_float_adder_fsm                       controller_vector_float_adder_fsm_int = STARTER_VECTOR_FLOAT_ADDER_STATE;

  // Output
  controller_y_out_fsm                                    controller_y_out_fsm_int = STARTER_Y_OUT_STATE;

  // Buffer
  // Input
  tensor_buffer                                           tensor_p_in_int;
  matrix_buffer                                           matrix_r_in_int;
  matrix_buffer                                           matrix_q_in_int;
  vector_buffer                                           vector_h_in_int;

  // Ops
  tensor_buffer                                           tensor_operation_int;
  matrix_buffer                                           matrix_operation_int;
  wire vector_buffer                                      vector_operation_int;

  // Output
  vector_buffer                                           vector_y_out_int;

  // Control Internal - Index
  // Input
  reg                                  [CONTROL_SIZE-1:0] index_i_p_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_y_p_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_k_p_in_loop;

  reg                                  [CONTROL_SIZE-1:0] index_i_r_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_k_r_in_loop;

  reg                                  [CONTROL_SIZE-1:0] index_y_q_in_loop;
  reg                                  [CONTROL_SIZE-1:0] index_l_q_in_loop;

  reg                                  [CONTROL_SIZE-1:0] index_l_h_in_loop;

  // Ops
  reg                                  [CONTROL_SIZE-1:0] index_i_matrix_vector_product_loop;
  reg                                  [CONTROL_SIZE-1:0] index_j_matrix_vector_product_loop;

  reg                                  [CONTROL_SIZE-1:0] index_i_tensor_matrix_product_loop;
  reg                                  [CONTROL_SIZE-1:0] index_j_tensor_matrix_product_loop;
  reg                                  [CONTROL_SIZE-1:0] index_k_tensor_matrix_product_loop;

  reg                                  [CONTROL_SIZE-1:0] index_length_vector_summation_loop;
  reg                                  [CONTROL_SIZE-1:0] index_vector_summation_loop;

  reg                                  [CONTROL_SIZE-1:0] index_vector_float_adder_loop;

  // Output
  reg                                  [CONTROL_SIZE-1:0] index_y_y_out_loop;

  // Control Internal - Enable
  // Input
  reg                                                     data_p_in_enable_int;
  reg                                                     data_r_in_enable_int;
  reg                                                     data_q_in_enable_int;
  reg                                                     data_h_in_enable_int;

  // Ops
  reg                                                     data_tensor_matrix_product_enable_int;
  reg                                                     data_vector_summation_enable_int;
  reg                                                     data_matrix_vector_product_enable_int;
  reg                                                     data_vector_float_adder_enable_int;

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

  // VECTOR FLOAT ADDER
  // CONTROL
  reg                                                     start_vector_float_adder;
  wire                                                    ready_vector_float_adder;

  reg                                                     operation_vector_float_adder;

  reg                                                     data_a_in_enable_vector_float_adder;
  reg                                                     data_b_in_enable_vector_float_adder;

  wire                                                    data_out_enable_vector_float_adder;

  // DATA
  reg                                  [CONTROL_SIZE-1:0] size_in_vector_float_adder;
  reg                                  [   DATA_SIZE-1:0] data_a_in_vector_float_adder;
  reg                                  [   DATA_SIZE-1:0] data_b_in_vector_float_adder;

  wire                                 [   DATA_SIZE-1:0] data_out_vector_float_adder;
  wire                                                    overflow_out_vector_float_divider;

  // VECTOR SUMMATION
  // CONTROL
  reg                                                     start_vector_summation;
  wire                                                    ready_vector_summation;

  reg                                                     data_in_length_enable_vector_summation;
  reg                                                     data_in_enable_vector_summation;

  wire                                                    data_enable_length_vector_summation;
  wire                                                    data_enable_vector_summation;

  wire                                                    data_out_enable_vector_summation;

  // DATA
  reg                                  [CONTROL_SIZE-1:0] size_in_vector_summation;
  reg                                  [CONTROL_SIZE-1:0] length_in_vector_summation;
  reg                                  [   DATA_SIZE-1:0] data_in_vector_summation;
  wire                                 [   DATA_SIZE-1:0] data_out_vector_summation;

  // Resolve independent process drivers as in std_logic.
  vector_buffer                                           vector_operation_int_vector_summation_driver;
  vector_buffer                                           vector_operation_int_matrix_vector_product_driver;
  vector_buffer                                           vector_operation_int_vector_float_adder_driver;
  assign vector_operation_int = vector_operation_int_vector_summation_driver;
  assign vector_operation_int = vector_operation_int_matrix_vector_product_driver;
  assign vector_operation_int = vector_operation_int_vector_float_adder_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // y(t;y) = P(i;y;k)·r(t;i;k) + Q(y;l)·h(t;l)

  // INPUT CONTROL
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

  // OPS CONTROL
  always @(posedge CLK or negedge RST) begin : tensor_matrix_product_fsm
    if (RST == 1'b0) begin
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

          if (data_p_in_enable_int == 1'b1 && data_r_in_enable_int == 1'b1) begin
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

  always @(posedge CLK or negedge RST) begin : vector_summation_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_in_length_enable_vector_summation <= 1'b0;
      data_in_enable_vector_summation        <= 1'b0;

      data_vector_summation_enable_int       <= 1'b0;

      index_length_vector_summation_loop     <= ZERO_CONTROL;
      index_vector_summation_loop            <= ZERO_CONTROL;

    end else begin
      case (controller_vector_summation_fsm_int)
        STARTER_VECTOR_SUMMATION_STATE: begin  // STEP 0
          // Control Internal
          data_in_length_enable_vector_summation <= 1'b0;
          data_in_enable_vector_summation        <= 1'b0;

          data_vector_summation_enable_int       <= 1'b0;

          if (data_p_in_enable_int == 1'b1 && data_r_in_enable_int == 1'b1) begin
            // Data Inputs
            length_in_vector_summation          <= SIZE_L_IN;
            size_in_vector_summation            <= SIZE_R_IN;

            // Control Internal
            index_length_vector_summation_loop  <= ZERO_CONTROL;
            index_vector_summation_loop         <= ZERO_CONTROL;

            // FSM Control
            controller_vector_summation_fsm_int <= INPUT_LENGTH_VECTOR_SUMMATION_STATE;
          end

        end
        INPUT_LENGTH_VECTOR_SUMMATION_STATE: begin  // STEP 5

          // Data Inputs
          data_in_vector_summation <= matrix_operation_int[matrix_index(index_length_vector_summation_loop, index_vector_summation_loop)];

          // Control Internal
          if (index_length_vector_summation_loop == ZERO_CONTROL && index_vector_summation_loop == ZERO_CONTROL) begin
            start_vector_summation <= 1'b1;
          end

          data_in_length_enable_vector_summation <= 1'b1;
          data_in_enable_vector_summation        <= 1'b1;

          // FSM Control
          controller_vector_summation_fsm_int    <= CLEAN_VECTOR_SUMMATION_STATE;

        end
        INPUT_VECTOR_SUMMATION_STATE: begin  // STEP 6

          // Data Inputs
          data_in_vector_summation        <= matrix_operation_int[matrix_index(index_length_vector_summation_loop, index_vector_summation_loop)];

          // Control Internal
          data_in_enable_vector_summation <= 1'b1;

          // FSM Control
          if (index_vector_summation_loop == SIZE_R_IN - ONE_CONTROL) begin
            controller_vector_summation_fsm_int <= CLEAN_LENGTH_VECTOR_SUMMATION_STATE;
          end else begin
            controller_vector_summation_fsm_int <= CLEAN_VECTOR_SUMMATION_STATE;
          end

        end
        CLEAN_LENGTH_VECTOR_SUMMATION_STATE: begin  // STEP 7

          if (data_enable_length_vector_summation == 1'b1 && data_enable_vector_summation == 1'b1) begin
            if ((index_length_vector_summation_loop == SIZE_L_IN - ONE_CONTROL) && (index_vector_summation_loop == SIZE_R_IN - ONE_CONTROL)) begin
              // Data Internal
              vector_operation_int_vector_summation_driver[index_length_vector_summation_loop] <= data_out_vector_summation;

              // Control Internal
              data_vector_summation_enable_int                                                 <= 1'b1;

              index_length_vector_summation_loop                                               <= ZERO_CONTROL;
              index_vector_summation_loop                                                      <= ZERO_CONTROL;

              // FSM Control
              controller_vector_summation_fsm_int                                              <= STARTER_VECTOR_SUMMATION_STATE;
            end else if ((index_length_vector_summation_loop < SIZE_L_IN - ONE_CONTROL) && (index_vector_summation_loop == SIZE_R_IN - ONE_CONTROL)) begin
              // Data Internal
              vector_operation_int_vector_summation_driver[index_length_vector_summation_loop] <= data_out_vector_summation;

              // Control Internal
              index_length_vector_summation_loop                                               <= index_length_vector_summation_loop + ONE_CONTROL;
              index_vector_summation_loop                                                      <= ZERO_CONTROL;

              // FSM Control
              controller_vector_summation_fsm_int                                              <= INPUT_LENGTH_VECTOR_SUMMATION_STATE;
            end
          end else begin
            // Control Internal
            start_vector_summation                 <= 1'b0;

            data_in_length_enable_vector_summation <= 1'b0;
            data_in_enable_vector_summation        <= 1'b0;
          end

        end
        CLEAN_VECTOR_SUMMATION_STATE: begin  // STEP 8

          if (data_enable_length_vector_summation == 1'b1) begin
            if (index_vector_summation_loop < SIZE_R_IN - ONE_CONTROL) begin
              // Control Internal
              index_vector_summation_loop         <= index_vector_summation_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_summation_fsm_int <= INPUT_VECTOR_SUMMATION_STATE;
            end
          end else begin
            // Control Internal
            start_vector_summation                 <= 1'b0;

            data_in_length_enable_vector_summation <= 1'b0;
            data_in_enable_vector_summation        <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_summation_fsm_int <= STARTER_VECTOR_SUMMATION_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : matrix_vector_product_fsm
    if (RST == 1'b0) begin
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

          if (data_p_in_enable_int == 1'b1 && data_r_in_enable_int == 1'b1) begin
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
              vector_operation_int_matrix_vector_product_driver[index_i_matrix_vector_product_loop] <= data_out_matrix_vector_product;

              // Control Internal
              data_matrix_vector_product_enable_int                                                 <= 1'b1;

              index_i_matrix_vector_product_loop                                                    <= ZERO_CONTROL;
              index_j_matrix_vector_product_loop                                                    <= ZERO_CONTROL;

              // FSM Control
              controller_matrix_vector_product_fsm_int                                              <= STARTER_MATRIX_VECTOR_PRODUCT_STATE;
            end else if ((index_i_matrix_vector_product_loop < SIZE_L_IN - ONE_CONTROL) && (index_j_matrix_vector_product_loop == SIZE_R_IN - ONE_CONTROL)) begin
              // Data Internal
              vector_operation_int_matrix_vector_product_driver[index_i_matrix_vector_product_loop] <= data_out_matrix_vector_product;

              // Control Internal
              index_i_matrix_vector_product_loop                                                    <= index_i_matrix_vector_product_loop + ONE_CONTROL;
              index_j_matrix_vector_product_loop                                                    <= ZERO_CONTROL;

              // FSM Control
              controller_matrix_vector_product_fsm_int                                              <= INPUT_I_MATRIX_VECTOR_PRODUCT_STATE;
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

  always @(posedge CLK or negedge RST) begin : vector_float_adder_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_float_adder <= 1'b0;
      data_b_in_enable_vector_float_adder <= 1'b0;

      data_vector_float_adder_enable_int  <= 1'b0;

      index_vector_float_adder_loop       <= ZERO_CONTROL;

    end else begin
      case (controller_vector_float_adder_fsm_int)
        STARTER_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_float_adder <= 1'b0;
          data_b_in_enable_vector_float_adder <= 1'b0;

          data_vector_float_adder_enable_int  <= 1'b0;

          if (data_p_in_enable_int == 1'b1 && data_q_in_enable_int == 1'b1) begin
            // Data Inputs
            operation_vector_float_adder          <= 1'b0;

            size_in_vector_float_adder            <= SIZE_L_IN;

            // Control Internal
            index_vector_float_adder_loop         <= ZERO_CONTROL;

            // FSM Control
            controller_vector_float_adder_fsm_int <= INPUT_VECTOR_FLOAT_ADDER_STATE;
          end

        end
        INPUT_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_float_adder <= vector_operation_int[index_vector_float_adder_loop];
          data_b_in_vector_float_adder <= vector_operation_int[index_vector_float_adder_loop];

          // Control Internal
          if (index_vector_float_adder_loop == ZERO_CONTROL) begin
            start_vector_float_adder <= 1'b1;
          end

          data_a_in_enable_vector_float_adder   <= 1'b1;
          data_b_in_enable_vector_float_adder   <= 1'b1;

          // FSM Control
          controller_vector_float_adder_fsm_int <= CLEAN_VECTOR_FLOAT_ADDER_STATE;

        end
        CLEAN_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 7

          if (data_out_enable_vector_float_adder == 1'b1 && data_out_enable_vector_float_adder == 1'b1) begin
            if (index_vector_float_adder_loop == SIZE_L_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_adder_driver[index_vector_float_adder_loop] <= data_out_vector_float_adder;

              // Control Internal
              data_vector_float_adder_enable_int                                            <= 1'b1;

              index_vector_float_adder_loop                                                 <= ZERO_CONTROL;

              // FSM Control
              controller_vector_float_adder_fsm_int                                         <= STARTER_VECTOR_FLOAT_ADDER_STATE;
            end else if (index_vector_float_adder_loop < SIZE_L_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_adder_driver[index_vector_float_adder_loop] <= data_out_vector_float_adder;

              // Control Internal
              index_vector_float_adder_loop                                                 <= index_vector_float_adder_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_float_adder_fsm_int                                         <= INPUT_VECTOR_FLOAT_ADDER_STATE;
            end
          end else begin
            // Control Internal
            start_vector_float_adder            <= 1'b0;

            data_a_in_enable_vector_float_adder <= 1'b0;
            data_b_in_enable_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_float_adder_fsm_int <= STARTER_VECTOR_FLOAT_ADDER_STATE;
        end
      endcase
    end
  end

  // OUTPUT CONTROL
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
          if (data_p_in_enable_int == 1'b1 && data_r_in_enable_int == 1'b1 && data_q_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1) begin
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

  // VECTOR FLOAT ADDER
  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_float_adder (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_float_adder),
    .READY(ready_vector_float_adder),

    .OPERATION(operation_vector_float_adder),

    .DATA_A_IN_ENABLE(data_a_in_enable_vector_float_adder),
    .DATA_B_IN_ENABLE(data_b_in_enable_vector_float_adder),

    .DATA_OUT_ENABLE(data_out_enable_vector_float_adder),

    // DATA
    .SIZE_IN  (size_in_vector_float_adder),
    .DATA_A_IN(data_a_in_vector_float_adder),
    .DATA_B_IN(data_b_in_vector_float_adder),

    .DATA_OUT    (data_out_vector_float_adder),
    .OVERFLOW_OUT(overflow_out_vector_float_divider)
  );

  // VECTOR SUMMATION
  accelerator_vector_summation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_summation (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_summation),
    .READY(ready_vector_summation),

    .DATA_IN_LENGTH_ENABLE(data_in_length_enable_vector_summation),
    .DATA_IN_ENABLE       (data_in_enable_vector_summation),

    .DATA_LENGTH_ENABLE(data_enable_length_vector_summation),
    .DATA_ENABLE       (data_enable_vector_summation),

    .DATA_OUT_ENABLE(data_out_enable_vector_summation),

    // DATA
    .SIZE_IN  (size_in_vector_summation),
    .LENGTH_IN(length_in_vector_summation),
    .DATA_IN  (data_in_vector_summation),
    .DATA_OUT (data_out_vector_summation)
  );

endmodule
