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


// Wishbone classic, byte addresses. ACK and ERR are mutually exclusive.
module accelerator_mpsoc_wb #(
  // Select the enabled datapath and its configuration.
  parameter                ENABLE_ACCELERATOR_TOP = 1'b1,
  parameter         [31:0] BASE_ADDR              = 32'h00000000,
  parameter integer        SIZE_T                 = 3,
  parameter                USE_LSTM               = 0
) (
  // Clock, reset and transfer signals for the MPSoC wb.
  input  wire        clk_i,
  input  wire        rst_i,
  input  wire [31:0] adr_i,
  input  wire [31:0] dat_i,
  input  wire [ 3:0] sel_i,
  input  wire        we_i,
  input  wire        cyc_i,
  input  wire        stb_i,
  output wire [31:0] dat_o,
  output wire        ack_o,
  output wire        err_o,
  output wire        irq
);
  // Local register interface and transaction state.
  wire [31:0] addr;
  wire [31:0] wdata;
  wire [31:0] rdata;
  wire [ 3:0] strb;
  wire        access_en;
  wire        wr;
  wire        error;
  wire        rst_n = ~rst_i;

  assign addr      = adr_i - BASE_ADDR;
  assign wdata     = dat_i;
  assign wr        = we_i;
  assign strb      = sel_i;
  assign access_en = rst_n && cyc_i && stb_i;
  assign ack_o     = access_en && !error;
  assign err_o     = access_en && error;
  assign dat_o     = ack_o && !we_i ? rdata : 0;

  // Connect the register transactions to the bus adapter.
  accelerator_mpsoc #(
    .ENABLE_ACCELERATOR_TOP(ENABLE_ACCELERATOR_TOP),
    .SIZE_T                (SIZE_T),
    .USE_LSTM              (USE_LSTM)
  ) u_registers (
    .clk      (clk_i),
    .rst_n    (rst_n),
    .access_en(access_en),
    .wr       (wr),
    .addr     (addr),
    .wdata    (wdata),
    .strb     (strb),
    .rdata    (rdata),
    .error    (error),
    .irq      (irq)
  );

endmodule
