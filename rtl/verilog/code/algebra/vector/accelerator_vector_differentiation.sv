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

module accelerator_vector_differentiation #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input DATA_IN_ENABLE,

  output reg DATA_ENABLE,

  output reg DATA_OUT_ENABLE,

  // DATA
  input      [CONTROL_SIZE-1:0] SIZE_IN,
  input      [   DATA_SIZE-1:0] LENGTH_IN,
  input      [   DATA_SIZE-1:0] DATA_IN,
  output reg [   DATA_SIZE-1:0] DATA_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STARTER_STATE,
    INPUT_STATE,
    ENDER_STATE,
    CLEAN_STATE,
    SCALAR_ADDER_STATE,
    SCALAR_DIVIDER_STATE
  } differentiation_ctrl_fsm;

  // Buffer

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  differentiation_ctrl_fsm                    differentiation_ctrl_fsm_int = STARTER_STATE;

  // Buffer
  vector_buffer                               vector_int;

  // Control Internal
  reg                      [CONTROL_SIZE-1:0] index_loop;

  // SCALAR ADDER
  // CONTROL
  reg                                         start_scalar_float_adder;
  wire                                        ready_scalar_float_adder;

  reg                                         operation_scalar_float_adder;

  // DATA
  reg                      [   DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  reg                      [   DATA_SIZE-1:0] data_b_in_scalar_float_adder;

  wire                     [   DATA_SIZE-1:0] data_out_scalar_float_adder;
  wire                                        overflow_out_scalar_float_adder;

  // SCALAR DIVIDER
  // CONTROL
  reg                                         start_scalar_float_divider;
  wire                                        ready_scalar_float_divider;

  // DATA
  reg                      [   DATA_SIZE-1:0] data_a_in_scalar_float_divider;
  reg                      [   DATA_SIZE-1:0] data_b_in_scalar_float_divider;

  wire                     [   DATA_SIZE-1:0] data_out_scalar_float_divider;
  wire                                        overflow_out_scalar_float_divider;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = differentiation(DATA_IN)

  // CONTROL
  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      DATA_OUT                       <= ZERO_DATA;

      // Control Outputs
      READY                          <= 1'b0;

      DATA_ENABLE                    <= 1'b0;

      DATA_OUT_ENABLE                <= 1'b0;

      // Control Internal
      start_scalar_float_adder       <= 1'b0;
      start_scalar_float_divider     <= 1'b0;

      operation_scalar_float_adder   <= 1'b0;

      index_loop                     <= ZERO_CONTROL;

      // Data Internal
      data_a_in_scalar_float_adder   <= ZERO_DATA;
      data_b_in_scalar_float_adder   <= ZERO_DATA;

      data_a_in_scalar_float_divider <= ZERO_DATA;
      data_b_in_scalar_float_divider <= ZERO_DATA;

    end else begin
      case (differentiation_ctrl_fsm_int)
        STARTER_STATE: begin  // STEP 0
          // Control Outputs
          READY           <= 1'b0;

          DATA_ENABLE     <= 1'b0;

          DATA_OUT_ENABLE <= 1'b0;

          if (START == 1'b1) begin
            // Control Outputs
            DATA_ENABLE                  <= 1'b1;

            // Control Internal
            index_loop                   <= ZERO_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= INPUT_STATE;
          end else begin
            // Control Outputs
            DATA_ENABLE <= 1'b0;
          end

        end
        INPUT_STATE: begin  // STEP 1

          if (DATA_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_int[index_loop]       <= DATA_IN;

            // FSM Control
            differentiation_ctrl_fsm_int <= ENDER_STATE;
          end

          // Control Outputs
          DATA_ENABLE <= 1'b0;

        end
        ENDER_STATE: begin  // STEP 2

          if (index_loop == SIZE_IN - ONE_CONTROL) begin
            // Control Internal
            index_loop                   <= ZERO_CONTROL;

            // FSM Control
            differentiation_ctrl_fsm_int <= CLEAN_STATE;
          end else begin
            // Control Internal
            index_loop                   <= index_loop + ONE_CONTROL;

            // Control Outputs
            DATA_ENABLE                  <= 1'b1;

            // FSM Control
            differentiation_ctrl_fsm_int <= INPUT_STATE;
          end

          // Data Outputs
          DATA_OUT <= vector_int[index_loop];

        end
        CLEAN_STATE: begin  // STEP 3

          // Data Inputs
          data_a_in_scalar_float_adder <= vector_int[index_loop];

          if (index_loop == ZERO_CONTROL) begin
            data_b_in_scalar_float_adder <= vector_int[index_loop];
          end else begin
            data_b_in_scalar_float_adder <= vector_int[index_loop-ONE_CONTROL];
          end

          // Control Outputs
          DATA_ENABLE                  <= 1'b0;

          DATA_OUT_ENABLE              <= 1'b0;

          // Control Internal
          start_scalar_float_adder     <= 1'b1;

          operation_scalar_float_adder <= 1'b1;

          // FSM Control
          differentiation_ctrl_fsm_int <= SCALAR_ADDER_STATE;

        end
        SCALAR_ADDER_STATE: begin  // STEP 4

          if (ready_scalar_float_adder == 1'b1) begin
            // Data Inputs
            data_a_in_scalar_float_divider <= data_out_scalar_float_adder;
            data_b_in_scalar_float_divider <= LENGTH_IN;

            // Control Internal
            start_scalar_float_divider     <= 1'b1;

            // FSM Control
            differentiation_ctrl_fsm_int   <= SCALAR_DIVIDER_STATE;
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        SCALAR_DIVIDER_STATE: begin  // STEP 5

          if (ready_scalar_float_divider == 1'b1) begin
            if (index_loop == SIZE_IN - ONE_CONTROL) begin
              // Control Outputs
              READY                        <= 1'b1;

              // Control Internal
              index_loop                   <= ZERO_CONTROL;

              // FSM Control
              differentiation_ctrl_fsm_int <= STARTER_STATE;
            end else begin
              // Control Internal
              index_loop                   <= index_loop + ONE_CONTROL;

              // FSM Control
              differentiation_ctrl_fsm_int <= CLEAN_STATE;
            end

            // Data Outputs
            DATA_OUT        <= data_out_scalar_float_divider;

            // Control Outputs
            DATA_OUT_ENABLE <= 1'b1;
          end else begin
            // Control Internal
            start_scalar_float_divider <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          differentiation_ctrl_fsm_int <= STARTER_STATE;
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
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_scalar_float_adder),
    .READY(ready_scalar_float_adder),

    .OPERATION(operation_scalar_float_adder),

    // DATA
    .DATA_A_IN(data_a_in_scalar_float_adder),
    .DATA_B_IN(data_b_in_scalar_float_adder),

    .DATA_OUT    (data_out_scalar_float_adder),
    .OVERFLOW_OUT(overflow_out_scalar_float_adder)
  );

  // SCALAR DIVIDER
  accelerator_scalar_float_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_divider (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_scalar_float_divider),
    .READY(ready_scalar_float_divider),

    // DATA
    .DATA_A_IN(data_a_in_scalar_float_divider),
    .DATA_B_IN(data_b_in_scalar_float_divider),

    .DATA_OUT    (data_out_scalar_float_divider),
    .OVERFLOW_OUT(overflow_out_scalar_float_divider)
  );

endmodule
