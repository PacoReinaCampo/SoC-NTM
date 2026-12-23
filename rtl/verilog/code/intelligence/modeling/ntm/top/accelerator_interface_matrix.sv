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

// Project the hidden state onto the per-head NTM interface matrix.
module accelerator_interface_matrix #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the interface matrix.
  input       start,
  output wire ready,

  // Weight
  // Transfer strobes for the U input.
  input u_in_i_enable,
  input u_in_m_enable,
  input u_in_l_enable,

  // Transfer strobes for the U output.
  output wire u_out_i_enable,
  output wire u_out_m_enable,
  output wire u_out_l_enable,

  // Hidden State
  input h_in_i_enable,
  input h_in_l_enable,

  // Transfer strobes for the H output.
  output wire h_out_i_enable,
  output wire h_out_l_enable,

  // Interface
  // Transfer strobes for the RHO output.
  output wire rho_out_i_enable,
  output wire rho_out_m_enable,

  // DATA
  // Dimension limits for the interface matrix.
  input [CONTROL_SIZE-1:0] size_m_in,
  input [CONTROL_SIZE-1:0] size_r_in,
  input [CONTROL_SIZE-1:0] size_l_in,

  // Input data for the U channel.
  input [DATA_SIZE-1:0] u_in,

  // Input data for the H channel.
  input [DATA_SIZE-1:0] h_in,

  // Output data for the RHO channel.
  output wire [DATA_SIZE-1:0] rho_out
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

  // TENSOR MATRIX PRODUCT
  // CONTROL
  // Request and completion handshake for the tensor matrix product.
  wire start_tensor_matrix_product;
  wire ready_tensor_matrix_product;

  // Transfer strobes for the operand A input.
  wire data_a_in_i_enable_tensor_matrix_product;
  wire data_a_in_j_enable_tensor_matrix_product;
  wire data_a_in_k_enable_tensor_matrix_product;
  wire data_b_in_i_enable_tensor_matrix_product;
  wire data_b_in_j_enable_tensor_matrix_product;

  // Enable transfers on the data i path.
  wire data_i_enable_tensor_matrix_product;
  wire data_j_enable_tensor_matrix_product;
  wire data_k_enable_tensor_matrix_product;

  // Transfer strobes for the data output.
  wire data_out_i_enable_tensor_matrix_product;
  wire data_out_j_enable_tensor_matrix_product;

  // DATA
  // Dimension limits for the interface matrix.
  wire [CONTROL_SIZE-1:0] size_a_i_in_tensor_matrix_product;
  wire [CONTROL_SIZE-1:0] size_a_j_in_tensor_matrix_product;
  wire [CONTROL_SIZE-1:0] size_a_k_in_tensor_matrix_product;
  wire [CONTROL_SIZE-1:0] size_b_i_in_tensor_matrix_product;
  wire [CONTROL_SIZE-1:0] size_b_j_in_tensor_matrix_product;
  wire [   DATA_SIZE-1:0] data_a_in_tensor_matrix_product;
  wire [   DATA_SIZE-1:0] data_b_in_tensor_matrix_product;
  wire [   DATA_SIZE-1:0] data_out_tensor_matrix_product;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // rho(t;i;m) = U(i;m;l)·h(t;i;l)

  // ASSIGNATIONS
  // CONTROL
  assign start_tensor_matrix_product = start;

  assign ready = ready_tensor_matrix_product;

  assign data_a_in_i_enable_tensor_matrix_product = u_in_i_enable;
  assign data_a_in_j_enable_tensor_matrix_product = u_in_m_enable;
  assign data_a_in_k_enable_tensor_matrix_product = u_in_l_enable;

  assign data_b_in_i_enable_tensor_matrix_product = h_in_i_enable;
  assign data_b_in_j_enable_tensor_matrix_product = h_in_l_enable;

  assign u_out_i_enable = data_i_enable_tensor_matrix_product;
  assign u_out_m_enable = data_j_enable_tensor_matrix_product;
  assign u_out_l_enable = data_k_enable_tensor_matrix_product;

  // The hidden stream may stall independently of the projection weights.
  reg                    hidden_active;
  reg [CONTROL_SIZE-1:0] hidden_col;
  reg [CONTROL_SIZE-1:0] hidden_head;

  // Sequence the interface matrix operations.
  always @(posedge clk or negedge rst) begin : p_control
    if (!rst) begin
      hidden_active <= 0;
      hidden_col    <= 0;
      hidden_head   <= 0;
    end else if (start) begin
      hidden_active <= 1;
      hidden_col    <= 0;
      hidden_head   <= 0;
    end else if (hidden_active && h_in_l_enable && (hidden_col != 0 || h_in_i_enable)) begin
      if (hidden_col == size_l_in - 1'b1) begin
        hidden_col <= 0;
        if (hidden_head == size_r_in - 1'b1) hidden_active <= 0;
        else hidden_head <= hidden_head + 1'b1;
      end else hidden_col <= hidden_col + 1'b1;
    end
  end

  assign h_out_i_enable = hidden_active && hidden_col == 0;
  assign h_out_l_enable = hidden_active;

  assign rho_out_i_enable = data_out_i_enable_tensor_matrix_product;
  assign rho_out_m_enable = data_out_j_enable_tensor_matrix_product;

  // DATA
  assign size_a_i_in_tensor_matrix_product = size_r_in;
  assign size_a_j_in_tensor_matrix_product = size_m_in;
  assign size_a_k_in_tensor_matrix_product = size_l_in;
  assign size_b_i_in_tensor_matrix_product = size_r_in;
  assign size_b_j_in_tensor_matrix_product = size_l_in;
  assign data_a_in_tensor_matrix_product   = u_in;
  assign data_b_in_tensor_matrix_product   = h_in;

  assign rho_out = data_out_tensor_matrix_product;

  // TENSOR MATRIX PRODUCT
  accelerator_tensor_matrix_product #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) tensor_matrix_product (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .start(start_tensor_matrix_product),
    .ready(ready_tensor_matrix_product),

    .data_a_in_i_enable(data_a_in_i_enable_tensor_matrix_product),
    .data_a_in_j_enable(data_a_in_j_enable_tensor_matrix_product),
    .data_a_in_k_enable(data_a_in_k_enable_tensor_matrix_product),
    .data_b_in_i_enable(data_b_in_i_enable_tensor_matrix_product),
    .data_b_in_j_enable(data_b_in_j_enable_tensor_matrix_product),

    .data_i_enable(data_i_enable_tensor_matrix_product),
    .data_j_enable(data_j_enable_tensor_matrix_product),
    .data_k_enable(data_k_enable_tensor_matrix_product),

    .data_out_i_enable(data_out_i_enable_tensor_matrix_product),
    .data_out_j_enable(data_out_j_enable_tensor_matrix_product),

    // DATA
    .size_a_i_in(size_a_i_in_tensor_matrix_product),
    .size_a_j_in(size_a_j_in_tensor_matrix_product),
    .size_a_k_in(size_a_k_in_tensor_matrix_product),
    .size_b_i_in(size_b_i_in_tensor_matrix_product),
    .size_b_j_in(size_b_j_in_tensor_matrix_product),
    .data_a_in  (data_a_in_tensor_matrix_product),
    .data_b_in  (data_b_in_tensor_matrix_product),
    .data_out   (data_out_tensor_matrix_product)
  );

endmodule
