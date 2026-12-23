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

// Control the top synthesis operation through the START and READY handshake.
module accelerator_top_synthesis #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  // Clock and reset for the top synthesis.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the top synthesis.
  input       start,
  output wire ready,

  // Transfer strobes for the W input.
  input w_in_l_enable,
  input w_in_x_enable,

  // Transfer strobes for the W output.
  output wire w_out_l_enable,
  output wire w_out_x_enable,

  // Transfer strobes for the K input.
  input k_in_i_enable,
  input k_in_l_enable,
  input k_in_k_enable,

  // Transfer strobes for the K output.
  output wire k_out_i_enable,
  output wire k_out_l_enable,
  output wire k_out_k_enable,

  // Transfer strobes for the U input.
  input u_in_l_enable,
  input u_in_p_enable,

  // Transfer strobes for the U output.
  output wire u_out_l_enable,
  output wire u_out_p_enable,

  // Transfer strobes for the V input.
  input v_in_l_enable,
  input v_in_s_enable,

  // Transfer strobes for the V output.
  output wire v_out_l_enable,
  output wire v_out_s_enable,

  // Transfer strobes for the D input.
  input d_in_i_enable,
  input d_in_l_enable,
  input d_in_m_enable,

  // Transfer strobes for the D output.
  output wire d_out_i_enable,
  output wire d_out_l_enable,
  output wire d_out_m_enable,

  // Transfer strobes for the B input.
  input b_in_enable,

  // Transfer strobes for the B output.
  output wire b_out_enable,

  // Transfer strobes for the X input.
  input x_in_enable,

  // Transfer strobes for the X output.
  output wire x_out_enable,

  // Transfer strobes for the P input.
  input p_in_i_enable,
  input p_in_y_enable,
  input p_in_k_enable,

  // Transfer strobes for the P output.
  output wire p_out_i_enable,
  output wire p_out_y_enable,
  output wire p_out_k_enable,

  // Transfer strobes for the Q input.
  input q_in_y_enable,
  input q_in_l_enable,

  // Transfer strobes for the Q output.
  output wire q_out_y_enable,
  output wire q_out_l_enable,

  // Transfer strobes for the Y output.
  output wire y_out_enable,

  // DATA
  // Dimension limits for the top synthesis.
  input [CONTROL_SIZE-1:0] size_x_in,
  input [CONTROL_SIZE-1:0] size_y_in,
  input [CONTROL_SIZE-1:0] size_n_in,
  input [CONTROL_SIZE-1:0] size_w_in,
  input [CONTROL_SIZE-1:0] size_l_in,
  input [CONTROL_SIZE-1:0] size_r_in,

  // Input data for the W channel.
  input [DATA_SIZE-1:0] w_in,
  input [DATA_SIZE-1:0] k_in,
  input [DATA_SIZE-1:0] u_in,
  input [DATA_SIZE-1:0] v_in,
  input [DATA_SIZE-1:0] d_in,
  input [DATA_SIZE-1:0] b_in,

  // Input data for the X channel.
  input [DATA_SIZE-1:0] x_in,

  // Input data for the P channel.
  input [DATA_SIZE-1:0] p_in,
  input [DATA_SIZE-1:0] q_in,

  // Output data for the Y channel.
  output wire [DATA_SIZE-1:0] y_out
);

  // Connect the core to its local interface.
  accelerator_top #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_core (
    .*
  );
endmodule
