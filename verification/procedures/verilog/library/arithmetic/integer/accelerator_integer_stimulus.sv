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

// Control the integer stimulus operation through the START and READY handshake.
module accelerator_integer_stimulus #(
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
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_TEST        = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_TEST      = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_0      = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_0    = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_1      = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_1 = 0,
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_1    = 0,

  // VECTOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_TEST        = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_TEST      = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE_0      = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE_0    = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE_1      = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE_1 = 0,
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE_1    = 0,

  // MATRIX-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_TEST        = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_TEST   = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_TEST      = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE_0      = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE_0 = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE_0    = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE_1      = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE_1 = 0,
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE_1    = 0
) (
  // GLOBAL
  // Clock and reset for the integer stimulus.
  output clk,
  output rst,

  //////////////////////////////////////////////////////////////////////////////
  // STIMULUS SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // SCALAR ADDER
  // CONTROL
  // Request and completion signals for the scalar integer adder.
  output scalar_integer_adder_start,
  input  scalar_integer_adder_ready,
  output scalar_integer_adder_operation,

  // DATA
  // Operands supplied to the scalar integer adder.
  output [DATA_SIZE-1:0] scalar_integer_adder_data_a_in,
  output [DATA_SIZE-1:0] scalar_integer_adder_data_b_in,

  // Result returned by the scalar integer adder.
  input [DATA_SIZE-1:0] scalar_integer_adder_data_out,
  input                 scalar_integer_adder_overflow_out,

  // SCALAR MULTIPLIER
  // CONTROL
  // Request and completion signals for the scalar integer multiplier.
  output scalar_integer_multiplier_start,
  input  scalar_integer_multiplier_ready,

  // DATA
  // Operands supplied to the scalar integer multiplier.
  output [DATA_SIZE-1:0] scalar_integer_multiplier_data_a_in,
  output [DATA_SIZE-1:0] scalar_integer_multiplier_data_b_in,

  // Result returned by the scalar integer multiplier.
  input [DATA_SIZE-1:0] scalar_integer_multiplier_data_out,
  input [DATA_SIZE-1:0] scalar_integer_multiplier_overflow_out,

  // SCALAR DIVIDER
  // CONTROL
  // Request and completion signals for the scalar integer divider.
  output scalar_integer_divider_start,
  input  scalar_integer_divider_ready,

  // DATA
  // Operands supplied to the scalar integer divider.
  output [DATA_SIZE-1:0] scalar_integer_divider_data_a_in,
  output [DATA_SIZE-1:0] scalar_integer_divider_data_b_in,

  // Result returned by the scalar integer divider.
  input [DATA_SIZE-1:0] scalar_integer_divider_data_out,
  input [DATA_SIZE-1:0] scalar_integer_divider_rest_out,

  //////////////////////////////////////////////////////////////////////////////
  // STIMULUS VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR ADDER
  // CONTROL
  // Request and completion signals for the vector integer adder.
  output vector_integer_adder_start,
  input  vector_integer_adder_ready,

  // Select which operation the vector integer adder performs.
  output vector_integer_adder_operation,

  // Enable transfers on the vector integer adder data a in path.
  output vector_integer_adder_data_a_in_enable,
  output vector_integer_adder_data_b_in_enable,
  input  vector_integer_adder_data_out_enable,

  // DATA
  // Operand dimensions for the vector integer adder.
  output [DATA_SIZE-1:0] vector_integer_adder_size_in,
  output [DATA_SIZE-1:0] vector_integer_adder_data_a_in,
  output [DATA_SIZE-1:0] vector_integer_adder_data_b_in,

  // Result returned by the vector integer adder.
  input [DATA_SIZE-1:0] vector_integer_adder_data_out,
  input                 vector_integer_adder_overflow_out,

  // VECTOR MULTIPLIER
  // CONTROL
  // Request and completion signals for the vector integer multiplier.
  output vector_integer_multiplier_start,
  input  vector_integer_multiplier_ready,

  // Enable transfers on the vector integer multiplier data a in path.
  output vector_integer_multiplier_data_a_in_enable,
  output vector_integer_multiplier_data_b_in_enable,
  input  vector_integer_multiplier_data_out_enable,

  // DATA
  // Operand dimensions for the vector integer multiplier.
  output [DATA_SIZE-1:0] vector_integer_multiplier_size_in,
  output [DATA_SIZE-1:0] vector_integer_multiplier_data_a_in,
  output [DATA_SIZE-1:0] vector_integer_multiplier_data_b_in,

  // Result returned by the vector integer multiplier.
  input [DATA_SIZE-1:0] vector_integer_multiplier_data_out,
  input [DATA_SIZE-1:0] vector_integer_multiplier_overflow_out,

  // VECTOR DIVIDER
  // CONTROL
  // Request and completion signals for the vector integer divider.
  output vector_integer_divider_start,
  input  vector_integer_divider_ready,

  // Enable transfers on the vector integer divider data a in path.
  output vector_integer_divider_data_a_in_enable,
  output vector_integer_divider_data_b_in_enable,
  input  vector_integer_divider_data_out_enable,

  // DATA
  // Operand dimensions for the vector integer divider.
  output [DATA_SIZE-1:0] vector_integer_divider_size_in,
  output [DATA_SIZE-1:0] vector_integer_divider_data_a_in,
  output [DATA_SIZE-1:0] vector_integer_divider_data_b_in,

  // Result returned by the vector integer divider.
  input [DATA_SIZE-1:0] vector_integer_divider_data_out,
  input [DATA_SIZE-1:0] vector_integer_divider_rest_out,

  //////////////////////////////////////////////////////////////////////////////
  // STIMULUS MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX ADDER
  // CONTROL
  // Request and completion signals for the matrix integer adder.
  output matrix_integer_adder_start,
  input  matrix_integer_adder_ready,

  // Select which operation the matrix integer adder performs.
  output matrix_integer_adder_operation,

  // Enable transfers on the matrix integer adder data a input i path.
  output matrix_integer_adder_data_a_in_i_enable,
  output matrix_integer_adder_data_a_in_j_enable,
  output matrix_integer_adder_data_b_in_i_enable,
  output matrix_integer_adder_data_b_in_j_enable,
  input  matrix_integer_adder_data_out_i_enable,
  input  matrix_integer_adder_data_out_j_enable,

  // DATA
  // Operand dimensions for the matrix integer adder.
  output [DATA_SIZE-1:0] matrix_integer_adder_size_i_in,
  output [DATA_SIZE-1:0] matrix_integer_adder_size_j_in,
  output [DATA_SIZE-1:0] matrix_integer_adder_data_a_in,
  output [DATA_SIZE-1:0] matrix_integer_adder_data_b_in,

  // Result returned by the matrix integer adder.
  input [DATA_SIZE-1:0] matrix_integer_adder_data_out,
  input                 matrix_integer_adder_overflow_out,

  // MATRIX MULTIPLIER
  // CONTROL
  // Request and completion signals for the matrix integer multiplier.
  output matrix_integer_multiplier_start,
  input  matrix_integer_multiplier_ready,
  output matrix_integer_multiplier_data_a_in_i_enable,
  output matrix_integer_multiplier_data_a_in_j_enable,
  output matrix_integer_multiplier_data_b_in_i_enable,
  output matrix_integer_multiplier_data_b_in_j_enable,
  input  matrix_integer_multiplier_data_out_i_enable,
  input  matrix_integer_multiplier_data_out_j_enable,

  // DATA
  // Operand dimensions for the matrix integer multiplier.
  output [DATA_SIZE-1:0] matrix_integer_multiplier_size_i_in,
  output [DATA_SIZE-1:0] matrix_integer_multiplier_size_j_in,
  output [DATA_SIZE-1:0] matrix_integer_multiplier_data_a_in,
  output [DATA_SIZE-1:0] matrix_integer_multiplier_data_b_in,

  // Result returned by the matrix integer multiplier.
  input [DATA_SIZE-1:0] matrix_integer_multiplier_data_out,
  input [DATA_SIZE-1:0] matrix_integer_multiplier_overflow_out,

  // MATRIX DIVIDER
  // CONTROL
  // Request and completion signals for the matrix integer divider.
  output matrix_integer_divider_start,
  input  matrix_integer_divider_ready,

  // Enable transfers on the matrix integer divider data a input i path.
  output matrix_integer_divider_data_a_in_i_enable,
  output matrix_integer_divider_data_a_in_j_enable,
  output matrix_integer_divider_data_b_in_i_enable,
  output matrix_integer_divider_data_b_in_j_enable,
  input  matrix_integer_divider_data_out_i_enable,
  input  matrix_integer_divider_data_out_j_enable,

  // DATA
  // Operand dimensions for the matrix integer divider.
  output [DATA_SIZE-1:0] matrix_integer_divider_size_i_in,
  output [DATA_SIZE-1:0] matrix_integer_divider_size_j_in,
  output [DATA_SIZE-1:0] matrix_integer_divider_data_a_in,
  output [DATA_SIZE-1:0] matrix_integer_divider_data_b_in,

  // Result returned by the matrix integer divider.
  input [DATA_SIZE-1:0] matrix_integer_divider_data_out,
  input [DATA_SIZE-1:0] matrix_integer_divider_rest_out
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
