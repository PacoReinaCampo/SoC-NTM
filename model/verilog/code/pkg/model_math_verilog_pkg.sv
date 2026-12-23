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

// Share math declarations across the design units.
package model_math_verilog_pkg;

  import model_arithmetic_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Data representation for augmented vector buffer.
  typedef logic [2*CONTROL_SIZE-1:0][DATA_SIZE-1:0] augmented_vector_buffer_t;
  // Data representation for augmented matrix buffer.
  typedef logic [2*CONTROL_SIZE*CONTROL_SIZE-1:0][DATA_SIZE-1:0] augmented_matrix_buffer_t;

  function automatic int augmented_index(input int i,  // Index along the I dimension.
                                         input int j);
    return 2 * CONTROL_SIZE * i + j;
  endfunction

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  // Compute the scalar summation.
  function automatic logic [DATA_SIZE-1:0] function_scalar_summation(
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of input elements.
    input vector_buffer_t scalar_input);
    // Scalar result returned by the calculation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = ZERO_DATA;

    for (int t = 0; t < length_in; t++) begin
      scalar_output = function_scalar_float_adder(1'b0, scalar_output, scalar_input[t]);
    end

    return scalar_output;

  endfunction

  // Compute the dot product.
  function automatic vector_buffer_t function_dot_product(
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of input elements.
    input vector_buffer_t vector_a_input,  // Operand A in vector storage.
    input vector_buffer_t vector_b_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < length_in; i++) begin
      scalar_operation_int = function_scalar_float_multiplier(vector_a_input[i], vector_b_input[i]);

      vector_output[i] = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
    end

    return vector_output;

  endfunction

  // Compute the vector convolution.
  function automatic vector_buffer_t function_vector_convolution(
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of input elements.
    input vector_buffer_t vector_a_input,  // Operand A in vector storage.
    input vector_buffer_t vector_b_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    for (int i = 0; i < length_in; i++) begin
      // Clear the destination element to the encoded zero.
      vector_output[i] = ZERO_DATA;

      for (int m = 0; m <= i; m++) begin
        scalar_operation_int = function_scalar_float_multiplier(vector_a_input[m], vector_b_input[i-m]);

        vector_output[i] = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
      end
    end

    return vector_output;

  endfunction

  // Compute the vector cosine similarity.
  function automatic vector_buffer_t function_vector_cosine_similarity(
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of input elements.
    input vector_buffer_t vector_a_input,  // Operand A in vector storage.
    input vector_buffer_t vector_b_input);
    // Working values for dot.
    logic           [DATA_SIZE-1:0] dot;
    logic           [DATA_SIZE-1:0] norm_a;
    logic           [DATA_SIZE-1:0] norm_b;
    logic           [DATA_SIZE-1:0] denominator;
    vector_buffer_t                 vector_output;

    // Prefix results support streaming. Empty memory rows have zero similarity.
    dot           = ZERO_DATA;
    norm_a        = ZERO_DATA;
    norm_b        = ZERO_DATA;
    vector_output = '0;
    for (int i = 0; i < length_in; i++) begin
      dot =
        function_scalar_float_adder(1'b0, dot, function_scalar_float_multiplier(vector_a_input[i], vector_b_input[i]));
      norm_a = function_scalar_float_adder(1'b0, norm_a,
                                           function_scalar_float_multiplier(vector_a_input[i], vector_a_input[i]));
      norm_b = function_scalar_float_adder(1'b0, norm_b,
                                           function_scalar_float_multiplier(vector_b_input[i], vector_b_input[i]));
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

  // Compute the vector module.
  function automatic vector_buffer_t function_vector_module(
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of input elements.
    input vector_buffer_t vector_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < length_in; i++) begin
      scalar_operation_int = function_scalar_float_multiplier(vector_input[i], vector_input[i]);

      vector_output[i] = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
    end

    for (int i = 0; i < length_in; i++) begin
      // Take the square root of the accumulated term.
      vector_output[i] = function_scalar_sqrt(vector_output[i]);
    end

    return vector_output;

  endfunction

  // Compute the vector multiplication.
  function automatic vector_buffer_t function_vector_multiplication(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of input elements.
    input matrix_buffer_t vector_input);
    // Buffer for the resulting vector elements.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      // Initialize the current element to the encoded unit value.
      vector_output[i] = ONE_DATA;
    end

    for (int i = 0; i < size_in; i++) begin
      for (int t = 0; t < length_in; t++) begin
        vector_output[i] = function_scalar_float_multiplier(vector_output[i], vector_input[matrix_index(i, t)]);
      end
    end

    return vector_output;

  endfunction

  // Compute the vector summation.
  function automatic vector_buffer_t function_vector_summation(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of input elements.
    input matrix_buffer_t vector_input);
    // Buffer for the resulting vector elements.
    vector_buffer_t vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < size_in; i++) begin
      for (int t = 0; t < length_in; t++) begin
        vector_output[i] = function_scalar_float_adder(1'b0, vector_output[i], vector_input[matrix_index(i, t)]);
      end
    end

    return vector_output;
  endfunction

  // Compute the matrix convolution.
  function automatic matrix_buffer_t function_matrix_convolution(

    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Extent along A_I for this call.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Extent along A_J for this call.
    input logic [CONTROL_SIZE-1:0] size_b_i_in,  // Extent along B_I for this call.
    input logic [CONTROL_SIZE-1:0] size_b_j_in,  // Extent along B_J for this call.
    input matrix_buffer_t matrix_a_input,  // Operand A in matrix storage.
    input matrix_buffer_t matrix_b_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      for (int j = 0; j < size_b_j_in; j++) begin
        // Clear the destination element to the encoded zero.
        matrix_output[matrix_index(i, j)] = ZERO_DATA;

        for (int m = 0; m <= i; m++) begin
          for (int n = 0; n <= j; n++) begin
            scalar_operation_int = function_scalar_float_multiplier(matrix_a_input[matrix_index(m, n)],
                                                                    matrix_b_input[matrix_index(i-m, j-n)]);

            matrix_output[matrix_index(i, j)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
          end
        end
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix vector convolution.
  function automatic vector_buffer_t function_matrix_vector_convolution(

    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Extent along A_I for this call.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Extent along A_J for this call.
    input logic [CONTROL_SIZE-1:0] size_b_in,  // Extent along B for this call.
    input matrix_buffer_t matrix_a_input,  // Operand A in matrix storage.
    input vector_buffer_t vector_b_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      // Clear the destination element to the encoded zero.
      vector_output[i] = ZERO_DATA;

      for (int j = 0; j < size_a_j_in; j++) begin
        for (int m = 0; m <= i; m++) begin
          for (int n = 0; n <= j; n++) begin
            scalar_operation_int =
              function_scalar_float_multiplier(matrix_a_input[matrix_index(m, n)], vector_b_input[j-n]);

            vector_output[i] = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
          end
        end
      end
    end

    return vector_output;

  endfunction

  // Compute the matrix inverse.
  function automatic matrix_buffer_t function_matrix_inverse(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_input);
    // Working values for n.
    integer                                   n;
    matrix_buffer_t                           matrix_output;
    augmented_vector_buffer_t                 vector_in_int;
    augmented_matrix_buffer_t                 matrix_in_int;
    logic                     [DATA_SIZE-1:0] scalar_ratio_int;
    logic                     [DATA_SIZE-1:0] scalar_sum_int;

    if (size_i_in != size_j_in) return 'x;

    // Augmenting Identity Matrix of Order SIZE_IN
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_in_int[augmented_index(i, j)] = matrix_input[matrix_index(i, j)];

        if (i == j) begin
          // Initialize the current element to the encoded unit value.
          matrix_in_int[augmented_index(i, j+size_j_in)] = ONE_DATA;
        end else begin
          // Clear the destination element to the encoded zero.
          matrix_in_int[augmented_index(i, j+size_j_in)] = ZERO_DATA;
        end
      end
    end

    for (int i = 0; i < size_i_in; i++) begin
      // Search the reduced matrix. A singular matrix has no inverse.
      n = i;
      while (n < size_i_in && (matrix_in_int[augmented_index(
        n, i
      )] << 1) == ZERO_DATA) begin
        n = n + 1;
      end
      if (n == size_i_in) return 'x;
      if (n != i) begin
        for (int j = 0; j < 2 * size_j_in; j++) begin
          vector_in_int[j]                     = matrix_in_int[augmented_index(i, j)];
          matrix_in_int[augmented_index(i, j)] = matrix_in_int[augmented_index(n, j)];
          matrix_in_int[augmented_index(n, j)] = vector_in_int[j];
        end
      end

      // Applying Gauss Jordan Elimination
      for (int j = 0; j < size_j_in; j++) begin
        if (i != j) begin
          scalar_ratio_int =
            function_scalar_float_divider(matrix_in_int[augmented_index(j, i)], matrix_in_int[augmented_index(i, i)]);

          for (int m = 0; m < 2 * size_j_in; m++) begin
            scalar_sum_int = function_scalar_float_multiplier(scalar_ratio_int, matrix_in_int[augmented_index(i, m)]);

            matrix_in_int[augmented_index(j, m)] =
              function_scalar_float_adder(1'b1, matrix_in_int[augmented_index(j, m)], scalar_sum_int);
          end
        end
      end
    end

    // Row Operation to Make Principal Diagonal to 1
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = size_j_in; j < 2 * size_j_in; j++) begin
        matrix_in_int[augmented_index(i, j)] =  // Scale the row by the diagonal element.
          function_scalar_float_divider(matrix_in_int[augmented_index(i, j)], matrix_in_int[augmented_index(i, i)]);
      end
    end

    // Output
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = matrix_in_int[augmented_index(i, j+size_j_in)];
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix multiplication.
  function automatic matrix_buffer_t function_matrix_multiplication(

    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of input elements.
    input tensor_buffer_t matrix_input);
    // Buffer for the resulting matrix elements.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        // Initialize the current element to the encoded unit value.
        matrix_output[matrix_index(i, j)] = ONE_DATA;
      end
    end

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int t = 0; t < length_in; t++) begin
          matrix_output[matrix_index(i, j)] =  // Form the product term in floating-point arithmetic.
            function_scalar_float_multiplier(matrix_output[matrix_index(i, j)], matrix_input[tensor_index(i, j, t)]);
        end
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix product.
  function automatic matrix_buffer_t function_matrix_product(

    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Extent along A_I for this call.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Extent along A_J for this call.
    input logic [CONTROL_SIZE-1:0] size_b_i_in,  // Extent along B_I for this call.
    input logic [CONTROL_SIZE-1:0] size_b_j_in,  // Extent along B_J for this call.
    input matrix_buffer_t matrix_a_input,  // Operand A in matrix storage.
    input matrix_buffer_t matrix_b_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      for (int j = 0; j < size_b_j_in; j++) begin
        // Clear the destination element to the encoded zero.
        matrix_output[matrix_index(i, j)] = ZERO_DATA;

        for (int m = 0; m < size_a_j_in; m++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(matrix_a_input[matrix_index(i, m)], matrix_b_input[matrix_index(m, j)]);

          matrix_output[matrix_index(i, j)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
        end
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix vector product.
  function automatic vector_buffer_t function_matrix_vector_product(

    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Extent along A_I for this call.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Extent along A_J for this call.
    input logic [CONTROL_SIZE-1:0] size_b_in,  // Extent along B for this call.
    input matrix_buffer_t matrix_a_input,  // Operand A in matrix storage.
    input vector_buffer_t vector_b_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      // Clear the destination element to the encoded zero.
      vector_output[i] = ZERO_DATA;

      for (int m = 0; m < size_a_j_in; m++) begin
        scalar_operation_int = function_scalar_float_multiplier(matrix_a_input[matrix_index(i, m)], vector_b_input[m]);

        vector_output[i] = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
      end
    end

    return vector_output;

  endfunction

  // Compute the transpose vector product.
  function automatic matrix_buffer_t function_transpose_vector_product(

    input logic [CONTROL_SIZE-1:0] size_a_in,  // Extent along A for this call.
    input logic [CONTROL_SIZE-1:0] size_b_in,  // Extent along B for this call.
    input vector_buffer_t vector_a_input,  // Operand A in vector storage.
    input vector_buffer_t vector_b_input);
    // Buffer for the resulting matrix elements.
    matrix_buffer_t matrix_output;

    // Outer product, one multiplication per output element.
    for (int i = 0; i < size_a_in; i++) begin
      for (int j = 0; j < size_b_in; j++) begin
        matrix_output[matrix_index(i, j)] = function_scalar_float_multiplier(vector_a_input[i], vector_b_input[j]);
      end
    end

    return matrix_output;
  endfunction

  // Compute the matrix summation.
  function automatic matrix_buffer_t function_matrix_summation(

    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of input elements.
    input tensor_buffer_t matrix_input);
    // Buffer for the resulting matrix elements.
    matrix_buffer_t matrix_output;

    // Data Inputs
    matrix_output = '0;

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int t = 0; t < length_in; t++) begin
          matrix_output[matrix_index(i, j)] =
            function_scalar_float_adder(1'b0, matrix_output[matrix_index(i, j)], matrix_input[tensor_index(i, j, t)]);
        end
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix transpose.
  function automatic matrix_buffer_t function_matrix_transpose(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_input);
    // Buffer for the resulting matrix elements.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = matrix_input[matrix_index(j, i)];
      end
    end

    return matrix_output;

  endfunction

  // Compute the tensor convolution.
  function automatic tensor_buffer_t function_tensor_convolution(

    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Extent along A_I for this call.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Extent along A_J for this call.
    input logic [CONTROL_SIZE-1:0] size_a_k_in,  // Extent along A_K for this call.
    input logic [CONTROL_SIZE-1:0] size_b_i_in,  // Extent along B_I for this call.
    input logic [CONTROL_SIZE-1:0] size_b_j_in,  // Extent along B_J for this call.
    input logic [CONTROL_SIZE-1:0] size_b_k_in,  // Extent along B_K for this call.
    input tensor_buffer_t tensor_a_input,  // Operand A in tensor storage.
    input tensor_buffer_t tensor_b_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer_t                 tensor_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      for (int j = 0; j < size_b_j_in; j++) begin
        for (int k = 0; k < size_b_k_in; k++) begin
          // Clear the destination element to the encoded zero.
          tensor_output[tensor_index(i, j, k)] = ZERO_DATA;

          for (int m = 0; m <= i; m++) begin
            for (int n = 0; n <= j; n++) begin
              for (int p = 0; p <= k; p++) begin
                scalar_operation_int = function_scalar_float_multiplier(tensor_a_input[tensor_index(m, n, p)],
                                                                        tensor_b_input[tensor_index(i-m, j-n, k-p)]);

                tensor_output[tensor_index(i, j, k)] =
                  function_scalar_float_adder(1'b0, scalar_operation_int, tensor_output[tensor_index(i, j, k)]);
              end
            end
          end
        end
      end
    end

    return tensor_output;

  endfunction

  // Compute the tensor matrix convolution.
  function automatic matrix_buffer_t function_tensor_matrix_convolution(

    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Extent along A_I for this call.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Extent along A_J for this call.
    input logic [CONTROL_SIZE-1:0] size_a_k_in,  // Extent along A_K for this call.
    input logic [CONTROL_SIZE-1:0] size_b_i_in,  // Extent along B_I for this call.
    input logic [CONTROL_SIZE-1:0] size_b_j_in,  // Extent along B_J for this call.
    input tensor_buffer_t tensor_a_input,  // Operand A in tensor storage.
    input matrix_buffer_t matrix_b_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      for (int j = 0; j < size_b_j_in; j++) begin
        // Clear the destination element to the encoded zero.
        matrix_output[matrix_index(i, j)] = ZERO_DATA;

        for (int k = 0; k < size_a_k_in; k++) begin
          for (int m = 0; m <= i; m++) begin
            for (int n = 0; n <= j; n++) begin
              for (int p = 0; p <= k; p++) begin
                scalar_operation_int = function_scalar_float_multiplier(tensor_a_input[tensor_index(m, n, p)],
                                                                        matrix_b_input[matrix_index(i-m, j-n)]);

                matrix_output[matrix_index(i, j)] =
                  function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
              end
            end
          end
        end
      end
    end

    return matrix_output;

  endfunction

  // Compute the tensor inverse.
  function automatic tensor_buffer_t function_tensor_inverse(

    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input tensor_buffer_t tensor_input);
    // Buffer for the resulting tensor elements.
    tensor_buffer_t                 tensor_output;
    tensor_buffer_t                 tensor_in_int;
    vector_buffer_t                 data_interchange_in_int;
    vector_buffer_t                 data_interchange_out_int;
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    logic           [DATA_SIZE-1:0] data_quotient_int;

    // Data Inputs
    tensor_in_int = tensor_input;

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          if (i == j && j == k) begin
            // Initialize the current element to the encoded unit value.
            tensor_output[tensor_index(i, j, k)] = ONE_DATA;
          end else begin
            // Clear the destination element to the encoded zero.
            tensor_output[tensor_index(i, j, k)] = ZERO_DATA;
          end
        end
      end
    end

    for (int m = 0; m < size_i_in; m++) begin
      if (tensor_in_int[tensor_index(m, m, m)] == ZERO_DATA) begin
        for (int i = 0; i < size_i_in; i++) begin
          if (tensor_in_int[tensor_index(i, m, m)] != ZERO_DATA) begin
            for (int j = 0; j < size_j_in; j++) begin
              if (tensor_in_int[tensor_index(i, j, m)] != ZERO_DATA) begin
                for (int k = 0; k < size_k_in; k++) begin
                  data_interchange_in_int[k]  = tensor_in_int[tensor_index(m, m, k)];
                  data_interchange_out_int[k] = tensor_output[tensor_index(m, m, k)];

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

      for (int i = m + 1; i < size_i_in; i++) begin
        data_quotient_int =
          function_scalar_float_divider(tensor_in_int[tensor_index(i, m, m)], tensor_in_int[tensor_index(m, m, m)]);

        for (int j = 0; j < size_j_in; j++) begin
          for (int k = 0; k < size_k_in; k++) begin
            scalar_operation_int =
              function_scalar_float_multiplier(data_quotient_int, tensor_in_int[tensor_index(m, j, k)]);

            tensor_in_int[tensor_index(i, j, k)] =
              function_scalar_float_adder(1'b1, tensor_in_int[tensor_index(i, j, k)], scalar_operation_int);

            scalar_operation_int =
              function_scalar_float_multiplier(data_quotient_int, tensor_output[tensor_index(m, j, k)]);

            tensor_output[tensor_index(i, j, k)] =
              function_scalar_float_adder(1'b1, tensor_output[tensor_index(i, j, k)], scalar_operation_int);
          end
        end
      end
    end

    return tensor_output;

  endfunction

  // Compute the tensor product.
  function automatic tensor_buffer_t function_tensor_product(

    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Extent along A_I for this call.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Extent along A_J for this call.
    input logic [CONTROL_SIZE-1:0] size_a_k_in,  // Extent along A_K for this call.
    input logic [CONTROL_SIZE-1:0] size_b_i_in,  // Extent along B_I for this call.
    input logic [CONTROL_SIZE-1:0] size_b_j_in,  // Extent along B_J for this call.
    input logic [CONTROL_SIZE-1:0] size_b_k_in,  // Extent along B_K for this call.
    input tensor_buffer_t tensor_a_input,  // Operand A in tensor storage.
    input tensor_buffer_t tensor_b_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer_t                 tensor_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      for (int j = 0; j < size_b_j_in; j++) begin
        for (int k = 0; k < size_b_k_in; k++) begin
          // Clear the destination element to the encoded zero.
          tensor_output[tensor_index(i, j, k)] = ZERO_DATA;

          for (int m = 0; m < size_a_j_in; m++) begin
            scalar_operation_int = function_scalar_float_multiplier(tensor_a_input[tensor_index(i, j, m)],
                                                                    tensor_b_input[tensor_index(i, m, k)]);

            tensor_output[tensor_index(i, j, k)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, tensor_output[tensor_index(i, j, k)]);
          end
        end
      end
    end

    return tensor_output;

  endfunction

  // Compute the tensor matrix product.
  function automatic matrix_buffer_t function_tensor_matrix_product(

    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Extent along A_I for this call.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Extent along A_J for this call.
    input logic [CONTROL_SIZE-1:0] size_a_k_in,  // Extent along A_K for this call.
    input logic [CONTROL_SIZE-1:0] size_b_i_in,  // Extent along B_I for this call.
    input logic [CONTROL_SIZE-1:0] size_b_j_in,  // Extent along B_J for this call.
    input tensor_buffer_t tensor_a_input,  // Operand A in tensor storage.
    input matrix_buffer_t matrix_b_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      for (int j = 0; j < size_a_j_in; j++) begin
        // Clear the destination element to the encoded zero.
        matrix_output[matrix_index(i, j)] = ZERO_DATA;

        for (int m = 0; m < size_a_k_in; m++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(tensor_a_input[tensor_index(i, j, m)], matrix_b_input[matrix_index(i, m)]);

          matrix_output[matrix_index(i, j)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
        end
      end
    end

    return matrix_output;
  endfunction

  // Compute the tensor transpose.
  function automatic tensor_buffer_t function_tensor_transpose(

    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input tensor_buffer_t tensor_input);
    // Buffer for the resulting tensor elements.
    tensor_buffer_t tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          tensor_output[tensor_index(i, j, k)] = tensor_input[tensor_index(i, j, k)];
        end
      end
    end

    return tensor_output;

  endfunction

  // Compute the scalar logistic.
  function automatic logic [DATA_SIZE-1:0] function_scalar_logistic(
  // Interface value for scalar input.
                                                                    input logic [DATA_SIZE-1:0] scalar_input);
    // Operation selector for the scalar calculation.
    logic [DATA_SIZE-1:0] scalar_operation_int;
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_operation_int = function_scalar_exponentiator(scalar_input);

    scalar_operation_int = function_scalar_float_divider(ONE_DATA, scalar_operation_int);

    scalar_operation_int = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

    scalar_output = function_scalar_float_divider(ONE_DATA, scalar_operation_int);

    return scalar_output;

  endfunction

  // Compute the scalar oneplus.
  function automatic logic [DATA_SIZE-1:0] function_scalar_oneplus(
  // Interface value for scalar input.
                                                                   input logic [DATA_SIZE-1:0] scalar_input);
    // Operation selector for the scalar calculation.
    logic [DATA_SIZE-1:0] scalar_operation_int;
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_operation_int = function_scalar_exponentiator(scalar_input);

    scalar_operation_int = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

    scalar_operation_int = function_scalar_logarithm(scalar_operation_int);

    scalar_output = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

    return scalar_output;

  endfunction

  // Compute the vector logistic.
  function automatic vector_buffer_t function_vector_logistic(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input vector_buffer_t vector_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      scalar_operation_int = function_scalar_exponentiator(vector_input[i]);

      scalar_operation_int = function_scalar_float_divider(ONE_DATA, scalar_operation_int);

      scalar_operation_int = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

      vector_output[i] = function_scalar_float_divider(ONE_DATA, scalar_operation_int);
    end

    return vector_output;

  endfunction

  // Compute the vector oneplus.
  function automatic vector_buffer_t function_vector_oneplus(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input vector_buffer_t vector_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      scalar_operation_int = function_scalar_exponentiator(vector_input[i]);

      scalar_operation_int = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

      scalar_operation_int = function_scalar_logarithm(scalar_operation_int);

      vector_output[i] = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);
    end

    return vector_output;

  endfunction

  // Compute the matrix logistic.
  function automatic matrix_buffer_t function_matrix_logistic(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        scalar_operation_int = function_scalar_exponentiator(matrix_input[matrix_index(i, j)]);

        scalar_operation_int = function_scalar_float_divider(ONE_DATA, scalar_operation_int);

        scalar_operation_int = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

        matrix_output[matrix_index(i, j)] = function_scalar_float_divider(ONE_DATA, scalar_operation_int);
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix oneplus.
  function automatic matrix_buffer_t function_matrix_oneplus(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        scalar_operation_int = function_scalar_exponentiator(matrix_input[matrix_index(i, j)]);

        scalar_operation_int = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);

        scalar_operation_int = function_scalar_logarithm(scalar_operation_int);

        matrix_output[matrix_index(i, j)] = function_scalar_float_adder(1'b0, ONE_DATA, scalar_operation_int);
      end
    end

    return matrix_output;

  endfunction

  // Compute the vector differentiation.
  function automatic vector_buffer_t function_vector_differentiation(

    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input logic [DATA_SIZE-1:0] length_in,  // Number of input elements.
    input vector_buffer_t vector_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      if (i == 0) begin
        // Clear the destination element to the encoded zero.
        vector_output[i] = ZERO_DATA;
      end else begin
        scalar_operation_int = function_scalar_float_adder(1'b1, vector_input[i], vector_input[i-1]);

        vector_output[i] = function_scalar_float_divider(scalar_operation_int, length_in);
      end
    end

    return vector_output;

  endfunction

  // Compute the vector integration.
  function automatic vector_buffer_t function_vector_integration(

    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input logic [DATA_SIZE-1:0] length_in,  // Number of input elements.
    input vector_buffer_t vector_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      // Clear the destination element to the encoded zero.
      vector_output[i] = ZERO_DATA;

      scalar_operation_int = function_scalar_float_multiplier(vector_input[i], length_in);

      vector_output[i] = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
    end

    return vector_output;

  endfunction

  // Compute the vector softmax.
  function automatic vector_buffer_t function_vector_softmax(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input vector_buffer_t vector_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    logic           [DATA_SIZE-1:0] data_summation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    data_summation_int = ZERO_DATA;

    for (int i = 0; i < size_in; i++) begin
      scalar_operation_int = function_scalar_exponentiator(vector_input[i]);

      data_summation_int = function_scalar_float_adder(1'b0, scalar_operation_int, data_summation_int);

      vector_output[i] = function_scalar_float_divider(scalar_operation_int, data_summation_int);
    end

    return vector_output;

  endfunction

  // Compute the matrix differentiation.
  function automatic matrix_buffer_t function_matrix_differentiation(

    input logic control,  // Select the active calculation.
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input logic [DATA_SIZE-1:0] length_i_in,  // Extent along I for this call.
    input logic [DATA_SIZE-1:0] length_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        if (control == 1'b0) begin
          if (i == 0) begin
            // Clear the destination element to the encoded zero.
            matrix_output[matrix_index(i, j)] = ZERO_DATA;
          end else begin
            scalar_operation_int =
              function_scalar_float_adder(1'b1, matrix_input[matrix_index(i, j)], matrix_input[matrix_index(i-1, j)]);

            matrix_output[matrix_index(i, j)] = function_scalar_float_divider(scalar_operation_int, length_i_in);
          end
        end else if (control == 1'b1) begin
          if (j == 0) begin
            // Clear the destination element to the encoded zero.
            matrix_output[matrix_index(i, j)] = ZERO_DATA;
          end else begin
            scalar_operation_int =
              function_scalar_float_adder(1'b1, matrix_input[matrix_index(i, j)], matrix_input[matrix_index(i, j-1)]);

            matrix_output[matrix_index(i, j)] = function_scalar_float_divider(scalar_operation_int, length_j_in);
          end
        end
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix integration.
  function automatic matrix_buffer_t function_matrix_integration(

    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input logic [DATA_SIZE-1:0] length_in,  // Number of input elements.
    input matrix_buffer_t matrix_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        // Clear the destination element to the encoded zero.
        matrix_output[matrix_index(i, j)] = ZERO_DATA;

        scalar_operation_int = function_scalar_float_multiplier(matrix_input[matrix_index(i, j)], length_in);

        matrix_output[matrix_index(i, j)] =
          function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix softmax.
  function automatic matrix_buffer_t function_matrix_softmax(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    logic           [DATA_SIZE-1:0] data_summation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    data_summation_int = ZERO_DATA;

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        scalar_operation_int = function_scalar_exponentiator(matrix_input[matrix_index(i, j)]);

        data_summation_int = function_scalar_float_adder(1'b0, scalar_operation_int, data_summation_int);

        matrix_output[matrix_index(i, j)] = function_scalar_float_divider(scalar_operation_int, data_summation_int);
      end
    end

    return matrix_output;

  endfunction

  // Compute the tensor differentiation.
  function automatic tensor_buffer_t function_tensor_differentiation(

    input logic [1:0] control,  // Select the active calculation.
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input logic [DATA_SIZE-1:0] length_i_in,  // Extent along I for this call.
    input logic [DATA_SIZE-1:0] length_j_in,  // Extent along J for this call.
    input logic [DATA_SIZE-1:0] length_k_in,  // Extent along K for this call.
    input tensor_buffer_t tensor_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer_t                 tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          if (control == 2'b01) begin
            if (i == 0) begin
              // Clear the destination element to the encoded zero.
              tensor_output[tensor_index(i, j, k)] = ZERO_DATA;
            end else begin
              scalar_operation_int = function_scalar_float_adder(1'b1, tensor_input[tensor_index(i, j, k)],
                                                                 tensor_input[tensor_index(i-1, j, k)]);

              tensor_output[tensor_index(i, j, k)] = function_scalar_float_divider(scalar_operation_int, length_i_in);
            end
          end else if (control == 2'b10) begin
            if (j == 0) begin
              // Clear the destination element to the encoded zero.
              tensor_output[tensor_index(i, j, k)] = ZERO_DATA;
            end else begin
              scalar_operation_int = function_scalar_float_adder(1'b1, tensor_input[tensor_index(i, j, k)],
                                                                 tensor_input[tensor_index(i, j-1, k)]);

              tensor_output[tensor_index(i, j, k)] = function_scalar_float_divider(scalar_operation_int, length_j_in);
            end
          end else if (control == 2'b11) begin
            if (k == 0) begin
              // Clear the destination element to the encoded zero.
              tensor_output[tensor_index(i, j, k)] = ZERO_DATA;
            end else begin
              scalar_operation_int = function_scalar_float_adder(1'b1, tensor_input[tensor_index(i, j, k)],
                                                                 tensor_input[tensor_index(i, j, k-1)]);

              tensor_output[tensor_index(i, j, k)] = function_scalar_float_divider(scalar_operation_int, length_k_in);
            end
          end
        end
      end
    end

    return tensor_output;

  endfunction

  // Compute the tensor integration.
  function automatic tensor_buffer_t function_tensor_integration(

    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input logic [DATA_SIZE-1:0] length_in,  // Number of input elements.
    input tensor_buffer_t tensor_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer_t                 tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          // Clear the destination element to the encoded zero.
          tensor_output[tensor_index(i, j, k)] = ZERO_DATA;

          scalar_operation_int = function_scalar_float_multiplier(tensor_input[tensor_index(i, j, k)], length_in);

          tensor_output[tensor_index(i, j, k)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, tensor_output[tensor_index(i, j, k)]);
        end
      end
    end

    return tensor_output;

  endfunction

  // Compute the tensor softmax.
  function automatic tensor_buffer_t function_tensor_softmax(

    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Extent along K for this call.
    input tensor_buffer_t tensor_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    logic           [DATA_SIZE-1:0] data_summation_int;
    tensor_buffer_t                 tensor_output;

    // Data Inputs
    data_summation_int = ZERO_DATA;

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          scalar_operation_int = function_scalar_exponentiator(tensor_input[tensor_index(i, j, k)]);

          data_summation_int = function_scalar_float_adder(1'b0, scalar_operation_int, data_summation_int);

          tensor_output[tensor_index(i, j, k)] =
            function_scalar_float_divider(scalar_operation_int, data_summation_int);
        end
      end
    end

    return tensor_output;

  endfunction

  // Compute the scalar cosh.
  function automatic logic [DATA_SIZE-1:0] function_scalar_cosh(
  // Interface value for scalar input.
                                                                input logic [DATA_SIZE-1:0] scalar_input);
    // Scalar result returned by the calculation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($cosh(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  // Compute the scalar exponentiator.
  function automatic logic [DATA_SIZE-1:0] function_scalar_exponentiator(
  // Interface value for scalar input.
                                                                         input logic [DATA_SIZE-1:0] scalar_input);
    // Scalar result returned by the calculation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($exp(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  // Compute the scalar sqrt.
  function automatic logic [DATA_SIZE-1:0] function_scalar_sqrt(
  // Interface value for scalar input.
                                                                input logic [DATA_SIZE-1:0] scalar_input);
    // Scalar result returned by the calculation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($sqrt(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  // Compute the scalar power.
  function automatic logic [DATA_SIZE-1:0] function_scalar_power(
    input logic [DATA_SIZE-1:0] scalar_a_input,  // Operand A in scalar storage.
    input logic [DATA_SIZE-1:0] scalar_b_input);
    // Scalar result returned by the calculation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits(float_to_real(scalar_a_input) ** float_to_real(scalar_b_input));

    return scalar_output;

  endfunction

  // Compute the scalar logarithm.
  function automatic logic [DATA_SIZE-1:0] function_scalar_logarithm(
  // Interface value for scalar input.
                                                                     input logic [DATA_SIZE-1:0] scalar_input);
    // Scalar result returned by the calculation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($ln(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  // Compute the scalar sinh.
  function automatic logic [DATA_SIZE-1:0] function_scalar_sinh(
  // Interface value for scalar input.
                                                                input logic [DATA_SIZE-1:0] scalar_input);
    // Scalar result returned by the calculation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($sinh(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  // Compute the scalar tanh.
  function automatic logic [DATA_SIZE-1:0] function_scalar_tanh(
  // Interface value for scalar input.
                                                                input logic [DATA_SIZE-1:0] scalar_input);
    // Scalar result returned by the calculation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($tanh(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  // Compute the vector cosh.
  function automatic vector_buffer_t function_vector_cosh(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input vector_buffer_t vector_input);
    // Buffer for the resulting vector elements.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits($cosh(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  // Compute the vector exponentiator.
  function automatic vector_buffer_t function_vector_exponentiator(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input vector_buffer_t vector_input);
    // Buffer for the resulting vector elements.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits($exp(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  // Compute the vector sqrt.
  function automatic vector_buffer_t function_vector_sqrt(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input vector_buffer_t vector_input);
    // Buffer for the resulting vector elements.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits($sqrt(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  // Compute the vector power.
  function automatic vector_buffer_t function_vector_power(

    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input vector_buffer_t vector_a_input,  // Operand A in vector storage.
    input vector_buffer_t vector_b_input);
    // Buffer for the resulting vector elements.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits(float_to_real(vector_a_input[i]) ** float_to_real(vector_b_input[i]));
    end

    return vector_output;

  endfunction

  // Compute the vector logarithm.
  function automatic vector_buffer_t function_vector_logarithm(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input vector_buffer_t vector_input);
    // Buffer for the resulting vector elements.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits($ln(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  // Compute the vector sinh.
  function automatic vector_buffer_t function_vector_sinh(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input vector_buffer_t vector_input);
    // Buffer for the resulting vector elements.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits($sinh(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  // Compute the vector tanh.
  function automatic vector_buffer_t function_vector_tanh(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input vector_buffer_t vector_input);
    // Buffer for the resulting vector elements.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits($tanh(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  // Compute the matrix cosh.
  function automatic matrix_buffer_t function_matrix_cosh(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_input);
    // Buffer for the resulting matrix elements.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($cosh(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix exponentiator.
  function automatic matrix_buffer_t function_matrix_exponentiator(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_input);
    // Buffer for the resulting matrix elements.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($exp(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix sqrt.
  function automatic matrix_buffer_t function_matrix_sqrt(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_input);
    // Buffer for the resulting matrix elements.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($sqrt(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix power.
  function automatic matrix_buffer_t function_matrix_power(

    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_a_input,  // Operand A in matrix storage.
    input matrix_buffer_t matrix_b_input);
    // Buffer for the resulting matrix elements.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits(
          float_to_real(matrix_a_input[matrix_index(i, j)]) ** float_to_real(matrix_b_input[matrix_index(i, j)]));
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix logarithm.
  function automatic matrix_buffer_t function_matrix_logarithm(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_input);
    // Buffer for the resulting matrix elements.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($ln(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix sinh.
  function automatic matrix_buffer_t function_matrix_sinh(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_input);
    // Buffer for the resulting matrix elements.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($sinh(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  // Compute the matrix tanh.
  function automatic matrix_buffer_t function_matrix_tanh(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input matrix_buffer_t matrix_input);
    // Buffer for the resulting matrix elements.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($tanh(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  // Compute the model scalar mean.
  function automatic logic [DATA_SIZE-1:0] function_model_scalar_mean(
    input logic [DATA_SIZE-1:0] length_in,  // Number of input elements.
    input vector_buffer_t scalar_input);
    // Scalar result returned by the calculation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = ZERO_DATA;

    for (int m = 0; m < length_in; m++) begin
      scalar_output = function_scalar_float_adder(1'b0, scalar_output, scalar_input[m]);
    end

    scalar_output = function_scalar_float_divider(scalar_output, length_in);

    return scalar_output;

  endfunction

  // Compute the model scalar deviation.
  function automatic logic [DATA_SIZE-1:0] function_model_scalar_deviation(

    input logic [DATA_SIZE-1:0] length_in,  // Number of input elements.
    input vector_buffer_t scalar_input,  // Operand scalar in scalar storage.
    input logic [DATA_SIZE-1:0] scalar_mean);
    // Operation selector for the scalar calculation.
    logic [DATA_SIZE-1:0] scalar_operation_int;
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = ZERO_DATA;

    for (int m = 0; m < length_in; m++) begin
      scalar_output = function_scalar_float_adder(1'b0, scalar_output, scalar_input[m]);

      scalar_operation_int = function_scalar_power(scalar_mean, TWO_DATA);

      scalar_output = function_scalar_float_adder(1'b1, scalar_output, scalar_operation_int);
    end

    scalar_output = function_scalar_float_divider(scalar_output, length_in);

    scalar_output = function_scalar_sqrt(scalar_output);

    return scalar_output;

  endfunction

  // Compute the model vector mean.
  function automatic vector_buffer_t function_model_vector_mean(

    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input logic [DATA_SIZE-1:0] length_in,  // Number of input elements.
    input matrix_buffer_t vector_input);
    // Buffer for the resulting vector elements.
    vector_buffer_t vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < size_in; i++) begin
      for (int m = 0; m < length_in; m++) begin
        vector_output[i] = function_scalar_float_adder(1'b0, vector_output[i], vector_input[matrix_index(i, m)]);
      end
    end

    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = function_scalar_float_divider(vector_output[i], length_in);
    end

    return vector_output;

  endfunction

  // Compute the model vector deviation.
  function automatic vector_buffer_t function_model_vector_deviation(

    input logic [CONTROL_SIZE-1:0] size_in,  // Active vector length.
    input logic [DATA_SIZE-1:0] length_in,  // Number of input elements.
    input matrix_buffer_t vector_input,  // Operand vector in vector storage.
    input vector_buffer_t vector_mean);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < size_in; i++) begin
      for (int m = 0; m < length_in; m++) begin
        vector_output[i] = function_scalar_float_adder(1'b0, vector_output[i], vector_input[matrix_index(i, m)]);

        scalar_operation_int = function_scalar_power(vector_mean[i], TWO_DATA);

        vector_output[i] = function_scalar_float_adder(1'b1, vector_output[i], scalar_operation_int);
      end
    end

    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = function_scalar_float_divider(vector_output[i], length_in);
    end

    vector_output = function_vector_sqrt(size_in, vector_output);

    return vector_output;

  endfunction

  // Compute the model matrix mean.
  function automatic matrix_buffer_t function_model_matrix_mean(

    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input logic [DATA_SIZE-1:0] length_in,  // Number of input elements.
    input tensor_buffer_t matrix_input);
    // Buffer for the resulting matrix elements.
    matrix_buffer_t matrix_output;

    // Data Inputs
    matrix_output = '0;

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int m = 0; m < length_in; m++) begin
          matrix_output[matrix_index(i, j)] =
            function_scalar_float_adder(1'b0, matrix_output[matrix_index(i, j)], matrix_input[tensor_index(i, j, m)]);
        end
      end
    end

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = function_scalar_float_divider(matrix_output[matrix_index(i, j)], length_in);
      end
    end

    return matrix_output;

  endfunction

  // Compute the model matrix deviation.
  function automatic matrix_buffer_t function_model_matrix_deviation(

    input logic [CONTROL_SIZE-1:0] size_i_in,  // Extent along I for this call.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Extent along J for this call.
    input logic [DATA_SIZE-1:0] length_in,  // Number of input elements.
    input tensor_buffer_t matrix_input,  // Operand matrix in matrix storage.
    input matrix_buffer_t matrix_mean);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    matrix_output = '0;

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int m = 0; m < length_in; m++) begin
          matrix_output[matrix_index(i, j)] =
            function_scalar_float_adder(1'b0, matrix_output[matrix_index(i, j)], matrix_input[tensor_index(i, j, m)]);

          scalar_operation_int = function_scalar_power(matrix_mean[matrix_index(i, j)], TWO_DATA);

          matrix_output[matrix_index(i, j)] =
            function_scalar_float_adder(1'b1, matrix_output[matrix_index(i, j)], scalar_operation_int);
        end
      end
    end

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = function_scalar_float_divider(matrix_output[matrix_index(i, j)], length_in);
      end
    end

    matrix_output = function_matrix_sqrt(size_i_in, size_j_in, matrix_output);

    return matrix_output;

  endfunction

endpackage
