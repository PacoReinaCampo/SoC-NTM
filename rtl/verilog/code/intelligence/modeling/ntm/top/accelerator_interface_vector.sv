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

// Project the hidden state onto the shared NTM interface vector.
module accelerator_interface_vector #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the interface vector.
  input       start,
  output wire ready,

  // Weight
  // Transfer strobes for the U input.
  input u_in_s_enable,
  input u_in_l_enable,

  // Transfer strobes for the U output.
  output wire u_out_s_enable,
  output wire u_out_l_enable,

  // Hidden State
  input h_in_enable,

  // Transfer strobes for the H output.
  output wire h_out_enable,

  // Interface
  // Transfer strobes for the XI output.
  output wire xi_out_enable,

  // DATA
  // Dimension limits for the interface vector.
  input [CONTROL_SIZE-1:0] size_s_in,
  input [CONTROL_SIZE-1:0] size_l_in,

  // Input data for the U channel.
  input [DATA_SIZE-1:0] u_in,

  // Input data for the H channel.
  input [DATA_SIZE-1:0] h_in,

  // Output data for the XI channel.
  output wire [DATA_SIZE-1:0] xi_out
);

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX VECTOR PRODUCT
  // CONTROL
  // Request and completion handshake for the matrix vector product.
  wire start_matrix_vector_product;
  wire ready_matrix_vector_product;

  // Transfer strobes for the operand A input.
  wire data_a_in_i_enable_matrix_vector_product;
  wire data_a_in_j_enable_matrix_vector_product;
  wire data_b_in_enable_matrix_vector_product;

  // Enable transfers on the data i path.
  wire data_i_enable_matrix_vector_product;
  wire data_j_enable_matrix_vector_product;

  // Transfer strobes for the data output.
  wire data_out_enable_matrix_vector_product;

  // DATA
  // Dimension limits for the interface vector.
  wire [CONTROL_SIZE-1:0] size_a_i_in_matrix_vector_product;
  wire [CONTROL_SIZE-1:0] size_a_j_in_matrix_vector_product;
  wire [CONTROL_SIZE-1:0] size_b_in_matrix_vector_product;
  wire [   DATA_SIZE-1:0] data_a_in_matrix_vector_product;
  wire [   DATA_SIZE-1:0] data_b_in_matrix_vector_product;
  wire [   DATA_SIZE-1:0] data_out_matrix_vector_product;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // xi(t;s) = U(s;l)·h(t;l)

  // ASSIGNATIONS
  // CONTROL
  assign start_matrix_vector_product = start;

  assign ready = ready_matrix_vector_product;

  assign data_a_in_i_enable_matrix_vector_product = u_in_s_enable;
  assign data_a_in_j_enable_matrix_vector_product = u_in_l_enable;

  assign data_b_in_enable_matrix_vector_product = h_in_enable;

  assign u_out_s_enable = data_i_enable_matrix_vector_product;
  assign u_out_l_enable = data_j_enable_matrix_vector_product;

  // The hidden stream may stall independently of the projection weights.
  reg                    hidden_active;
  reg [CONTROL_SIZE-1:0] hidden_col;

  // Sequence the interface vector operations.
  always @(posedge clk or negedge rst) begin : p_control
    if (!rst) begin
      hidden_active <= 0;
      hidden_col    <= 0;
    end else if (start) begin
      hidden_active <= 1;
      hidden_col    <= 0;
    end else if (hidden_active && h_in_enable) begin
      if (hidden_col == size_l_in - 1'b1) begin
        hidden_col    <= 0;
        hidden_active <= 0;
      end else hidden_col <= hidden_col + 1'b1;
    end
  end

  assign h_out_enable = hidden_active;

  assign xi_out_enable = data_out_enable_matrix_vector_product;

  // DATA
  assign size_a_i_in_matrix_vector_product = size_s_in;
  assign size_a_j_in_matrix_vector_product = size_l_in;
  assign size_b_in_matrix_vector_product   = size_l_in;
  assign data_a_in_matrix_vector_product   = u_in;
  assign data_b_in_matrix_vector_product   = h_in;

  assign xi_out = data_out_matrix_vector_product;

  // MATRIX VECTOR PRODUCT
  accelerator_matrix_vector_product #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) matrix_vector_product (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_matrix_vector_product),
    .ready(ready_matrix_vector_product),

    .data_a_in_i_enable(data_a_in_i_enable_matrix_vector_product),
    .data_a_in_j_enable(data_a_in_j_enable_matrix_vector_product),
    .data_b_in_enable  (data_b_in_enable_matrix_vector_product),

    .data_i_enable(data_i_enable_matrix_vector_product),
    .data_j_enable(data_j_enable_matrix_vector_product),

    .data_out_enable(data_out_enable_matrix_vector_product),

    // DATA
    .size_a_i_in(size_a_i_in_matrix_vector_product),
    .size_a_j_in(size_a_j_in_matrix_vector_product),
    .size_b_in  (size_b_in_matrix_vector_product),
    .data_a_in  (data_a_in_matrix_vector_product),
    .data_b_in  (data_b_in_matrix_vector_product),
    .data_out   (data_out_matrix_vector_product)
  );

endmodule
