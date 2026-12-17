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

package model_ann_controller_verilog_pkg;

  import model_arithmetic_verilog_pkg::DATA_SIZE;
  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  function automatic matrix_buffer function_model_masked_multi_head_attention(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN,
                                                                              input logic [CONTROL_SIZE-1:0] SIZE_H_IN, input tensor_buffer tensor_k_input, input tensor_buffer tensor_q_input, input tensor_buffer tensor_v_input,
                                                                              input matrix_buffer matrix_m_input, input matrix_buffer matrix_w_oh_input, input matrix_buffer matrix_x_input);
    matrix_buffer matrix_y_output;

    // The VHDL reference leaves this result undefined.

    return matrix_y_output;

  endfunction

  function automatic matrix_buffer function_model_masked_scaled_dot_product_attention(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN,
                                                                                      input matrix_buffer matrix_k_input, input matrix_buffer matrix_q_input, input matrix_buffer matrix_v_input, input matrix_buffer matrix_m_input,
                                                                                      input matrix_buffer matrix_x_input);
    matrix_buffer matrix_k_int;
    matrix_buffer matrix_q_int;
    matrix_buffer matrix_v_int;
    matrix_buffer matrix_operation_int;
    matrix_buffer matrix_dimension_int;
    matrix_buffer matrix_u_output;

    matrix_k_int         = function_model_keys_vector(SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, matrix_k_input, matrix_x_input);

    matrix_q_int         = function_model_keys_vector(SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, matrix_q_input, matrix_x_input);

    matrix_operation_int = function_matrix_transpose(SIZE_N_IN, SIZE_N_IN, matrix_k_int);

    matrix_operation_int = function_matrix_product(SIZE_N_IN, SIZE_N_IN, SIZE_N_IN, SIZE_N_IN, matrix_q_int, matrix_operation_int);

    matrix_operation_int = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_N_IN, matrix_operation_int, matrix_m_input);

    for (int i = 0; i < SIZE_N_IN; i++) begin
      for (int j = 0; j < SIZE_N_IN; j++) begin
        matrix_dimension_int[matrix_index(i, j)] = $realtobits($sqrt(real'(SIZE_D_IN)));
      end
    end

    matrix_operation_int = function_matrix_float_divider(SIZE_N_IN, SIZE_N_IN, matrix_operation_int, matrix_dimension_int);

    matrix_operation_int = function_matrix_softmax(SIZE_N_IN, SIZE_N_IN, matrix_operation_int);

    matrix_v_int         = function_model_keys_vector(SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, matrix_v_input, matrix_x_input);

    matrix_u_output      = function_matrix_product(SIZE_N_IN, SIZE_N_IN, SIZE_N_IN, SIZE_N_IN, matrix_operation_int, matrix_v_int);

    return matrix_u_output;

  endfunction

  function automatic matrix_buffer function_model_multi_head_attention(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN,
                                                                       input logic [CONTROL_SIZE-1:0] SIZE_H_IN, input tensor_buffer tensor_k_input, input tensor_buffer tensor_q_input, input tensor_buffer tensor_v_input,
                                                                       input matrix_buffer matrix_w_oh_input, input matrix_buffer matrix_x_input);
    matrix_buffer matrix_y_output;

    // The VHDL reference leaves this result undefined.

    return matrix_y_output;

  endfunction

  function automatic matrix_buffer function_model_scaled_dot_product_attention(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN,
                                                                               input logic [CONTROL_SIZE-1:0] SIZE_H_IN, input tensor_buffer tensor_k_input, input tensor_buffer tensor_q_input, input tensor_buffer tensor_v_input,
                                                                               input matrix_buffer matrix_x_input);
    matrix_buffer matrix_u_output;

    // The VHDL reference leaves this result undefined.

    return matrix_u_output;

  endfunction

  function automatic tensor_buffer function_model_inputs_vector(input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN,
                                                                input logic [CONTROL_SIZE-1:0] SIZE_V_IN, input logic [CONTROL_SIZE-1:0] SIZE_X_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input logic [CONTROL_SIZE-1:0] SIZE_R_IN,
                                                                input logic [CONTROL_SIZE-1:0] SIZE_P_IN, input logic [CONTROL_SIZE-1:0] SIZE_S_IN, input matrix_buffer matrix_w_input, input tensor_buffer tensor_k_input, input matrix_buffer matrix_v_input,
                                                                input tensor_buffer tensor_d_input, input tensor_buffer tensor_x_input, input array4_buffer array4_r_input, input tensor_buffer tensor_xi_input, input array4_buffer array4_rho_input);
    matrix_buffer matrix_x_int;
    matrix_buffer matrix_xi_int;
    tensor_buffer tensor_r_int;
    tensor_buffer tensor_rho_int;
    tensor_buffer tensor_x_output;

    // X(l;n;d) = W(d;x)·x(l;n;x) + K(i;d;k)·r(l;n;i;k) + D(i;d;p)·rho(l;n;i;p) + V(d;s)·xi(l;n;s)

    for (int l = 0; l < SIZE_L_IN; l++) begin
      for (int n = 0; n < SIZE_N_IN; n++) begin
        for (int x = 0; x < SIZE_X_IN; x++) begin
          matrix_x_int[matrix_index(n, x)] = tensor_x_input[tensor_index(l, n, x)];
        end

        for (int i = 0; i < SIZE_R_IN; i++) begin
          for (int k = 0; k < SIZE_W_IN; k++) begin
            tensor_r_int[tensor_index(n, i, k)] = array4_r_input[array4_index(l, n, i, k)];
          end

          for (int p = 0; p < SIZE_P_IN; p++) begin
            tensor_rho_int[tensor_index(n, i, p)] = array4_rho_input[array4_index(l, n, i, p)];
          end
        end

        for (int s = 0; s < SIZE_S_IN; s++) begin
          matrix_xi_int[matrix_index(n, s)] = tensor_xi_input[tensor_index(l, n, s)];
        end

        // W(d;x)·x(l;n;x)

        // K(i;d;k)·r(l;n;i;k)
        for (int d = 0; d < SIZE_D_IN; d++) begin
          for (int i = 0; i < SIZE_R_IN; i++) begin

          end
        end

        // D(i;d;p)·rho(l;n;i;p)

        // V(d;s)·xi(l;n;s)
      end
    end

    return tensor_x_output;

  endfunction

  function automatic matrix_buffer function_model_keys_vector(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input matrix_buffer matrix_k_input,
                                                              input matrix_buffer matrix_x_input);
    matrix_buffer matrix_k_output;

    // K(n;k) = X(n;d)·K(d;k)
    matrix_k_output = function_matrix_product(SIZE_N_IN, SIZE_D_IN, SIZE_D_IN, SIZE_K_IN, matrix_x_input, matrix_k_input);

    return matrix_k_output;

  endfunction

  function automatic matrix_buffer function_model_queries_vector(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input matrix_buffer matrix_x_input,
                                                                 input matrix_buffer matrix_q_input);
    matrix_buffer matrix_q_output;

    // Q(n;k) = X(n;d)·Q(d;k)
    matrix_q_output = function_matrix_product(SIZE_N_IN, SIZE_D_IN, SIZE_D_IN, SIZE_K_IN, matrix_x_input, matrix_q_input);

    return matrix_q_output;

  endfunction

  function automatic matrix_buffer function_model_values_vector(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN, input matrix_buffer matrix_x_input,
                                                                input matrix_buffer matrix_v_input);
    matrix_buffer matrix_v_output;

    // V(n;v) = X(n;d)·V(d;v)
    matrix_v_output = function_matrix_product(SIZE_N_IN, SIZE_D_IN, SIZE_D_IN, SIZE_V_IN, matrix_x_input, matrix_v_input);

    return matrix_v_output;

  endfunction

  function automatic matrix_buffer function_model_layer_norm(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input matrix_buffer matrix_z_input, input matrix_buffer matrix_gamma_input,
                                                             input matrix_buffer matrix_beta_input);
    matrix_buffer matrix_n_output;

    // The VHDL reference leaves this result undefined.

    return matrix_n_output;

  endfunction

  function automatic tensor_buffer function_model_positional_encoding(input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input tensor_buffer tensor_x_input,
                                                                      input tensor_buffer tensor_pe_input);
    real          scalar_operation_one_int;
    real          scalar_operation_two_int;
    real          scalar_operation_three_int;
    tensor_buffer tensor_y_output;

    scalar_operation_three_int = real'(SIZE_D_IN);

    // Data Outputs
    for (int l = 0; l < SIZE_L_IN; l++) begin
      for (int n = 0; n < SIZE_N_IN; n++) begin
        for (int d = 0; d < SIZE_D_IN; d++) begin
          scalar_operation_one_int = float_to_real(tensor_pe_input[tensor_index(l, n, d)]);
          scalar_operation_two_int = float_to_real(tensor_x_input[tensor_index(l, n, d)]);

          if ((tensor_x_input[tensor_index(l, n, d)] & 1) == 0) begin
            tensor_y_output[tensor_index(l, n, d)] = $realtobits($sin(scalar_operation_one_int / 10000.0 ** (2.0 * scalar_operation_two_int / scalar_operation_three_int)));
          end else begin
            tensor_y_output[tensor_index(l, n, d)] = $realtobits($cos(scalar_operation_one_int / 10000.0 ** (2.0 * scalar_operation_two_int / scalar_operation_three_int)));
          end
        end
      end
    end

    return tensor_y_output;

  endfunction

  function automatic vector_buffer function_model_fnn_convolutional_controller(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN, input matrix_buffer matrix_w1_input,
                                                                               input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input, input vector_buffer vector_b2_input, input vector_buffer vector_x_input);
    vector_buffer vector_operation_int;
    vector_buffer vector_y_output;

    // y(n;d) = W2(d;m)*(sigmoid(W1(m;d)*x(n;d) + b1(m))) + b2(d)

    // W1(m;d)*x(n;d)
    vector_operation_int = function_matrix_vector_convolution(SIZE_M_IN, SIZE_D_IN, SIZE_D_IN, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, SIZE_M_IN, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(SIZE_M_IN, vector_operation_int);

    // W2(d;m)*sigmoid(.)
    vector_operation_int = function_matrix_vector_convolution(SIZE_D_IN, SIZE_M_IN, SIZE_M_IN, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output      = function_vector_float_adder(1'b0, SIZE_D_IN, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  function automatic vector_buffer function_model_fnn_standard_controller(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN, input matrix_buffer matrix_w1_input,
                                                                          input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input, input vector_buffer vector_b2_input, input vector_buffer vector_x_input);
    vector_buffer vector_operation_int;
    vector_buffer vector_y_output;

    // y(n;d) = W2(d;m)·(sigmoid(W1(m;d)·x(n;d) + b1(m))) + b2(d)

    // W1(m;d)·x(n;d)
    vector_operation_int = function_matrix_vector_product(SIZE_M_IN, SIZE_D_IN, SIZE_D_IN, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, SIZE_M_IN, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(SIZE_M_IN, vector_operation_int);

    // W2(d;m)·sigmoid(.)
    vector_operation_int = function_matrix_vector_product(SIZE_D_IN, SIZE_M_IN, SIZE_M_IN, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output      = function_vector_float_adder(1'b0, SIZE_D_IN, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  function automatic vector_buffer function_model_lstm_convolutional_controller(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN, input matrix_buffer matrix_w1_input,
                                                                                input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input, input vector_buffer vector_b2_input, input vector_buffer vector_x_input);
    vector_buffer vector_operation_int;
    vector_buffer vector_y_output;

    // y(n;d) = W2(d;m)*(sigmoid(W1(m;d)*x(n;d) + b1(m))) + b2(d)

    // W1(m;d)*x(n;d)
    vector_operation_int = function_matrix_vector_convolution(SIZE_M_IN, SIZE_D_IN, SIZE_D_IN, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, SIZE_M_IN, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(SIZE_M_IN, vector_operation_int);

    // W2(d;m)*sigmoid(.)
    vector_operation_int = function_matrix_vector_convolution(SIZE_D_IN, SIZE_M_IN, SIZE_M_IN, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output      = function_vector_float_adder(1'b0, SIZE_D_IN, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  function automatic vector_buffer function_model_lstm_standard_controller(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN, input matrix_buffer matrix_w1_input,
                                                                           input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input, input vector_buffer vector_b2_input, input vector_buffer vector_x_input);
    vector_buffer vector_operation_int;
    vector_buffer vector_y_output;

    // y(n;d) = W2(d;m)·(sigmoid(W1(m;d)·x(n;d) + b1(m))) + b2(d)

    // W1(m;d)·x(n;d)
    vector_operation_int = function_matrix_vector_product(SIZE_M_IN, SIZE_D_IN, SIZE_D_IN, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, SIZE_M_IN, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(SIZE_M_IN, vector_operation_int);

    // W2(d;m)·sigmoid(.)
    vector_operation_int = function_matrix_vector_product(SIZE_D_IN, SIZE_M_IN, SIZE_M_IN, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output      = function_vector_float_adder(1'b0, SIZE_D_IN, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  function automatic tensor_buffer function_model_decoder(input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN,
                                                          input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN, input logic [CONTROL_SIZE-1:0] SIZE_H_IN, input tensor_buffer tensor_k_input, input tensor_buffer tensor_q_input,
                                                          input tensor_buffer tensor_v_input, input matrix_buffer matrix_w_oh_input, input matrix_buffer matrix_w1_input, input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input,
                                                          input vector_buffer vector_b2_input, input tensor_buffer tensor_x_input, input tensor_buffer tensor_z_input);
    matrix_buffer matrix_gamma_input;
    matrix_buffer matrix_beta_input;
    matrix_buffer matrix_m_input;
    vector_buffer vector_x_int;
    vector_buffer vector_y_int;
    matrix_buffer matrix_x_int;
    matrix_buffer matrix_y_int;
    matrix_buffer matrix_z_int;
    tensor_buffer tensor_z_output;

    for (int l = 0; l < SIZE_L_IN; l++) begin
      for (int n = 0; n < SIZE_N_IN; n++) begin
        for (int d = 0; d < SIZE_D_IN; d++) begin
          matrix_x_int[matrix_index(n, d)] = tensor_x_input[tensor_index(l, n, d)];
        end
      end

      matrix_y_int = function_model_masked_multi_head_attention(SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, SIZE_V_IN, SIZE_H_IN, tensor_k_input, tensor_q_input, tensor_v_input, matrix_m_input, matrix_w_oh_input, matrix_x_int);

      matrix_z_int = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_D_IN, matrix_x_int, matrix_y_int);

      matrix_x_int = function_model_layer_norm(SIZE_N_IN, SIZE_D_IN, matrix_z_int, matrix_gamma_input, matrix_beta_input);

      for (int n = 0; n < SIZE_N_IN; n++) begin
        for (int d = 0; d < SIZE_D_IN; d++) begin
          matrix_z_int[matrix_index(n, d)] = tensor_z_input[tensor_index(l, n, d)];
        end
      end

      matrix_y_int = function_model_multi_head_attention(SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, SIZE_V_IN, SIZE_H_IN, tensor_k_input, tensor_q_input, tensor_v_input, matrix_w_oh_input, matrix_x_int);

      matrix_z_int = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_D_IN, matrix_x_int, matrix_y_int);

      matrix_x_int = function_model_layer_norm(SIZE_N_IN, SIZE_D_IN, matrix_z_int, matrix_gamma_input, matrix_beta_input);

      vector_y_int = function_model_fnn_standard_controller(SIZE_N_IN, SIZE_D_IN, SIZE_M_IN, matrix_w1_input, vector_b1_input, matrix_w2_input, vector_b2_input, vector_x_int);

      matrix_z_int = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_D_IN, matrix_x_int, matrix_y_int);

      matrix_x_int = function_model_layer_norm(SIZE_N_IN, SIZE_D_IN, matrix_z_int, matrix_gamma_input, matrix_beta_input);
    end

    return tensor_z_output;

  endfunction

  function automatic tensor_buffer function_model_encoder(input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN,
                                                          input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN, input logic [CONTROL_SIZE-1:0] SIZE_H_IN, input tensor_buffer tensor_k_input, input tensor_buffer tensor_q_input,
                                                          input tensor_buffer tensor_v_input, input matrix_buffer matrix_w_oh_input, input matrix_buffer matrix_w1_input, input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input,
                                                          input vector_buffer vector_b2_input, input tensor_buffer tensor_x_input);
    matrix_buffer matrix_gamma_input;
    matrix_buffer matrix_beta_input;
    vector_buffer vector_x_int;
    vector_buffer vector_y_int;
    matrix_buffer matrix_x_int;
    matrix_buffer matrix_y_int;
    matrix_buffer matrix_z_int;
    tensor_buffer tensor_z_output;

    for (int l = 0; l < SIZE_L_IN; l++) begin
      for (int n = 0; n < SIZE_N_IN; n++) begin
        for (int d = 0; d < SIZE_D_IN; d++) begin
          matrix_z_int[matrix_index(n, d)] = tensor_x_input[tensor_index(l, n, d)];
        end
      end

      matrix_y_int = function_model_multi_head_attention(SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, SIZE_V_IN, SIZE_H_IN, tensor_k_input, tensor_q_input, tensor_v_input, matrix_w_oh_input, matrix_x_int);

      matrix_z_int = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_D_IN, matrix_x_int, matrix_y_int);

      matrix_x_int = function_model_layer_norm(SIZE_N_IN, SIZE_D_IN, matrix_z_int, matrix_gamma_input, matrix_beta_input);

      vector_y_int = function_model_fnn_standard_controller(SIZE_N_IN, SIZE_D_IN, SIZE_M_IN, matrix_w1_input, vector_b1_input, matrix_w2_input, vector_b2_input, vector_x_int);

      matrix_z_int = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_D_IN, matrix_x_int, matrix_y_int);

      matrix_x_int = function_model_layer_norm(SIZE_N_IN, SIZE_D_IN, matrix_z_int, matrix_gamma_input, matrix_beta_input);
    end

    return tensor_z_output;

  endfunction

  function automatic tensor_buffer function_model_controller(input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN,
                                                             input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN, input logic [CONTROL_SIZE-1:0] SIZE_H_IN, input logic [CONTROL_SIZE-1:0] SIZE_X_IN,
                                                             input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input logic [CONTROL_SIZE-1:0] SIZE_P_IN, input logic [CONTROL_SIZE-1:0] SIZE_S_IN,
                                                             input tensor_buffer tensor_k_input, input tensor_buffer tensor_q_input, input tensor_buffer tensor_v_input, input matrix_buffer matrix_w_oh_input, input matrix_buffer matrix_w1_input,
                                                             input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input, input vector_buffer vector_b2_input, input matrix_buffer matrix_w_i_input, input tensor_buffer tensor_k_i_input,
                                                             input matrix_buffer matrix_v_i_input, input tensor_buffer tensor_d_i_input, input tensor_buffer tensor_x_i_input, input array4_buffer array4_r_i_input, input tensor_buffer tensor_xi_i_input,
                                                             input array4_buffer array4_rho_i_input, input matrix_buffer matrix_w_o_input, input tensor_buffer tensor_k_o_input, input matrix_buffer matrix_v_o_input, input tensor_buffer tensor_d_o_input,
                                                             input tensor_buffer tensor_x_o_input, input array4_buffer array4_r_o_input, input tensor_buffer tensor_xi_o_input, input array4_buffer array4_rho_o_input, input tensor_buffer tensor_pe_input);
    tensor_buffer tensor_x_in_int;
    tensor_buffer tensor_x_out_int;
    tensor_buffer tensor_x_int;
    tensor_buffer tensor_y_int;
    tensor_buffer tensor_z_int;
    tensor_buffer tensor_z_output;

    // Input Embedding
    tensor_x_in_int = function_model_inputs_vector(
      SIZE_L_IN,
      SIZE_N_IN,
      SIZE_D_IN,
      SIZE_K_IN,
      SIZE_V_IN,
      SIZE_X_IN,
      SIZE_W_IN,
      SIZE_R_IN,
      SIZE_P_IN,
      SIZE_S_IN,
      matrix_w_i_input,
      tensor_k_i_input,
      matrix_v_i_input,
      tensor_d_i_input,
      tensor_x_i_input,
      array4_r_i_input,
      tensor_xi_i_input,
      array4_rho_i_input
    );

    tensor_x_in_int = function_model_positional_encoding(SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, tensor_x_in_int, tensor_pe_input);

    tensor_x_in_int = function_tensor_float_adder(1'b0, SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, tensor_x_in_int, tensor_y_int);

    // Output Embedding
    tensor_x_out_int = function_model_inputs_vector(
      SIZE_L_IN,
      SIZE_N_IN,
      SIZE_D_IN,
      SIZE_K_IN,
      SIZE_V_IN,
      SIZE_X_IN,
      SIZE_W_IN,
      SIZE_R_IN,
      SIZE_P_IN,
      SIZE_S_IN,
      matrix_w_o_input,
      tensor_k_o_input,
      matrix_v_o_input,
      tensor_d_o_input,
      tensor_x_o_input,
      array4_r_o_input,
      tensor_xi_o_input,
      array4_rho_o_input
    );

    tensor_x_out_int = function_model_positional_encoding(SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, tensor_x_out_int, tensor_pe_input);

    tensor_x_out_int = function_tensor_float_adder(1'b0, SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, tensor_x_out_int, tensor_y_int);

    // Encoder
    tensor_z_output =
      function_model_encoder(SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, SIZE_M_IN, SIZE_K_IN, SIZE_V_IN, SIZE_H_IN, tensor_k_input, tensor_q_input, tensor_v_input, matrix_w_oh_input, matrix_w1_input, vector_b1_input, matrix_w2_input, vector_b2_input, tensor_x_int);

    // Decoder
    tensor_z_output = function_model_decoder(SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, SIZE_M_IN, SIZE_K_IN, SIZE_V_IN, SIZE_H_IN, tensor_k_input, tensor_q_input, tensor_v_input, matrix_w_oh_input, matrix_w1_input, vector_b1_input, matrix_w2_input, vector_b2_input,
                                             tensor_x_out_int, tensor_z_int);

    return tensor_z_output;

  endfunction

endpackage
