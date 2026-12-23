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

// Control the hidden gate vector operation through the START and READY handshake.
module model_hidden_gate_vector #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the hidden gate vector.
  input      start,
  output reg ready,

  // Transfer strobes for the S input.
  input s_in_enable,
  input o_in_enable,

  // Transfer strobes for the S output.
  output reg s_out_enable,
  output reg o_out_enable,

  // Transfer strobes for the H output.
  output reg h_out_enable,

  // DATA
  // Size of dimension L.
  input [CONTROL_SIZE-1:0] size_l_in,

  // Input data for the S channel.
  input [DATA_SIZE-1:0] s_in,
  input [DATA_SIZE-1:0] o_in,

  // Output data for the H channel.
  output reg [DATA_SIZE-1:0] h_out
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
    STATE_STARTER,
    STATE_INPUT,
    STATE_CLEAN
  } controller_in_fsm_t;

  // Legal phases of the controller h output sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_H_OUT,
    STATE_CLEAN_H_OUT_L,
    STATE_OUTPUT_H_OUT_L
  } controller_h_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_in_fsm_t controller_in_fsm_int = STATE_STARTER;

  // Current phase of the controller h output.
  controller_h_out_fsm_t controller_h_out_fsm_int = STATE_STARTER_H_OUT;

  // Buffer
  // Buffer the vector S input for the current operation.
  vector_buffer_t vector_s_in_int;
  vector_buffer_t vector_o_in_int;

  // Buffer the vector H output for the current operation.
  vector_buffer_t vector_h_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_l_in_loop;

  // Position counters for l h output loop.
  reg [CONTROL_SIZE-1:0] index_l_h_out_loop;

  // Enable transfers on the data s in path.
  reg data_s_in_enable_int;
  reg data_o_in_enable_int;

  // Transfer strobes for the data input.
  reg data_in_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // h(t;l) = o(t;l) o tanh(s(t;l))

  // h(t=0;l) = 0; h(t;l=0) = 0

  // CONTROL
  // Sequence the in state machine.
  always @(posedge clk or negedge rst) begin : p_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      s_out_enable <= 1'b0;
      o_out_enable <= 1'b0;

      // Control Internal
      index_l_in_loop <= ZERO_CONTROL;

      data_s_in_enable_int <= 1'b0;
      data_o_in_enable_int <= 1'b0;

      data_in_enable_int <= 1'b0;

    end else begin

      case (controller_in_fsm_int)
        STATE_STARTER: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            s_out_enable <= 1'b1;
            o_out_enable <= 1'b1;

            // Control Internal
            index_l_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= 1'b0;
            data_o_in_enable_int <= 1'b0;

            data_in_enable_int <= 1'b0;

            // FSM Control
            controller_in_fsm_int <= STATE_INPUT;
          end else begin
            // Control Outputs
            s_out_enable <= 1'b0;
            o_out_enable <= 1'b0;
          end

        end
        STATE_INPUT: begin  // STEP 1 s,o

          if (s_in_enable == 1'b1) begin
            // Data Inputs
            vector_s_in_int[index_l_in_loop] <= s_in;

            // Control Internal
            data_s_in_enable_int <= 1'b1;
          end

          if (o_in_enable == 1'b1) begin
            // Data Inputs
            vector_o_in_int[index_l_in_loop] <= o_in;

            // Control Internal
            data_o_in_enable_int <= 1'b1;
          end

          // Control Outputs
          s_out_enable <= 1'b0;
          o_out_enable <= 1'b0;

          if (data_s_in_enable_int == 1'b1 && data_o_in_enable_int == 1'b1) begin
            // Control Internal
            data_s_in_enable_int <= 1'b0;
            data_o_in_enable_int <= 1'b0;

            // FSM Control
            controller_in_fsm_int <= STATE_CLEAN;
          end

        end
        STATE_CLEAN: begin  // STEP 2

          if (index_l_in_loop == size_l_in - ONE_CONTROL) begin
            // Control Outputs
            s_out_enable <= 1'b1;
            o_out_enable <= 1'b1;

            // Control Internal
            index_l_in_loop <= ZERO_CONTROL;

            data_in_enable_int <= 1'b1;

            // FSM Control
            controller_in_fsm_int <= STATE_STARTER;
          end else if (index_l_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            s_out_enable <= 1'b1;
            o_out_enable <= 1'b1;

            // Control Internal
            index_l_in_loop <= index_l_in_loop + ONE_CONTROL;

            // FSM Control
            controller_in_fsm_int <= STATE_INPUT;
          end

        end
        default: begin
          // FSM Control
          controller_in_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

  // Sequence the h output state machine.
  always @(posedge clk or negedge rst) begin : p_h_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      h_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      h_out_enable <= 1'b0;

      // Control Internal
      index_l_h_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_h_out_fsm_int)
        STATE_STARTER_H_OUT: begin  // STEP 0
          if (data_in_enable_int == 1'b1) begin
            // Data Internal
            vector_h_out_int <= function_model_hidden_convolutional_gate_vector(
              size_l_in, size_l_in, size_l_in, size_l_in, size_l_in, size_l_in, vector_s_in_int, vector_o_in_int
            );

            // Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end

        end
        STATE_CLEAN_H_OUT_L: begin  // STEP 1
          // Control Outputs
          h_out_enable <= 1'b0;

          // FSM Control
          controller_h_out_fsm_int <= STATE_OUTPUT_H_OUT_L;

        end
        STATE_OUTPUT_H_OUT_L: begin  // STEP 2

          if (index_l_h_out_loop == size_l_in - ONE_CONTROL) begin
            // Data Outputs
            h_out <= vector_h_out_int[index_l_h_out_loop];

            // Control Outputs
            ready <= 1'b1;

            h_out_enable <= 1'b1;

            // Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STATE_STARTER_H_OUT;
          end else if (index_l_h_out_loop < size_l_in - ONE_CONTROL) begin
            // Data Outputs
            h_out <= vector_h_out_int[index_l_h_out_loop];

            // Control Outputs
            h_out_enable <= 1'b1;

            // Control Internal
            index_l_h_out_loop <= index_l_h_out_loop + ONE_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end

        end
        default: begin
          // FSM Control
          controller_h_out_fsm_int <= STATE_STARTER_H_OUT;
        end
      endcase
    end
  end

endmodule
