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

// Run the algebra test sequence and check its responses.
module accelerator_algebra_testbench;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  // Data and control widths in bits.
  parameter DATA_SIZE = 64;
  parameter CONTROL_SIZE = 4;

  parameter X = 64;  // x in 0 to X-1
  parameter Y = 64;  // y in 0 to Y-1
  parameter N = 64;  // j in 0 to N-1
  parameter W = 64;  // k in 0 to W-1
  parameter L = 64;  // l in 0 to L-1
  parameter R = 64;  // i in 0 to R-1

  parameter SIZE_I = 64;
  parameter SIZE_J = 64;

  // Reference value for size.
  parameter SIZE = 64;

  // VECTOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_DOT_PRODUCT_TEST = 0;

  // Select the accelerator dot product case 0 stimulus.
  parameter STIMULUS_ACCELERATOR_DOT_PRODUCT_CASE_0 = 0;

  // Select the accelerator dot product case 1 stimulus.
  parameter STIMULUS_ACCELERATOR_DOT_PRODUCT_CASE_1 = 0;

  // MATRIX-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_MATRIX_PRODUCT_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_TRANSPOSE_TEST = 0;

  // Select the accelerator matrix product case 0 and related cases.
  parameter STIMULUS_ACCELERATOR_MATRIX_PRODUCT_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_TRANSPOSE_CASE_0 = 0;

  // Select the accelerator matrix product case 1 and related cases.
  parameter STIMULUS_ACCELERATOR_MATRIX_PRODUCT_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_TRANSPOSE_CASE_1 = 0;

  // TENSOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_TENSOR_PRODUCT_TEST = 0;
  parameter STIMULUS_ACCELERATOR_TENSOR_TRANSPOSE_TEST = 0;

  // Select the accelerator tensor product case 0 and related cases.
  parameter STIMULUS_ACCELERATOR_TENSOR_PRODUCT_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_TENSOR_TRANSPOSE_CASE_0 = 0;

  // Select the accelerator tensor product case 1 and related cases.
  parameter STIMULUS_ACCELERATOR_TENSOR_PRODUCT_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_TENSOR_TRANSPOSE_CASE_1 = 0;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // GLOBAL
  // Clock and reset for the algebra testbench.
  wire clk;
  wire rst;

  // DOT PRODUCT
  // CONTROL
  // Request and completion handshake for the dot product.
  wire start_dot_product;
  wire ready_dot_product;

  // Transfer strobes for the operand A input.
  wire data_a_in_enable_dot_product;
  wire data_b_in_enable_dot_product;
  wire data_out_enable_dot_product;

  // DATA
  // Working values for length input dot product.
  wire [DATA_SIZE-1:0] length_in_dot_product;
  wire [DATA_SIZE-1:0] data_a_in_dot_product;
  wire [DATA_SIZE-1:0] data_b_in_dot_product;
  wire [DATA_SIZE-1:0] data_out_dot_product;

  // MATRIX PRODUCT
  // CONTROL
  // Request and completion handshake for the matrix product.
  wire start_matrix_product;
  wire ready_matrix_product;

  // Transfer strobes for the operand A input.
  wire data_a_in_i_enable_matrix_product;
  wire data_a_in_j_enable_matrix_product;
  wire data_b_in_i_enable_matrix_product;
  wire data_b_in_j_enable_matrix_product;
  wire data_out_i_enable_matrix_product;
  wire data_out_j_enable_matrix_product;

  // DATA
  // Dimension limits for the algebra testbench.
  wire [DATA_SIZE-1:0] size_a_i_in_matrix_product;
  wire [DATA_SIZE-1:0] size_a_j_in_matrix_product;
  wire [DATA_SIZE-1:0] size_b_i_in_matrix_product;
  wire [DATA_SIZE-1:0] size_b_j_in_matrix_product;
  wire [DATA_SIZE-1:0] data_a_in_matrix_product;
  wire [DATA_SIZE-1:0] data_b_in_matrix_product;
  wire [DATA_SIZE-1:0] data_out_matrix_product;

  // MATRIX TRANSPOSE
  // CONTROL
  // Request and completion handshake for the matrix transpose.
  wire start_matrix_transpose;
  wire ready_matrix_transpose;

  // Transfer strobes for the data input.
  wire data_in_i_enable_matrix_transpose;
  wire data_in_j_enable_matrix_transpose;
  wire data_out_i_enable_matrix_transpose;
  wire data_out_j_enable_matrix_transpose;

  // DATA
  // Dimension limits for the algebra testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_transpose;
  wire [DATA_SIZE-1:0] size_j_in_matrix_transpose;
  wire [DATA_SIZE-1:0] data_in_matrix_transpose;
  wire [DATA_SIZE-1:0] data_out_matrix_transpose;

  // TENSOR TRANSPOSE
  // CONTROL
  // Request and completion handshake for the tensor transpose.
  wire start_tensor_transpose;
  wire ready_tensor_transpose;

  // Transfer strobes for the data input.
  wire data_in_i_enable_tensor_transpose;
  wire data_in_j_enable_tensor_transpose;
  wire data_in_k_enable_tensor_transpose;

  // Transfer strobes for the data output.
  wire data_out_i_enable_tensor_transpose;
  wire data_out_j_enable_tensor_transpose;
  wire data_out_k_enable_tensor_transpose;

  // DATA
  // Dimension limits for the algebra testbench.
  wire [DATA_SIZE-1:0] size_i_in_tensor_transpose;
  wire [DATA_SIZE-1:0] size_j_in_tensor_transpose;
  wire [DATA_SIZE-1:0] size_k_in_tensor_transpose;
  wire [DATA_SIZE-1:0] data_in_tensor_transpose;
  wire [DATA_SIZE-1:0] data_out_tensor_transpose;

  // TENSOR PRODUCT
  // CONTROL
  // Request and completion handshake for the tensor product.
  wire start_tensor_product;
  wire ready_tensor_product;

  // Transfer strobes for the operand A input.
  wire data_a_in_i_enable_tensor_product;
  wire data_a_in_j_enable_tensor_product;
  wire data_a_in_k_enable_tensor_product;
  wire data_b_in_i_enable_tensor_product;
  wire data_b_in_j_enable_tensor_product;
  wire data_b_in_k_enable_tensor_product;
  wire data_out_i_enable_tensor_product;
  wire data_out_j_enable_tensor_product;
  wire data_out_k_enable_tensor_product;

  // DATA
  // Dimension limits for the algebra testbench.
  wire [DATA_SIZE-1:0] size_a_i_in_tensor_product;
  wire [DATA_SIZE-1:0] size_a_j_in_tensor_product;
  wire [DATA_SIZE-1:0] size_a_k_in_tensor_product;
  wire [DATA_SIZE-1:0] size_b_i_in_tensor_product;
  wire [DATA_SIZE-1:0] size_b_j_in_tensor_product;
  wire [DATA_SIZE-1:0] size_b_k_in_tensor_product;
  wire [DATA_SIZE-1:0] data_a_in_tensor_product;
  wire [DATA_SIZE-1:0] data_b_in_tensor_product;
  wire [DATA_SIZE-1:0] data_out_tensor_product;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Connect the algebra stimulus to its local interface.
  accelerator_algebra_stimulus #(
    // SYSTEM-SIZE
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE),

    .X(X),
    .Y(Y),
    .N(N),
    .W(W),
    .L(L),
    .R(R),

    // VECTOR-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_DOT_PRODUCT_TEST(STIMULUS_ACCELERATOR_DOT_PRODUCT_TEST),

    .STIMULUS_ACCELERATOR_DOT_PRODUCT_CASE_0(STIMULUS_ACCELERATOR_DOT_PRODUCT_CASE_0),

    .STIMULUS_ACCELERATOR_DOT_PRODUCT_CASE_1(STIMULUS_ACCELERATOR_DOT_PRODUCT_CASE_1),

    // MATRIX-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_MATRIX_PRODUCT_TEST  (STIMULUS_ACCELERATOR_MATRIX_PRODUCT_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_TRANSPOSE_TEST(STIMULUS_ACCELERATOR_MATRIX_TRANSPOSE_TEST),

    .STIMULUS_ACCELERATOR_MATRIX_PRODUCT_CASE_0  (STIMULUS_ACCELERATOR_MATRIX_PRODUCT_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_TRANSPOSE_CASE_0(STIMULUS_ACCELERATOR_MATRIX_TRANSPOSE_CASE_0),

    .STIMULUS_ACCELERATOR_MATRIX_PRODUCT_CASE_1  (STIMULUS_ACCELERATOR_MATRIX_PRODUCT_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_TRANSPOSE_CASE_1(STIMULUS_ACCELERATOR_MATRIX_TRANSPOSE_CASE_1),

    // TENSOR-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_TENSOR_PRODUCT_TEST  (STIMULUS_ACCELERATOR_TENSOR_PRODUCT_TEST),
    .STIMULUS_ACCELERATOR_TENSOR_TRANSPOSE_TEST(STIMULUS_ACCELERATOR_TENSOR_TRANSPOSE_TEST),

    .STIMULUS_ACCELERATOR_TENSOR_PRODUCT_CASE_0  (STIMULUS_ACCELERATOR_TENSOR_PRODUCT_CASE_0),
    .STIMULUS_ACCELERATOR_TENSOR_TRANSPOSE_CASE_0(STIMULUS_ACCELERATOR_TENSOR_TRANSPOSE_CASE_0),

    .STIMULUS_ACCELERATOR_TENSOR_PRODUCT_CASE_1  (STIMULUS_ACCELERATOR_TENSOR_PRODUCT_CASE_1),
    .STIMULUS_ACCELERATOR_TENSOR_TRANSPOSE_CASE_1(STIMULUS_ACCELERATOR_TENSOR_TRANSPOSE_CASE_1)
  ) u_algebra_stimulus (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // DOT PRODUCT
    // CONTROL
    .dot_product_start(start_dot_product),
    .dot_product_ready(ready_dot_product),

    .dot_product_data_a_in_enable(data_a_in_enable_dot_product),
    .dot_product_data_b_in_enable(data_b_in_enable_dot_product),
    .dot_product_data_out_enable (data_out_enable_dot_product),

    // DATA
    .dot_product_length_in(length_in_dot_product),
    .dot_product_data_a_in(data_a_in_dot_product),
    .dot_product_data_b_in(data_b_in_matrix_product),
    .dot_product_data_out (data_out_matrix_product),

    // MATRIX PRODUCT
    // CONTROL
    .matrix_product_start(start_matrix_product),
    .matrix_product_ready(ready_matrix_product),

    .matrix_product_data_a_in_i_enable(data_a_in_i_enable_matrix_product),
    .matrix_product_data_a_in_j_enable(data_a_in_j_enable_matrix_product),
    .matrix_product_data_b_in_i_enable(data_b_in_i_enable_matrix_product),
    .matrix_product_data_b_in_j_enable(data_b_in_j_enable_matrix_product),
    .matrix_product_data_out_i_enable (data_out_i_enable_matrix_product),
    .matrix_product_data_out_j_enable (data_out_j_enable_matrix_product),

    // DATA
    .matrix_product_size_a_i_in(size_a_i_in_matrix_product),
    .matrix_product_size_a_j_in(size_a_j_in_matrix_product),
    .matrix_product_size_b_i_in(size_b_i_in_matrix_product),
    .matrix_product_size_b_j_in(size_b_j_in_matrix_product),
    .matrix_product_data_a_in  (data_a_in_matrix_product),
    .matrix_product_data_b_in  (data_b_in_matrix_product),
    .matrix_product_data_out   (data_out_matrix_product),

    // MATRIX TRANSPOSE
    // CONTROL
    .matrix_transpose_start(start_matrix_transpose),
    .matrix_transpose_ready(ready_matrix_transpose),

    .matrix_transpose_data_in_i_enable (data_in_i_enable_matrix_transpose),
    .matrix_transpose_data_in_j_enable (data_in_j_enable_matrix_transpose),
    .matrix_transpose_data_out_i_enable(data_out_i_enable_matrix_transpose),
    .matrix_transpose_data_out_j_enable(data_out_j_enable_matrix_transpose),

    // DATA
    .matrix_transpose_size_i_in(size_i_in_matrix_transpose),
    .matrix_transpose_size_j_in(size_j_in_matrix_transpose),
    .matrix_transpose_data_in  (data_in_matrix_transpose),
    .matrix_transpose_data_out (data_out_matrix_transpose),

    // TENSOR PRODUCT
    // CONTROL
    .tensor_product_start(start_tensor_product),
    .tensor_product_ready(ready_tensor_product),

    .tensor_product_data_a_in_i_enable(data_a_in_i_enable_tensor_product),
    .tensor_product_data_a_in_j_enable(data_a_in_j_enable_tensor_product),
    .tensor_product_data_a_in_k_enable(data_a_in_k_enable_tensor_product),
    .tensor_product_data_b_in_i_enable(data_b_in_i_enable_tensor_product),
    .tensor_product_data_b_in_j_enable(data_b_in_j_enable_tensor_product),
    .tensor_product_data_b_in_k_enable(data_b_in_k_enable_tensor_product),
    .tensor_product_data_out_i_enable (data_out_i_enable_tensor_product),
    .tensor_product_data_out_j_enable (data_out_j_enable_tensor_product),
    .tensor_product_data_out_k_enable (data_out_k_enable_tensor_product),

    // DATA
    .tensor_product_size_a_i_in(size_a_i_in_tensor_product),
    .tensor_product_size_a_j_in(size_a_j_in_tensor_product),
    .tensor_product_size_a_k_in(size_a_k_in_tensor_product),
    .tensor_product_size_b_i_in(size_b_i_in_tensor_product),
    .tensor_product_size_b_j_in(size_b_j_in_tensor_product),
    .tensor_product_size_b_k_in(size_b_k_in_tensor_product),
    .tensor_product_data_a_in  (data_a_in_tensor_product),
    .tensor_product_data_b_in  (data_b_in_tensor_product),
    .tensor_product_data_out   (data_out_tensor_product),

    // TENSOR TRANSPOSE
    // CONTROL
    .tensor_transpose_start(start_tensor_transpose),
    .tensor_transpose_ready(ready_tensor_transpose),

    .tensor_transpose_data_in_i_enable(data_in_i_enable_tensor_transpose),
    .tensor_transpose_data_in_j_enable(data_in_j_enable_tensor_transpose),
    .tensor_transpose_data_in_k_enable(data_in_k_enable_tensor_transpose),

    .tensor_transpose_data_out_i_enable(data_out_i_enable_tensor_transpose),
    .tensor_transpose_data_out_j_enable(data_out_j_enable_tensor_transpose),
    .tensor_transpose_data_out_k_enable(data_out_k_enable_tensor_transpose),

    // DATA
    .tensor_transpose_size_i_in(size_i_in_tensor_transpose),
    .tensor_transpose_size_j_in(size_j_in_tensor_transpose),
    .tensor_transpose_size_k_in(size_k_in_tensor_transpose),
    .tensor_transpose_data_in  (data_in_tensor_transpose),
    .tensor_transpose_data_out (data_out_tensor_transpose)
  );

  // DOT PRODUCT
  accelerator_dot_product #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) dot_product (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_dot_product),
    .ready(ready_dot_product),

    .data_a_in_enable(data_a_in_enable_dot_product),
    .data_b_in_enable(data_b_in_enable_dot_product),
    .data_out_enable (data_out_enable_dot_product),

    // DATA
    .length_in(length_in_dot_product),
    .data_a_in(data_a_in_dot_product),
    .data_b_in(data_b_in_dot_product),
    .data_out (data_out_dot_product)
  );

  // MATRIX PRODUCT
  accelerator_matrix_product #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_product (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_product),
    .ready(ready_matrix_product),

    .data_a_in_i_enable(data_a_in_i_enable_matrix_product),
    .data_a_in_j_enable(data_a_in_j_enable_matrix_product),
    .data_b_in_i_enable(data_b_in_i_enable_matrix_product),
    .data_b_in_j_enable(data_b_in_j_enable_matrix_product),
    .data_out_i_enable (data_out_i_enable_matrix_product),
    .data_out_j_enable (data_out_j_enable_matrix_product),

    // DATA
    .size_a_i_in(size_a_i_in_matrix_product),
    .size_a_j_in(size_a_j_in_matrix_product),
    .size_b_i_in(size_b_i_in_matrix_product),
    .size_b_j_in(size_b_j_in_matrix_product),
    .data_a_in  (data_a_in_matrix_product),
    .data_b_in  (data_b_in_matrix_product),
    .data_out   (data_out_matrix_product)
  );

  // MATRIX TRANSPOSE
  accelerator_matrix_transpose #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_transpose (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_transpose),
    .ready(ready_matrix_transpose),

    .data_in_i_enable (data_in_i_enable_matrix_transpose),
    .data_in_j_enable (data_in_j_enable_matrix_transpose),
    .data_out_i_enable(data_out_i_enable_matrix_transpose),
    .data_out_j_enable(data_out_j_enable_matrix_transpose),

    // DATA
    .size_i_in(size_i_in_matrix_transpose),
    .size_j_in(size_j_in_matrix_transpose),
    .data_in  (data_in_matrix_transpose),
    .data_out (data_out_matrix_transpose)
  );

  // TENSOR PRODUCT
  accelerator_tensor_product #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) tensor_product (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_tensor_product),
    .ready(ready_tensor_product),

    .data_a_in_i_enable(data_a_in_i_enable_tensor_product),
    .data_a_in_j_enable(data_a_in_j_enable_tensor_product),
    .data_a_in_k_enable(data_a_in_k_enable_tensor_product),
    .data_b_in_i_enable(data_b_in_i_enable_tensor_product),
    .data_b_in_j_enable(data_b_in_j_enable_tensor_product),
    .data_b_in_k_enable(data_b_in_k_enable_tensor_product),
    .data_out_i_enable (data_out_i_enable_tensor_product),
    .data_out_j_enable (data_out_j_enable_tensor_product),
    .data_out_k_enable (data_out_k_enable_tensor_product),

    // DATA
    .size_a_i_in(size_a_i_in_tensor_product),
    .size_a_j_in(size_a_j_in_tensor_product),
    .size_a_k_in(size_a_k_in_tensor_product),
    .size_b_i_in(size_b_i_in_tensor_product),
    .size_b_j_in(size_b_j_in_tensor_product),
    .size_b_k_in(size_b_k_in_tensor_product),
    .data_a_in  (data_a_in_tensor_product),
    .data_b_in  (data_b_in_tensor_product),
    .data_out   (data_out_tensor_product)
  );

  // TENSOR TRANSPOSE
  accelerator_tensor_transpose #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) tensor_transpose (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_tensor_transpose),
    .ready(ready_tensor_transpose),

    .data_in_i_enable(data_in_i_enable_tensor_transpose),
    .data_in_j_enable(data_in_j_enable_tensor_transpose),
    .data_in_k_enable(data_in_k_enable_tensor_transpose),

    .data_out_i_enable(data_out_i_enable_tensor_transpose),
    .data_out_j_enable(data_out_j_enable_tensor_transpose),
    .data_out_k_enable(data_out_k_enable_tensor_transpose),

    // DATA
    .size_i_in(size_i_in_tensor_transpose),
    .size_j_in(size_j_in_tensor_transpose),
    .size_k_in(size_k_in_tensor_transpose),
    .data_in  (data_in_tensor_transpose),
    .data_out (data_out_tensor_transpose)
  );

endmodule
