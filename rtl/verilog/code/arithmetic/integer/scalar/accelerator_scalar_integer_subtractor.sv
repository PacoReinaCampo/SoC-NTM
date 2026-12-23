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

// Control the scalar integer subtractor operation through the START and READY handshake.
module accelerator_scalar_integer_subtractor #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the scalar integer subtractor.
  input      start,
  output reg ready,

  // Operation selector for the scalar integer subtractor.
  input operation,

  // DATA
  // Input operands for the scalar integer subtractor.
  input [DATA_SIZE-1:0] data_a_in,
  input [DATA_SIZE-1:0] data_b_in,

  // Result and status from the scalar integer subtractor.
  output reg [DATA_SIZE-1:0] data_out,
  output reg                 overflow_out
);

  import accelerator_arithmetic_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Legal phases of the adder control sequence.
  typedef enum logic [0:0] {
    STATE_STARTER,
    STATE_ENDER
  } adder_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  adder_ctrl_fsm_t adder_ctrl_fsm_int = STATE_STARTER;

  // Data Internal
  reg [DATA_SIZE:0] adder_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = DATA_A_IN ± DATA_B_IN

  // CONTROL
  // Advance the control state for the scalar integer subtractor.
  always @(posedge clk or negedge rst) begin : p_ctrl_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      data_out     <= ZERO_SDATA;
      overflow_out <= 1'b0;

      // Control Outputs
      ready <= 1'b0;

      // Assignations
      adder_int <= '0;

    end else begin
      case (adder_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          if (start == 1'b1) begin
            // Assignations
            if (operation == 1'b1) begin
              adder_int <= {1'b0, data_a_in} - ({1'b0, data_b_in});
            end else begin
              adder_int <= {1'b0, data_a_in} + ({1'b0, data_b_in});
            end

            // FSM Control
            adder_ctrl_fsm_int <= STATE_ENDER;
          end

        end
        STATE_ENDER: begin  // STEP 1

          // Data Outputs
          data_out     <= adder_int[DATA_SIZE-1:0];
          overflow_out <= adder_int[DATA_SIZE];

          // Control Outputs
          ready <= 1'b1;

          // FSM Control
          adder_ctrl_fsm_int <= STATE_STARTER;

        end
        default: begin
          // FSM Control
          adder_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

endmodule
