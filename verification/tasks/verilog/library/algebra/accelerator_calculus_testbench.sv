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

// Run the calculus test sequence and check its responses.
module accelerator_calculus_testbench;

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

  // VECTOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_CASE_1 = 0;

  // MATRIX-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_CASE_1 = 0;

  // TENSOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_TEST = 0;
  parameter STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_TEST = 0;
  parameter STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_CASE_1 = 0;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // GLOBAL
  // Clock and reset for the calculus testbench.
  wire clk;
  wire rst;

  //////////////////////////////////////////////////////////////////////////////
  // VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR DIFFERENTIATION
  // CONTROL
  // Request and completion handshake for the vector differentiation.
  wire start_vector_differentiation;
  wire ready_vector_differentiation;

  // Enable transfers on the data input vector path.
  wire data_in_vector_enable_vector_differentiation;
  wire data_in_scalar_enable_vector_differentiation;
  wire data_out_vector_enable_vector_differentiation;
  wire data_out_scalar_enable_vector_differentiation;

  // DATA
  // Working values for period input vector differentiation.
  wire [DATA_SIZE-1:0] period_in_vector_differentiation;
  wire [DATA_SIZE-1:0] length_in_vector_differentiation;
  wire [DATA_SIZE-1:0] size_in_vector_differentiation;
  wire [DATA_SIZE-1:0] data_in_vector_differentiation;
  wire [DATA_SIZE-1:0] data_out_vector_differentiation;

  //////////////////////////////////////////////////////////////////////////////
  // MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX DIFFERENTIATION
  // CONTROL
  // Request and completion handshake for the matrix differentiation.
  wire start_matrix_differentiation;
  wire ready_matrix_differentiation;

  // Enable transfers on the data input matrix path.
  wire data_in_matrix_enable_matrix_differentiation;
  wire data_in_vector_enable_matrix_differentiation;
  wire data_in_scalar_enable_matrix_differentiation;
  wire data_out_matrix_enable_matrix_differentiation;
  wire data_out_vector_enable_matrix_differentiation;
  wire data_out_scalar_enable_matrix_differentiation;

  // DATA
  // Dimension limits for the calculus testbench.
  wire [DATA_SIZE-1:0] size_i_in_matrix_differentiation;
  wire [DATA_SIZE-1:0] size_j_in_matrix_differentiation;
  wire [DATA_SIZE-1:0] period_in_matrix_differentiation;
  wire [DATA_SIZE-1:0] length_in_matrix_differentiation;
  wire [DATA_SIZE-1:0] data_in_matrix_differentiation;
  wire [DATA_SIZE-1:0] data_out_matrix_differentiation;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Connect the function stimulus to its local interface.
  accelerator_calculus_stimulus #(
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
    .STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_TEST  (STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_TEST      (STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_0(STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_CASE_0    (STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_1(STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_CASE_1    (STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_CASE_1),

    // MATRIX-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_TEST  (STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_TEST      (STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_0(STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_CASE_0    (STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_1(STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_CASE_1    (STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_CASE_1),

    // TENSOR-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_TEST  (STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_TEST),
    .STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_TEST      (STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_TEST),
    .STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_0(STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_0),
    .STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_CASE_0    (STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_CASE_0),
    .STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_1(STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_1),
    .STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_CASE_1    (STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_CASE_1)
  ) u_function_stimulus (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS VECTOR
    //////////////////////////////////////////////////////////////////////////////

    // VECTOR DIFFERENTIATION
    // CONTROL
    .vector_differentiation_start(start_vector_differentiation),
    .vector_differentiation_ready(ready_vector_differentiation),

    .vector_differentiation_data_in_vector_enable(data_in_vector_enable_vector_differentiation),
    .vector_differentiation_data_in_tensor_enable(data_in_scalar_enable_vector_differentiation),

    .vector_differentiation_data_out_vector_enable(data_out_vector_enable_vector_differentiation),
    .vector_differentiation_data_out_tensor_enable(data_out_scalar_enable_vector_differentiation),

    // DATA
    .vector_differentiation_size_in  (size_in_vector_differentiation),
    .VECTOR_DIFFERENTIATION_PERIOD_IN(period_in_vector_differentiation),
    .VECTOR_DIFFERENTIATION_LENGTH_IN(length_in_vector_differentiation),
    .vector_differentiation_data_in  (data_in_vector_differentiation),
    .vector_differentiation_data_out (data_out_vector_differentiation),

    // VECTOR INTEGRATION
    // CONTROL
    .vector_integration_start(start_vector_integration),
    .vector_integration_ready(ready_vector_integration),

    .vector_integration_data_in_vector_enable(data_in_vector_enable_vector_integration),
    .vector_integration_data_in_tensor_enable(data_in_scalar_enable_vector_integration),

    .vector_integration_data_out_vector_enable(data_out_vector_enable_vector_integration),
    .vector_integration_data_out_tensor_enable(data_out_scalar_enable_vector_integration),

    // DATA
    .vector_integration_size_in  (size_in_vector_integration),
    .VECTOR_INTEGRATION_PERIOD_IN(period_in_vector_integration),
    .VECTOR_INTEGRATION_LENGTH_IN(length_in_vector_integration),
    .vector_integration_data_in  (data_in_vector_integration),
    .vector_integration_data_out (data_out_vector_integration),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS MATRIX
    //////////////////////////////////////////////////////////////////////////////

    // MATRIX DIFFERENTIATION
    // CONTROL
    .matrix_differentiation_start(start_matrix_differentiation),
    .matrix_differentiation_ready(ready_matrix_differentiation),

    .matrix_differentiation_data_in_matrix_enable(data_in_matrix_enable_matrix_differentiation),
    .matrix_differentiation_data_in_vector_enable(data_in_vector_enable_matrix_differentiation),
    .matrix_differentiation_data_in_tensor_enable(data_in_scalar_enable_matrix_differentiation),

    .matrix_differentiation_data_out_matrix_enable(data_out_matrix_enable_matrix_differentiation),
    .matrix_differentiation_data_out_vector_enable(data_out_vector_enable_matrix_differentiation),
    .matrix_differentiation_data_out_tensor_enable(data_out_scalar_enable_matrix_differentiation),

    // DATA
    .matrix_differentiation_size_i_in(size_i_in_matrix_differentiation),
    .matrix_differentiation_size_j_in(size_j_in_matrix_differentiation),
    .MATRIX_DIFFERENTIATION_PERIOD_IN(period_in_matrix_differentiation),
    .MATRIX_DIFFERENTIATION_LENGTH_IN(length_in_matrix_differentiation),
    .matrix_differentiation_data_in  (data_in_matrix_differentiation),
    .matrix_differentiation_data_out (data_out_matrix_differentiation),

    // MATRIX INTEGRATION
    // CONTROL
    .matrix_integration_start(start_matrix_integration),
    .matrix_integration_ready(ready_matrix_integration),

    .matrix_integration_data_in_matrix_enable(data_in_matrix_enable_matrix_integration),
    .matrix_integration_data_in_vector_enable(data_in_vector_enable_matrix_integration),
    .matrix_integration_data_in_tensor_enable(data_in_scalar_enable_matrix_integration),

    .matrix_integration_data_out_matrix_enable(data_out_matrix_enable_matrix_integration),
    .matrix_integration_data_out_vector_enable(data_out_vector_enable_matrix_integration),
    .matrix_integration_data_out_tensor_enable(data_out_scalar_enable_matrix_integration),

    // DATA
    .matrix_integration_size_i_in(size_i_in_matrix_integration),
    .matrix_integration_size_j_in(size_j_in_matrix_integration),
    .MATRIX_INTEGRATION_PERIOD_IN(period_in_matrix_integration),
    .MATRIX_INTEGRATION_LENGTH_IN(length_in_matrix_integration),
    .matrix_integration_data_in  (data_in_matrix_integration),
    .matrix_integration_data_out (data_out_matrix_integration)
  );

  //////////////////////////////////////////////////////////////////////////////
  // VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR DIFFERENTIATION
  accelerator_vector_differentiation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_differentiation (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_differentiation),
    .ready(ready_vector_differentiation),

    .DATA_IN_VECTOR_ENABLE (data_in_vector_enable_vector_differentiation),
    .DATA_IN_TENSOR_ENABLE (data_in_scalar_enable_vector_differentiation),
    .DATA_OUT_VECTOR_ENABLE(data_out_vector_enable_vector_differentiation),
    .DATA_OUT_TENSOR_ENABLE(data_out_scalar_enable_vector_differentiation),

    // DATA
    .size_in  (size_in_vector_differentiation),
    .PERIOD_IN(period_in_vector_differentiation),
    .length_in(length_in_vector_differentiation),
    .data_in  (data_in_vector_differentiation),
    .data_out (data_out_vector_differentiation)
  );

  // VECTOR INTEGRATION
  accelerator_vector_integration #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_integration (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_vector_integration),
    .ready(ready_vector_integration),

    .DATA_IN_VECTOR_ENABLE (data_in_vector_enable_vector_integration),
    .DATA_IN_TENSOR_ENABLE (data_in_scalar_enable_vector_integration),
    .DATA_OUT_VECTOR_ENABLE(data_out_vector_enable_vector_integration),
    .DATA_OUT_TENSOR_ENABLE(data_out_scalar_enable_vector_integration),

    // DATA
    .size_in  (size_in_vector_integration),
    .PERIOD_IN(period_in_vector_integration),
    .length_in(length_in_vector_integration),
    .data_in  (data_in_vector_integration),
    .data_out (data_out_vector_integration)
  );

  //////////////////////////////////////////////////////////////////////////////
  // MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX DIFFERENTIATION
  accelerator_matrix_differentiation #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_differentiation (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_differentiation),
    .ready(ready_matrix_differentiation),

    .DATA_IN_MATRIX_ENABLE (data_in_matrix_enable_matrix_differentiation),
    .DATA_IN_VECTOR_ENABLE (data_in_vector_enable_matrix_differentiation),
    .DATA_IN_TENSOR_ENABLE (data_in_scalar_enable_matrix_differentiation),
    .DATA_OUT_MATRIX_ENABLE(data_out_matrix_enable_matrix_differentiation),
    .DATA_OUT_VECTOR_ENABLE(data_out_vector_enable_matrix_differentiation),
    .DATA_OUT_TENSOR_ENABLE(data_out_scalar_enable_matrix_differentiation),

    // DATA
    .size_i_in(size_i_in_matrix_differentiation),
    .size_j_in(size_j_in_matrix_differentiation),
    .PERIOD_IN(period_in_matrix_differentiation),
    .LENGTH_IN(length_in_matrix_differentiation),
    .data_in  (data_in_matrix_differentiation),
    .data_out (data_out_matrix_differentiation)
  );

  // MATRIX INTEGRATION
  accelerator_matrix_integration #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_integration (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_integration),
    .ready(ready_matrix_integration),

    .DATA_IN_MATRIX_ENABLE (data_in_matrix_enable_matrix_integration),
    .DATA_IN_VECTOR_ENABLE (data_in_vector_enable_matrix_integration),
    .DATA_IN_TENSOR_ENABLE (data_in_scalar_enable_matrix_integration),
    .DATA_OUT_MATRIX_ENABLE(data_out_matrix_enable_matrix_integration),
    .DATA_OUT_VECTOR_ENABLE(data_out_vector_enable_matrix_integration),
    .DATA_OUT_TENSOR_ENABLE(data_out_scalar_enable_matrix_integration),

    // DATA
    .size_i_in(size_i_in_matrix_integration),
    .size_j_in(size_j_in_matrix_integration),
    .PERIOD_IN(period_in_matrix_integration),
    .length_in(length_in_matrix_integration),
    .data_in  (data_in_matrix_integration),
    .data_out (data_out_matrix_integration)
  );

endmodule
