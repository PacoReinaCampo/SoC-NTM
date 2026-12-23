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

// Share ann controller declarations across the design units.
package model_ann_controller_verilog_pkg;

  import model_arithmetic_verilog_pkg::DATA_SIZE;
  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  // Compute the model masked multi head attention.
  function automatic matrix_buffer_t function_model_masked_multi_head_attention(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Extent along V for this call.
    input logic [CONTROL_SIZE-1:0] size_h_in,  // Extent along H for this call.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input tensor_buffer_t tensor_q_input,  // Operand Q in tensor storage.
    input tensor_buffer_t tensor_v_input,  // Operand V in tensor storage.
    input matrix_buffer_t matrix_m_input,  // Operand M in matrix storage.
    input matrix_buffer_t matrix_w_oh_input,  // Operand W_OH in matrix storage.
    input matrix_buffer_t matrix_x_input);
    // Local storage for matrix y output.
    matrix_buffer_t matrix_y_output;

    // The VHDL reference leaves this result undefined.

    return matrix_y_output;

  endfunction

  // Compute the model masked scaled dot product attention.
  function automatic matrix_buffer_t function_model_masked_scaled_dot_product_attention(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Extent along V for this call.
    input matrix_buffer_t matrix_k_input,  // Operand K in matrix storage.
    input matrix_buffer_t matrix_q_input,  // Operand Q in matrix storage.
    input matrix_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input matrix_buffer_t matrix_m_input,  // Operand M in matrix storage.
    input matrix_buffer_t matrix_x_input);
    // Working values for matrix k internal.
    matrix_buffer_t matrix_k_int;
    matrix_buffer_t matrix_q_int;
    matrix_buffer_t matrix_v_int;
    matrix_buffer_t matrix_operation_int;
    matrix_buffer_t matrix_dimension_int;
    matrix_buffer_t matrix_u_output;

    matrix_k_int = function_model_keys_vector(size_n_in, size_d_in, size_k_in, matrix_k_input, matrix_x_input);

    matrix_q_int = function_model_keys_vector(size_n_in, size_d_in, size_k_in, matrix_q_input, matrix_x_input);

    matrix_operation_int = function_matrix_transpose(size_n_in, size_n_in, matrix_k_int);

    matrix_operation_int =
      function_matrix_product(size_n_in, size_n_in, size_n_in, size_n_in, matrix_q_int, matrix_operation_int);

    matrix_operation_int =
      function_matrix_float_adder(1'b0, size_n_in, size_n_in, matrix_operation_int, matrix_m_input);

    for (int i = 0; i < size_n_in; i++) begin
      for (int j = 0; j < size_n_in; j++) begin
        matrix_dimension_int[matrix_index(i, j)] = $realtobits($sqrt(real'(size_d_in)));
      end
    end

    matrix_operation_int =
      function_matrix_float_divider(size_n_in, size_n_in, matrix_operation_int, matrix_dimension_int);

    matrix_operation_int = function_matrix_softmax(size_n_in, size_n_in, matrix_operation_int);

    matrix_v_int = function_model_keys_vector(size_n_in, size_d_in, size_k_in, matrix_v_input, matrix_x_input);

    matrix_u_output =
      function_matrix_product(size_n_in, size_n_in, size_n_in, size_n_in, matrix_operation_int, matrix_v_int);

    return matrix_u_output;

  endfunction

  // Compute the model multi head attention.
  function automatic matrix_buffer_t function_model_multi_head_attention(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Extent along V for this call.
    input logic [CONTROL_SIZE-1:0] size_h_in,  // Extent along H for this call.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input tensor_buffer_t tensor_q_input,  // Operand Q in tensor storage.
    input tensor_buffer_t tensor_v_input,  // Operand V in tensor storage.
    input matrix_buffer_t matrix_w_oh_input,  // Operand W_OH in matrix storage.
    input matrix_buffer_t matrix_x_input);
    // Local storage for matrix y output.
    matrix_buffer_t matrix_y_output;

    // The VHDL reference leaves this result undefined.

    return matrix_y_output;

  endfunction

  // Compute the model scaled dot product attention.
  function automatic matrix_buffer_t function_model_scaled_dot_product_attention(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Extent along V for this call.
    input logic [CONTROL_SIZE-1:0] size_h_in,  // Extent along H for this call.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input tensor_buffer_t tensor_q_input,  // Operand Q in tensor storage.
    input tensor_buffer_t tensor_v_input,  // Operand V in tensor storage.
    input matrix_buffer_t matrix_x_input);
    // Local storage for matrix u output.
    matrix_buffer_t matrix_u_output;

    // The VHDL reference leaves this result undefined.

    return matrix_u_output;

  endfunction

  // Compute the model inputs vector.
  function automatic tensor_buffer_t function_model_inputs_vector(

    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Extent along V for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_p_in,  // Extent along P for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input matrix_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input tensor_buffer_t tensor_d_input,  // Operand D in tensor storage.
    input tensor_buffer_t tensor_x_input,  // Operand X in tensor storage.
    input array4_buffer_t array4_r_input,  // Operand R in array4 storage.
    input tensor_buffer_t tensor_xi_input,  // Operand XI in tensor storage.
    input array4_buffer_t array4_rho_input);
    // Working values for matrix x internal.
    matrix_buffer_t matrix_x_int;
    matrix_buffer_t matrix_xi_int;
    tensor_buffer_t tensor_r_int;
    tensor_buffer_t tensor_rho_int;
    tensor_buffer_t tensor_x_output;

    // X(l;n;d) = W(d;x)·x(l;n;x) + K(i;d;k)·r(l;n;i;k) + D(i;d;p)·rho(l;n;i;p) + V(d;s)·xi(l;n;s)

    for (int l = 0; l < size_l_in; l++) begin
      for (int n = 0; n < size_n_in; n++) begin
        for (int x = 0; x < size_x_in; x++) begin
          matrix_x_int[matrix_index(n, x)] = tensor_x_input[tensor_index(l, n, x)];
        end

        for (int i = 0; i < size_r_in; i++) begin
          for (int k = 0; k < size_w_in; k++) begin
            tensor_r_int[tensor_index(n, i, k)] = array4_r_input[array4_index(l, n, i, k)];
          end

          for (int p = 0; p < size_p_in; p++) begin
            tensor_rho_int[tensor_index(n, i, p)] = array4_rho_input[array4_index(l, n, i, p)];
          end
        end

        for (int s = 0; s < size_s_in; s++) begin
          matrix_xi_int[matrix_index(n, s)] = tensor_xi_input[tensor_index(l, n, s)];
        end

        // W(d;x)·x(l;n;x)

        // K(i;d;k)·r(l;n;i;k)
        for (int d = 0; d < size_d_in; d++) begin
          for (int i = 0; i < size_r_in; i++) begin

          end
        end

        // D(i;d;p)·rho(l;n;i;p)

        // V(d;s)·xi(l;n;s)
      end
    end

    return tensor_x_output;

  endfunction

  // Compute the model keys vector.
  function automatic matrix_buffer_t function_model_keys_vector(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input matrix_buffer_t matrix_k_input,  // Operand K in matrix storage.
    input matrix_buffer_t matrix_x_input);
    // Local storage for matrix k output.
    matrix_buffer_t matrix_k_output;

    // K(n;k) = X(n;d)·K(d;k)
    matrix_k_output =
      function_matrix_product(size_n_in, size_d_in, size_d_in, size_k_in, matrix_x_input, matrix_k_input);

    return matrix_k_output;

  endfunction

  // Compute the model queries vector.
  function automatic matrix_buffer_t function_model_queries_vector(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input matrix_buffer_t matrix_x_input,  // Operand X in matrix storage.
    input matrix_buffer_t matrix_q_input);
    // Local storage for matrix q output.
    matrix_buffer_t matrix_q_output;

    // Q(n;k) = X(n;d)·Q(d;k)
    matrix_q_output =
      function_matrix_product(size_n_in, size_d_in, size_d_in, size_k_in, matrix_x_input, matrix_q_input);

    return matrix_q_output;

  endfunction

  // Compute the model values vector.
  function automatic matrix_buffer_t function_model_values_vector(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Extent along V for this call.
    input matrix_buffer_t matrix_x_input,  // Operand X in matrix storage.
    input matrix_buffer_t matrix_v_input);
    // Local storage for matrix v output.
    matrix_buffer_t matrix_v_output;

    // V(n;v) = X(n;d)·V(d;v)
    matrix_v_output =
      function_matrix_product(size_n_in, size_d_in, size_d_in, size_v_in, matrix_x_input, matrix_v_input);

    return matrix_v_output;

  endfunction

  // Compute the model layer norm.
  function automatic matrix_buffer_t function_model_layer_norm(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input matrix_buffer_t matrix_z_input,  // Operand Z in matrix storage.
    input matrix_buffer_t matrix_gamma_input,  // Operand GAMMA in matrix storage.
    input matrix_buffer_t matrix_beta_input);
    // Local storage for matrix n output.
    matrix_buffer_t matrix_n_output;

    // The VHDL reference leaves this result undefined.

    return matrix_n_output;

  endfunction

  // Compute the model positional encoding.
  function automatic tensor_buffer_t function_model_positional_encoding(

    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input tensor_buffer_t tensor_x_input,  // Operand X in tensor storage.
    input tensor_buffer_t tensor_pe_input);
    // Working values for scalar operation one internal.
    real            scalar_operation_one_int;
    real            scalar_operation_two_int;
    real            scalar_operation_three_int;
    tensor_buffer_t tensor_y_output;

    scalar_operation_three_int = real'(size_d_in);

    // Data Outputs
    for (int l = 0; l < size_l_in; l++) begin
      for (int n = 0; n < size_n_in; n++) begin
        for (int d = 0; d < size_d_in; d++) begin
          scalar_operation_one_int = float_to_real(tensor_pe_input[tensor_index(l, n, d)]);
          scalar_operation_two_int = float_to_real(tensor_x_input[tensor_index(l, n, d)]);

          if ((tensor_x_input[tensor_index(l, n, d)] & 1) == 0) begin
            tensor_y_output[tensor_index(l, n, d)] =
              $realtobits($sin(scalar_operation_one_int /
                               10000.0 ** (2.0 * scalar_operation_two_int / scalar_operation_three_int)));
          end else begin
            tensor_y_output[tensor_index(l, n, d)] =
              $realtobits($cos(scalar_operation_one_int /
                               10000.0 ** (2.0 * scalar_operation_two_int / scalar_operation_three_int)));
          end
        end
      end
    end

    return tensor_y_output;

  endfunction

  // Compute the model FNN convolutional controller.
  function automatic vector_buffer_t function_model_fnn_convolutional_controller(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w1_input,  // Operand W1 in matrix storage.
    input vector_buffer_t vector_b1_input,  // Operand B1 in vector storage.
    input matrix_buffer_t matrix_w2_input,  // Operand W2 in matrix storage.
    input vector_buffer_t vector_b2_input,  // Operand B2 in vector storage.
    input vector_buffer_t vector_x_input);
    // Intermediate data for the vector calculation.
    vector_buffer_t vector_operation_int;
    vector_buffer_t vector_y_output;

    // y(n;d) = W2(d;m)*(sigmoid(W1(m;d)*x(n;d) + b1(m))) + b2(d)

    // W1(m;d)*x(n;d)
    vector_operation_int =
      function_matrix_vector_convolution(size_m_in, size_d_in, size_d_in, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, size_m_in, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(size_m_in, vector_operation_int);

    // W2(d;m)*sigmoid(.)
    vector_operation_int =
      function_matrix_vector_convolution(size_d_in, size_m_in, size_m_in, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output = function_vector_float_adder(1'b0, size_d_in, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  // Compute the model FNN standard controller.
  function automatic vector_buffer_t function_model_fnn_standard_controller(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w1_input,  // Operand W1 in matrix storage.
    input vector_buffer_t vector_b1_input,  // Operand B1 in vector storage.
    input matrix_buffer_t matrix_w2_input,  // Operand W2 in matrix storage.
    input vector_buffer_t vector_b2_input,  // Operand B2 in vector storage.
    input vector_buffer_t vector_x_input);
    // Intermediate data for the vector calculation.
    vector_buffer_t vector_operation_int;
    vector_buffer_t vector_y_output;

    // y(n;d) = W2(d;m)·(sigmoid(W1(m;d)·x(n;d) + b1(m))) + b2(d)

    // W1(m;d)·x(n;d)
    vector_operation_int =
      function_matrix_vector_product(size_m_in, size_d_in, size_d_in, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, size_m_in, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(size_m_in, vector_operation_int);

    // W2(d;m)·sigmoid(.)
    vector_operation_int =
      function_matrix_vector_product(size_d_in, size_m_in, size_m_in, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output = function_vector_float_adder(1'b0, size_d_in, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  // Compute the model LSTM convolutional controller.
  function automatic vector_buffer_t function_model_lstm_convolutional_controller(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w1_input,  // Operand W1 in matrix storage.
    input vector_buffer_t vector_b1_input,  // Operand B1 in vector storage.
    input matrix_buffer_t matrix_w2_input,  // Operand W2 in matrix storage.
    input vector_buffer_t vector_b2_input,  // Operand B2 in vector storage.
    input vector_buffer_t vector_x_input);
    // Intermediate data for the vector calculation.
    vector_buffer_t vector_operation_int;
    vector_buffer_t vector_y_output;

    // y(n;d) = W2(d;m)*(sigmoid(W1(m;d)*x(n;d) + b1(m))) + b2(d)

    // W1(m;d)*x(n;d)
    vector_operation_int =
      function_matrix_vector_convolution(size_m_in, size_d_in, size_d_in, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, size_m_in, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(size_m_in, vector_operation_int);

    // W2(d;m)*sigmoid(.)
    vector_operation_int =
      function_matrix_vector_convolution(size_d_in, size_m_in, size_m_in, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output = function_vector_float_adder(1'b0, size_d_in, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  // Compute the model LSTM standard controller.
  function automatic vector_buffer_t function_model_lstm_standard_controller(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w1_input,  // Operand W1 in matrix storage.
    input vector_buffer_t vector_b1_input,  // Operand B1 in vector storage.
    input matrix_buffer_t matrix_w2_input,  // Operand W2 in matrix storage.
    input vector_buffer_t vector_b2_input,  // Operand B2 in vector storage.
    input vector_buffer_t vector_x_input);
    // Intermediate data for the vector calculation.
    vector_buffer_t vector_operation_int;
    vector_buffer_t vector_y_output;

    // y(n;d) = W2(d;m)·(sigmoid(W1(m;d)·x(n;d) + b1(m))) + b2(d)

    // W1(m;d)·x(n;d)
    vector_operation_int =
      function_matrix_vector_product(size_m_in, size_d_in, size_d_in, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, size_m_in, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(size_m_in, vector_operation_int);

    // W2(d;m)·sigmoid(.)
    vector_operation_int =
      function_matrix_vector_product(size_d_in, size_m_in, size_m_in, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output = function_vector_float_adder(1'b0, size_d_in, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  // Compute the model decoder.
  function automatic tensor_buffer_t function_model_decoder(

    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Extent along V for this call.
    input logic [CONTROL_SIZE-1:0] size_h_in,  // Extent along H for this call.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input tensor_buffer_t tensor_q_input,  // Operand Q in tensor storage.
    input tensor_buffer_t tensor_v_input,  // Operand V in tensor storage.
    input matrix_buffer_t matrix_w_oh_input,  // Operand W_OH in matrix storage.
    input matrix_buffer_t matrix_w1_input,  // Operand W1 in matrix storage.
    input vector_buffer_t vector_b1_input,  // Operand B1 in vector storage.
    input matrix_buffer_t matrix_w2_input,  // Operand W2 in matrix storage.
    input vector_buffer_t vector_b2_input,  // Operand B2 in vector storage.
    input tensor_buffer_t tensor_x_input,  // Operand X in tensor storage.
    input tensor_buffer_t tensor_z_input);
    // Working values for matrix gamma input.
    matrix_buffer_t matrix_gamma_input;
    matrix_buffer_t matrix_beta_input;
    matrix_buffer_t matrix_m_input;
    vector_buffer_t vector_x_int;
    vector_buffer_t vector_y_int;
    matrix_buffer_t matrix_x_int;
    matrix_buffer_t matrix_y_int;
    matrix_buffer_t matrix_z_int;
    tensor_buffer_t tensor_z_output;

    for (int l = 0; l < size_l_in; l++) begin
      for (int n = 0; n < size_n_in; n++) begin
        for (int d = 0; d < size_d_in; d++) begin
          matrix_x_int[matrix_index(n, d)] = tensor_x_input[tensor_index(l, n, d)];
        end
      end

      matrix_y_int = function_model_masked_multi_head_attention(
        size_n_in,
        size_d_in,
        size_k_in,
        size_v_in,
        size_h_in,
        tensor_k_input,
        tensor_q_input,
        tensor_v_input,
        matrix_m_input,
        matrix_w_oh_input,
        matrix_x_int
      );

      matrix_z_int = function_matrix_float_adder(1'b0, size_n_in, size_d_in, matrix_x_int, matrix_y_int);

      matrix_x_int =
        function_model_layer_norm(size_n_in, size_d_in, matrix_z_int, matrix_gamma_input, matrix_beta_input);

      for (int n = 0; n < size_n_in; n++) begin
        for (int d = 0; d < size_d_in; d++) begin
          matrix_z_int[matrix_index(n, d)] = tensor_z_input[tensor_index(l, n, d)];
        end
      end

      matrix_y_int = function_model_multi_head_attention(
        size_n_in,
        size_d_in,
        size_k_in,
        size_v_in,
        size_h_in,
        tensor_k_input,
        tensor_q_input,
        tensor_v_input,
        matrix_w_oh_input,
        matrix_x_int
      );

      matrix_z_int = function_matrix_float_adder(1'b0, size_n_in, size_d_in, matrix_x_int, matrix_y_int);

      matrix_x_int =
        function_model_layer_norm(size_n_in, size_d_in, matrix_z_int, matrix_gamma_input, matrix_beta_input);

      vector_y_int = function_model_fnn_standard_controller(
        size_n_in,
        size_d_in,
        size_m_in,
        matrix_w1_input,
        vector_b1_input,
        matrix_w2_input,
        vector_b2_input,
        vector_x_int
      );

      matrix_z_int = function_matrix_float_adder(1'b0, size_n_in, size_d_in, matrix_x_int, matrix_y_int);

      matrix_x_int =
        function_model_layer_norm(size_n_in, size_d_in, matrix_z_int, matrix_gamma_input, matrix_beta_input);
    end

    return tensor_z_output;

  endfunction

  // Compute the model encoder.
  function automatic tensor_buffer_t function_model_encoder(

    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Extent along V for this call.
    input logic [CONTROL_SIZE-1:0] size_h_in,  // Extent along H for this call.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input tensor_buffer_t tensor_q_input,  // Operand Q in tensor storage.
    input tensor_buffer_t tensor_v_input,  // Operand V in tensor storage.
    input matrix_buffer_t matrix_w_oh_input,  // Operand W_OH in matrix storage.
    input matrix_buffer_t matrix_w1_input,  // Operand W1 in matrix storage.
    input vector_buffer_t vector_b1_input,  // Operand B1 in vector storage.
    input matrix_buffer_t matrix_w2_input,  // Operand W2 in matrix storage.
    input vector_buffer_t vector_b2_input,  // Operand B2 in vector storage.
    input tensor_buffer_t tensor_x_input);
    // Working values for matrix gamma input.
    matrix_buffer_t matrix_gamma_input;
    matrix_buffer_t matrix_beta_input;
    vector_buffer_t vector_x_int;
    vector_buffer_t vector_y_int;
    matrix_buffer_t matrix_x_int;
    matrix_buffer_t matrix_y_int;
    matrix_buffer_t matrix_z_int;
    tensor_buffer_t tensor_z_output;

    for (int l = 0; l < size_l_in; l++) begin
      for (int n = 0; n < size_n_in; n++) begin
        for (int d = 0; d < size_d_in; d++) begin
          matrix_z_int[matrix_index(n, d)] = tensor_x_input[tensor_index(l, n, d)];
        end
      end

      matrix_y_int = function_model_multi_head_attention(
        size_n_in,
        size_d_in,
        size_k_in,
        size_v_in,
        size_h_in,
        tensor_k_input,
        tensor_q_input,
        tensor_v_input,
        matrix_w_oh_input,
        matrix_x_int
      );

      matrix_z_int = function_matrix_float_adder(1'b0, size_n_in, size_d_in, matrix_x_int, matrix_y_int);

      matrix_x_int =
        function_model_layer_norm(size_n_in, size_d_in, matrix_z_int, matrix_gamma_input, matrix_beta_input);

      vector_y_int = function_model_fnn_standard_controller(
        size_n_in,
        size_d_in,
        size_m_in,
        matrix_w1_input,
        vector_b1_input,
        matrix_w2_input,
        vector_b2_input,
        vector_x_int
      );

      matrix_z_int = function_matrix_float_adder(1'b0, size_n_in, size_d_in, matrix_x_int, matrix_y_int);

      matrix_x_int =
        function_model_layer_norm(size_n_in, size_d_in, matrix_z_int, matrix_gamma_input, matrix_beta_input);
    end

    return tensor_z_output;

  endfunction

  // Compute the model controller.
  function automatic tensor_buffer_t function_model_controller(

    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Extent along D for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Extent along V for this call.
    input logic [CONTROL_SIZE-1:0] size_h_in,  // Extent along H for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_p_in,  // Extent along P for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input tensor_buffer_t tensor_q_input,  // Operand Q in tensor storage.
    input tensor_buffer_t tensor_v_input,  // Operand V in tensor storage.
    input matrix_buffer_t matrix_w_oh_input,  // Operand W_OH in matrix storage.
    input matrix_buffer_t matrix_w1_input,  // Operand W1 in matrix storage.
    input vector_buffer_t vector_b1_input,  // Operand B1 in vector storage.
    input matrix_buffer_t matrix_w2_input,  // Operand W2 in matrix storage.
    input vector_buffer_t vector_b2_input,  // Operand B2 in vector storage.
    input matrix_buffer_t matrix_w_i_input,  // Operand W_I in matrix storage.
    input tensor_buffer_t tensor_k_i_input,  // Operand K_I in tensor storage.
    input matrix_buffer_t matrix_v_i_input,  // Operand V_I in matrix storage.
    input tensor_buffer_t tensor_d_i_input,  // Operand D_I in tensor storage.
    input tensor_buffer_t tensor_x_i_input,  // Operand X_I in tensor storage.
    input array4_buffer_t array4_r_i_input,  // Operand R_I in array4 storage.
    input tensor_buffer_t tensor_xi_i_input,  // Operand XI_I in tensor storage.
    input array4_buffer_t array4_rho_i_input,  // Operand RHO_I in array4 storage.
    input matrix_buffer_t matrix_w_o_input,  // Operand W_O in matrix storage.
    input tensor_buffer_t tensor_k_o_input,  // Operand K_O in tensor storage.
    input matrix_buffer_t matrix_v_o_input,  // Operand V_O in matrix storage.
    input tensor_buffer_t tensor_d_o_input,  // Operand D_O in tensor storage.
    input tensor_buffer_t tensor_x_o_input,  // Operand X_O in tensor storage.
    input array4_buffer_t array4_r_o_input,  // Operand R_O in array4 storage.
    input tensor_buffer_t tensor_xi_o_input,  // Operand XI_O in tensor storage.
    input array4_buffer_t array4_rho_o_input,  // Operand RHO_O in array4 storage.
    input tensor_buffer_t tensor_pe_input);
    // Buffer the tensor X input for the current operation.
    tensor_buffer_t tensor_x_in_int;
    tensor_buffer_t tensor_x_out_int;
    tensor_buffer_t tensor_x_int;
    tensor_buffer_t tensor_y_int;
    tensor_buffer_t tensor_z_int;
    tensor_buffer_t tensor_z_output;

    // Input Embedding
    tensor_x_in_int = function_model_inputs_vector(
      size_l_in,
      size_n_in,
      size_d_in,
      size_k_in,
      size_v_in,
      size_x_in,
      size_w_in,
      size_r_in,
      size_p_in,
      size_s_in,
      matrix_w_i_input,
      tensor_k_i_input,
      matrix_v_i_input,
      tensor_d_i_input,
      tensor_x_i_input,
      array4_r_i_input,
      tensor_xi_i_input,
      array4_rho_i_input
    );

    tensor_x_in_int =
      function_model_positional_encoding(size_l_in, size_n_in, size_d_in, tensor_x_in_int, tensor_pe_input);

    tensor_x_in_int = function_tensor_float_adder(1'b0, size_l_in, size_n_in, size_d_in, tensor_x_in_int, tensor_y_int);

    // Output Embedding
    tensor_x_out_int = function_model_inputs_vector(
      size_l_in,
      size_n_in,
      size_d_in,
      size_k_in,
      size_v_in,
      size_x_in,
      size_w_in,
      size_r_in,
      size_p_in,
      size_s_in,
      matrix_w_o_input,
      tensor_k_o_input,
      matrix_v_o_input,
      tensor_d_o_input,
      tensor_x_o_input,
      array4_r_o_input,
      tensor_xi_o_input,
      array4_rho_o_input
    );

    tensor_x_out_int =
      function_model_positional_encoding(size_l_in, size_n_in, size_d_in, tensor_x_out_int, tensor_pe_input);

    tensor_x_out_int =
      function_tensor_float_adder(1'b0, size_l_in, size_n_in, size_d_in, tensor_x_out_int, tensor_y_int);

    // Encoder
    tensor_z_output = function_model_encoder(
      size_l_in,
      size_n_in,
      size_d_in,
      size_m_in,
      size_k_in,
      size_v_in,
      size_h_in,
      tensor_k_input,
      tensor_q_input,
      tensor_v_input,
      matrix_w_oh_input,
      matrix_w1_input,
      vector_b1_input,
      matrix_w2_input,
      vector_b2_input,
      tensor_x_int
    );

    // Decoder
    tensor_z_output = function_model_decoder(
      size_l_in,
      size_n_in,
      size_d_in,
      size_m_in,
      size_k_in,
      size_v_in,
      size_h_in,
      tensor_k_input,
      tensor_q_input,
      tensor_v_input,
      matrix_w_oh_input,
      matrix_w1_input,
      vector_b1_input,
      matrix_w2_input,
      vector_b2_input,
      tensor_x_out_int,
      tensor_z_int
    );

    return tensor_z_output;

  endfunction

endpackage
