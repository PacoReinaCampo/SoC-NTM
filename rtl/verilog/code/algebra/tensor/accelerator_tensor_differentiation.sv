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

// Control the tensor differentiation operation through the START and READY handshake.
module accelerator_tensor_differentiation #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the tensor differentiation.
  input      start,
  output reg ready,

  // Interface value for control.
  input [1:0] control,

  // Transfer strobes for the data input.
  input data_in_i_enable,
  input data_in_j_enable,
  input data_in_k_enable,

  // Enable transfers on the data i path.
  output reg data_i_enable,
  output reg data_j_enable,
  output reg data_k_enable,

  // Transfer strobes for the data output.
  output reg data_out_i_enable,
  output reg data_out_j_enable,
  output reg data_out_k_enable,

  // DATA
  // Dimension limits for the tensor differentiation.
  input      [CONTROL_SIZE-1:0] size_i_in,
  input      [CONTROL_SIZE-1:0] size_j_in,
  input      [CONTROL_SIZE-1:0] size_k_in,
  input      [   DATA_SIZE-1:0] length_i_in,
  input      [   DATA_SIZE-1:0] length_j_in,
  input      [   DATA_SIZE-1:0] length_k_in,
  input      [   DATA_SIZE-1:0] data_in,
  output reg [   DATA_SIZE-1:0] data_out
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [3:0] {
    STATE_STARTER,
    STATE_INPUT_I,
    STATE_INPUT_J,
    STATE_INPUT_K,
    STATE_ENDER_I,
    STATE_ENDER_J,
    STATE_ENDER_K,
    STATE_CLEAN_I,
    STATE_CLEAN_J,
    STATE_CLEAN_K,
    STATE_SCALAR_ADDER_I,
    STATE_SCALAR_ADDER_J,
    STATE_SCALAR_ADDER_K,
    STATE_SCALAR_DIVIDER_I,
    STATE_SCALAR_DIVIDER_J,
    STATE_SCALAR_DIVIDER_K
  } differentiation_ctrl_fsm_t;

  // Buffer

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  differentiation_ctrl_fsm_t differentiation_ctrl_fsm_int = STATE_STARTER;

  // Buffer
  // Local storage for tensor internal.
  tensor_buffer_t tensor_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_i_loop;
  reg [CONTROL_SIZE-1:0] index_j_loop;
  reg [CONTROL_SIZE-1:0] index_k_loop;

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

  // SCALAR DIVIDER
  // CONTROL
  // Request a new operation from the scalar float divider.
  reg  start_scalar_float_divider;
  // Completion indication from the scalar float divider.
  wire ready_scalar_float_divider;

  // DATA
  // Input operands for the scalar float divider.
  reg [DATA_SIZE-1:0] data_a_in_scalar_float_divider;
  reg [DATA_SIZE-1:0] data_b_in_scalar_float_divider;

  // Result and status from the scalar float divider.
  wire [DATA_SIZE-1:0] data_out_scalar_float_divider;
  wire                 overflow_out_scalar_float_divider;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = differentiation(DATA_IN)

  // CONTROL
  // Advance the control state for the tensor differentiation.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // FSM Control
      differentiation_ctrl_fsm_int <= STATE_STARTER;

      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      data_i_enable <= 1'b0;
      data_j_enable <= 1'b0;
      data_k_enable <= 1'b0;

      data_out_i_enable <= 1'b0;
      data_out_j_enable <= 1'b0;
      data_out_k_enable <= 1'b0;

      // Control Internal
      start_scalar_float_adder   <= 1'b0;
      start_scalar_float_divider <= 1'b0;

      operation_scalar_float_adder <= 1'b0;

      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;
      index_k_loop <= ZERO_CONTROL;

      // Data Internal
      data_a_in_scalar_float_adder <= ZERO_DATA;
      data_b_in_scalar_float_adder <= ZERO_DATA;

      data_a_in_scalar_float_divider <= ZERO_DATA;
      data_b_in_scalar_float_divider <= ZERO_DATA;

    end else begin
      case (differentiation_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;
          data_out_k_enable <= 1'b0;

          if (start == 1'b1) begin
            // Control Outputs
            data_i_enable <= 1'b1;
            data_j_enable <= 1'b1;
            data_k_enable <= 1'b1;

            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_INPUT_I;
          end else begin
            // Control Outputs
            data_i_enable <= 1'b0;
            data_j_enable <= 1'b0;
            data_k_enable <= 1'b0;
          end

        end
        STATE_INPUT_I, STATE_INPUT_J, STATE_INPUT_K: begin

          if (((differentiation_ctrl_fsm_int == STATE_INPUT_J) || (differentiation_ctrl_fsm_int == STATE_INPUT_K) ||
               (data_in_i_enable == 1'b1)) && ((differentiation_ctrl_fsm_int == STATE_INPUT_K) ||
                                               (data_in_j_enable == 1'b1)) && (data_in_k_enable == 1'b1)) begin
            // Data Inputs
            tensor_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= data_in;

            // FSM Control
            if ((index_j_loop == size_j_in - ONE_CONTROL) && (index_k_loop == size_k_in - ONE_CONTROL)) begin
              differentiation_ctrl_fsm_int <= STATE_ENDER_I;
            end else if (index_k_loop == size_k_in - ONE_CONTROL) begin
              differentiation_ctrl_fsm_int <= STATE_ENDER_J;
            end else begin
              differentiation_ctrl_fsm_int <= STATE_ENDER_K;
            end
          end

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;
          data_k_enable <= 1'b0;

        end
        STATE_ENDER_I: begin  // STEP 4

          if ((index_i_loop == size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL) &&
              (index_k_loop == size_k_in - ONE_CONTROL)) begin
            // Data Outputs
            data_out <= tensor_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];

            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_CLEAN_I;
          end else if ((index_i_loop < size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL) &&
                       (index_k_loop == size_k_in - ONE_CONTROL)) begin
            // Data Outputs
            data_out <= tensor_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];

            // Control Outputs
            data_i_enable <= 1'b1;
            data_j_enable <= 1'b1;
            data_k_enable <= 1'b1;

            // Control Internal
            index_i_loop <= index_i_loop + ONE_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_INPUT_I;
          end

        end
        STATE_ENDER_J: begin  // STEP 5

          if ((index_j_loop < size_j_in - ONE_CONTROL) && (index_k_loop == size_k_in - ONE_CONTROL)) begin
            // Data Outputs
            data_out <= tensor_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];

            // Control Outputs
            data_j_enable <= 1'b1;
            data_k_enable <= 1'b1;

            // Control Internal
            index_j_loop <= index_j_loop + ONE_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_INPUT_J;
          end

        end
        STATE_ENDER_K: begin  // STEP 6

          if (index_k_loop < size_k_in - ONE_CONTROL) begin
            // Data Outputs
            data_out <= tensor_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];

            // Control Outputs
            data_k_enable <= 1'b1;

            // Control Internal
            index_k_loop <= index_k_loop + ONE_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_INPUT_K;
          end

        end
        STATE_CLEAN_I, STATE_CLEAN_J, STATE_CLEAN_K: begin

          // Data Inputs
          data_a_in_scalar_float_adder <= tensor_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];

          // Use the current sample at the boundary of the selected axis.
          if ((control == 2'b01) && (index_i_loop != ZERO_CONTROL)) begin
            data_b_in_scalar_float_adder <=
              tensor_int[tensor_index(index_i_loop-ONE_CONTROL, index_j_loop, index_k_loop)];
          end else if ((control == 2'b10) && (index_j_loop != ZERO_CONTROL)) begin
            data_b_in_scalar_float_adder <=
              tensor_int[tensor_index(index_i_loop, index_j_loop-ONE_CONTROL, index_k_loop)];
          end else if ((control == 2'b11) && (index_k_loop != ZERO_CONTROL)) begin
            data_b_in_scalar_float_adder <=
              tensor_int[tensor_index(index_i_loop, index_j_loop, index_k_loop-ONE_CONTROL)];
          end else begin
            data_b_in_scalar_float_adder <= tensor_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];
          end

          // Control Outputs
          data_i_enable <= 1'b0;
          data_j_enable <= 1'b0;
          data_k_enable <= 1'b0;

          data_out_i_enable <= 1'b0;
          data_out_j_enable <= 1'b0;
          data_out_k_enable <= 1'b0;

          // Control Internal
          start_scalar_float_adder <= 1'b1;

          operation_scalar_float_adder <= 1'b1;

          // FSM Control
          if ((index_j_loop == size_j_in - ONE_CONTROL) && (index_k_loop == size_k_in - ONE_CONTROL)) begin
            differentiation_ctrl_fsm_int <= STATE_SCALAR_ADDER_I;
          end else if (index_k_loop == size_k_in - ONE_CONTROL) begin
            differentiation_ctrl_fsm_int <= STATE_SCALAR_ADDER_J;
          end else begin
            differentiation_ctrl_fsm_int <= STATE_SCALAR_ADDER_K;
          end

        end
        STATE_SCALAR_DIVIDER_I: begin  // STEP 10

          if (ready_scalar_float_divider == 1'b1) begin
            if ((index_i_loop == size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL) &&
                (index_k_loop == size_k_in - ONE_CONTROL)) begin
              // Data Outputs
              data_out <= data_out_scalar_float_divider;

              // Control Outputs
              ready <= 1'b1;

              data_out_i_enable <= 1'b1;
              data_out_j_enable <= 1'b1;
              data_out_k_enable <= 1'b1;

              // Control Internal
              index_i_loop <= ZERO_CONTROL;
              index_j_loop <= ZERO_CONTROL;
              index_k_loop <= ZERO_CONTROL;

              // FSM Control
              differentiation_ctrl_fsm_int <= STATE_STARTER;
            end else if ((index_i_loop < size_i_in - ONE_CONTROL) && (index_j_loop == size_j_in - ONE_CONTROL) &&
                         (index_k_loop == size_k_in - ONE_CONTROL)) begin
              // Data Outputs
              data_out <= data_out_scalar_float_divider;

              // Control Outputs
              data_out_i_enable <= 1'b1;
              data_out_j_enable <= 1'b1;
              data_out_k_enable <= 1'b1;

              // Control Internal
              index_i_loop <= index_i_loop + ONE_CONTROL;
              index_j_loop <= ZERO_CONTROL;
              index_k_loop <= ZERO_CONTROL;

              // FSM Control
              differentiation_ctrl_fsm_int <= STATE_CLEAN_I;
            end
          end else begin
            // Control Internal
            start_scalar_float_divider <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER_I: begin  // STEP 11

          if (ready_scalar_float_adder == 1'b1) begin
            // Data Inputs
            data_a_in_scalar_float_divider <= data_out_scalar_float_adder;

            if (control == 2'b01) begin
              data_b_in_scalar_float_divider <= length_i_in;
            end else if (control == 2'b10) begin
              data_b_in_scalar_float_divider <= length_j_in;
            end else if (control == 2'b11) begin
              data_b_in_scalar_float_divider <= length_k_in;
            end

            // Control Internal
            start_scalar_float_divider <= 1'b1;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_SCALAR_DIVIDER_I;
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER_J: begin  // STEP 12

          if (ready_scalar_float_adder == 1'b1) begin
            // Data Inputs
            data_a_in_scalar_float_divider <= data_out_scalar_float_adder;

            if (control == 2'b01) begin
              data_b_in_scalar_float_divider <= length_i_in;
            end else if (control == 2'b10) begin
              data_b_in_scalar_float_divider <= length_j_in;
            end else if (control == 2'b11) begin
              data_b_in_scalar_float_divider <= length_k_in;
            end

            // Control Internal
            start_scalar_float_divider <= 1'b1;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_SCALAR_DIVIDER_J;
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER_K: begin  // STEP 13

          if (ready_scalar_float_adder == 1'b1) begin
            // Data Inputs
            data_a_in_scalar_float_divider <= data_out_scalar_float_adder;

            if (control == 2'b01) begin
              data_b_in_scalar_float_divider <= length_i_in;
            end else if (control == 2'b10) begin
              data_b_in_scalar_float_divider <= length_j_in;
            end else if (control == 2'b11) begin
              data_b_in_scalar_float_divider <= length_k_in;
            end

            // Control Internal
            start_scalar_float_divider <= 1'b1;

            // FSM Control
            differentiation_ctrl_fsm_int <= STATE_SCALAR_DIVIDER_K;
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        STATE_SCALAR_DIVIDER_J: begin  // STEP 14

          if (ready_scalar_float_divider == 1'b1) begin
            if ((index_j_loop < size_j_in - ONE_CONTROL) && (index_k_loop == size_k_in - ONE_CONTROL)) begin
              // Data Outputs
              data_out <= data_out_scalar_float_divider;

              // Control Outputs
              data_out_j_enable <= 1'b1;
              data_out_k_enable <= 1'b1;

              // Control Internal
              index_j_loop <= index_j_loop + ONE_CONTROL;
              index_k_loop <= ZERO_CONTROL;

              // FSM Control
              differentiation_ctrl_fsm_int <= STATE_CLEAN_J;
            end
          end else begin
            // Control Internal
            start_scalar_float_divider <= 1'b0;
          end

        end
        STATE_SCALAR_DIVIDER_K: begin  // STEP 15

          if (ready_scalar_float_divider == 1'b1) begin
            if (index_k_loop < size_k_in - ONE_CONTROL) begin
              // Data Outputs
              data_out <= data_out_scalar_float_divider;

              // Control Outputs
              data_out_k_enable <= 1'b1;

              // Control Internal
              index_k_loop <= index_k_loop + ONE_CONTROL;

              // FSM Control
              differentiation_ctrl_fsm_int <= STATE_CLEAN_K;
            end
          end else begin
            // Control Internal
            start_scalar_float_divider <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          differentiation_ctrl_fsm_int <= STATE_STARTER;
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

  // SCALAR DIVIDER
  accelerator_scalar_float_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_divider (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_float_divider),
    .ready(ready_scalar_float_divider),

    // DATA
    .data_a_in(data_a_in_scalar_float_divider),
    .data_b_in(data_b_in_scalar_float_divider),

    .data_out    (data_out_scalar_float_divider),
    .overflow_out(overflow_out_scalar_float_divider)
  );

endmodule
