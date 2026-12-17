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

module model_transpose_vector_product #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input DATA_A_IN_ENABLE,
  input DATA_B_IN_ENABLE,

  output reg DATA_ENABLE,

  output reg DATA_OUT_I_ENABLE,
  output reg DATA_OUT_J_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_A_IN,
  input [CONTROL_SIZE-1:0] SIZE_B_IN,

  input      [DATA_SIZE-1:0] DATA_A_IN,
  input      [DATA_SIZE-1:0] DATA_B_IN,
  output reg [DATA_SIZE-1:0] DATA_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STARTER_STATE,
    INPUT_STATE,
    ENDER_STATE,
    CLEAN_I_STATE,
    CLEAN_J_STATE,
    OPERATION_I_STATE,
    OPERATION_J_STATE
  } product_ctrl_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  product_ctrl_fsm                    product_ctrl_fsm_int = STARTER_STATE;

  // Buffer
  vector_buffer                       vector_a_int;
  vector_buffer                       vector_b_int;

  matrix_buffer                       matrix_out_int;

  // Control Internal
  reg              [CONTROL_SIZE-1:0] index_i_loop;
  reg              [CONTROL_SIZE-1:0] index_j_loop;

  reg                                 data_a_in_product_int;
  reg                                 data_b_in_product_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = DATA_A_IN · DATA_B_IN

  // CONTROL
  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (RST == 1'b0) begin
      product_ctrl_fsm_int <= STARTER_STATE;

      // Data Outputs
      DATA_OUT              <= ZERO_DATA;

      // Control Outputs
      READY                 <= 1'b0;

      DATA_ENABLE           <= 1'b0;

      DATA_OUT_I_ENABLE     <= 1'b0;
      DATA_OUT_J_ENABLE     <= 1'b0;

      // Control Internal
      index_i_loop          <= ZERO_CONTROL;
      index_j_loop          <= ZERO_CONTROL;

      data_a_in_product_int <= 1'b0;
      data_b_in_product_int <= 1'b0;

    end else begin

      case (product_ctrl_fsm_int)
        STARTER_STATE: begin  // STEP 0
          // Control Outputs
          DATA_OUT_I_ENABLE <= 1'b0;
          DATA_OUT_J_ENABLE <= 1'b0;

          if (START == 1'b1) begin
            if (SIZE_A_IN == SIZE_B_IN) begin
              // Control Outputs
              DATA_ENABLE          <= 1'b1;

              // Control Internal
              index_i_loop         <= ZERO_CONTROL;
              index_j_loop         <= ZERO_CONTROL;

              // FSM Control
              product_ctrl_fsm_int <= INPUT_STATE;
            end else begin
              // Control Outputs
              READY <= 1'b1;
            end
          end else begin
            // Control Outputs
            READY       <= 1'b0;

            DATA_ENABLE <= 1'b0;
          end

        end
        INPUT_STATE: begin  // STEP 1

          if (DATA_A_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_a_int[index_j_loop] <= DATA_A_IN;

            // Control Internal
            data_a_in_product_int      <= 1'b1;
          end

          if (DATA_B_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_b_int[index_j_loop] <= DATA_B_IN;

            // Control Internal
            data_b_in_product_int      <= 1'b1;
          end

          // Control Outputs
          DATA_ENABLE <= 1'b0;

          if (data_a_in_product_int == 1'b1 && data_b_in_product_int == 1'b1) begin
            // Control Internal
            data_a_in_product_int <= 1'b0;
            data_b_in_product_int <= 1'b0;

            // FSM Control
            product_ctrl_fsm_int  <= ENDER_STATE;
          end

        end
        ENDER_STATE: begin  // STEP 2

          if (index_j_loop < SIZE_B_IN - ONE_CONTROL) begin
            // Control Outputs
            DATA_ENABLE          <= 1'b1;

            // Control Internal
            index_j_loop         <= index_j_loop + ONE_CONTROL;

            // FSM Control
            product_ctrl_fsm_int <= INPUT_STATE;
          end else begin
            // Data Internal
            matrix_out_int        <= function_transpose_vector_product(SIZE_A_IN, SIZE_B_IN, vector_a_int, vector_b_int);

            index_j_loop <= ZERO_CONTROL;
            product_ctrl_fsm_int <= CLEAN_I_STATE;
          end

        end
        CLEAN_I_STATE: begin  // STEP 3

          // Control Outputs
          DATA_ENABLE       <= 1'b0;

          DATA_OUT_I_ENABLE <= 1'b0;
          DATA_OUT_J_ENABLE <= 1'b0;

          // FSM Control
          if (index_j_loop == SIZE_B_IN - ONE_CONTROL) begin
            product_ctrl_fsm_int <= OPERATION_I_STATE;
          end else begin
            product_ctrl_fsm_int <= OPERATION_J_STATE;
          end

        end
        CLEAN_J_STATE: begin  // STEP 4

          // Control Outputs
          DATA_ENABLE       <= 1'b0;

          DATA_OUT_J_ENABLE <= 1'b0;

          // FSM Control
          if (index_j_loop == SIZE_B_IN - ONE_CONTROL) begin
            product_ctrl_fsm_int <= OPERATION_I_STATE;
          end else begin
            product_ctrl_fsm_int <= OPERATION_J_STATE;
          end

        end
        OPERATION_I_STATE: begin  // STEP 5

          if ((index_i_loop == SIZE_A_IN - ONE_CONTROL) && (index_j_loop == SIZE_B_IN - ONE_CONTROL)) begin
            // Data Outputs
            DATA_OUT             <= matrix_out_int[matrix_index(index_i_loop, index_j_loop)];

            // Control Outputs
            DATA_OUT_I_ENABLE    <= 1'b1;
            DATA_OUT_J_ENABLE    <= 1'b1;

            READY                <= 1'b1;

            // Control Internal
            index_i_loop         <= ZERO_CONTROL;
            index_j_loop         <= ZERO_CONTROL;

            // FSM Control
            product_ctrl_fsm_int <= STARTER_STATE;
          end else if ((index_i_loop < SIZE_A_IN - ONE_CONTROL) && (index_j_loop == SIZE_B_IN - ONE_CONTROL)) begin
            // Data Outputs
            DATA_OUT             <= matrix_out_int[matrix_index(index_i_loop, index_j_loop)];

            // Control Outputs
            DATA_OUT_I_ENABLE    <= 1'b1;
            DATA_OUT_J_ENABLE    <= 1'b1;

            // Control Internal
            index_i_loop         <= index_i_loop + ONE_CONTROL;
            index_j_loop         <= ZERO_CONTROL;

            // FSM Control
            product_ctrl_fsm_int <= CLEAN_I_STATE;
          end

        end
        OPERATION_J_STATE: begin  // STEP 6

          if (index_j_loop < SIZE_B_IN - ONE_CONTROL) begin
            // Data Outputs
            DATA_OUT             <= matrix_out_int[matrix_index(index_i_loop, index_j_loop)];

            // Control Outputs
            DATA_OUT_J_ENABLE    <= 1'b1;

            // Control Internal
            index_j_loop         <= index_j_loop + ONE_CONTROL;

            // FSM Control
            product_ctrl_fsm_int <= CLEAN_J_STATE;
          end

        end
        default: begin
          // FSM Control
          product_ctrl_fsm_int <= STARTER_STATE;
        end
      endcase
    end
  end

endmodule
