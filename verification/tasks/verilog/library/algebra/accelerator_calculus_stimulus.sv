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

// Control the calculus stimulus operation through the START and READY handshake.
module accelerator_calculus_stimulus #(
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
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_TEST       = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_CASE_0     = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_1 = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_CASE_1     = 0,

  // MATRIX-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_TEST       = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_CASE_0     = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_1 = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_CASE_1     = 0,

  // TENSOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_TEST       = 0,
  parameter STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_CASE_0     = 0,
  parameter STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_CASE_1     = 0,
  parameter STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_1 = 0
) (
  // GLOBAL
  // Clock and reset for the calculus stimulus.
  output clk,
  output rst,

  //////////////////////////////////////////////////////////////////////////////
  // STIMULUS VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR DIFFERENTIATION
  // CONTROL
  // Request and completion signals for the vector differentiation.
  output vector_differentiation_start,
  input  vector_differentiation_ready,

  // Enable transfers on the vector differentiation data input vector path.
  output vector_differentiation_data_in_vector_enable,
  output vector_differentiation_data_in_tensor_enable,

  // Enable transfers on the vector differentiation data output vector path.
  input vector_differentiation_data_out_vector_enable,
  input vector_differentiation_data_out_tensor_enable,

  // DATA
  // Operand dimensions for the vector differentiation.
  output [DATA_SIZE-1:0] vector_differentiation_size_in,
  output [DATA_SIZE-1:0] vector_differentiation_data_in,
  input  [DATA_SIZE-1:0] vector_differentiation_data_out,

  // VECTOR INTEGRATION
  // CONTROL
  // Request and completion signals for the vector integration.
  output vector_integration_start,
  input  vector_integration_ready,

  // Enable transfers on the vector integration data input vector path.
  output vector_integration_data_in_vector_enable,
  output vector_integration_data_in_tensor_enable,

  // Enable transfers on the vector integration data output vector path.
  input vector_integration_data_out_vector_enable,
  input vector_integration_data_out_tensor_enable,

  // DATA
  // Operand dimensions for the vector integration.
  output [DATA_SIZE-1:0] vector_integration_size_in,
  output [DATA_SIZE-1:0] vector_integration_data_in,
  input  [DATA_SIZE-1:0] vector_integration_data_out,

  //////////////////////////////////////////////////////////////////////////////
  // STIMULUS MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX DIFFERENTIATION
  // CONTROL
  // Request and completion signals for the matrix differentiation.
  output matrix_differentiation_start,
  input  matrix_differentiation_ready,

  // Enable transfers on the matrix differentiation data input matrix path.
  output matrix_differentiation_data_in_matrix_enable,
  output matrix_differentiation_data_in_vector_enable,
  output matrix_differentiation_data_in_tensor_enable,

  // Enable transfers on the matrix differentiation data output matrix path.
  input matrix_differentiation_data_out_matrix_enable,
  input matrix_differentiation_data_out_vector_enable,
  input matrix_differentiation_data_out_tensor_enable,

  // DATA
  // Operand dimensions for the matrix differentiation.
  output [DATA_SIZE-1:0] matrix_differentiation_size_i_in,
  output [DATA_SIZE-1:0] matrix_differentiation_size_j_in,
  output [DATA_SIZE-1:0] matrix_differentiation_data_in,
  input  [DATA_SIZE-1:0] matrix_differentiation_data_out,

  // MATRIX INTEGRATION
  // CONTROL
  // Request and completion signals for the matrix integration.
  output matrix_integration_start,
  input  matrix_integration_ready,

  // Enable transfers on the matrix integration data input matrix path.
  output matrix_integration_data_in_matrix_enable,
  output matrix_integration_data_in_vector_enable,
  output matrix_integration_data_in_tensor_enable,

  // Enable transfers on the matrix integration data output matrix path.
  input matrix_integration_data_out_matrix_enable,
  input matrix_integration_data_out_vector_enable,
  input matrix_integration_data_out_tensor_enable,

  // DATA
  // Operand dimensions for the matrix integration.
  output [DATA_SIZE-1:0] matrix_integration_size_i_in,
  output [DATA_SIZE-1:0] matrix_integration_size_j_in,
  output [DATA_SIZE-1:0] matrix_integration_data_in,
  input  [DATA_SIZE-1:0] matrix_integration_data_out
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
