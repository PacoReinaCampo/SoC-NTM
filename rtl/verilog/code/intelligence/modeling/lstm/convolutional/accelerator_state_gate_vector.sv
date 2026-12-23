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
module accelerator_state_gate_vector #(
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

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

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
  // Input
  // Legal phases of the controller in sequence.
  typedef enum logic [1:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_CLEAN
  } controller_in_fsm_t;

  // Ops
  // Legal phases of the first vector multiplier sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER,
    STATE_INPUT_FIRST_VECTOR_FLOAT_MULTIPLIER,
    STATE_CLEAN_FIRST_VECTOR_FLOAT_MULTIPLIER
  } first_vector_multiplier_fsm_t;

  // Legal phases of the second vector multiplier sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER,
    STATE_INPUT_SECOND_VECTOR_FLOAT_MULTIPLIER,
    STATE_CLEAN_SECOND_VECTOR_FLOAT_MULTIPLIER
  } second_vector_multiplier_fsm_t;

  // Legal phases of the controller vector float adder sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_VECTOR_FLOAT_ADDER,
    STATE_INPUT_VECTOR_FLOAT_ADDER,
    STATE_CLEAN_VECTOR_FLOAT_ADDER
  } controller_vector_float_adder_fsm_t;

  // Output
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
  // Input
  // Current phase of the controller in.
  controller_in_fsm_t controller_in_fsm_int = STATE_STARTER;

  // Ops
  // Working values for first vector multiplier state.
  first_vector_multiplier_fsm_t       first_vector_multiplier_state = STATE_STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER;
  second_vector_multiplier_fsm_t      second_vector_multiplier_state = STATE_STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER;
  controller_vector_float_adder_fsm_t controller_vector_float_adder_fsm_int = STATE_STARTER_VECTOR_FLOAT_ADDER;

  // Output
  // Current phase of the controller s output.
  controller_s_out_fsm_t controller_s_out_fsm_int = STATE_STARTER_S_OUT;

  // Buffer
  // Input
  // Buffer the vector S input for the current operation.
  vector_buffer_t vector_s_in_int;
  vector_buffer_t vector_i_in_int;
  vector_buffer_t vector_f_in_int;
  vector_buffer_t vector_a_in_int;

  // Ops
  // Intermediate data for the vector calculation.
  wire vector_buffer_t vector_operation_int;

  // Output
  // Buffer the vector S output for the current operation.
  vector_buffer_t vector_s_out_int;

  // Control Internal - Index
  // Input
  // Position counters for l input loop.
  reg [CONTROL_SIZE-1:0] index_l_in_loop;

  // Ops
  // Position counters for vector float multiplier loop.
  wire [CONTROL_SIZE-1:0] index_vector_float_multiplier_loop;
  // Position counters for vector float adder loop.
  reg  [CONTROL_SIZE-1:0] index_vector_float_adder_loop;

  // Output
  // Position counters for l s output loop.
  reg [CONTROL_SIZE-1:0] index_l_s_out_loop;

  // Control Internal - Enable
  // Input
  // Enable transfers on the data s in path.
  reg data_s_in_enable_int;
  reg data_i_in_enable_int;
  reg data_f_in_enable_int;
  reg data_a_in_enable_int;

  // Transfer strobes for the data input.
  reg data_in_enable_int;

  // Ops
  // Enable transfers on the data first vector float multiplier path.
  reg data_first_vector_float_multiplier_enable_int;
  reg data_second_vector_float_multiplier_enable_int;
  reg data_vector_float_adder_enable_int;

  // VECTOR ADDER
  // CONTROL
  // Request a new operation from the vector float adder.
  reg  start_vector_float_adder;
  // Completion indication from the vector float adder.
  wire ready_vector_float_adder;

  // Operation selector for the vector float adder.
  reg operation_vector_float_adder;

  // Transfer strobes for the operand A input.
  reg data_a_in_enable_vector_float_adder;
  reg data_b_in_enable_vector_float_adder;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_float_adder;

  // DATA
  // Dimension limits for the state gate vector.
  reg  [CONTROL_SIZE-1:0] size_in_vector_float_adder;
  reg  [   DATA_SIZE-1:0] data_a_in_vector_float_adder;
  reg  [   DATA_SIZE-1:0] data_b_in_vector_float_adder;
  // Result from the vector float adder.
  wire [   DATA_SIZE-1:0] data_out_vector_float_adder;

  // VECTOR MULTIPLIER
  // CONTROL
  // Request and completion handshake for the vector float multiplier.
  wire start_vector_float_multiplier;
  wire ready_vector_float_multiplier;

  // Transfer strobes for the operand A input.
  wire data_a_in_enable_vector_float_multiplier;
  wire data_b_in_enable_vector_float_multiplier;

  // Transfer strobes for the data output.
  wire data_out_enable_vector_float_multiplier;

  // DATA
  // Dimension limits for the state gate vector.
  wire [CONTROL_SIZE-1:0] size_in_vector_float_multiplier;
  wire [   DATA_SIZE-1:0] data_a_in_vector_float_multiplier;
  wire [   DATA_SIZE-1:0] data_b_in_vector_float_multiplier;
  wire [   DATA_SIZE-1:0] data_out_vector_float_multiplier;

  // Resolve independent process drivers as in std_logic.
  reg s_out_enable_in_driver;
  reg s_out_enable_s_out_driver;
  assign s_out_enable = s_out_enable_in_driver;
  assign s_out_enable = s_out_enable_s_out_driver;
  // Transfer strobes for the operand A input.
  reg data_a_in_enable_vector_float_multiplier_first_driver;
  reg data_a_in_enable_vector_float_multiplier_second_driver;
  assign data_a_in_enable_vector_float_multiplier = data_a_in_enable_vector_float_multiplier_first_driver;
  assign data_a_in_enable_vector_float_multiplier = data_a_in_enable_vector_float_multiplier_second_driver;
  // Input operands for the vector float multiplier first driver.
  reg [DATA_SIZE-1:0] data_a_in_vector_float_multiplier_first_driver;
  reg [DATA_SIZE-1:0] data_a_in_vector_float_multiplier_second_driver;
  assign data_a_in_vector_float_multiplier = data_a_in_vector_float_multiplier_first_driver;
  assign data_a_in_vector_float_multiplier = data_a_in_vector_float_multiplier_second_driver;
  // Transfer strobes for the operand B input.
  reg data_b_in_enable_vector_float_multiplier_first_driver;
  reg data_b_in_enable_vector_float_multiplier_second_driver;
  assign data_b_in_enable_vector_float_multiplier = data_b_in_enable_vector_float_multiplier_first_driver;
  assign data_b_in_enable_vector_float_multiplier = data_b_in_enable_vector_float_multiplier_second_driver;
  // Input operands for the vector float multiplier first driver.
  reg [DATA_SIZE-1:0] data_b_in_vector_float_multiplier_first_driver;
  reg [DATA_SIZE-1:0] data_b_in_vector_float_multiplier_second_driver;
  assign data_b_in_vector_float_multiplier = data_b_in_vector_float_multiplier_first_driver;
  assign data_b_in_vector_float_multiplier = data_b_in_vector_float_multiplier_second_driver;
  // Position counters for vector float multiplier loop first driver.
  reg [CONTROL_SIZE-1:0] index_vector_float_multiplier_loop_first_driver;
  reg [CONTROL_SIZE-1:0] index_vector_float_multiplier_loop_second_driver;
  assign index_vector_float_multiplier_loop = index_vector_float_multiplier_loop_first_driver;
  assign index_vector_float_multiplier_loop = index_vector_float_multiplier_loop_second_driver;
  // Dimension limits for the state gate vector.
  reg [CONTROL_SIZE-1:0] size_in_vector_float_multiplier_first_driver;
  reg [CONTROL_SIZE-1:0] size_in_vector_float_multiplier_second_driver;
  assign size_in_vector_float_multiplier = size_in_vector_float_multiplier_first_driver;
  assign size_in_vector_float_multiplier = size_in_vector_float_multiplier_second_driver;
  // Working values for start vector float multiplier first driver.
  reg start_vector_float_multiplier_first_driver;
  reg start_vector_float_multiplier_second_driver;
  assign start_vector_float_multiplier = start_vector_float_multiplier_first_driver;
  assign start_vector_float_multiplier = start_vector_float_multiplier_second_driver;
  // Working values for vector operation internal first driver.
  vector_buffer_t vector_operation_int_first_driver;
  vector_buffer_t vector_operation_int_second_driver;
  vector_buffer_t vector_operation_int_vector_float_adder_driver;
  assign vector_operation_int = vector_operation_int_first_driver;
  assign vector_operation_int = vector_operation_int_second_driver;
  assign vector_operation_int = vector_operation_int_vector_float_adder_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)

  // s(t=0;l) = 0

  // INPUT CONTROL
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

  // OPS CONTROL
  always @(posedge clk or negedge rst) begin : p_first_vector_float_multiplier_fsm
    if (rst == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_float_multiplier_first_driver <= 1'b0;
      data_b_in_enable_vector_float_multiplier_first_driver <= 1'b0;

      data_first_vector_float_multiplier_enable_int <= 1'b0;

      index_vector_float_multiplier_loop_first_driver <= ZERO_CONTROL;

    end else begin
      case (first_vector_multiplier_state)
        STATE_STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_float_multiplier_first_driver <= 1'b0;
          data_b_in_enable_vector_float_multiplier_first_driver <= 1'b0;

          data_first_vector_float_multiplier_enable_int <= 1'b0;

          if (data_f_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_float_multiplier_first_driver <= size_l_in;

            // Control Internal
            index_vector_float_multiplier_loop_first_driver <= ZERO_CONTROL;

            // FSM Control
            first_vector_multiplier_state <= STATE_INPUT_FIRST_VECTOR_FLOAT_MULTIPLIER;
          end

        end
        STATE_INPUT_FIRST_VECTOR_FLOAT_MULTIPLIER: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_float_multiplier_first_driver <= vector_operation_int[index_vector_float_multiplier_loop];
          data_b_in_vector_float_multiplier_first_driver <= vector_operation_int[index_vector_float_multiplier_loop];

          // Control Internal
          if (index_vector_float_multiplier_loop == ZERO_CONTROL) begin
            start_vector_float_multiplier_first_driver <= 1'b1;
          end

          data_a_in_enable_vector_float_multiplier_first_driver <= 1'b1;
          data_b_in_enable_vector_float_multiplier_first_driver <= 1'b1;

          // FSM Control
          first_vector_multiplier_state <= STATE_CLEAN_FIRST_VECTOR_FLOAT_MULTIPLIER;

        end
        STATE_CLEAN_FIRST_VECTOR_FLOAT_MULTIPLIER: begin  // STEP 7

          if (data_out_enable_vector_float_multiplier == 1'b1 && data_out_enable_vector_float_multiplier == 1'b1) begin
            if (index_vector_float_multiplier_loop == size_l_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_first_driver[index_vector_float_multiplier_loop] <= data_out_vector_float_multiplier;

              // Control Internal
              data_first_vector_float_multiplier_enable_int <= 1'b1;

              index_vector_float_multiplier_loop_first_driver <= ZERO_CONTROL;

              // FSM Control
              first_vector_multiplier_state <= STATE_STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER;
            end else if (index_vector_float_multiplier_loop < size_l_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_first_driver[index_vector_float_multiplier_loop] <= data_out_vector_float_multiplier;

              // Control Internal
              index_vector_float_multiplier_loop_first_driver <= index_vector_float_multiplier_loop + ONE_CONTROL;

              // FSM Control
              first_vector_multiplier_state <= STATE_INPUT_FIRST_VECTOR_FLOAT_MULTIPLIER;
            end
          end else begin
            // Control Internal
            start_vector_float_multiplier_first_driver <= 1'b0;

            data_a_in_enable_vector_float_multiplier_first_driver <= 1'b0;
            data_b_in_enable_vector_float_multiplier_first_driver <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          first_vector_multiplier_state <= STATE_STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER;
        end
      endcase
    end
  end

  // Sequence the second vector float multiplier state machine.
  always @(posedge clk or negedge rst) begin : p_second_vector_float_multiplier_fsm
    if (rst == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_float_multiplier_second_driver <= 1'b0;
      data_b_in_enable_vector_float_multiplier_second_driver <= 1'b0;

      data_second_vector_float_multiplier_enable_int <= 1'b0;

      index_vector_float_multiplier_loop_second_driver <= ZERO_CONTROL;

    end else begin
      case (second_vector_multiplier_state)
        STATE_STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_float_multiplier_second_driver <= 1'b0;
          data_b_in_enable_vector_float_multiplier_second_driver <= 1'b0;

          data_second_vector_float_multiplier_enable_int <= 1'b0;

          if (data_i_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_float_multiplier_second_driver <= size_l_in;

            // Control Internal
            index_vector_float_multiplier_loop_second_driver <= ZERO_CONTROL;

            // FSM Control
            second_vector_multiplier_state <= STATE_INPUT_SECOND_VECTOR_FLOAT_MULTIPLIER;
          end

        end
        STATE_INPUT_SECOND_VECTOR_FLOAT_MULTIPLIER: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_float_multiplier_second_driver <= vector_operation_int[index_vector_float_multiplier_loop];
          data_b_in_vector_float_multiplier_second_driver <= vector_operation_int[index_vector_float_multiplier_loop];

          // Control Internal
          if (index_vector_float_multiplier_loop == ZERO_CONTROL) begin
            start_vector_float_multiplier_second_driver <= 1'b1;
          end

          data_a_in_enable_vector_float_multiplier_second_driver <= 1'b1;
          data_b_in_enable_vector_float_multiplier_second_driver <= 1'b1;

          // FSM Control
          second_vector_multiplier_state <= STATE_CLEAN_SECOND_VECTOR_FLOAT_MULTIPLIER;

        end
        STATE_CLEAN_SECOND_VECTOR_FLOAT_MULTIPLIER: begin  // STEP 7

          if (data_out_enable_vector_float_multiplier == 1'b1 && data_out_enable_vector_float_multiplier == 1'b1) begin
            if (index_vector_float_multiplier_loop == size_l_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_second_driver[index_vector_float_multiplier_loop] <=
                data_out_vector_float_multiplier;

              // Control Internal
              data_second_vector_float_multiplier_enable_int <= 1'b1;

              index_vector_float_multiplier_loop_second_driver <= ZERO_CONTROL;

              // FSM Control
              second_vector_multiplier_state <= STATE_STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER;
            end else if (index_vector_float_multiplier_loop < size_l_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_second_driver[index_vector_float_multiplier_loop] <=
                data_out_vector_float_multiplier;

              // Control Internal
              index_vector_float_multiplier_loop_second_driver <= index_vector_float_multiplier_loop + ONE_CONTROL;

              // FSM Control
              second_vector_multiplier_state <= STATE_INPUT_SECOND_VECTOR_FLOAT_MULTIPLIER;
            end
          end else begin
            // Control Internal
            start_vector_float_multiplier_second_driver <= 1'b0;

            data_a_in_enable_vector_float_multiplier_second_driver <= 1'b0;
            data_b_in_enable_vector_float_multiplier_second_driver <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          second_vector_multiplier_state <= STATE_STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER;
        end
      endcase
    end
  end

  // Sequence the vector float adder state machine.
  always @(posedge clk or negedge rst) begin : p_vector_float_adder_fsm
    if (rst == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_float_adder <= 1'b0;
      data_b_in_enable_vector_float_adder <= 1'b0;

      data_vector_float_adder_enable_int <= 1'b0;

      index_vector_float_adder_loop <= ZERO_CONTROL;

    end else begin
      case (controller_vector_float_adder_fsm_int)
        STATE_STARTER_VECTOR_FLOAT_ADDER: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_float_adder <= 1'b0;
          data_b_in_enable_vector_float_adder <= 1'b0;

          data_vector_float_adder_enable_int <= 1'b0;

          if (data_i_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1) begin
            // Data Inputs
            operation_vector_float_adder <= 1'b0;

            size_in_vector_float_adder <= size_l_in;

            // Control Internal
            index_vector_float_adder_loop <= ZERO_CONTROL;

            // FSM Control
            controller_vector_float_adder_fsm_int <= STATE_INPUT_VECTOR_FLOAT_ADDER;
          end

        end
        STATE_INPUT_VECTOR_FLOAT_ADDER: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_float_adder <= vector_operation_int[index_vector_float_adder_loop];
          data_b_in_vector_float_adder <= vector_operation_int[index_vector_float_adder_loop];

          // Control Internal
          if (index_vector_float_adder_loop == ZERO_CONTROL) begin
            start_vector_float_adder <= 1'b1;
          end

          data_a_in_enable_vector_float_adder <= 1'b1;
          data_b_in_enable_vector_float_adder <= 1'b1;

          // FSM Control
          controller_vector_float_adder_fsm_int <= STATE_CLEAN_VECTOR_FLOAT_ADDER;

        end
        STATE_CLEAN_VECTOR_FLOAT_ADDER: begin  // STEP 7

          if (data_out_enable_vector_float_adder == 1'b1 && data_out_enable_vector_float_adder == 1'b1) begin
            if (index_vector_float_adder_loop == size_l_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_adder_driver[index_vector_float_adder_loop] <=
                data_out_vector_float_adder;

              // Control Internal
              data_vector_float_adder_enable_int <= 1'b1;

              index_vector_float_adder_loop <= ZERO_CONTROL;

              // FSM Control
              controller_vector_float_adder_fsm_int <= STATE_STARTER_VECTOR_FLOAT_ADDER;
            end else if (index_vector_float_adder_loop < size_l_in - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_adder_driver[index_vector_float_adder_loop] <=
                data_out_vector_float_adder;

              // Control Internal
              index_vector_float_adder_loop <= index_vector_float_adder_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_float_adder_fsm_int <= STATE_INPUT_VECTOR_FLOAT_ADDER;
            end
          end else begin
            // Control Internal
            start_vector_float_adder <= 1'b0;

            data_a_in_enable_vector_float_adder <= 1'b0;
            data_b_in_enable_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_float_adder_fsm_int <= STATE_STARTER_VECTOR_FLOAT_ADDER;
        end
      endcase
    end
  end

  // OUTPUT CONTROL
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

  // VECTOR ADDER
  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_float_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_float_adder),
    .ready(ready_vector_float_adder),

    .operation(operation_vector_float_adder),

    .data_a_in_enable(data_a_in_enable_vector_float_adder),
    .data_b_in_enable(data_b_in_enable_vector_float_adder),

    .data_out_enable(data_out_enable_vector_float_adder),

    // DATA
    .size_in  (size_in_vector_float_adder),
    .data_a_in(data_a_in_vector_float_adder),
    .data_b_in(data_b_in_vector_float_adder),
    .data_out (data_out_vector_float_adder)
  );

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

endmodule
