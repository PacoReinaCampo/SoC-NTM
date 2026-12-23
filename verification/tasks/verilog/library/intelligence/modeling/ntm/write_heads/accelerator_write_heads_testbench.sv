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

// Run the write heads test sequence and check its responses.
module accelerator_write_heads_testbench;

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
  // Clock and reset for the write heads testbench.
  wire clk;
  wire rst;

  // WRITING
  // CONTROL
  // Request and completion handshake for the writing.
  wire start_writing;
  wire ready_writing;

  // Transfer strobes for the M input.
  wire m_in_j_enable_writing;
  wire m_in_k_enable_writing;

  // Transfer strobes for the W input.
  wire w_in_enable_writing;

  // Transfer strobes for the A input.
  wire a_in_enable_writing;

  // Transfer strobes for the W output.
  wire w_out_enable_writing;

  // Transfer strobes for the A output.
  wire a_out_enable_writing;

  // Transfer strobes for the M output.
  wire m_out_j_enable_writing;
  wire m_out_k_enable_writing;

  // DATA
  // Dimension limits for the write heads testbench.
  wire [DATA_SIZE-1:0] size_n_in_writing;
  wire [DATA_SIZE-1:0] size_w_in_writing;

  // Working values for m input writing.
  wire [DATA_SIZE-1:0] m_in_writing;
  wire [DATA_SIZE-1:0] a_in_writing;
  wire [DATA_SIZE-1:0] w_in_writing;

  // Local storage for m output writing.
  wire [DATA_SIZE-1:0] m_out_writing;

  // ERASING
  // CONTROL
  // Request and completion handshake for the erasing.
  wire start_erasing;
  wire ready_erasing;

  // Transfer strobes for the M input.
  wire m_in_j_enable_erasing;
  wire m_in_k_enable_erasing;

  // Transfer strobes for the E input.
  wire e_in_enable_erasing;

  // Transfer strobes for the E output.
  wire e_out_enable_erasing;

  // Transfer strobes for the M output.
  wire m_out_j_enable_erasing;
  wire m_out_k_enable_erasing;

  // DATA
  // Dimension limits for the write heads testbench.
  wire [DATA_SIZE-1:0] size_n_in_erasing;
  wire [DATA_SIZE-1:0] size_w_in_erasing;

  // Working values for m input erasing.
  wire [DATA_SIZE-1:0] m_in_erasing;
  wire [DATA_SIZE-1:0] e_in_erasing;
  wire [DATA_SIZE-1:0] w_in_erasing;

  // Local storage for m output erasing.
  wire [DATA_SIZE-1:0] m_out_erasing;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // STIMULUS
  // Connect the write heads stimulus to its local interface.
  accelerator_write_heads_stimulus #(
    // SYSTEM-SIZE
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE),

    .X(X),
    .Y(Y),
    .N(N),
    .W(W),
    .L(L),
    .R(R)
  ) u_write_heads_stimulus (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .accelerator_write_heads_start(start_writing),
    .accelerator_write_heads_ready(ready_writing),

    .accelerator_write_heads_m_in_j_enable(m_in_j_enable_writing),
    .accelerator_write_heads_m_in_k_enable(m_in_k_enable_writing),

    .accelerator_write_heads_w_in_enable(w_in_enable_writing),

    .accelerator_write_heads_a_in_enable(a_in_enable_writing),

    .accelerator_write_heads_w_out_enable(w_out_enable_writing),

    .accelerator_write_heads_a_out_enable(a_out_enable_writing),

    .accelerator_write_heads_m_out_j_enable(m_out_j_enable_writing),
    .accelerator_write_heads_m_out_k_enable(m_out_k_enable_writing),

    // DATA
    .accelerator_write_heads_size_n_in(size_n_in_writing),
    .accelerator_write_heads_size_w_in(size_w_in_writing),
    .accelerator_write_heads_m_in     (m_in_writing),
    .accelerator_write_heads_a_in     (a_in_writing),
    .accelerator_write_heads_w_in     (w_in_writing),
    .accelerator_write_heads_m_out    (m_out_writing)
  );

  // WRITING
  // Connect the writing to its local interface.
  accelerator_writing #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_writing (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_writing),
    .ready(ready_writing),

    .m_in_j_enable(m_in_j_enable_writing),
    .m_in_k_enable(m_in_k_enable_writing),

    .W_IN_ENABLE(w_in_enable_writing),

    .a_in_enable(a_in_enable_writing),

    .W_OUT_ENABLE(w_out_enable_writing),

    .a_out_enable(a_out_enable_writing),

    .m_out_j_enable(m_out_j_enable_writing),
    .m_out_k_enable(m_out_k_enable_writing),

    // DATA
    .size_n_in(size_n_in_writing),
    .size_w_in(size_w_in_writing),

    .m_in(m_in_writing),
    .a_in(a_in_writing),
    .w_in(w_in_writing),

    .m_out(m_out_writing)
  );

  // ERASING
  // Connect the erasing to its local interface.
  accelerator_erasing #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_erasing (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_erasing),
    .ready(ready_erasing),

    .m_in_j_enable(m_in_j_enable_erasing),
    .m_in_k_enable(m_in_k_enable_erasing),

    .e_in_enable(e_in_enable_erasing),

    .e_out_enable(e_out_enable_erasing),

    .m_out_j_enable(m_out_j_enable_erasing),
    .m_out_k_enable(m_out_k_enable_erasing),

    // DATA
    .size_n_in(size_n_in_erasing),
    .size_w_in(size_w_in_erasing),

    .m_in(m_in_erasing),
    .e_in(e_in_erasing),
    .w_in(w_in_erasing),

    .m_out(m_out_erasing)
  );

endmodule
