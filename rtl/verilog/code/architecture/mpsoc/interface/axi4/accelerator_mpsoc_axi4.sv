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


// AXI4. Independent AW/W buffers, 32-bit FIXED and INCR bursts. Other types return SLVERR.
module accelerator_mpsoc_axi4 #(
  // Select the enabled datapath and its configuration.
  parameter                ENABLE_ACCELERATOR_TOP = 1'b1,
  parameter         [31:0] BASE_ADDR              = 32'h00000000,
  parameter integer        SIZE_T                 = 3,
  parameter                USE_LSTM               = 0
) (
  // Clock, reset and transfer signals for the MPSoC AXI4.
  input  wire        aclk,
  input  wire        aresetn,
  input  wire [ 3:0] awid,
  input  wire [31:0] awaddr,
  input  wire [ 7:0] awlen,
  input  wire [ 2:0] awsize,
  input  wire [ 1:0] awburst,
  input  wire        awlock,
  input  wire [ 3:0] awcache,
  input  wire [ 2:0] awprot,
  input  wire [ 3:0] awqos,
  input  wire [ 3:0] awregion,
  input  wire        awvalid,
  output wire        awready,
  input  wire [31:0] wdata,
  input  wire [ 3:0] wstrb,
  input  wire        wlast,
  input  wire        wvalid,
  output wire        wready,
  output wire [ 3:0] bid,
  output wire [ 1:0] bresp,
  output wire        bvalid,
  input  wire        bready,
  input  wire [ 3:0] arid,
  input  wire [31:0] araddr,
  input  wire [ 7:0] arlen,
  input  wire [ 2:0] arsize,
  input  wire [ 1:0] arburst,
  input  wire        arlock,
  input  wire [ 3:0] arcache,
  input  wire [ 2:0] arprot,
  input  wire [ 3:0] arqos,
  input  wire [ 3:0] arregion,
  input  wire        arvalid,
  output wire        arready,
  output wire [ 3:0] rid,
  output wire [31:0] rdata,
  output wire [ 1:0] rresp,
  output wire        rlast,
  output wire        rvalid,
  input  wire        rready,
  output wire        irq
);
  // Address and associated transfer fields.
  wire [31:0] addr;
  wire [31:0] reg_wdata;
  wire [31:0] reg_rdata;
  wire [ 3:0] strb;
  wire        access_en;
  wire        wr;
  wire        error;
  wire        rst_n = aresetn;

  // Working values for aw full.
  reg        aw_full;
  reg        w_full;
  reg        ar_full;
  reg        b_full;
  reg        r_full;
  reg [31:0] wa;
  reg [31:0] ra;
  reg [31:0] wd;
  reg [31:0] rd;
  reg [ 7:0] wl;
  reg [ 7:0] rl;
  reg [ 3:0] wid;
  reg [ 3:0] rid_q;
  reg [ 3:0] ws;
  reg        last_q;
  reg        last_read;
  reg        wi;
  reg        ri;
  reg        bad_w;
  reg        bad_r;
  reg        fault;
  reg        b_error;
  reg        r_error;

  // Working values for commit.
  wire commit = aw_full && w_full;
  wire fetch = ar_full && !r_full && !commit;
  wire malformed = last_q != (wl == 0);
  assign awready   = rst_n && !aw_full && !b_full;
  assign wready    = rst_n && !w_full && !b_full;
  assign arready   = rst_n && !ar_full && !r_full;
  assign bvalid    = b_full;
  assign bresp     = {b_error, 1'b0};
  assign bid       = wid;
  assign rvalid    = r_full;
  assign rlast     = last_read;
  assign rresp     = {r_error, 1'b0};
  assign rid       = rid_q;
  assign rdata     = rd;
  assign wr        = commit;
  assign addr      = (commit ? wa : ra) - BASE_ADDR;
  assign reg_wdata = wd;
  assign strb      = ws;
  assign access_en = (commit && !bad_w && !malformed) || (fetch && !bad_r);

  // Sequence the MPSoC AXI4 operations.
  always @(posedge aclk or negedge rst_n) begin : p_control
    if (!rst_n) begin
      aw_full   <= 0;
      w_full    <= 0;
      ar_full   <= 0;
      b_full    <= 0;
      r_full    <= 0;
      last_read <= 0;
      b_error   <= 0;
      r_error   <= 0;
      wid       <= 0;
      rid_q     <= 0;
      rd        <= 0;
      wa        <= 0;
      ra        <= 0;
      wl        <= 0;
      rl        <= 0;
      wd        <= 0;
      ws        <= 0;
      last_q    <= 0;
      wi        <= 0;
      ri        <= 0;
      bad_w     <= 0;
      bad_r     <= 0;
      fault     <= 0;
    end else begin
      if (bready) b_full <= 0;
      if (rready) r_full <= 0;

      if (awready && awvalid) begin
        aw_full <= 1;
        wa      <= awaddr;
        wid     <= awid;
        wl      <= awlen;
        wi      <= awburst[0];
        bad_w   <= awlock || awburst[1] || awsize != 2 || awaddr[1:0] != 0;
        fault   <= 0;
      end
      if (wready && wvalid) begin
        w_full <= 1;
        wd     <= wdata;
        ws     <= wstrb;
        last_q <= wlast;
      end
      if (arready && arvalid) begin
        ar_full <= 1;
        ra      <= araddr;
        rid_q   <= arid;
        rl      <= arlen;
        ri      <= arburst[0];
        bad_r   <= arlock || arburst[1] || arsize != 2 || araddr[1:0] != 0;
      end

      if (commit) begin
        w_full <= 0;
        fault  <= fault || error;
        if (wl == 0 || last_q) begin
          b_full  <= 1;
          b_error <= bad_w || malformed || error || fault;
          aw_full <= 0;
        end else begin
          wl <= wl - 1'b1;
          if (wi) wa <= wa + 4;
        end
      end
      if (fetch) begin
        r_full    <= 1;
        rd        <= bad_r || error ? 0 : reg_rdata;
        r_error   <= bad_r || error;
        last_read <= rl == 0;
        if (rl == 0) ar_full <= 0;
        else begin
          rl <= rl - 1'b1;
          if (ri) ra <= ra + 4;
        end
      end
    end
  end

  // Connect the register transactions to the bus adapter.
  accelerator_mpsoc #(
    .ENABLE_ACCELERATOR_TOP(ENABLE_ACCELERATOR_TOP),
    .SIZE_T                (SIZE_T),
    .USE_LSTM              (USE_LSTM)
  ) u_registers (
    .clk      (aclk),
    .rst_n    (rst_n),
    .access_en(access_en),
    .wr       (wr),
    .addr     (addr),
    .wdata    (reg_wdata),
    .strb     (strb),
    .rdata    (reg_rdata),
    .error    (error),
    .irq      (irq)
  );

endmodule
