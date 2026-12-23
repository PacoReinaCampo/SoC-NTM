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

// Control the transpose vector product operation through the START and READY handshake.
module model_transpose_vector_product #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the transpose vector product.
  input      start,
  output reg ready,

  // Transfer strobes for the operand A input.
  input data_a_in_enable,
  input data_b_in_enable,

  // Enable transfers on the data path.
  output reg data_enable,

  // Transfer strobes for the data output.
  output reg data_out_i_enable,
  output reg data_out_j_enable,

  // DATA
  // Dimension limits for the transpose vector product.
  input [CONTROL_SIZE-1:0] size_a_in,
  input [CONTROL_SIZE-1:0] size_b_in,

  // Input operands for the transpose vector product.
  input      [DATA_SIZE-1:0] data_a_in,
  input      [DATA_SIZE-1:0] data_b_in,
  output reg [DATA_SIZE-1:0] data_out
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_ENDER,
    STATE_CLEAN_I,
    STATE_CLEAN_J,
    STATE_OPERATION_I,
    STATE_OPERATION_J
  } product_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  product_ctrl_fsm_t product_ctrl_fsm_int = STATE_STARTER;

  // Buffer
  // Working values for vector a internal.
  vector_buffer_t vector_a_int;
  vector_buffer_t vector_b_int;

  // Intermediate matrix result used by the next step.
  matrix_buffer_t matrix_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_i_loop;
  reg [CONTROL_SIZE-1:0] index_j_loop;

  // Input operands for the product internal.
  reg data_a_in_product_int;
  reg data_b_in_product_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = DATA_A_IN · DATA_B_IN

  // CONTROL
  // Advance the control state for the transpose vector product.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      product_ctrl_fsm_int <= STATE_STARTER;

      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      data_enable <= 1'b0;

      data_out_i_enable <= 1'b0;
      data_out_j_enable <= 1'b0;

      // Control Internal
      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;

      data_a_in_product_int <= 1'b0;
      data_b_in_product_int <= 1'b0;

    end else begin

      case (product_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;

          if (start == 1'b1) begin
            if (size_a_in == size_b_in) begin
              // Control Outputs
              data_enable <= 1'b1;

              // Control Internal
              index_i_loop <= ZERO_CONTROL;
              index_j_loop <= ZERO_CONTROL;

              // FSM Control
              product_ctrl_fsm_int <= STATE_INPUT;
            end else begin
              // Control Outputs
              ready <= 1'b1;
            end
          end else begin
            // Control Outputs
            ready <= 1'b0;

            data_enable <= 1'b0;
          end

        end
        STATE_INPUT: begin  // STEP 1

          if (data_a_in_enable == 1'b1) begin
            // Data Inputs
            vector_a_int[index_j_loop] <= data_a_in;

            // Control Internal
            data_a_in_product_int <= 1'b1;
          end

          if (data_b_in_enable == 1'b1) begin
            // Data Inputs
            vector_b_int[index_j_loop] <= data_b_in;

            // Control Internal
            data_b_in_product_int <= 1'b1;
          end

          // Control Outputs
          data_enable <= 1'b0;

          if (data_a_in_product_int == 1'b1 && data_b_in_product_int == 1'b1) begin
            // Control Internal
            data_a_in_product_int <= 1'b0;
            data_b_in_product_int <= 1'b0;

            // FSM Control
            product_ctrl_fsm_int <= STATE_ENDER;
          end

        end
        STATE_ENDER: begin  // STEP 2

          if (index_j_loop < size_b_in - ONE_CONTROL) begin
            // Control Outputs
            data_enable <= 1'b1;

            // Control Internal
            index_j_loop <= index_j_loop + ONE_CONTROL;

            // FSM Control
            product_ctrl_fsm_int <= STATE_INPUT;
          end else begin
            // Data Internal
            matrix_out_int <= function_transpose_vector_product(size_a_in, size_b_in, vector_a_int, vector_b_int);

            index_j_loop         <= ZERO_CONTROL;
            product_ctrl_fsm_int <= STATE_CLEAN_I;
          end

        end
        STATE_CLEAN_I: begin  // STEP 3

          // Control Outputs
          data_enable <= 1'b0;

          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;

          // FSM Control
          if (index_j_loop == size_b_in - ONE_CONTROL) begin
            product_ctrl_fsm_int <= STATE_OPERATION_I;
          end else begin
            product_ctrl_fsm_int <= STATE_OPERATION_J;
          end

        end
        STATE_CLEAN_J: begin  // STEP 4

          // Control Outputs
          data_enable <= 1'b0;

          data_out_j_enable <= 1'b0;

          // FSM Control
          if (index_j_loop == size_b_in - ONE_CONTROL) begin
            product_ctrl_fsm_int <= STATE_OPERATION_I;
          end else begin
            product_ctrl_fsm_int <= STATE_OPERATION_J;
          end

        end
        STATE_OPERATION_I: begin  // STEP 5

          if ((index_i_loop == size_a_in - ONE_CONTROL) && (index_j_loop == size_b_in - ONE_CONTROL)) begin
            // Data Outputs
            data_out <= matrix_out_int[matrix_index(index_i_loop, index_j_loop)];

            // Control Outputs
            data_out_i_enable <= 1'b1;
            data_out_j_enable <= 1'b1;

            ready <= 1'b1;

            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;

            // FSM Control
            product_ctrl_fsm_int <= STATE_STARTER;
          end else if ((index_i_loop < size_a_in - ONE_CONTROL) && (index_j_loop == size_b_in - ONE_CONTROL)) begin
            // Data Outputs
            data_out <= matrix_out_int[matrix_index(index_i_loop, index_j_loop)];

            // Control Outputs
            data_out_i_enable <= 1'b1;
            data_out_j_enable <= 1'b1;

            // Control Internal
            index_i_loop <= index_i_loop + ONE_CONTROL;
            index_j_loop <= ZERO_CONTROL;

            // FSM Control
            product_ctrl_fsm_int <= STATE_CLEAN_I;
          end

        end
        STATE_OPERATION_J: begin  // STEP 6

          if (index_j_loop < size_b_in - ONE_CONTROL) begin
            // Data Outputs
            data_out <= matrix_out_int[matrix_index(index_i_loop, index_j_loop)];

            // Control Outputs
            data_out_j_enable <= 1'b1;

            // Control Internal
            index_j_loop <= index_j_loop + ONE_CONTROL;

            // FSM Control
            product_ctrl_fsm_int <= STATE_CLEAN_J;
          end

        end
        default: begin
          // FSM Control
          product_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

endmodule
