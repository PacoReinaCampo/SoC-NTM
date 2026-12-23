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

// Control the algebra stimulus operation through the START and READY handshake.
module accelerator_algebra_stimulus #(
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

  // VECTOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_DOT_PRODUCT_TEST      = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_TRANSPOSE_TEST = 0,

  // Select the accelerator dot product case 0 and related cases.
  parameter STIMULUS_ACCELERATOR_DOT_PRODUCT_CASE_0      = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_TRANSPOSE_CASE_0 = 0,

  // Select the accelerator dot product case 1 and related cases.
  parameter STIMULUS_ACCELERATOR_DOT_PRODUCT_CASE_1      = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_TRANSPOSE_CASE_1 = 0,

  // MATRIX-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_MATRIX_PRODUCT_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_TRANSPOSE_TEST = 0,

  // Select the accelerator matrix product case 0 and related cases.
  parameter STIMULUS_ACCELERATOR_MATRIX_PRODUCT_CASE_0   = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_TRANSPOSE_CASE_0 = 0,

  // Select the accelerator matrix product case 1 and related cases.
  parameter STIMULUS_ACCELERATOR_MATRIX_PRODUCT_CASE_1   = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_TRANSPOSE_CASE_1 = 0,

  // TENSOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_TENSOR_TRANSPOSE_TEST = 0,
  parameter STIMULUS_ACCELERATOR_TENSOR_PRODUCT_TEST   = 0,

  // Select the accelerator tensor transpose case 0 and related cases.
  parameter STIMULUS_ACCELERATOR_TENSOR_TRANSPOSE_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_TENSOR_PRODUCT_CASE_0   = 0,

  // Select the accelerator tensor transpose case 1 and related cases.
  parameter STIMULUS_ACCELERATOR_TENSOR_TRANSPOSE_CASE_1 = 0,
  parameter STIMULUS_ACCELERATOR_TENSOR_PRODUCT_CASE_1   = 0
) (
  // GLOBAL
  // Clock and reset for the algebra stimulus.
  input clk,
  input rst,

  // DOT PRODUCT
  // CONTROL
  // Request and completion signals for the dot product.
  input  dot_product_start,
  output dot_product_ready,

  // Enable transfers on the dot product data a in path.
  input  dot_product_data_a_in_enable,
  input  dot_product_data_b_in_enable,
  output dot_product_data_out_enable,

  // DATA
  // Interface values for dot product length in.
  input  [DATA_SIZE-1:0] dot_product_length_in,
  input  [DATA_SIZE-1:0] dot_product_data_a_in,
  input  [DATA_SIZE-1:0] dot_product_data_b_in,
  output [DATA_SIZE-1:0] dot_product_data_out,

  // MATRIX PRODUCT
  // CONTROL
  // Request and completion signals for the matrix product.
  input  matrix_product_start,
  output matrix_product_ready,

  // Enable transfers on the matrix product data a input i path.
  input  matrix_product_data_a_in_i_enable,
  input  matrix_product_data_a_in_j_enable,
  input  matrix_product_data_b_in_i_enable,
  input  matrix_product_data_b_in_j_enable,
  output matrix_product_data_out_i_enable,
  output matrix_product_data_out_j_enable,

  // DATA
  // Interface values for matrix product size a i in.
  input  [DATA_SIZE-1:0] matrix_product_size_a_i_in,
  input  [DATA_SIZE-1:0] matrix_product_size_a_j_in,
  input  [DATA_SIZE-1:0] matrix_product_size_b_i_in,
  input  [DATA_SIZE-1:0] matrix_product_size_b_j_in,
  input  [DATA_SIZE-1:0] matrix_product_data_a_in,
  input  [DATA_SIZE-1:0] matrix_product_data_b_in,
  output [DATA_SIZE-1:0] matrix_product_data_out,

  // MATRIX TRANSPOSE
  // CONTROL
  // Request and completion signals for the matrix transpose.
  input  matrix_transpose_start,
  output matrix_transpose_ready,

  // Enable transfers on the matrix transpose data input i path.
  input  matrix_transpose_data_in_i_enable,
  input  matrix_transpose_data_in_j_enable,
  output matrix_transpose_data_out_i_enable,
  output matrix_transpose_data_out_j_enable,

  // DATA
  // Operand dimensions for the matrix transpose.
  input  [DATA_SIZE-1:0] matrix_transpose_size_i_in,
  input  [DATA_SIZE-1:0] matrix_transpose_size_j_in,
  input  [DATA_SIZE-1:0] matrix_transpose_data_in,
  output [DATA_SIZE-1:0] matrix_transpose_data_out,

  // TENSOR PRODUCT
  // CONTROL
  // Request and completion signals for the tensor product.
  input  tensor_product_start,
  output tensor_product_ready,

  // Enable transfers on the tensor product data a input i path.
  input  tensor_product_data_a_in_i_enable,
  input  tensor_product_data_a_in_j_enable,
  input  tensor_product_data_a_in_k_enable,
  input  tensor_product_data_b_in_i_enable,
  input  tensor_product_data_b_in_j_enable,
  input  tensor_product_data_b_in_k_enable,
  output tensor_product_data_out_i_enable,
  output tensor_product_data_out_j_enable,
  output tensor_product_data_out_k_enable,

  // DATA
  // Interface values for tensor product size a i in.
  input  [DATA_SIZE-1:0] tensor_product_size_a_i_in,
  input  [DATA_SIZE-1:0] tensor_product_size_a_j_in,
  input  [DATA_SIZE-1:0] tensor_product_size_a_k_in,
  input  [DATA_SIZE-1:0] tensor_product_size_b_i_in,
  input  [DATA_SIZE-1:0] tensor_product_size_b_j_in,
  input  [DATA_SIZE-1:0] tensor_product_size_b_k_in,
  input  [DATA_SIZE-1:0] tensor_product_data_a_in,
  input  [DATA_SIZE-1:0] tensor_product_data_b_in,
  output [DATA_SIZE-1:0] tensor_product_data_out,

  // TENSOR TRANSPOSE
  // CONTROL
  // Request and completion signals for the tensor transpose.
  input  tensor_transpose_start,
  output tensor_transpose_ready,

  // Enable transfers on the tensor transpose data input i path.
  input tensor_transpose_data_in_i_enable,
  input tensor_transpose_data_in_j_enable,
  input tensor_transpose_data_in_k_enable,

  // Enable transfers on the tensor transpose data output i path.
  output tensor_transpose_data_out_i_enable,
  output tensor_transpose_data_out_j_enable,
  output tensor_transpose_data_out_k_enable,

  // DATA
  // Operand dimensions for the tensor transpose.
  input  [DATA_SIZE-1:0] tensor_transpose_size_i_in,
  input  [DATA_SIZE-1:0] tensor_transpose_size_j_in,
  input  [DATA_SIZE-1:0] tensor_transpose_size_k_in,
  input  [DATA_SIZE-1:0] tensor_transpose_data_in,
  output [DATA_SIZE-1:0] tensor_transpose_data_out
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
