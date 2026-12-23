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

// Control the state gate vector operation through the START and READY handshake.
module model_state_gate_vector #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the state gate vector.
  input      start,
  output reg ready,

  // Transfer strobes for the I input.
  input i_in_enable,
  input f_in_enable,
  input a_in_enable,

  // Transfer strobes for the I output.
  output reg i_out_enable,
  output reg f_out_enable,
  output reg a_out_enable,

  // Transfer strobes for the S input.
  input s_in_enable,

  // Transfer strobes for the S output.
  output wire s_out_enable,

  // DATA
  // Size of dimension L.
  input [CONTROL_SIZE-1:0] size_l_in,

  // Input data for the S channel.
  input [DATA_SIZE-1:0] s_in,
  input [DATA_SIZE-1:0] i_in,
  input [DATA_SIZE-1:0] f_in,
  input [DATA_SIZE-1:0] a_in,

  // Output data for the S channel.
  output reg [DATA_SIZE-1:0] s_out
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
    STATE_STARTER,
    STATE_INPUT,
    STATE_CLEAN
  } controller_in_fsm_t;

  // Legal phases of the controller s output sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_S_OUT,
    STATE_CLEAN_S_OUT_L,
    STATE_OUTPUT_S_OUT_L
  } controller_s_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_in_fsm_t controller_in_fsm_int = STATE_STARTER;

  // Current phase of the controller s output.
  controller_s_out_fsm_t controller_s_out_fsm_int = STATE_STARTER_S_OUT;

  // Buffer
  // Buffer the vector S input for the current operation.
  vector_buffer_t vector_s_in_int;
  vector_buffer_t vector_i_in_int;
  vector_buffer_t vector_f_in_int;
  vector_buffer_t vector_a_in_int;

  // Buffer the vector S output for the current operation.
  vector_buffer_t vector_s_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_l_in_loop;

  // Position counters for l s output loop.
  reg [CONTROL_SIZE-1:0] index_l_s_out_loop;

  // Enable transfers on the data s in path.
  reg data_s_in_enable_int;
  reg data_i_in_enable_int;
  reg data_f_in_enable_int;
  reg data_a_in_enable_int;

  // Transfer strobes for the data input.
  reg data_in_enable_int;

  // Input requests and output strobes share the same port.
  reg s_out_enable_in_driver;
  reg s_out_enable_s_out_driver;
  assign s_out_enable = s_out_enable_in_driver || s_out_enable_s_out_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)

  // s(t=0;l) = 0

  // CONTROL
  // Sequence the in state machine.
  always @(posedge clk or negedge rst) begin : p_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      s_out_enable_in_driver <= 1'b0;
      i_out_enable           <= 1'b0;
      f_out_enable           <= 1'b0;
      a_out_enable           <= 1'b0;

      // Control Internal
      index_l_in_loop <= ZERO_CONTROL;

      data_s_in_enable_int <= 1'b0;
      data_i_in_enable_int <= 1'b0;
      data_f_in_enable_int <= 1'b0;
      data_a_in_enable_int <= 1'b0;

      data_in_enable_int <= 1'b0;

    end else begin

      case (controller_in_fsm_int)
        STATE_STARTER: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            s_out_enable_in_driver <= 1'b1;
            i_out_enable           <= 1'b1;
            f_out_enable           <= 1'b1;
            a_out_enable           <= 1'b1;

            // Control Internal
            index_l_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= 1'b0;
            data_i_in_enable_int <= 1'b0;
            data_f_in_enable_int <= 1'b0;
            data_a_in_enable_int <= 1'b0;

            data_in_enable_int <= 1'b0;

            // FSM Control
            controller_in_fsm_int <= STATE_INPUT;
          end else begin
            // Control Outputs
            s_out_enable_in_driver <= 1'b0;
            i_out_enable           <= 1'b0;
            f_out_enable           <= 1'b0;
            a_out_enable           <= 1'b0;
          end

        end
        STATE_INPUT: begin  // STEP 1 i,f,a

          if (s_in_enable == 1'b1) begin
            // Data Inputs
            vector_s_in_int[index_l_in_loop] <= s_in;

            // Control Internal
            data_s_in_enable_int <= 1'b1;
          end

          if (i_in_enable == 1'b1) begin
            // Data Inputs
            vector_i_in_int[index_l_in_loop] <= i_in;

            // Control Internal
            data_i_in_enable_int <= 1'b1;
          end

          if (f_in_enable == 1'b1) begin
            // Data Inputs
            vector_f_in_int[index_l_in_loop] <= f_in;

            // Control Internal
            data_f_in_enable_int <= 1'b1;
          end

          if (a_in_enable == 1'b1) begin
            // Data Inputs
            vector_a_in_int[index_l_in_loop] <= a_in;

            // Control Internal
            data_a_in_enable_int <= 1'b1;
          end

          // Control Outputs
          s_out_enable_in_driver <= 1'b0;
          i_out_enable           <= 1'b0;
          f_out_enable           <= 1'b0;
          a_out_enable           <= 1'b0;

          if (data_s_in_enable_int == 1'b1 && data_i_in_enable_int == 1'b1 && data_f_in_enable_int == 1'b1 &&
              data_a_in_enable_int == 1'b1) begin
            // Control Internal
            data_s_in_enable_int <= 1'b0;
            data_i_in_enable_int <= 1'b0;
            data_f_in_enable_int <= 1'b0;
            data_a_in_enable_int <= 1'b0;

            // FSM Control
            controller_in_fsm_int <= STATE_CLEAN;
          end

        end
        STATE_CLEAN: begin  // STEP 2

          if (index_l_in_loop == size_l_in - ONE_CONTROL) begin
            // Control Outputs
            s_out_enable_in_driver <= 1'b1;
            i_out_enable           <= 1'b1;
            f_out_enable           <= 1'b1;
            a_out_enable           <= 1'b1;

            // Control Internal
            index_l_in_loop <= ZERO_CONTROL;

            data_in_enable_int <= 1'b1;

            // FSM Control
            controller_in_fsm_int <= STATE_STARTER;
          end else if (index_l_in_loop < size_l_in - ONE_CONTROL) begin
            // Control Outputs
            i_out_enable           <= 1'b1;
            s_out_enable_in_driver <= 1'b1;
            f_out_enable           <= 1'b1;
            a_out_enable           <= 1'b1;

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

  // Sequence the s output state machine.
  always @(posedge clk or negedge rst) begin : p_s_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      s_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      s_out_enable_s_out_driver <= 1'b0;

      // Control Internal
      index_l_s_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_s_out_fsm_int)
        STATE_STARTER_S_OUT: begin  // STEP 0
          if (data_in_enable_int == 1'b1) begin
            // Data Internal
            vector_s_out_int <= function_model_state_convolutional_gate_vector(
              size_l_in,
              size_l_in,
              size_l_in,
              size_l_in,
              size_l_in,
              size_l_in,
              vector_s_in_int,
              vector_i_in_int,
              vector_f_in_int,
              vector_a_in_int
            );

            // Control Internal
            index_l_s_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_s_out_fsm_int <= STATE_CLEAN_S_OUT_L;
          end

        end
        STATE_CLEAN_S_OUT_L: begin  // STEP 1
          // Control Outputs
          s_out_enable_s_out_driver <= 1'b0;

          // FSM Control
          controller_s_out_fsm_int <= STATE_OUTPUT_S_OUT_L;

        end
        STATE_OUTPUT_S_OUT_L: begin  // STEP 2

          if (index_l_s_out_loop == size_l_in - ONE_CONTROL) begin
            // Data Outputs
            s_out <= vector_s_out_int[index_l_s_out_loop];

            // Control Outputs
            ready <= 1'b1;

            s_out_enable_s_out_driver <= 1'b1;

            // Control Internal
            index_l_s_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_s_out_fsm_int <= STATE_STARTER_S_OUT;
          end else if (index_l_s_out_loop < size_l_in - ONE_CONTROL) begin
            // Data Outputs
            s_out <= vector_s_out_int[index_l_s_out_loop];

            // Control Outputs
            s_out_enable_s_out_driver <= 1'b1;

            // Control Internal
            index_l_s_out_loop <= index_l_s_out_loop + ONE_CONTROL;

            // FSM Control
            controller_s_out_fsm_int <= STATE_CLEAN_S_OUT_L;
          end

        end
        default: begin
          // FSM Control
          controller_s_out_fsm_int <= STATE_STARTER_S_OUT;
        end
      endcase
    end
  end

endmodule
