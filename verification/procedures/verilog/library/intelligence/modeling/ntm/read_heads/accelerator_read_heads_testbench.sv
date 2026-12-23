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

// Run the read heads test sequence and check its responses.
module accelerator_read_heads_testbench;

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
  // Clock and reset for the read heads testbench.
  wire clk;
  wire rst;

  // READING
  // CONTROL
  // Request and completion handshake for the reading.
  wire start_reading;
  wire ready_reading;

  // Transfer strobes for the M input.
  wire m_in_j_enable_reading;
  wire m_in_k_enable_reading;

  // Transfer strobes for the M output.
  wire m_out_j_enable_reading;
  wire m_out_k_enable_reading;

  // Transfer strobes for the R output.
  wire r_out_enable_reading;

  // DATA
  // Dimension limits for the read heads testbench.
  wire [DATA_SIZE-1:0] size_n_in_reading;
  wire [DATA_SIZE-1:0] size_w_in_reading;

  // Working values for w input reading.
  wire [DATA_SIZE-1:0] w_in_reading;
  wire [DATA_SIZE-1:0] m_in_reading;

  // Local storage for r output reading.
  wire [DATA_SIZE-1:0] r_out_reading;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // STIMULUS
  // Connect the read heads stimulus to its local interface.
  accelerator_read_heads_stimulus #(
    // SYSTEM-SIZE
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE),

    .X(X),
    .Y(Y),
    .N(N),
    .W(W),
    .L(L),
    .R(R)
  ) u_read_heads_stimulus (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .accelerator_read_heads_start(start_reading),
    .accelerator_read_heads_ready(ready_reading),

    .accelerator_read_heads_m_in_j_enable(m_in_j_enable_reading),
    .accelerator_read_heads_m_in_k_enable(m_in_k_enable_reading),

    .accelerator_read_heads_m_out_j_enable(m_out_j_enable_reading),
    .accelerator_read_heads_m_out_k_enable(m_out_k_enable_reading),

    .accelerator_read_heads_r_out_enable(r_out_enable_reading),

    // DATA
    .accelerator_read_heads_size_n_in(size_n_in_reading),
    .accelerator_read_heads_size_w_in(size_w_in_reading),

    .accelerator_read_heads_w_in(w_in_reading),
    .accelerator_read_heads_m_in(m_in_reading),

    .accelerator_read_heads_r_out(r_out_reading)
  );

  // READING
  // Connect the reading to its local interface.
  accelerator_reading #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_reading (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_reading),
    .ready(ready_reading),

    .m_in_j_enable(m_in_j_enable_reading),
    .m_in_k_enable(m_in_k_enable_reading),

    .m_out_j_enable(m_out_j_enable_reading),
    .m_out_k_enable(m_out_k_enable_reading),

    .R_OUT_ENABLE(r_out_enable_reading),

    // DATA
    .size_n_in(size_n_in_reading),
    .size_w_in(size_w_in_reading),

    .w_in(w_in_reading),
    .m_in(m_in_reading),

    .r_out(r_out_reading)
  );

endmodule
