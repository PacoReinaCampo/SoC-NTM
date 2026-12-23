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

// Control the vector cosine similarity operation through the START and READY handshake.
module accelerator_vector_cosine_similarity #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the vector cosine similarity.
  input      start,
  output reg ready,

  // Transfer strobes for the operand A input.
  input data_a_in_enable,
  input data_b_in_enable,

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

  // Legal phases of the cosine similarity control sequence.
  typedef enum logic [1:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_SCALAR_MULTIPLIER,
    STATE_SCALAR_ADDER
  } cosine_similarity_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  cosine_similarity_ctrl_fsm_t cosine_similarity_ctrl_fsm_int = STATE_STARTER;

  // Data Internal
  reg [CONTROL_SIZE-1:0] index_loop;

  // Input operands for the cosine similarity internal.
  reg data_a_in_cosine_similarity_int;
  reg data_b_in_cosine_similarity_int;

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
  // Advance the control state for the vector cosine similarity.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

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

      data_a_in_cosine_similarity_int <= 1'b0;
      data_b_in_cosine_similarity_int <= 1'b0;

      index_loop <= ZERO_CONTROL;

      // Data Internal
      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;

    end else begin
      case (cosine_similarity_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          data_out_enable <= 1'b0;

          if (start == 1'b1) begin
            // Control Internal
            index_loop <= ZERO_CONTROL;

            // FSM Control
            cosine_similarity_ctrl_fsm_int <= STATE_INPUT;
          end

        end
        STATE_INPUT: begin  // STEP 1

          if (data_a_in_enable == 1'b1) begin
            // Data Inputs
            data_a_in_scalar_float_multiplier <= data_a_in;

            // Control Internal
            data_a_in_cosine_similarity_int <= 1'b1;
          end

          if (data_b_in_enable == 1'b1) begin
            // Data Inputs
            data_b_in_scalar_float_multiplier <= data_b_in;

            // Control Internal
            data_b_in_cosine_similarity_int <= 1'b1;
          end

          if (data_a_in_cosine_similarity_int == 1'b1 && data_b_in_cosine_similarity_int == 1'b1) begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b1;

            data_a_in_cosine_similarity_int <= 1'b0;
            data_b_in_cosine_similarity_int <= 1'b0;

            // FSM Control
            cosine_similarity_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER;
          end

          // Control Outputs
          data_out_enable <= 1'b0;

        end
        STATE_SCALAR_MULTIPLIER: begin  // STEP 3

          if (ready_scalar_float_multiplier == 1'b1) begin
            // Control Internal
            start_scalar_float_adder <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (index_loop == ZERO_CONTROL) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            cosine_similarity_ctrl_fsm_int <= STATE_SCALAR_ADDER;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;

            data_a_in_cosine_similarity_int <= 1'b0;
            data_b_in_cosine_similarity_int <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER: begin  // STEP 2

          if (ready_scalar_float_adder == 1'b1) begin
            if (index_loop == length_in - ONE_CONTROL) begin
              // Data Outputs
              data_out <= data_out_scalar_float_adder;

              // Control Outputs
              ready <= 1'b1;

              // Control Internal
              index_loop <= ZERO_CONTROL;

              // FSM Control
              cosine_similarity_ctrl_fsm_int <= STATE_STARTER;
            end else begin
              // Control Internal
              index_loop <= index_loop + ONE_CONTROL;

              // FSM Control
              cosine_similarity_ctrl_fsm_int <= STATE_INPUT;
            end

            // Control Outputs
            data_out_enable <= 1'b1;
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          cosine_similarity_ctrl_fsm_int <= STATE_STARTER;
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
