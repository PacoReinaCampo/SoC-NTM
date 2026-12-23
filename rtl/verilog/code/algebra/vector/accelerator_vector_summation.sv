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

// Control the vector summation operation through the START and READY handshake.
module accelerator_vector_summation #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the vector summation.
  input      start,
  output reg ready,

  // Enable transfers on the data input length path.
  input data_in_length_enable,
  input data_in_enable,

  // Enable transfers on the data length path.
  output reg data_length_enable,
  output reg data_enable,

  // Transfer strobes for the data output.
  output reg data_out_enable,

  // DATA
  // Number of elements in the input.
  input      [CONTROL_SIZE-1:0] size_in,
  input      [CONTROL_SIZE-1:0] length_in,
  input      [   DATA_SIZE-1:0] data_in,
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
    STATE_INPUT_LENGTH,
    STATE_ENDER,
    STATE_ENDER_LENGTH,
    STATE_CLEAN,
    STATE_SCALAR_ADDER
  } summation_ctrl_fsm_t;

  // Buffer

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  summation_ctrl_fsm_t summation_ctrl_fsm_int = STATE_STARTER;

  // Buffer
  // Local storage for vector internal.
  vector_buffer_t vector_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_loop;
  reg [CONTROL_SIZE-1:0] index_l_loop;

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
  reg [DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  reg [DATA_SIZE-1:0] data_b_in_scalar_float_adder;

  // Result and status from the scalar float adder.
  wire [DATA_SIZE-1:0] data_out_scalar_float_adder;
  wire                 overflow_out_scalar_float_adder;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = summation(DATA_IN)

  // CONTROL
  // Advance the control state for the vector summation.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      data_enable        <= 1'b0;
      data_length_enable <= 1'b0;

      data_out_enable <= 1'b0;

      // Control Internal
      start_scalar_float_adder <= 1'b0;

      operation_scalar_float_adder <= 1'b0;

      index_loop   <= ZERO_CONTROL;
      index_l_loop <= ZERO_CONTROL;

      // Data Internal
      data_a_in_scalar_float_adder <= ZERO_DATA;
      data_b_in_scalar_float_adder <= ZERO_DATA;

    end else begin
      case (summation_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          data_out_enable <= 1'b0;

          if (start == 1'b1) begin
            // Control Outputs
            data_enable        <= 1'b1;
            data_length_enable <= 1'b1;

            // Control Internal
            index_loop   <= ZERO_CONTROL;
            index_l_loop <= ZERO_CONTROL;

            // FSM Control
            summation_ctrl_fsm_int <= STATE_INPUT;
          end else begin
            // Control Outputs
            data_enable        <= 1'b0;
            data_length_enable <= 1'b0;
          end

        end
        STATE_INPUT: begin  // STEP 1

          if ((data_in_enable == 1'b1) && (data_in_length_enable == 1'b1)) begin
            // Data Inputs
            vector_int[index_loop] <= data_in;

            // FSM Control
            summation_ctrl_fsm_int <= STATE_ENDER_LENGTH;
          end

          // Control Outputs
          data_enable        <= 1'b0;
          data_length_enable <= 1'b0;

        end
        STATE_INPUT_LENGTH: begin  // STEP 2

          if (data_in_length_enable == 1'b1) begin
            // Data Inputs
            vector_int[index_loop] <= data_in;

            // FSM Control
            if (index_l_loop == length_in - ONE_CONTROL) begin
              summation_ctrl_fsm_int <= STATE_ENDER;
            end else begin
              summation_ctrl_fsm_int <= STATE_ENDER_LENGTH;
            end
          end

          // Control Outputs
          data_enable        <= 1'b0;
          data_length_enable <= 1'b0;

        end
        STATE_ENDER: begin  // STEP 3

          if ((index_loop == size_in - ONE_CONTROL) && (index_l_loop == length_in - ONE_CONTROL)) begin
            // Control Internal
            index_loop   <= ZERO_CONTROL;
            index_l_loop <= ZERO_CONTROL;

            // FSM Control
            summation_ctrl_fsm_int <= STATE_CLEAN;
          end else if ((index_loop < size_in - ONE_CONTROL) && (index_l_loop == length_in - ONE_CONTROL)) begin
            // Control Outputs
            data_enable        <= 1'b1;
            data_length_enable <= 1'b1;

            // Control Internal
            index_loop   <= index_loop + ONE_CONTROL;
            index_l_loop <= ZERO_CONTROL;

            // FSM Control
            summation_ctrl_fsm_int <= STATE_INPUT;
          end

        end
        STATE_ENDER_LENGTH: begin  // STEP 4

          if (index_l_loop < length_in - ONE_CONTROL) begin
            // Control Outputs
            data_length_enable <= 1'b1;

            // Control Internal
            index_l_loop <= index_l_loop + ONE_CONTROL;

            // FSM Control
            summation_ctrl_fsm_int <= STATE_INPUT_LENGTH;
          end

        end
        STATE_CLEAN: begin  // STEP 5

          // Data Inputs
          data_a_in_scalar_float_adder <= vector_int[index_loop];

          if (index_loop == ZERO_CONTROL && index_l_loop == ZERO_CONTROL) begin
            data_b_in_scalar_float_adder <= ZERO_DATA;
          end else begin
            data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
          end

          // Control Outputs
          data_enable        <= 1'b0;
          data_length_enable <= 1'b0;

          data_out_enable <= 1'b0;

          // Control Internal
          start_scalar_float_adder <= 1'b1;

          operation_scalar_float_adder <= 1'b0;

          // FSM Control
          summation_ctrl_fsm_int <= STATE_SCALAR_ADDER;

        end
        STATE_SCALAR_ADDER: begin  // STEP 7

          if (ready_scalar_float_adder == 1'b1) begin
            if ((index_loop == size_in - ONE_CONTROL)) begin
              // Control Outputs
              ready <= 1'b1;

              // Control Internal
              index_loop <= ZERO_CONTROL;

              // FSM Control
              summation_ctrl_fsm_int <= STATE_STARTER;
            end else if ((index_loop < size_in - ONE_CONTROL)) begin
              // Control Internal
              index_loop <= index_loop + ONE_CONTROL;

              // FSM Control
              summation_ctrl_fsm_int <= STATE_CLEAN;
            end

            // Data Outputs
            data_out <= data_out_scalar_float_adder;

            // Control Outputs
            data_out_enable <= 1'b1;
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          summation_ctrl_fsm_int <= STATE_STARTER;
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

    .data_out    (data_out_scalar_float_adder),
    .overflow_out(overflow_out_scalar_float_adder)
  );

endmodule
