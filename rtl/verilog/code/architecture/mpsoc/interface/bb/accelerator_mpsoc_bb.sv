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


// openMSP430 BackBone. PER_ADDR carries byte address bits 14:1.
module accelerator_mpsoc_bb #(
  // Select the enabled datapath and its configuration.
  parameter                ENABLE_ACCELERATOR_TOP = 1'b1,
  parameter         [31:0] BASE_ADDR              = 32'h00000000,
  parameter integer        SIZE_T                 = 3,
  parameter                USE_LSTM               = 0
) (
  // Interface values for mclk.
  input  wire        mclk,
  input  wire        puc_rst,
  input  wire [13:0] per_addr,
  input  wire        per_en,
  input  wire [ 1:0] per_we,
  input  wire [15:0] per_din,
  output wire [15:0] per_dout,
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
  wire        rst_n = ~puc_rst;

  // Local storage for offset.
  wire [31:0] offset = {17'b0, per_addr, 1'b0} - BASE_ADDR;
  assign addr      = {offset[31:2], 2'b00};
  assign wdata     = {per_din, per_din};
  assign wr        = |per_we;
  assign strb      = offset[1] ? {per_we, 2'b00} : {2'b00, per_we};
  assign access_en = rst_n && per_en;
  assign per_dout  = access_en && !wr && !error ? (offset[1] ? rdata[31:16] : rdata[15:0]) : 16'b0;

  // Connect the register transactions to the bus adapter.
  accelerator_mpsoc #(
    .ENABLE_ACCELERATOR_TOP(ENABLE_ACCELERATOR_TOP),
    .SIZE_T                (SIZE_T),
    .USE_LSTM              (USE_LSTM)
  ) u_registers (
    .clk      (mclk),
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
