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

// Control the vector convolution operation through the START and READY handshake.
module accelerator_vector_convolution #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the vector convolution.
  input      start,
  output reg ready,

  // Transfer strobes for the operand A input.
  input data_a_in_enable,
  input data_b_in_enable,

  // Enable transfers on the data path.
  output reg data_enable,

  // Transfer strobes for the data output.
  output reg data_out_enable,

  // DATA
  // Length of the input sequence.
  input      [CONTROL_SIZE-1:0] length_in,
  input      [   DATA_SIZE-1:0] data_a_in,
  input      [   DATA_SIZE-1:0] data_b_in,
  output reg [   DATA_SIZE-1:0] data_out
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_ENDER,
    STATE_CLEAN,
    STATE_SCALAR_MULTIPLIER,
    STATE_SCALAR_ADDER
  } convolution_ctrl_fsm_t;

  // Buffer

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  convolution_ctrl_fsm_t convolution_ctrl_fsm_int = STATE_STARTER;

  // Buffer
  // Working values for vector a internal.
  vector_buffer_t vector_a_int;
  vector_buffer_t vector_b_int;

  // Data Internal
  reg [CONTROL_SIZE-1:0] index_i_loop;
  reg [CONTROL_SIZE-1:0] index_m_loop;

  // Input operands for the convolution internal.
  reg data_a_in_convolution_int;
  reg data_b_in_convolution_int;

  // SCALAR ADDER
  // CONTROL
  // Request a new operation from the scalar float adder.
  reg  start_scalar_float_adder;
  // Completion indication from the scalar float adder.
  wire ready_scalar_float_adder;

  // Operation selector for the scalar float adder.
  reg operation_scalar_float_adder;

  // DATA
  // Input operands for the scalar float adder.
  reg  [DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  reg  [DATA_SIZE-1:0] data_b_in_scalar_float_adder;
  // Result from the scalar float adder.
  wire [DATA_SIZE-1:0] data_out_scalar_float_adder;

  // SCALAR MULTIPLIER
  // CONTROL
  // Request a new operation from the scalar float multiplier.
  reg  start_scalar_float_multiplier;
  // Completion indication from the scalar float multiplier.
  wire ready_scalar_float_multiplier;

  // DATA
  // Input operands for the scalar float multiplier.
  reg  [DATA_SIZE-1:0] data_a_in_scalar_float_multiplier;
  reg  [DATA_SIZE-1:0] data_b_in_scalar_float_multiplier;
  // Result from the scalar float multiplier.
  wire [DATA_SIZE-1:0] data_out_scalar_float_multiplier;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = DATA_A_IN · DATA_B_IN

  // CONTROL
  // Advance the control state for the vector convolution.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      data_enable <= 1'b0;

      data_out_enable <= 1'b0;

      // Data Internal
      data_a_in_scalar_float_adder <= ZERO_DATA;
      data_b_in_scalar_float_adder <= ZERO_DATA;

      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;

      // Control Internal
      start_scalar_float_adder      <= 1'b0;
      start_scalar_float_multiplier <= 1'b0;

      operation_scalar_float_adder <= 1'b0;

      data_a_in_convolution_int <= 1'b0;
      data_b_in_convolution_int <= 1'b0;

      index_i_loop <= ZERO_CONTROL;
      index_m_loop <= ZERO_CONTROL;

      // Data Internal
      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;

    end else begin
      case (convolution_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          data_enable <= 1'b0;

          data_out_enable <= 1'b0;

          if (start == 1'b1) begin
            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_m_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT;
          end

        end
        STATE_INPUT: begin  // STEP 1

          if (data_a_in_enable == 1'b1) begin
            // Data Inputs
            vector_a_int[index_i_loop] <= data_a_in;

            // Control Internal
            data_a_in_convolution_int <= 1'b1;
          end

          if (data_b_in_enable == 1'b1) begin
            // Data Inputs
            vector_b_int[index_i_loop] <= data_b_in;

            // Control Internal
            data_b_in_convolution_int <= 1'b1;
          end

          if (data_a_in_convolution_int == 1'b1 && data_b_in_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_convolution_int <= 1'b0;
            data_b_in_convolution_int <= 1'b0;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_ENDER;
          end

          // Control Outputs
          data_enable <= 1'b0;

        end
        STATE_ENDER: begin  // STEP 2

          if (index_i_loop == length_in - ONE_CONTROL) begin
            // Control Internal
            index_i_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN;
          end else begin
            // Control Internal
            index_i_loop <= index_i_loop + ONE_CONTROL;

            // Control Outputs
            data_enable <= 1'b1;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT;
          end

          // Data Outputs
          data_out <= ZERO_DATA;

        end
        STATE_CLEAN: begin  // STEP 3

          // Control Outputs
          data_enable <= 1'b0;

          data_out_enable <= 1'b0;

          // Data Internal
          data_a_in_scalar_float_multiplier <= vector_a_int[index_m_loop];
          data_b_in_scalar_float_multiplier <= vector_b_int[index_i_loop-index_m_loop];

          // Control Internal
          start_scalar_float_multiplier <= 1'b1;

          // FSM Control
          convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER;

        end
        STATE_SCALAR_MULTIPLIER: begin  // STEP 4

          if (ready_scalar_float_multiplier == 1'b1) begin
            // Control Internal
            start_scalar_float_adder <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (index_m_loop == ZERO_CONTROL) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_SCALAR_ADDER;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER: begin  // STEP 5

          if (ready_scalar_float_adder == 1'b1) begin
            if (index_i_loop == length_in - ONE_CONTROL) begin
              if (index_m_loop == index_i_loop) begin
                // Data Outputs
                data_out <= data_out_scalar_float_adder;

                // Control Outputs
                data_out_enable <= 1'b1;

                ready <= 1'b1;

                // Control Internal
                index_i_loop <= ZERO_CONTROL;
                index_m_loop <= ZERO_CONTROL;

                // FSM Control
                convolution_ctrl_fsm_int <= STATE_STARTER;
              end else begin
                // Control Internal
                index_m_loop <= index_m_loop + ONE_CONTROL;

                // FSM Control
                convolution_ctrl_fsm_int <= STATE_CLEAN;
              end
            end else begin
              if (index_m_loop == index_i_loop) begin
                // Data Outputs
                data_out <= data_out_scalar_float_adder;

                // Control Outputs
                data_out_enable <= 1'b1;

                // Control Internal
                index_i_loop <= index_i_loop + ONE_CONTROL;
                index_m_loop <= ZERO_CONTROL;
              end else begin
                // Control Internal
                index_m_loop <= index_m_loop + ONE_CONTROL;
              end

              // FSM Control
              convolution_ctrl_fsm_int <= STATE_CLEAN;
            end
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          convolution_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

  // SCALAR ADDER
  accelerator_scalar_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_float_adder),
    .ready(ready_scalar_float_adder),

    .operation(operation_scalar_float_adder),

    // DATA
    .data_a_in(data_a_in_scalar_float_adder),
    .data_b_in(data_b_in_scalar_float_adder),
    .data_out (data_out_scalar_float_adder)
  );

  // SCALAR MULTIPLIER
  accelerator_scalar_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_multiplier (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_float_multiplier),
    .ready(ready_scalar_float_multiplier),

    // DATA
    .data_a_in(data_a_in_scalar_float_multiplier),
    .data_b_in(data_b_in_scalar_float_multiplier),
    .data_out (data_out_scalar_float_multiplier)
  );

endmodule
