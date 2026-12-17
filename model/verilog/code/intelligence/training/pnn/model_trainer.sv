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

module model_trainer #(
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
  input X_IN_X_ENABLE,

  output reg X_OUT_T_ENABLE,
  output reg X_OUT_X_ENABLE,

  input H_IN_T_ENABLE,
  input H_IN_L_ENABLE,

  output reg H_OUT_T_ENABLE,
  output reg H_OUT_L_ENABLE,

  output reg W_OUT_L_ENABLE,
  output reg W_OUT_X_ENABLE,

  output reg B_OUT_L_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_T_IN,
  input [CONTROL_SIZE-1:0] SIZE_X_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,

  input [DATA_SIZE-1:0] X_IN,
  input [DATA_SIZE-1:0] H_IN,

  output reg [DATA_SIZE-1:0] W_OUT,
  output reg [DATA_SIZE-1:0] B_OUT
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
    INPUT_X_IN_X_STATE,
    CLEAN_X_IN_T_STATE,
    CLEAN_X_IN_X_STATE
  } controller_x_in_fsm;

  typedef enum logic [2:0] {
    STARTER_H_IN_STATE,
    INPUT_H_IN_T_STATE,
    INPUT_H_IN_L_STATE,
    CLEAN_H_IN_T_STATE,
    CLEAN_H_IN_L_STATE
  } controller_h_in_fsm;

  typedef enum logic [2:0] {
    STARTER_W_OUT_STATE,
    CLEAN_W_OUT_L_STATE,
    CLEAN_W_OUT_X_STATE,
    OUTPUT_W_OUT_L_STATE,
    OUTPUT_W_OUT_X_STATE
  } controller_w_out_fsm;

  typedef enum logic [1:0] {
    STARTER_B_OUT_STATE,
    CLEAN_B_OUT_L_STATE,
    OUTPUT_B_OUT_L_STATE
  } controller_b_out_fsm;

  typedef enum logic [1:0] {
    STARTER_OUT_STATE,
    CLEAN_OUT_STATE,
    OUTPUT_OUT_STATE
  } controller_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_x_in_fsm                     controller_x_in_fsm_int = STARTER_X_IN_STATE;
  controller_h_in_fsm                     controller_h_in_fsm_int = STARTER_H_IN_STATE;

  controller_w_out_fsm                    controller_w_out_fsm_int = STARTER_W_OUT_STATE;
  controller_b_out_fsm                    controller_b_out_fsm_int = STARTER_B_OUT_STATE;

  controller_out_fsm                      controller_out_fsm_int = STARTER_OUT_STATE;

  // Buffer
  matrix_buffer                           matrix_x_in_int;
  matrix_buffer                           matrix_h_in_int;

  matrix_buffer                           matrix_w_out_int;
  vector_buffer                           vector_b_out_int;

  // Control Internal
  reg                  [CONTROL_SIZE-1:0] index_t_x_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_x_x_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_t_h_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_l_h_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_l_w_out_loop;
  reg                  [CONTROL_SIZE-1:0] index_x_w_out_loop;

  reg                  [CONTROL_SIZE-1:0] index_l_b_out_loop;

  reg                                     data_x_in_enable_int;
  reg                                     data_h_in_enable_int;

  reg                                     data_w_out_enable_int;
  reg                                     data_b_out_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // CONTROL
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

  always @(posedge CLK or negedge RST) begin : h_in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      H_OUT_T_ENABLE       <= 1'b0;
      H_OUT_L_ENABLE       <= 1'b0;

      // Control Internal
      index_t_h_in_loop    <= ZERO_CONTROL;
      index_l_h_in_loop    <= ZERO_CONTROL;

      data_h_in_enable_int <= 1'b0;

    end else begin

      case (controller_h_in_fsm_int)
        STARTER_H_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            H_OUT_T_ENABLE          <= 1'b1;
            H_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_h_in_loop       <= ZERO_CONTROL;
            index_l_h_in_loop       <= ZERO_CONTROL;

            data_h_in_enable_int    <= 1'b0;

            // FSM Control
            controller_h_in_fsm_int <= INPUT_H_IN_T_STATE;
          end else begin
            // Control Outputs
            H_OUT_T_ENABLE <= 1'b0;
            H_OUT_L_ENABLE <= 1'b0;
          end

        end
        INPUT_H_IN_T_STATE: begin  // STEP 1

          if ((H_IN_T_ENABLE == 1'b1) && (H_IN_L_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_h_in_int[matrix_index(index_t_h_in_loop, index_l_h_in_loop)] <= H_IN;

            // FSM Control
            controller_h_in_fsm_int                                             <= CLEAN_H_IN_L_STATE;
          end

          // Control Outputs
          H_OUT_T_ENABLE <= 1'b0;
          H_OUT_L_ENABLE <= 1'b0;

        end
        INPUT_H_IN_L_STATE: begin  // STEP 2

          if (H_IN_L_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_h_in_int[matrix_index(index_t_h_in_loop, index_l_h_in_loop)] <= H_IN;

            // FSM Control
            if (index_l_h_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_h_in_fsm_int <= CLEAN_H_IN_T_STATE;
            end else begin
              controller_h_in_fsm_int <= CLEAN_H_IN_L_STATE;
            end
          end

          // Control Outputs
          H_OUT_L_ENABLE <= 1'b0;

        end
        CLEAN_H_IN_T_STATE: begin  // STEP 3

          if ((index_t_h_in_loop == SIZE_T_IN - ONE_CONTROL) && (index_l_h_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            H_OUT_T_ENABLE          <= 1'b1;
            H_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_h_in_loop       <= ZERO_CONTROL;
            index_l_h_in_loop       <= ZERO_CONTROL;

            data_h_in_enable_int    <= 1'b1;

            // FSM Control
            controller_h_in_fsm_int <= STARTER_H_IN_STATE;
          end else if ((index_t_h_in_loop < SIZE_T_IN - ONE_CONTROL) && (index_l_h_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            H_OUT_T_ENABLE          <= 1'b1;
            H_OUT_L_ENABLE          <= 1'b1;

            // Control Internal
            index_t_h_in_loop       <= index_t_h_in_loop + ONE_CONTROL;
            index_l_h_in_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_h_in_fsm_int <= INPUT_H_IN_T_STATE;
          end

        end
        CLEAN_H_IN_L_STATE: begin  // STEP 4

          if (index_l_h_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            H_OUT_L_ENABLE          <= 1'b1;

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

  // dW(l;x) = summation(d*(t;l) · x(t;x))[t in 0 to T]
  always @(posedge CLK or negedge RST) begin : w_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      W_OUT                 <= ZERO_DATA;

      // Control Outputs
      W_OUT_L_ENABLE        <= 1'b0;
      W_OUT_X_ENABLE        <= 1'b0;

      // Control Internal
      data_w_out_enable_int <= 1'b0;

      index_l_w_out_loop    <= ZERO_CONTROL;
      index_x_w_out_loop    <= ZERO_CONTROL;

    end else begin

      case (controller_w_out_fsm_int)
        STARTER_W_OUT_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Internal
            index_l_w_out_loop       <= ZERO_CONTROL;
            index_x_w_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= CLEAN_W_OUT_L_STATE;
          end

          // Control Outputs
          W_OUT_L_ENABLE <= 1'b0;
          W_OUT_X_ENABLE <= 1'b0;

        end
        CLEAN_W_OUT_L_STATE: begin  // STEP 1
          if (index_l_w_out_loop == ZERO_CONTROL && index_x_w_out_loop == ZERO_CONTROL) begin
            if (data_x_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1) begin
              // Data Internal
              matrix_w_out_int         <= function_model_pnn_w_trainer(SIZE_T_IN, SIZE_X_IN, SIZE_L_IN, matrix_x_in_int, matrix_h_in_int);

              // Control Internal
              data_w_out_enable_int    <= 1'b0;

              index_l_w_out_loop       <= ZERO_CONTROL;
              index_x_w_out_loop       <= ZERO_CONTROL;

              // FSM Control
              controller_w_out_fsm_int <= OUTPUT_W_OUT_X_STATE;
            end
          end else begin
            // FSM Control
            controller_w_out_fsm_int <= OUTPUT_W_OUT_X_STATE;
          end

          // Control Outputs
          W_OUT_L_ENABLE <= 1'b0;
          W_OUT_X_ENABLE <= 1'b0;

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
            W_OUT_L_ENABLE           <= 1'b1;
            W_OUT_X_ENABLE           <= 1'b1;

            // Control Internal
            data_w_out_enable_int    <= 1'b1;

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
      B_OUT                 <= ZERO_DATA;

      // Control Outputs
      B_OUT_L_ENABLE        <= 1'b0;

      // Control Internal
      data_b_out_enable_int <= 1'b0;

      index_l_b_out_loop    <= ZERO_CONTROL;

    end else begin

      case (controller_b_out_fsm_int)
        STARTER_B_OUT_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Internal
            index_l_b_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= CLEAN_B_OUT_L_STATE;
          end

          // Control Outputs
          B_OUT_L_ENABLE <= 1'b0;

        end
        CLEAN_B_OUT_L_STATE: begin  // STEP 1
          if (index_l_b_out_loop == ZERO_CONTROL) begin
            if (data_h_in_enable_int == 1'b1) begin
              // Control Internal
              vector_b_out_int         <= function_model_pnn_b_trainer(SIZE_T_IN, SIZE_L_IN, matrix_h_in_int);

              // Control Internal
              data_b_out_enable_int    <= 1'b0;

              index_l_b_out_loop       <= ZERO_CONTROL;

              // FSM Control
              controller_b_out_fsm_int <= OUTPUT_B_OUT_L_STATE;
            end
          end else begin
            // FSM Control
            controller_b_out_fsm_int <= OUTPUT_B_OUT_L_STATE;
          end

          // Control Outputs
          B_OUT_L_ENABLE <= 1'b0;

        end
        OUTPUT_B_OUT_L_STATE: begin  // STEP 2

          if (index_l_b_out_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Control Internal
            data_b_out_enable_int    <= 1'b1;

            index_l_b_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= STARTER_B_OUT_STATE;
          end else if (index_l_b_out_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Internal
            index_l_b_out_loop       <= index_l_b_out_loop + ONE_CONTROL;

            // FSM Control
            controller_b_out_fsm_int <= CLEAN_B_OUT_L_STATE;
          end

          // Data Outputs
          B_OUT          <= vector_b_out_int[index_l_b_out_loop];

          // Control Outputs
          B_OUT_L_ENABLE <= 1'b1;

        end
        default: begin
          // FSM Control
          controller_b_out_fsm_int <= STARTER_B_OUT_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : out_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      READY <= 1'b0;
    end else begin

      case (controller_out_fsm_int)
        STARTER_OUT_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // FSM Control
            controller_out_fsm_int <= CLEAN_OUT_STATE;
          end

          // Control Outputs
          READY <= 1'b0;

        end
        CLEAN_OUT_STATE: begin  // STEP 1

          if (data_w_out_enable_int == 1'b1 && data_b_out_enable_int == 1'b1) begin
            // FSM Control
            controller_out_fsm_int <= OUTPUT_OUT_STATE;
          end

        end
        OUTPUT_OUT_STATE: begin  // STEP 2

          // Control Outputs
          READY                  <= 1'b1;

          // FSM Control
          controller_out_fsm_int <= STARTER_OUT_STATE;

        end
        default: begin
          // FSM Control
          controller_out_fsm_int <= STARTER_OUT_STATE;
        end
      endcase
    end
  end

endmodule
