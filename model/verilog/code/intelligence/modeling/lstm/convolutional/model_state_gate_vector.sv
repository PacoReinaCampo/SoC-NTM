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

module model_state_gate_vector #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input I_IN_ENABLE,
  input F_IN_ENABLE,
  input A_IN_ENABLE,

  output reg I_OUT_ENABLE,
  output reg F_OUT_ENABLE,
  output reg A_OUT_ENABLE,

  input S_IN_ENABLE,

  output wire S_OUT_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_L_IN,

  input [DATA_SIZE-1:0] S_IN,
  input [DATA_SIZE-1:0] I_IN,
  input [DATA_SIZE-1:0] F_IN,
  input [DATA_SIZE-1:0] A_IN,

  output reg [DATA_SIZE-1:0] S_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_lstm_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // A_IN [L]
  // I_IN [L]
  // F_IN [L]
  // S_IN [L]

  // Outputs:
  // S_OUT [L]

  // States:
  // INPUT_L_STATE, CLEAN_IN_L_STATE

  // OUTPUT_L_STATE, CLEAN_OUT_L_STATE

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [1:0] {
    STARTER_STATE,
    INPUT_STATE,
    CLEAN_STATE
  } controller_in_fsm;

  typedef enum logic [1:0] {
    STARTER_S_OUT_STATE,
    CLEAN_S_OUT_L_STATE,
    OUTPUT_S_OUT_L_STATE
  } controller_s_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_in_fsm                       controller_in_fsm_int = STARTER_STATE;

  controller_s_out_fsm                    controller_s_out_fsm_int = STARTER_S_OUT_STATE;

  // Buffer
  vector_buffer                           vector_s_in_int;
  vector_buffer                           vector_i_in_int;
  vector_buffer                           vector_f_in_int;
  vector_buffer                           vector_a_in_int;

  vector_buffer                           vector_s_out_int;

  // Control Internal
  reg                  [CONTROL_SIZE-1:0] index_l_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_l_s_out_loop;

  reg                                     data_s_in_enable_int;
  reg                                     data_i_in_enable_int;
  reg                                     data_f_in_enable_int;
  reg                                     data_a_in_enable_int;

  reg                                     data_in_enable_int;

  // Input requests and output strobes share the same port.
  reg                                     s_out_enable_in_driver;
  reg                                     s_out_enable_s_out_driver;
  assign S_OUT_ENABLE = s_out_enable_in_driver || s_out_enable_s_out_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)

  // s(t=0;l) = 0

  // CONTROL
  always @(posedge CLK or negedge RST) begin : in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      s_out_enable_in_driver <= 1'b0;
      I_OUT_ENABLE           <= 1'b0;
      F_OUT_ENABLE           <= 1'b0;
      A_OUT_ENABLE           <= 1'b0;

      // Control Internal
      index_l_in_loop        <= ZERO_CONTROL;

      data_s_in_enable_int   <= 1'b0;
      data_i_in_enable_int   <= 1'b0;
      data_f_in_enable_int   <= 1'b0;
      data_a_in_enable_int   <= 1'b0;

      data_in_enable_int     <= 1'b0;

    end else begin

      case (controller_in_fsm_int)
        STARTER_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            s_out_enable_in_driver <= 1'b1;
            I_OUT_ENABLE           <= 1'b1;
            F_OUT_ENABLE           <= 1'b1;
            A_OUT_ENABLE           <= 1'b1;

            // Control Internal
            index_l_in_loop        <= ZERO_CONTROL;

            data_s_in_enable_int   <= 1'b0;
            data_i_in_enable_int   <= 1'b0;
            data_f_in_enable_int   <= 1'b0;
            data_a_in_enable_int   <= 1'b0;

            data_in_enable_int     <= 1'b0;

            // FSM Control
            controller_in_fsm_int  <= INPUT_STATE;
          end else begin
            // Control Outputs
            s_out_enable_in_driver <= 1'b0;
            I_OUT_ENABLE           <= 1'b0;
            F_OUT_ENABLE           <= 1'b0;
            A_OUT_ENABLE           <= 1'b0;
          end

        end
        INPUT_STATE: begin  // STEP 1 i,f,a

          if (S_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_s_in_int[index_l_in_loop] <= S_IN;

            // Control Internal
            data_s_in_enable_int             <= 1'b1;
          end

          if (I_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_i_in_int[index_l_in_loop] <= I_IN;

            // Control Internal
            data_i_in_enable_int             <= 1'b1;
          end

          if (F_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_f_in_int[index_l_in_loop] <= F_IN;

            // Control Internal
            data_f_in_enable_int             <= 1'b1;
          end

          if (A_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_a_in_int[index_l_in_loop] <= A_IN;

            // Control Internal
            data_a_in_enable_int             <= 1'b1;
          end

          // Control Outputs
          s_out_enable_in_driver <= 1'b0;
          I_OUT_ENABLE           <= 1'b0;
          F_OUT_ENABLE           <= 1'b0;
          A_OUT_ENABLE           <= 1'b0;

          if (data_s_in_enable_int == 1'b1 && data_i_in_enable_int == 1'b1 && data_f_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1) begin
            // Control Internal
            data_s_in_enable_int  <= 1'b0;
            data_i_in_enable_int  <= 1'b0;
            data_f_in_enable_int  <= 1'b0;
            data_a_in_enable_int  <= 1'b0;

            // FSM Control
            controller_in_fsm_int <= CLEAN_STATE;
          end

        end
        CLEAN_STATE: begin  // STEP 2

          if (index_l_in_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            s_out_enable_in_driver <= 1'b1;
            I_OUT_ENABLE           <= 1'b1;
            F_OUT_ENABLE           <= 1'b1;
            A_OUT_ENABLE           <= 1'b1;

            // Control Internal
            index_l_in_loop        <= ZERO_CONTROL;

            data_in_enable_int     <= 1'b1;

            // FSM Control
            controller_in_fsm_int  <= STARTER_STATE;
          end else if (index_l_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            I_OUT_ENABLE           <= 1'b1;
            s_out_enable_in_driver <= 1'b1;
            F_OUT_ENABLE           <= 1'b1;
            A_OUT_ENABLE           <= 1'b1;

            // Control Internal
            index_l_in_loop        <= index_l_in_loop + ONE_CONTROL;

            // FSM Control
            controller_in_fsm_int  <= INPUT_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_in_fsm_int <= STARTER_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : s_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      S_OUT                     <= ZERO_DATA;

      // Control Outputs
      READY                     <= 1'b0;

      s_out_enable_s_out_driver <= 1'b0;

      // Control Internal
      index_l_s_out_loop        <= ZERO_CONTROL;

    end else begin

      case (controller_s_out_fsm_int)
        STARTER_S_OUT_STATE: begin  // STEP 0
          if (data_in_enable_int == 1'b1) begin
            // Data Internal
            vector_s_out_int         <= function_model_state_convolutional_gate_vector(SIZE_L_IN, SIZE_L_IN, SIZE_L_IN, SIZE_L_IN, SIZE_L_IN, SIZE_L_IN, vector_s_in_int, vector_i_in_int, vector_f_in_int, vector_a_in_int);

            // Control Internal
            index_l_s_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_s_out_fsm_int <= CLEAN_S_OUT_L_STATE;
          end

        end
        CLEAN_S_OUT_L_STATE: begin  // STEP 1
          // Control Outputs
          s_out_enable_s_out_driver <= 1'b0;

          // FSM Control
          controller_s_out_fsm_int  <= OUTPUT_S_OUT_L_STATE;

        end
        OUTPUT_S_OUT_L_STATE: begin  // STEP 2

          if (index_l_s_out_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Data Outputs
            S_OUT                     <= vector_s_out_int[index_l_s_out_loop];

            // Control Outputs
            READY                     <= 1'b1;

            s_out_enable_s_out_driver <= 1'b1;

            // Control Internal
            index_l_s_out_loop        <= ZERO_CONTROL;

            // FSM Control
            controller_s_out_fsm_int  <= STARTER_S_OUT_STATE;
          end else if (index_l_s_out_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Data Outputs
            S_OUT                     <= vector_s_out_int[index_l_s_out_loop];

            // Control Outputs
            s_out_enable_s_out_driver <= 1'b1;

            // Control Internal
            index_l_s_out_loop        <= index_l_s_out_loop + ONE_CONTROL;

            // FSM Control
            controller_s_out_fsm_int  <= CLEAN_S_OUT_L_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_s_out_fsm_int <= STARTER_S_OUT_STATE;
        end
      endcase
    end
  end

endmodule
