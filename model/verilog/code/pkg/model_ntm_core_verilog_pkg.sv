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

package model_ntm_core_verilog_pkg;

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_fnn_controller_verilog_pkg::*;

  // Only the interface axes exceed the base buffer capacity.
  localparam MAX_S = 2*CONTROL_SIZE;
  localparam MAX_M = 2*CONTROL_SIZE + 3;
  typedef logic [CONTROL_SIZE*MAX_S-1:0][DATA_SIZE-1:0] ntm_v_buffer;
  typedef logic [CONTROL_SIZE*CONTROL_SIZE*MAX_M-1:0][DATA_SIZE-1:0] ntm_d_buffer;

  function automatic int ntm_v_index(input int l, input int s);
    return l * MAX_S + s;
  endfunction

  function automatic int ntm_d_index(input int i, input int l, input int m);
    return (i * CONTROL_SIZE + l) * MAX_M + m;
  endfunction

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  function automatic matrix_buffer function_model_reading(input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input matrix_buffer matrix_w_input, input matrix_buffer matrix_m_input);
    matrix_buffer matrix_r_output;

    // Reduce over memory slots j for each head i and word component k.
    matrix_r_output = '0;
    for (int i = 0; i < SIZE_R_IN; i++) begin
      for (int k = 0; k < SIZE_W_IN; k++) begin
        for (int j = 0; j < SIZE_N_IN; j++) begin
          matrix_r_output[matrix_index(i, k)] = function_scalar_float_adder(1'b0, matrix_r_output[matrix_index(i, k)],
            function_scalar_float_multiplier(matrix_w_input[matrix_index(i, j)], matrix_m_input[matrix_index(j, k)]));
        end
      end
    end

    return matrix_r_output;

  endfunction

  function automatic matrix_buffer function_model_writing(input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input matrix_buffer matrix_m_input, input vector_buffer vector_a_input,
                                                          input matrix_buffer matrix_w_input);
    matrix_buffer matrix_first_operation_int;
    matrix_buffer matrix_second_operation_int;
    vector_buffer vector_w_int;
    matrix_buffer matrix_m_output;

    // M(t;j;k) = M(t;j;k) + w(t;i;j)·a(t;k)
    matrix_first_operation_int = '0;

    for (int i = 0; i < SIZE_R_IN; i++) begin
      for (int j = 0; j < SIZE_N_IN; j++) begin
        vector_w_int[j] = matrix_w_input[matrix_index(i, j)];
      end

      matrix_second_operation_int = function_transpose_vector_product(SIZE_N_IN, SIZE_W_IN, vector_w_int, vector_a_input);

      matrix_first_operation_int  = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_W_IN, matrix_first_operation_int, matrix_second_operation_int);
    end

    matrix_m_output = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_W_IN, matrix_m_input, matrix_first_operation_int);

    return matrix_m_output;

  endfunction

  function automatic matrix_buffer function_model_erasing(input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input matrix_buffer matrix_m_input, input vector_buffer vector_e_input,
                                                          input matrix_buffer matrix_w_input);
    matrix_buffer matrix_first_operation_int;
    matrix_buffer matrix_second_operation_int;
    vector_buffer vector_w_int;
    matrix_buffer matrix_m_output;

    // M(t;j;k) = M(t;j;k)·(1 - w(t;i;j)·e(t;k))
    matrix_first_operation_int = {(CONTROL_SIZE * CONTROL_SIZE) {ONE_DATA}};

    for (int i = 0; i < SIZE_R_IN; i++) begin
      for (int j = 0; j < SIZE_N_IN; j++) begin
        vector_w_int[j] = matrix_w_input[matrix_index(i, j)];
      end

      matrix_second_operation_int = function_transpose_vector_product(SIZE_N_IN, SIZE_W_IN, vector_w_int, vector_e_input);

      matrix_first_operation_int  = function_matrix_float_adder(1'b1, SIZE_N_IN, SIZE_W_IN, matrix_first_operation_int, matrix_second_operation_int);
    end

    matrix_m_output = function_matrix_float_multiplier(SIZE_N_IN, SIZE_W_IN, matrix_m_input, matrix_first_operation_int);

    return matrix_m_output;

  endfunction

  function automatic vector_buffer function_model_vector_content_based_addressing(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input vector_buffer vector_k_input, input logic [DATA_SIZE-1:0] scalar_beta_input,
                                                                                  input matrix_buffer matrix_m_input);
    vector_buffer row_data, similarity, scores, vector_c_output;
    logic [DATA_SIZE-1:0] peak, total;

    // Stable softmax over all slots of this head.
    peak = ZERO_DATA;
    total = ZERO_DATA;
    vector_c_output = '0;
    for (int j = 0; j < SIZE_N_IN; j++) begin
      for (int k = 0; k < SIZE_W_IN; k++) begin
        row_data[k] = matrix_m_input[matrix_index(j, k)];
      end
      similarity = function_vector_cosine_similarity(SIZE_W_IN, vector_k_input, row_data);
      scores[j] = function_scalar_float_multiplier(scalar_beta_input, similarity[SIZE_W_IN-1]);
      if (j == 0 || float_to_real(scores[j]) > float_to_real(peak)) peak = scores[j];
    end
    for (int j = 0; j < SIZE_N_IN; j++) begin
      scores[j] = function_scalar_exponentiator(function_scalar_float_adder(1'b1, scores[j], peak));
      total = function_scalar_float_adder(1'b0, total, scores[j]);
    end
    for (int j = 0; j < SIZE_N_IN; j++) begin
      vector_c_output[j] = function_scalar_float_divider(scores[j], total);
    end
    return vector_c_output;

  endfunction

  function automatic matrix_buffer function_model_matrix_content_based_addressing(input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input matrix_buffer matrix_k_input,
                                                                                  input vector_buffer vector_beta_input, input matrix_buffer matrix_m_input);
    vector_buffer key, weights;
    matrix_buffer matrix_c_output;

    matrix_c_output = '0;
    for (int i = 0; i < SIZE_R_IN; i++) begin
      for (int k = 0; k < SIZE_W_IN; k++) begin
        key[k] = matrix_k_input[matrix_index(i, k)];
      end
      weights = function_model_vector_content_based_addressing(SIZE_N_IN, SIZE_W_IN, key, vector_beta_input[i], matrix_m_input);
      for (int j = 0; j < SIZE_N_IN; j++) begin
        matrix_c_output[matrix_index(i, j)] = weights[j];
      end
    end
    return matrix_c_output;

  endfunction

  function automatic matrix_buffer function_model_addressing(input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input matrix_buffer matrix_k_input,
                                                             input vector_buffer vector_beta_input, input vector_buffer vector_g_input, input matrix_buffer matrix_s_input, input vector_buffer vector_gamma_input, input matrix_buffer matrix_m_input,
                                                             input matrix_buffer matrix_w_input);
    matrix_buffer matrix_wc_output;
    vector_buffer vector_wg_output;
    matrix_buffer matrix_wg_output;
    logic [DATA_SIZE-1:0] total, base, gamma;
    vector_buffer vector_s_input;
    vector_buffer vector_w_output;
    matrix_buffer matrix_w_output;

    // wc(t;i;j) = C(M(t;j;k),k(t;i;k),beta(t;i))
    matrix_wc_output = function_model_matrix_content_based_addressing(SIZE_R_IN, SIZE_N_IN, SIZE_W_IN, matrix_k_input, vector_beta_input, matrix_m_input);

    // Interpolate each head with its previous weights.
    for (int i = 0; i < SIZE_R_IN; i++) begin
      for (int j = 0; j < SIZE_N_IN; j++) begin
        matrix_wg_output[matrix_index(i, j)] = function_scalar_float_adder(1'b0,
          function_scalar_float_multiplier(vector_g_input[i], matrix_wc_output[matrix_index(i, j)]),
          function_scalar_float_multiplier(function_scalar_float_adder(1'b1, ONE_DATA, vector_g_input[i]), matrix_w_input[matrix_index(i, j)]));
      end
    end

    // w(t;i;j) = wg(t;i;j)*s(t;i;j)
    for (int i = 0; i < SIZE_R_IN; i++) begin
      for (int j = 0; j < SIZE_N_IN; j++) begin
        vector_wg_output[j] = matrix_wg_output[matrix_index(i, j)];
        vector_s_input[j]   = matrix_s_input[matrix_index(i, j)];
      end

      vector_w_output = function_vector_convolution(SIZE_N_IN, vector_wg_output, vector_s_input);

      for (int j = 0; j < SIZE_N_IN; j++) begin
        matrix_w_output[matrix_index(i, j)] = vector_w_output[j];
      end
    end

    // Normalize each head. A zero exponent gives equal weights at reset.
    for (int i = 0; i < SIZE_R_IN; i++) begin
      total = ZERO_DATA;
      for (int j = 0; j < SIZE_N_IN; j++) begin
        base = matrix_w_output[matrix_index(i, j)];
        gamma = vector_gamma_input[i];
        if (gamma[62:0] == 0) begin
          matrix_w_output[matrix_index(i, j)] = ONE_DATA;
        end else if (gamma == TWO_DATA) begin
          matrix_w_output[matrix_index(i, j)] = function_scalar_float_multiplier(base, base);
        end else if (gamma != ONE_DATA) begin
          matrix_w_output[matrix_index(i, j)] = (base[63] || base == ZERO_DATA) ? ZERO_DATA : function_scalar_power(base, gamma);
        end
        total = function_scalar_float_adder(1'b0, total, matrix_w_output[matrix_index(i, j)]);
      end
      for (int j = 0; j < SIZE_N_IN; j++) begin
        matrix_w_output[matrix_index(i, j)] = total[62:0] == 0 ? ZERO_DATA :
          function_scalar_float_divider(matrix_w_output[matrix_index(i, j)], total);
      end
    end

    return matrix_w_output;

  endfunction

  function automatic vector_buffer function_model_interface_vector(input logic [CONTROL_SIZE-1:0] SIZE_S_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input matrix_buffer matrix_u_input, input vector_buffer vector_h_input);
    vector_buffer vector_xi_output;

    // xi(t;s) = U(s;l)·h(t;l)

    vector_xi_output = function_matrix_vector_product(SIZE_S_IN, SIZE_L_IN, SIZE_L_IN, matrix_u_input, vector_h_input);

    return vector_xi_output;

  endfunction

  function automatic matrix_buffer function_model_interface_matrix(input logic [CONTROL_SIZE-1:0] SIZE_M_IN, input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input tensor_buffer tensor_u_input,
                                                                   input vector_buffer vector_h_input);
    matrix_buffer matrix_h_int;
    matrix_buffer matrix_rho_output;

    // rho(t;i;m) = U(i;m;l)·h(t;i;l)

    for (int i = 0; i < SIZE_R_IN; i++) begin
      for (int l = 0; l < SIZE_L_IN; l++) begin
        matrix_h_int[matrix_index(i, l)] = vector_h_input[l];
      end
    end

    matrix_rho_output = function_tensor_matrix_product(SIZE_R_IN, SIZE_M_IN, SIZE_L_IN, SIZE_R_IN, SIZE_L_IN, tensor_u_input, matrix_h_int);

    return matrix_rho_output;

  endfunction

  function automatic vector_buffer function_model_output_vector(input logic [CONTROL_SIZE-1:0] SIZE_Y_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input logic [CONTROL_SIZE-1:0] SIZE_R_IN,
                                                                input tensor_buffer tensor_p_input, input matrix_buffer matrix_r_input, input matrix_buffer matrix_q_input, input vector_buffer vector_h_input);
    vector_buffer vector_y_output;

    // y(t;y) = summation(P(i;y;k)·r(t;i;k)) + Q(y;l)·h(t;l)
    vector_y_output = function_matrix_vector_product(SIZE_Y_IN, SIZE_L_IN, SIZE_L_IN, matrix_q_input, vector_h_input);
    for (int y = 0; y < SIZE_Y_IN; y++) begin
      for (int i = 0; i < SIZE_R_IN; i++) begin
        for (int k = 0; k < SIZE_W_IN; k++) begin
          vector_y_output[y] = function_scalar_float_adder(1'b0, vector_y_output[y], function_scalar_float_multiplier(tensor_p_input[tensor_index(i, y, k)], matrix_r_input[matrix_index(i, k)]));
        end
      end
    end

    return vector_y_output;
  endfunction

  function automatic vector_buffer function_model_top(input integer SIZE_T_IN, input logic [CONTROL_SIZE-1:0] SIZE_X_IN, input logic [CONTROL_SIZE-1:0] SIZE_Y_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN,
                                                      input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input matrix_buffer matrix_w_input, input tensor_buffer tensor_k_input,
                                                      input matrix_buffer matrix_u_input, input ntm_v_buffer matrix_v_input, input ntm_d_buffer tensor_d_input, input vector_buffer vector_b_input, input vector_buffer vector_x_input,
                                                      input tensor_buffer tensor_p_input, input matrix_buffer matrix_q_input, input bit USE_LSTM = 0);
    matrix_buffer matrix_m_int, matrix_w_int, matrix_r_int, matrix_k_int, matrix_s_int;
    vector_buffer cell_state;
    logic [DATA_SIZE-1:0] gate;
    vector_buffer vector_h_int, vector_a_int, vector_e_int, vector_next_int;
    vector_buffer vector_beta_int, vector_g_int, vector_gamma_int;
    logic [MAX_S-1:0][DATA_SIZE-1:0] vector_xi_int;
    logic [CONTROL_SIZE*MAX_M-1:0][DATA_SIZE-1:0] matrix_rho_int;
    logic [CONTROL_SIZE-1:0] SIZE_S_IN, SIZE_M_IN;
    logic [DATA_SIZE-1:0] total;

    matrix_m_int = '0;
    matrix_r_int = '0;
    matrix_w_int = '0;
    vector_h_int = '0;
    cell_state = '0;
    SIZE_S_IN = SIZE_W_IN << 1;
    SIZE_M_IN = SIZE_N_IN + SIZE_W_IN + THREE_CONTROL;

    // t = 0 initializes the state. Advance all heads before returning the final Y.
    for (int t = 1; t < SIZE_T_IN; t++) begin
      // V and D arrive as [L,S] and [R,L,M]. Project over the hidden dimension.
      for (int s = 0; s < SIZE_S_IN; s++) begin
        total = ZERO_DATA;
        for (int l = 0; l < SIZE_L_IN; l++) begin
          total = function_scalar_float_adder(1'b0, total, function_scalar_float_multiplier(matrix_v_input[ntm_v_index(l, s)], vector_h_int[l]));
        end
        vector_xi_int[s] = total;
      end
      for (int k = 0; k < SIZE_W_IN; k++) begin
        vector_a_int[k] = vector_xi_int[k];
        vector_e_int[k] = vector_xi_int[int'(SIZE_W_IN) + k];
      end

      for (int i = 0; i < SIZE_R_IN; i++) begin
        for (int m = 0; m < SIZE_M_IN; m++) begin
          total = ZERO_DATA;
          for (int l = 0; l < SIZE_L_IN; l++) begin
            total = function_scalar_float_adder(1'b0, total, function_scalar_float_multiplier(tensor_d_input[ntm_d_index(i, l, m)], vector_h_int[l]));
          end
          matrix_rho_int[i * MAX_M + m] = total;
        end
        vector_gamma_int[i] = matrix_rho_int[i * MAX_M + 0];
        for (int j = 0; j < SIZE_N_IN; j++) begin
          matrix_s_int[matrix_index(i, j)] = matrix_rho_int[i * MAX_M + j + 1];
        end
        vector_g_int[i] = matrix_rho_int[i * MAX_M + int'(SIZE_N_IN) + 1];
        vector_beta_int[i] = matrix_rho_int[i * MAX_M + int'(SIZE_N_IN) + 2];
        for (int k = 0; k < SIZE_W_IN; k++) begin
          matrix_k_int[matrix_index(i, k)] = matrix_rho_int[i * MAX_M + int'(SIZE_N_IN) + 3 + k];
        end
      end

      // Memory update and read heads
      matrix_m_int = function_model_erasing(SIZE_R_IN, SIZE_N_IN, SIZE_W_IN, matrix_m_int, vector_e_int, matrix_w_int);
      matrix_m_int = function_model_writing(SIZE_R_IN, SIZE_N_IN, SIZE_W_IN, matrix_m_int, vector_a_int, matrix_w_int);
      matrix_r_int = function_model_reading(SIZE_R_IN, SIZE_N_IN, SIZE_W_IN, matrix_w_int, matrix_m_int);

      // The next weights are consumed on the following time step.
      if (t + 1 < SIZE_T_IN) begin
        matrix_w_int = function_model_addressing(SIZE_R_IN, SIZE_N_IN, SIZE_W_IN, matrix_k_int, vector_beta_int, vector_g_int,
                                                   matrix_s_int, vector_gamma_int, matrix_m_int, matrix_w_int);
      end

      // FNN or shared-gate LSTM. All rows use the same previous hidden vector.
      for (int l = 0; l < SIZE_L_IN; l++) begin
        total = vector_b_input[l];
        for (int x = 0; x < SIZE_X_IN; x++) begin
          total = function_scalar_float_adder(1'b0, total, function_scalar_float_multiplier(matrix_w_input[matrix_index(l, x)], vector_x_input[x]));
        end
        for (int i = 0; i < SIZE_R_IN; i++) begin
          for (int k = 0; k < SIZE_W_IN; k++) begin
            total = function_scalar_float_adder(1'b0, total, function_scalar_float_multiplier(tensor_k_input[tensor_index(i, l, k)], matrix_r_int[matrix_index(i, k)]));
          end
          for (int m = 0; m < SIZE_M_IN; m++) begin
            total = function_scalar_float_adder(1'b0, total, function_scalar_float_multiplier(tensor_d_input[ntm_d_index(i, l, m)], matrix_rho_int[i * MAX_M + m]));
          end
        end
        for (int s = 0; s < SIZE_S_IN; s++) begin
          total = function_scalar_float_adder(1'b0, total, function_scalar_float_multiplier(matrix_v_input[ntm_v_index(l, s)], vector_xi_int[s]));
        end
        for (int p = 0; p < SIZE_L_IN; p++) begin
          total = function_scalar_float_adder(1'b0, total, function_scalar_float_multiplier(matrix_u_input[matrix_index(l, p)], vector_h_int[p]));
        end
        gate = function_scalar_logistic(total);
        if (USE_LSTM) begin
          // The RTL shares the input, forget and output gate parameters.
          cell_state[l] = function_scalar_float_adder(1'b0, function_scalar_float_multiplier(gate, cell_state[l]),
            function_scalar_float_multiplier(gate, function_scalar_tanh(total)));
          vector_next_int[l] = function_scalar_float_multiplier(gate, function_scalar_tanh(cell_state[l]));
        end else begin
          vector_next_int[l] = gate;
        end
      end
      vector_h_int = vector_next_int;
    end

    return function_model_output_vector(SIZE_Y_IN, SIZE_L_IN, SIZE_W_IN, SIZE_R_IN, tensor_p_input, matrix_r_int, matrix_q_input, vector_h_int);
  endfunction

endpackage
