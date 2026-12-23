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

// Run the memory test sequence and check its responses.
module accelerator_memory_testbench;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  // SYSTEM-SIZE
  parameter DATA_SIZE = 64;
  parameter CONTROL_SIZE = 4;

  // Configured dimensions for the test data.
  parameter X = 64;
  parameter Y = 64;
  parameter N = 64;
  parameter W = 64;
  parameter L = 64;
  parameter R = 64;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // GLOBAL
  // Clock and reset for the memory testbench.
  wire clk;
  wire rst;

  // ADDRESSING
  // CONTROL
  // Request and completion handshake for the addressing.
  wire start_addressing;
  wire ready_addressing;

  // Transfer strobes for the K input.
  wire k_in_enable_addressing;
  wire s_in_enable_addressing;

  // Transfer strobes for the K output.
  wire k_out_enable_addressing;
  wire s_out_enable_addressing;

  // Transfer strobes for the M input.
  wire m_in_j_enable_addressing;
  wire m_in_k_enable_addressing;

  // Transfer strobes for the M output.
  wire m_out_j_enable_addressing;
  wire m_out_k_enable_addressing;

  // Transfer strobes for the W input.
  wire w_in_enable_addressing;
  wire w_out_enable_addressing;

  // DATA
  // Dimension limits for the memory testbench.
  wire [DATA_SIZE-1:0] size_n_in_addressing;
  wire [DATA_SIZE-1:0] size_w_in_addressing;

  // Working values for k input addressing.
  wire [DATA_SIZE-1:0] k_in_addressing;
  wire [DATA_SIZE-1:0] beta_in_addressing;
  wire [DATA_SIZE-1:0] g_in_addressing;
  wire [DATA_SIZE-1:0] s_in_addressing;
  wire [DATA_SIZE-1:0] gamma_in_addressing;

  // Working values for m input addressing.
  wire [DATA_SIZE-1:0] m_in_addressing;
  wire [DATA_SIZE-1:0] w_in_addressing;

  // Local storage for w output addressing.
  wire [DATA_SIZE-1:0] w_out_addressing;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // STIMULUS
  // Connect the memory stimulus to its local interface.
  accelerator_memory_stimulus #(
    // SYSTEM-SIZE
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE),

    .X(X),
    .Y(Y),
    .N(N),
    .W(W),
    .L(L),
    .R(R)
  ) u_memory_stimulus (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .accelerator_memory_start(start_addressing),
    .accelerator_memory_ready(ready_addressing),

    .accelerator_memory_k_in_enable(k_in_enable_addressing),
    .accelerator_memory_s_in_enable(s_in_enable_addressing),

    .accelerator_memory_k_out_enable(k_out_enable_addressing),
    .accelerator_memory_s_out_enable(s_out_enable_addressing),

    .accelerator_memory_m_in_j_enable(m_in_j_enable_addressing),
    .accelerator_memory_m_in_k_enable(m_in_k_enable_addressing),

    .accelerator_memory_m_out_j_enable(m_out_j_enable_addressing),
    .accelerator_memory_m_out_k_enable(m_out_k_enable_addressing),

    .accelerator_memory_w_in_enable (w_in_enable_addressing),
    .accelerator_memory_w_out_enable(w_out_enable_addressing),

    // DATA
    .accelerator_memory_size_n_in(size_n_in_addressing),
    .accelerator_memory_size_w_in(size_w_in_addressing),

    .accelerator_memory_k_in    (k_in_addressing),
    .accelerator_memory_beta_in (beta_in_addressing),
    .accelerator_memory_g_in    (g_in_addressing),
    .accelerator_memory_s_in    (s_in_addressing),
    .accelerator_memory_gamma_in(gamma_in_addressing),

    .accelerator_memory_m_in(m_in_addressing),
    .accelerator_memory_w_in(w_in_addressing),

    .accelerator_memory_w_out(w_out_addressing)
  );

  // ADDRESSING
  // Connect the addressing to its local interface.
  accelerator_addressing #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_addressing (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_addressing),
    .ready(ready_addressing),

    .K_IN_ENABLE(k_in_enable_addressing),
    .S_IN_ENABLE(s_in_enable_addressing),

    .K_OUT_ENABLE(k_out_enable_addressing),
    .S_OUT_ENABLE(s_out_enable_addressing),

    .m_in_j_enable(m_in_j_enable_addressing),
    .m_in_k_enable(m_in_k_enable_addressing),

    .m_out_j_enable(m_out_j_enable_addressing),
    .m_out_k_enable(m_out_k_enable_addressing),

    .W_IN_ENABLE (w_in_enable_addressing),
    .W_OUT_ENABLE(w_out_enable_addressing),

    // DATA
    .size_n_in(size_n_in_addressing),
    .size_w_in(size_w_in_addressing),

    .k_in    (k_in_addressing),
    .beta_in (beta_in_addressing),
    .g_in    (g_in_addressing),
    .s_in    (s_in_addressing),
    .gamma_in(gamma_in_addressing),

    .m_in(m_in_addressing),
    .w_in(w_in_addressing),

    .w_out(w_out_addressing)
  );

endmodule
