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


// AMBA AHB. One pipelined address stage, byte/halfword/word transfers and two-cycle ERROR.
module accelerator_mpsoc_ahb4 #(
  // Select the enabled datapath and its configuration.
  parameter                ENABLE_ACCELERATOR_TOP = 1'b1,
  parameter         [31:0] BASE_ADDR              = 32'h00000000,
  parameter integer        SIZE_T                 = 3,
  parameter                USE_LSTM               = 0
) (
  // Clock, reset and transfer signals for the MPSoC AHB4.
  input  wire        hclk,
  input  wire        hresetn,
  input  wire        hsel,
  input  wire [31:0] haddr,
  input  wire [ 1:0] htrans,
  input  wire        hwrite,
  input  wire [ 2:0] hsize,
  input  wire [ 2:0] hburst,
  input  wire [ 3:0] hprot,
  input  wire        hmastlock,
  input  wire        hready,
  input  wire [31:0] hwdata,
  output wire [31:0] hrdata,
  output wire        hreadyout,
  output wire        hresp,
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
  wire        rst_n = hresetn;

  // Working values for active.
  reg        active;
  reg        write_q;
  reg        second;
  reg [31:0] address_q;
  reg [ 3:0] lanes;

  assign addr      = {address_q[31:2], 2'b00};
  assign wr        = write_q;
  assign strb      = lanes;
  assign wdata     = hwdata;
  assign hresp     = active && (second || error || lanes == 0);
  assign hreadyout = !hresp || second;
  assign access_en = active && hready && !hresp;
  assign hrdata    = active && !wr && !hresp ? rdata : 0;

  // Sequence the MPSoC AHB4 operations.
  always @(posedge hclk or negedge rst_n) begin : p_control
    if (!rst_n) begin
      active    <= 0;
      second    <= 0;
      write_q   <= 0;
      address_q <= 0;
      lanes     <= 0;
    end else if (hresp && !second) begin
      second <= 1;
    end else if (hready) begin
      active    <= hsel && htrans[1];
      second    <= 0;
      address_q <= haddr - BASE_ADDR;
      write_q   <= hwrite;
      case (hsize)
        0:       lanes <= 4'b0001 << haddr[1:0];
        1:       lanes <= haddr[0] ? 0 : (4'b0011 << haddr[1:0]);
        2:       lanes <= haddr[1:0] == 0 ? 4'b1111 : 0;
        default: lanes <= 0;
      endcase
    end
  end

  // Connect the register transactions to the bus adapter.
  accelerator_mpsoc #(
    .ENABLE_ACCELERATOR_TOP(ENABLE_ACCELERATOR_TOP),
    .SIZE_T                (SIZE_T),
    .USE_LSTM              (USE_LSTM)
  ) u_registers (
    .clk      (hclk),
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
