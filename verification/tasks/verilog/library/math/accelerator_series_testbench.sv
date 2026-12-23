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

// Run the function test sequence and check its responses.
module accelerator_function_testbench;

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

  // SCALAR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_SCALAR_COSH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_SINH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_TANH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_1 = 0;

  // VECTOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_VECTOR_COSH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_SINH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_TANH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_1 = 0;

  // MATRIX-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_MATRIX_COSH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_SINH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_TANH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_1 = 0;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // GLOBAL
  // Clock and reset for the function testbench.
  wire clk;
  wire rst;

  //////////////////////////////////////////////////////////////////////////////
  // SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // CONTROL



  // DATA

  // CONTROL



  // DATA

  // CONTROL


  // DATA

  // CONTROL


  // DATA

  // SCALAR COSH
  // CONTROL
  // Request and completion handshake for the scalar cosh.
  wire start_scalar_cosh;
  wire ready_scalar_cosh;

  // DATA
  // Working values for data input scalar cosh.
  wire [DATA_SIZE-1:0] data_in_scalar_cosh;
  wire [DATA_SIZE-1:0] data_out_scalar_cosh;

  // SCALAR SINH
  // CONTROL
  // Request and completion handshake for the scalar sinh.
  wire start_scalar_sinh;
  wire ready_scalar_sinh;

  // DATA
  // Working values for data input scalar sinh.
  wire [DATA_SIZE-1:0] data_in_scalar_sinh;
  wire [DATA_SIZE-1:0] data_out_scalar_sinh;

  // SCALAR TANH
  // CONTROL
  // Request and completion handshake for the scalar tanh.
  wire start_scalar_tanh;
  wire ready_scalar_tanh;

  // DATA
  // Working values for data input scalar tanh.
  wire [DATA_SIZE-1:0] data_in_scalar_tanh;
  wire [DATA_SIZE-1:0] data_out_scalar_tanh;

  // SCALAR EXPONENTIATOR
  // CONTROL
  // Request and completion handshake for the scalar exponentiator.
  wire start_scalar_exponentiator;
  wire ready_scalar_exponentiator;

  // DATA
  // Working values for data input scalar exponentiator.
  wire [DATA_SIZE-1:0] data_in_scalar_exponentiator;
  wire [DATA_SIZE-1:0] data_out_scalar_exponentiator;

  // CONTROL


  // DATA

  // SCALAR LOGARITHM
  // CONTROL
  // Request and completion handshake for the scalar logarithm.
  wire start_scalar_logarithm;
  wire ready_scalar_logarithm;

  // DATA
  // Working values for data input scalar logarithm.
  wire [DATA_SIZE-1:0] data_in_scalar_logarithm;
  wire [DATA_SIZE-1:0] data_out_scalar_logarithm;

  // CONTROL


  // DATA

  //////////////////////////////////////////////////////////////////////////////
  // VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // CONTROL


  // DATA

  // CONTROL


  // DATA

  // CONTROL


  // DATA

  // CONTROL


  // DATA

  // VECTOR COSH
  // CONTROL
  // Request and completion handshake for the vector cosh.
  wire start_vector_cosh;
  wire ready_vector_cosh;

  // Transfer strobes for the data input.
  wire data_in_enable_vector_cosh;
  wire data_out_enable_vector_cosh;

  // DATA
  // Dimension limits for the function testbench.
  wire [DATA_SIZE-1:0] size_in_vector_cosh;
  wire [DATA_SIZE-1:0] data_in_vector_cosh;
  wire [DATA_SIZE-1:0] data_out_vector_cosh;

  // VECTOR SINH
  // CONTROL
  // Request and completion handshake for the vector sinh.
  wire start_vector_sinh;
  wire ready_vector_sinh;

  // Transfer strobes for the data input.
  wire data_in_enable_vector_sinh;
  wire data_out_enable_vector_sinh;

  // DATA
  // Dimension limits for the function testbench.
  wire [DATA_SIZE-1:0] size_in_vector_sinh;
  wire [DATA_SIZE-1:0] data_in_vector_sinh;
  wire [DATA_SIZE-1:0] data_out_vector_sinh;

  // VECTOR TANH
  // CONTROL
  // Request and completion handshake for the vector tanh.
  wire start_vector_tanh;
  wire ready_vector_tanh;

  // Transfer strobes for the data input.
  wire data_in_enable_vector_tanh;
  wire data_out_enable_vector_tanh;

  // DATA
  // Dimension limits for the function testbench.
  wire [DATA_SIZE-1:0] size_in_vector_tanh;
  wire [DATA_SIZE-1:0] data_in_vector_tanh;
  wire [DATA_SIZE-1:0] data_out_vector_tanh;

  // VECTOR EXPONENTIATOR
  // CONTROL
  // Request and completion handshake for the vector exponentiator.
  wire start_vector_exponentiator;
  wire ready_vector_exponentiator;

  // Transfer strobes for the data input.
  wire data_in_enable_vector_exponentiator;
  wire data_out_enable_vector_exponentiator;

  // DATA
  // Dimension limits for the function testbench.
  wire [DATA_SIZE-1:0] size_in_vector_exponentiator;
  wire [DATA_SIZE-1:0] data_in_vector_exponentiator;
  wire [DATA_SIZE-1:0] data_out_vector_exponentiator;

  // CONTROL



  // DATA

  // VECTOR LOGARITHM
  // CONTROL
  // Request and completion handshake for the vector logarithm.
  wire start_vector_logarithm;
  wire ready_vector_logarithm;

  // Transfer strobes for the data input.
  wire data_in_enable_vector_logarithm;
  wire data_out_enable_vector_logarithm;

  // DATA
  // Dimension limits for the function testbench.
  wire [DATA_SIZE-1:0] size_in_vector_logarithm;
  wire [DATA_SIZE-1:0] data_in_vector_logarithm;
  wire [DATA_SIZE-1:0] data_out_vector_logarithm;

  // CONTROL


  // DATA

  //////////////////////////////////////////////////////////////////////////////
  // MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX COSH
  // CONTROL
  // Request and completion handshake for the matrix cosh.
  wire start_matrix_cosh;
  wire ready_matrix_cosh;

  // Transfer strobes for the data input.
  wire data_in_i_enable_matrix_cosh;
  wire data_in_j_enable_matrix_cosh;
  wire data_out_i_enable_matrix_cosh;
  wire data_out_j_enable_matrix_cosh;

  // DATA
  // Dimension limits for the function testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_cosh;
  wire [DATA_SIZE-1:0] size_j_in_matrix_cosh;
  wire [DATA_SIZE-1:0] data_in_matrix_cosh;
  wire [DATA_SIZE-1:0] data_out_matrix_cosh;

  // MATRIX SINH
  // CONTROL
  // Request and completion handshake for the matrix sinh.
  wire start_matrix_sinh;
  wire ready_matrix_sinh;

  // Transfer strobes for the data input.
  wire data_in_i_enable_matrix_sinh;
  wire data_in_j_enable_matrix_sinh;
  wire data_out_i_enable_matrix_sinh;
  wire data_out_j_enable_matrix_sinh;

  // DATA
  // Dimension limits for the function testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_sinh;
  wire [DATA_SIZE-1:0] size_j_in_matrix_sinh;
  wire [DATA_SIZE-1:0] data_in_matrix_sinh;
  wire [DATA_SIZE-1:0] data_out_matrix_sinh;

  // MATRIX TANH
  // CONTROL
  // Request and completion handshake for the matrix tanh.
  wire start_matrix_tanh;
  wire ready_matrix_tanh;

  // Transfer strobes for the data input.
  wire data_in_i_enable_matrix_tanh;
  wire data_in_j_enable_matrix_tanh;
  wire data_out_i_enable_matrix_tanh;
  wire data_out_j_enable_matrix_tanh;

  // DATA
  // Dimension limits for the function testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_tanh;
  wire [DATA_SIZE-1:0] size_j_in_matrix_tanh;
  wire [DATA_SIZE-1:0] data_in_matrix_tanh;
  wire [DATA_SIZE-1:0] data_out_matrix_tanh;

  // MATRIX EXPONENTIATOR
  // CONTROL
  // Request and completion handshake for the matrix exponentiator.
  wire start_matrix_exponentiator;
  wire ready_matrix_exponentiator;

  // Transfer strobes for the data input.
  wire data_in_i_enable_matrix_exponentiator;
  wire data_in_j_enable_matrix_exponentiator;
  wire data_out_i_enable_matrix_exponentiator;
  wire data_out_j_enable_matrix_exponentiator;

  // DATA
  // Dimension limits for the function testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_exponentiator;
  wire [DATA_SIZE-1:0] size_j_in_matrix_exponentiator;
  wire [DATA_SIZE-1:0] data_in_matrix_exponentiator;
  wire [DATA_SIZE-1:0] data_out_matrix_exponentiator;

  // CONTROL



  // DATA

  // MATRIX LOGARITHM
  // CONTROL
  // Request and completion handshake for the matrix logarithm.
  wire start_matrix_logarithm;
  wire ready_matrix_logarithm;

  // Transfer strobes for the data input.
  wire data_in_i_enable_matrix_logarithm;
  wire data_in_j_enable_matrix_logarithm;
  wire data_out_i_enable_matrix_logarithm;
  wire data_out_j_enable_matrix_logarithm;

  // DATA
  // Dimension limits for the function testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_logarithm;
  wire [DATA_SIZE-1:0] size_j_in_matrix_logarithm;
  wire [DATA_SIZE-1:0] data_in_matrix_logarithm;
  wire [DATA_SIZE-1:0] data_out_matrix_logarithm;

  // CONTROL


  // DATA

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////
  // Connect the function stimulus to its local interface.
  accelerator_function_stimulus #(
    // SYSTEM-SIZE
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE),

    .X(X),
    .Y(Y),
    .N(N),
    .W(W),
    .L(L),
    .R(R),

    // SCALAR-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_SCALAR_COSH_TEST           (STIMULUS_ACCELERATOR_SCALAR_COSH_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_SINH_TEST           (STIMULUS_ACCELERATOR_SCALAR_SINH_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_TANH_TEST           (STIMULUS_ACCELERATOR_SCALAR_TANH_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_TEST  (STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_TEST      (STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_0         (STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_0         (STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_0         (STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_0(STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_0    (STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_1         (STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_1         (STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_1         (STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_1(STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_1    (STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_1),

    // VECTOR-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_VECTOR_COSH_TEST           (STIMULUS_ACCELERATOR_VECTOR_COSH_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_SINH_TEST           (STIMULUS_ACCELERATOR_VECTOR_SINH_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_TANH_TEST           (STIMULUS_ACCELERATOR_VECTOR_TANH_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_TEST  (STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_TEST      (STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_0         (STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_0         (STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_0         (STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_0(STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_0    (STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_1         (STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_1         (STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_1         (STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_1(STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_1    (STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_1),

    // MATRIX-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_MATRIX_COSH_TEST           (STIMULUS_ACCELERATOR_MATRIX_COSH_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_SINH_TEST           (STIMULUS_ACCELERATOR_MATRIX_SINH_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_TANH_TEST           (STIMULUS_ACCELERATOR_MATRIX_TANH_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_TEST  (STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_TEST      (STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_0         (STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_0         (STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_0         (STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_0(STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_0    (STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_1         (STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_1         (STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_1         (STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_1(STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_1    (STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_1)
  ) u_function_stimulus (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS SCALAR
    //////////////////////////////////////////////////////////////////////////////

    // SCALAR COSH
    // CONTROL
    .scalar_cosh_start(start_scalar_cosh),
    .scalar_cosh_ready(ready_scalar_cosh),

    // DATA
    .scalar_cosh_data_in (data_in_scalar_cosh),
    .scalar_cosh_data_out(data_out_scalar_cosh),

    // SCALAR SINH
    // CONTROL
    .scalar_sinh_start(start_scalar_sinh),
    .scalar_sinh_ready(ready_scalar_sinh),

    // DATA
    .scalar_sinh_data_in (data_in_scalar_sinh),
    .scalar_sinh_data_out(data_out_scalar_sinh),

    // SCALAR TANH
    // CONTROL
    .scalar_tanh_start(start_scalar_tanh),
    .scalar_tanh_ready(ready_scalar_tanh),

    // DATA
    .scalar_tanh_data_in (data_in_scalar_tanh),
    .scalar_tanh_data_out(data_out_scalar_tanh),

    // SCALAR EXPONENTIATOR
    // CONTROL
    .scalar_exponentiator_start(start_scalar_exponentiator),
    .scalar_exponentiator_ready(ready_scalar_exponentiator),

    // DATA
    .scalar_exponentiator_data_in (data_in_scalar_exponentiator),
    .scalar_exponentiator_data_out(data_out_scalar_exponentiator),

    // SCALAR LOGARITHM
    // CONTROL
    .scalar_logarithm_start(start_scalar_logarithm),
    .scalar_logarithm_ready(ready_scalar_logarithm),

    // DATA
    .scalar_logarithm_data_in (data_in_scalar_logarithm),
    .scalar_logarithm_data_out(data_out_scalar_logarithm),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS VECTOR
    //////////////////////////////////////////////////////////////////////////////

    // VECTOR COSH
    // CONTROL
    .vector_cosh_start(start_vector_cosh),
    .vector_cosh_ready(ready_vector_cosh),

    .vector_cosh_data_in_enable (data_in_enable_vector_cosh),
    .vector_cosh_data_out_enable(data_out_enable_vector_cosh),

    // DATA
    .vector_cosh_size_in (size_in_vector_cosh),
    .vector_cosh_data_in (data_in_vector_cosh),
    .vector_cosh_data_out(data_out_vector_cosh),

    // VECTOR SINH
    // CONTROL
    .vector_sinh_start(start_vector_sinh),
    .vector_sinh_ready(ready_vector_sinh),

    .vector_sinh_data_in_enable (data_in_enable_vector_sinh),
    .vector_sinh_data_out_enable(data_out_enable_vector_sinh),

    // DATA
    .vector_sinh_size_in (size_in_vector_sinh),
    .vector_sinh_data_in (data_in_vector_sinh),
    .vector_sinh_data_out(data_out_vector_sinh),

    // VECTOR TANH
    // CONTROL
    .vector_tanh_start          (start_vector_tanh),
    .vector_tanh_ready          (ready_vector_tanh),
    .vector_tanh_data_in_enable (data_in_enable_vector_tanh),
    .vector_tanh_data_out_enable(data_out_enable_vector_tanh),

    // DATA
    .vector_tanh_size_in (size_in_vector_tanh),
    .vector_tanh_data_in (data_in_vector_tanh),
    .vector_tanh_data_out(data_out_vector_tanh),

    // VECTOR EXPONENTIATOR
    // CONTROL
    .vector_exponentiator_start(start_vector_exponentiator),
    .vector_exponentiator_ready(ready_vector_exponentiator),

    .vector_exponentiator_data_in_enable (data_in_enable_vector_exponentiator),
    .vector_exponentiator_data_out_enable(data_out_enable_vector_exponentiator),

    // DATA
    .vector_exponentiator_size_in (size_in_vector_exponentiator),
    .vector_exponentiator_data_in (data_in_vector_exponentiator),
    .vector_exponentiator_data_out(data_out_vector_exponentiator),

    // VECTOR LOGARITHM
    // CONTROL
    .vector_logarithm_start(start_vector_logarithm),
    .vector_logarithm_ready(ready_vector_logarithm),

    .vector_logarithm_data_in_enable (data_in_enable_vector_logarithm),
    .vector_logarithm_data_out_enable(data_out_enable_vector_logarithm),

    // DATA
    .vector_logarithm_size_in (size_in_vector_logarithm),
    .vector_logarithm_data_in (data_in_vector_logarithm),
    .vector_logarithm_data_out(data_out_vector_logarithm),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS MATRIX
    //////////////////////////////////////////////////////////////////////////////

    // MATRIX COSH
    // CONTROL
    .matrix_cosh_start(start_matrix_cosh),
    .matrix_cosh_ready(ready_matrix_cosh),

    .matrix_cosh_data_in_i_enable (data_in_i_enable_matrix_cosh),
    .matrix_cosh_data_in_j_enable (data_in_j_enable_matrix_cosh),
    .matrix_cosh_data_out_i_enable(data_out_i_enable_matrix_cosh),
    .matrix_cosh_data_out_j_enable(data_out_j_enable_matrix_cosh),

    // DATA
    .matrix_cosh_size_i_in(size_i_in_matrix_cosh),
    .matrix_cosh_size_j_in(size_j_in_matrix_cosh),
    .matrix_cosh_data_in  (data_in_matrix_cosh),
    .matrix_cosh_data_out (data_out_matrix_cosh),

    // MATRIX SINH
    // CONTROL
    .matrix_sinh_start(start_matrix_sinh),
    .matrix_sinh_ready(ready_matrix_sinh),

    .matrix_sinh_data_in_i_enable (data_in_i_enable_matrix_sinh),
    .matrix_sinh_data_in_j_enable (data_in_j_enable_matrix_sinh),
    .matrix_sinh_data_out_i_enable(data_out_i_enable_matrix_sinh),
    .matrix_sinh_data_out_j_enable(data_out_j_enable_matrix_sinh),

    // DATA
    .matrix_sinh_size_i_in(size_i_in_matrix_sinh),
    .matrix_sinh_size_j_in(size_j_in_matrix_sinh),
    .matrix_sinh_data_in  (data_in_matrix_sinh),
    .matrix_sinh_data_out (data_out_matrix_sinh),

    // MATRIX TANH
    // CONTROL
    .matrix_tanh_start(start_matrix_tanh),
    .matrix_tanh_ready(ready_matrix_tanh),

    .matrix_tanh_data_in_i_enable (data_in_i_enable_matrix_tanh),
    .matrix_tanh_data_in_j_enable (data_in_j_enable_matrix_tanh),
    .matrix_tanh_data_out_i_enable(data_out_i_enable_matrix_tanh),
    .matrix_tanh_data_out_j_enable(data_out_j_enable_matrix_tanh),

    // DATA
    .matrix_tanh_size_i_in(size_i_in_matrix_tanh),
    .matrix_tanh_size_j_in(size_j_in_matrix_tanh),
    .matrix_tanh_data_in  (data_in_matrix_tanh),
    .matrix_tanh_data_out (data_out_matrix_tanh),

    // MATRIX EXPONENTIATOR
    // CONTROL
    .matrix_exponentiator_start(start_matrix_exponentiator),
    .matrix_exponentiator_ready(ready_matrix_exponentiator),

    .matrix_exponentiator_data_in_i_enable (data_in_i_enable_matrix_exponentiator),
    .matrix_exponentiator_data_in_j_enable (data_in_j_enable_matrix_exponentiator),
    .matrix_exponentiator_data_out_i_enable(data_out_i_enable_matrix_exponentiator),
    .matrix_exponentiator_data_out_j_enable(data_out_j_enable_matrix_exponentiator),

    // DATA
    .matrix_exponentiator_size_i_in(size_i_in_matrix_exponentiator),
    .matrix_exponentiator_size_j_in(size_j_in_matrix_exponentiator),
    .matrix_exponentiator_data_in  (data_in_matrix_exponentiator),
    .matrix_exponentiator_data_out (data_out_matrix_exponentiator),

    // MATRIX LOGARITHM
    // CONTROL
    .matrix_logarithm_start(start_matrix_logarithm),
    .matrix_logarithm_ready(ready_matrix_logarithm),

    .matrix_logarithm_data_in_i_enable (data_in_i_enable_matrix_logarithm),
    .matrix_logarithm_data_in_j_enable (data_in_j_enable_matrix_logarithm),
    .matrix_logarithm_data_out_i_enable(data_out_i_enable_matrix_logarithm),
    .matrix_logarithm_data_out_j_enable(data_out_j_enable_matrix_logarithm),

    // DATA
    .matrix_logarithm_size_i_in(size_i_in_matrix_logarithm),
    .matrix_logarithm_size_j_in(size_j_in_matrix_logarithm),
    .matrix_logarithm_data_in  (data_in_matrix_logarithm),
    .matrix_logarithm_data_out (data_out_matrix_logarithm)
  );

  //////////////////////////////////////////////////////////////////////////////
  // SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // SCALAR COSH
  accelerator_scalar_cosh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_cosh_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_cosh),
    .ready(ready_scalar_cosh),

    // DATA
    .data_in (data_in_scalar_cosh),
    .data_out(data_out_scalar_cosh)
  );

  // SCALAR SINH
  accelerator_scalar_sinh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_sinh_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_sinh),
    .ready(ready_scalar_sinh),

    // DATA
    .data_in (data_in_scalar_sinh),
    .data_out(data_out_scalar_sinh)
  );

  // SCALAR TANH
  accelerator_scalar_tanh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_tanh_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_tanh),
    .ready(ready_scalar_tanh),

    // DATA
    .data_in (data_in_scalar_tanh),
    .data_out(data_out_scalar_tanh)
  );

  // SCALAR EXPONENTIATOR
  accelerator_scalar_exponentiator_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_exponentiator_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_exponentiator),
    .ready(ready_scalar_exponentiator),

    // DATA
    .data_in (data_in_scalar_exponentiator),
    .data_out(data_out_scalar_exponentiator)
  );

  // SCALAR LOGARITHM
  accelerator_scalar_logarithm_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_logarithm_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_logarithm),
    .ready(ready_scalar_logarithm),

    // DATA
    .data_in (data_in_scalar_logarithm),
    .data_out(data_out_scalar_logarithm)
  );

  //////////////////////////////////////////////////////////////////////////////
  // VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR COSH
  accelerator_vector_cosh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_cosh_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_cosh),
    .ready(ready_vector_cosh),

    .data_in_enable (data_in_enable_vector_cosh),
    .data_out_enable(data_out_enable_vector_cosh),

    // DATA
    .size_in (size_in_vector_cosh),
    .data_in (data_in_vector_cosh),
    .data_out(data_out_vector_cosh)
  );

  // VECTOR SINH
  accelerator_vector_sinh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_sinh_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_sinh),
    .ready(ready_vector_sinh),

    .data_in_enable (data_in_enable_vector_sinh),
    .data_out_enable(data_out_enable_vector_sinh),

    // DATA
    .size_in (size_in_vector_sinh),
    .data_in (data_in_vector_sinh),
    .data_out(data_out_vector_sinh)
  );

  // VECTOR TANH
  accelerator_vector_tanh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_tanh_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_tanh),
    .ready(ready_vector_tanh),

    .data_in_enable (data_in_enable_vector_tanh),
    .data_out_enable(data_out_enable_vector_tanh),

    // DATA
    .size_in (size_in_vector_tanh),
    .data_in (data_in_vector_tanh),
    .data_out(data_out_vector_tanh)
  );

  // VECTOR EXPONENTIATOR
  accelerator_vector_exponentiator_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_exponentiator_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_exponentiator),
    .ready(ready_vector_exponentiator),

    .data_in_enable (data_in_enable_vector_exponentiator),
    .data_out_enable(data_out_enable_vector_exponentiator),

    // DATA
    .size_in (size_in_vector_exponentiator),
    .data_in (data_in_vector_exponentiator),
    .data_out(data_out_vector_exponentiator)
  );

  // VECTOR LOGARITHM
  accelerator_vector_logarithm_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_logarithm_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_logarithm),
    .ready(ready_vector_logarithm),

    .data_in_enable (data_in_enable_vector_logarithm),
    .data_out_enable(data_out_enable_vector_logarithm),

    // DATA
    .size_in (size_in_vector_logarithm),
    .data_in (data_in_vector_logarithm),
    .data_out(data_out_vector_logarithm)
  );

  //////////////////////////////////////////////////////////////////////////////
  // MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX COSH
  accelerator_matrix_cosh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_cosh_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_cosh),
    .ready(ready_matrix_cosh),

    .data_in_i_enable (data_in_i_enable_matrix_cosh),
    .data_in_j_enable (data_in_j_enable_matrix_cosh),
    .data_out_i_enable(data_out_i_enable_matrix_cosh),
    .data_out_j_enable(data_out_j_enable_matrix_cosh),

    // DATA
    .size_i_in(size_i_in_matrix_cosh),
    .size_j_in(size_j_in_matrix_cosh),
    .data_in  (data_in_matrix_cosh),
    .data_out (data_out_matrix_cosh)
  );

  // MATRIX SINH
  accelerator_matrix_sinh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_sinh_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_sinh),
    .ready(ready_matrix_sinh),

    .data_in_i_enable (data_in_i_enable_matrix_sinh),
    .data_in_j_enable (data_in_j_enable_matrix_sinh),
    .data_out_i_enable(data_out_i_enable_matrix_sinh),
    .data_out_j_enable(data_out_j_enable_matrix_sinh),

    // DATA
    .size_i_in(size_i_in_matrix_sinh),
    .size_j_in(size_j_in_matrix_sinh),
    .data_in  (data_in_matrix_sinh),
    .data_out (data_out_matrix_sinh)
  );

  // MATRIX TANH
  accelerator_matrix_tanh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_tanh_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_tanh),
    .ready(ready_matrix_tanh),

    .data_in_i_enable (data_in_i_enable_matrix_tanh),
    .data_in_j_enable (data_in_j_enable_matrix_tanh),
    .data_out_i_enable(data_out_i_enable_matrix_tanh),
    .data_out_j_enable(data_out_j_enable_matrix_tanh),

    // DATA
    .size_i_in(size_i_in_matrix_tanh),
    .size_j_in(size_j_in_matrix_tanh),
    .data_in  (data_in_matrix_tanh),
    .data_out (data_out_matrix_tanh)
  );

  // MATRIX EXPONENTIATOR
  accelerator_matrix_exponentiator_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_exponentiator_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_exponentiator),
    .ready(ready_matrix_exponentiator),

    .data_in_i_enable (data_in_i_enable_matrix_exponentiator),
    .data_in_j_enable (data_in_j_enable_matrix_exponentiator),
    .data_out_i_enable(data_out_i_enable_matrix_exponentiator),
    .data_out_j_enable(data_out_j_enable_matrix_exponentiator),

    // DATA
    .size_i_in(size_i_in_matrix_exponentiator),
    .size_j_in(size_j_in_matrix_exponentiator),
    .data_in  (data_in_matrix_exponentiator),
    .data_out (data_out_matrix_exponentiator)
  );

  // MATRIX LOGARITHM
  accelerator_matrix_logarithm_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_logarithm_function (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_logarithm),
    .ready(ready_matrix_logarithm),

    .data_in_i_enable (data_in_i_enable_matrix_logarithm),
    .data_in_j_enable (data_in_j_enable_matrix_logarithm),
    .data_out_i_enable(data_out_i_enable_matrix_logarithm),
    .data_out_j_enable(data_out_j_enable_matrix_logarithm),

    // DATA
    .size_i_in(size_i_in_matrix_logarithm),
    .size_j_in(size_j_in_matrix_logarithm),
    .data_in  (data_in_matrix_logarithm),
    .data_out (data_out_matrix_logarithm)
  );

endmodule
