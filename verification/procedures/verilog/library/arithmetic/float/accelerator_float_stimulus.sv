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

// Control the float stimulus operation through the START and READY handshake.
module accelerator_float_stimulus #(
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
  parameter STIMULUS_ACCELERATOR_SCALAR_ADDER_TEST        = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_DIVIDER_TEST      = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_0      = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_0    = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_1      = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_1 = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_1    = 0,

  // VECTOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_VECTOR_ADDER_TEST        = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_DIVIDER_TEST      = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_0      = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_0    = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_1      = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_1 = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_1    = 0,

  // MATRIX-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_MATRIX_ADDER_TEST        = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_DIVIDER_TEST      = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_0      = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_0    = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_1      = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_1 = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_1    = 0
) (
  // GLOBAL
  // Clock and reset for the float stimulus.
  output clk,
  output rst,

  //////////////////////////////////////////////////////////////////////////////
  // STIMULUS SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // SCALAR ADDER
  // CONTROL
  // Request and completion signals for the scalar adder.
  output scalar_adder_start,
  input  scalar_adder_ready,
  output scalar_adder_operation,

  // DATA
  // Operands supplied to the scalar adder.
  output [DATA_SIZE-1:0] scalar_adder_data_a_in,
  output [DATA_SIZE-1:0] scalar_adder_data_b_in,
  input  [DATA_SIZE-1:0] scalar_adder_data_out,

  // SCALAR MULTIPLIER
  // CONTROL
  // Request and completion signals for the scalar multiplier.
  output scalar_multiplier_start,
  input  scalar_multiplier_ready,

  // DATA
  // Operands supplied to the scalar multiplier.
  output [DATA_SIZE-1:0] scalar_multiplier_data_a_in,
  output [DATA_SIZE-1:0] scalar_multiplier_data_b_in,
  input  [DATA_SIZE-1:0] scalar_multiplier_data_out,

  // SCALAR DIVIDER
  // CONTROL
  // Request and completion signals for the scalar divider.
  output scalar_divider_start,
  input  scalar_divider_ready,

  // DATA
  // Operands supplied to the scalar divider.
  output [DATA_SIZE-1:0] scalar_divider_data_a_in,
  output [DATA_SIZE-1:0] scalar_divider_data_b_in,
  input  [DATA_SIZE-1:0] scalar_divider_data_out,

  //////////////////////////////////////////////////////////////////////////////
  // STIMULUS VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR ADDER
  // CONTROL
  // Request and completion signals for the vector adder.
  output vector_adder_start,
  input  vector_adder_ready,

  // Select which operation the vector adder performs.
  output vector_adder_operation,

  // Enable transfers on the vector adder data a in path.
  output vector_adder_data_a_in_enable,
  output vector_adder_data_b_in_enable,
  input  vector_adder_data_out_enable,

  // DATA
  // Operand dimensions for the vector adder.
  output [DATA_SIZE-1:0] vector_adder_size_in,
  output [DATA_SIZE-1:0] vector_adder_data_a_in,
  output [DATA_SIZE-1:0] vector_adder_data_b_in,
  input  [DATA_SIZE-1:0] vector_adder_data_out,

  // VECTOR MULTIPLIER
  // CONTROL
  // Request and completion signals for the vector multiplier.
  output vector_multiplier_start,
  input  vector_multiplier_ready,

  // Enable transfers on the vector multiplier data a in path.
  output vector_multiplier_data_a_in_enable,
  output vector_multiplier_data_b_in_enable,
  input  vector_multiplier_data_out_enable,

  // DATA
  // Operand dimensions for the vector multiplier.
  output [DATA_SIZE-1:0] vector_multiplier_size_in,
  output [DATA_SIZE-1:0] vector_multiplier_data_a_in,
  output [DATA_SIZE-1:0] vector_multiplier_data_b_in,
  input  [DATA_SIZE-1:0] vector_multiplier_data_out,

  // VECTOR DIVIDER
  // CONTROL
  // Request and completion signals for the vector divider.
  output vector_divider_start,
  input  vector_divider_ready,

  // Enable transfers on the vector divider data a in path.
  output vector_divider_data_a_in_enable,
  output vector_divider_data_b_in_enable,
  input  vector_divider_data_out_enable,

  // DATA
  // Operand dimensions for the vector divider.
  output [DATA_SIZE-1:0] vector_divider_size_in,
  output [DATA_SIZE-1:0] vector_divider_data_a_in,
  output [DATA_SIZE-1:0] vector_divider_data_b_in,
  input  [DATA_SIZE-1:0] vector_divider_data_out,

  //////////////////////////////////////////////////////////////////////////////
  // STIMULUS MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX ADDER
  // CONTROL
  // Request and completion signals for the matrix adder.
  output matrix_adder_start,
  input  matrix_adder_ready,

  // Select which operation the matrix adder performs.
  output matrix_adder_operation,

  // Enable transfers on the matrix adder data a input i path.
  output matrix_adder_data_a_in_i_enable,
  output matrix_adder_data_a_in_j_enable,
  output matrix_adder_data_b_in_i_enable,
  output matrix_adder_data_b_in_j_enable,
  input  matrix_adder_data_out_i_enable,
  input  matrix_adder_data_out_j_enable,

  // DATA
  // Operand dimensions for the matrix adder.
  output [DATA_SIZE-1:0] matrix_adder_size_i_in,
  output [DATA_SIZE-1:0] matrix_adder_size_j_in,
  output [DATA_SIZE-1:0] matrix_adder_data_a_in,
  output [DATA_SIZE-1:0] matrix_adder_data_b_in,
  input  [DATA_SIZE-1:0] matrix_adder_data_out,

  // MATRIX MULTIPLIER
  // CONTROL
  // Request and completion signals for the matrix multiplier.
  output matrix_multiplier_start,
  input  matrix_multiplier_ready,
  output matrix_multiplier_data_a_in_i_enable,
  output matrix_multiplier_data_a_in_j_enable,
  output matrix_multiplier_data_b_in_i_enable,
  output matrix_multiplier_data_b_in_j_enable,
  input  matrix_multiplier_data_out_i_enable,
  input  matrix_multiplier_data_out_j_enable,

  // DATA
  // Operand dimensions for the matrix multiplier.
  output [DATA_SIZE-1:0] matrix_multiplier_size_i_in,
  output [DATA_SIZE-1:0] matrix_multiplier_size_j_in,
  output [DATA_SIZE-1:0] matrix_multiplier_data_a_in,
  output [DATA_SIZE-1:0] matrix_multiplier_data_b_in,
  input  [DATA_SIZE-1:0] matrix_multiplier_data_out,

  // MATRIX DIVIDER
  // CONTROL
  // Request and completion signals for the matrix divider.
  output matrix_divider_start,
  input  matrix_divider_ready,

  // Enable transfers on the matrix divider data a input i path.
  output matrix_divider_data_a_in_i_enable,
  output matrix_divider_data_a_in_j_enable,
  output matrix_divider_data_b_in_i_enable,
  output matrix_divider_data_b_in_j_enable,
  input  matrix_divider_data_out_i_enable,
  input  matrix_divider_data_out_j_enable,

  // DATA
  // Operand dimensions for the matrix divider.
  output [DATA_SIZE-1:0] matrix_divider_size_i_in,
  output [DATA_SIZE-1:0] matrix_divider_size_j_in,
  output [DATA_SIZE-1:0] matrix_divider_data_a_in,
  output [DATA_SIZE-1:0] matrix_divider_data_b_in,
  input  [DATA_SIZE-1:0] matrix_divider_data_out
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
