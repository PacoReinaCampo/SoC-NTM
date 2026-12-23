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

// Run the float test sequence and check its responses.
module accelerator_float_testbench;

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
  parameter STIMULUS_ACCELERATOR_SCALAR_ADDER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_DIVIDER_TEST = 0;

  // Select the accelerator scalar adder case 0 and related cases.
  parameter STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_0 = 0;

  // Select the accelerator scalar adder case 1 and related cases.
  parameter STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_1 = 0;

  // VECTOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_VECTOR_ADDER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_DIVIDER_TEST = 0;

  // Select the accelerator vector adder case 0 and related cases.
  parameter STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_0 = 0;

  // Select the accelerator vector adder case 1 and related cases.
  parameter STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_1 = 0;

  // MATRIX-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_MATRIX_ADDER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_DIVIDER_TEST = 0;

  // Select the accelerator matrix adder case 0 and related cases.
  parameter STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_0 = 0;

  // Select the accelerator matrix adder case 1 and related cases.
  parameter STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_1 = 0;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // GLOBAL
  // Clock and reset for the float testbench.
  wire clk;
  wire rst;

  //////////////////////////////////////////////////////////////////////////////
  // SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // SCALAR ADDER
  // CONTROL
  // Request and completion handshake for the scalar float adder.
  wire start_scalar_float_adder;
  wire ready_scalar_float_adder;

  // Operation selector for the scalar float adder.
  wire operation_scalar_float_adder;

  // DATA
  // Input operands for the scalar float adder.
  wire [DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  wire [DATA_SIZE-1:0] data_b_in_scalar_float_adder;
  wire [DATA_SIZE-1:0] data_out_scalar_float_adder;

  // SCALAR MULTIPLIER
  // CONTROL
  // Request and completion handshake for the scalar float multiplier.
  wire start_scalar_float_multiplier;
  wire ready_scalar_float_multiplier;

  // DATA
  // Input operands for the scalar float multiplier.
  wire [DATA_SIZE-1:0] data_a_in_scalar_float_multiplier;
  wire [DATA_SIZE-1:0] data_b_in_scalar_float_multiplier;
  wire [DATA_SIZE-1:0] data_out_scalar_float_multiplier;

  // SCALAR DIVIDER
  // CONTROL
  // Request and completion handshake for the scalar float divider.
  wire start_scalar_float_divider;
  wire ready_scalar_float_divider;

  // DATA
  // Input operands for the scalar float divider.
  wire [DATA_SIZE-1:0] data_a_in_scalar_float_divider;
  wire [DATA_SIZE-1:0] data_b_in_scalar_float_divider;
  wire [DATA_SIZE-1:0] data_out_scalar_float_divider;

  //////////////////////////////////////////////////////////////////////////////
  // VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR ADDER
  // CONTROL
  // Request and completion handshake for the vector float adder.
  wire start_vector_float_adder;
  wire ready_vector_float_adder;

  // Operation selector for the vector float adder.
  wire operation_vector_float_adder;

  // Transfer strobes for the operand A input.
  wire data_a_in_enable_vector_float_adder;
  wire data_b_in_enable_vector_float_adder;
  wire data_out_enable_vector_float_adder;

  // DATA
  // Dimension limits for the float testbench.
  wire [DATA_SIZE-1:0] size_in_vector_float_adder;
  wire [DATA_SIZE-1:0] data_a_in_vector_float_adder;
  wire [DATA_SIZE-1:0] data_b_in_vector_float_adder;
  wire [DATA_SIZE-1:0] data_out_vector_float_adder;

  // VECTOR MULTIPLIER
  // CONTROL
  // Request and completion handshake for the vector float multiplier.
  wire start_vector_float_multiplier;
  wire ready_vector_float_multiplier;

  // Transfer strobes for the operand A input.
  wire data_a_in_enable_vector_float_multiplier;
  wire data_b_in_enable_vector_float_multiplier;
  wire data_out_enable_vector_float_multiplier;

  // DATA
  // Dimension limits for the float testbench.
  wire [DATA_SIZE-1:0] size_in_vector_float_multiplier;
  wire [DATA_SIZE-1:0] data_a_in_vector_float_multiplier;
  wire [DATA_SIZE-1:0] data_b_in_vector_float_multiplier;
  wire [DATA_SIZE-1:0] data_out_vector_float_multiplier;

  // VECTOR DIVIDER
  // CONTROL
  // Request and completion handshake for the vector float divider.
  wire start_vector_float_divider;
  wire ready_vector_float_divider;

  // Transfer strobes for the operand A input.
  wire data_a_in_enable_vector_float_divider;
  wire data_b_in_enable_vector_float_divider;
  wire data_out_enable_vector_float_divider;

  // DATA
  // Dimension limits for the float testbench.
  wire [DATA_SIZE-1:0] size_in_vector_float_divider;
  wire [DATA_SIZE-1:0] data_a_in_vector_float_divider;
  wire [DATA_SIZE-1:0] data_b_in_vector_float_divider;
  wire [DATA_SIZE-1:0] data_out_vector_float_divider;

  //////////////////////////////////////////////////////////////////////////////
  // MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX ADDER
  // CONTROL
  // Request and completion handshake for the matrix float adder.
  wire start_matrix_float_adder;
  wire ready_matrix_float_adder;

  // Operation selector for the matrix float adder.
  wire operation_matrix_float_adder;

  // Transfer strobes for the operand A input.
  wire data_a_in_i_enable_matrix_float_adder;
  wire data_a_in_j_enable_matrix_float_adder;
  wire data_b_in_i_enable_matrix_float_adder;
  wire data_b_in_j_enable_matrix_float_adder;
  wire data_out_i_enable_matrix_float_adder;
  wire data_out_j_enable_matrix_float_adder;

  // DATA
  // Dimension limits for the float testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_float_adder;
  wire [DATA_SIZE-1:0] size_j_in_matrix_float_adder;
  wire [DATA_SIZE-1:0] data_a_in_matrix_float_adder;
  wire [DATA_SIZE-1:0] data_b_in_matrix_float_adder;
  wire [DATA_SIZE-1:0] data_out_matrix_float_adder;

  // MATRIX MULTIPLIER
  // CONTROL
  // Request and completion handshake for the matrix float multiplier.
  wire start_matrix_float_multiplier;
  wire ready_matrix_float_multiplier;

  // Transfer strobes for the operand A input.
  wire data_a_in_i_enable_matrix_float_multiplier;
  wire data_a_in_j_enable_matrix_float_multiplier;
  wire data_b_in_i_enable_matrix_float_multiplier;
  wire data_b_in_j_enable_matrix_float_multiplier;
  wire data_out_i_enable_matrix_float_multiplier;
  wire data_out_j_enable_matrix_float_multiplier;

  // DATA
  // Dimension limits for the float testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_float_multiplier;
  wire [DATA_SIZE-1:0] size_j_in_matrix_float_multiplier;
  wire [DATA_SIZE-1:0] data_a_in_matrix_float_multiplier;
  wire [DATA_SIZE-1:0] data_b_in_matrix_float_multiplier;
  wire [DATA_SIZE-1:0] data_out_matrix_float_multiplier;

  // MATRIX DIVIDER
  // CONTROL
  // Request and completion handshake for the matrix float divider.
  wire start_matrix_float_divider;
  wire ready_matrix_float_divider;

  // Transfer strobes for the operand A input.
  wire data_a_in_i_enable_matrix_float_divider;
  wire data_a_in_j_enable_matrix_float_divider;
  wire data_b_in_i_enable_matrix_float_divider;
  wire data_b_in_j_enable_matrix_float_divider;
  wire data_out_i_enable_matrix_float_divider;
  wire data_out_j_enable_matrix_float_divider;

  // DATA
  // Dimension limits for the float testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_float_divider;
  wire [DATA_SIZE-1:0] size_j_in_matrix_float_divider;
  wire [DATA_SIZE-1:0] data_a_in_matrix_float_divider;
  wire [DATA_SIZE-1:0] data_b_in_matrix_float_divider;
  wire [DATA_SIZE-1:0] data_out_matrix_float_divider;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Connect the float stimulus to its local interface.
  accelerator_float_stimulus #(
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
    .STIMULUS_ACCELERATOR_SCALAR_ADDER_TEST       (STIMULUS_ACCELERATOR_SCALAR_ADDER_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_TEST  (STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_DIVIDER_TEST     (STIMULUS_ACCELERATOR_SCALAR_DIVIDER_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_0     (STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_0(STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_0   (STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_1     (STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_1(STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_1   (STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_1),

    // VECTOR-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_VECTOR_ADDER_TEST       (STIMULUS_ACCELERATOR_VECTOR_ADDER_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_TEST  (STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_DIVIDER_TEST     (STIMULUS_ACCELERATOR_VECTOR_DIVIDER_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_0     (STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_0(STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_0   (STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_1     (STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_1(STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_1   (STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_1),

    // MATRIX-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_MATRIX_ADDER_TEST       (STIMULUS_ACCELERATOR_MATRIX_ADDER_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_TEST  (STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_DIVIDER_TEST     (STIMULUS_ACCELERATOR_MATRIX_DIVIDER_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_0     (STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_0(STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_0   (STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_1     (STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_1(STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_1   (STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_1)
  ) u_float_stimulus (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS SCALAR
    //////////////////////////////////////////////////////////////////////////////

    // SCALAR ADDER
    // CONTROL
    .scalar_adder_start(start_scalar_float_adder),
    .scalar_adder_ready(ready_scalar_float_adder),

    .scalar_adder_operation(operation_scalar_float_adder),

    // DATA
    .scalar_adder_data_a_in(data_a_in_scalar_float_adder),
    .scalar_adder_data_b_in(data_b_in_scalar_float_adder),
    .scalar_adder_data_out (data_out_scalar_float_adder),

    // SCALAR MULTIPLIER
    // CONTROL
    .scalar_multiplier_start(start_scalar_float_multiplier),
    .scalar_multiplier_ready(ready_scalar_float_multiplier),

    // DATA
    .scalar_multiplier_data_a_in(data_a_in_scalar_float_multiplier),
    .scalar_multiplier_data_b_in(data_b_in_scalar_float_multiplier),
    .scalar_multiplier_data_out (data_out_scalar_float_multiplier),

    // SCALAR DIVIDER
    // CONTROL
    .scalar_divider_start(start_scalar_float_divider),
    .scalar_divider_ready(ready_scalar_float_divider),

    // DATA
    .scalar_divider_data_a_in(data_a_in_scalar_float_divider),
    .scalar_divider_data_b_in(data_b_in_scalar_float_divider),
    .scalar_divider_data_out (data_out_scalar_float_divider),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS VECTOR
    //////////////////////////////////////////////////////////////////////////////

    // VECTOR ADDER
    // CONTROL
    .vector_adder_start(start_vector_float_adder),
    .vector_adder_ready(ready_vector_float_adder),

    .vector_adder_operation(operation_vector_float_adder),

    .vector_adder_data_a_in_enable(data_a_in_enable_vector_float_adder),
    .vector_adder_data_b_in_enable(data_b_in_enable_vector_float_adder),
    .vector_adder_data_out_enable (data_out_enable_vector_float_adder),

    // DATA
    .vector_adder_size_in  (size_in_vector_float_adder),
    .vector_adder_data_a_in(data_a_in_vector_float_adder),
    .vector_adder_data_b_in(data_b_in_vector_float_adder),
    .vector_adder_data_out (data_out_vector_float_adder),

    // VECTOR MULTIPLIER
    // CONTROL
    .vector_multiplier_start(start_vector_float_multiplier),
    .vector_multiplier_ready(ready_vector_float_multiplier),

    .vector_multiplier_data_a_in_enable(data_a_in_enable_vector_float_multiplier),
    .vector_multiplier_data_b_in_enable(data_b_in_enable_vector_float_multiplier),
    .vector_multiplier_data_out_enable (data_out_enable_vector_float_multiplier),

    // DATA
    .vector_multiplier_size_in  (size_in_vector_float_multiplier),
    .vector_multiplier_data_a_in(data_a_in_vector_float_multiplier),
    .vector_multiplier_data_b_in(data_b_in_vector_float_multiplier),
    .vector_multiplier_data_out (data_out_vector_float_multiplier),

    // VECTOR DIVIDER
    // CONTROL
    .vector_divider_start(start_vector_float_divider),
    .vector_divider_ready(ready_vector_float_divider),

    .vector_divider_data_a_in_enable(data_a_in_enable_vector_float_divider),
    .vector_divider_data_b_in_enable(data_b_in_enable_vector_float_divider),
    .vector_divider_data_out_enable (data_out_enable_vector_float_divider),

    // DATA
    .vector_divider_size_in  (size_in_vector_float_divider),
    .vector_divider_data_a_in(data_a_in_vector_float_divider),
    .vector_divider_data_b_in(data_b_in_vector_float_divider),
    .vector_divider_data_out (data_out_vector_float_divider),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS MATRIX
    //////////////////////////////////////////////////////////////////////////////

    // MATRIX ADDER
    // CONTROL
    .matrix_adder_start(start_matrix_float_adder),
    .matrix_adder_ready(ready_matrix_float_adder),

    .matrix_adder_operation(operation_matrix_float_adder),

    .matrix_adder_data_a_in_i_enable(data_a_in_i_enable_matrix_float_adder),
    .matrix_adder_data_a_in_j_enable(data_a_in_j_enable_matrix_float_adder),
    .matrix_adder_data_b_in_i_enable(data_b_in_i_enable_matrix_float_adder),
    .matrix_adder_data_b_in_j_enable(data_b_in_j_enable_matrix_float_adder),
    .matrix_adder_data_out_i_enable (data_out_i_enable_matrix_float_adder),
    .matrix_adder_data_out_j_enable (data_out_j_enable_matrix_float_adder),

    // DATA
    .matrix_adder_size_i_in(size_i_in_matrix_float_adder),
    .matrix_adder_size_j_in(size_j_in_matrix_float_adder),
    .matrix_adder_data_a_in(data_a_in_matrix_float_adder),
    .matrix_adder_data_b_in(data_b_in_matrix_float_adder),
    .matrix_adder_data_out (data_out_matrix_float_adder),

    // MATRIX MULTIPLIER
    // CONTROL
    .matrix_multiplier_start(start_matrix_float_multiplier),
    .matrix_multiplier_ready(ready_matrix_float_multiplier),

    .matrix_multiplier_data_a_in_i_enable(data_a_in_i_enable_matrix_float_multiplier),
    .matrix_multiplier_data_a_in_j_enable(data_a_in_j_enable_matrix_float_multiplier),
    .matrix_multiplier_data_b_in_i_enable(data_b_in_i_enable_matrix_float_multiplier),
    .matrix_multiplier_data_b_in_j_enable(data_b_in_j_enable_matrix_float_multiplier),
    .matrix_multiplier_data_out_i_enable (data_out_i_enable_matrix_float_multiplier),
    .matrix_multiplier_data_out_j_enable (data_out_j_enable_matrix_float_multiplier),

    // DATA
    .matrix_multiplier_size_i_in(size_i_in_matrix_float_multiplier),
    .matrix_multiplier_size_j_in(size_j_in_matrix_float_multiplier),
    .matrix_multiplier_data_a_in(data_a_in_matrix_float_multiplier),
    .matrix_multiplier_data_b_in(data_b_in_matrix_float_multiplier),
    .matrix_multiplier_data_out (data_out_matrix_float_multiplier),

    // MATRIX DIVIDER
    // CONTROL
    .matrix_divider_start(start_matrix_float_divider),
    .matrix_divider_ready(ready_matrix_float_divider),

    .matrix_divider_data_a_in_i_enable(data_a_in_i_enable_matrix_float_divider),
    .matrix_divider_data_a_in_j_enable(data_a_in_j_enable_matrix_float_divider),
    .matrix_divider_data_b_in_i_enable(data_b_in_i_enable_matrix_float_divider),
    .matrix_divider_data_b_in_j_enable(data_b_in_j_enable_matrix_float_divider),
    .matrix_divider_data_out_i_enable (data_out_i_enable_matrix_float_divider),
    .matrix_divider_data_out_j_enable (data_out_j_enable_matrix_float_divider),

    // DATA
    .matrix_divider_size_i_in(size_i_in_matrix_float_divider),
    .matrix_divider_size_j_in(size_j_in_matrix_float_divider),
    .matrix_divider_data_a_in(data_a_in_matrix_float_divider),
    .matrix_divider_data_b_in(data_b_in_matrix_float_divider),
    .matrix_divider_data_out (data_out_matrix_float_divider)
  );

  //////////////////////////////////////////////////////////////////////////////
  // SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // SCALAR ADDER
  accelerator_scalar_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_float_adder),
    .ready(ready_scalar_float_adder),

    .operation(operation_scalar_float_adder),

    // DATA
    .data_a_in(data_a_in_scalar_float_adder),
    .data_b_in(data_b_in_scalar_float_adder),
    .data_out (data_out_scalar_float_adder)
  );

  // SCALAR MULTIPLIER
  accelerator_scalar_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_multiplier (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_float_multiplier),
    .ready(ready_scalar_float_adder),

    // DATA
    .data_a_in(data_a_in_scalar_float_multiplier),
    .data_b_in(data_b_in_scalar_float_multiplier),
    .data_out (data_out_scalar_float_multiplier)
  );

  // SCALAR DIVIDER
  accelerator_scalar_float_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_divider (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_scalar_float_divider),
    .ready(ready_scalar_float_divider),

    // DATA
    .data_a_in(data_a_in_scalar_float_divider),
    .data_b_in(data_b_in_scalar_float_divider),
    .data_out (data_out_scalar_float_divider)
  );

  //////////////////////////////////////////////////////////////////////////////
  // VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR ADDER
  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_float_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_float_adder),
    .ready(ready_vector_float_adder),

    .operation(operation_vector_float_adder),

    .data_a_in_enable(data_a_in_enable_vector_float_adder),
    .data_b_in_enable(data_b_in_enable_vector_float_adder),
    .data_out_enable (data_out_enable_vector_float_adder),

    // DATA
    .size_in  (size_in_vector_float_adder),
    .data_a_in(data_a_in_vector_float_adder),
    .data_b_in(data_b_in_vector_float_adder),
    .data_out (data_out_vector_float_adder)
  );

  // VECTOR MULTIPLIER
  accelerator_vector_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_float_multiplier (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_float_multiplier),
    .ready(ready_vector_float_multiplier),

    .data_a_in_enable(data_a_in_enable_vector_float_multiplier),
    .data_b_in_enable(data_b_in_enable_vector_float_multiplier),
    .data_out_enable (data_out_enable_vector_float_multiplier),

    // DATA
    .size_in  (size_in_vector_float_multiplier),
    .data_a_in(data_a_in_vector_float_multiplier),
    .data_b_in(data_b_in_vector_float_multiplier),
    .data_out (data_out_vector_float_multiplier)
  );

  // VECTOR DIVIDER
  accelerator_vector_float_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_float_divider (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_float_divider),
    .ready(ready_vector_float_divider),

    .data_a_in_enable(data_a_in_enable_vector_float_divider),
    .data_b_in_enable(data_b_in_enable_vector_float_divider),
    .data_out_enable (data_out_enable_vector_float_divider),

    // DATA
    .size_in  (size_in_vector_float_divider),
    .data_a_in(data_a_in_vector_float_divider),
    .data_b_in(data_b_in_vector_float_divider),
    .data_out (data_out_vector_float_divider)
  );

  //////////////////////////////////////////////////////////////////////////////
  // MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX ADDER
  accelerator_matrix_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_float_adder (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_float_adder),
    .ready(ready_matrix_float_adder),

    .operation(operation_matrix_float_adder),

    .data_a_in_i_enable(data_a_in_i_enable_matrix_float_adder),
    .data_a_in_j_enable(data_a_in_j_enable_matrix_float_adder),
    .data_b_in_i_enable(data_b_in_i_enable_matrix_float_adder),
    .data_b_in_j_enable(data_b_in_j_enable_matrix_float_adder),
    .data_out_i_enable (data_out_i_enable_matrix_float_adder),
    .data_out_j_enable (data_out_j_enable_matrix_float_adder),

    // DATA
    .size_i_in(size_i_in_matrix_float_adder),
    .size_j_in(size_j_in_matrix_float_adder),
    .data_a_in(data_a_in_matrix_float_adder),
    .data_b_in(data_b_in_matrix_float_adder),
    .data_out (data_out_matrix_float_adder)
  );

  // MATRIX MULTIPLIER
  accelerator_matrix_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_float_multiplier (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_float_multiplier),
    .ready(ready_matrix_float_multiplier),

    .data_a_in_i_enable(data_a_in_i_enable_matrix_float_multiplier),
    .data_a_in_j_enable(data_a_in_j_enable_matrix_float_multiplier),
    .data_b_in_i_enable(data_b_in_i_enable_matrix_float_multiplier),
    .data_b_in_j_enable(data_b_in_j_enable_matrix_float_multiplier),
    .data_out_i_enable (data_out_i_enable_matrix_float_multiplier),
    .data_out_j_enable (data_out_j_enable_matrix_float_multiplier),

    // DATA
    .size_i_in(size_i_in_matrix_float_multiplier),
    .size_j_in(size_j_in_matrix_float_multiplier),
    .data_a_in(data_a_in_matrix_float_multiplier),
    .data_b_in(data_b_in_matrix_float_multiplier),
    .data_out (data_out_matrix_float_multiplier)
  );

  // MATRIX DIVIDER
  accelerator_matrix_float_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_float_divider (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_float_divider),
    .ready(ready_matrix_float_divider),

    .data_a_in_i_enable(data_a_in_i_enable_matrix_float_divider),
    .data_a_in_j_enable(data_a_in_j_enable_matrix_float_divider),
    .data_b_in_i_enable(data_b_in_i_enable_matrix_float_divider),
    .data_b_in_j_enable(data_b_in_j_enable_matrix_float_divider),
    .data_out_i_enable (data_out_i_enable_matrix_float_divider),
    .data_out_j_enable (data_out_j_enable_matrix_float_divider),

    // DATA
    .size_i_in(size_i_in_matrix_float_divider),
    .size_j_in(size_j_in_matrix_float_divider),
    .data_a_in(data_a_in_matrix_float_divider),
    .data_b_in(data_b_in_matrix_float_divider),
    .data_out (data_out_matrix_float_divider)
  );

endmodule
