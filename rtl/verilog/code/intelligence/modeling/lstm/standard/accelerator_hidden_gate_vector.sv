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
module accelerator_hidden_gate_vector #(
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

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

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
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  // Legal phases of the controller in sequence.
  typedef enum logic [1:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_CLEAN
  } controller_in_fsm_t;

  // Ops
  // Legal phases of the controller vector tanh sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_VECTOR_TANH,
    STATE_INPUT_VECTOR_TANH,
    STATE_CLEAN_VECTOR_TANH
  } controller_vector_tanh_fsm_t;

  // Legal phases of the controller vector float multiplier sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_VECTOR_FLOAT_MULTIPLIER,
    STATE_INPUT_VECTOR_FLOAT_MULTIPLIER,
    STATE_CLEAN_VECTOR_FLOAT_MULTIPLIER
  } controller_vector_float_multiplier_fsm_t;

  // Output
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
  // Input
  // Current phase of the controller in.
  controller_in_fsm_t controller_in_fsm_int = STATE_STARTER;

  // Ops
  // Current phase of the controller vector tanh.
  controller_vector_tanh_fsm_t             controller_vector_tanh_fsm_int = STATE_STARTER_VECTOR_TANH;
  controller_vector_float_multiplier_fsm_t vector_multiplier_state = STATE_STARTER_VECTOR_FLOAT_MULTIPLIER;

  // Output
  // Current phase of the controller h output.
  controller_h_out_fsm_t controller_h_out_fsm_int = STATE_STARTER_H_OUT;

  // Buffer
  // Input
  // Buffer the vector S input for the current operation.
  vector_buffer_t vector_s_in_int;
  vector_buffer_t vector_o_in_int;

  // Ops
  // Intermediate data for the vector calculation.
  wire vector_buffer_t vector_operation_int;

  // Output
  // Buffer the vector H output for the current operation.
  vector_buffer_t vector_h_out_int;

  // Control Internal - Index
  // Input
  // Position counters for l input loop.
  reg [CONTROL_SIZE-1:0] index_l_in_loop;

  // Ops
  // Position counters for vector tanh loop.
  reg [CONTROL_SIZE-1:0] index_vector_tanh_loop;
  reg [CONTROL_SIZE-1:0] index_vector_float_multiplier_loop;

  // Output
  // Position counters for l h output loop.
  reg [CONTROL_SIZE-1:0] index_l_h_out_loop;

  // Control Internal - Enable
  // Input
  // Enable transfers on the data s in path.
  reg data_s_in_enable_int;
  reg data_o_in_enable_int;

  // Transfer strobes for the data input.
  reg data_in_enable_int;

  // Ops
  // Enable transfers on the data vector float multiplier path.
  reg data_vector_float_multiplier_enable_int;
  reg data_vector_tanh_enable_int;

  // VECTOR MULTIPLIER
  // CONTROL
  // Request a new operation from the vector float multiplier.
  reg  start_vector_float_multiplier;
  // Completion indication from the vector float multiplier.
  wire ready_vector_float_multiplier;

  // Transfer strobes for the operand A input.
  reg data_a_in_enable_vector_float_multiplier;
  reg data_b_in_enable_vector_float_multiplier;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_float_multiplier;

  // DATA
  // Dimension limits for the hidden gate vector.
  reg  [CONTROL_SIZE-1:0] size_in_vector_float_multiplier;
  reg  [   DATA_SIZE-1:0] data_a_in_vector_float_multiplier;
  reg  [   DATA_SIZE-1:0] data_b_in_vector_float_multiplier;
  // Result from the vector float multiplier.
  wire [   DATA_SIZE-1:0] data_out_vector_float_multiplier;

  // VECTOR TANH
  // CONTROL
  // Request a new operation from the vector tanh.
  reg  start_vector_tanh;
  // Completion indication from the vector tanh.
  wire ready_vector_tanh;

  // Transfer strobes for the data input.
  reg data_in_enable_vector_tanh;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_tanh;

  // DATA
  // Dimension limits for the hidden gate vector.
  reg  [CONTROL_SIZE-1:0] size_in_vector_tanh;
  reg  [   DATA_SIZE-1:0] data_in_vector_tanh;
  // Result from the vector tanh.
  wire [   DATA_SIZE-1:0] data_out_vector_tanh;

  // Resolve independent process drivers as in std_logic.
  vector_buffer_t vector_operation_int_vector_tanh_driver;
  vector_buffer_t vector_operation_int_vector_float_multiplier_driver;
  assign vector_operation_int = vector_operation_int_vector_tanh_driver;
  assign vector_operation_int = vector_operation_int_vector_float_multiplier_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // h(t;l) = o(t;l) o tanh(s(t;l))

  // h(t=0;l) = 0; h(t;l=0) = 0

  // INPUT CONTROL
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

  // OPS CONTROL
  always @(posedge clk or negedge rst) begin : p_vector_tanh_fsm
    if (rst == 1'b0) begin
      // Control Internal
      data_in_enable_vector_tanh <= 1'b0;

      data_vector_tanh_enable_int <= 1'b0;

      index_vector_tanh_loop <= ZERO_CONTROL;

    end else begin
      case (controller_vector_tanh_fsm_int)
        STATE_STARTER_VECTOR_TANH: begin  // STEP 0
          // Control Internal
          data_in_enable_vector_tanh <= 1'b0;

          data_vector_tanh_enable_int <= 1'b0;

          if (data_s_in_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_tanh <= size_l_in;

            // Control Internal
            index_vector_tanh_loop <= ZERO_CONTROL;

            // FSM Control
            controller_vector_tanh_fsm_int <= STATE_INPUT_VECTOR_TANH;
          end

        end
        STATE_INPUT_VECTOR_TANH: begin  // STEP 5

          // Data Inputs
          data_in_vector_tanh <= vector_operation_int[index_vector_tanh_loop];

          // Control Internal
          if (index_vector_tanh_loop == ZERO_CONTROL) begin
            start_vector_tanh <= 1'b1;
          end

          data_in_enable_vector_tanh <= 1'b1;

          // FSM Control
          controller_vector_tanh_fsm_int <= STATE_CLEAN_VECTOR_TANH;

        end
        STATE_CLEAN_VECTOR_TANH: begin  // STEP 7

          if (data_out_enable_vector_tanh == 1'b1 && data_out_enable_vector_tanh == 1'b1) begin
            if (index_vector_tanh_loop == size_l_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_tanh_driver[index_vector_tanh_loop] <= data_out_vector_tanh;

              // Control Internal
              data_vector_tanh_enable_int <= 1'b1;

              index_vector_tanh_loop <= ZERO_CONTROL;

              // FSM Control
              controller_vector_tanh_fsm_int <= STATE_STARTER_VECTOR_TANH;
            end else if (index_vector_tanh_loop < size_l_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_tanh_driver[index_vector_tanh_loop] <= data_out_vector_tanh;

              // Control Internal
              index_vector_tanh_loop <= index_vector_tanh_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_tanh_fsm_int <= STATE_INPUT_VECTOR_TANH;
            end
          end else begin
            // Control Internal
            start_vector_tanh <= 1'b0;

            data_in_enable_vector_tanh <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_tanh_fsm_int <= STATE_STARTER_VECTOR_TANH;
        end
      endcase
    end
  end

  // Sequence the vector float multiplier state machine.
  always @(posedge clk or negedge rst) begin : p_vector_float_multiplier_fsm
    if (rst == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_float_multiplier <= 1'b0;
      data_b_in_enable_vector_float_multiplier <= 1'b0;

      data_vector_float_multiplier_enable_int <= 1'b0;

      index_vector_float_multiplier_loop <= ZERO_CONTROL;

    end else begin
      case (vector_multiplier_state)
        STATE_STARTER_VECTOR_FLOAT_MULTIPLIER: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_float_multiplier <= 1'b0;
          data_b_in_enable_vector_float_multiplier <= 1'b0;

          data_vector_float_multiplier_enable_int <= 1'b0;

          if (data_o_in_enable_int == 1'b1 && data_vector_tanh_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_float_multiplier <= size_l_in;

            // Control Internal
            index_vector_float_multiplier_loop <= ZERO_CONTROL;

            // FSM Control
            vector_multiplier_state <= STATE_INPUT_VECTOR_FLOAT_MULTIPLIER;
          end

        end
        STATE_INPUT_VECTOR_FLOAT_MULTIPLIER: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_float_multiplier <= vector_operation_int[index_vector_float_multiplier_loop];
          data_b_in_vector_float_multiplier <= vector_operation_int[index_vector_float_multiplier_loop];

          // Control Internal
          if (index_vector_float_multiplier_loop == ZERO_CONTROL) begin
            start_vector_float_multiplier <= 1'b1;
          end

          data_a_in_enable_vector_float_multiplier <= 1'b1;
          data_b_in_enable_vector_float_multiplier <= 1'b1;

          // FSM Control
          vector_multiplier_state <= STATE_CLEAN_VECTOR_FLOAT_MULTIPLIER;

        end
        STATE_CLEAN_VECTOR_FLOAT_MULTIPLIER: begin  // STEP 7

          if (data_out_enable_vector_float_multiplier == 1'b1 && data_out_enable_vector_float_multiplier == 1'b1) begin
            if (index_vector_float_multiplier_loop == size_l_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_multiplier_driver[index_vector_float_multiplier_loop] <=
                data_out_vector_float_multiplier;

              // Control Internal
              data_vector_float_multiplier_enable_int <= 1'b1;

              index_vector_float_multiplier_loop <= ZERO_CONTROL;

              // FSM Control
              vector_multiplier_state <= STATE_STARTER_VECTOR_FLOAT_MULTIPLIER;
            end else if (index_vector_float_multiplier_loop < size_l_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_multiplier_driver[index_vector_float_multiplier_loop] <=
                data_out_vector_float_multiplier;

              // Control Internal
              index_vector_float_multiplier_loop <= index_vector_float_multiplier_loop + ONE_CONTROL;

              // FSM Control
              vector_multiplier_state <= STATE_INPUT_VECTOR_FLOAT_MULTIPLIER;
            end
          end else begin
            // Control Internal
            start_vector_float_multiplier <= 1'b0;

            data_a_in_enable_vector_float_multiplier <= 1'b0;
            data_b_in_enable_vector_float_multiplier <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          vector_multiplier_state <= STATE_STARTER_VECTOR_FLOAT_MULTIPLIER;
        end
      endcase
    end
  end

  // OUTPUT CONTROL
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

  // VECTOR MULTIPLIER
  accelerator_vector_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_float_multiplier (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_float_multiplier),
    .ready(ready_vector_float_multiplier),

    .data_a_in_enable(data_a_in_enable_vector_float_multiplier),
    .data_b_in_enable(data_b_in_enable_vector_float_multiplier),

    .data_out_enable(data_out_enable_vector_float_multiplier),

    // DATA
    .size_in  (size_in_vector_float_multiplier),
    .data_a_in(data_a_in_vector_float_multiplier),
    .data_b_in(data_b_in_vector_float_multiplier),
    .data_out (data_out_vector_float_multiplier)
  );

  // VECTOR TANH
  accelerator_vector_tanh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_tanh_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_tanh),
    .ready(ready_vector_tanh),

    .data_in_enable(data_in_enable_vector_tanh),

    .data_out_enable(data_out_enable_vector_tanh),

    // DATA
    .size_in (size_in_vector_tanh),
    .data_in (data_in_vector_tanh),
    .data_out(data_out_vector_tanh)
  );

endmodule
