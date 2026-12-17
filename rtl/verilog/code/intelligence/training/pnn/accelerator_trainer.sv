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

module accelerator_trainer #(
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

  output reg W_OUT_L_ENABLE,
  output reg W_OUT_X_ENABLE,

  output reg B_OUT_L_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_T_IN,
  input [CONTROL_SIZE-1:0] SIZE_X_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,

  input [DATA_SIZE-1:0] X_IN,

  output reg [DATA_SIZE-1:0] W_OUT,
  output reg [DATA_SIZE-1:0] B_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;
  import accelerator_pnn_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  typedef enum logic [2:0] {
    STARTER_X_IN_STATE,
    INPUT_X_IN_T_STATE,
    INPUT_X_IN_X_STATE,
    CLEAN_X_IN_T_STATE,
    CLEAN_X_IN_X_STATE
  } controller_x_in_fsm;

  // Ops
  typedef enum logic [2:0] {
    STARTER_DIFFERENTIATION_STATE,
    INPUT_I_DIFFERENTIATION_STATE,
    INPUT_J_DIFFERENTIATION_STATE,
    INPUT_K_DIFFERENTIATION_STATE,
    CLEAN_I_DIFFERENTIATION_STATE,
    CLEAN_J_DIFFERENTIATION_STATE,
    CLEAN_K_DIFFERENTIATION_STATE
  } controller_differentiation_fsm;

  // Output
  typedef enum logic [2:0] {
    STARTER_W_OUT_STATE,
    CLEAN_W_OUT_L_STATE,
    CLEAN_W_OUT_X_STATE,
    OUTPUT_W_OUT_L_STATE,
    OUTPUT_W_OUT_X_STATE
  } controller_w_out_fsm;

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
  // Input
  controller_x_in_fsm                               controller_x_in_fsm_int = STARTER_X_IN_STATE;

  // Ops
  controller_differentiation_fsm                    controller_differentiation_fsm_int = STARTER_DIFFERENTIATION_STATE;

  // Output
  controller_w_out_fsm                              controller_w_out_fsm_int = STARTER_W_OUT_STATE;
  controller_b_out_fsm                              controller_b_out_fsm_int = STARTER_B_OUT_STATE;

  // Buffer
  // Input
  matrix_buffer                                     matrix_x_in_int;

  // Ops
  tensor_buffer                                     tensor_operation_int;

  // Output
  matrix_buffer                                     matrix_w_out_int;
  vector_buffer                                     vector_b_out_int;

  // Control Internal - Index
  // Input
  reg                            [CONTROL_SIZE-1:0] index_t_x_in_loop;
  reg                            [CONTROL_SIZE-1:0] index_x_x_in_loop;

  // Ops
  reg                            [CONTROL_SIZE-1:0] index_i_differentiation_loop;
  reg                            [CONTROL_SIZE-1:0] index_j_differentiation_loop;
  reg                            [CONTROL_SIZE-1:0] index_k_differentiation_loop;

  // Output
  reg                            [CONTROL_SIZE-1:0] index_l_w_out_loop;
  reg                            [CONTROL_SIZE-1:0] index_x_w_out_loop;

  reg                            [CONTROL_SIZE-1:0] index_l_b_out_loop;

  // Control Internal - Enable
  // Input
  reg                                               data_x_in_enable_int;

  // Ops
  reg                                               data_differentiation_enable_int;

  // DIFFERENTIATION
  // CONTROL
  reg                                               start_differentiation;
  reg                                               ready_differentiation;

  reg                                               data_in_i_enable_differentiation;
  reg                                               data_in_j_enable_differentiation;
  reg                                               data_in_k_enable_differentiation;

  reg                                               data_i_enable_differentiation;
  reg                                               data_j_enable_differentiation;
  reg                                               data_k_enable_differentiation;

  reg                                               data_out_i_enable_differentiation;
  reg                                               data_out_j_enable_differentiation;

  // DATA
  reg                            [CONTROL_SIZE-1:0] size_i_in_differentiation;
  reg                            [CONTROL_SIZE-1:0] size_j_in_differentiation;
  reg                            [CONTROL_SIZE-1:0] size_k_in_differentiation;
  reg                            [   DATA_SIZE-1:0] data_in_differentiation;
  reg                            [   DATA_SIZE-1:0] data_out_differentiation;

  // SCALAR FLOAT ADDER
  // CONTROL
  reg                                               start_scalar_float_adder;
  wire                                              ready_scalar_float_adder;

  reg                                               operation_scalar_float_adder;

  // DATA
  reg                            [   DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  reg                            [   DATA_SIZE-1:0] data_b_in_scalar_float_adder;

  wire                           [   DATA_SIZE-1:0] data_out_scalar_float_adder;
  wire                                              overflow_out_scalar_float_adder;

  // VECTOR SUMMATION
  // CONTROL
  reg                                               start_vector_summation;
  wire                                              ready_vector_summation;

  reg                                               data_in_length_enable_vector_summation;
  reg                                               data_in_enable_vector_summation;

  wire                                              data_enable_length_vector_summation;
  wire                                              data_enable_vector_summation;

  wire                                              data_out_enable_vector_summation;

  // DATA
  reg                            [CONTROL_SIZE-1:0] size_in_vector_summation;
  reg                            [CONTROL_SIZE-1:0] length_in_vector_summation;
  reg                            [   DATA_SIZE-1:0] data_in_vector_summation;
  wire                           [   DATA_SIZE-1:0] data_out_vector_summation;

  // SCALAR FLOAT MULTIPLIER
  // CONTROL
  reg                                               start_scalar_float_multiplier;
  wire                                              ready_scalar_float_multiplier;

  // DATA
  reg                            [   DATA_SIZE-1:0] data_a_in_scalar_float_multiplier;
  reg                            [   DATA_SIZE-1:0] data_b_in_scalar_float_multiplier;

  wire                           [   DATA_SIZE-1:0] data_out_scalar_float_multiplier;
  wire                                              overflow_out_scalar_float_multiplier;

  // VECTOR DIFFERENTIATION
  // CONTROL
  reg                                               start_vector_differentiation;
  wire                                              ready_vector_differentiation;

  reg                                               data_in_enable_vector_differentiation;

  wire                                              data_out_enable_vector_differentiation;

  // DATA
  reg                            [CONTROL_SIZE-1:0] size_in_vector_differentiation;
  reg                            [   DATA_SIZE-1:0] length_in_vector_differentiation;
  reg                            [   DATA_SIZE-1:0] data_in_vector_differentiation;
  wire                           [   DATA_SIZE-1:0] data_out_vector_differentiation;

  // Resolve independent process drivers as in std_logic.
  reg                                               ready_w_out_driver;
  reg                                               ready_b_out_driver;
  assign READY = ready_w_out_driver;
  assign READY = ready_b_out_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // INPUT CONTROL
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

  // OPS CONTROL
  always @(posedge CLK or negedge RST) begin : differentiation_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_in_i_enable_differentiation <= 1'b0;
      data_in_j_enable_differentiation <= 1'b0;
      data_in_k_enable_differentiation <= 1'b0;

      data_differentiation_enable_int  <= 1'b0;

      index_i_differentiation_loop     <= ZERO_CONTROL;
      index_j_differentiation_loop     <= ZERO_CONTROL;
      index_k_differentiation_loop     <= ZERO_CONTROL;

    end else begin
      case (controller_differentiation_fsm_int)
        STARTER_DIFFERENTIATION_STATE: begin  // STEP 0
          // Control Internal
          data_in_i_enable_differentiation <= 1'b0;
          data_in_j_enable_differentiation <= 1'b0;
          data_in_k_enable_differentiation <= 1'b0;

          data_differentiation_enable_int  <= 1'b0;

          if (START == 1'b1) begin
            // Data Inputs
            size_i_in_differentiation          <= SIZE_T_IN;
            size_j_in_differentiation          <= SIZE_L_IN;
            size_k_in_differentiation          <= SIZE_X_IN;

            // Control Internal
            index_i_differentiation_loop       <= ZERO_CONTROL;
            index_j_differentiation_loop       <= ZERO_CONTROL;
            index_k_differentiation_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_differentiation_fsm_int <= INPUT_I_DIFFERENTIATION_STATE;
          end

        end
        INPUT_I_DIFFERENTIATION_STATE: begin  // STEP 5

          // Data Inputs
          data_in_differentiation <= tensor_operation_int[tensor_index(index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop)];

          // Control Internal
          if (index_i_differentiation_loop == ZERO_CONTROL && index_j_differentiation_loop == ZERO_CONTROL && index_k_differentiation_loop == ZERO_CONTROL) begin
            start_differentiation <= 1'b1;
          end

          data_in_i_enable_differentiation   <= 1'b1;
          data_in_j_enable_differentiation   <= 1'b1;
          data_in_k_enable_differentiation   <= 1'b1;

          // FSM Control
          controller_differentiation_fsm_int <= CLEAN_K_DIFFERENTIATION_STATE;

        end
        INPUT_J_DIFFERENTIATION_STATE: begin  // STEP 5

          // Data Inputs
          data_in_differentiation          <= tensor_operation_int[tensor_index(index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop)];

          data_in_j_enable_differentiation <= 1'b1;
          data_in_k_enable_differentiation <= 1'b1;

          // FSM Control
          if (index_k_differentiation_loop == SIZE_X_IN - ONE_CONTROL) begin
            controller_differentiation_fsm_int <= CLEAN_J_DIFFERENTIATION_STATE;
          end else begin
            controller_differentiation_fsm_int <= CLEAN_K_DIFFERENTIATION_STATE;
          end

        end
        INPUT_K_DIFFERENTIATION_STATE: begin  // STEP 6

          // Data Inputs
          data_in_differentiation          <= tensor_operation_int[tensor_index(index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop)];

          // Control Internal
          data_in_k_enable_differentiation <= 1'b1;

          // FSM Control
          if ((index_j_differentiation_loop == SIZE_X_IN - ONE_CONTROL) && (index_k_differentiation_loop == SIZE_X_IN - ONE_CONTROL)) begin
            controller_differentiation_fsm_int <= CLEAN_I_DIFFERENTIATION_STATE;
          end else if (index_k_differentiation_loop == SIZE_X_IN - ONE_CONTROL) begin
            controller_differentiation_fsm_int <= CLEAN_J_DIFFERENTIATION_STATE;
          end else begin
            controller_differentiation_fsm_int <= CLEAN_K_DIFFERENTIATION_STATE;
          end

        end
        CLEAN_I_DIFFERENTIATION_STATE: begin  // STEP 7

          if (data_i_enable_differentiation == 1'b1 && data_j_enable_differentiation == 1'b1 && data_k_enable_differentiation == 1'b1) begin
            if ((index_j_differentiation_loop == SIZE_L_IN - ONE_CONTROL) && (index_k_differentiation_loop == SIZE_X_IN - ONE_CONTROL)) begin
              // Data Internal
              tensor_operation_int[tensor_index(index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop)] <= data_out_differentiation;

              // Control Internal
              data_differentiation_enable_int                                                                                              <= 1'b1;

              index_i_differentiation_loop                                                                                                 <= ZERO_CONTROL;
              index_j_differentiation_loop                                                                                                 <= ZERO_CONTROL;
              index_k_differentiation_loop                                                                                                 <= ZERO_CONTROL;

              // FSM Control
              controller_differentiation_fsm_int                                                                                           <= STARTER_DIFFERENTIATION_STATE;
            end else if ((index_j_differentiation_loop < SIZE_L_IN - ONE_CONTROL) && (index_k_differentiation_loop == SIZE_X_IN - ONE_CONTROL)) begin
              // Data Internal
              tensor_operation_int[tensor_index(index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop)] <= data_out_differentiation;

              // Control Internal
              index_i_differentiation_loop                                                                                                 <= index_i_differentiation_loop + ONE_CONTROL;
              index_j_differentiation_loop                                                                                                 <= ZERO_CONTROL;
              index_k_differentiation_loop                                                                                                 <= ZERO_CONTROL;

              // FSM Control
              controller_differentiation_fsm_int                                                                                           <= INPUT_J_DIFFERENTIATION_STATE;
            end
          end else begin
            // Control Internal
            start_differentiation            <= 1'b0;

            data_in_i_enable_differentiation <= 1'b0;
            data_in_j_enable_differentiation <= 1'b0;
            data_in_k_enable_differentiation <= 1'b0;
          end

        end
        CLEAN_J_DIFFERENTIATION_STATE: begin  // STEP 7

          if (data_j_enable_differentiation == 1'b1 && data_k_enable_differentiation == 1'b1) begin
            if ((index_j_differentiation_loop < SIZE_L_IN - ONE_CONTROL) && (index_k_differentiation_loop == SIZE_X_IN - ONE_CONTROL)) begin
              // Data Internal
              tensor_operation_int[tensor_index(index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop)] <= data_out_differentiation;

              // Control Internal
              index_j_differentiation_loop                                                                                                 <= index_j_differentiation_loop + ONE_CONTROL;
              index_k_differentiation_loop                                                                                                 <= ZERO_CONTROL;

              // FSM Control
              controller_differentiation_fsm_int                                                                                           <= INPUT_J_DIFFERENTIATION_STATE;
            end
          end else begin
            // Control Internal
            start_differentiation            <= 1'b0;

            data_in_i_enable_differentiation <= 1'b0;
            data_in_j_enable_differentiation <= 1'b0;
            data_in_k_enable_differentiation <= 1'b0;
          end

        end
        CLEAN_K_DIFFERENTIATION_STATE: begin  // STEP 8

          if (data_k_enable_differentiation == 1'b1) begin
            if (index_k_differentiation_loop < SIZE_X_IN - ONE_CONTROL) begin
              // Data Internal
              tensor_operation_int[tensor_index(index_i_differentiation_loop, index_j_differentiation_loop, index_k_differentiation_loop)] <= data_out_differentiation;

              // Control Internal
              index_k_differentiation_loop                                                                                                 <= index_k_differentiation_loop + ONE_CONTROL;

              // FSM Control
              controller_differentiation_fsm_int                                                                                           <= INPUT_J_DIFFERENTIATION_STATE;
            end
          end else begin
            // Control Internal
            start_differentiation            <= 1'b0;

            data_in_i_enable_differentiation <= 1'b0;
            data_in_j_enable_differentiation <= 1'b0;
            data_in_k_enable_differentiation <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_differentiation_fsm_int <= STARTER_DIFFERENTIATION_STATE;
        end
      endcase
    end
  end

  // OUTPUT CONTROL
  // dW(l;x) = summation(d*(t;l) · x(t;x))[t in 0 to T]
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
          if (data_x_in_enable_int == 1'b1) begin
            // Data Internal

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

  // db(l) = summation(d*(t;l))[t in 0 to T]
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
          if (data_x_in_enable_int == 1'b1) begin
            // Control Internal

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

  // SCALAR ADDER
  accelerator_scalar_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_adder (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_scalar_float_adder),
    .READY(ready_scalar_float_adder),

    .OPERATION(operation_scalar_float_adder),

    // DATA
    .DATA_A_IN(data_a_in_scalar_float_adder),
    .DATA_B_IN(data_b_in_scalar_float_adder),

    .DATA_OUT    (data_out_scalar_float_adder),
    .OVERFLOW_OUT(overflow_out_scalar_float_adder)
  );

  // SCALAR MULTIPLIER
  accelerator_scalar_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_multiplier (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_scalar_float_multiplier),
    .READY(ready_scalar_float_multiplier),

    // DATA
    .DATA_A_IN(data_a_in_scalar_float_multiplier),
    .DATA_B_IN(data_b_in_scalar_float_multiplier),

    .DATA_OUT    (data_out_scalar_float_multiplier),
    .OVERFLOW_OUT(overflow_out_scalar_float_multiplier)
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

  // VECTOR DIFFERENTIATION
  accelerator_vector_differentiation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_differentiation (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_differentiation),
    .READY(ready_vector_differentiation),

    .DATA_IN_ENABLE(data_in_enable_vector_differentiation),

    .DATA_OUT_ENABLE(data_out_enable_vector_differentiation),

    // DATA
    .SIZE_IN  (size_in_vector_differentiation),
    .LENGTH_IN(length_in_vector_differentiation),
    .DATA_IN  (data_in_vector_differentiation),
    .DATA_OUT (data_out_vector_differentiation)
  );

endmodule
