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

// Control the memory stimulus operation through the START and READY handshake.
module accelerator_memory_stimulus #(
  // SYSTEM-SIZE
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4,

  // Configured dimensions for the test data.
  parameter X = 64,
  parameter Y = 64,
  parameter N = 64,
  parameter W = 64,
  parameter L = 64,
  parameter R = 64
) (
  // GLOBAL
  // Clock and reset for the memory stimulus.
  output clk,
  output rst,

  // MEMORY STIMULUS
  // CONTROL
  // Request and completion signals for the accelerator memory.
  output accelerator_memory_start,
  input  accelerator_memory_ready,

  // Enable transfers on the accelerator memory k in path.
  output accelerator_memory_k_in_enable,
  output accelerator_memory_s_in_enable,

  // Enable transfers on the accelerator memory k output path.
  input accelerator_memory_k_out_enable,
  input accelerator_memory_s_out_enable,

  // Enable transfers on the accelerator memory m input j path.
  output accelerator_memory_m_in_j_enable,
  output accelerator_memory_m_in_k_enable,

  // Enable transfers on the accelerator memory m output j path.
  input accelerator_memory_m_out_j_enable,
  input accelerator_memory_m_out_k_enable,

  // Enable transfers on the accelerator memory w in path.
  output accelerator_memory_w_in_enable,
  input  accelerator_memory_w_out_enable,

  // DATA
  // Operand dimensions for the accelerator memory.
  output [DATA_SIZE-1:0] accelerator_memory_size_n_in,
  output [DATA_SIZE-1:0] accelerator_memory_size_w_in,

  // Interface values for accelerator memory k in.
  output [DATA_SIZE-1:0] accelerator_memory_k_in,
  output [DATA_SIZE-1:0] accelerator_memory_beta_in,
  output [DATA_SIZE-1:0] accelerator_memory_g_in,
  output [DATA_SIZE-1:0] accelerator_memory_s_in,
  output [DATA_SIZE-1:0] accelerator_memory_gamma_in,

  // Interface values for accelerator memory m in.
  output [DATA_SIZE-1:0] accelerator_memory_m_in,
  output [DATA_SIZE-1:0] accelerator_memory_w_in,

  // Interface value for accelerator memory w output.
  input [DATA_SIZE-1:0] accelerator_memory_w_out
);

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

endmodule
