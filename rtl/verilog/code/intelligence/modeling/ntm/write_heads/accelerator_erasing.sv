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

module accelerator_erasing #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input M_IN_J_ENABLE,
  input M_IN_K_ENABLE,

  input W_IN_I_ENABLE,
  input W_IN_J_ENABLE,

  input E_IN_ENABLE,

  output reg  W_OUT_I_ENABLE,
  output wire W_OUT_J_ENABLE,

  output reg E_OUT_ENABLE,

  output wire M_OUT_J_ENABLE,
  output wire M_OUT_K_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_N_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,

  input [DATA_SIZE-1:0] M_IN,
  input [DATA_SIZE-1:0] E_IN,
  input [DATA_SIZE-1:0] W_IN,

  output reg [DATA_SIZE-1:0] M_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // M_IN [N,W]
  // W_IN [N]
  // E_IN [W]

  // Outputs:
  // M_OUT [N,W]

  // States:
  // INPUT_N_STATE, CLEAN_IN_N_STATE
  // INPUT_W_STATE, CLEAN_IN_W_STATE

  // OUTPUT_N_STATE, CLEAN_OUT_N_STATE
  // OUTPUT_W_STATE, CLEAN_OUT_W_STATE

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  typedef enum logic [2:0] {
    STARTER_W_IN_STATE,
    INPUT_W_IN_I_STATE,
    INPUT_W_IN_J_STATE,
    CLEAN_W_IN_I_STATE,
    CLEAN_W_IN_J_STATE
  } controller_w_in_fsm;

  typedef enum logic [2:0] {
    STARTER_M_IN_STATE,
    INPUT_M_IN_J_STATE,
    INPUT_M_IN_K_STATE,
    CLEAN_M_IN_J_STATE,
    CLEAN_M_IN_K_STATE
  } controller_m_in_fsm;

  typedef enum logic [1:0] {
    STARTER_E_IN_STATE,
    INPUT_E_IN_K_STATE,
    CLEAN_E_IN_K_STATE
  } controller_e_in_fsm;

  // Ops
  typedef enum logic [2:0] {
    STARTER_MATRIX_MULTIPLIER_STATE,
    INPUT_J_MATRIX_MULTIPLIER_STATE,
    INPUT_K_MATRIX_MULTIPLIER_STATE,
    CLEAN_J_MATRIX_MULTIPLIER_STATE,
    CLEAN_K_MATRIX_MULTIPLIER_STATE
  } controller_matrix_float_multiplier_fsm;

  typedef enum logic [2:0] {
    STARTER_VECTOR_SUMMATION_STATE,
    INPUT_VECTOR_LENGTH_SUMMATION_STATE,
    INPUT_VECTOR_SIZE_SUMMATION_STATE,
    CLEAN_VECTOR_LENGTH_SUMMATION_STATE,
    CLEAN_VECTOR_SIZE_SUMMATION_STATE
  } controller_vector_summation_fsm;

  // Output
  typedef enum logic [2:0] {
    STARTER_M_OUT_STATE,
    CLEAN_M_OUT_J_STATE,
    CLEAN_M_OUT_K_STATE,
    OUTPUT_M_OUT_J_STATE,
    OUTPUT_M_OUT_K_STATE
  } controller_m_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  controller_w_in_fsm                                       controller_w_in_fsm_int = STARTER_W_IN_STATE;
  controller_m_in_fsm                                       controller_m_in_fsm_int = STARTER_M_IN_STATE;
  controller_e_in_fsm                                       controller_e_in_fsm_int = STARTER_E_IN_STATE;

  // Ops
  controller_matrix_float_multiplier_fsm                    controller_matrix_float_multiplier_fsm_int = STARTER_MATRIX_MULTIPLIER_STATE;
  controller_vector_summation_fsm                           controller_vector_summation_fsm_int = STARTER_VECTOR_SUMMATION_STATE;

  // Output
  controller_m_out_fsm                                      controller_m_out_fsm_int = STARTER_M_OUT_STATE;

  // Buffer
  // Input
  matrix_buffer                                             matrix_w_in_int;
  matrix_buffer                                             matrix_m_in_int;
  vector_buffer                                             vector_e_in_int;

  // Ops
  matrix_buffer                                             matrix_first_operation_int;
  matrix_buffer                                             matrix_second_operation_int;

  // Control Internal - Index
  // Input
  reg                                    [CONTROL_SIZE-1:0] index_i_w_in_loop;
  reg                                    [CONTROL_SIZE-1:0] index_j_w_in_loop;

  reg                                    [CONTROL_SIZE-1:0] index_j_m_in_loop;
  reg                                    [CONTROL_SIZE-1:0] index_k_m_in_loop;

  reg                                    [CONTROL_SIZE-1:0] index_k_e_in_loop;

  // Ops
  reg                                    [CONTROL_SIZE-1:0] index_i_vector_summation_loop;
  reg                                    [CONTROL_SIZE-1:0] index_j_vector_summation_loop;

  // Output
  reg                                    [CONTROL_SIZE-1:0] index_j_m_out_loop;
  reg                                    [CONTROL_SIZE-1:0] index_k_m_out_loop;

  // Control Internal - Enable
  // Input
  reg                                                       data_w_in_enable_int;
  reg                                                       data_m_in_enable_int;
  reg                                                       data_e_in_enable_int;

  // Ops
  reg                                                       data_matrix_float_multiplier_enable_int;
  reg                                                       data_vector_summation_enable_int;

  // TRANSPOSE VECTOR PRODUCT
  // CONTROL
  reg                                                       start_transpose_vector_product;
  wire                                                      ready_transpose_vector_product;

  reg                                                       data_a_in_enable_transpose_vector_product;
  reg                                                       data_b_in_enable_transpose_vector_product;

  wire                                                      data_enable_transpose_vector_product;

  wire                                                      data_out_i_enable_transpose_vector_product;
  wire                                                      data_out_j_enable_transpose_vector_product;

  // DATA
  reg                                    [CONTROL_SIZE-1:0] size_a_in_transpose_vector_product;
  reg                                    [CONTROL_SIZE-1:0] size_b_in_transpose_vector_product;

  reg                                    [   DATA_SIZE-1:0] data_a_in_transpose_vector_product;
  reg                                    [   DATA_SIZE-1:0] data_b_in_transpose_vector_product;
  wire                                   [   DATA_SIZE-1:0] data_out_transpose_vector_product;

  // MATRIX FLOAT ADDER
  // CONTROL
  reg                                                       start_matrix_float_adder;
  wire                                                      ready_matrix_float_adder;

  reg                                                       operation_matrix_float_adder;

  reg                                                       data_a_in_i_enable_matrix_float_adder;
  reg                                                       data_a_in_j_enable_matrix_float_adder;
  reg                                                       data_b_in_i_enable_matrix_float_adder;
  reg                                                       data_b_in_j_enable_matrix_float_adder;

  wire                                                      data_out_i_enable_matrix_float_adder;
  wire                                                      data_out_j_enable_matrix_float_adder;

  // DATA
  reg                                    [CONTROL_SIZE-1:0] size_i_in_matrix_float_adder;
  reg                                    [CONTROL_SIZE-1:0] size_j_in_matrix_float_adder;
  reg                                    [   DATA_SIZE-1:0] data_a_in_matrix_float_adder;
  reg                                    [   DATA_SIZE-1:0] data_b_in_matrix_float_adder;

  wire                                   [   DATA_SIZE-1:0] data_out_matrix_float_adder;
  wire                                                      overflow_out_matrix_float_adder;

  // VECTOR SUMMATION
  // CONTROL
  reg                                                       start_vector_summation;
  wire                                                      ready_vector_summation;

  reg                                                       data_in_enable_length_vector_summation;
  reg                                                       data_in_enable_vector_summation;

  wire                                                      data_enable_length_vector_summation;
  wire                                                      data_enable_vector_summation;

  wire                                                      data_out_enable_vector_summation;

  // DATA
  reg                                    [CONTROL_SIZE-1:0] size_in_vector_summation;
  reg                                    [CONTROL_SIZE-1:0] length_in_vector_summation;
  reg                                    [   DATA_SIZE-1:0] data_in_vector_summation;
  wire                                   [   DATA_SIZE-1:0] data_out_vector_summation;

  // Resolve independent process drivers as in std_logic.
  reg                                                       m_out_j_enable_m_in_driver;
  reg                                                       m_out_j_enable_m_out_driver;
  assign M_OUT_J_ENABLE = m_out_j_enable_m_in_driver;
  assign M_OUT_J_ENABLE = m_out_j_enable_m_out_driver;
  reg m_out_k_enable_m_in_driver;
  reg m_out_k_enable_m_out_driver;
  assign M_OUT_K_ENABLE = m_out_k_enable_m_in_driver;
  assign M_OUT_K_ENABLE = m_out_k_enable_m_out_driver;
  reg w_out_j_enable_w_in_driver;
  reg w_out_j_enable_m_in_driver;
  assign W_OUT_J_ENABLE = w_out_j_enable_w_in_driver;
  assign W_OUT_J_ENABLE = w_out_j_enable_m_in_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // M(t;j;k) = M(t;j;k)·(1 - w(t;i;j)·e(t;k))

  // INPUT CONTROL
  always @(posedge CLK or negedge RST) begin : w_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      W_OUT_I_ENABLE             <= 1'b0;
      w_out_j_enable_w_in_driver <= 1'b0;

      // Control Internal
      index_i_w_in_loop          <= ZERO_CONTROL;
      index_j_w_in_loop          <= ZERO_CONTROL;

      data_w_in_enable_int       <= 1'b0;

    end else begin
      case (controller_w_in_fsm_int)
        STARTER_W_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            W_OUT_I_ENABLE             <= 1'b1;
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_i_w_in_loop          <= ZERO_CONTROL;
            index_j_w_in_loop          <= ZERO_CONTROL;

            data_w_in_enable_int       <= 1'b0;

            // FSM Control
            controller_w_in_fsm_int    <= INPUT_W_IN_I_STATE;
          end else begin
            // Control Outputs
            W_OUT_I_ENABLE             <= 1'b0;
            w_out_j_enable_w_in_driver <= 1'b0;
          end

        end
        INPUT_W_IN_I_STATE: begin  // STEP 1

          if ((W_IN_I_ENABLE == 1'b1) && (W_IN_J_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_i_w_in_loop, index_j_w_in_loop)] <= W_IN;

            // FSM Control
            controller_w_in_fsm_int                                             <= CLEAN_W_IN_J_STATE;
          end

          // Control Outputs
          W_OUT_I_ENABLE             <= 1'b0;
          w_out_j_enable_w_in_driver <= 1'b0;

        end
        INPUT_W_IN_J_STATE: begin  // STEP 2

          if (W_IN_J_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_i_w_in_loop, index_j_w_in_loop)] <= W_IN;

            // FSM Control
            if (index_j_w_in_loop == SIZE_N_IN - ONE_CONTROL) begin
              controller_w_in_fsm_int <= CLEAN_W_IN_I_STATE;
            end else begin
              controller_w_in_fsm_int <= CLEAN_W_IN_J_STATE;
            end
          end

          // Control Outputs
          w_out_j_enable_w_in_driver <= 1'b0;

        end
        CLEAN_W_IN_I_STATE: begin  // STEP 3

          if ((index_i_w_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_j_w_in_loop == SIZE_N_IN - ONE_CONTROL)) begin
            // Control Outputs
            W_OUT_I_ENABLE             <= 1'b1;
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_i_w_in_loop          <= ZERO_CONTROL;
            index_j_w_in_loop          <= ZERO_CONTROL;

            data_w_in_enable_int       <= 1'b1;

            // FSM Control
            controller_w_in_fsm_int    <= STARTER_W_IN_STATE;
          end else if ((index_i_w_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_j_w_in_loop == SIZE_N_IN - ONE_CONTROL)) begin
            // Control Outputs
            W_OUT_I_ENABLE             <= 1'b1;
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_i_w_in_loop          <= index_i_w_in_loop + ONE_CONTROL;
            index_j_w_in_loop          <= ZERO_CONTROL;

            // FSM Control
            controller_w_in_fsm_int    <= INPUT_W_IN_I_STATE;
          end

        end
        CLEAN_W_IN_J_STATE: begin  // STEP 4

          if (index_j_w_in_loop < SIZE_N_IN - ONE_CONTROL) begin
            // Control Outputs
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_j_w_in_loop          <= index_j_w_in_loop + ONE_CONTROL;

            // FSM Control
            controller_w_in_fsm_int    <= INPUT_W_IN_J_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_w_in_fsm_int <= STARTER_W_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : m_in_fsm
    if (RST == 1'b0) begin
      m_out_j_enable_m_in_driver <= 1'b0;
      m_out_k_enable_m_in_driver <= 1'b0;

      // Control Internal
      index_j_m_in_loop          <= ZERO_CONTROL;
      index_k_m_in_loop          <= ZERO_CONTROL;

      data_m_in_enable_int       <= 1'b0;

    end else begin
      case (controller_m_in_fsm_int)
        STARTER_M_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            m_out_j_enable_m_in_driver <= 1'b1;
            m_out_k_enable_m_in_driver <= 1'b1;

            // Control Internal
            index_j_m_in_loop          <= ZERO_CONTROL;
            index_k_m_in_loop          <= ZERO_CONTROL;

            data_m_in_enable_int       <= 1'b0;

            // FSM Control
            controller_m_in_fsm_int    <= INPUT_M_IN_J_STATE;
          end else begin
            // Control Outputs
            m_out_j_enable_m_in_driver <= 1'b0;
            m_out_k_enable_m_in_driver <= 1'b0;
          end

        end
        INPUT_M_IN_J_STATE: begin  // STEP 1

          if ((M_IN_J_ENABLE == 1'b1) && (M_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_m_in_int[matrix_index(index_j_m_in_loop, index_k_m_in_loop)] <= M_IN;

            // FSM Control
            controller_m_in_fsm_int                                             <= CLEAN_M_IN_K_STATE;
          end

          // Control Outputs
          m_out_j_enable_m_in_driver <= 1'b0;
          m_out_k_enable_m_in_driver <= 1'b0;

        end
        INPUT_M_IN_K_STATE: begin  // STEP 2

          if (M_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_m_in_int[matrix_index(index_j_m_in_loop, index_k_m_in_loop)] <= M_IN;

            // FSM Control
            if (index_k_m_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_m_in_fsm_int <= CLEAN_M_IN_J_STATE;
            end else begin
              controller_m_in_fsm_int <= CLEAN_M_IN_K_STATE;
            end
          end

          // Control Outputs
          m_out_k_enable_m_in_driver <= 1'b0;
          w_out_j_enable_m_in_driver <= 1'b0;

        end
        CLEAN_M_IN_J_STATE: begin  // STEP 3

          if ((index_j_m_in_loop == SIZE_N_IN - ONE_CONTROL) && (index_k_m_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            m_out_j_enable_m_in_driver <= 1'b1;
            m_out_k_enable_m_in_driver <= 1'b1;

            // Control Internal
            index_j_m_in_loop          <= ZERO_CONTROL;
            index_k_m_in_loop          <= ZERO_CONTROL;

            data_m_in_enable_int       <= 1'b1;

            // FSM Control
            controller_m_in_fsm_int    <= STARTER_M_IN_STATE;
          end else if ((index_j_m_in_loop < SIZE_N_IN - ONE_CONTROL) && (index_k_m_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            m_out_j_enable_m_in_driver <= 1'b1;
            m_out_k_enable_m_in_driver <= 1'b1;

            // Control Internal
            index_j_m_in_loop          <= index_j_m_in_loop + ONE_CONTROL;
            index_k_m_in_loop          <= ZERO_CONTROL;

            // FSM Control
            controller_m_in_fsm_int    <= INPUT_M_IN_J_STATE;
          end

        end
        CLEAN_M_IN_K_STATE: begin  // STEP 4

          if (index_k_m_in_loop < SIZE_W_IN - ONE_CONTROL) begin
            // Control Outputs
            m_out_k_enable_m_in_driver <= 1'b1;

            // Control Internal
            index_k_m_in_loop          <= index_k_m_in_loop + ONE_CONTROL;

            // FSM Control
            controller_m_in_fsm_int    <= INPUT_M_IN_K_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_m_in_fsm_int <= STARTER_M_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : e_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      E_OUT_ENABLE         <= 1'b0;

      // Control Internal
      index_k_e_in_loop    <= ZERO_CONTROL;

      data_e_in_enable_int <= 1'b0;

    end else begin
      case (controller_e_in_fsm_int)
        STARTER_E_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            E_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_k_e_in_loop       <= ZERO_CONTROL;

            data_e_in_enable_int    <= 1'b0;

            // FSM Control
            controller_e_in_fsm_int <= INPUT_E_IN_K_STATE;
          end else begin
            // Control Outputs
            E_OUT_ENABLE <= 1'b0;
          end

        end
        INPUT_E_IN_K_STATE: begin  // STEP 1

          if (E_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_e_in_int[index_k_e_in_loop] <= E_IN;

            // FSM Control
            controller_e_in_fsm_int            <= CLEAN_E_IN_K_STATE;
          end

          // Control Outputs
          E_OUT_ENABLE <= 1'b0;

        end
        CLEAN_E_IN_K_STATE: begin  // STEP 2

          if (index_k_e_in_loop == SIZE_W_IN - ONE_CONTROL) begin
            // Control Outputs
            E_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_k_e_in_loop       <= ZERO_CONTROL;

            data_e_in_enable_int    <= 1'b1;

            // FSM Control
            controller_e_in_fsm_int <= STARTER_E_IN_STATE;
          end else if (index_k_e_in_loop < SIZE_W_IN - ONE_CONTROL) begin
            // Control Outputs
            E_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_k_e_in_loop       <= index_k_e_in_loop + ONE_CONTROL;

            // FSM Control
            controller_e_in_fsm_int <= INPUT_E_IN_K_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_e_in_fsm_int <= STARTER_E_IN_STATE;
        end
      endcase
    end
  end

  // OPS CONTROL
  always @(posedge CLK or negedge RST) begin : vector_summation_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_in_enable_length_vector_summation <= 1'b0;
      data_in_enable_vector_summation        <= 1'b0;

      data_vector_summation_enable_int       <= 1'b0;

      index_i_vector_summation_loop          <= ZERO_CONTROL;
      index_j_vector_summation_loop          <= ZERO_CONTROL;

    end else begin
      case (controller_vector_summation_fsm_int)
        STARTER_VECTOR_SUMMATION_STATE: begin  // STEP 0
          // Control Internal
          data_in_enable_length_vector_summation <= 1'b0;
          data_in_enable_vector_summation        <= 1'b0;

          if (data_w_in_enable_int == 1'b1 && data_m_in_enable_int == 1'b1) begin
            // Data Inputs
            length_in_vector_summation          <= SIZE_N_IN;
            size_in_vector_summation            <= SIZE_N_IN;

            // Control Internal
            index_i_vector_summation_loop       <= ZERO_CONTROL;
            index_j_vector_summation_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_vector_summation_fsm_int <= INPUT_VECTOR_LENGTH_SUMMATION_STATE;
          end

          // Control Internal
          data_vector_summation_enable_int <= 1'b0;

        end
        INPUT_VECTOR_LENGTH_SUMMATION_STATE: begin  // STEP 1

          // Data Inputs
          data_in_vector_summation <= matrix_second_operation_int[matrix_index(index_i_vector_summation_loop, index_j_vector_summation_loop)];

          // Control Internal
          if (index_i_vector_summation_loop == ZERO_CONTROL && index_j_vector_summation_loop == ZERO_CONTROL) begin
            start_vector_summation <= 1'b1;
          end

          data_in_enable_length_vector_summation <= 1'b1;
          data_in_enable_vector_summation        <= 1'b1;

          // FSM Control
          controller_vector_summation_fsm_int    <= CLEAN_VECTOR_SIZE_SUMMATION_STATE;

        end
        INPUT_VECTOR_SIZE_SUMMATION_STATE: begin  // STEP 2

          // Data Inputs
          data_in_vector_summation        <= matrix_second_operation_int[matrix_index(index_i_vector_summation_loop, index_j_vector_summation_loop)];

          // Control Internal
          data_in_enable_vector_summation <= 1'b1;

          // FSM Control
          if (index_j_vector_summation_loop == SIZE_N_IN - ONE_CONTROL) begin
            controller_vector_summation_fsm_int <= CLEAN_VECTOR_LENGTH_SUMMATION_STATE;
          end else begin
            controller_vector_summation_fsm_int <= CLEAN_VECTOR_SIZE_SUMMATION_STATE;
          end

        end
        CLEAN_VECTOR_LENGTH_SUMMATION_STATE: begin  // STEP 3

          if (data_enable_length_vector_summation == 1'b1 && data_enable_vector_summation == 1'b1) begin
            if ((index_i_vector_summation_loop == SIZE_N_IN - ONE_CONTROL) && (index_j_vector_summation_loop == SIZE_N_IN - ONE_CONTROL)) begin
              // Control Internal
              index_i_vector_summation_loop       <= ZERO_CONTROL;
              index_j_vector_summation_loop       <= ZERO_CONTROL;

              // FSM Control
              controller_vector_summation_fsm_int <= STARTER_VECTOR_SUMMATION_STATE;
            end else if ((index_i_vector_summation_loop < SIZE_N_IN - ONE_CONTROL) && (index_j_vector_summation_loop == SIZE_N_IN - ONE_CONTROL)) begin
              // Control Internal
              index_i_vector_summation_loop       <= index_i_vector_summation_loop + ONE_CONTROL;
              index_j_vector_summation_loop       <= ZERO_CONTROL;

              // FSM Control
              controller_vector_summation_fsm_int <= INPUT_VECTOR_LENGTH_SUMMATION_STATE;
            end
          end else begin
            // Control Internal
            start_vector_summation                 <= 1'b0;

            data_in_enable_length_vector_summation <= 1'b0;
            data_in_enable_vector_summation        <= 1'b0;
          end

        end
        CLEAN_VECTOR_SIZE_SUMMATION_STATE: begin  // STEP 4

          if (data_enable_vector_summation == 1'b1) begin
            if (index_j_vector_summation_loop < SIZE_N_IN - ONE_CONTROL) begin
              // Control Internal
              index_j_vector_summation_loop       <= index_j_vector_summation_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_summation_fsm_int <= INPUT_VECTOR_SIZE_SUMMATION_STATE;
            end
          end else begin
            // Control Internal
            start_vector_summation                 <= 1'b0;

            data_in_enable_length_vector_summation <= 1'b0;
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

  // OUTPUT CONTROL
  always @(posedge CLK or negedge RST) begin : m_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      M_OUT                       <= ZERO_DATA;

      // Control Outputs
      READY                       <= 1'b0;

      m_out_j_enable_m_out_driver <= 1'b0;
      m_out_k_enable_m_out_driver <= 1'b0;

      // Control Internal
      index_j_m_out_loop          <= ZERO_CONTROL;
      index_k_m_out_loop          <= ZERO_CONTROL;

    end else begin
      case (controller_m_out_fsm_int)
        STARTER_M_OUT_STATE: begin  // STEP 0
          if (data_vector_summation_enable_int == 1'b1) begin
            // Control Internal
            index_j_m_out_loop       <= ZERO_CONTROL;
            index_k_m_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_m_out_fsm_int <= CLEAN_M_OUT_J_STATE;
          end

        end
        CLEAN_M_OUT_J_STATE: begin  // STEP 1
          // Control Outputs
          m_out_j_enable_m_out_driver <= 1'b0;
          m_out_k_enable_m_out_driver <= 1'b0;

          // FSM Control
          controller_m_out_fsm_int    <= OUTPUT_M_OUT_K_STATE;

        end
        CLEAN_M_OUT_K_STATE: begin  // STEP 2

          // Control Outputs
          m_out_k_enable_m_out_driver <= 1'b0;

          // FSM Control
          if (index_k_m_out_loop == SIZE_W_IN - ONE_CONTROL) begin
            controller_m_out_fsm_int <= OUTPUT_M_OUT_J_STATE;
          end else begin
            controller_m_out_fsm_int <= OUTPUT_M_OUT_K_STATE;
          end

        end
        OUTPUT_M_OUT_J_STATE: begin  // STEP 3

          if ((index_j_m_out_loop == SIZE_N_IN - ONE_CONTROL) && (index_k_m_out_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Data Outputs
            M_OUT                       <= matrix_second_operation_int[matrix_index(index_j_m_out_loop, index_k_m_out_loop)];

            // Control Outputs
            READY                       <= 1'b1;

            m_out_j_enable_m_out_driver <= 1'b1;
            m_out_k_enable_m_out_driver <= 1'b1;

            // Control Internal
            index_j_m_out_loop          <= ZERO_CONTROL;
            index_k_m_out_loop          <= ZERO_CONTROL;

            // FSM Control
            controller_m_out_fsm_int    <= STARTER_M_OUT_STATE;
          end else if ((index_j_m_out_loop < SIZE_N_IN - ONE_CONTROL) && (index_k_m_out_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Data Outputs
            M_OUT                       <= matrix_second_operation_int[matrix_index(index_j_m_out_loop, index_k_m_out_loop)];

            // Control Outputs
            m_out_j_enable_m_out_driver <= 1'b1;
            m_out_k_enable_m_out_driver <= 1'b1;

            // Control Internal
            index_j_m_out_loop          <= index_j_m_out_loop + ONE_CONTROL;
            index_k_m_out_loop          <= ZERO_CONTROL;

            // FSM Control
            controller_m_out_fsm_int    <= CLEAN_M_OUT_J_STATE;
          end

        end
        OUTPUT_M_OUT_K_STATE: begin  // STEP 4

          if (index_k_m_out_loop < SIZE_W_IN - ONE_CONTROL) begin
            // Control Outputs
            m_out_k_enable_m_out_driver <= 1'b1;

            // Control Internal
            index_k_m_out_loop          <= index_k_m_out_loop + ONE_CONTROL;

            // FSM Control
            controller_m_out_fsm_int    <= CLEAN_M_OUT_K_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_m_out_fsm_int <= STARTER_M_OUT_STATE;
        end
      endcase
    end
  end

  // TRANSPOSE VECTOR PRODUCT
  accelerator_transpose_vector_product #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) transpose_vector_product (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_transpose_vector_product),
    .READY(ready_transpose_vector_product),

    .DATA_A_IN_ENABLE(data_a_in_enable_transpose_vector_product),
    .DATA_B_IN_ENABLE(data_b_in_enable_transpose_vector_product),

    .DATA_ENABLE(data_enable_transpose_vector_product),

    .DATA_OUT_I_ENABLE(data_out_i_enable_transpose_vector_product),
    .DATA_OUT_J_ENABLE(data_out_j_enable_transpose_vector_product),

    // DATA
    .SIZE_A_IN(size_a_in_transpose_vector_product),
    .SIZE_B_IN(size_b_in_transpose_vector_product),

    .DATA_A_IN(data_a_in_transpose_vector_product),
    .DATA_B_IN(data_b_in_transpose_vector_product),
    .DATA_OUT (data_out_transpose_vector_product)
  );

  // MATRIX FLOAT ADDER
  accelerator_matrix_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_float_adder (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_matrix_float_adder),
    .READY(ready_matrix_float_adder),

    .OPERATION(operation_matrix_float_adder),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_matrix_float_adder),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_matrix_float_adder),
    .DATA_B_IN_I_ENABLE(data_b_in_i_enable_matrix_float_adder),
    .DATA_B_IN_J_ENABLE(data_b_in_j_enable_matrix_float_adder),

    .DATA_OUT_I_ENABLE(data_out_i_enable_matrix_float_adder),
    .DATA_OUT_J_ENABLE(data_out_j_enable_matrix_float_adder),

    // DATA
    .SIZE_I_IN(size_i_in_matrix_float_adder),
    .SIZE_J_IN(size_j_in_matrix_float_adder),
    .DATA_A_IN(data_a_in_matrix_float_adder),
    .DATA_B_IN(data_b_in_matrix_float_adder),

    .DATA_OUT    (data_out_matrix_float_adder),
    .OVERFLOW_OUT(overflow_out_matrix_float_adder)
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

    .DATA_IN_LENGTH_ENABLE(data_in_enable_length_vector_summation),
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
