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

module accelerator_interface_matrix #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input       START,
  output wire READY,

  // Weight
  input U_IN_I_ENABLE,
  input U_IN_M_ENABLE,
  input U_IN_L_ENABLE,

  output wire U_OUT_I_ENABLE,
  output wire U_OUT_M_ENABLE,
  output wire U_OUT_L_ENABLE,

  // Hidden State
  input H_IN_I_ENABLE,
  input H_IN_L_ENABLE,

  output wire H_OUT_I_ENABLE,
  output wire H_OUT_L_ENABLE,

  // Interface
  output wire RHO_OUT_I_ENABLE,
  output wire RHO_OUT_M_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_M_IN,
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,

  input [DATA_SIZE-1:0] U_IN,

  input [DATA_SIZE-1:0] H_IN,

  output wire [DATA_SIZE-1:0] RHO_OUT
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
  wire                    start_tensor_matrix_product;
  wire                    ready_tensor_matrix_product;

  wire                    data_a_in_i_enable_tensor_matrix_product;
  wire                    data_a_in_j_enable_tensor_matrix_product;
  wire                    data_a_in_k_enable_tensor_matrix_product;
  wire                    data_b_in_i_enable_tensor_matrix_product;
  wire                    data_b_in_j_enable_tensor_matrix_product;

  wire                    data_i_enable_tensor_matrix_product;
  wire                    data_j_enable_tensor_matrix_product;
  wire                    data_k_enable_tensor_matrix_product;

  wire                    data_out_i_enable_tensor_matrix_product;
  wire                    data_out_j_enable_tensor_matrix_product;

  // DATA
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
  assign start_tensor_matrix_product              = START;

  assign READY                                    = ready_tensor_matrix_product;

  assign data_a_in_i_enable_tensor_matrix_product = U_IN_I_ENABLE;
  assign data_a_in_j_enable_tensor_matrix_product = U_IN_M_ENABLE;
  assign data_a_in_k_enable_tensor_matrix_product = U_IN_L_ENABLE;

  assign data_b_in_i_enable_tensor_matrix_product = H_IN_I_ENABLE;
  assign data_b_in_j_enable_tensor_matrix_product = H_IN_L_ENABLE;

  assign U_OUT_I_ENABLE                           = data_i_enable_tensor_matrix_product;
  assign U_OUT_M_ENABLE                           = data_j_enable_tensor_matrix_product;
  assign U_OUT_L_ENABLE                           = data_k_enable_tensor_matrix_product;

  // The hidden stream may stall independently of the projection weights.
  reg hidden_active;
  reg [CONTROL_SIZE-1:0] hidden_col, hidden_head;

  always @(posedge CLK or negedge RST) begin
    if (!RST) begin
      hidden_active <= 0;
      hidden_col <= 0;
      hidden_head <= 0;
    end else if (START) begin
      hidden_active <= 1;
      hidden_col <= 0;
      hidden_head <= 0;
    end else if (hidden_active && H_IN_L_ENABLE && (hidden_col != 0 || H_IN_I_ENABLE)) begin
      if (hidden_col == SIZE_L_IN - 1'b1) begin
        hidden_col <= 0;
        if (hidden_head == SIZE_R_IN - 1'b1) hidden_active <= 0;
        else hidden_head <= hidden_head + 1'b1;
      end else hidden_col <= hidden_col + 1'b1;
    end
  end

  assign H_OUT_I_ENABLE = hidden_active && hidden_col == 0;
  assign H_OUT_L_ENABLE = hidden_active;

  assign RHO_OUT_I_ENABLE                         = data_out_i_enable_tensor_matrix_product;
  assign RHO_OUT_M_ENABLE                         = data_out_j_enable_tensor_matrix_product;

  // DATA
  assign size_a_i_in_tensor_matrix_product        = SIZE_R_IN;
  assign size_a_j_in_tensor_matrix_product        = SIZE_M_IN;
  assign size_a_k_in_tensor_matrix_product        = SIZE_L_IN;
  assign size_b_i_in_tensor_matrix_product        = SIZE_R_IN;
  assign size_b_j_in_tensor_matrix_product        = SIZE_L_IN;
  assign data_a_in_tensor_matrix_product          = U_IN;
  assign data_b_in_tensor_matrix_product          = H_IN;

  assign RHO_OUT                                  = data_out_tensor_matrix_product;

  // TENSOR MATRIX PRODUCT
  accelerator_tensor_matrix_product #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) tensor_matrix_product (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_tensor_matrix_product),
    .READY(ready_tensor_matrix_product),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_tensor_matrix_product),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_tensor_matrix_product),
    .DATA_A_IN_K_ENABLE(data_a_in_k_enable_tensor_matrix_product),
    .DATA_B_IN_I_ENABLE(data_b_in_i_enable_tensor_matrix_product),
    .DATA_B_IN_J_ENABLE(data_b_in_j_enable_tensor_matrix_product),

    .DATA_I_ENABLE(data_i_enable_tensor_matrix_product),
    .DATA_J_ENABLE(data_j_enable_tensor_matrix_product),
    .DATA_K_ENABLE(data_k_enable_tensor_matrix_product),

    .DATA_OUT_I_ENABLE(data_out_i_enable_tensor_matrix_product),
    .DATA_OUT_J_ENABLE(data_out_j_enable_tensor_matrix_product),

    // DATA
    .SIZE_A_I_IN(size_a_i_in_tensor_matrix_product),
    .SIZE_A_J_IN(size_a_j_in_tensor_matrix_product),
    .SIZE_A_K_IN(size_a_k_in_tensor_matrix_product),
    .SIZE_B_I_IN(size_b_i_in_tensor_matrix_product),
    .SIZE_B_J_IN(size_b_j_in_tensor_matrix_product),
    .DATA_A_IN  (data_a_in_tensor_matrix_product),
    .DATA_B_IN  (data_b_in_tensor_matrix_product),
    .DATA_OUT   (data_out_tensor_matrix_product)
  );

endmodule
