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

package model_fnn_controller_verilog_pkg;

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  typedef struct packed {
    matrix_buffer matrix_w_output;
    tensor_buffer tensor_k_output;
    matrix_buffer matrix_v_output;
    tensor_buffer tensor_d_output;
    matrix_buffer matrix_u_output;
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

  function automatic vector_buffer function_model_fnn_convolutional_controller(
    input logic [CONTROL_SIZE-1:0] SIZE_X_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input logic [CONTROL_SIZE-1:0] SIZE_S_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN,
    input matrix_buffer matrix_w_input, input tensor_buffer tensor_k_input, input matrix_buffer matrix_u_input, input matrix_buffer matrix_v_input, input tensor_buffer tensor_d_input, input vector_buffer vector_b_input, input vector_buffer vector_x_input,
    input matrix_buffer matrix_r_input, input vector_buffer vector_xi_input, input matrix_buffer matrix_rho_input, input vector_buffer vector_h_input);
    matrix_buffer matrix_operation_int;
    vector_buffer vector_one_operation_int;
    vector_buffer vector_two_operation_int;
    vector_buffer vector_h_output;

    // h(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

    // K(i;l;k)*r(t;i;k)
    matrix_operation_int     = function_tensor_matrix_convolution(SIZE_R_IN, SIZE_L_IN, SIZE_W_IN, SIZE_R_IN, SIZE_W_IN, tensor_k_input, matrix_r_input);

    vector_one_operation_int = function_vector_summation(SIZE_L_IN, SIZE_R_IN, matrix_operation_int);

    // W(l;x)*x(t;x)
    vector_two_operation_int = function_matrix_vector_convolution(SIZE_L_IN, SIZE_X_IN, SIZE_X_IN, matrix_w_input, vector_x_input);

    vector_one_operation_int = function_vector_float_adder(1'b0, SIZE_L_IN, vector_one_operation_int, vector_two_operation_int);

    // V(l;s)*xi(t;s)
    vector_two_operation_int = function_matrix_vector_convolution(SIZE_L_IN, SIZE_S_IN, SIZE_S_IN, matrix_v_input, vector_xi_input);

    vector_one_operation_int = function_vector_float_adder(1'b0, SIZE_L_IN, vector_one_operation_int, vector_two_operation_int);

    // D(i;l;m)*rho(t;i;m)
    matrix_operation_int     = function_tensor_matrix_convolution(SIZE_R_IN, SIZE_L_IN, SIZE_M_IN, SIZE_R_IN, SIZE_M_IN, tensor_d_input, matrix_rho_input);

    vector_two_operation_int = function_vector_summation(SIZE_L_IN, SIZE_R_IN, matrix_operation_int);

    // b(l)
    vector_one_operation_int = function_vector_float_adder(1'b0, SIZE_L_IN, vector_b_input, vector_two_operation_int);

    // U(l;l)*h(t-1;l)
    vector_two_operation_int = function_matrix_vector_convolution(SIZE_L_IN, SIZE_L_IN, SIZE_L_IN, matrix_u_input, vector_h_input);

    vector_one_operation_int = function_vector_float_adder(1'b0, SIZE_L_IN, vector_one_operation_int, vector_two_operation_int);

    // logistic(h(t;l))
    vector_h_output          = function_vector_logistic(SIZE_L_IN, vector_one_operation_int);

    return vector_h_output;

  endfunction

  function automatic vector_buffer function_model_fnn_standard_controller(input logic [CONTROL_SIZE-1:0] SIZE_X_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_R_IN,
                                                                          input logic [CONTROL_SIZE-1:0] SIZE_S_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN, input matrix_buffer matrix_w_input, input tensor_buffer tensor_k_input,
                                                                          input matrix_buffer matrix_u_input, input matrix_buffer matrix_v_input, input tensor_buffer tensor_d_input, input vector_buffer vector_b_input, input vector_buffer vector_x_input,
                                                                          input matrix_buffer matrix_r_input, input vector_buffer vector_xi_input, input matrix_buffer matrix_rho_input, input vector_buffer vector_h_input);
    matrix_buffer matrix_operation_int;
    vector_buffer vector_one_operation_int;
    vector_buffer vector_two_operation_int;
    vector_buffer vector_h_output;

    // h(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))

    // K(i;l;k)·r(t;i;k)
    matrix_operation_int     = function_tensor_matrix_product(SIZE_R_IN, SIZE_L_IN, SIZE_W_IN, SIZE_R_IN, SIZE_W_IN, tensor_k_input, matrix_r_input);

    vector_one_operation_int = function_vector_summation(SIZE_L_IN, SIZE_R_IN, matrix_operation_int);

    // W(l;x)·x(t;x)
    vector_two_operation_int = function_matrix_vector_product(SIZE_L_IN, SIZE_X_IN, SIZE_X_IN, matrix_w_input, vector_x_input);

    vector_one_operation_int = function_vector_float_adder(1'b0, SIZE_L_IN, vector_one_operation_int, vector_two_operation_int);

    // V(l;s)·xi(t;s)
    vector_two_operation_int = function_matrix_vector_product(SIZE_L_IN, SIZE_S_IN, SIZE_S_IN, matrix_v_input, vector_xi_input);

    vector_one_operation_int = function_vector_float_adder(1'b0, SIZE_L_IN, vector_one_operation_int, vector_two_operation_int);

    // D(i;l;m)·rho(t;i;m)
    matrix_operation_int     = function_tensor_matrix_product(SIZE_R_IN, SIZE_L_IN, SIZE_M_IN, SIZE_R_IN, SIZE_M_IN, tensor_d_input, matrix_rho_input);

    vector_two_operation_int = function_vector_summation(SIZE_L_IN, SIZE_R_IN, matrix_operation_int);

    // b(l)
    vector_one_operation_int = function_vector_float_adder(1'b0, SIZE_L_IN, vector_b_input, vector_two_operation_int);

    // U(l;l)·h(t-1;l)
    vector_two_operation_int = function_matrix_vector_product(SIZE_L_IN, SIZE_L_IN, SIZE_L_IN, matrix_u_input, vector_h_input);

    vector_one_operation_int = function_vector_float_adder(1'b0, SIZE_L_IN, vector_one_operation_int, vector_two_operation_int);

    // logistic(h(t;l))
    vector_h_output          = function_vector_logistic(SIZE_L_IN, vector_one_operation_int);

    return vector_h_output;

  endfunction

  function automatic matrix_buffer function_model_fnn_w_trainer(input logic [CONTROL_SIZE-1:0] SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_X_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input matrix_buffer vector_x_input,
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

  function automatic tensor_buffer function_model_fnn_k_trainer(input logic [CONTROL_SIZE-1:0] SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_R_IN,
                                                                input tensor_buffer matrix_r_input, input matrix_buffer vector_h_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 vector_dh_int;
    tensor_buffer                 tensor_k_output;

    // dK(l;i;k) = summation(d*(t;l) · r(t;i;k))[t in 0 to T-1]

    tensor_k_output = '0;

    vector_dh_int   = function_trainer_vector_differentiation(SIZE_T_IN, SIZE_L_IN, ONE_DATA, vector_h_input);

    for (int t = 0; t < SIZE_T_IN; t++) begin
      for (int l = 0; l < SIZE_L_IN; l++) begin
        for (int i = 0; i < SIZE_R_IN; i++) begin
          for (int k = 0; k < SIZE_W_IN; k++) begin
            scalar_operation_int                   = function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], matrix_r_input[tensor_index(t, i, k)]);

            tensor_k_output[tensor_index(l, i, k)] = function_scalar_float_adder(1'b0, scalar_operation_int, tensor_k_output[tensor_index(l, i, k)]);
          end
        end
      end
    end

    return tensor_k_output;

  endfunction

  function automatic matrix_buffer function_model_fnn_u_trainer(input logic [CONTROL_SIZE-1:0] SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input matrix_buffer vector_h_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 vector_dh_int;
    matrix_buffer                 matrix_u_output;

    // dU(l;m) = summation(d*(t+1;l) · h(t;l))[t in 0 to T-1]

    matrix_u_output = '0;

    vector_dh_int   = function_trainer_vector_differentiation(SIZE_T_IN, SIZE_L_IN, ONE_DATA, vector_h_input);

    for (int t = 0; t < SIZE_T_IN; t++) begin
      for (int l = 0; l < SIZE_L_IN; l++) begin
        for (int m = 0; m < SIZE_L_IN; m++) begin
          scalar_operation_int                = function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], vector_h_input[matrix_index(t, m)]);

          matrix_u_output[matrix_index(l, m)] = function_scalar_float_adder(1'b0, scalar_operation_int, matrix_u_output[matrix_index(l, m)]);
        end
      end
    end

    return matrix_u_output;

  endfunction

  function automatic matrix_buffer function_model_fnn_v_trainer(input logic [CONTROL_SIZE-1:0] SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_S_IN, input matrix_buffer vector_xi_input,
                                                                input matrix_buffer vector_h_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 vector_dh_int;
    matrix_buffer                 matrix_v_output;

    // dV(l;s) = summation(d*(t;l) · xi(t;s))[t in 0 to T-1]

    matrix_v_output = '0;

    vector_dh_int   = function_trainer_vector_differentiation(SIZE_T_IN, SIZE_L_IN, ONE_DATA, vector_h_input);

    for (int t = 0; t < SIZE_T_IN; t++) begin
      for (int l = 0; l < SIZE_L_IN; l++) begin
        for (int s = 0; s < SIZE_S_IN; s++) begin
          scalar_operation_int                = function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], vector_xi_input[matrix_index(t, s)]);

          matrix_v_output[matrix_index(l, s)] = function_scalar_float_adder(1'b0, scalar_operation_int, matrix_v_output[matrix_index(l, s)]);
        end
      end
    end

    return matrix_v_output;

  endfunction

  function automatic tensor_buffer function_model_fnn_d_trainer(input logic [CONTROL_SIZE-1:0] SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN,
                                                                input tensor_buffer matrix_rho_input, input matrix_buffer vector_h_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 vector_dh_int;
    tensor_buffer                 tensor_d_output;

    // dD(l;i;m) = summation(d*(t;l) · rho(t;i;m))[t in 0 to T-1]

    tensor_d_output = '0;

    vector_dh_int   = function_trainer_vector_differentiation(SIZE_T_IN, SIZE_L_IN, ONE_DATA, vector_h_input);

    for (int t = 0; t < SIZE_T_IN; t++) begin
      for (int l = 0; l < SIZE_L_IN; l++) begin
        for (int i = 0; i < SIZE_R_IN; i++) begin
          for (int m = 0; m < SIZE_M_IN; m++) begin
            scalar_operation_int                   = function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], matrix_rho_input[tensor_index(t, i, m)]);

            tensor_d_output[tensor_index(l, i, m)] = function_scalar_float_adder(1'b0, scalar_operation_int, tensor_d_output[tensor_index(l, i, m)]);
          end
        end
      end
    end

    return tensor_d_output;

  endfunction

  function automatic vector_buffer function_model_fnn_b_trainer(input logic [CONTROL_SIZE-1:0] SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input matrix_buffer vector_h_input);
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

  function automatic trainer_output function_model_fnn_trainer(
    input logic [CONTROL_SIZE-1:0] SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_X_IN, input logic [CONTROL_SIZE-1:0] SIZE_Y_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN,
    input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input logic [CONTROL_SIZE-1:0] SIZE_S_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN, input matrix_buffer vector_w_x_input, input tensor_buffer matrix_w_r_input, input matrix_buffer vector_w_xi_input,
    input tensor_buffer matrix_w_rho_input, input matrix_buffer vector_w_h_input, input matrix_buffer vector_k_x_input, input tensor_buffer matrix_k_r_input, input matrix_buffer vector_k_xi_input, input tensor_buffer matrix_k_rho_input,
    input matrix_buffer vector_k_h_input, input matrix_buffer vector_v_x_input, input tensor_buffer matrix_v_r_input, input matrix_buffer vector_v_xi_input, input tensor_buffer matrix_v_rho_input, input matrix_buffer vector_v_h_input,
    input matrix_buffer vector_d_x_input, input tensor_buffer matrix_d_r_input, input matrix_buffer vector_d_xi_input, input tensor_buffer matrix_d_rho_input, input matrix_buffer vector_d_h_input, input matrix_buffer vector_u_x_input,
    input tensor_buffer matrix_u_r_input, input matrix_buffer vector_u_xi_input, input tensor_buffer matrix_u_rho_input, input matrix_buffer vector_u_h_input, input matrix_buffer vector_b_x_input, input tensor_buffer matrix_b_r_input,
    input matrix_buffer vector_b_xi_input, input tensor_buffer matrix_b_rho_input, input matrix_buffer vector_b_h_input);
    matrix_buffer  matrix_w_output;
    tensor_buffer  tensor_k_output;
    matrix_buffer  matrix_v_output;
    tensor_buffer  tensor_d_output;
    matrix_buffer  matrix_u_output;
    vector_buffer  vector_b_output;
    trainer_output trainer_fnn_output;

    // TRAINER_STATE

    matrix_w_output                    = function_model_fnn_w_trainer(SIZE_T_IN, SIZE_X_IN, SIZE_L_IN, vector_w_x_input, vector_w_h_input);

    tensor_k_output                    = function_model_fnn_k_trainer(SIZE_T_IN, SIZE_W_IN, SIZE_L_IN, SIZE_R_IN, matrix_k_r_input, vector_k_h_input);

    matrix_u_output                    = function_model_fnn_u_trainer(SIZE_T_IN, SIZE_L_IN, vector_u_h_input);

    tensor_d_output                    = function_model_fnn_d_trainer(SIZE_T_IN, SIZE_L_IN, SIZE_R_IN, SIZE_M_IN, matrix_d_rho_input, vector_d_h_input);

    matrix_v_output                    = function_model_fnn_v_trainer(SIZE_T_IN, SIZE_L_IN, SIZE_S_IN, vector_v_xi_input, vector_v_h_input);

    vector_b_output                    = function_model_fnn_b_trainer(SIZE_T_IN, SIZE_L_IN, vector_b_h_input);

    trainer_fnn_output.matrix_w_output = matrix_w_output;
    trainer_fnn_output.tensor_k_output = tensor_k_output;
    trainer_fnn_output.matrix_v_output = matrix_v_output;
    trainer_fnn_output.tensor_d_output = tensor_d_output;
    trainer_fnn_output.matrix_u_output = matrix_u_output;
    trainer_fnn_output.vector_b_output = vector_b_output;

    return trainer_fnn_output;

  endfunction

endpackage
