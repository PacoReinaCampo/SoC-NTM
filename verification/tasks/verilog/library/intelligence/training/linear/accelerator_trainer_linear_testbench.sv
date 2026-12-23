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

// Run the trainer linear test sequence and check its responses.
module accelerator_trainer_linear_testbench;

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
  // Clock and reset for the trainer linear testbench.
  wire clk;
  wire rst;

  // CONTROLLER
  // CONTROL
  // Request and completion handshake for the controller.
  wire start_controller;
  wire ready_controller;

  // Transfer strobes for the W input.
  wire w_in_l_enable_controller;
  wire w_in_x_enable_controller;

  // Transfer strobes for the K input.
  wire k_in_i_enable_controller;
  wire k_in_l_enable_controller;
  wire k_in_k_enable_controller;

  // Transfer strobes for the U input.
  wire u_in_l_enable_controller;
  wire u_in_p_enable_controller;

  // Transfer strobes for the B input.
  wire b_in_enable_controller;

  // Transfer strobes for the X input.
  wire x_in_enable_controller;

  // Transfer strobes for the X output.
  wire x_out_enable_controller;

  // Transfer strobes for the R input.
  wire r_in_i_enable_controller;
  wire r_in_k_enable_controller;

  // Transfer strobes for the R output.
  wire r_out_i_enable_controller;
  wire r_out_k_enable_controller;

  // Transfer strobes for the H input.
  wire h_in_enable_controller;

  // Transfer strobes for the W output.
  wire w_out_l_enable_controller;
  wire w_out_x_enable_controller;

  // Transfer strobes for the K output.
  wire k_out_i_enable_controller;
  wire k_out_l_enable_controller;
  wire k_out_k_enable_controller;

  // Transfer strobes for the U output.
  wire u_out_l_enable_controller;
  wire u_out_p_enable_controller;

  // Transfer strobes for the B output.
  wire b_out_enable_controller;

  // Transfer strobes for the H output.
  wire h_out_enable_controller;

  // DATA
  // Dimension limits for the trainer linear testbench.
  wire [DATA_SIZE-1:0] size_x_in_controller;
  wire [DATA_SIZE-1:0] size_w_in_controller;
  wire [DATA_SIZE-1:0] size_l_in_controller;
  wire [DATA_SIZE-1:0] size_r_in_controller;

  // Input data on the controller W channel.
  wire [DATA_SIZE-1:0] w_in_controller;
  wire [DATA_SIZE-1:0] k_in_controller;
  wire [DATA_SIZE-1:0] u_in_controller;
  wire [DATA_SIZE-1:0] b_in_controller;

  // Input data on the controller X channel.
  wire [DATA_SIZE-1:0] x_in_controller;
  wire [DATA_SIZE-1:0] r_in_controller;
  wire [DATA_SIZE-1:0] h_in_controller;

  // Output data on the controller W channel.
  wire [DATA_SIZE-1:0] w_out_controller;
  wire [DATA_SIZE-1:0] k_out_controller;
  wire [DATA_SIZE-1:0] u_out_controller;
  wire [DATA_SIZE-1:0] b_out_controller;

  // Output data on the controller H channel.
  wire [DATA_SIZE-1:0] h_out_controller;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // STIMULUS
  // Connect the trainer linear stimulus to its local interface.
  accelerator_trainer_linear_stimulus #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_trainer_linear_stimulus (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .accelerator_trainer_linear_start(start_controller),
    .accelerator_trainer_linear_ready(ready_controller),

    .accelerator_trainer_linear_w_in_l_enable(w_in_l_enable_controller),
    .accelerator_trainer_linear_w_in_x_enable(w_in_x_enable_controller),

    .accelerator_trainer_linear_k_in_i_enable(k_in_i_enable_controller),
    .accelerator_trainer_linear_k_in_l_enable(k_in_l_enable_controller),
    .accelerator_trainer_linear_k_in_k_enable(k_in_k_enable_controller),

    .accelerator_trainer_linear_u_in_l_enable(u_in_l_enable_controller),
    .accelerator_trainer_linear_u_in_p_enable(u_in_p_enable_controller),

    .accelerator_trainer_linear_b_in_enable(b_in_enable_controller),

    .accelerator_trainer_linear_x_in_enable(x_in_enable_controller),

    .accelerator_trainer_linear_x_out_enable(x_out_enable_controller),

    .accelerator_trainer_linear_r_in_i_enable(r_in_i_enable_controller),
    .accelerator_trainer_linear_r_in_k_enable(r_in_k_enable_controller),

    .accelerator_trainer_linear_r_out_i_enable(r_out_i_enable_controller),
    .accelerator_trainer_linear_r_out_k_enable(r_out_k_enable_controller),

    .accelerator_trainer_linear_h_in_enable(h_in_enable_controller),

    .accelerator_trainer_linear_w_out_l_enable(w_out_l_enable_controller),
    .accelerator_trainer_linear_w_out_x_enable(w_out_x_enable_controller),

    .accelerator_trainer_linear_k_out_i_enable(k_out_i_enable_controller),
    .accelerator_trainer_linear_k_out_l_enable(k_out_l_enable_controller),
    .accelerator_trainer_linear_k_out_k_enable(k_out_k_enable_controller),

    .accelerator_trainer_linear_u_out_l_enable(u_out_l_enable_controller),
    .accelerator_trainer_linear_u_out_p_enable(u_out_p_enable_controller),

    .accelerator_trainer_linear_b_out_enable(b_out_enable_controller),

    .accelerator_trainer_linear_h_out_enable(h_out_enable_controller),

    // DATA
    .accelerator_trainer_linear_size_x_in(size_x_in_controller),
    .accelerator_trainer_linear_size_w_in(size_w_in_controller),
    .accelerator_trainer_linear_size_l_in(size_l_in_controller),
    .accelerator_trainer_linear_size_r_in(size_r_in_controller),

    .accelerator_trainer_linear_w_in(w_in_controller),
    .accelerator_trainer_linear_k_in(k_in_controller),
    .accelerator_trainer_linear_u_in(u_in_controller),
    .accelerator_trainer_linear_b_in(b_in_controller),

    .accelerator_trainer_linear_x_in(x_in_controller),
    .accelerator_trainer_linear_r_in(r_in_controller),
    .accelerator_trainer_linear_h_in(h_in_controller),

    .accelerator_trainer_linear_w_out(w_out_controller),
    .accelerator_trainer_linear_k_out(k_out_controller),
    .accelerator_trainer_linear_u_out(u_out_controller),
    .accelerator_trainer_linear_b_out(b_out_controller),

    .accelerator_trainer_linear_h_out(h_out_controller)
  );

  // CONTROLLER
  // Connect the accelerator controller to its local interface.
  accelerator_controller #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_accelerator_controller (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_controller),
    .ready(ready_controller),

    .w_in_l_enable(w_in_l_enable_controller),
    .w_in_x_enable(w_in_x_enable_controller),

    .k_in_i_enable(k_in_i_enable_controller),
    .k_in_l_enable(k_in_l_enable_controller),
    .k_in_k_enable(k_in_k_enable_controller),

    .u_in_l_enable(u_in_l_enable_controller),
    .u_in_p_enable(u_in_p_enable_controller),

    .b_in_enable(b_in_enable_controller),

    .x_in_enable(x_in_enable_controller),

    .x_out_enable(x_out_enable_controller),

    .r_in_i_enable(r_in_i_enable_controller),
    .r_in_k_enable(r_in_k_enable_controller),

    .r_out_i_enable(r_out_i_enable_controller),
    .r_out_k_enable(r_out_k_enable_controller),

    .h_in_enable(h_in_enable_controller),

    .w_out_l_enable(w_out_l_enable_controller),
    .w_out_x_enable(w_out_x_enable_controller),

    .k_out_i_enable(k_out_i_enable_controller),
    .k_out_l_enable(k_out_l_enable_controller),
    .k_out_k_enable(k_out_k_enable_controller),

    .u_out_l_enable(u_out_l_enable_controller),
    .u_out_p_enable(u_out_p_enable_controller),

    .b_out_enable(b_out_enable_controller),

    .h_out_enable(h_out_enable_controller),

    // DATA
    .size_x_in(size_x_in_controller),
    .size_w_in(size_w_in_controller),
    .size_l_in(size_l_in_controller),
    .size_r_in(size_r_in_controller),

    .w_in(w_in_controller),
    .k_in(k_in_controller),
    .u_in(u_in_controller),
    .b_in(b_in_controller),

    .x_in(x_in_controller),
    .r_in(r_in_controller),
    .h_in(h_in_controller),

    .W_OUT(w_out_controller),
    .K_OUT(k_out_controller),
    .U_OUT(u_out_controller),
    .B_OUT(b_out_controller),

    .h_out(h_out_controller)
  );

endmodule
