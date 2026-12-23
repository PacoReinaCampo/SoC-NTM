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


// TileLink-UL. One outstanding Get, PutFullData or PutPartialData.
module accelerator_mpsoc_tl #(
  // Select the enabled datapath and its configuration.
  parameter                ENABLE_ACCELERATOR_TOP = 1'b1,
  parameter         [31:0] BASE_ADDR              = 32'h00000000,
  parameter integer        SIZE_T                 = 3,
  parameter                USE_LSTM               = 0
) (
  // Clock, reset and transfer signals for the MPSoC tl.
  input  wire        clk,
  input  wire        rst,
  input  wire        a_valid,
  input  wire [ 2:0] a_opcode,
  input  wire [ 2:0] a_param,
  input  wire [ 2:0] a_size,
  input  wire [ 3:0] a_source,
  input  wire [31:0] a_address,
  input  wire [ 3:0] a_mask,
  input  wire [31:0] a_data,
  input  wire        a_corrupt,
  output wire        a_ready,
  output wire        d_valid,
  output wire [ 2:0] d_opcode,
  output wire [ 1:0] d_param,
  output wire [ 2:0] d_size,
  output wire [ 3:0] d_source,
  output wire        d_sink,
  output wire        d_denied,
  output wire [31:0] d_data,
  output wire        d_corrupt,
  output wire        irq,
  input  wire        d_ready
);
  // Local register interface and transaction state.
  wire [31:0] addr;
  wire [31:0] wdata;
  wire [31:0] rdata;
  wire [ 3:0] strb;
  wire        access_en;
  wire        wr;
  wire        error;
  wire        rst_n = ~rst;

  // Working values for valid.
  reg        valid;
  reg        denied;
  reg        is_get;
  reg [ 2:0] size_q;
  reg [ 3:0] source_q;
  reg [31:0] data_q;
  reg [ 3:0] lanes;

  // Decode the selected operation and drive the corresponding outputs.
  always @* begin : p_decode
    case (a_size)
      0:       lanes = 4'b0001 << a_address[1:0];
      1:       lanes = a_address[0] ? 0 : (4'b0011 << a_address[1:0]);
      2:       lanes = a_address[1:0] == 0 ? 4'b1111 : 0;
      default: lanes = 0;
    endcase
  end

  // Local storage for bad.
  wire bad;
  assign bad = a_corrupt || a_param != 0 || lanes == 0 || (a_opcode != 0 && a_opcode != 1 && a_opcode != 4) ||
    (a_opcode == 1 ? ((a_mask & ~lanes) != 0) : a_mask != lanes);

  assign a_ready   = rst_n && !valid;
  assign access_en = a_valid && a_ready && !bad;
  assign addr      = {a_address[31:2], 2'b00} - BASE_ADDR;
  assign wdata     = a_data;
  assign wr        = a_opcode != 4;
  assign strb      = a_mask;
  assign d_valid   = valid;
  assign d_denied  = denied;
  assign d_corrupt = denied && is_get;
  assign d_source  = source_q;
  assign d_opcode  = is_get ? 3'd1 : 3'd0;
  assign d_param   = 0;
  assign d_size    = size_q;
  assign d_sink    = 0;
  assign d_data    = data_q;

  // Sequence the MPSoC tl operations.
  always @(posedge clk or negedge rst_n) begin : p_control
    if (!rst_n) begin
      valid    <= 0;
      denied   <= 0;
      is_get   <= 0;
      data_q   <= 0;
      size_q   <= 0;
      source_q <= 0;
    end else if (a_valid && a_ready) begin
      valid    <= 1;
      is_get   <= !wr;
      denied   <= error || bad;
      data_q   <= wr || error || bad ? 0 : rdata;
      size_q   <= a_size;
      source_q <= a_source;
    end else if (d_ready) valid <= 0;
  end

  // Connect the register transactions to the bus adapter.
  accelerator_mpsoc #(
    .ENABLE_ACCELERATOR_TOP(ENABLE_ACCELERATOR_TOP),
    .SIZE_T                (SIZE_T),
    .USE_LSTM              (USE_LSTM)
  ) u_registers (
    .clk      (clk),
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
