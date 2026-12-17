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

module model_hidden_gate_vector #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input S_IN_ENABLE,
  input O_IN_ENABLE,

  output reg S_OUT_ENABLE,
  output reg O_OUT_ENABLE,

  output reg H_OUT_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_L_IN,

  input [DATA_SIZE-1:0] S_IN,
  input [DATA_SIZE-1:0] O_IN,

  output reg [DATA_SIZE-1:0] H_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_lstm_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // S_IN [L]
  // O_IN [L]

  // Outputs:
  // H_OUT [L]

  // States:
  // INPUT_S_STATE, CLEAN_IN_S_STATE
  // INPUT_O_STATE, CLEAN_IN_O_STATE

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
    STARTER_H_OUT_STATE,
    CLEAN_H_OUT_L_STATE,
    OUTPUT_H_OUT_L_STATE
  } controller_h_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_in_fsm                       controller_in_fsm_int = STARTER_STATE;

  controller_h_out_fsm                    controller_h_out_fsm_int = STARTER_H_OUT_STATE;

  // Buffer
  vector_buffer                           vector_s_in_int;
  vector_buffer                           vector_o_in_int;

  vector_buffer                           vector_h_out_int;

  // Control Internal
  reg                  [CONTROL_SIZE-1:0] index_l_in_loop;

  reg                  [CONTROL_SIZE-1:0] index_l_h_out_loop;

  reg                                     data_s_in_enable_int;
  reg                                     data_o_in_enable_int;

  reg                                     data_in_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // h(t;l) = o(t;l) o tanh(s(t;l))

  // h(t=0;l) = 0; h(t;l=0) = 0

  // CONTROL
  always @(posedge CLK or negedge RST) begin : in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      S_OUT_ENABLE         <= 1'b0;
      O_OUT_ENABLE         <= 1'b0;

      // Control Internal
      index_l_in_loop      <= ZERO_CONTROL;

      data_s_in_enable_int <= 1'b0;
      data_o_in_enable_int <= 1'b0;

      data_in_enable_int   <= 1'b0;

    end else begin

      case (controller_in_fsm_int)
        STARTER_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            S_OUT_ENABLE          <= 1'b1;
            O_OUT_ENABLE          <= 1'b1;

            // Control Internal
            index_l_in_loop       <= ZERO_CONTROL;

            data_s_in_enable_int  <= 1'b0;
            data_o_in_enable_int  <= 1'b0;

            data_in_enable_int    <= 1'b0;

            // FSM Control
            controller_in_fsm_int <= INPUT_STATE;
          end else begin
            // Control Outputs
            S_OUT_ENABLE <= 1'b0;
            O_OUT_ENABLE <= 1'b0;
          end

        end
        INPUT_STATE: begin  // STEP 1 s,o

          if (S_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_s_in_int[index_l_in_loop] <= S_IN;

            // Control Internal
            data_s_in_enable_int             <= 1'b1;
          end

          if (O_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_o_in_int[index_l_in_loop] <= O_IN;

            // Control Internal
            data_o_in_enable_int             <= 1'b1;
          end

          // Control Outputs
          S_OUT_ENABLE <= 1'b0;
          O_OUT_ENABLE <= 1'b0;

          if (data_s_in_enable_int == 1'b1 && data_o_in_enable_int == 1'b1) begin
            // Control Internal
            data_s_in_enable_int  <= 1'b0;
            data_o_in_enable_int  <= 1'b0;

            // FSM Control
            controller_in_fsm_int <= CLEAN_STATE;
          end

        end
        CLEAN_STATE: begin  // STEP 2

          if (index_l_in_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            S_OUT_ENABLE          <= 1'b1;
            O_OUT_ENABLE          <= 1'b1;

            // Control Internal
            index_l_in_loop       <= ZERO_CONTROL;

            data_in_enable_int    <= 1'b1;

            // FSM Control
            controller_in_fsm_int <= STARTER_STATE;
          end else if (index_l_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            S_OUT_ENABLE          <= 1'b1;
            O_OUT_ENABLE          <= 1'b1;

            // Control Internal
            index_l_in_loop       <= index_l_in_loop + ONE_CONTROL;

            // FSM Control
            controller_in_fsm_int <= INPUT_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_in_fsm_int <= STARTER_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : h_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      H_OUT              <= ZERO_DATA;

      // Control Outputs
      READY              <= 1'b0;

      H_OUT_ENABLE       <= 1'b0;

      // Control Internal
      index_l_h_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_h_out_fsm_int)
        STARTER_H_OUT_STATE: begin  // STEP 0
          if (data_in_enable_int == 1'b1) begin
            // Data Internal
            vector_h_out_int         <= function_model_hidden_convolutional_gate_vector(SIZE_L_IN, SIZE_L_IN, SIZE_L_IN, SIZE_L_IN, SIZE_L_IN, SIZE_L_IN, vector_s_in_int, vector_o_in_int);

            // Control Internal
            index_l_h_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= CLEAN_H_OUT_L_STATE;
          end

        end
        CLEAN_H_OUT_L_STATE: begin  // STEP 1
          // Control Outputs
          H_OUT_ENABLE             <= 1'b0;

          // FSM Control
          controller_h_out_fsm_int <= OUTPUT_H_OUT_L_STATE;

        end
        OUTPUT_H_OUT_L_STATE: begin  // STEP 2

          if (index_l_h_out_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Data Outputs
            H_OUT                    <= vector_h_out_int[index_l_h_out_loop];

            // Control Outputs
            READY                    <= 1'b1;

            H_OUT_ENABLE             <= 1'b1;

            // Control Internal
            index_l_h_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STARTER_H_OUT_STATE;
          end else if (index_l_h_out_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Data Outputs
            H_OUT                    <= vector_h_out_int[index_l_h_out_loop];

            // Control Outputs
            H_OUT_ENABLE             <= 1'b1;

            // Control Internal
            index_l_h_out_loop       <= index_l_h_out_loop + ONE_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= CLEAN_H_OUT_L_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_h_out_fsm_int <= STARTER_H_OUT_STATE;
        end
      endcase
    end
  end

endmodule
