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

module accelerator_scalar_exponentiator_function #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  // DATA
  input      [DATA_SIZE-1:0] DATA_IN,
  output reg [DATA_SIZE-1:0] DATA_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  typedef enum logic [1:0] {
    STARTER_STATE,
    SCALAR_MULTIPLIER_STATE,
    SCALAR_DIVIDER_STATE,
    SCALAR_ADDER_STATE
  } controller_ctrl_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  localparam logic [DATA_SIZE-1:0] COEFFICIENT_ZERO = 64'h3ff0000000000000;
  localparam logic [DATA_SIZE-1:0] COEFFICIENT_ONE = 64'h3ff0000000000000;
  localparam logic [DATA_SIZE-1:0] COEFFICIENT_TWO = 64'h4000000000000000;
  localparam logic [DATA_SIZE-1:0] COEFFICIENT_THREE = 64'h4018000000000000;
  localparam logic [DATA_SIZE-1:0] COEFFICIENT_FOUR = 64'h4038000000000000;

  localparam logic [5*DATA_SIZE-1:0] EXPONENTIATOR_COEFFICIENTS = {COEFFICIENT_FOUR, COEFFICIENT_THREE, COEFFICIENT_TWO, COEFFICIENT_ONE, COEFFICIENT_ZERO};

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_ctrl_fsm                 controller_ctrl_fsm_int = STARTER_STATE;

  // Data Internal
  reg                 [DATA_SIZE-1:0] index_adder_loop;
  reg                 [DATA_SIZE-1:0] index_multiplier_loop;

  // SCALAR ADDER
  // CONTROL
  reg                                 start_scalar_float_adder;
  wire                                ready_scalar_float_adder;

  reg                                 operation_scalar_float_adder;

  // DATA
  reg                 [DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  reg                 [DATA_SIZE-1:0] data_b_in_scalar_float_adder;
  wire                [DATA_SIZE-1:0] data_out_scalar_float_adder;

  // SCALAR MULTIPLIER
  // CONTROL
  reg                                 start_scalar_float_multiplier;
  wire                                ready_scalar_float_multiplier;

  // DATA
  reg                 [DATA_SIZE-1:0] data_a_in_scalar_float_multiplier;
  reg                 [DATA_SIZE-1:0] data_b_in_scalar_float_multiplier;
  wire                [DATA_SIZE-1:0] data_out_scalar_float_multiplier;

  // SCALAR DIVIDER
  // CONTROL
  reg                                 start_scalar_float_divider;
  wire                                ready_scalar_float_divider;

  // DATA
  reg                 [DATA_SIZE-1:0] data_a_in_scalar_float_divider;
  reg                 [DATA_SIZE-1:0] data_b_in_scalar_float_divider;
  wire                [DATA_SIZE-1:0] data_out_scalar_float_divider;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = exponentiator(DATA_IN)

  // CONTROL
  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      DATA_OUT                          <= ZERO_DATA;

      // Control Outputs
      READY                             <= 1'b0;

      // Data Internal
      data_a_in_scalar_float_adder      <= ZERO_DATA;
      data_b_in_scalar_float_adder      <= ZERO_DATA;

      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;

      data_a_in_scalar_float_divider    <= ZERO_DATA;
      data_b_in_scalar_float_divider    <= ZERO_DATA;

      // Control Internal
      start_scalar_float_adder          <= 1'b0;
      start_scalar_float_multiplier     <= 1'b0;
      start_scalar_float_divider        <= 1'b0;

      operation_scalar_float_adder      <= 1'b0;

      index_adder_loop                  <= ZERO_UDATA;
      index_multiplier_loop             <= ZERO_UDATA;

    end else begin
      case (controller_ctrl_fsm_int)
        STARTER_STATE: begin  // STEP 0
          // Control Outputs
          READY <= 1'b0;

          if (START == 1'b1) begin
            // Control Internal
            start_scalar_float_multiplier     <= 1'b1;

            index_adder_loop                  <= ZERO_UDATA;
            index_multiplier_loop             <= ZERO_UDATA;

            // Data Input
            data_a_in_scalar_float_multiplier <= ONE_DATA;
            data_b_in_scalar_float_multiplier <= ONE_DATA;

            // FSM Control
            controller_ctrl_fsm_int           <= SCALAR_MULTIPLIER_STATE;
          end

        end
        SCALAR_MULTIPLIER_STATE: begin  // STEP 1

          // Exponential Part

          if (ready_scalar_float_multiplier == 1'b1) begin
            if (index_multiplier_loop == index_adder_loop) begin
              // Control Internal
              start_scalar_float_divider     <= 1'b1;

              // Data Internal
              data_a_in_scalar_float_divider <= data_out_scalar_float_multiplier;
              data_b_in_scalar_float_divider <= EXPONENTIATOR_COEFFICIENTS[index_adder_loop*DATA_SIZE +: DATA_SIZE];

              // FSM Control
              controller_ctrl_fsm_int        <= SCALAR_DIVIDER_STATE;
            end else begin
              // Data Internal
              data_a_in_scalar_float_multiplier <= DATA_IN;

              if (index_multiplier_loop == ZERO_UDATA) begin
                data_b_in_scalar_float_multiplier <= ONE_DATA;
              end else begin
                data_b_in_scalar_float_multiplier <= data_out_scalar_float_multiplier;
              end

              // Control Internal
              start_scalar_float_multiplier <= 1'b1;

              index_multiplier_loop         <= index_multiplier_loop + ONE_UDATA;
            end
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        SCALAR_DIVIDER_STATE: begin  // STEP 2

          if (ready_scalar_float_divider == 1'b1) begin
            // Control Internal
            start_scalar_float_adder     <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_divider;

            if (index_adder_loop == ZERO_UDATA) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            controller_ctrl_fsm_int <= SCALAR_ADDER_STATE;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
            start_scalar_float_divider    <= 1'b0;
          end

        end
        SCALAR_ADDER_STATE: begin  // STEP 3

          if (ready_scalar_float_adder == 1'b1) begin
            if (index_adder_loop == FOUR_UDATA) begin
              // Data Outputs
              DATA_OUT                <= data_out_scalar_float_adder;

              // Control Outputs
              READY                   <= 1'b1;

              // Control Internal
              index_adder_loop        <= ZERO_UDATA;

              // FSM Control
              controller_ctrl_fsm_int <= STARTER_STATE;
            end else begin
              // Control Internal
              start_scalar_float_multiplier     <= 1'b1;

              index_adder_loop                  <= index_adder_loop + ONE_UDATA;

              // Data Input
              data_a_in_scalar_float_multiplier <= ONE_DATA;
              data_b_in_scalar_float_multiplier <= ONE_DATA;

              // FSM Control
              controller_ctrl_fsm_int           <= SCALAR_MULTIPLIER_STATE;
            end

            // Control Internal
            index_multiplier_loop <= ZERO_UDATA;
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_ctrl_fsm_int <= STARTER_STATE;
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
    .DATA_OUT (data_out_scalar_float_adder)
  );

  // SCALAR MULTIPLIER
  accelerator_scalar_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_multiplier (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_scalar_float_multiplier),
    .READY(ready_scalar_float_multiplier),

    // DATA
    .DATA_A_IN(data_a_in_scalar_float_multiplier),
    .DATA_B_IN(data_b_in_scalar_float_multiplier),
    .DATA_OUT (data_out_scalar_float_multiplier)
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
    .DATA_OUT (data_out_scalar_float_divider)
  );

endmodule
