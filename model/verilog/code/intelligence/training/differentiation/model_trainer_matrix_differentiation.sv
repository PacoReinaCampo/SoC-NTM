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

module model_trainer_matrix_differentiation #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input X_IN_T_ENABLE,
  input X_IN_I_ENABLE,
  input X_IN_L_ENABLE,

  output reg X_OUT_T_ENABLE,
  output reg X_OUT_I_ENABLE,
  output reg X_OUT_L_ENABLE,

  output reg Y_OUT_T_ENABLE,
  output reg Y_OUT_I_ENABLE,
  output reg Y_OUT_L_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_T_IN,
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,

  input [DATA_SIZE-1:0] LENGTH_IN,

  input [DATA_SIZE-1:0] X_IN,

  output reg [DATA_SIZE-1:0] Y_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_pnn_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STARTER_X_IN_STATE,
    INPUT_X_IN_T_STATE,
    INPUT_X_IN_I_STATE,
    INPUT_X_IN_L_STATE,
    CLEAN_X_IN_T_STATE,
    CLEAN_X_IN_I_STATE,
    CLEAN_X_IN_L_STATE
  } controller_x_in_fsm;

  typedef enum logic [2:0] {
    STARTER_Y_OUT_STATE,
    CLEAN_Y_OUT_T_STATE,
    CLEAN_Y_OUT_I_STATE,
    CLEAN_Y_OUT_L_STATE,
    OUTPUT_Y_OUT_T_STATE,
    OUTPUT_Y_OUT_I_STATE,
    OUTPUT_Y_OUT_L_STATE
  } controller_y_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_x_in_fsm                     controller_x_in_fsm_int = STARTER_X_IN_STATE;

  controller_y_out_fsm                    controller_y_out_fsm_int = STARTER_Y_OUT_STATE;

  // Buffer
  tensor_buffer                           tensor_x_in_int;

  tensor_buffer                           tensor_y_out_int;

  // Control Internal
  reg                  [CONTROL_SIZE-1:0] index_t_x_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_i_x_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_l_x_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_t_y_out_loop;
  reg                  [CONTROL_SIZE-1:0] index_i_y_out_loop;
  reg                  [CONTROL_SIZE-1:0] index_l_y_out_loop;

  reg                                     data_x_in_enable_int;

  reg                                     data_y_out_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // CONTROL
  always @(posedge CLK or negedge RST) begin : x_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      X_OUT_T_ENABLE       <= 1'b0;
      X_OUT_I_ENABLE       <= 1'b0;
      X_OUT_L_ENABLE       <= 1'b0;

      // Control Internal
      index_t_x_in_loop    <= ZERO_CONTROL;
      index_i_x_in_loop    <= ZERO_CONTROL;
      index_l_x_in_loop    <= ZERO_CONTROL;

      data_x_in_enable_int <= 1'b0;

    end else begin

      case (controller_x_in_fsm_int)
        STARTER_X_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            X_OUT_T_ENABLE          <= 1'b1;
            X_OUT_I_ENABLE          <= 1'b1;
            X_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_x_in_loop       <= ZERO_CONTROL;
            index_i_x_in_loop       <= ZERO_CONTROL;
            index_l_x_in_loop       <= ZERO_CONTROL;

            data_x_in_enable_int    <= 1'b0;

            // FSM Control
            controller_x_in_fsm_int <= INPUT_X_IN_T_STATE;
          end else begin
            // Control Outputs
            X_OUT_T_ENABLE <= 1'b0;
            X_OUT_I_ENABLE <= 1'b0;
            X_OUT_L_ENABLE <= 1'b0;
          end

        end
        INPUT_X_IN_T_STATE: begin  // STEP 1

          if ((X_IN_T_ENABLE == 1'b1) && (X_IN_I_ENABLE == 1'b1) && (X_IN_L_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_x_in_int[tensor_index(index_t_x_in_loop, index_i_x_in_loop, index_l_x_in_loop)] <= X_IN;

            // FSM Control
            controller_x_in_fsm_int                                                                <= CLEAN_X_IN_L_STATE;
          end

          // Control Outputs
          X_OUT_T_ENABLE <= 1'b0;
          X_OUT_I_ENABLE <= 1'b0;
          X_OUT_L_ENABLE <= 1'b0;

        end
        INPUT_X_IN_I_STATE: begin  // STEP 2

          if (X_IN_I_ENABLE == 1'b1 && X_IN_L_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_x_in_int[tensor_index(index_t_x_in_loop, index_i_x_in_loop, index_l_x_in_loop)] <= X_IN;

            // FSM Control
            if (index_l_x_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_x_in_fsm_int <= CLEAN_X_IN_T_STATE;
            end else begin
              controller_x_in_fsm_int <= CLEAN_X_IN_L_STATE;
            end
          end

          // Control Outputs
          X_OUT_I_ENABLE <= 1'b0;
          X_OUT_L_ENABLE <= 1'b0;

        end
        INPUT_X_IN_L_STATE: begin  // STEP 3

          if (X_IN_L_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_x_in_int[tensor_index(index_t_x_in_loop, index_i_x_in_loop, index_l_x_in_loop)] <= X_IN;

            // FSM Control
            if ((index_i_x_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_l_x_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
              controller_x_in_fsm_int <= CLEAN_X_IN_T_STATE;
            end else if (index_l_x_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_x_in_fsm_int <= CLEAN_X_IN_I_STATE;
            end else begin
              controller_x_in_fsm_int <= CLEAN_X_IN_L_STATE;
            end
          end

          // Control Outputs
          X_OUT_L_ENABLE <= 1'b0;

        end
        CLEAN_X_IN_T_STATE: begin  // STEP 4

          if ((index_t_x_in_loop == SIZE_T_IN - ONE_CONTROL) && (index_i_x_in_loop == SIZE_R_IN - ONE_CONTROL)) begin
            // Control Outputs
            X_OUT_T_ENABLE          <= 1'b1;
            X_OUT_I_ENABLE          <= 1'b1;
            X_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_x_in_loop       <= ZERO_CONTROL;
            index_i_x_in_loop       <= ZERO_CONTROL;
            index_l_x_in_loop       <= ZERO_CONTROL;

            data_x_in_enable_int    <= 1'b1;

            // FSM Control
            controller_x_in_fsm_int <= STARTER_X_IN_STATE;
          end else if ((index_t_x_in_loop < SIZE_T_IN - ONE_CONTROL) && (index_i_x_in_loop == SIZE_R_IN - ONE_CONTROL)) begin
            // Control Outputs
            X_OUT_T_ENABLE          <= 1'b1;
            X_OUT_I_ENABLE          <= 1'b1;
            X_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_x_in_loop       <= index_t_x_in_loop + ONE_CONTROL;
            index_i_x_in_loop       <= ZERO_CONTROL;
            index_l_x_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= INPUT_X_IN_T_STATE;
          end

        end
        CLEAN_X_IN_I_STATE: begin  // STEP 5

          if ((index_i_x_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_l_x_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            X_OUT_I_ENABLE          <= 1'b1;
            X_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_i_x_in_loop       <= index_i_x_in_loop + ONE_CONTROL;
            index_l_x_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= INPUT_X_IN_I_STATE;
          end

        end
        CLEAN_X_IN_L_STATE: begin  // STEP 6

          if (index_l_x_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            X_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_l_x_in_loop       <= index_l_x_in_loop + ONE_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= INPUT_X_IN_L_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_x_in_fsm_int <= STARTER_X_IN_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : y_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      Y_OUT                 <= ZERO_DATA;

      // Control Outputs
      READY                 <= 1'b0;

      Y_OUT_T_ENABLE        <= 1'b0;
      Y_OUT_I_ENABLE        <= 1'b0;
      Y_OUT_L_ENABLE        <= 1'b0;

      // Control Internal
      data_y_out_enable_int <= 1'b0;

      index_t_y_out_loop    <= ZERO_CONTROL;
      index_i_y_out_loop    <= ZERO_CONTROL;
      index_l_y_out_loop    <= ZERO_CONTROL;

    end else begin

      case (controller_y_out_fsm_int)
        STARTER_Y_OUT_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Internal
            index_t_y_out_loop       <= ZERO_CONTROL;
            index_i_y_out_loop       <= ZERO_CONTROL;
            index_l_y_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= CLEAN_Y_OUT_T_STATE;
          end

          // Control Outputs
          READY          <= 1'b0;

          Y_OUT_T_ENABLE <= 1'b0;
          Y_OUT_I_ENABLE <= 1'b0;
          Y_OUT_L_ENABLE <= 1'b0;

        end
        CLEAN_Y_OUT_T_STATE: begin  // STEP 1
          if (index_t_y_out_loop == ZERO_CONTROL && index_l_y_out_loop == ZERO_CONTROL) begin
            if (data_x_in_enable_int == 1'b1) begin
              // Data Internal
              tensor_y_out_int         <= function_trainer_matrix_differentiation(SIZE_T_IN, SIZE_R_IN, SIZE_L_IN, LENGTH_IN, tensor_x_in_int);

              // Control Internal
              data_y_out_enable_int    <= 1'b0;

              index_t_y_out_loop       <= ZERO_CONTROL;
              index_i_y_out_loop       <= ZERO_CONTROL;
              index_l_y_out_loop       <= ZERO_CONTROL;

              // FSM Control
              controller_y_out_fsm_int <= OUTPUT_Y_OUT_L_STATE;
            end
          end else begin
            // FSM Control
            controller_y_out_fsm_int <= OUTPUT_Y_OUT_L_STATE;
          end

          // Control Outputs
          Y_OUT_T_ENABLE <= 1'b0;
          Y_OUT_I_ENABLE <= 1'b0;
          Y_OUT_L_ENABLE <= 1'b0;

        end
        CLEAN_Y_OUT_I_STATE: begin  // STEP 2

          // Control Outputs
          Y_OUT_I_ENABLE <= 1'b0;
          Y_OUT_L_ENABLE <= 1'b0;

          // FSM Control
          if (index_l_y_out_loop == SIZE_L_IN - ONE_CONTROL) begin
            controller_y_out_fsm_int <= OUTPUT_Y_OUT_I_STATE;
          end else begin
            controller_y_out_fsm_int <= OUTPUT_Y_OUT_L_STATE;
          end

        end
        CLEAN_Y_OUT_L_STATE: begin  // STEP 3

          // Control Outputs
          Y_OUT_L_ENABLE <= 1'b0;

          // FSM Control
          if ((index_i_y_out_loop == SIZE_L_IN - ONE_CONTROL) && (index_l_y_out_loop == SIZE_L_IN - ONE_CONTROL)) begin
            controller_y_out_fsm_int <= OUTPUT_Y_OUT_T_STATE;
          end else if (index_l_y_out_loop == SIZE_L_IN - ONE_CONTROL) begin
            controller_y_out_fsm_int <= OUTPUT_Y_OUT_I_STATE;
          end else begin
            controller_y_out_fsm_int <= OUTPUT_Y_OUT_L_STATE;
          end

        end
        OUTPUT_Y_OUT_T_STATE: begin  // STEP 4

          if ((index_t_y_out_loop == SIZE_T_IN - ONE_CONTROL) && (index_i_y_out_loop == SIZE_R_IN - ONE_CONTROL)) begin
            // Data Outputs
            Y_OUT                    <= tensor_y_out_int[tensor_index(index_t_y_out_loop, index_i_y_out_loop, index_l_y_out_loop)];

            // Control Outputs
            READY                    <= 1'b1;

            Y_OUT_T_ENABLE           <= 1'b1;
            Y_OUT_I_ENABLE           <= 1'b1;
            Y_OUT_L_ENABLE           <= 1'b1;

            // Control Internal
            data_y_out_enable_int    <= 1'b1;

            index_t_y_out_loop       <= ZERO_CONTROL;
            index_i_y_out_loop       <= ZERO_CONTROL;
            index_l_y_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STARTER_Y_OUT_STATE;
          end else if ((index_t_y_out_loop < SIZE_T_IN - ONE_CONTROL) && (index_i_y_out_loop == SIZE_R_IN - ONE_CONTROL)) begin
            // Data Outputs
            Y_OUT                    <= tensor_y_out_int[tensor_index(index_t_y_out_loop, index_i_y_out_loop, index_l_y_out_loop)];

            // Control Outputs
            Y_OUT_T_ENABLE           <= 1'b1;
            Y_OUT_I_ENABLE           <= 1'b1;
            Y_OUT_L_ENABLE           <= 1'b1;

            // Control Internal
            index_t_y_out_loop       <= index_t_y_out_loop + ONE_CONTROL;
            index_i_y_out_loop       <= ZERO_CONTROL;
            index_l_y_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= CLEAN_Y_OUT_T_STATE;
          end

        end
        OUTPUT_Y_OUT_I_STATE: begin  // STEP 5

          if ((index_i_y_out_loop < SIZE_R_IN - ONE_CONTROL) && (index_l_y_out_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Data Outputs
            Y_OUT                    <= tensor_y_out_int[tensor_index(index_t_y_out_loop, index_i_y_out_loop, index_l_y_out_loop)];

            // Control Outputs
            Y_OUT_I_ENABLE           <= 1'b1;
            Y_OUT_L_ENABLE           <= 1'b1;

            // Control Internal
            index_i_y_out_loop       <= index_i_y_out_loop + ONE_CONTROL;
            index_l_y_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= CLEAN_Y_OUT_I_STATE;
          end

        end
        OUTPUT_Y_OUT_L_STATE: begin  // STEP 6

          if (index_l_y_out_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Data Outputs
            Y_OUT                    <= tensor_y_out_int[tensor_index(index_t_y_out_loop, index_i_y_out_loop, index_l_y_out_loop)];

            // Control Outputs
            Y_OUT_L_ENABLE           <= 1'b1;

            // Control Internal
            index_l_y_out_loop       <= index_l_y_out_loop + ONE_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= CLEAN_Y_OUT_L_STATE;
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
