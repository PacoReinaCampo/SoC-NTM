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

module accelerator_scalar_integer_divider #(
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
  input [DATA_SIZE-1:0] DATA_A_IN,
  input [DATA_SIZE-1:0] DATA_B_IN,

  output reg [DATA_SIZE-1:0] DATA_OUT,
  output reg [DATA_SIZE-1:0] REMAINDER_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  typedef enum logic [0:0] {
    STARTER_STATE,
    ENDER_STATE
  } divider_ctrl_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  divider_ctrl_fsm                 divider_ctrl_fsm_int = STARTER_STATE;

  // Data Internal
  reg              [DATA_SIZE-1:0] divider_int;

  // Control Internal
  reg              [DATA_SIZE-1:0] index_loop;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = DATA_A_IN / DATA_B_IN

  // CONTROL
  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      DATA_OUT      <= ZERO_SDATA;
      REMAINDER_OUT <= ZERO_SDATA;

      // Control Outputs
      READY         <= 1'b0;

      // Data Internal
      divider_int   <= ZERO_SDATA;

      // Control Internal
      index_loop    <= ZERO_SDATA;

    end else begin
      case (divider_ctrl_fsm_int)
        STARTER_STATE: begin  // STEP 0
          // Control Outputs
          READY <= 1'b0;

          if (START == 1'b1) begin
            // Data Internal
            divider_int          <= ZERO_SDATA;

            // Control Internal
            index_loop           <= DATA_A_IN;

            // FSM Control
            divider_ctrl_fsm_int <= ENDER_STATE;
          end

        end
        ENDER_STATE: begin  // STEP 1

          if ($signed(DATA_B_IN) == $signed(ZERO_SDATA)) begin
            // Data Outputs
            DATA_OUT             <= ONE_SDATA;
            REMAINDER_OUT        <= ZERO_SDATA;

            // Control Outputs
            READY                <= 1'b1;

            // FSM Control
            divider_ctrl_fsm_int <= STARTER_STATE;
          end else if (DATA_A_IN[DATA_SIZE-1] == 1'b0 && DATA_B_IN[DATA_SIZE-1] == 1'b0) begin
            if ($signed(DATA_B_IN) > $signed(index_loop)) begin
              // Data Outputs
              DATA_OUT             <= divider_int;
              REMAINDER_OUT        <= index_loop;

              // Control Outputs
              READY                <= 1'b1;

              // FSM Control
              divider_ctrl_fsm_int <= STARTER_STATE;
            end else begin
              // Data Internal
              divider_int <= $signed(divider_int) + $signed(ONE_SDATA);

              // Control Internal
              index_loop  <= $signed(index_loop) - $signed(DATA_B_IN);
            end
          end else if (DATA_A_IN[DATA_SIZE-1] == 1'b1 && DATA_B_IN[DATA_SIZE-1] == 1'b0) begin
            if ($signed(index_loop) + $signed(DATA_B_IN) > $signed(ZERO_SDATA)) begin
              // Data Outputs
              DATA_OUT             <= divider_int;
              REMAINDER_OUT        <= index_loop;

              // Control Outputs
              READY                <= 1'b1;

              // FSM Control
              divider_ctrl_fsm_int <= STARTER_STATE;
            end else begin
              // Data Internal
              divider_int <= $signed(divider_int) - $signed(ONE_SDATA);

              // Control Internal
              index_loop  <= $signed(index_loop) + $signed(DATA_B_IN);
            end
          end else if (DATA_A_IN[DATA_SIZE-1] == 1'b0 && DATA_B_IN[DATA_SIZE-1] == 1'b1) begin
            if ($signed(index_loop) + $signed(DATA_B_IN) < $signed(ZERO_SDATA)) begin
              // Data Outputs
              DATA_OUT             <= divider_int;
              REMAINDER_OUT        <= index_loop;

              // Control Outputs
              READY                <= 1'b1;

              // FSM Control
              divider_ctrl_fsm_int <= STARTER_STATE;
            end else begin
              // Data Internal
              divider_int <= $signed(divider_int) - $signed(ONE_SDATA);

              // Control Internal
              index_loop  <= $signed(index_loop) + $signed(DATA_B_IN);
            end
          end else if (DATA_A_IN[DATA_SIZE-1] == 1'b1 && DATA_B_IN[DATA_SIZE-1] == 1'b1) begin
            if ($signed(DATA_B_IN) < $signed(index_loop)) begin
              // Data Outputs
              DATA_OUT             <= divider_int;
              REMAINDER_OUT        <= index_loop;

              // Control Outputs
              READY                <= 1'b1;

              // FSM Control
              divider_ctrl_fsm_int <= STARTER_STATE;
            end else begin
              // Data Internal
              divider_int <= $signed(divider_int) + $signed(ONE_SDATA);

              // Control Internal
              index_loop  <= $signed(index_loop) - $signed(DATA_B_IN);
            end
          end

        end
        default: begin
          // FSM Control
          divider_ctrl_fsm_int <= STARTER_STATE;
        end
      endcase
    end
  end

endmodule
