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

// Share pnn controller declarations across the design units.
package model_pnn_controller_verilog_pkg;

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Data representation for trainer output.
  typedef struct packed {
    // Working values for matrix w output.
    matrix_buffer_t matrix_w_output;
    vector_buffer_t vector_b_output;
  } trainer_output_t;

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  // Compute the trainer vector differentiation.
  function automatic matrix_buffer_t function_trainer_vector_differentiation(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [DATA_SIZE-1:0] length_in,  // Number of input elements.
    input matrix_buffer_t vector_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_output;

    // Data Inputs
    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        if (t == 0) begin
          // Clear the destination element to the encoded zero.
          vector_output[matrix_index(t, l)] = ZERO_DATA;
        end else begin
          scalar_operation_int =
            function_scalar_float_adder(1'b1, vector_input[matrix_index(t, l)], vector_input[matrix_index(t-1, l)]);

          vector_output[matrix_index(t, l)] = function_scalar_float_multiplier(scalar_operation_int, length_in);
        end
      end
    end

    return vector_output;

  endfunction

  // Compute the trainer matrix differentiation.
  function automatic tensor_buffer_t function_trainer_matrix_differentiation(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [DATA_SIZE-1:0] length_in,  // Number of input elements.
    input tensor_buffer_t matrix_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer_t                 matrix_output;

    // Data Inputs
    for (int t = 0; t < size_t_in; t++) begin
      for (int i = 0; i < size_r_in; i++) begin
        for (int l = 0; l < size_l_in; l++) begin
          if (t == 0) begin
            // Clear the destination element to the encoded zero.
            matrix_output[tensor_index(t, i, l)] = ZERO_DATA;
          end else begin
            scalar_operation_int = function_scalar_float_adder(1'b1, matrix_input[tensor_index(t, i, l)],
                                                               matrix_input[tensor_index(t-1, i, l)]);

            matrix_output[tensor_index(t, i, l)] = function_scalar_float_multiplier(scalar_operation_int, length_in);
          end
        end
      end
    end

    return matrix_output;

  endfunction

  // Compute the model pnn convolutional controller.
  function automatic vector_buffer_t function_model_pnn_convolutional_controller(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input);
    // Intermediate data for the matrix calculation.
    matrix_buffer_t matrix_operation_int;
    vector_buffer_t vector_one_operation_int;
    vector_buffer_t vector_two_operation_int;
    vector_buffer_t vector_h_output;

    // h(t;l) = sigmoid(W(l;x)*x(t;x) + b(l))

    // W(l;x)*x(t;x)
    vector_one_operation_int =
      function_matrix_vector_convolution(size_l_in, size_x_in, size_x_in, matrix_w_input, vector_x_input);

    // b(l)
    vector_two_operation_int = function_vector_float_adder(1'b0, size_l_in, vector_one_operation_int, vector_b_input);

    // logistic(h(t;l))
    vector_h_output = function_vector_logistic(size_l_in, vector_two_operation_int);

    return vector_h_output;

  endfunction

  // Compute the model pnn standard controller.
  function automatic vector_buffer_t function_model_pnn_standard_controller(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input);
    // Intermediate data for the vector calculation.
    vector_buffer_t vector_one_operation_int;
    vector_buffer_t vector_two_operation_int;
    vector_buffer_t vector_h_output;

    // h(t;l) = sigmoid(W(l;x)·x(t;x) + b(l))

    // W(l;x)·x(t;x)
    vector_one_operation_int =
      function_matrix_vector_product(size_l_in, size_x_in, size_x_in, matrix_w_input, vector_x_input);

    // b(l)
    vector_two_operation_int = function_vector_float_adder(1'b0, size_l_in, vector_one_operation_int, vector_b_input);

    // logistic(h(t;l))
    vector_h_output = function_vector_logistic(size_l_in, vector_two_operation_int);

    return vector_h_output;

  endfunction

  // Compute the model pnn w trainer.
  function automatic matrix_buffer_t function_model_pnn_w_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t vector_h_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_dh_int;
    matrix_buffer_t                 matrix_w_output;

    // dW(l;x) = summation(d*(t;l) · x(t;x))[t in 0 to T]

    matrix_w_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int x = 0; x < size_x_in; x++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], vector_x_input[matrix_index(t, x)]);

          matrix_w_output[matrix_index(l, x)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_w_output[matrix_index(l, x)]);
        end
      end
    end

    return matrix_w_output;

  endfunction

  // Compute the model pnn b trainer.
  function automatic vector_buffer_t function_model_pnn_b_trainer(
    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_h_input);
    // Working values for vector dh internal.
    matrix_buffer_t vector_dh_int;
    vector_buffer_t vector_b_output;

    // db(l) = summation(d*(t+1;l))[t in 0 to T]

    vector_b_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        vector_b_output[l] = function_scalar_float_adder(1'b0, vector_dh_int[matrix_index(t, l)], vector_b_output[l]);
      end
    end

    return vector_b_output;

  endfunction

  // Compute the model pnn trainer.
  function automatic trainer_output_t function_model_pnn_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_w_x_input,  // Operand W_X in vector storage.
    input matrix_buffer_t vector_w_h_input,  // Operand W_H in vector storage.
    input matrix_buffer_t vector_b_h_input);
    // Working values for matrix w output.
    matrix_buffer_t  matrix_w_output;
    vector_buffer_t  vector_b_output;
    trainer_output_t trainer_pnn_output;

    // TRAINER_STATE

    matrix_w_output = function_model_pnn_w_trainer(size_t_in, size_x_in, size_l_in, vector_w_x_input, vector_w_h_input);

    vector_b_output = function_model_pnn_b_trainer(size_t_in, size_l_in, vector_b_h_input);

    trainer_pnn_output.matrix_w_output = matrix_w_output;
    trainer_pnn_output.vector_b_output = vector_b_output;

    return trainer_pnn_output;

  endfunction

endpackage
