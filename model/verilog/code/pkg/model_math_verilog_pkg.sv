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

package model_math_verilog_pkg;

  import model_arithmetic_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  typedef logic [2*CONTROL_SIZE-1:0][DATA_SIZE-1:0] augmented_vector_buffer;
  typedef logic [2*CONTROL_SIZE*CONTROL_SIZE-1:0][DATA_SIZE-1:0] augmented_matrix_buffer;

  function automatic int augmented_index(input int i, input int j);
    return 2 * CONTROL_SIZE * i + j;
  endfunction

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  function automatic logic [DATA_SIZE-1:0] function_scalar_summation(input logic [CONTROL_SIZE-1:0] LENGTH_IN, input vector_buffer scalar_input);
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = ZERO_DATA;

    for (int t = 0; t < LENGTH_IN; t++) begin
      scalar_output = function_scalar_float_adder(1'b0, scalar_output, scalar_input[t]);
    end

    return scalar_output;

  endfunction

  function automatic vector_buffer function_dot_product(input logic [CONTROL_SIZE-1:0] LENGTH_IN, input vector_buffer vector_a_input, input vector_buffer vector_b_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer                 vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < LENGTH_IN; i++) begin
      scalar_operation_int = function_scalar_float_multiplier(vector_a_input[i], vector_b_input[i]);

      vector_output[i]     = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_convolution(input logic [CONTROL_SIZE-1:0] LENGTH_IN, input vector_buffer vector_a_input, input vector_buffer vector_b_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer                 vector_output;

    // Data Inputs
    for (int i = 0; i < LENGTH_IN; i++) begin
      vector_output[i] = ZERO_DATA;

      for (int m = 0; m <= i; m++) begin
        scalar_operation_int = function_scalar_float_multiplier(vector_a_input[m], vector_b_input[i-m]);

        vector_output[i]     = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
      end
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_cosine_similarity(input logic [CONTROL_SIZE-1:0] LENGTH_IN, input vector_buffer vector_a_input, input vector_buffer vector_b_input);
    logic [DATA_SIZE-1:0] dot, norm_a, norm_b, denominator;
    vector_buffer vector_output;

    // Prefix results support streaming. Empty memory rows have zero similarity.
    dot = ZERO_DATA;
    norm_a = ZERO_DATA;
    norm_b = ZERO_DATA;
    vector_output = '0;
    for (int i = 0; i < LENGTH_IN; i++) begin
      dot = function_scalar_float_adder(1'b0, dot, function_scalar_float_multiplier(vector_a_input[i], vector_b_input[i]));
      norm_a = function_scalar_float_adder(1'b0, norm_a, function_scalar_float_multiplier(vector_a_input[i], vector_a_input[i]));
      norm_b = function_scalar_float_adder(1'b0, norm_b, function_scalar_float_multiplier(vector_b_input[i], vector_b_input[i]));
      if (norm_a == norm_b) begin
        denominator = norm_a;
      end else begin
        denominator = function_scalar_float_multiplier(function_scalar_sqrt(norm_a), function_scalar_sqrt(norm_b));
      end
      if (denominator != ZERO_DATA) begin
        vector_output[i] = function_scalar_float_divider(dot, denominator);
      end
    end

    return vector_output;
  endfunction

  function automatic vector_buffer function_vector_module(input logic [CONTROL_SIZE-1:0] LENGTH_IN, input vector_buffer vector_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer                 vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < LENGTH_IN; i++) begin
      scalar_operation_int = function_scalar_float_multiplier(vector_input[i], vector_input[i]);

      vector_output[i]     = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
    end

    for (int i = 0; i < LENGTH_IN; i++) begin
      vector_output[i] = function_scalar_sqrt(vector_output[i]);
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_multiplication(input logic [CONTROL_SIZE-1:0] SIZE_IN, input logic [CONTROL_SIZE-1:0] LENGTH_IN, input matrix_buffer vector_input);
    vector_buffer vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_IN; i++) begin
      vector_output[i] = ONE_DATA;
    end

    for (int i = 0; i < SIZE_IN; i++) begin
      for (int t = 0; t < LENGTH_IN; t++) begin
        vector_output[i] = function_scalar_float_multiplier(vector_output[i], vector_input[matrix_index(i, t)]);
      end
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_summation(input logic [CONTROL_SIZE-1:0] SIZE_IN, input logic [CONTROL_SIZE-1:0] LENGTH_IN, input matrix_buffer vector_input);
    vector_buffer vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < SIZE_IN; i++) begin
      for (int t = 0; t < LENGTH_IN; t++) begin
        vector_output[i] = function_scalar_float_adder(1'b0, vector_output[i], vector_input[matrix_index(i, t)]);
      end
    end

    return vector_output;
  endfunction

  function automatic matrix_buffer function_matrix_convolution(input logic [CONTROL_SIZE-1:0] SIZE_A_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_A_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_J_IN,
                                                               input matrix_buffer matrix_a_input, input matrix_buffer matrix_b_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_A_I_IN; i++) begin
      for (int j = 0; j < SIZE_B_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = ZERO_DATA;

        for (int m = 0; m <= i; m++) begin
          for (int n = 0; n <= j; n++) begin
            scalar_operation_int              = function_scalar_float_multiplier(matrix_a_input[matrix_index(m, n)], matrix_b_input[matrix_index(i-m, j-n)]);

            matrix_output[matrix_index(i, j)] = function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
          end
        end
      end
    end

    return matrix_output;

  endfunction

  function automatic vector_buffer function_matrix_vector_convolution(input logic [CONTROL_SIZE-1:0] SIZE_A_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_A_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_IN, input matrix_buffer matrix_a_input,
                                                                      input vector_buffer vector_b_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer                 vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_A_I_IN; i++) begin
      vector_output[i] = ZERO_DATA;

      for (int j = 0; j < SIZE_A_J_IN; j++) begin
        for (int m = 0; m <= i; m++) begin
          for (int n = 0; n <= j; n++) begin
            scalar_operation_int = function_scalar_float_multiplier(matrix_a_input[matrix_index(m, n)], vector_b_input[j-n]);

            vector_output[i]     = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
          end
        end
      end
    end

    return vector_output;

  endfunction

  function automatic matrix_buffer function_matrix_inverse(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input matrix_buffer matrix_input);
    integer                                 n;
    matrix_buffer                           matrix_output;
    augmented_vector_buffer                 vector_in_int;
    augmented_matrix_buffer                 matrix_in_int;
    logic                   [DATA_SIZE-1:0] scalar_ratio_int;
    logic                   [DATA_SIZE-1:0] scalar_sum_int;

    if (SIZE_I_IN != SIZE_J_IN) return 'x;

    // Augmenting Identity Matrix of Order SIZE_IN
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_in_int[augmented_index(i, j)] = matrix_input[matrix_index(i, j)];

        if (i == j) begin
          matrix_in_int[augmented_index(i, j + SIZE_J_IN)] = ONE_DATA;
        end else begin
          matrix_in_int[augmented_index(i, j + SIZE_J_IN)] = ZERO_DATA;
        end
      end
    end

    for (int i = 0; i < SIZE_I_IN; i++) begin
      // Search the reduced matrix. A singular matrix has no inverse.
      n = i;
      while (n < SIZE_I_IN && (matrix_in_int[augmented_index(n, i)] << 1) == ZERO_DATA) begin
        n = n + 1;
      end
      if (n == SIZE_I_IN) return 'x;
      if (n != i) begin
        for (int j = 0; j < 2 * SIZE_J_IN; j++) begin
          vector_in_int[j] = matrix_in_int[augmented_index(i, j)];
          matrix_in_int[augmented_index(i, j)] = matrix_in_int[augmented_index(n, j)];
          matrix_in_int[augmented_index(n, j)] = vector_in_int[j];
        end
      end

      // Applying Gauss Jordan Elimination
      for (int j = 0; j < SIZE_J_IN; j++) begin
        if (i != j) begin
          scalar_ratio_int = function_scalar_float_divider(matrix_in_int[augmented_index(j, i)], matrix_in_int[augmented_index(i, i)]);

          for (int m = 0; m < 2 * SIZE_J_IN; m++) begin
            scalar_sum_int                       = function_scalar_float_multiplier(scalar_ratio_int, matrix_in_int[augmented_index(i, m)]);

            matrix_in_int[augmented_index(j, m)] = function_scalar_float_adder(1'b1, matrix_in_int[augmented_index(j, m)], scalar_sum_int);
          end
        end
      end
    end

    // Row Operation to Make Principal Diagonal to 1
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = SIZE_J_IN; j < 2 * SIZE_J_IN; j++) begin
        matrix_in_int[augmented_index(i, j)] = function_scalar_float_divider(matrix_in_int[augmented_index(i, j)], matrix_in_int[augmented_index(i, i)]);
      end
    end

    // Output
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = matrix_in_int[augmented_index(i, j + SIZE_J_IN)];
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_matrix_multiplication(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input logic [CONTROL_SIZE-1:0] LENGTH_IN, input tensor_buffer matrix_input);
    matrix_buffer matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = ONE_DATA;
      end
    end

    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        for (int t = 0; t < LENGTH_IN; t++) begin
          matrix_output[matrix_index(i, j)] = function_scalar_float_multiplier(matrix_output[matrix_index(i, j)], matrix_input[tensor_index(i, j, t)]);
        end
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_matrix_product(input logic [CONTROL_SIZE-1:0] SIZE_A_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_A_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_J_IN,
                                                           input matrix_buffer matrix_a_input, input matrix_buffer matrix_b_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_A_I_IN; i++) begin
      for (int j = 0; j < SIZE_B_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = ZERO_DATA;

        for (int m = 0; m < SIZE_A_J_IN; m++) begin
          scalar_operation_int              = function_scalar_float_multiplier(matrix_a_input[matrix_index(i, m)], matrix_b_input[matrix_index(m, j)]);

          matrix_output[matrix_index(i, j)] = function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
        end
      end
    end

    return matrix_output;

  endfunction

  function automatic vector_buffer function_matrix_vector_product(input logic [CONTROL_SIZE-1:0] SIZE_A_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_A_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_IN, input matrix_buffer matrix_a_input,
                                                                  input vector_buffer vector_b_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer                 vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_A_I_IN; i++) begin
      vector_output[i] = ZERO_DATA;

      for (int m = 0; m < SIZE_A_J_IN; m++) begin
        scalar_operation_int = function_scalar_float_multiplier(matrix_a_input[matrix_index(i, m)], vector_b_input[m]);

        vector_output[i]     = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
      end
    end

    return vector_output;

  endfunction

  function automatic matrix_buffer function_transpose_vector_product(input logic [CONTROL_SIZE-1:0] SIZE_A_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_IN, input vector_buffer vector_a_input, input vector_buffer vector_b_input);
    matrix_buffer matrix_output;

    // Outer product, one multiplication per output element.
    for (int i = 0; i < SIZE_A_IN; i++) begin
      for (int j = 0; j < SIZE_B_IN; j++) begin
        matrix_output[matrix_index(i, j)] = function_scalar_float_multiplier(vector_a_input[i], vector_b_input[j]);
      end
    end

    return matrix_output;
  endfunction

  function automatic matrix_buffer function_matrix_summation(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input logic [CONTROL_SIZE-1:0] LENGTH_IN, input tensor_buffer matrix_input);
    matrix_buffer matrix_output;

    // Data Inputs
    matrix_output = '0;

    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        for (int t = 0; t < LENGTH_IN; t++) begin
          matrix_output[matrix_index(i, j)] = function_scalar_float_adder(1'b0, matrix_output[matrix_index(i, j)], matrix_input[tensor_index(i, j, t)]);
        end
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_matrix_transpose(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input matrix_buffer matrix_input);
    matrix_buffer matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = matrix_input[matrix_index(j, i)];
      end
    end

    return matrix_output;

  endfunction

  function automatic tensor_buffer function_tensor_convolution(input logic [CONTROL_SIZE-1:0] SIZE_A_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_A_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_A_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_I_IN,
                                                               input logic [CONTROL_SIZE-1:0] SIZE_B_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_K_IN, input tensor_buffer tensor_a_input, input tensor_buffer tensor_b_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer                 tensor_output;

    // Data Inputs
    for (int i = 0; i < SIZE_A_I_IN; i++) begin
      for (int j = 0; j < SIZE_B_J_IN; j++) begin
        for (int k = 0; k < SIZE_B_K_IN; k++) begin
          tensor_output[tensor_index(i, j, k)] = ZERO_DATA;

          for (int m = 0; m <= i; m++) begin
            for (int n = 0; n <= j; n++) begin
              for (int p = 0; p <= k; p++) begin
                scalar_operation_int                 = function_scalar_float_multiplier(tensor_a_input[tensor_index(m, n, p)], tensor_b_input[tensor_index(i-m, j-n, k-p)]);

                tensor_output[tensor_index(i, j, k)] = function_scalar_float_adder(1'b0, scalar_operation_int, tensor_output[tensor_index(i, j, k)]);
              end
            end
          end
        end
      end
    end

    return tensor_output;

  endfunction

  function automatic matrix_buffer function_tensor_matrix_convolution(input logic [CONTROL_SIZE-1:0] SIZE_A_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_A_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_A_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_I_IN,
                                                                      input logic [CONTROL_SIZE-1:0] SIZE_B_J_IN, input tensor_buffer tensor_a_input, input matrix_buffer matrix_b_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_A_I_IN; i++) begin
      for (int j = 0; j < SIZE_B_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = ZERO_DATA;

        for (int k = 0; k < SIZE_A_K_IN; k++) begin
          for (int m = 0; m <= i; m++) begin
            for (int n = 0; n <= j; n++) begin
              for (int p = 0; p <= k; p++) begin
                scalar_operation_int              = function_scalar_float_multiplier(tensor_a_input[tensor_index(m, n, p)], matrix_b_input[matrix_index(i-m, j-n)]);

                matrix_output[matrix_index(i, j)] = function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
              end
            end
          end
        end
      end
    end

    return matrix_output;

  endfunction

  function automatic tensor_buffer function_tensor_inverse(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input tensor_buffer tensor_input);
    tensor_buffer                 tensor_output;
    tensor_buffer                 tensor_in_int;
    vector_buffer                 data_interchange_in_int;
    vector_buffer                 data_interchange_out_int;
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    logic         [DATA_SIZE-1:0] data_quotient_int;

    // Data Inputs
    tensor_in_int = tensor_input;

    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        for (int k = 0; k < SIZE_K_IN; k++) begin
          if (i == j && j == k) begin
            tensor_output[tensor_index(i, j, k)] = ONE_DATA;
          end else begin
            tensor_output[tensor_index(i, j, k)] = ZERO_DATA;
          end
        end
      end
    end

    for (int m = 0; m < SIZE_I_IN; m++) begin
      if (tensor_in_int[tensor_index(m, m, m)] == ZERO_DATA) begin
        for (int i = 0; i < SIZE_I_IN; i++) begin
          if (tensor_in_int[tensor_index(i, m, m)] != ZERO_DATA) begin
            for (int j = 0; j < SIZE_J_IN; j++) begin
              if (tensor_in_int[tensor_index(i, j, m)] != ZERO_DATA) begin
                for (int k = 0; k < SIZE_K_IN; k++) begin
                  data_interchange_in_int[k]           = tensor_in_int[tensor_index(m, m, k)];
                  data_interchange_out_int[k]          = tensor_output[tensor_index(m, m, k)];

                  tensor_in_int[tensor_index(m, m, k)] = tensor_in_int[tensor_index(i, j, k)];
                  tensor_output[tensor_index(m, m, k)] = tensor_output[tensor_index(i, j, k)];

                  tensor_in_int[tensor_index(i, j, k)] = data_interchange_in_int[k];
                  tensor_output[tensor_index(i, j, k)] = data_interchange_out_int[k];
                end
              end
            end
          end
        end
      end

      for (int i = m + 1; i < SIZE_I_IN; i++) begin
        data_quotient_int = function_scalar_float_divider(tensor_in_int[tensor_index(i, m, m)], tensor_in_int[tensor_index(m, m, m)]);

        for (int j = 0; j < SIZE_J_IN; j++) begin
          for (int k = 0; k < SIZE_K_IN; k++) begin
            scalar_operation_int                 = function_scalar_float_multiplier(data_quotient_int, tensor_in_int[tensor_index(m, j, k)]);

            tensor_in_int[tensor_index(i, j, k)] = function_scalar_float_adder(1'b1, tensor_in_int[tensor_index(i, j, k)], scalar_operation_int);

            scalar_operation_int                 = function_scalar_float_multiplier(data_quotient_int, tensor_output[tensor_index(m, j, k)]);

            tensor_output[tensor_index(i, j, k)] = function_scalar_float_adder(1'b1, tensor_output[tensor_index(i, j, k)], scalar_operation_int);
          end
        end
      end
    end

    return tensor_output;

  endfunction

  function automatic tensor_buffer function_tensor_product(input logic [CONTROL_SIZE-1:0] SIZE_A_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_A_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_A_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_I_IN,
                                                           input logic [CONTROL_SIZE-1:0] SIZE_B_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_K_IN, input tensor_buffer tensor_a_input, input tensor_buffer tensor_b_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer                 tensor_output;

    // Data Inputs
    for (int i = 0; i < SIZE_A_I_IN; i++) begin
      for (int j = 0; j < SIZE_B_J_IN; j++) begin
        for (int k = 0; k < SIZE_B_K_IN; k++) begin
          tensor_output[tensor_index(i, j, k)] = ZERO_DATA;

          for (int m = 0; m < SIZE_A_J_IN; m++) begin
            scalar_operation_int                 = function_scalar_float_multiplier(tensor_a_input[tensor_index(i, j, m)], tensor_b_input[tensor_index(i, m, k)]);

            tensor_output[tensor_index(i, j, k)] = function_scalar_float_adder(1'b0, scalar_operation_int, tensor_output[tensor_index(i, j, k)]);
          end
        end
      end
    end

    return tensor_output;

  endfunction

  function automatic matrix_buffer function_tensor_matrix_product(input logic [CONTROL_SIZE-1:0] SIZE_A_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_A_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_A_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_B_I_IN,
                                                                  input logic [CONTROL_SIZE-1:0] SIZE_B_J_IN, input tensor_buffer tensor_a_input, input matrix_buffer matrix_b_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_A_I_IN; i++) begin
      for (int j = 0; j < SIZE_A_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = ZERO_DATA;

        for (int m = 0; m < SIZE_A_K_IN; m++) begin
          scalar_operation_int              = function_scalar_float_multiplier(tensor_a_input[tensor_index(i, j, m)], matrix_b_input[matrix_index(i, m)]);

          matrix_output[matrix_index(i, j)] = function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
        end
      end
    end

    return matrix_output;
  endfunction

  function automatic tensor_buffer function_tensor_transpose(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input tensor_buffer tensor_input);
    tensor_buffer tensor_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        for (int k = 0; k < SIZE_K_IN; k++) begin
          tensor_output[tensor_index(i, j, k)] = tensor_input[tensor_index(i, j, k)];
        end
      end
    end

    return tensor_output;

  endfunction

  function automatic logic [DATA_SIZE-1:0] function_scalar_logistic(input logic [DATA_SIZE-1:0] scalar_input);
    logic [DATA_SIZE-1:0] scalar_operation_int;
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_operation_int = function_scalar_exponentiator(scalar_input);

    scalar_operation_int = function_scalar_float_divider(ONE_DATA, scalar_operation_int);

    scalar_operation_int = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

    scalar_output        = function_scalar_float_divider(ONE_DATA, scalar_operation_int);

    return scalar_output;

  endfunction

  function automatic logic [DATA_SIZE-1:0] function_scalar_oneplus(input logic [DATA_SIZE-1:0] scalar_input);
    logic [DATA_SIZE-1:0] scalar_operation_int;
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_operation_int = function_scalar_exponentiator(scalar_input);

    scalar_operation_int = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

    scalar_operation_int = function_scalar_logarithm(scalar_operation_int);

    scalar_output        = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

    return scalar_output;

  endfunction

  function automatic vector_buffer function_vector_logistic(input logic [CONTROL_SIZE-1:0] SIZE_IN, input vector_buffer vector_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer                 vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_IN; i++) begin
      scalar_operation_int = function_scalar_exponentiator(vector_input[i]);

      scalar_operation_int = function_scalar_float_divider(ONE_DATA, scalar_operation_int);

      scalar_operation_int = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

      vector_output[i]     = function_scalar_float_divider(ONE_DATA, scalar_operation_int);
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_oneplus(input logic [CONTROL_SIZE-1:0] SIZE_IN, input vector_buffer vector_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer                 vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_IN; i++) begin
      scalar_operation_int = function_scalar_exponentiator(vector_input[i]);

      scalar_operation_int = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

      scalar_operation_int = function_scalar_logarithm(scalar_operation_int);

      vector_output[i]     = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);
    end

    return vector_output;

  endfunction

  function automatic matrix_buffer function_matrix_logistic(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input matrix_buffer matrix_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        scalar_operation_int              = function_scalar_exponentiator(matrix_input[matrix_index(i, j)]);

        scalar_operation_int              = function_scalar_float_divider(ONE_DATA, scalar_operation_int);

        scalar_operation_int              = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

        matrix_output[matrix_index(i, j)] = function_scalar_float_divider(ONE_DATA, scalar_operation_int);
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_matrix_oneplus(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input matrix_buffer matrix_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        scalar_operation_int              = function_scalar_exponentiator(matrix_input[matrix_index(i, j)]);

        scalar_operation_int              = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

        scalar_operation_int              = function_scalar_logarithm(scalar_operation_int);

        matrix_output[matrix_index(i, j)] = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);
      end
    end

    return matrix_output;

  endfunction

  function automatic vector_buffer function_vector_differentiation(input logic [CONTROL_SIZE-1:0] SIZE_IN, input logic [DATA_SIZE-1:0] LENGTH_IN, input vector_buffer vector_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer                 vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_IN; i++) begin
      if (i == 0) begin
        vector_output[i] = ZERO_DATA;
      end else begin
        scalar_operation_int = function_scalar_float_adder(1'b1, vector_input[i], vector_input[i-1]);

        vector_output[i]     = function_scalar_float_divider(scalar_operation_int, LENGTH_IN);
      end
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_integration(input logic [CONTROL_SIZE-1:0] SIZE_IN, input logic [DATA_SIZE-1:0] LENGTH_IN, input vector_buffer vector_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer                 vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_IN; i++) begin
      vector_output[i]     = ZERO_DATA;

      scalar_operation_int = function_scalar_float_multiplier(vector_input[i], LENGTH_IN);

      vector_output[i]     = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_softmax(input logic [CONTROL_SIZE-1:0] SIZE_IN, input vector_buffer vector_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    logic         [DATA_SIZE-1:0] data_summation_int;
    vector_buffer                 vector_output;

    // Data Inputs
    data_summation_int = ZERO_DATA;

    for (int i = 0; i < SIZE_IN; i++) begin
      scalar_operation_int = function_scalar_exponentiator(vector_input[i]);

      data_summation_int   = function_scalar_float_adder(1'b0, scalar_operation_int, data_summation_int);

      vector_output[i]     = function_scalar_float_divider(scalar_operation_int, data_summation_int);
    end

    return vector_output;

  endfunction

  function automatic matrix_buffer function_matrix_differentiation(input logic CONTROL, input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input logic [DATA_SIZE-1:0] LENGTH_I_IN, input logic [DATA_SIZE-1:0] LENGTH_J_IN,
                                                                   input matrix_buffer matrix_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        if (CONTROL == 1'b0) begin
          if (i == 0) begin
            matrix_output[matrix_index(i, j)] = ZERO_DATA;
          end else begin
            scalar_operation_int              = function_scalar_float_adder(1'b1, matrix_input[matrix_index(i, j)], matrix_input[matrix_index(i-1, j)]);

            matrix_output[matrix_index(i, j)] = function_scalar_float_divider(scalar_operation_int, LENGTH_I_IN);
          end
        end else if (CONTROL == 1'b1) begin
          if (j == 0) begin
            matrix_output[matrix_index(i, j)] = ZERO_DATA;
          end else begin
            scalar_operation_int              = function_scalar_float_adder(1'b1, matrix_input[matrix_index(i, j)], matrix_input[matrix_index(i, j-1)]);

            matrix_output[matrix_index(i, j)] = function_scalar_float_divider(scalar_operation_int, LENGTH_J_IN);
          end
        end
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_matrix_integration(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input logic [DATA_SIZE-1:0] LENGTH_IN, input matrix_buffer matrix_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = ZERO_DATA;

        scalar_operation_int              = function_scalar_float_multiplier(matrix_input[matrix_index(i, j)], LENGTH_IN);

        matrix_output[matrix_index(i, j)] = function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_matrix_softmax(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input matrix_buffer matrix_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    logic         [DATA_SIZE-1:0] data_summation_int;
    matrix_buffer                 matrix_output;

    // Data Inputs
    data_summation_int = ZERO_DATA;

    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        scalar_operation_int              = function_scalar_exponentiator(matrix_input[matrix_index(i, j)]);

        data_summation_int                = function_scalar_float_adder(1'b0, scalar_operation_int, data_summation_int);

        matrix_output[matrix_index(i, j)] = function_scalar_float_divider(scalar_operation_int, data_summation_int);
      end
    end

    return matrix_output;

  endfunction

  function automatic tensor_buffer function_tensor_differentiation(input logic [1:0] CONTROL, input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN,
                                                                   input logic [DATA_SIZE-1:0] LENGTH_I_IN, input logic [DATA_SIZE-1:0] LENGTH_J_IN, input logic [DATA_SIZE-1:0] LENGTH_K_IN, input tensor_buffer tensor_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer                 tensor_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        for (int k = 0; k < SIZE_K_IN; k++) begin
          if (CONTROL == 2'b01) begin
            if (i == 0) begin
              tensor_output[tensor_index(i, j, k)] = ZERO_DATA;
            end else begin
              scalar_operation_int                 = function_scalar_float_adder(1'b1, tensor_input[tensor_index(i, j, k)], tensor_input[tensor_index(i-1, j, k)]);

              tensor_output[tensor_index(i, j, k)] = function_scalar_float_divider(scalar_operation_int, LENGTH_I_IN);
            end
          end else if (CONTROL == 2'b10) begin
            if (j == 0) begin
              tensor_output[tensor_index(i, j, k)] = ZERO_DATA;
            end else begin
              scalar_operation_int                 = function_scalar_float_adder(1'b1, tensor_input[tensor_index(i, j, k)], tensor_input[tensor_index(i, j-1, k)]);

              tensor_output[tensor_index(i, j, k)] = function_scalar_float_divider(scalar_operation_int, LENGTH_J_IN);
            end
          end else if (CONTROL == 2'b11) begin
            if (k == 0) begin
              tensor_output[tensor_index(i, j, k)] = ZERO_DATA;
            end else begin
              scalar_operation_int                 = function_scalar_float_adder(1'b1, tensor_input[tensor_index(i, j, k)], tensor_input[tensor_index(i, j, k-1)]);

              tensor_output[tensor_index(i, j, k)] = function_scalar_float_divider(scalar_operation_int, LENGTH_K_IN);
            end
          end
        end
      end
    end

    return tensor_output;

  endfunction

  function automatic tensor_buffer function_tensor_integration(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [DATA_SIZE-1:0] LENGTH_IN,
                                                               input tensor_buffer tensor_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer                 tensor_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        for (int k = 0; k < SIZE_K_IN; k++) begin
          tensor_output[tensor_index(i, j, k)] = ZERO_DATA;

          scalar_operation_int                 = function_scalar_float_multiplier(tensor_input[tensor_index(i, j, k)], LENGTH_IN);

          tensor_output[tensor_index(i, j, k)] = function_scalar_float_adder(1'b0, scalar_operation_int, tensor_output[tensor_index(i, j, k)]);
        end
      end
    end

    return tensor_output;

  endfunction

  function automatic tensor_buffer function_tensor_softmax(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input tensor_buffer tensor_input);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    logic         [DATA_SIZE-1:0] data_summation_int;
    tensor_buffer                 tensor_output;

    // Data Inputs
    data_summation_int = ZERO_DATA;

    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        for (int k = 0; k < SIZE_K_IN; k++) begin
          scalar_operation_int                 = function_scalar_exponentiator(tensor_input[tensor_index(i, j, k)]);

          data_summation_int                   = function_scalar_float_adder(1'b0, scalar_operation_int, data_summation_int);

          tensor_output[tensor_index(i, j, k)] = function_scalar_float_divider(scalar_operation_int, data_summation_int);
        end
      end
    end

    return tensor_output;

  endfunction

  function automatic logic [DATA_SIZE-1:0] function_scalar_cosh(input logic [DATA_SIZE-1:0] scalar_input);
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($cosh(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  function automatic logic [DATA_SIZE-1:0] function_scalar_exponentiator(input logic [DATA_SIZE-1:0] scalar_input);
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($exp(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  function automatic logic [DATA_SIZE-1:0] function_scalar_sqrt(input logic [DATA_SIZE-1:0] scalar_input);
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($sqrt(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  function automatic logic [DATA_SIZE-1:0] function_scalar_power(input logic [DATA_SIZE-1:0] scalar_a_input, input logic [DATA_SIZE-1:0] scalar_b_input);
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits(float_to_real(scalar_a_input) ** float_to_real(scalar_b_input));

    return scalar_output;

  endfunction

  function automatic logic [DATA_SIZE-1:0] function_scalar_logarithm(input logic [DATA_SIZE-1:0] scalar_input);
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($ln(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  function automatic logic [DATA_SIZE-1:0] function_scalar_sinh(input logic [DATA_SIZE-1:0] scalar_input);
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($sinh(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  function automatic logic [DATA_SIZE-1:0] function_scalar_tanh(input logic [DATA_SIZE-1:0] scalar_input);
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($tanh(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  function automatic vector_buffer function_vector_cosh(input logic [CONTROL_SIZE-1:0] SIZE_IN, input vector_buffer vector_input);
    vector_buffer vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_IN; i++) begin
      vector_output[i] = $realtobits($cosh(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_exponentiator(input logic [CONTROL_SIZE-1:0] SIZE_IN, input vector_buffer vector_input);
    vector_buffer vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_IN; i++) begin
      vector_output[i] = $realtobits($exp(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_sqrt(input logic [CONTROL_SIZE-1:0] SIZE_IN, input vector_buffer vector_input);
    vector_buffer vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_IN; i++) begin
      vector_output[i] = $realtobits($sqrt(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_power(input logic [CONTROL_SIZE-1:0] SIZE_IN, input vector_buffer vector_a_input, input vector_buffer vector_b_input);
    vector_buffer vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_IN; i++) begin
      vector_output[i] = $realtobits(float_to_real(vector_a_input[i]) ** float_to_real(vector_b_input[i]));
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_logarithm(input logic [CONTROL_SIZE-1:0] SIZE_IN, input vector_buffer vector_input);
    vector_buffer vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_IN; i++) begin
      vector_output[i] = $realtobits($ln(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_sinh(input logic [CONTROL_SIZE-1:0] SIZE_IN, input vector_buffer vector_input);
    vector_buffer vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_IN; i++) begin
      vector_output[i] = $realtobits($sinh(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_vector_tanh(input logic [CONTROL_SIZE-1:0] SIZE_IN, input vector_buffer vector_input);
    vector_buffer vector_output;

    // Data Inputs
    for (int i = 0; i < SIZE_IN; i++) begin
      vector_output[i] = $realtobits($tanh(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  function automatic matrix_buffer function_matrix_cosh(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input matrix_buffer matrix_input);
    matrix_buffer matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($cosh(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_matrix_exponentiator(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input matrix_buffer matrix_input);
    matrix_buffer matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($exp(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_matrix_sqrt(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input matrix_buffer matrix_input);
    matrix_buffer matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($sqrt(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_matrix_power(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input matrix_buffer matrix_a_input, input matrix_buffer matrix_b_input);
    matrix_buffer matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits(float_to_real(matrix_a_input[matrix_index(i, j)]) ** float_to_real(matrix_b_input[matrix_index(i, j)]));
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_matrix_logarithm(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input matrix_buffer matrix_input);
    matrix_buffer matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($ln(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_matrix_sinh(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input matrix_buffer matrix_input);
    matrix_buffer matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($sinh(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_matrix_tanh(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input matrix_buffer matrix_input);
    matrix_buffer matrix_output;

    // Data Inputs
    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($tanh(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  function automatic logic [DATA_SIZE-1:0] function_model_scalar_mean(input logic [DATA_SIZE-1:0] LENGTH_IN, input vector_buffer scalar_input);
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = ZERO_DATA;

    for (int m = 0; m < LENGTH_IN; m++) begin
      scalar_output = function_scalar_float_adder(1'b0, scalar_output, scalar_input[m]);
    end

    scalar_output = function_scalar_float_divider(scalar_output, LENGTH_IN);

    return scalar_output;

  endfunction

  function automatic logic [DATA_SIZE-1:0] function_model_scalar_deviation(input logic [DATA_SIZE-1:0] LENGTH_IN, input vector_buffer scalar_input, input logic [DATA_SIZE-1:0] scalar_mean);
    logic [DATA_SIZE-1:0] scalar_operation_int;
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = ZERO_DATA;

    for (int m = 0; m < LENGTH_IN; m++) begin
      scalar_output        = function_scalar_float_adder(1'b0, scalar_output, scalar_input[m]);

      scalar_operation_int = function_scalar_power(scalar_mean, TWO_DATA);

      scalar_output        = function_scalar_float_adder(1'b1, scalar_output, scalar_operation_int);
    end

    scalar_output = function_scalar_float_divider(scalar_output, LENGTH_IN);

    scalar_output = function_scalar_sqrt(scalar_output);

    return scalar_output;

  endfunction

  function automatic vector_buffer function_model_vector_mean(input logic [CONTROL_SIZE-1:0] SIZE_IN, input logic [DATA_SIZE-1:0] LENGTH_IN, input matrix_buffer vector_input);
    vector_buffer vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < SIZE_IN; i++) begin
      for (int m = 0; m < LENGTH_IN; m++) begin
        vector_output[i] = function_scalar_float_adder(1'b0, vector_output[i], vector_input[matrix_index(i, m)]);
      end
    end

    for (int i = 0; i < SIZE_IN; i++) begin
      vector_output[i] = function_scalar_float_divider(vector_output[i], LENGTH_IN);
    end

    return vector_output;

  endfunction

  function automatic vector_buffer function_model_vector_deviation(input logic [CONTROL_SIZE-1:0] SIZE_IN, input logic [DATA_SIZE-1:0] LENGTH_IN, input matrix_buffer vector_input, input vector_buffer vector_mean);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer                 vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < SIZE_IN; i++) begin
      for (int m = 0; m < LENGTH_IN; m++) begin
        vector_output[i]     = function_scalar_float_adder(1'b0, vector_output[i], vector_input[matrix_index(i, m)]);

        scalar_operation_int = function_scalar_power(vector_mean[i], TWO_DATA);

        vector_output[i]     = function_scalar_float_adder(1'b1, vector_output[i], scalar_operation_int);
      end
    end

    for (int i = 0; i < SIZE_IN; i++) begin
      vector_output[i] = function_scalar_float_divider(vector_output[i], LENGTH_IN);
    end

    vector_output = function_vector_sqrt(SIZE_IN, vector_output);

    return vector_output;

  endfunction

  function automatic matrix_buffer function_model_matrix_mean(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input logic [DATA_SIZE-1:0] LENGTH_IN, input tensor_buffer matrix_input);
    matrix_buffer matrix_output;

    // Data Inputs
    matrix_output = '0;

    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        for (int m = 0; m < LENGTH_IN; m++) begin
          matrix_output[matrix_index(i, j)] = function_scalar_float_adder(1'b0, matrix_output[matrix_index(i, j)], matrix_input[tensor_index(i, j, m)]);
        end
      end
    end

    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = function_scalar_float_divider(matrix_output[matrix_index(i, j)], LENGTH_IN);
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer function_model_matrix_deviation(input logic [CONTROL_SIZE-1:0] SIZE_I_IN, input logic [CONTROL_SIZE-1:0] SIZE_J_IN, input logic [DATA_SIZE-1:0] LENGTH_IN, input tensor_buffer matrix_input,
                                                                   input matrix_buffer matrix_mean);
    logic         [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer                 matrix_output;

    // Data Inputs
    matrix_output = '0;

    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        for (int m = 0; m < LENGTH_IN; m++) begin
          matrix_output[matrix_index(i, j)] = function_scalar_float_adder(1'b0, matrix_output[matrix_index(i, j)], matrix_input[tensor_index(i, j, m)]);

          scalar_operation_int              = function_scalar_power(matrix_mean[matrix_index(i, j)], TWO_DATA);

          matrix_output[matrix_index(i, j)] = function_scalar_float_adder(1'b1, matrix_output[matrix_index(i, j)], scalar_operation_int);
        end
      end
    end

    for (int i = 0; i < SIZE_I_IN; i++) begin
      for (int j = 0; j < SIZE_J_IN; j++) begin
        matrix_output[matrix_index(i, j)] = function_scalar_float_divider(matrix_output[matrix_index(i, j)], LENGTH_IN);
      end
    end

    matrix_output = function_matrix_sqrt(SIZE_I_IN, SIZE_J_IN, matrix_output);

    return matrix_output;

  endfunction

endpackage
