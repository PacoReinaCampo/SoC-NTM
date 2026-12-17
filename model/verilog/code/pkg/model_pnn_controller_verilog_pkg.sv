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

package model_pnn_controller_verilog_pkg;

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  typedef struct packed {
    matrix_buffer matrix_w_output;
    vector_buffer vector_b_output;
  } trainer_output;

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  function automatic matrix_buffer function_trainer_vector_differentiation(input logic [CONTROL_SIZE-1:0] SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [DATA_SIZE-1:0] LENGTH_IN, input matrix_buffer vector_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 vector_output;

    // Data Inputs
    for (int t = 0; t < SIZE_T_IN; t++) begin
      for (int l = 0; l < SIZE_L_IN; l++) begin
        if (t == 0) begin
          vector_output[matrix_index(t, l)] = ZERO_DATA;
        end else begin
          scalar_operation_int              = function_scalar_float_adder(1'b1, vector_input[matrix_index(t, l)], vector_input[matrix_index(t-1, l)]);

          vector_output[matrix_index(t, l)] = function_scalar_float_multiplier(scalar_operation_int, LENGTH_IN);
        end
      end
    end

    return vector_output;

  endfunction

  function automatic tensor_buffer function_trainer_matrix_differentiation(input logic [CONTROL_SIZE-1:0] SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [DATA_SIZE-1:0] LENGTH_IN,
                                                                           input tensor_buffer matrix_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer                 matrix_output;

    // Data Inputs
    for (int t = 0; t < SIZE_T_IN; t++) begin
      for (int i = 0; i < SIZE_R_IN; i++) begin
        for (int l = 0; l < SIZE_L_IN; l++) begin
          if (t == 0) begin
            matrix_output[tensor_index(t, i, l)] = ZERO_DATA;
          end else begin
            scalar_operation_int                 = function_scalar_float_adder(1'b1, matrix_input[tensor_index(t, i, l)], matrix_input[tensor_index(t-1, i, l)]);

            matrix_output[tensor_index(t, i, l)] = function_scalar_float_multiplier(scalar_operation_int, LENGTH_IN);
          end
        end
      end
    end

    return matrix_output;

  endfunction

  function automatic vector_buffer function_model_pnn_convolutional_controller(input logic [CONTROL_SIZE-1:0] SIZE_X_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input matrix_buffer matrix_w_input, input vector_buffer vector_b_input,
                                                                               input vector_buffer vector_x_input);
    matrix_buffer matrix_operation_int;
    vector_buffer vector_one_operation_int;
    vector_buffer vector_two_operation_int;
    vector_buffer vector_h_output;

    // h(t;l) = sigmoid(W(l;x)*x(t;x) + b(l))

    // W(l;x)*x(t;x)
    vector_one_operation_int = function_matrix_vector_convolution(SIZE_L_IN, SIZE_X_IN, SIZE_X_IN, matrix_w_input, vector_x_input);

    // b(l)
    vector_two_operation_int = function_vector_float_adder(1'b0, SIZE_L_IN, vector_one_operation_int, vector_b_input);

    // logistic(h(t;l))
    vector_h_output          = function_vector_logistic(SIZE_L_IN, vector_two_operation_int);

    return vector_h_output;

  endfunction

  function automatic vector_buffer function_model_pnn_standard_controller(input logic [CONTROL_SIZE-1:0] SIZE_X_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input matrix_buffer matrix_w_input, input vector_buffer vector_b_input,
                                                                          input vector_buffer vector_x_input);
    vector_buffer vector_one_operation_int;
    vector_buffer vector_two_operation_int;
    vector_buffer vector_h_output;

    // h(t;l) = sigmoid(W(l;x)·x(t;x) + b(l))

    // W(l;x)·x(t;x)
    vector_one_operation_int = function_matrix_vector_product(SIZE_L_IN, SIZE_X_IN, SIZE_X_IN, matrix_w_input, vector_x_input);

    // b(l)
    vector_two_operation_int = function_vector_float_adder(1'b0, SIZE_L_IN, vector_one_operation_int, vector_b_input);

    // logistic(h(t;l))
    vector_h_output          = function_vector_logistic(SIZE_L_IN, vector_two_operation_int);

    return vector_h_output;

  endfunction

  function automatic matrix_buffer function_model_pnn_w_trainer(input logic [CONTROL_SIZE-1:0] SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_X_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input matrix_buffer vector_x_input,
                                                                input matrix_buffer vector_h_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 vector_dh_int;
    matrix_buffer                 matrix_w_output;

    // dW(l;x) = summation(d*(t;l) · x(t;x))[t in 0 to T]

    matrix_w_output = '0;

    vector_dh_int   = function_trainer_vector_differentiation(SIZE_T_IN, SIZE_L_IN, ONE_DATA, vector_h_input);

    for (int t = 0; t < SIZE_T_IN; t++) begin
      for (int l = 0; l < SIZE_L_IN; l++) begin
        for (int x = 0; x < SIZE_X_IN; x++) begin
          scalar_operation_int                = function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], vector_x_input[matrix_index(t, x)]);

          matrix_w_output[matrix_index(l, x)] = function_scalar_float_adder(1'b0, scalar_operation_int, matrix_w_output[matrix_index(l, x)]);
        end
      end
    end

    return matrix_w_output;

  endfunction

  function automatic vector_buffer function_model_pnn_b_trainer(input logic [CONTROL_SIZE-1:0] SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input matrix_buffer vector_h_input);
    matrix_buffer vector_dh_int;
    vector_buffer vector_b_output;

    // db(l) = summation(d*(t+1;l))[t in 0 to T]

    vector_b_output = '0;

    vector_dh_int   = function_trainer_vector_differentiation(SIZE_T_IN, SIZE_L_IN, ONE_DATA, vector_h_input);

    for (int t = 0; t < SIZE_T_IN; t++) begin
      for (int l = 0; l < SIZE_L_IN; l++) begin
        vector_b_output[l] = function_scalar_float_adder(1'b0, vector_dh_int[matrix_index(t, l)], vector_b_output[l]);
      end
    end

    return vector_b_output;

  endfunction

  function automatic trainer_output function_model_pnn_trainer(input logic [CONTROL_SIZE-1:0] SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_X_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input matrix_buffer vector_w_x_input,
                                                               input matrix_buffer vector_w_h_input, input matrix_buffer vector_b_h_input);
    matrix_buffer  matrix_w_output;
    vector_buffer  vector_b_output;
    trainer_output trainer_pnn_output;

    // TRAINER_STATE

    matrix_w_output                    = function_model_pnn_w_trainer(SIZE_T_IN, SIZE_X_IN, SIZE_L_IN, vector_w_x_input, vector_w_h_input);

    vector_b_output                    = function_model_pnn_b_trainer(SIZE_T_IN, SIZE_L_IN, vector_b_h_input);

    trainer_pnn_output.matrix_w_output = matrix_w_output;
    trainer_pnn_output.vector_b_output = vector_b_output;

    return trainer_pnn_output;

  endfunction

endpackage
