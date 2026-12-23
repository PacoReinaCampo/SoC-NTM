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

// Share ntm core declarations across the design units.
package model_ntm_core_verilog_pkg;

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_fnn_controller_verilog_pkg::*;

  // Only the interface axes exceed the base buffer capacity.
  localparam MAX_S = 2 * CONTROL_SIZE;
  localparam MAX_M = 2 * CONTROL_SIZE + 3;
  // Data representation for NTM v buffer.
  typedef logic [CONTROL_SIZE*MAX_S-1:0][DATA_SIZE-1:0] ntm_v_buffer_t;
  // Data representation for NTM d buffer.
  typedef logic [CONTROL_SIZE*CONTROL_SIZE*MAX_M-1:0][DATA_SIZE-1:0] ntm_d_buffer_t;

  function automatic int ntm_v_index(input int l,  // Index along the L dimension.
                                     input int s);
    return l * MAX_S + s;
  endfunction

  function automatic int ntm_d_index(input int i,  // Index along the I dimension.
                                     input int l,  // Index along the L dimension.
                                     input int m);
    return (i * CONTROL_SIZE + l) * MAX_M + m;
  endfunction

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  // Compute the model reading.
  function automatic matrix_buffer_t function_model_reading(

    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input matrix_buffer_t matrix_m_input);
    // Local storage for matrix r output.
    matrix_buffer_t matrix_r_output;

    // Reduce over memory slots j for each head i and word component k.
    matrix_r_output = '0;
    for (int i = 0; i < size_r_in; i++) begin
      for (int k = 0; k < size_w_in; k++) begin
        for (int j = 0; j < size_n_in; j++) begin
          matrix_r_output[matrix_index(
            i, k
          )] = function_scalar_float_adder(
            1'b0,
            matrix_r_output[matrix_index(
              i, k
            )],
            // Form the product term in floating-point arithmetic.
            function_scalar_float_multiplier(
              matrix_w_input[matrix_index(i, j)], matrix_m_input[matrix_index(j, k)])
          );
        end
      end
    end

    return matrix_r_output;

  endfunction

  // Compute the model writing.
  function automatic matrix_buffer_t function_model_writing(

    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input matrix_buffer_t matrix_m_input,  // Operand M in matrix storage.
    input vector_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t matrix_w_input);
    // Intermediate data for the matrix calculation.
    matrix_buffer_t matrix_first_operation_int;
    matrix_buffer_t matrix_second_operation_int;
    vector_buffer_t vector_w_int;
    matrix_buffer_t matrix_m_output;

    // M(t;j;k) = M(t;j;k) + w(t;i;j)·a(t;k)
    matrix_first_operation_int = '0;

    for (int i = 0; i < size_r_in; i++) begin
      for (int j = 0; j < size_n_in; j++) begin
        vector_w_int[j] = matrix_w_input[matrix_index(i, j)];
      end

      matrix_second_operation_int =
        function_transpose_vector_product(size_n_in, size_w_in, vector_w_int, vector_a_input);

      matrix_first_operation_int = function_matrix_float_adder(1'b0, size_n_in, size_w_in, matrix_first_operation_int,
                                                               matrix_second_operation_int);
    end

    matrix_m_output =
      function_matrix_float_adder(1'b0, size_n_in, size_w_in, matrix_m_input, matrix_first_operation_int);

    return matrix_m_output;

  endfunction

  // Compute the model erasing.
  function automatic matrix_buffer_t function_model_erasing(

    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input matrix_buffer_t matrix_m_input,  // Operand M in matrix storage.
    input vector_buffer_t vector_e_input,  // Operand E in vector storage.
    input matrix_buffer_t matrix_w_input);
    // Intermediate data for the matrix calculation.
    matrix_buffer_t matrix_first_operation_int;
    matrix_buffer_t matrix_second_operation_int;
    vector_buffer_t vector_w_int;
    matrix_buffer_t matrix_m_output;

    // M(t;j;k) = M(t;j;k)·(1 - w(t;i;j)·e(t;k))
    matrix_first_operation_int = {(CONTROL_SIZE * CONTROL_SIZE) {ONE_DATA}};

    for (int i = 0; i < size_r_in; i++) begin
      for (int j = 0; j < size_n_in; j++) begin
        vector_w_int[j] = matrix_w_input[matrix_index(i, j)];
      end

      matrix_second_operation_int =
        function_transpose_vector_product(size_n_in, size_w_in, vector_w_int, vector_e_input);

      matrix_first_operation_int = function_matrix_float_adder(1'b1, size_n_in, size_w_in, matrix_first_operation_int,
                                                               matrix_second_operation_int);
    end

    matrix_m_output =
      function_matrix_float_multiplier(size_n_in, size_w_in, matrix_m_input, matrix_first_operation_int);

    return matrix_m_output;

  endfunction

  // Compute the model vector content based addressing.
  function automatic vector_buffer_t function_model_vector_content_based_addressing(

    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input vector_buffer_t vector_k_input,  // Operand K in vector storage.
    input logic [DATA_SIZE-1:0] scalar_beta_input,  // Operand BETA in scalar storage.
    input matrix_buffer_t matrix_m_input);
    // Working values for row data.
    vector_buffer_t                 row_data;
    vector_buffer_t                 similarity;
    vector_buffer_t                 scores;
    vector_buffer_t                 vector_c_output;
    logic           [DATA_SIZE-1:0] peak;
    logic           [DATA_SIZE-1:0] total;

    // Stable softmax over all slots of this head.
    peak            = ZERO_DATA;
    total           = ZERO_DATA;
    vector_c_output = '0;
    for (int j = 0; j < size_n_in; j++) begin
      for (int k = 0; k < size_w_in; k++) begin
        row_data[k] = matrix_m_input[matrix_index(j, k)];
      end
      similarity = function_vector_cosine_similarity(size_w_in, vector_k_input, row_data);
      scores[j]  = function_scalar_float_multiplier(scalar_beta_input, similarity[size_w_in-1]);
      if (j == 0 || float_to_real(scores[j]) > float_to_real(peak)) peak = scores[j];
    end
    for (int j = 0; j < size_n_in; j++) begin
      // Subtract the peak before exponentiation to limit the argument.
      scores[j] = function_scalar_exponentiator(function_scalar_float_adder(1'b1, scores[j], peak));
      total     = function_scalar_float_adder(1'b0, total, scores[j]);
    end
    for (int j = 0; j < size_n_in; j++) begin
      vector_c_output[j] = function_scalar_float_divider(scores[j], total);
    end
    return vector_c_output;

  endfunction

  // Compute the model matrix content based addressing.
  function automatic matrix_buffer_t function_model_matrix_content_based_addressing(

    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input matrix_buffer_t matrix_k_input,  // Operand K in matrix storage.
    input vector_buffer_t vector_beta_input,  // Operand BETA in vector storage.
    input matrix_buffer_t matrix_m_input);
    // Working values for key.
    vector_buffer_t key;
    vector_buffer_t weights;
    matrix_buffer_t matrix_c_output;

    matrix_c_output = '0;
    for (int i = 0; i < size_r_in; i++) begin
      for (int k = 0; k < size_w_in; k++) begin
        key[k] = matrix_k_input[matrix_index(i, k)];
      end
      weights =
        function_model_vector_content_based_addressing(size_n_in, size_w_in, key, vector_beta_input[i], matrix_m_input);
      for (int j = 0; j < size_n_in; j++) begin
        matrix_c_output[matrix_index(i, j)] = weights[j];
      end
    end
    return matrix_c_output;

  endfunction

  // Compute the model addressing.
  function automatic matrix_buffer_t function_model_addressing(

    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input matrix_buffer_t matrix_k_input,  // Operand K in matrix storage.
    input vector_buffer_t vector_beta_input,  // Operand BETA in vector storage.
    input vector_buffer_t vector_g_input,  // Operand G in vector storage.
    input matrix_buffer_t matrix_s_input,  // Operand S in matrix storage.
    input vector_buffer_t vector_gamma_input,  // Operand GAMMA in vector storage.
    input matrix_buffer_t matrix_m_input,  // Operand M in matrix storage.
    input matrix_buffer_t matrix_w_input);
    // Working values for matrix wc output.
    matrix_buffer_t                 matrix_wc_output;
    vector_buffer_t                 vector_wg_output;
    matrix_buffer_t                 matrix_wg_output;
    logic           [DATA_SIZE-1:0] total;
    logic           [DATA_SIZE-1:0] base;
    logic           [DATA_SIZE-1:0] gamma;
    vector_buffer_t                 vector_s_input;
    vector_buffer_t                 vector_w_output;
    matrix_buffer_t                 matrix_w_output;

    // wc(t;i;j) = C(M(t;j;k),k(t;i;k),beta(t;i))
    matrix_wc_output = function_model_matrix_content_based_addressing(size_r_in, size_n_in, size_w_in, matrix_k_input,
                                                                      vector_beta_input, matrix_m_input);

    // Interpolate each head with its previous weights.
    for (int i = 0; i < size_r_in; i++) begin
      for (int j = 0; j < size_n_in; j++) begin
        matrix_wg_output[matrix_index(
          i, j
        )] = function_scalar_float_adder(
          1'b0,
          function_scalar_float_multiplier(
            vector_g_input[i], matrix_wc_output[matrix_index(i, j)]
          ),
          // Form the product term in floating-point arithmetic.
          function_scalar_float_multiplier(
            function_scalar_float_adder(1'b1, ONE_DATA, vector_g_input[i]), matrix_w_input[matrix_index(i, j)])
        );
      end
    end

    // w(t;i;j) = wg(t;i;j)*s(t;i;j)
    for (int i = 0; i < size_r_in; i++) begin
      for (int j = 0; j < size_n_in; j++) begin
        vector_wg_output[j] = matrix_wg_output[matrix_index(i, j)];
        vector_s_input[j]   = matrix_s_input[matrix_index(i, j)];
      end

      vector_w_output = function_vector_convolution(size_n_in, vector_wg_output, vector_s_input);

      for (int j = 0; j < size_n_in; j++) begin
        matrix_w_output[matrix_index(i, j)] = vector_w_output[j];
      end
    end

    // Normalize each head. A zero exponent gives equal weights at reset.
    for (int i = 0; i < size_r_in; i++) begin
      total = ZERO_DATA;
      for (int j = 0; j < size_n_in; j++) begin
        base  = matrix_w_output[matrix_index(i, j)];
        gamma = vector_gamma_input[i];
        if (gamma[62:0] == 0) begin
          // Initialize the current element to the encoded unit value.
          matrix_w_output[matrix_index(i, j)] = ONE_DATA;
        end else if (gamma == TWO_DATA) begin
          matrix_w_output[matrix_index(i, j)] = function_scalar_float_multiplier(base, base);
        end else if (gamma != ONE_DATA) begin
          matrix_w_output[matrix_index(i, j)] = (base[63] || base == ZERO_DATA) ? ZERO_DATA :
            function_scalar_power(base, gamma);
        end
        total = function_scalar_float_adder(1'b0, total, matrix_w_output[matrix_index(i, j)]);
      end
      for (int j = 0; j < size_n_in; j++) begin
        matrix_w_output[matrix_index(i, j)] = total[62:0] == 0 ? ZERO_DATA :
          function_scalar_float_divider(matrix_w_output[matrix_index(i, j)], total);
      end
    end

    return matrix_w_output;

  endfunction

  // Compute the model interface vector.
  function automatic vector_buffer_t function_model_interface_vector(

    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t matrix_u_input,  // Operand U in matrix storage.
    input vector_buffer_t vector_h_input);
    // Local storage for vector xi output.
    vector_buffer_t vector_xi_output;

    // xi(t;s) = U(s;l)·h(t;l)

    vector_xi_output = function_matrix_vector_product(size_s_in, size_l_in, size_l_in, matrix_u_input, vector_h_input);

    return vector_xi_output;

  endfunction

  // Compute the model interface matrix.
  function automatic matrix_buffer_t function_model_interface_matrix(

    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input tensor_buffer_t tensor_u_input,  // Operand U in tensor storage.
    input vector_buffer_t vector_h_input);
    // Working values for matrix h internal.
    matrix_buffer_t matrix_h_int;
    matrix_buffer_t matrix_rho_output;

    // rho(t;i;m) = U(i;m;l)·h(t;i;l)

    for (int i = 0; i < size_r_in; i++) begin
      for (int l = 0; l < size_l_in; l++) begin
        matrix_h_int[matrix_index(i, l)] = vector_h_input[l];
      end
    end

    matrix_rho_output = function_tensor_matrix_product(size_r_in, size_m_in, size_l_in, size_r_in, size_l_in,
                                                       tensor_u_input, matrix_h_int);

    return matrix_rho_output;

  endfunction

  // Compute the model output vector.
  function automatic vector_buffer_t function_model_output_vector(

    input logic [CONTROL_SIZE-1:0] size_y_in,  // Extent along Y for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input tensor_buffer_t tensor_p_input,  // Operand P in tensor storage.
    input matrix_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input matrix_buffer_t matrix_q_input,  // Operand Q in matrix storage.
    input vector_buffer_t vector_h_input);
    // Local storage for vector y output.
    vector_buffer_t vector_y_output;

    // y(t;y) = summation(P(i;y;k)·r(t;i;k)) + Q(y;l)·h(t;l)
    vector_y_output = function_matrix_vector_product(size_y_in, size_l_in, size_l_in, matrix_q_input, vector_h_input);
    for (int y = 0; y < size_y_in; y++) begin
      for (int i = 0; i < size_r_in; i++) begin
        for (int k = 0; k < size_w_in; k++) begin
          vector_y_output[y] = function_scalar_float_adder(
            1'b0,
            vector_y_output[y],
            function_scalar_float_multiplier(
              tensor_p_input[tensor_index(i, y, k)], matrix_r_input[matrix_index(i, k)])
          );
        end
      end
    end

    return vector_y_output;
  endfunction

  // Compute the model top.
  function automatic vector_buffer_t function_model_top(

    input integer size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_y_in,  // Extent along Y for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input matrix_buffer_t matrix_u_input,  // Operand U in matrix storage.
    input ntm_v_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input ntm_d_buffer_t tensor_d_input,  // Operand D in tensor storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input,  // Operand X in vector storage.
    input tensor_buffer_t tensor_p_input,  // Operand P in tensor storage.
    input matrix_buffer_t matrix_q_input,  // Operand Q in matrix storage.
    input bit use_lstm = 0);
    // Working values for matrix m internal.
    matrix_buffer_t                                         matrix_m_int;
    matrix_buffer_t                                         matrix_w_int;
    matrix_buffer_t                                         matrix_r_int;
    matrix_buffer_t                                         matrix_k_int;
    matrix_buffer_t                                         matrix_s_int;
    vector_buffer_t                                         cell_state;
    logic           [         DATA_SIZE-1:0]                gate;
    vector_buffer_t                                         vector_h_int;
    vector_buffer_t                                         vector_a_int;
    vector_buffer_t                                         vector_e_int;
    vector_buffer_t                                         vector_next_int;
    vector_buffer_t                                         vector_beta_int;
    vector_buffer_t                                         vector_g_int;
    vector_buffer_t                                         vector_gamma_int;
    logic           [             MAX_S-1:0][DATA_SIZE-1:0] vector_xi_int;
    logic           [CONTROL_SIZE*MAX_M-1:0][DATA_SIZE-1:0] matrix_rho_int;
    logic           [      CONTROL_SIZE-1:0]                size_s_in;
    logic           [      CONTROL_SIZE-1:0]                size_m_in;
    logic           [         DATA_SIZE-1:0]                total;

    matrix_m_int = '0;
    matrix_r_int = '0;
    matrix_w_int = '0;
    vector_h_int = '0;
    cell_state   = '0;
    size_s_in    = size_w_in << 1;
    size_m_in    = size_n_in + size_w_in + THREE_CONTROL;

    // t = 0 initializes the state. Advance all heads before returning the final Y.
    for (int t = 1; t < size_t_in; t++) begin
      // V and D arrive as [L,S] and [R,L,M]. Project over the hidden dimension.
      for (int s = 0; s < size_s_in; s++) begin
        total = ZERO_DATA;
        for (int l = 0; l < size_l_in; l++) begin
          total = function_scalar_float_adder(
            1'b0, total, function_scalar_float_multiplier(matrix_v_input[ntm_v_index(l, s)], vector_h_int[l]));
        end
        vector_xi_int[s] = total;
      end
      for (int k = 0; k < size_w_in; k++) begin
        vector_a_int[k] = vector_xi_int[k];
        vector_e_int[k] = vector_xi_int[int'(size_w_in)+k];
      end

      for (int i = 0; i < size_r_in; i++) begin
        for (int m = 0; m < size_m_in; m++) begin
          total = ZERO_DATA;
          for (int l = 0; l < size_l_in; l++) begin
            total = function_scalar_float_adder(
              1'b0, total, function_scalar_float_multiplier(tensor_d_input[ntm_d_index(i, l, m)], vector_h_int[l]));
          end
          matrix_rho_int[i*MAX_M+m] = total;
        end
        vector_gamma_int[i] = matrix_rho_int[i*MAX_M+0];
        for (int j = 0; j < size_n_in; j++) begin
          matrix_s_int[matrix_index(i, j)] = matrix_rho_int[i*MAX_M+j+1];
        end
        vector_g_int[i]    = matrix_rho_int[i*MAX_M+int'(size_n_in)+1];
        vector_beta_int[i] = matrix_rho_int[i*MAX_M+int'(size_n_in)+2];
        for (int k = 0; k < size_w_in; k++) begin
          matrix_k_int[matrix_index(i, k)] = matrix_rho_int[i*MAX_M+int'(size_n_in)+3+k];
        end
      end

      // Memory update and read heads
      matrix_m_int = function_model_erasing(size_r_in, size_n_in, size_w_in, matrix_m_int, vector_e_int, matrix_w_int);
      matrix_m_int = function_model_writing(size_r_in, size_n_in, size_w_in, matrix_m_int, vector_a_int, matrix_w_int);
      matrix_r_int = function_model_reading(size_r_in, size_n_in, size_w_in, matrix_w_int, matrix_m_int);

      // The next weights are consumed on the following time step.
      if (t + 1 < size_t_in) begin
        matrix_w_int = function_model_addressing(
          size_r_in,
          size_n_in,
          size_w_in,
          matrix_k_int,
          vector_beta_int,
          vector_g_int,
          matrix_s_int,
          vector_gamma_int,
          matrix_m_int,
          matrix_w_int
        );
      end

      // FNN or shared-gate LSTM. All rows use the same previous hidden vector.
      for (int l = 0; l < size_l_in; l++) begin
        total = vector_b_input[l];
        for (int x = 0; x < size_x_in; x++) begin
          total = function_scalar_float_adder(
            1'b0, total, function_scalar_float_multiplier(matrix_w_input[matrix_index(l, x)], vector_x_input[x]));
        end
        for (int i = 0; i < size_r_in; i++) begin
          for (int k = 0; k < size_w_in; k++) begin
            total = function_scalar_float_adder(
              1'b0,
              total,
              function_scalar_float_multiplier(
                tensor_k_input[tensor_index(i, l, k)], matrix_r_int[matrix_index(i, k)])
            );
          end
          for (int m = 0; m < size_m_in; m++) begin
            total = function_scalar_float_adder(
              1'b0,
              total,
              function_scalar_float_multiplier(
                tensor_d_input[ntm_d_index(i, l, m)], matrix_rho_int[i*MAX_M+m])
            );
          end
        end
        for (int s = 0; s < size_s_in; s++) begin
          total = function_scalar_float_adder(
            1'b0, total, function_scalar_float_multiplier(matrix_v_input[ntm_v_index(l, s)], vector_xi_int[s]));
        end
        for (int p = 0; p < size_l_in; p++) begin
          total = function_scalar_float_adder(
            1'b0, total, function_scalar_float_multiplier(matrix_u_input[matrix_index(l, p)], vector_h_int[p]));
        end
        gate = function_scalar_logistic(total);
        if (use_lstm) begin
          // The RTL shares the input, forget and output gate parameters.
          cell_state[l] = function_scalar_float_adder(
            1'b0,
            function_scalar_float_multiplier(
              gate, cell_state[l]
            ),
            function_scalar_float_multiplier(
              gate, function_scalar_tanh(total))
          );
          vector_next_int[l] = function_scalar_float_multiplier(gate, function_scalar_tanh(cell_state[l]));
        end else begin
          // Carry the gate value into the next hidden vector.
          vector_next_int[l] = gate;
        end
      end
      vector_h_int = vector_next_int;

    end

    return function_model_output_vector(
      size_y_in, size_l_in, size_w_in, size_r_in, tensor_p_input, matrix_r_int, matrix_q_input, vector_h_int
    );
  endfunction

endpackage
