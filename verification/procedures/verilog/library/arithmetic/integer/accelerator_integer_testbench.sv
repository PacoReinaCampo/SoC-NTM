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

// Run the integer test sequence and check its responses.
module accelerator_integer_testbench;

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
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_TEST = 0;

  // Select the accelerator scalar integer adder case 0 and related cases.
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_0 = 0;

  // Select the accelerator scalar integer adder case 1 and related cases.
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_1 = 0;

  // VECTOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_TEST = 0;

  // Select the accelerator vector integer adder case 0 and related cases.
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE_0 = 0;

  // Select the accelerator vector integer adder case 1 and related cases.
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE_1 = 0;

  // MATRIX-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_TEST = 0;

  // Select the accelerator matrix integer adder case 0 and related cases.
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE_0 = 0;

  // Select the accelerator matrix integer adder case 1 and related cases.
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE_1 = 0;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////
  // GLOBAL
  // Clock and reset for the integer testbench.
  wire clk;
  wire rst;

  //////////////////////////////////////////////////////////////////////////////
  // SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // SCALAR ADDER
  // CONTROL
  // Request and completion handshake for the scalar integer adder.
  wire start_scalar_integer_adder;
  wire ready_scalar_integer_adder;

  // Operation selector for the scalar integer adder.
  wire operation_scalar_integer_adder;

  // DATA
  // Input operands for the scalar integer adder.
  wire [DATA_SIZE-1:0] data_a_in_scalar_integer_adder;
  wire [DATA_SIZE-1:0] data_b_in_scalar_integer_adder;
  wire [DATA_SIZE-1:0] data_out_scalar_integer_adder;
  wire                 overflow_out_scalar_integer_adder;

  // SCALAR MULTIPLIER
  // CONTROL
  // Request and completion handshake for the scalar integer multiplier.
  wire start_scalar_integer_multiplier;
  wire ready_scalar_integer_multiplier;

  // DATA
  // Input operands for the scalar integer multiplier.
  wire [DATA_SIZE-1:0] data_a_in_scalar_integer_multiplier;
  wire [DATA_SIZE-1:0] data_b_in_scalar_integer_multiplier;
  wire [DATA_SIZE-1:0] data_out_scalar_integer_multiplier;
  wire [DATA_SIZE-1:0] overflow_out_scalar_integer_multiplier;

  // SCALAR DIVIDER
  // CONTROL
  // Request and completion handshake for the scalar integer divider.
  wire start_scalar_integer_divider;
  wire ready_scalar_integer_divider;

  // DATA
  // Input operands for the scalar integer divider.
  wire [DATA_SIZE-1:0] data_a_in_scalar_integer_divider;
  wire [DATA_SIZE-1:0] data_b_in_scalar_integer_divider;
  wire [DATA_SIZE-1:0] data_out_scalar_integer_divider;
  wire [DATA_SIZE-1:0] rest_out_scalar_integer_divider;

  //////////////////////////////////////////////////////////////////////////////
  // VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR ADDER
  // CONTROL
  // Request and completion handshake for the vector integer adder.
  wire start_vector_integer_adder;
  wire ready_vector_integer_adder;

  // Operation selector for the vector integer adder.
  wire operation_vector_integer_adder;

  // Transfer strobes for the operand A input.
  wire data_a_in_enable_vector_integer_adder;
  wire data_b_in_enable_vector_integer_adder;
  wire data_out_enable_vector_integer_adder;

  // DATA
  // Dimension limits for the integer testbench.
  wire [DATA_SIZE-1:0] size_in_vector_integer_adder;
  wire [DATA_SIZE-1:0] data_a_in_vector_integer_adder;
  wire [DATA_SIZE-1:0] data_b_in_vector_integer_adder;
  wire [DATA_SIZE-1:0] data_out_vector_integer_adder;
  wire                 overflow_out_vector_integer_adder;

  // VECTOR MULTIPLIER
  // CONTROL
  // Request and completion handshake for the vector integer multiplier.
  wire start_vector_integer_multiplier;
  wire ready_vector_integer_multiplier;

  // Transfer strobes for the operand A input.
  wire data_a_in_enable_vector_integer_multiplier;
  wire data_b_in_enable_vector_integer_multiplier;
  wire data_out_enable_vector_integer_multiplier;

  // DATA
  // Dimension limits for the integer testbench.
  wire [DATA_SIZE-1:0] size_in_vector_integer_multiplier;
  wire [DATA_SIZE-1:0] data_a_in_vector_integer_multiplier;
  wire [DATA_SIZE-1:0] data_b_in_vector_integer_multiplier;
  wire [DATA_SIZE-1:0] data_out_vector_integer_multiplier;
  wire [DATA_SIZE-1:0] overflow_out_vector_integer_multiplier;

  // VECTOR DIVIDER
  // CONTROL
  // Request and completion handshake for the vector integer divider.
  wire start_vector_integer_divider;
  wire ready_vector_integer_divider;

  // Transfer strobes for the operand A input.
  wire data_a_in_enable_vector_integer_divider;
  wire data_b_in_enable_vector_integer_divider;
  wire data_out_enable_vector_integer_divider;

  // DATA
  // Dimension limits for the integer testbench.
  wire [DATA_SIZE-1:0] size_in_vector_integer_divider;
  wire [DATA_SIZE-1:0] data_a_in_vector_integer_divider;
  wire [DATA_SIZE-1:0] data_b_in_vector_integer_divider;
  wire [DATA_SIZE-1:0] data_out_vector_integer_divider;
  wire [DATA_SIZE-1:0] rest_out_vector_integer_divider;

  //////////////////////////////////////////////////////////////////////////////
  // MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX ADDER
  // CONTROL
  // Request and completion handshake for the matrix integer adder.
  wire start_matrix_integer_adder;
  wire ready_matrix_integer_adder;

  // Operation selector for the matrix integer adder.
  wire operation_matrix_integer_adder;

  // Transfer strobes for the operand A input.
  wire data_a_in_i_enable_matrix_integer_adder;
  wire data_a_in_j_enable_matrix_integer_adder;
  wire data_b_in_i_enable_matrix_integer_adder;
  wire data_b_in_j_enable_matrix_integer_adder;
  wire data_out_i_enable_matrix_integer_adder;
  wire data_out_j_enable_matrix_integer_adder;

  // DATA
  // Dimension limits for the integer testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_integer_adder;
  wire [DATA_SIZE-1:0] size_j_in_matrix_integer_adder;
  wire [DATA_SIZE-1:0] data_a_in_matrix_integer_adder;
  wire [DATA_SIZE-1:0] data_b_in_matrix_integer_adder;
  wire [DATA_SIZE-1:0] data_out_matrix_integer_adder;
  wire                 overflow_out_matrix_integer_adder;

  // MATRIX MULTIPLIER
  // CONTROL
  // Request and completion handshake for the matrix integer multiplier.
  wire start_matrix_integer_multiplier;
  wire ready_matrix_integer_multiplier;

  // Transfer strobes for the operand A input.
  wire data_a_in_i_enable_matrix_integer_multiplier;
  wire data_a_in_j_enable_matrix_integer_multiplier;
  wire data_b_in_i_enable_matrix_integer_multiplier;
  wire data_b_in_j_enable_matrix_integer_multiplier;
  wire data_out_i_enable_matrix_integer_multiplier;
  wire data_out_j_enable_matrix_integer_multiplier;

  // DATA
  // Dimension limits for the integer testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_integer_multiplier;
  wire [DATA_SIZE-1:0] size_j_in_matrix_integer_multiplier;
  wire [DATA_SIZE-1:0] data_a_in_matrix_integer_multiplier;
  wire [DATA_SIZE-1:0] data_b_in_matrix_integer_multiplier;
  wire [DATA_SIZE-1:0] data_out_matrix_integer_multiplier;
  wire [DATA_SIZE-1:0] overflow_out_matrix_integer_multiplier;

  // MATRIX DIVIDER
  // CONTROL
  // Request and completion handshake for the matrix integer divider.
  wire start_matrix_integer_divider;
  wire ready_matrix_integer_divider;

  // Transfer strobes for the operand A input.
  wire data_a_in_i_enable_matrix_integer_divider;
  wire data_a_in_j_enable_matrix_integer_divider;
  wire data_b_in_i_enable_matrix_integer_divider;
  wire data_b_in_j_enable_matrix_integer_divider;
  wire data_out_i_enable_matrix_integer_divider;
  wire data_out_j_enable_matrix_integer_divider;

  // DATA
  // Dimension limits for the integer testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_integer_divider;
  wire [DATA_SIZE-1:0] size_j_in_matrix_integer_divider;
  wire [DATA_SIZE-1:0] data_a_in_matrix_integer_divider;
  wire [DATA_SIZE-1:0] data_b_in_matrix_integer_divider;
  wire [DATA_SIZE-1:0] data_out_matrix_integer_divider;
  wire [DATA_SIZE-1:0] rest_out_matrix_integer_divider;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Connect the integer stimulus to its local interface.
  accelerator_integer_stimulus #(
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
    .STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_TEST       (STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_TEST  (STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_TEST     (STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_0     (STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_0(STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_0   (STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_1     (STIMULUS_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_1(STIMULUS_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_1   (STIMULUS_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_1),

    // VECTOR-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_TEST       (STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_TEST  (STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_TEST     (STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE_0     (STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE_0(STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE_0   (STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE_1     (STIMULUS_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE_1(STIMULUS_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE_1   (STIMULUS_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE_1),

    // MATRIX-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_TEST       (STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_TEST  (STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_TEST     (STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE_0     (STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE_0(STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE_0   (STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE_1     (STIMULUS_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE_1(STIMULUS_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE_1   (STIMULUS_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE_1)
  ) u_integer_stimulus (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS SCALAR
    //////////////////////////////////////////////////////////////////////////////

    // SCALAR ADDER
    // CONTROL
    .scalar_integer_adder_start(start_scalar_integer_adder),
    .scalar_integer_adder_ready(ready_scalar_integer_adder),

    .scalar_integer_adder_operation(operation_scalar_integer_adder),

    // DATA
    .scalar_integer_adder_data_a_in(data_a_in_scalar_integer_adder),
    .scalar_integer_adder_data_b_in(data_b_in_scalar_integer_adder),

    .scalar_integer_adder_data_out    (data_out_scalar_integer_adder),
    .scalar_integer_adder_overflow_out(overflow_out_scalar_integer_adder),

    // SCALAR MULTIPLIER
    // CONTROL
    .scalar_integer_multiplier_start(start_scalar_integer_multiplier),
    .scalar_integer_multiplier_ready(ready_scalar_integer_multiplier),

    // DATA
    .scalar_integer_multiplier_data_a_in(data_a_in_scalar_integer_multiplier),
    .scalar_integer_multiplier_data_b_in(data_b_in_scalar_integer_multiplier),

    .scalar_integer_multiplier_data_out    (data_out_scalar_integer_multiplier),
    .scalar_integer_multiplier_overflow_out(overflow_out_scalar_integer_multiplier),

    // SCALAR DIVIDER
    // CONTROL
    .scalar_integer_divider_start(start_scalar_integer_divider),
    .scalar_integer_divider_ready(ready_scalar_integer_divider),

    // DATA
    .scalar_integer_divider_data_a_in(data_a_in_scalar_integer_divider),
    .scalar_integer_divider_data_b_in(data_b_in_scalar_integer_divider),

    .scalar_integer_divider_data_out(data_out_scalar_integer_divider),
    .scalar_integer_divider_rest_out(rest_out_scalar_integer_divider),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS VECTOR
    //////////////////////////////////////////////////////////////////////////////

    // VECTOR ADDER
    // CONTROL
    .vector_integer_adder_start(start_vector_integer_adder),
    .vector_integer_adder_ready(ready_vector_integer_adder),

    .vector_integer_adder_operation(operation_vector_integer_adder),

    .vector_integer_adder_data_a_in_enable(data_a_in_enable_vector_integer_adder),
    .vector_integer_adder_data_b_in_enable(data_b_in_enable_vector_integer_adder),
    .vector_integer_adder_data_out_enable (data_out_enable_vector_integer_adder),

    // DATA
    .vector_integer_adder_size_in  (size_in_vector_integer_adder),
    .vector_integer_adder_data_a_in(data_a_in_vector_integer_adder),
    .vector_integer_adder_data_b_in(data_b_in_vector_integer_adder),

    .vector_integer_adder_data_out    (data_out_vector_integer_adder),
    .vector_integer_adder_overflow_out(overflow_out_vector_integer_adder),

    // VECTOR MULTIPLIER
    // CONTROL
    .vector_integer_multiplier_start(start_vector_integer_multiplier),
    .vector_integer_multiplier_ready(ready_vector_integer_multiplier),

    .vector_integer_multiplier_data_a_in_enable(data_a_in_enable_vector_integer_multiplier),
    .vector_integer_multiplier_data_b_in_enable(data_b_in_enable_vector_integer_multiplier),
    .vector_integer_multiplier_data_out_enable (data_out_enable_vector_integer_multiplier),

    // DATA
    .vector_integer_multiplier_size_in  (size_in_vector_integer_multiplier),
    .vector_integer_multiplier_data_a_in(data_a_in_vector_integer_multiplier),
    .vector_integer_multiplier_data_b_in(data_b_in_vector_integer_multiplier),

    .vector_integer_multiplier_data_out    (data_out_vector_integer_multiplier),
    .vector_integer_multiplier_overflow_out(overflow_out_vector_integer_multiplier),

    // VECTOR DIVIDER
    // CONTROL
    .vector_integer_divider_start(start_vector_integer_divider),
    .vector_integer_divider_ready(ready_vector_integer_divider),

    .vector_integer_divider_data_a_in_enable(data_a_in_enable_vector_integer_divider),
    .vector_integer_divider_data_b_in_enable(data_b_in_enable_vector_integer_divider),
    .vector_integer_divider_data_out_enable (data_out_enable_vector_integer_divider),

    // DATA
    .vector_integer_divider_size_in  (size_in_vector_integer_divider),
    .vector_integer_divider_data_a_in(data_a_in_vector_integer_divider),
    .vector_integer_divider_data_b_in(data_b_in_vector_integer_divider),

    .vector_integer_divider_data_out(data_out_vector_integer_divider),
    .vector_integer_divider_rest_out(rest_out_vector_integer_divider),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS MATRIX
    //////////////////////////////////////////////////////////////////////////////

    // MATRIX ADDER
    // CONTROL
    .matrix_integer_adder_start(start_matrix_integer_adder),
    .matrix_integer_adder_ready(ready_matrix_integer_adder),

    .matrix_integer_adder_operation(operation_matrix_integer_adder),

    .matrix_integer_adder_data_a_in_i_enable(data_a_in_i_enable_matrix_integer_adder),
    .matrix_integer_adder_data_a_in_j_enable(data_a_in_j_enable_matrix_integer_adder),
    .matrix_integer_adder_data_b_in_i_enable(data_b_in_i_enable_matrix_integer_adder),
    .matrix_integer_adder_data_b_in_j_enable(data_b_in_j_enable_matrix_integer_adder),
    .matrix_integer_adder_data_out_i_enable (data_out_i_enable_matrix_integer_adder),
    .matrix_integer_adder_data_out_j_enable (data_out_j_enable_matrix_integer_adder),

    // DATA
    .matrix_integer_adder_size_i_in(size_i_in_matrix_integer_adder),
    .matrix_integer_adder_size_j_in(size_j_in_matrix_integer_adder),
    .matrix_integer_adder_data_a_in(data_a_in_matrix_integer_adder),
    .matrix_integer_adder_data_b_in(data_b_in_matrix_integer_adder),

    .matrix_integer_adder_data_out    (data_out_matrix_integer_adder),
    .matrix_integer_adder_overflow_out(overflow_out_matrix_integer_adder),

    // MATRIX MULTIPLIER
    // CONTROL
    .matrix_integer_multiplier_start(start_matrix_integer_multiplier),
    .matrix_integer_multiplier_ready(ready_matrix_integer_multiplier),

    .matrix_integer_multiplier_data_a_in_i_enable(data_a_in_i_enable_matrix_integer_multiplier),
    .matrix_integer_multiplier_data_a_in_j_enable(data_a_in_j_enable_matrix_integer_multiplier),
    .matrix_integer_multiplier_data_b_in_i_enable(data_b_in_i_enable_matrix_integer_multiplier),
    .matrix_integer_multiplier_data_b_in_j_enable(data_b_in_j_enable_matrix_integer_multiplier),
    .matrix_integer_multiplier_data_out_i_enable (data_out_i_enable_matrix_integer_multiplier),
    .matrix_integer_multiplier_data_out_j_enable (data_out_j_enable_matrix_integer_multiplier),

    // DATA
    .matrix_integer_multiplier_size_i_in(size_i_in_matrix_integer_multiplier),
    .matrix_integer_multiplier_size_j_in(size_j_in_matrix_integer_multiplier),
    .matrix_integer_multiplier_data_a_in(data_a_in_matrix_integer_multiplier),
    .matrix_integer_multiplier_data_b_in(data_b_in_matrix_integer_multiplier),

    .matrix_integer_multiplier_data_out    (data_out_matrix_integer_multiplier),
    .matrix_integer_multiplier_overflow_out(overflow_out_matrix_integer_multiplier),

    // MATRIX DIVIDER
    // CONTROL
    .matrix_integer_divider_start(start_matrix_integer_divider),
    .matrix_integer_divider_ready(ready_matrix_integer_divider),

    .matrix_integer_divider_data_a_in_i_enable(data_a_in_i_enable_matrix_integer_divider),
    .matrix_integer_divider_data_a_in_j_enable(data_a_in_j_enable_matrix_integer_divider),
    .matrix_integer_divider_data_b_in_i_enable(data_b_in_i_enable_matrix_integer_divider),
    .matrix_integer_divider_data_b_in_j_enable(data_b_in_j_enable_matrix_integer_divider),
    .matrix_integer_divider_data_out_i_enable (data_out_i_enable_matrix_integer_divider),
    .matrix_integer_divider_data_out_j_enable (data_out_j_enable_matrix_integer_divider),

    // DATA
    .matrix_integer_divider_size_i_in(size_i_in_matrix_integer_divider),
    .matrix_integer_divider_size_j_in(size_j_in_matrix_integer_divider),
    .matrix_integer_divider_data_a_in(data_a_in_matrix_integer_divider),
    .matrix_integer_divider_data_b_in(data_b_in_matrix_integer_divider),

    .matrix_integer_divider_data_out(data_out_matrix_integer_divider),
    .matrix_integer_divider_rest_out(rest_out_matrix_integer_divider)
  );

  //////////////////////////////////////////////////////////////////////////////
  // SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // SCALAR ADDER
  accelerator_scalar_integer_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_integer_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_integer_adder),
    .ready(ready_scalar_integer_adder),

    .operation(operation_scalar_integer_adder),

    // DATA
    .overflow_out(overflow_out_scalar_integer_adder),
    .data_a_in   (data_a_in_scalar_integer_adder),
    .data_b_in   (data_b_in_scalar_integer_adder),
    .data_out    (data_out_scalar_integer_adder)
  );

  // SCALAR MULTIPLIER
  accelerator_scalar_integer_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_integer_multiplier (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_integer_multiplier),
    .ready(ready_scalar_integer_adder),

    // DATA
    .overflow_out(overflow_out_scalar_integer_multiplier),
    .data_a_in   (data_a_in_scalar_integer_multiplier),
    .data_b_in   (data_b_in_scalar_integer_multiplier),
    .data_out    (data_out_scalar_integer_multiplier)
  );

  // SCALAR DIVIDER
  accelerator_scalar_integer_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_integer_divider (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_integer_divider),
    .ready(ready_scalar_integer_divider),

    // DATA
    .REST_OUT (rest_out_scalar_integer_divider),
    .data_a_in(data_a_in_scalar_integer_divider),
    .data_b_in(data_b_in_scalar_integer_divider),
    .data_out (data_out_scalar_integer_divider)
  );

  //////////////////////////////////////////////////////////////////////////////
  // VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR ADDER
  accelerator_vector_integer_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_integer_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_integer_adder),
    .ready(ready_vector_integer_adder),

    .operation(operation_vector_integer_adder),

    .data_a_in_enable(data_a_in_enable_vector_integer_adder),
    .data_b_in_enable(data_b_in_enable_vector_integer_adder),
    .data_out_enable (data_out_enable_vector_integer_adder),

    // DATA
    .overflow_out(overflow_out_vector_integer_adder),
    .size_in     (size_in_vector_integer_adder),
    .data_a_in   (data_a_in_vector_integer_adder),
    .data_b_in   (data_b_in_vector_integer_adder),
    .data_out    (data_out_vector_integer_adder)
  );

  // VECTOR MULTIPLIER
  accelerator_vector_integer_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_integer_multiplier (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_integer_multiplier),
    .ready(ready_vector_integer_multiplier),

    .data_a_in_enable(data_a_in_enable_vector_integer_multiplier),
    .data_b_in_enable(data_b_in_enable_vector_integer_multiplier),
    .data_out_enable (data_out_enable_vector_integer_multiplier),

    // DATA
    .overflow_out(overflow_out_vector_integer_multiplier),
    .size_in     (size_in_vector_integer_multiplier),
    .data_a_in   (data_a_in_vector_integer_multiplier),
    .data_b_in   (data_b_in_vector_integer_multiplier),
    .data_out    (data_out_vector_integer_multiplier)
  );

  // VECTOR DIVIDER
  accelerator_vector_integer_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_integer_divider (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_integer_divider),
    .ready(ready_vector_integer_divider),

    .data_a_in_enable(data_a_in_enable_vector_integer_divider),
    .data_b_in_enable(data_b_in_enable_vector_integer_divider),
    .data_out_enable (data_out_enable_vector_integer_divider),

    // DATA
    .REST_OUT (rest_out_vector_integer_divider),
    .size_in  (size_in_vector_integer_divider),
    .data_a_in(data_a_in_vector_integer_divider),
    .data_b_in(data_b_in_vector_integer_divider),
    .data_out (data_out_vector_integer_divider)
  );

  //////////////////////////////////////////////////////////////////////////////
  // MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX ADDER
  accelerator_matrix_integer_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_integer_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_integer_adder),
    .ready(ready_matrix_integer_adder),

    .operation(operation_matrix_integer_adder),

    .data_a_in_i_enable(data_a_in_i_enable_matrix_integer_adder),
    .data_a_in_j_enable(data_a_in_j_enable_matrix_integer_adder),
    .data_b_in_i_enable(data_b_in_i_enable_matrix_integer_adder),
    .data_b_in_j_enable(data_b_in_j_enable_matrix_integer_adder),
    .data_out_i_enable (data_out_i_enable_matrix_integer_adder),
    .data_out_j_enable (data_out_j_enable_matrix_integer_adder),

    // DATA
    .overflow_out(overflow_out_matrix_integer_adder),
    .size_i_in   (size_i_in_matrix_integer_adder),
    .size_j_in   (size_j_in_matrix_integer_adder),
    .data_a_in   (data_a_in_matrix_integer_adder),
    .data_b_in   (data_b_in_matrix_integer_adder),
    .data_out    (data_out_matrix_integer_adder)
  );

  // MATRIX MULTIPLIER
  accelerator_matrix_integer_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_integer_multiplier (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_integer_multiplier),
    .ready(ready_matrix_integer_multiplier),

    .data_a_in_i_enable(data_a_in_i_enable_matrix_integer_multiplier),
    .data_a_in_j_enable(data_a_in_j_enable_matrix_integer_multiplier),
    .data_b_in_i_enable(data_b_in_i_enable_matrix_integer_multiplier),
    .data_b_in_j_enable(data_b_in_j_enable_matrix_integer_multiplier),
    .data_out_i_enable (data_out_i_enable_matrix_integer_multiplier),
    .data_out_j_enable (data_out_j_enable_matrix_integer_multiplier),

    // DATA
    .overflow_out(overflow_out_matrix_integer_multiplier),
    .size_i_in   (size_i_in_matrix_integer_multiplier),
    .size_j_in   (size_j_in_matrix_integer_multiplier),
    .data_a_in   (data_a_in_matrix_integer_multiplier),
    .data_b_in   (data_b_in_matrix_integer_multiplier),
    .data_out    (data_out_matrix_integer_multiplier)
  );

  // MATRIX DIVIDER
  accelerator_matrix_integer_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_integer_divider (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_integer_divider),
    .ready(ready_matrix_integer_divider),

    .data_a_in_i_enable(data_a_in_i_enable_matrix_integer_divider),
    .data_a_in_j_enable(data_a_in_j_enable_matrix_integer_divider),
    .data_b_in_i_enable(data_b_in_i_enable_matrix_integer_divider),
    .data_b_in_j_enable(data_b_in_j_enable_matrix_integer_divider),
    .data_out_i_enable (data_out_i_enable_matrix_integer_divider),
    .data_out_j_enable (data_out_j_enable_matrix_integer_divider),

    // DATA
    .REST_OUT (rest_out_matrix_integer_divider),
    .size_i_in(size_i_in_matrix_integer_divider),
    .size_j_in(size_j_in_matrix_integer_divider),
    .data_a_in(data_a_in_matrix_integer_divider),
    .data_b_in(data_b_in_matrix_integer_divider),
    .data_out (data_out_matrix_integer_divider)
  );

endmodule
