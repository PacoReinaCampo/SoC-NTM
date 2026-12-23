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

// Share lstm controller declarations across the design units.
package model_lstm_controller_verilog_pkg;

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Data representation for trainer output.
  typedef struct packed {
    // Working values for matrix w output.
    matrix_buffer_t matrix_w_output;
    tensor_buffer_t tensor_k_output;
    matrix_buffer_t matrix_v_output;
    tensor_buffer_t tensor_d_output;
    matrix_buffer_t matrix_u_output;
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

  // Compute the model activation convolutional gate vector.
  function automatic vector_buffer_t function_model_activation_convolutional_gate_vector(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input matrix_buffer_t matrix_u_input,  // Operand U in matrix storage.
    input matrix_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input tensor_buffer_t tensor_d_input,  // Operand D in tensor storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input vector_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input vector_buffer_t vector_h_input);
    // Working values for tensor convolution.
    matrix_buffer_t tensor_convolution;
    vector_buffer_t matrix_convolution;
    vector_buffer_t vector_adder;
    vector_buffer_t vector_a_output;

    // a(t;l) = tanh(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

    // K(i;l;k)*r(t;i;k)
    tensor_convolution = function_tensor_matrix_convolution(size_r_in, size_l_in, size_w_in, size_r_in, size_w_in,
                                                            tensor_k_input, matrix_r_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_convolution);

    // W(l;x)*x(t;x)
    matrix_convolution =
      function_matrix_vector_convolution(size_l_in, size_x_in, size_x_in, matrix_w_input, vector_x_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_convolution);

    // V(l;s)*xi(t;s)
    matrix_convolution =
      function_matrix_vector_convolution(size_l_in, size_s_in, size_s_in, matrix_v_input, vector_xi_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_convolution);

    // D(i;l;m)*rho(t;i;m)
    tensor_convolution = function_tensor_matrix_convolution(size_r_in, size_l_in, size_m_in, size_r_in, size_m_in,
                                                            tensor_d_input, matrix_rho_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_convolution);

    // U(l;l)*h(t-1;l)
    matrix_convolution =
      function_matrix_vector_convolution(size_l_in, size_l_in, size_l_in, matrix_u_input, vector_h_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_convolution);

    // tanh(i(t;l))
    vector_a_output = function_vector_tanh(size_l_in, vector_adder);

    return vector_a_output;

  endfunction

  // Compute the model input convolutional gate vector.
  function automatic vector_buffer_t function_model_input_convolutional_gate_vector(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input matrix_buffer_t matrix_u_input,  // Operand U in matrix storage.
    input matrix_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input tensor_buffer_t tensor_d_input,  // Operand D in tensor storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input vector_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input vector_buffer_t vector_h_input);
    // Working values for tensor convolution.
    matrix_buffer_t tensor_convolution;
    vector_buffer_t matrix_convolution;
    vector_buffer_t vector_adder;
    vector_buffer_t vector_i_output;

    // i(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

    // K(i;l;k)*r(t;i;k)
    tensor_convolution = function_tensor_matrix_convolution(size_r_in, size_l_in, size_w_in, size_r_in, size_w_in,
                                                            tensor_k_input, matrix_r_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_convolution);

    // W(l;x)*x(t;x)
    matrix_convolution =
      function_matrix_vector_convolution(size_l_in, size_x_in, size_x_in, matrix_w_input, vector_x_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_convolution);

    // V(l;s)*xi(t;s)
    matrix_convolution =
      function_matrix_vector_convolution(size_l_in, size_s_in, size_s_in, matrix_v_input, vector_xi_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_convolution);

    // D(i;l;m)*rho(t;i;m)
    tensor_convolution = function_tensor_matrix_convolution(size_r_in, size_l_in, size_m_in, size_r_in, size_m_in,
                                                            tensor_d_input, matrix_rho_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_convolution);

    // U(l;l)*h(t-1;l)
    matrix_convolution =
      function_matrix_vector_convolution(size_l_in, size_l_in, size_l_in, matrix_u_input, vector_h_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_convolution);

    // logistic(i(t;l))
    vector_i_output = function_vector_logistic(size_l_in, vector_adder);

    return vector_i_output;

  endfunction

  // Compute the model output convolutional gate vector.
  function automatic vector_buffer_t function_model_output_convolutional_gate_vector(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input matrix_buffer_t matrix_u_input,  // Operand U in matrix storage.
    input matrix_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input tensor_buffer_t tensor_d_input,  // Operand D in tensor storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input vector_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input vector_buffer_t vector_h_input);
    // Working values for tensor convolution.
    matrix_buffer_t tensor_convolution;
    vector_buffer_t matrix_convolution;
    vector_buffer_t vector_adder;
    vector_buffer_t vector_o_output;

    // o(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

    // K(i;l;k)*r(t;i;k)
    tensor_convolution = function_tensor_matrix_convolution(size_r_in, size_l_in, size_w_in, size_r_in, size_w_in,
                                                            tensor_k_input, matrix_r_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_convolution);

    // W(l;x)*x(t;x)
    matrix_convolution =
      function_matrix_vector_convolution(size_l_in, size_x_in, size_x_in, matrix_w_input, vector_x_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_convolution);

    // V(l;s)*xi(t;s)
    matrix_convolution =
      function_matrix_vector_convolution(size_l_in, size_s_in, size_s_in, matrix_v_input, vector_xi_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_convolution);

    // D(i;l;m)*rho(t;i;m)
    tensor_convolution = function_tensor_matrix_convolution(size_r_in, size_l_in, size_m_in, size_r_in, size_m_in,
                                                            tensor_d_input, matrix_rho_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_convolution);

    // U(l;l)*h(t-1;l)
    matrix_convolution =
      function_matrix_vector_convolution(size_l_in, size_l_in, size_l_in, matrix_u_input, vector_h_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_convolution);

    // logistic(o(t;l))
    vector_o_output = function_vector_logistic(size_l_in, vector_adder);

    return vector_o_output;

  endfunction

  // Compute the model forget convolutional gate vector.
  function automatic vector_buffer_t function_model_forget_convolutional_gate_vector(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input matrix_buffer_t matrix_u_input,  // Operand U in matrix storage.
    input matrix_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input tensor_buffer_t tensor_d_input,  // Operand D in tensor storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input vector_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input vector_buffer_t vector_h_input);
    // Working values for tensor convolution.
    matrix_buffer_t tensor_convolution;
    vector_buffer_t matrix_convolution;
    vector_buffer_t vector_adder;
    vector_buffer_t vector_f_output;

    // f(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

    // K(i;l;k)*r(t;i;k)
    tensor_convolution = function_tensor_matrix_convolution(size_r_in, size_l_in, size_w_in, size_r_in, size_w_in,
                                                            tensor_k_input, matrix_r_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_convolution);

    // W(l;x)*x(t;x)
    matrix_convolution =
      function_matrix_vector_convolution(size_l_in, size_x_in, size_x_in, matrix_w_input, vector_x_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_convolution);

    // V(l;s)*xi(t;s)
    matrix_convolution =
      function_matrix_vector_convolution(size_l_in, size_s_in, size_s_in, matrix_v_input, vector_xi_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_convolution);

    // D(i;l;m)*rho(t;i;m)
    tensor_convolution = function_tensor_matrix_convolution(size_r_in, size_l_in, size_m_in, size_r_in, size_m_in,
                                                            tensor_d_input, matrix_rho_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_convolution);

    // U(l;l)*h(t-1;l)
    matrix_convolution =
      function_matrix_vector_convolution(size_l_in, size_l_in, size_l_in, matrix_u_input, vector_h_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_convolution);

    // logistic(f(t;l))
    vector_f_output = function_vector_logistic(size_l_in, vector_adder);

    return vector_f_output;

  endfunction

  // Compute the model state convolutional gate vector.
  function automatic vector_buffer_t function_model_state_convolutional_gate_vector(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input vector_buffer_t vector_s_input,  // Operand S in vector storage.
    input vector_buffer_t vector_i_input,  // Operand I in vector storage.
    input vector_buffer_t vector_f_input,  // Operand F in vector storage.
    input vector_buffer_t vector_a_input);
    // Intermediate data for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_first_operation_int;
    logic           [DATA_SIZE-1:0] scalar_second_operation_int;
    vector_buffer_t                 vector_s_output;

    // s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)

    // s(t=0;l) = 0

    for (int l = 0; l < size_l_in; l++) begin
      scalar_first_operation_int = function_scalar_float_multiplier(vector_f_input[l], vector_s_input[l]);

      scalar_second_operation_int = function_scalar_float_multiplier(vector_i_input[l], vector_a_input[l]);

      vector_s_output[l] = function_scalar_float_adder(1'b1, scalar_first_operation_int, scalar_second_operation_int);
    end

    return vector_s_output;

  endfunction

  // Compute the model hidden convolutional gate vector.
  function automatic vector_buffer_t function_model_hidden_convolutional_gate_vector(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input vector_buffer_t vector_s_input,  // Operand S in vector storage.
    input vector_buffer_t vector_o_input);
    // Local storage for vector h output.
    vector_buffer_t vector_h_output;

    // h(t;l) = o(t;l) o tanh(s(t;l))

    // h(t=0;l) = 0; h(t;l=0) = 0
    vector_h_output = function_vector_tanh(size_l_in, vector_s_input);

    vector_h_output = function_vector_float_multiplier(size_l_in, vector_o_input, vector_h_output);

    return vector_h_output;

  endfunction

  // Compute the model LSTM convolutional controller.
  function automatic vector_buffer_t function_model_lstm_convolutional_controller(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input matrix_buffer_t matrix_u_input,  // Operand U in matrix storage.
    input matrix_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input tensor_buffer_t tensor_d_input,  // Operand D in tensor storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input vector_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input vector_buffer_t vector_h_input);
    // Working values for vector a internal.
    vector_buffer_t vector_a_int;
    vector_buffer_t vector_f_int;
    vector_buffer_t vector_i_int;
    vector_buffer_t vector_o_int;
    vector_buffer_t vector_s_in_int;
    vector_buffer_t vector_s_out_int;
    vector_buffer_t vector_h_output;

    // VECTOR_ACTIVATION_STATE

    // a(t;l) = tanh(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))
    vector_a_int = function_model_activation_convolutional_gate_vector(
      size_x_in,
      size_w_in,
      size_l_in,
      size_r_in,
      size_s_in,
      size_m_in,
      matrix_w_input,
      tensor_k_input,
      matrix_u_input,
      matrix_v_input,
      tensor_d_input,
      vector_b_input,
      vector_x_input,
      matrix_r_input,
      vector_xi_input,
      matrix_rho_input,
      vector_h_input
    );

    // VECTOR_FORGET_STATE

    // f(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))
    vector_f_int = function_model_forget_convolutional_gate_vector(
      size_x_in,
      size_w_in,
      size_l_in,
      size_r_in,
      size_s_in,
      size_m_in,
      matrix_w_input,
      tensor_k_input,
      matrix_u_input,
      matrix_v_input,
      tensor_d_input,
      vector_b_input,
      vector_x_input,
      matrix_r_input,
      vector_xi_input,
      matrix_rho_input,
      vector_h_input
    );

    // VECTOR_INPUT_STATE

    // i(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))
    vector_i_int = function_model_input_convolutional_gate_vector(
      size_x_in,
      size_w_in,
      size_l_in,
      size_r_in,
      size_s_in,
      size_m_in,
      matrix_w_input,
      tensor_k_input,
      matrix_u_input,
      matrix_v_input,
      tensor_d_input,
      vector_b_input,
      vector_x_input,
      matrix_r_input,
      vector_xi_input,
      matrix_rho_input,
      vector_h_input
    );

    // VECTOR_STATE_STATE

    // s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)
    // s(t=0;l) = 0
    vector_s_out_int = function_model_state_convolutional_gate_vector(
      size_x_in,
      size_w_in,
      size_l_in,
      size_r_in,
      size_s_in,
      size_m_in,
      vector_s_in_int,
      vector_i_int,
      vector_f_int,
      vector_a_int
    );

    // VECTOR_OUTPUT_GATE

    // o(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))
    vector_o_int = function_model_output_convolutional_gate_vector(
      size_x_in,
      size_w_in,
      size_l_in,
      size_r_in,
      size_s_in,
      size_m_in,
      matrix_w_input,
      tensor_k_input,
      matrix_u_input,
      matrix_v_input,
      tensor_d_input,
      vector_b_input,
      vector_x_input,
      matrix_r_input,
      vector_xi_input,
      matrix_rho_input,
      vector_h_input
    );

    // VECTOR_HIDDEN_GATE

    // h(t;l) = o(t;l) o tanh(s(t;l))
    // h(t=0;l) = 0; h(t;l=0) = 0
    vector_h_output = function_model_hidden_convolutional_gate_vector(
      size_x_in, size_w_in, size_l_in, size_r_in, size_s_in, size_m_in, vector_s_out_int, vector_o_int);

    return vector_h_output;

  endfunction

  // Compute the model activation standard gate vector.
  function automatic vector_buffer_t function_model_activation_standard_gate_vector(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input matrix_buffer_t matrix_u_input,  // Operand U in matrix storage.
    input matrix_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input tensor_buffer_t tensor_d_input,  // Operand D in tensor storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input vector_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input vector_buffer_t vector_h_input);
    // Working values for tensor product.
    matrix_buffer_t tensor_product;
    vector_buffer_t matrix_product;
    vector_buffer_t vector_adder;
    vector_buffer_t vector_a_output;

    // a(t;l) = tanh(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))

    // K(i;l;k)·r(t;i;k)
    tensor_product = function_tensor_matrix_product(size_r_in, size_l_in, size_w_in, size_r_in, size_w_in,
                                                    tensor_k_input, matrix_r_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_product);

    // W(l;x)·x(t;x)
    matrix_product = function_matrix_vector_product(size_l_in, size_x_in, size_x_in, matrix_w_input, vector_x_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_product);

    // V(l;s)·xi(t;s)
    matrix_product = function_matrix_vector_product(size_l_in, size_s_in, size_s_in, matrix_v_input, vector_xi_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_product);

    // D(i;l;m)·rho(t;i;m)
    tensor_product = function_tensor_matrix_product(size_r_in, size_l_in, size_m_in, size_r_in, size_m_in,
                                                    tensor_d_input, matrix_rho_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_product);

    // U(l;l)·h(t-1;l)
    matrix_product = function_matrix_vector_product(size_l_in, size_l_in, size_l_in, matrix_u_input, vector_h_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_product);

    // tanh(i(t;l))
    vector_a_output = function_vector_tanh(size_l_in, vector_adder);

    return vector_a_output;

  endfunction

  // Compute the model input standard gate vector.
  function automatic vector_buffer_t function_model_input_standard_gate_vector(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input matrix_buffer_t matrix_u_input,  // Operand U in matrix storage.
    input matrix_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input tensor_buffer_t tensor_d_input,  // Operand D in tensor storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input vector_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input vector_buffer_t vector_h_input);
    // Working values for tensor product.
    matrix_buffer_t tensor_product;
    vector_buffer_t matrix_product;
    vector_buffer_t vector_adder;
    vector_buffer_t vector_i_output;

    // i(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))

    // K(i;l;k)·r(t;i;k)
    tensor_product = function_tensor_matrix_product(size_r_in, size_l_in, size_w_in, size_r_in, size_w_in,
                                                    tensor_k_input, matrix_r_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_product);

    // W(l;x)·x(t;x)
    matrix_product = function_matrix_vector_product(size_l_in, size_x_in, size_x_in, matrix_w_input, vector_x_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_product);

    // V(l;s)·xi(t;s)
    matrix_product = function_matrix_vector_product(size_l_in, size_s_in, size_s_in, matrix_v_input, vector_xi_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_product);

    // D(i;l;m)·rho(t;i;m)
    tensor_product = function_tensor_matrix_product(size_r_in, size_l_in, size_m_in, size_r_in, size_m_in,
                                                    tensor_d_input, matrix_rho_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_product);

    // U(l;l)·h(t-1;l)
    matrix_product = function_matrix_vector_product(size_l_in, size_l_in, size_l_in, matrix_u_input, vector_h_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_product);

    // logistic(i(t;l))
    vector_i_output = function_vector_logistic(size_l_in, vector_adder);

    return vector_i_output;

  endfunction

  // Compute the model output standard gate vector.
  function automatic vector_buffer_t function_model_output_standard_gate_vector(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input matrix_buffer_t matrix_u_input,  // Operand U in matrix storage.
    input matrix_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input tensor_buffer_t tensor_d_input,  // Operand D in tensor storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input vector_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input vector_buffer_t vector_h_input);
    // Working values for tensor product.
    matrix_buffer_t tensor_product;
    vector_buffer_t matrix_product;
    vector_buffer_t vector_adder;
    vector_buffer_t vector_o_output;

    // o(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))

    // K(i;l;k)·r(t;i;k)
    tensor_product = function_tensor_matrix_product(size_r_in, size_l_in, size_w_in, size_r_in, size_w_in,
                                                    tensor_k_input, matrix_r_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_product);

    // W(l;x)·x(t;x)
    matrix_product = function_matrix_vector_product(size_l_in, size_x_in, size_x_in, matrix_w_input, vector_x_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_product);

    // V(l;s)·xi(t;s)
    matrix_product = function_matrix_vector_product(size_l_in, size_s_in, size_s_in, matrix_v_input, vector_xi_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_product);

    // D(i;l;m)·rho(t;i;m)
    tensor_product = function_tensor_matrix_product(size_r_in, size_l_in, size_m_in, size_r_in, size_m_in,
                                                    tensor_d_input, matrix_rho_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_product);

    // U(l;l)·h(t-1;l)
    matrix_product = function_matrix_vector_product(size_l_in, size_l_in, size_l_in, matrix_u_input, vector_h_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_product);

    // logistic(o(t;l))
    vector_o_output = function_vector_logistic(size_l_in, vector_adder);

    return vector_o_output;

  endfunction

  // Compute the model forget standard gate vector.
  function automatic vector_buffer_t function_model_forget_standard_gate_vector(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input matrix_buffer_t matrix_u_input,  // Operand U in matrix storage.
    input matrix_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input tensor_buffer_t tensor_d_input,  // Operand D in tensor storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input vector_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input vector_buffer_t vector_h_input);
    // Working values for tensor product.
    matrix_buffer_t tensor_product;
    vector_buffer_t matrix_product;
    vector_buffer_t vector_adder;
    vector_buffer_t vector_f_output;

    // f(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))

    // K(i;l;k)·r(t;i;k)
    tensor_product = function_tensor_matrix_product(size_r_in, size_l_in, size_w_in, size_r_in, size_w_in,
                                                    tensor_k_input, matrix_r_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_product);

    // W(l;x)·x(t;x)
    matrix_product = function_matrix_vector_product(size_l_in, size_x_in, size_x_in, matrix_w_input, vector_x_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_product);

    // V(l;s)·xi(t;s)
    matrix_product = function_matrix_vector_product(size_l_in, size_s_in, size_s_in, matrix_v_input, vector_xi_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_product);

    // D(i;l;m)·rho(t;i;m)
    tensor_product = function_tensor_matrix_product(size_r_in, size_l_in, size_m_in, size_r_in, size_m_in,
                                                    tensor_d_input, matrix_rho_input);

    vector_adder = function_vector_summation(size_l_in, size_r_in, tensor_product);

    // U(l;l)·h(t-1;l)
    matrix_product = function_matrix_vector_product(size_l_in, size_l_in, size_l_in, matrix_u_input, vector_h_input);

    vector_adder = function_vector_float_adder(1'b0, size_l_in, vector_adder, matrix_product);

    // logistic(f(t;l))
    vector_f_output = function_vector_logistic(size_l_in, vector_adder);

    return vector_f_output;

  endfunction

  // Compute the model state standard gate vector.
  function automatic vector_buffer_t function_model_state_standard_gate_vector(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input vector_buffer_t vector_s_input,  // Operand S in vector storage.
    input vector_buffer_t vector_i_input,  // Operand I in vector storage.
    input vector_buffer_t vector_f_input,  // Operand F in vector storage.
    input vector_buffer_t vector_a_input);
    // Intermediate data for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_first_operation_int;
    logic           [DATA_SIZE-1:0] scalar_second_operation_int;
    vector_buffer_t                 vector_s_output;

    // s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)

    // s(t=0;l) = 0

    for (int l = 0; l < size_l_in; l++) begin
      scalar_first_operation_int = function_scalar_float_multiplier(vector_f_input[l], vector_s_input[l]);

      scalar_second_operation_int = function_scalar_float_multiplier(vector_i_input[l], vector_a_input[l]);

      vector_s_output[l] = function_scalar_float_adder(1'b1, scalar_first_operation_int, scalar_second_operation_int);
    end

    return vector_s_output;

  endfunction

  // Compute the model hidden standard gate vector.
  function automatic vector_buffer_t function_model_hidden_standard_gate_vector(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input vector_buffer_t vector_s_input,  // Operand S in vector storage.
    input vector_buffer_t vector_o_input);
    // Local storage for vector h output.
    vector_buffer_t vector_h_output;

    // h(t;l) = o(t;l) o tanh(s(t;l))

    // h(t=0;l) = 0; h(t;l=0) = 0
    vector_h_output = function_vector_tanh(size_l_in, vector_s_input);

    vector_h_output = function_vector_float_multiplier(size_l_in, vector_o_input, vector_h_output);

    return vector_h_output;

  endfunction

  // Compute the model LSTM standard controller.
  function automatic vector_buffer_t function_model_lstm_standard_controller(

    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t matrix_w_input,  // Operand W in matrix storage.
    input tensor_buffer_t tensor_k_input,  // Operand K in tensor storage.
    input matrix_buffer_t matrix_u_input,  // Operand U in matrix storage.
    input matrix_buffer_t matrix_v_input,  // Operand V in matrix storage.
    input tensor_buffer_t tensor_d_input,  // Operand D in tensor storage.
    input vector_buffer_t vector_b_input,  // Operand B in vector storage.
    input vector_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input vector_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input vector_buffer_t vector_h_input);
    // Working values for vector a internal.
    vector_buffer_t vector_a_int;
    vector_buffer_t vector_f_int;
    vector_buffer_t vector_i_int;
    vector_buffer_t vector_o_int;
    vector_buffer_t vector_s_in_int;
    vector_buffer_t vector_s_out_int;
    vector_buffer_t vector_h_output;

    // VECTOR_ACTIVATION_STATE

    // a(t;l) = tanh(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))
    vector_a_int = function_model_activation_standard_gate_vector(
      size_x_in,
      size_w_in,
      size_l_in,
      size_r_in,
      size_s_in,
      size_m_in,
      matrix_w_input,
      tensor_k_input,
      matrix_u_input,
      matrix_v_input,
      tensor_d_input,
      vector_b_input,
      vector_x_input,
      matrix_r_input,
      vector_xi_input,
      matrix_rho_input,
      vector_h_input
    );

    // VECTOR_FORGET_STATE

    // f(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))
    vector_f_int = function_model_forget_standard_gate_vector(
      size_x_in,
      size_w_in,
      size_l_in,
      size_r_in,
      size_s_in,
      size_m_in,
      matrix_w_input,
      tensor_k_input,
      matrix_u_input,
      matrix_v_input,
      tensor_d_input,
      vector_b_input,
      vector_x_input,
      matrix_r_input,
      vector_xi_input,
      matrix_rho_input,
      vector_h_input
    );

    // VECTOR_INPUT_STATE

    // i(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))
    vector_i_int = function_model_input_standard_gate_vector(
      size_x_in,
      size_w_in,
      size_l_in,
      size_r_in,
      size_s_in,
      size_m_in,
      matrix_w_input,
      tensor_k_input,
      matrix_u_input,
      matrix_v_input,
      tensor_d_input,
      vector_b_input,
      vector_x_input,
      matrix_r_input,
      vector_xi_input,
      matrix_rho_input,
      vector_h_input
    );

    // VECTOR_STATE_STATE

    // s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)
    // s(t=0;l) = 0
    vector_s_out_int = function_model_state_standard_gate_vector(
      size_x_in,
      size_w_in,
      size_l_in,
      size_r_in,
      size_s_in,
      size_m_in,
      vector_s_in_int,
      vector_i_int,
      vector_f_int,
      vector_a_int
    );

    // VECTOR_OUTPUT_GATE

    // o(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))
    vector_o_int = function_model_output_standard_gate_vector(
      size_x_in,
      size_w_in,
      size_l_in,
      size_r_in,
      size_s_in,
      size_m_in,
      matrix_w_input,
      tensor_k_input,
      matrix_u_input,
      matrix_v_input,
      tensor_d_input,
      vector_b_input,
      vector_x_input,
      matrix_r_input,
      vector_xi_input,
      matrix_rho_input,
      vector_h_input
    );

    // VECTOR_HIDDEN_GATE

    // h(t;l) = o(t;l) o tanh(s(t;l))
    // h(t=0;l) = 0; h(t;l=0) = 0
    vector_h_output = function_model_hidden_standard_gate_vector(size_x_in, size_w_in, size_l_in, size_r_in, size_s_in,
                                                                 size_m_in, vector_s_out_int, vector_o_int);

    return vector_h_output;

  endfunction

  // Compute the model LSTM activation w trainer.
  function automatic matrix_buffer_t function_model_lstm_activation_w_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_da_int;
    matrix_buffer_t                 vector_ds_int;
    matrix_buffer_t                 matrix_w_output;

    // da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)

    matrix_w_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int =
          function_scalar_float_multiplier(vector_a_input[matrix_index(t, l)], vector_a_input[matrix_index(t, l)]);

        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_i_input[matrix_index(t, l)], scalar_operation_int);

        vector_da_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dW(l;x) = summation(da(t;l) · x(t;x))[t in 0 to T]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int x = 0; x < size_x_in; x++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_da_int[matrix_index(t, l)], vector_x_input[matrix_index(t, x)]);

          matrix_w_output[matrix_index(l, x)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_w_output[matrix_index(l, x)]);
        end
      end
    end

    return matrix_w_output;

  endfunction

  // Compute the model LSTM activation k trainer.
  function automatic tensor_buffer_t function_model_lstm_activation_k_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input tensor_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_da_int;
    matrix_buffer_t                 vector_ds_int;
    tensor_buffer_t                 tensor_k_output;

    // da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)

    tensor_k_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int =
          function_scalar_float_multiplier(vector_a_input[matrix_index(t, l)], vector_a_input[matrix_index(t, l)]);

        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_i_input[matrix_index(t, l)], scalar_operation_int);

        vector_da_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dK(l;i;k) = summation(da(t;l) · r(t;i;k))[t in 0 to T-1]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int i = 0; i < size_r_in; i++) begin
          for (int k = 0; k < size_w_in; k++) begin
            scalar_operation_int = function_scalar_float_multiplier(vector_da_int[matrix_index(t, l)],
                                                                    matrix_r_input[tensor_index(t, i, k)]);

            tensor_k_output[tensor_index(l, i, k)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, tensor_k_output[tensor_index(l, i, k)]);
          end
        end
      end
    end

    return tensor_k_output;

  endfunction

  // Compute the model LSTM activation u trainer.
  function automatic matrix_buffer_t function_model_lstm_activation_u_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_da_int;
    matrix_buffer_t                 vector_ds_int;
    matrix_buffer_t                 matrix_u_output;

    // da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)

    matrix_u_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int =
          function_scalar_float_multiplier(vector_a_input[matrix_index(t, l)], vector_a_input[matrix_index(t, l)]);

        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_i_input[matrix_index(t, l)], scalar_operation_int);

        vector_da_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dU(l;m) = summation(da(t+1;l) · h(t;m))[t in 0 to T-1]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int m = 0; m < size_l_in; m++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_da_int[matrix_index(t, l)], vector_h_input[matrix_index(t, m)]);

          matrix_u_output[matrix_index(l, m)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_u_output[matrix_index(l, m)]);
        end
      end
    end

    return matrix_u_output;

  endfunction

  // Compute the model LSTM activation d trainer.
  function automatic tensor_buffer_t function_model_lstm_activation_d_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input tensor_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_da_int;
    matrix_buffer_t                 vector_ds_int;
    tensor_buffer_t                 tensor_d_output;

    // da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)

    tensor_d_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int =
          function_scalar_float_multiplier(vector_a_input[matrix_index(t, l)], vector_a_input[matrix_index(t, l)]);

        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_i_input[matrix_index(t, l)], scalar_operation_int);

        vector_da_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dD(l;i;m) = summation(da(t;l) · rho(t;i;m))[t in 0 to T-1]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int i = 0; i < size_r_in; i++) begin
          for (int m = 0; m < size_m_in; m++) begin
            scalar_operation_int = function_scalar_float_multiplier(vector_da_int[matrix_index(t, l)],
                                                                    matrix_rho_input[tensor_index(t, i, m)]);

            tensor_d_output[tensor_index(l, i, m)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, tensor_d_output[tensor_index(l, i, m)]);
          end
        end
      end
    end

    return tensor_d_output;

  endfunction

  // Compute the model LSTM activation v trainer.
  function automatic matrix_buffer_t function_model_lstm_activation_v_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input matrix_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_da_int;
    matrix_buffer_t                 vector_ds_int;
    matrix_buffer_t                 matrix_v_output;

    // da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)

    matrix_v_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int =
          function_scalar_float_multiplier(vector_a_input[matrix_index(t, l)], vector_a_input[matrix_index(t, l)]);

        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_i_input[matrix_index(t, l)], scalar_operation_int);

        vector_da_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dW(l;x) = summation(da(t;l) · xi(t;s))[t in 0 to T]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int s = 0; s < size_s_in; s++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_da_int[matrix_index(t, l)], vector_xi_input[matrix_index(t, s)]);

          matrix_v_output[matrix_index(l, s)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_v_output[matrix_index(l, s)]);
        end
      end
    end

    return matrix_v_output;

  endfunction

  // Compute the model LSTM activation b trainer.
  function automatic vector_buffer_t function_model_lstm_activation_b_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_da_int;
    matrix_buffer_t                 vector_ds_int;
    vector_buffer_t                 vector_b_output;

    // da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int =
          function_scalar_float_multiplier(vector_a_input[matrix_index(t, l)], vector_a_input[matrix_index(t, l)]);

        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_i_input[matrix_index(t, l)], scalar_operation_int);

        vector_da_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // db(l) = summation(da(t;l))[t in 0 to T]

    vector_b_output = function_vector_summation(size_l_in, size_t_in, vector_da_int);

    return vector_b_output;

  endfunction

  // Compute the model LSTM activation trainer.
  function automatic trainer_output_t function_model_lstm_activation_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_y_in,  // Extent along Y for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t vector_x_input,  // Operand X in vector storage.
    input tensor_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input matrix_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input tensor_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Working values for matrix w output.
    matrix_buffer_t  matrix_w_output;
    tensor_buffer_t  tensor_k_output;
    matrix_buffer_t  matrix_u_output;
    matrix_buffer_t  matrix_v_output;
    tensor_buffer_t  tensor_d_output;
    vector_buffer_t  vector_b_output;
    trainer_output_t trainer_lstm_output;

    // TRAINER_STATE

    matrix_w_output = function_model_lstm_activation_w_trainer(size_t_in, size_x_in, size_l_in, vector_x_input,
                                                               vector_a_input, vector_i_input, vector_s_input);

    tensor_k_output = function_model_lstm_activation_k_trainer(
      size_t_in, size_w_in, size_l_in, size_r_in, matrix_r_input, vector_a_input, vector_i_input, vector_s_input);

    tensor_d_output = function_model_lstm_activation_d_trainer(
      size_t_in, size_l_in, size_r_in, size_m_in, matrix_rho_input, vector_a_input, vector_i_input, vector_s_input);

    matrix_v_output = function_model_lstm_activation_v_trainer(size_t_in, size_l_in, size_s_in, vector_xi_input,
                                                               vector_a_input, vector_i_input, vector_s_input);

    matrix_u_output = function_model_lstm_activation_u_trainer(size_t_in, size_l_in, vector_h_input, vector_a_input,
                                                               vector_i_input, vector_s_input);

    vector_b_output =
      function_model_lstm_activation_b_trainer(size_t_in, size_l_in, vector_a_input, vector_i_input, vector_s_input);

    trainer_lstm_output.matrix_w_output = matrix_w_output;
    trainer_lstm_output.tensor_k_output = tensor_k_output;
    trainer_lstm_output.matrix_v_output = matrix_v_output;
    trainer_lstm_output.tensor_d_output = tensor_d_output;
    trainer_lstm_output.matrix_u_output = matrix_u_output;
    trainer_lstm_output.vector_b_output = vector_b_output;

    return trainer_lstm_output;

  endfunction

  // Compute the model LSTM forget w trainer.
  function automatic matrix_buffer_t function_model_lstm_forget_w_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t vector_f_input,  // Operand F in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_df_int;
    matrix_buffer_t                 vector_ds_int;
    matrix_buffer_t                 matrix_w_output;

    // df(t;l) = ds(t;l) o s(t-1;l) o f(t;l) o (1 - f(t;l))

    matrix_w_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_f_input[matrix_index(t, l)]);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_f_input[matrix_index(t, l)], scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_s_input[matrix_index(t, l)], scalar_operation_int);

        vector_df_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dW(l;x) = summation(df(t;l) · x(t;x))[t in 0 to T]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int x = 0; x < size_x_in; x++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_df_int[matrix_index(t, l)], vector_x_input[matrix_index(t, x)]);

          matrix_w_output[matrix_index(l, x)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_w_output[matrix_index(l, x)]);
        end
      end
    end

    return matrix_w_output;

  endfunction

  // Compute the model LSTM forget k trainer.
  function automatic tensor_buffer_t function_model_lstm_forget_k_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input tensor_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input matrix_buffer_t vector_f_input,  // Operand F in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_df_int;
    matrix_buffer_t                 vector_ds_int;
    tensor_buffer_t                 tensor_k_output;

    // df(t;l) = ds(t;l) o s(t-1;l) o f(t;l) o (1 - f(t;l))

    tensor_k_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_f_input[matrix_index(t, l)]);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_f_input[matrix_index(t, l)], scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_s_input[matrix_index(t, l)], scalar_operation_int);

        vector_df_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dK(l;i;k) = summation(df(t;l) · r(t;i;k))[t in 0 to T-1]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int i = 0; i < size_r_in; i++) begin
          for (int k = 0; k < size_w_in; k++) begin
            scalar_operation_int = function_scalar_float_multiplier(vector_df_int[matrix_index(t, l)],
                                                                    matrix_r_input[tensor_index(t, i, k)]);

            tensor_k_output[tensor_index(l, i, k)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, tensor_k_output[tensor_index(l, i, k)]);
          end
        end
      end
    end

    return tensor_k_output;

  endfunction

  // Compute the model LSTM forget u trainer.
  function automatic matrix_buffer_t function_model_lstm_forget_u_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_f_input,  // Operand F in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_df_int;
    matrix_buffer_t                 vector_ds_int;
    matrix_buffer_t                 matrix_u_output;

    // df(t;l) = ds(t;l) o s(t-1;l) o f(t;l) o (1 - f(t;l))

    matrix_u_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_f_input[matrix_index(t, l)]);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_f_input[matrix_index(t, l)], scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_s_input[matrix_index(t, l)], scalar_operation_int);

        vector_df_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dU(l;m) = summation(df(t+1;l) · h(t;m))[t in 0 to T-1]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int m = 0; m < size_l_in; m++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_df_int[matrix_index(t, l)], vector_h_input[matrix_index(t, m)]);

          matrix_u_output[matrix_index(l, m)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_u_output[matrix_index(l, m)]);
        end
      end
    end

    return matrix_u_output;

  endfunction

  // Compute the model LSTM forget v trainer.
  function automatic matrix_buffer_t function_model_lstm_forget_v_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input matrix_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t vector_f_input,  // Operand F in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_df_int;
    matrix_buffer_t                 vector_ds_int;
    matrix_buffer_t                 matrix_v_output;

    // df(t;l) = ds(t;l) o s(t-1;l) o f(t;l) o (1 - f(t;l))

    matrix_v_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_f_input[matrix_index(t, l)]);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_f_input[matrix_index(t, l)], scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_s_input[matrix_index(t, l)], scalar_operation_int);

        vector_df_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dV(l;s) = summation(df(t;l) · xi(t;s))[t in 0 to T]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int s = 0; s < size_s_in; s++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_df_int[matrix_index(t, l)], vector_xi_input[matrix_index(t, s)]);

          matrix_v_output[matrix_index(l, s)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_v_output[matrix_index(l, s)]);
        end
      end
    end

    return matrix_v_output;

  endfunction

  // Compute the model LSTM forget d trainer.
  function automatic tensor_buffer_t function_model_lstm_forget_d_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input tensor_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input matrix_buffer_t vector_f_input,  // Operand F in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_df_int;
    matrix_buffer_t                 vector_ds_int;
    tensor_buffer_t                 tensor_d_output;

    // df(t;l) = ds(t;l) o s(t-1;l) o f(t;l) o (1 - f(t;l))

    tensor_d_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_f_input[matrix_index(t, l)]);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_f_input[matrix_index(t, l)], scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_s_input[matrix_index(t, l)], scalar_operation_int);

        vector_df_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dD(l;i;m) = summation(df(t;l) · rho(t;i;m))[t in 0 to T-1]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int i = 0; i < size_r_in; i++) begin
          for (int m = 0; m < size_m_in; m++) begin
            scalar_operation_int = function_scalar_float_multiplier(vector_df_int[matrix_index(t, l)],
                                                                    matrix_rho_input[tensor_index(t, i, m)]);

            tensor_d_output[tensor_index(l, i, m)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, tensor_d_output[tensor_index(l, i, m)]);
          end
        end
      end
    end

    return tensor_d_output;

  endfunction

  // Compute the model LSTM forget b trainer.
  function automatic vector_buffer_t function_model_lstm_forget_b_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_f_input,  // Operand F in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_df_int;
    matrix_buffer_t                 vector_ds_int;
    vector_buffer_t                 vector_b_output;

    // df(t;l) = ds(t;l) o s(t-1;l) o f(t;l) o (1 - f(t;l))

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_f_input[matrix_index(t, l)]);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_f_input[matrix_index(t, l)], scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_s_input[matrix_index(t, l)], scalar_operation_int);

        vector_df_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // db(l) = summation(df(t;l))[t in 0 to T]

    vector_b_output = function_vector_summation(size_l_in, size_t_in, vector_df_int);

    return vector_b_output;

  endfunction

  // Compute the model LSTM forget trainer.
  function automatic trainer_output_t function_model_lstm_forget_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_y_in,  // Extent along Y for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t vector_x_input,  // Operand X in vector storage.
    input tensor_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input matrix_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input tensor_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_f_input,  // Operand F in vector storage.
    input matrix_buffer_t vector_s_input);
    // Working values for matrix w output.
    matrix_buffer_t  matrix_w_output;
    tensor_buffer_t  tensor_k_output;
    matrix_buffer_t  matrix_u_output;
    matrix_buffer_t  matrix_v_output;
    tensor_buffer_t  tensor_d_output;
    vector_buffer_t  vector_b_output;
    trainer_output_t trainer_lstm_output;

    // TRAINER_STATE

    matrix_w_output = function_model_lstm_forget_w_trainer(size_t_in, size_x_in, size_l_in, vector_x_input,
                                                           vector_f_input, vector_s_input);

    tensor_k_output = function_model_lstm_forget_k_trainer(size_t_in, size_w_in, size_l_in, size_r_in, matrix_r_input,
                                                           vector_f_input, vector_s_input);

    tensor_d_output = function_model_lstm_forget_d_trainer(size_t_in, size_l_in, size_r_in, size_m_in, matrix_rho_input,
                                                           vector_f_input, vector_s_input);

    matrix_v_output = function_model_lstm_forget_v_trainer(size_t_in, size_l_in, size_s_in, vector_xi_input,
                                                           vector_f_input, vector_s_input);

    matrix_u_output =
      function_model_lstm_forget_u_trainer(size_t_in, size_l_in, vector_h_input, vector_f_input, vector_s_input);

    vector_b_output = function_model_lstm_forget_b_trainer(size_t_in, size_l_in, vector_f_input, vector_s_input);

    trainer_lstm_output.matrix_w_output = matrix_w_output;
    trainer_lstm_output.tensor_k_output = tensor_k_output;
    trainer_lstm_output.matrix_v_output = matrix_v_output;
    trainer_lstm_output.tensor_d_output = tensor_d_output;
    trainer_lstm_output.matrix_u_output = matrix_u_output;
    trainer_lstm_output.vector_b_output = vector_b_output;

    return trainer_lstm_output;

  endfunction

  // Compute the model LSTM input w trainer.
  function automatic matrix_buffer_t function_model_lstm_input_w_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_di_int;
    matrix_buffer_t                 vector_ds_int;
    matrix_buffer_t                 matrix_w_output;

    // di(t;l) = ds(t;l) o a(t;l) o i(t;l) o (1 - i(t;l))

    matrix_w_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_i_input[matrix_index(t, l)]);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_i_input[matrix_index(t, l)], scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_a_input[matrix_index(t, l)], scalar_operation_int);

        vector_di_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dW(l;x) = summation(di(t;l) · x(t;x))[t in 0 to T]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int x = 0; x < size_x_in; x++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_di_int[matrix_index(t, l)], vector_x_input[matrix_index(t, x)]);

          matrix_w_output[matrix_index(l, x)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_w_output[matrix_index(l, x)]);
        end
      end
    end

    return matrix_w_output;

  endfunction

  // Compute the model LSTM input k trainer.
  function automatic tensor_buffer_t function_model_lstm_input_k_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input tensor_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_di_int;
    matrix_buffer_t                 vector_ds_int;
    tensor_buffer_t                 tensor_k_output;

    // di(t;l) = ds(t;l) o a(t;l) o i(t;l) o (1 - i(t;l))

    tensor_k_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_i_input[matrix_index(t, l)]);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_i_input[matrix_index(t, l)], scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_a_input[matrix_index(t, l)], scalar_operation_int);

        vector_di_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dK(l;i;k) = summation(di(t;l) · r(t;i;k))[t in 0 to T-1]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int i = 0; i < size_r_in; i++) begin
          for (int k = 0; k < size_w_in; k++) begin
            scalar_operation_int = function_scalar_float_multiplier(vector_di_int[matrix_index(t, l)],
                                                                    matrix_r_input[tensor_index(t, i, k)]);

            tensor_k_output[tensor_index(l, i, k)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, tensor_k_output[tensor_index(l, i, k)]);
          end
        end
      end
    end

    return tensor_k_output;

  endfunction

  // Compute the model LSTM input u trainer.
  function automatic matrix_buffer_t function_model_lstm_input_u_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_di_int;
    matrix_buffer_t                 vector_ds_int;
    matrix_buffer_t                 matrix_u_output;

    // di(t;l) = ds(t;l) o a(t;l) o i(t;l) o (1 - i(t;l))

    matrix_u_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_i_input[matrix_index(t, l)]);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_i_input[matrix_index(t, l)], scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_a_input[matrix_index(t, l)], scalar_operation_int);

        vector_di_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dU(l;m) = summation(di(t+1;l) · h(t;m))[t in 0 to T-1]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int m = 0; m < size_l_in; m++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_di_int[matrix_index(t, l)], vector_h_input[matrix_index(t, m)]);

          matrix_u_output[matrix_index(l, m)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_u_output[matrix_index(l, m)]);
        end
      end
    end

    return matrix_u_output;

  endfunction

  // Compute the model LSTM input v trainer.
  function automatic matrix_buffer_t function_model_lstm_input_v_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input matrix_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_di_int;
    matrix_buffer_t                 vector_ds_int;
    matrix_buffer_t                 matrix_v_output;

    // di(t;l) = ds(t;l) o a(t;l) o i(t;l) o (1 - i(t;l))

    matrix_v_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_i_input[matrix_index(t, l)]);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_i_input[matrix_index(t, l)], scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_a_input[matrix_index(t, l)], scalar_operation_int);

        vector_di_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dV(l;s) = summation(di(t;l) · xi(t;s))[t in 0 to T]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int s = 0; s < size_s_in; s++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_di_int[matrix_index(t, l)], vector_xi_input[matrix_index(t, s)]);

          matrix_v_output[matrix_index(l, s)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_v_output[matrix_index(l, s)]);
        end
      end
    end

    return matrix_v_output;

  endfunction

  // Compute the model LSTM input d trainer.
  function automatic tensor_buffer_t function_model_lstm_input_d_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input tensor_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_di_int;
    matrix_buffer_t                 vector_ds_int;
    tensor_buffer_t                 tensor_d_output;

    // di(t;l) = ds(t;l) o a(t;l) o i(t;l) o (1 - i(t;l))

    tensor_d_output = '0;

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_i_input[matrix_index(t, l)]);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_i_input[matrix_index(t, l)], scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_a_input[matrix_index(t, l)], scalar_operation_int);

        vector_di_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // dD(l;i;m) = summation(di(t;l) · rho(t;i;m))[t in 0 to T-1]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int i = 0; i < size_r_in; i++) begin
          for (int m = 0; m < size_m_in; m++) begin
            scalar_operation_int = function_scalar_float_multiplier(vector_di_int[matrix_index(t, l)],
                                                                    matrix_rho_input[tensor_index(t, i, m)]);

            tensor_d_output[tensor_index(l, i, m)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, tensor_d_output[tensor_index(l, i, m)]);
          end
        end
      end
    end

    return tensor_d_output;

  endfunction

  // Compute the model LSTM input b trainer.
  function automatic vector_buffer_t function_model_lstm_input_b_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_di_int;
    matrix_buffer_t                 vector_ds_int;
    vector_buffer_t                 vector_b_output;

    // di(t;l) = ds(t;l) o a(t;l) o i(t;l) o (1 - i(t;l))

    vector_ds_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_s_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_i_input[matrix_index(t, l)]);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_i_input[matrix_index(t, l)], scalar_operation_int);

        scalar_operation_int =
          function_scalar_float_multiplier(vector_a_input[matrix_index(t, l)], scalar_operation_int);

        vector_di_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_ds_int[matrix_index(t, l)], scalar_operation_int);
      end
    end

    // db(l) = summation(di(t;l))[t in 0 to T]

    vector_b_output = function_vector_summation(size_l_in, size_t_in, vector_di_int);

    return vector_b_output;

  endfunction

  // Compute the model LSTM input trainer.
  function automatic trainer_output_t function_model_lstm_input_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_y_in,  // Extent along Y for this call.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Extent along N for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t vector_x_input,  // Operand X in vector storage.
    input tensor_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input matrix_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input tensor_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_i_input,  // Operand I in vector storage.
    input matrix_buffer_t vector_s_input);
    // Working values for matrix w output.
    matrix_buffer_t  matrix_w_output;
    tensor_buffer_t  tensor_k_output;
    matrix_buffer_t  matrix_u_output;
    matrix_buffer_t  matrix_v_output;
    tensor_buffer_t  tensor_d_output;
    vector_buffer_t  vector_b_output;
    trainer_output_t trainer_lstm_output;

    // TRAINER_STATE

    matrix_w_output = function_model_lstm_input_w_trainer(size_t_in, size_x_in, size_l_in, vector_x_input,
                                                          vector_a_input, vector_i_input, vector_s_input);

    tensor_k_output = function_model_lstm_input_k_trainer(size_t_in, size_w_in, size_l_in, size_r_in, matrix_r_input,
                                                          vector_a_input, vector_i_input, vector_s_input);

    tensor_d_output = function_model_lstm_input_d_trainer(size_t_in, size_l_in, size_r_in, size_m_in, matrix_rho_input,
                                                          vector_a_input, vector_i_input, vector_s_input);

    matrix_v_output = function_model_lstm_input_v_trainer(size_t_in, size_l_in, size_s_in, vector_xi_input,
                                                          vector_a_input, vector_i_input, vector_s_input);

    matrix_u_output = function_model_lstm_input_u_trainer(size_t_in, size_l_in, vector_h_input, vector_a_input,
                                                          vector_i_input, vector_s_input);

    vector_b_output =
      function_model_lstm_input_b_trainer(size_t_in, size_l_in, vector_a_input, vector_i_input, vector_s_input);

    trainer_lstm_output.matrix_w_output = matrix_w_output;
    trainer_lstm_output.tensor_k_output = tensor_k_output;
    trainer_lstm_output.matrix_v_output = matrix_v_output;
    trainer_lstm_output.tensor_d_output = tensor_d_output;
    trainer_lstm_output.matrix_u_output = matrix_u_output;
    trainer_lstm_output.vector_b_output = vector_b_output;

    return trainer_lstm_output;

  endfunction

  // Compute the model LSTM output w trainer.
  function automatic matrix_buffer_t function_model_lstm_output_w_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_x_input,  // Operand X in vector storage.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_o_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    logic           [DATA_SIZE-1:0] scalar_first_operation_int;
    logic           [DATA_SIZE-1:0] scalar_second_operation_int;
    matrix_buffer_t                 vector_dh_int;
    matrix_buffer_t                 vector_do_int;
    matrix_buffer_t                 matrix_w_output;

    // do(t;l) = dh(t;l) o tanh(a(t;l)) o o(t;l) o (1 - o(t;l))

    matrix_w_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_first_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_o_input[matrix_index(t, l)]);

        scalar_first_operation_int =
          function_scalar_float_multiplier(vector_o_input[matrix_index(t, l)], scalar_first_operation_int);

        scalar_second_operation_int = function_scalar_tanh(vector_a_input[matrix_index(t, l)]);

        scalar_first_operation_int =
          function_scalar_float_multiplier(scalar_first_operation_int, scalar_second_operation_int);

        vector_do_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], scalar_first_operation_int);
      end
    end

    // dW(l;x) = summation(do(t;l) · x(t;x))[t in 0 to T]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int x = 0; x < size_x_in; x++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_do_int[matrix_index(t, l)], vector_x_input[matrix_index(t, x)]);

          matrix_w_output[matrix_index(l, x)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_w_output[matrix_index(l, x)]);
        end
      end
    end

    return matrix_w_output;

  endfunction

  // Compute the model LSTM output k trainer.
  function automatic tensor_buffer_t function_model_lstm_output_k_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input tensor_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_o_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    logic           [DATA_SIZE-1:0] scalar_first_operation_int;
    logic           [DATA_SIZE-1:0] scalar_second_operation_int;
    matrix_buffer_t                 vector_dh_int;
    matrix_buffer_t                 vector_do_int;
    tensor_buffer_t                 tensor_k_output;

    // do(t;l) = dh(t;l) o tanh(a(t;l)) o o(t;l) o (1 - o(t;l))

    tensor_k_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_first_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_o_input[matrix_index(t, l)]);

        scalar_first_operation_int =
          function_scalar_float_multiplier(vector_o_input[matrix_index(t, l)], scalar_first_operation_int);

        scalar_second_operation_int = function_scalar_tanh(vector_a_input[matrix_index(t, l)]);

        scalar_first_operation_int =
          function_scalar_float_multiplier(scalar_first_operation_int, scalar_second_operation_int);

        vector_do_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], scalar_first_operation_int);
      end
    end

    // dK(l;i;k) = summation(do(t;l) · r(t;i;k))[t in 0 to T-1]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int i = 0; i < size_r_in; i++) begin
          for (int k = 0; k < size_w_in; k++) begin
            scalar_operation_int = function_scalar_float_multiplier(vector_do_int[matrix_index(t, l)],
                                                                    matrix_r_input[tensor_index(t, i, k)]);

            tensor_k_output[tensor_index(l, i, k)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, tensor_k_output[tensor_index(l, i, k)]);
          end
        end
      end
    end

    return tensor_k_output;

  endfunction

  // Compute the model LSTM output u trainer.
  function automatic matrix_buffer_t function_model_lstm_output_u_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_o_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    logic           [DATA_SIZE-1:0] scalar_first_operation_int;
    logic           [DATA_SIZE-1:0] scalar_second_operation_int;
    matrix_buffer_t                 vector_dh_int;
    matrix_buffer_t                 vector_do_int;
    matrix_buffer_t                 matrix_u_output;

    // do(t;l) = dh(t;l) o tanh(a(t;l)) o o(t;l) o (1 - o(t;l))

    matrix_u_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_first_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_o_input[matrix_index(t, l)]);

        scalar_first_operation_int =
          function_scalar_float_multiplier(vector_o_input[matrix_index(t, l)], scalar_first_operation_int);

        scalar_second_operation_int = function_scalar_tanh(vector_a_input[matrix_index(t, l)]);

        scalar_first_operation_int =
          function_scalar_float_multiplier(scalar_first_operation_int, scalar_second_operation_int);

        vector_do_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], scalar_first_operation_int);
      end
    end

    // dU(l;m) = summation(do(t+1;l) · h(t;m))[t in 0 to T-1]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int m = 0; m < size_l_in; m++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_do_int[matrix_index(t, l)], vector_h_input[matrix_index(t, m)]);

          matrix_u_output[matrix_index(l, m)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_u_output[matrix_index(l, m)]);
        end
      end
    end

    return matrix_u_output;

  endfunction

  // Compute the model LSTM output v trainer.
  function automatic matrix_buffer_t function_model_lstm_output_v_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input matrix_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_o_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    logic           [DATA_SIZE-1:0] scalar_first_operation_int;
    logic           [DATA_SIZE-1:0] scalar_second_operation_int;
    matrix_buffer_t                 vector_dh_int;
    matrix_buffer_t                 vector_do_int;
    matrix_buffer_t                 matrix_v_output;

    // do(t;l) = dh(t;l) o tanh(a(t;l)) o o(t;l) o (1 - o(t;l))

    matrix_v_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_first_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_o_input[matrix_index(t, l)]);

        scalar_first_operation_int =
          function_scalar_float_multiplier(vector_o_input[matrix_index(t, l)], scalar_first_operation_int);

        scalar_second_operation_int = function_scalar_tanh(vector_a_input[matrix_index(t, l)]);

        scalar_first_operation_int =
          function_scalar_float_multiplier(scalar_first_operation_int, scalar_second_operation_int);

        vector_do_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], scalar_first_operation_int);
      end
    end

    // dV(l;s) = summation(do(t;l) · xi(t;s))[t in 0 to T]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int s = 0; s < size_s_in; s++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_do_int[matrix_index(t, l)], vector_xi_input[matrix_index(t, s)]);

          matrix_v_output[matrix_index(l, s)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_v_output[matrix_index(l, s)]);
        end
      end
    end

    return matrix_v_output;

  endfunction

  // Compute the model LSTM output d trainer.
  function automatic tensor_buffer_t function_model_lstm_output_d_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input tensor_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_o_input);
    // Operation selector for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    logic           [DATA_SIZE-1:0] scalar_first_operation_int;
    logic           [DATA_SIZE-1:0] scalar_second_operation_int;
    matrix_buffer_t                 vector_dh_int;
    matrix_buffer_t                 vector_do_int;
    tensor_buffer_t                 tensor_d_output;

    // do(t;l) = dh(t;l) o tanh(a(t;l)) o o(t;l) o (1 - o(t;l))

    tensor_d_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_first_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_o_input[matrix_index(t, l)]);

        scalar_first_operation_int =
          function_scalar_float_multiplier(vector_o_input[matrix_index(t, l)], scalar_first_operation_int);

        scalar_second_operation_int = function_scalar_tanh(vector_a_input[matrix_index(t, l)]);

        scalar_first_operation_int =
          function_scalar_float_multiplier(scalar_first_operation_int, scalar_second_operation_int);

        vector_do_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], scalar_first_operation_int);
      end
    end

    // dD(l;i;m) = summation(do(t;l) · rho(t;i;m))[t in 0 to T-1]

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int i = 0; i < size_r_in; i++) begin
          for (int m = 0; m < size_m_in; m++) begin
            scalar_operation_int = function_scalar_float_multiplier(vector_do_int[matrix_index(t, l)],
                                                                    matrix_rho_input[tensor_index(t, i, m)]);

            tensor_d_output[tensor_index(l, i, m)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, tensor_d_output[tensor_index(l, i, m)]);
          end
        end
      end
    end

    return tensor_d_output;

  endfunction

  // Compute the model LSTM output b trainer.
  function automatic vector_buffer_t function_model_lstm_output_b_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_o_input);
    // Intermediate data for the scalar calculation.
    logic           [DATA_SIZE-1:0] scalar_first_operation_int;
    logic           [DATA_SIZE-1:0] scalar_second_operation_int;
    matrix_buffer_t                 vector_dh_int;
    matrix_buffer_t                 vector_do_int;
    vector_buffer_t                 vector_b_output;

    // do(t;l) = dh(t;l) o tanh(a(t;l)) o o(t;l) o (1 - o(t;l))

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        scalar_first_operation_int = function_scalar_float_adder(1'b1, ONE_DATA, vector_o_input[matrix_index(t, l)]);

        scalar_first_operation_int =
          function_scalar_float_multiplier(vector_o_input[matrix_index(t, l)], scalar_first_operation_int);

        scalar_second_operation_int = function_scalar_tanh(vector_a_input[matrix_index(t, l)]);

        scalar_first_operation_int =
          function_scalar_float_multiplier(scalar_first_operation_int, scalar_second_operation_int);

        vector_do_int[matrix_index(t, l)] =
          function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], scalar_first_operation_int);
      end
    end

    // db(l) = summation(do(t;l))[t in 0 to T]

    vector_b_output = function_vector_summation(size_l_in, size_t_in, vector_do_int);

    return vector_b_output;

  endfunction

  // Compute the model LSTM output trainer.
  function automatic trainer_output_t function_model_lstm_output_trainer(

    input logic [CONTROL_SIZE-1:0] size_t_in,  // Extent along T for this call.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Extent along X for this call.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Extent along W for this call.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Extent along L for this call.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Extent along R for this call.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Extent along S for this call.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Extent along M for this call.
    input matrix_buffer_t vector_x_input,  // Operand X in vector storage.
    input tensor_buffer_t matrix_r_input,  // Operand R in matrix storage.
    input matrix_buffer_t vector_xi_input,  // Operand XI in vector storage.
    input tensor_buffer_t matrix_rho_input,  // Operand RHO in matrix storage.
    input matrix_buffer_t vector_h_input,  // Operand H in vector storage.
    input matrix_buffer_t vector_a_input,  // Operand A in vector storage.
    input matrix_buffer_t vector_o_input);
    // Working values for matrix w output.
    matrix_buffer_t  matrix_w_output;
    tensor_buffer_t  tensor_k_output;
    matrix_buffer_t  matrix_u_output;
    matrix_buffer_t  matrix_v_output;
    tensor_buffer_t  tensor_d_output;
    vector_buffer_t  vector_b_output;
    trainer_output_t trainer_lstm_output;

    // TRAINER_STATE

    matrix_w_output = function_model_lstm_output_w_trainer(size_t_in, size_x_in, size_l_in, vector_x_input,
                                                           vector_h_input, vector_a_input, vector_o_input);

    tensor_k_output = function_model_lstm_output_k_trainer(size_t_in, size_w_in, size_l_in, size_r_in, matrix_r_input,
                                                           vector_h_input, vector_a_input, vector_o_input);

    tensor_d_output = function_model_lstm_output_d_trainer(size_t_in, size_l_in, size_r_in, size_m_in, matrix_rho_input,
                                                           vector_h_input, vector_a_input, vector_o_input);

    matrix_v_output = function_model_lstm_output_v_trainer(size_t_in, size_l_in, size_s_in, vector_xi_input,
                                                           vector_h_input, vector_a_input, vector_o_input);

    matrix_u_output =
      function_model_lstm_output_u_trainer(size_t_in, size_l_in, vector_h_input, vector_a_input, vector_o_input);

    vector_b_output =
      function_model_lstm_output_b_trainer(size_t_in, size_l_in, vector_h_input, vector_a_input, vector_o_input);

    trainer_lstm_output.matrix_w_output = matrix_w_output;
    trainer_lstm_output.tensor_k_output = tensor_k_output;
    trainer_lstm_output.matrix_v_output = matrix_v_output;
    trainer_lstm_output.tensor_d_output = tensor_d_output;
    trainer_lstm_output.matrix_u_output = matrix_u_output;
    trainer_lstm_output.vector_b_output = vector_b_output;

    return trainer_lstm_output;

  endfunction

endpackage
