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

// SIMD: both lanes accept commands, dimensions and sample strobes together.
// A rejected broadcast must not commit on either lane. IRQ means both are done.
// Byte address bit 8 selects the bank (0x000 or 0x100). Keep upper bits for range checks.
module accelerator_soc #(
  // Select the enabled datapath and its configuration.
  parameter         ENABLE_ACCELERATOR_TOP = 1'b1,
  parameter integer SIZE_T                 = 3,
  parameter         USE_LSTM               = 0
) (
  // Clock, reset and transfer signals for the SoC.
  input  wire        clk,
  input  wire        rst_n,
  input  wire        access_en,
  input  wire        wr,
  input  wire [31:0] addr,
  input  wire [31:0] wdata,
  input  wire [ 3:0] strb,
  output wire [31:0] rdata,
  output wire        error,
  output wire        irq
);
  // Working values for offset.
  wire [31:0] offset = addr & 32'hfffffeff;
  wire [31:0] data                         [0:1];
  wire [ 1:0] fault;
  wire [ 1:0] done;

  assign rdata = data[addr[8]];
  // Local storage for broadcast.
  wire broadcast = wr && (offset == 32'h08 || offset == 32'h14 || offset == 32'h18);
  assign error = broadcast ? |fault : fault[addr[8]];
  assign irq   = &done;

  // Replicate the lane logic for each configured index.
  for (genvar i = 0; i < 2; i = i + 1) begin : gen_lanes
    // Local storage for enable.
    wire enable = access_en && (broadcast || addr[8] == i) && !error;
    // Connect the register transactions to the bus adapter.
    accelerator_pu #(
      .ENABLE_ACCELERATOR_TOP(ENABLE_ACCELERATOR_TOP),
      .SIZE_T                (SIZE_T),
      .USE_LSTM              (USE_LSTM)
    ) u_registers (
      .clk      (clk),
      .rst_n    (rst_n),
      .access_en(enable),
      .wr       (wr),
      .addr     (offset),
      .wdata    (wdata),
      .strb     (strb),
      .rdata    (data[i]),
      .error    (fault[i]),
      .irq      (done[i])
    );
  end
endmodule
