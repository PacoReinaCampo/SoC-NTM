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

module model_writing #(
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

  input A_IN_ENABLE,

  output reg  W_OUT_I_ENABLE,
  output wire W_OUT_J_ENABLE,

  output reg A_OUT_ENABLE,

  output wire M_OUT_J_ENABLE,
  output wire M_OUT_K_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_N_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,

  input [DATA_SIZE-1:0] W_IN,
  input [DATA_SIZE-1:0] M_IN,
  input [DATA_SIZE-1:0] A_IN,

  output reg [DATA_SIZE-1:0] M_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_ntm_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // M_IN [N,W]
  // W_IN [N]
  // A_IN [W]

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
    STARTER_A_IN_STATE,
    INPUT_A_IN_STATE,
    CLEAN_A_IN_STATE
  } controller_a_in_fsm;

  typedef enum logic [2:0] {
    STARTER_M_OUT_STATE,
    CLEAN_M_OUT_J_STATE,
    CLEAN_M_OUT_K_STATE,
    OUTPUT_M_OUT_J_STATE,
    OUTPUT_M_OUT_K_STATE
  } controller_m_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_w_in_fsm                     controller_w_in_fsm_int = STARTER_W_IN_STATE;
  controller_m_in_fsm                     controller_m_in_fsm_int = STARTER_M_IN_STATE;
  controller_a_in_fsm                     controller_a_in_fsm_int = STARTER_A_IN_STATE;

  controller_m_out_fsm                    controller_m_out_fsm_int = STARTER_M_OUT_STATE;

  // Buffer
  matrix_buffer                           matrix_w_in_int;
  matrix_buffer                           matrix_m_in_int;
  vector_buffer                           vector_a_in_int;

  matrix_buffer                           matrix_m_out_int;

  // Control Internal
  reg                  [CONTROL_SIZE-1:0] index_i_w_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_j_w_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_j_m_in_loop;
  reg                  [CONTROL_SIZE-1:0] index_k_m_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_k_a_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_j_m_out_loop;
  reg                  [CONTROL_SIZE-1:0] index_k_m_out_loop;

  reg                                     data_w_in_enable_int;
  reg                                     data_m_in_enable_int;
  reg                                     data_a_in_enable_int;

  // Input requests and output strobes share the same port.
  reg                                     m_out_j_enable_m_in_driver;
  reg                                     m_out_j_enable_m_out_driver;
  assign M_OUT_J_ENABLE = m_out_j_enable_m_in_driver || m_out_j_enable_m_out_driver;
  reg m_out_k_enable_m_in_driver;
  reg m_out_k_enable_m_out_driver;
  assign M_OUT_K_ENABLE = m_out_k_enable_m_in_driver || m_out_k_enable_m_out_driver;
  reg w_out_j_enable_w_in_driver;
  assign W_OUT_J_ENABLE = w_out_j_enable_w_in_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // M(t;j;k) = M(t;j;k) + w(t;i;j)·a(t;k)

  // CONTROL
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

  always @(posedge CLK or negedge RST) begin : a_in_fsm
    if (RST == 1'b0) begin
      A_OUT_ENABLE         <= 1'b0;

      // Control Internal
      index_k_a_in_loop    <= ZERO_CONTROL;

      data_a_in_enable_int <= 1'b0;

    end else begin

      case (controller_a_in_fsm_int)
        STARTER_A_IN_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            A_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_k_a_in_loop       <= ZERO_CONTROL;

            data_a_in_enable_int    <= 1'b0;

            // FSM Control
            controller_a_in_fsm_int <= INPUT_A_IN_STATE;
          end else begin
            // Control Outputs
            A_OUT_ENABLE <= 1'b0;
          end

        end
        INPUT_A_IN_STATE: begin  // STEP 1

          if (A_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_a_in_int[index_k_a_in_loop] <= A_IN;

            // FSM Control
            controller_a_in_fsm_int            <= CLEAN_A_IN_STATE;
          end

          // Control Outputs
          A_OUT_ENABLE <= 1'b0;

        end
        CLEAN_A_IN_STATE: begin  // STEP 2

          if (index_k_a_in_loop < SIZE_W_IN - ONE_CONTROL) begin
            // Control Outputs
            A_OUT_ENABLE            <= 1'b1;

            // Control Internal
            index_k_a_in_loop       <= index_k_a_in_loop + ONE_CONTROL;

            // FSM Control
            controller_a_in_fsm_int <= INPUT_A_IN_STATE;
          end else begin
            data_a_in_enable_int <= 1'b1;
            controller_a_in_fsm_int <= STARTER_A_IN_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_a_in_fsm_int <= STARTER_A_IN_STATE;
        end
      endcase
    end
  end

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
          m_out_j_enable_m_out_driver <= 1'b0;
          m_out_k_enable_m_out_driver <= 1'b0;
          if (START == 1'b1) begin
            READY <= 1'b0;
          end else if (READY == 1'b0 && data_w_in_enable_int == 1'b1 && data_m_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1) begin
            // Control Internal
            matrix_m_out_int         <= function_model_writing(SIZE_R_IN, SIZE_N_IN, SIZE_W_IN, matrix_m_in_int, vector_a_in_int, matrix_w_in_int);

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
            M_OUT                       <= matrix_m_out_int[matrix_index(index_j_m_out_loop, index_k_m_out_loop)];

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
            M_OUT                       <= matrix_m_out_int[matrix_index(index_j_m_out_loop, index_k_m_out_loop)];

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
            // Data Outputs
            M_OUT                       <= matrix_m_out_int[matrix_index(index_j_m_out_loop, index_k_m_out_loop)];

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

endmodule
