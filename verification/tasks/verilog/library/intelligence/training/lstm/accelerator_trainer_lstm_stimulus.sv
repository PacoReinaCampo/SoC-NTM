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

// Control the trainer lstm stimulus operation through the START and READY handshake.
module accelerator_trainer_lstm_stimulus #(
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
  // Clock and reset for the trainer LSTM stimulus.
  output clk,
  output rst,

  // CONTROL
  // Request and completion signals for the accelerator trainer LSTM.
  output accelerator_trainer_lstm_start,
  input  accelerator_trainer_lstm_ready,

  // Enable transfers on the accelerator trainer LSTM w input l path.
  output accelerator_trainer_lstm_w_in_l_enable,
  output accelerator_trainer_lstm_w_in_x_enable,

  // Enable transfers on the accelerator trainer LSTM k input i path.
  output accelerator_trainer_lstm_k_in_i_enable,
  output accelerator_trainer_lstm_k_in_l_enable,
  output accelerator_trainer_lstm_k_in_k_enable,

  // Enable transfers on the accelerator trainer LSTM u input l path.
  output accelerator_trainer_lstm_u_in_l_enable,
  output accelerator_trainer_lstm_u_in_p_enable,

  // Enable transfers on the accelerator trainer LSTM b in path.
  output accelerator_trainer_lstm_b_in_enable,

  // Enable transfers on the accelerator trainer LSTM x in path.
  output accelerator_trainer_lstm_x_in_enable,

  // Enable transfers on the accelerator trainer LSTM x output path.
  input accelerator_trainer_lstm_x_out_enable,

  // Enable transfers on the accelerator trainer LSTM r input i path.
  output accelerator_trainer_lstm_r_in_i_enable,
  output accelerator_trainer_lstm_r_in_k_enable,

  // Enable transfers on the accelerator trainer LSTM r output i path.
  input accelerator_trainer_lstm_r_out_i_enable,
  input accelerator_trainer_lstm_r_out_k_enable,

  // Enable transfers on the accelerator trainer LSTM h in path.
  output accelerator_trainer_lstm_h_in_enable,

  // Enable transfers on the accelerator trainer LSTM w output l path.
  input accelerator_trainer_lstm_w_out_l_enable,
  input accelerator_trainer_lstm_w_out_x_enable,

  // Enable transfers on the accelerator trainer LSTM k output i path.
  input accelerator_trainer_lstm_k_out_i_enable,
  input accelerator_trainer_lstm_k_out_l_enable,
  input accelerator_trainer_lstm_k_out_k_enable,

  // Enable transfers on the accelerator trainer LSTM u output l path.
  input accelerator_trainer_lstm_u_out_l_enable,
  input accelerator_trainer_lstm_u_out_p_enable,

  // Enable transfers on the accelerator trainer LSTM b output path.
  input accelerator_trainer_lstm_b_out_enable,

  // Enable transfers on the accelerator trainer LSTM h output path.
  input accelerator_trainer_lstm_h_out_enable,

  // DATA
  // Operand dimensions for the accelerator trainer LSTM.
  output [DATA_SIZE-1:0] accelerator_trainer_lstm_size_x_in,
  output [DATA_SIZE-1:0] accelerator_trainer_lstm_size_w_in,
  output [DATA_SIZE-1:0] accelerator_trainer_lstm_size_l_in,
  output [DATA_SIZE-1:0] accelerator_trainer_lstm_size_r_in,

  // Interface values for accelerator trainer LSTM w in.
  output [DATA_SIZE-1:0] accelerator_trainer_lstm_w_in,
  output [DATA_SIZE-1:0] accelerator_trainer_lstm_k_in,
  output [DATA_SIZE-1:0] accelerator_trainer_lstm_u_in,
  output [DATA_SIZE-1:0] accelerator_trainer_lstm_b_in,

  // Interface values for accelerator trainer LSTM x in.
  output [DATA_SIZE-1:0] accelerator_trainer_lstm_x_in,
  output [DATA_SIZE-1:0] accelerator_trainer_lstm_r_in,
  output [DATA_SIZE-1:0] accelerator_trainer_lstm_h_in,

  // Interface values for accelerator trainer LSTM w output.
  input [DATA_SIZE-1:0] accelerator_trainer_lstm_w_out,
  input [DATA_SIZE-1:0] accelerator_trainer_lstm_k_out,
  input [DATA_SIZE-1:0] accelerator_trainer_lstm_u_out,
  input [DATA_SIZE-1:0] accelerator_trainer_lstm_b_out,

  // Interface value for accelerator trainer LSTM h output.
  input [DATA_SIZE-1:0] accelerator_trainer_lstm_h_out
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
