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

// Control the function stimulus operation through the START and READY handshake.
module accelerator_function_stimulus #(
  // SYSTEM-SIZE
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4,

  // Configured dimensions for the test data.
  parameter X = 64,
  parameter Y = 64,
  parameter N = 64,
  parameter W = 64,
  parameter L = 64,
  parameter R = 64,

  // SCALAR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_SCALAR_LOGISTIC_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_ONEPLUS_TEST    = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_LOGISTIC_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_ONEPLUS_CASE_0  = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_LOGISTIC_CASE_1 = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_ONEPLUS_CASE_1  = 0,

  // VECTOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_VECTOR_LOGISTIC_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_ONEPLUS_TEST    = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_LOGISTIC_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_ONEPLUS_CASE_0  = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_LOGISTIC_CASE_1 = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_ONEPLUS_CASE_1  = 0,

  // MATRIX-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_MATRIX_LOGISTIC_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_ONEPLUS_TEST    = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_LOGISTIC_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_ONEPLUS_CASE_0  = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_LOGISTIC_CASE_1 = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_ONEPLUS_CASE_1  = 0
) (
  // GLOBAL
  // Clock and reset for the function stimulus.
  output clk,
  output rst,

  //////////////////////////////////////////////////////////////////////////////
  // STIMULUS SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // SCALAR LOGISTIC
  // CONTROL
  // Request and completion signals for the scalar logistic.
  output scalar_logistic_start,
  input  scalar_logistic_ready,

  // DATA
  // Interface values for scalar logistic data in.
  output [DATA_SIZE-1:0] scalar_logistic_data_in,
  input  [DATA_SIZE-1:0] scalar_logistic_data_out,

  // SCALAR ONEPLUS
  // CONTROL
  // Request and completion signals for the scalar oneplus.
  output scalar_oneplus_start,
  input  scalar_oneplus_ready,

  // DATA
  // Interface values for scalar oneplus data in.
  output [DATA_SIZE-1:0] scalar_oneplus_data_in,
  input  [DATA_SIZE-1:0] scalar_oneplus_data_out,

  //////////////////////////////////////////////////////////////////////////////
  // STIMULUS VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR LOGISTIC
  // CONTROL
  // Request and completion signals for the vector logistic.
  output vector_logistic_start,
  input  vector_logistic_ready,

  // Enable transfers on the vector logistic data in path.
  output vector_logistic_data_in_enable,
  input  vector_logistic_data_out_enable,

  // DATA
  // Operand dimensions for the vector logistic.
  output [DATA_SIZE-1:0] vector_logistic_size_in,
  output [DATA_SIZE-1:0] vector_logistic_data_in,
  input  [DATA_SIZE-1:0] vector_logistic_data_out,

  // VECTOR ONEPLUS
  // CONTROL
  // Request and completion signals for the vector oneplus.
  output vector_oneplus_start,
  input  vector_oneplus_ready,

  // Enable transfers on the vector oneplus data in path.
  output vector_oneplus_data_in_enable,
  input  vector_oneplus_data_out_enable,

  // DATA
  // Operand dimensions for the vector oneplus.
  output [DATA_SIZE-1:0] vector_oneplus_size_in,
  output [DATA_SIZE-1:0] vector_oneplus_data_in,
  input  [DATA_SIZE-1:0] vector_oneplus_data_out,

  //////////////////////////////////////////////////////////////////////////////
  // STIMULUS MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX LOGISTIC
  // CONTROL
  // Request and completion signals for the matrix logistic.
  output matrix_logistic_start,
  input  matrix_logistic_ready,

  // Enable transfers on the matrix logistic data input i path.
  output matrix_logistic_data_in_i_enable,
  output matrix_logistic_data_in_j_enable,
  input  matrix_logistic_data_out_i_enable,
  input  matrix_logistic_data_out_j_enable,

  // DATA
  // Operand dimensions for the matrix logistic.
  output [DATA_SIZE-1:0] matrix_logistic_size_i_in,
  output [DATA_SIZE-1:0] matrix_logistic_size_j_in,
  output [DATA_SIZE-1:0] matrix_logistic_data_in,
  input  [DATA_SIZE-1:0] matrix_logistic_data_out,

  // MATRIX ONEPLUS
  // CONTROL
  // Request and completion signals for the matrix oneplus.
  output matrix_oneplus_start,
  input  matrix_oneplus_ready,

  // Enable transfers on the matrix oneplus data input i path.
  output matrix_oneplus_data_in_i_enable,
  output matrix_oneplus_data_in_j_enable,
  input  matrix_oneplus_data_out_i_enable,
  input  matrix_oneplus_data_out_j_enable,

  // DATA
  // Operand dimensions for the matrix oneplus.
  output [DATA_SIZE-1:0] matrix_oneplus_size_i_in,
  output [DATA_SIZE-1:0] matrix_oneplus_size_j_in,
  output [DATA_SIZE-1:0] matrix_oneplus_data_in,
  input  [DATA_SIZE-1:0] matrix_oneplus_data_out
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
