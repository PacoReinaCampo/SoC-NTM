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

module accelerator_tensor_matrix_product #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input DATA_A_IN_I_ENABLE,
  input DATA_A_IN_J_ENABLE,
  input DATA_A_IN_K_ENABLE,
  input DATA_B_IN_I_ENABLE,
  input DATA_B_IN_J_ENABLE,

  output wire DATA_I_ENABLE,
  output wire DATA_J_ENABLE,
  output wire DATA_K_ENABLE,

  output reg DATA_OUT_I_ENABLE,
  output reg DATA_OUT_J_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_A_I_IN,
  input [CONTROL_SIZE-1:0] SIZE_A_J_IN,
  input [CONTROL_SIZE-1:0] SIZE_A_K_IN,
  input [CONTROL_SIZE-1:0] SIZE_B_I_IN,
  input [CONTROL_SIZE-1:0] SIZE_B_J_IN,

  input      [DATA_SIZE-1:0] DATA_A_IN,
  input      [DATA_SIZE-1:0] DATA_B_IN,
  output reg [DATA_SIZE-1:0] DATA_OUT
);

  // Per-head dot products A[i,j,:] * B[i,:].
  typedef enum logic [2:0] {
    IDLE, LOAD_INPUTS, DOT_PRODUCT, NEXT_TERM, PUBLISH,
    WAIT_MUL, WAIT_ADD
  } state_t;
  state_t state, resume_state;
  reg [1:0] active;
  reg [1:0] last_l;
  reg [3:0] last_m;
  reg [1:0] last_r;
  reg [1:0] load_mat0;
  reg [3:0] load_mat1;
  reg [1:0] load_mat2;
  reg [1:0] load_vec0;
  reg [1:0] load_vec1;
  reg [1:0] head_idx, col_idx;
  reg [3:0] m_idx;
  reg [63:0] vec_ram [0:15];
  reg [63:0] mat_ram [0:255];

  reg [63:0] acc, left_arg, right_arg;
  reg launch_add, launch_mul, accumulate;
  wire sum_ready, product_ready;
  wire [63:0] sum, product;

  accelerator_scalar_float_adder add_unit (
    .CLK(CLK),
    .RST(RST),
    .START(launch_add),
    .READY(sum_ready),
    .OPERATION(1'b0),
    .DATA_A_IN(left_arg),
    .DATA_B_IN(right_arg),
    .DATA_OUT(sum),
    .OVERFLOW_OUT()
  );

  accelerator_scalar_float_multiplier mul_unit (
    .CLK(CLK),
    .RST(RST),
    .START(launch_mul),
    .READY(product_ready),
    .DATA_A_IN(left_arg),
    .DATA_B_IN(right_arg),
    .DATA_OUT(product),
    .OVERFLOW_OUT()
  );

  // Each bank accepts one word on its innermost enable. Outer enables mark boundaries.
  assign DATA_I_ENABLE = (load_mat1 == 0 && load_mat2 == 0 ? active[0] : 0);
  assign DATA_J_ENABLE = (load_mat2 == 0 ? active[0] : 0);
  assign DATA_K_ENABLE = active[0];

  always @(posedge CLK) begin
    if (active[0] && DATA_A_IN_K_ENABLE && (load_mat1 != 0 || load_mat2 != 0 || DATA_A_IN_I_ENABLE) && (load_mat2 != 0 || DATA_A_IN_J_ENABLE)) begin
      mat_ram[{load_mat0, load_mat1, load_mat2}] <= DATA_A_IN;
    end
    if (active[1] && DATA_B_IN_J_ENABLE && (load_vec1 != 0 || DATA_B_IN_I_ENABLE)) begin
      vec_ram[{load_vec0, load_vec1}] <= DATA_B_IN;
    end
  end

  always @(posedge CLK or negedge RST) begin
    if (!RST) begin
      state <= IDLE;
      active <= 0;
      READY <= 0;
      launch_mul <= 0;
      launch_add <= 0;
      accumulate <= 0;
      DATA_OUT_I_ENABLE <= 0;
      DATA_OUT_J_ENABLE <= 0;
      DATA_OUT <= 64'h0000000000000000;
    end else begin
      READY <= 0;
      launch_mul <= 0;
      launch_add <= 0;
      DATA_OUT_I_ENABLE <= 0;
      DATA_OUT_J_ENABLE <= 0;
      case (state)
        IDLE: begin
          if (START) begin
            last_l <= 2'(SIZE_A_K_IN - 4'd1);
            last_m <= 4'(SIZE_A_J_IN - 4'd1);
            last_r <= 2'(SIZE_A_I_IN - 4'd1);
            active <= 2'b11;
            load_mat0 <= 0;
            load_mat1 <= 0;
            load_mat2 <= 0;
            load_vec0 <= 0;
            load_vec1 <= 0;
            head_idx <= 0;
            col_idx <= 0;
            m_idx <= 0;
            acc <= 64'h0000000000000000;
            state <= LOAD_INPUTS;
          end
        end
        LOAD_INPUTS: begin
          if (active[0] && DATA_A_IN_K_ENABLE && (load_mat1 != 0 || load_mat2 != 0 || DATA_A_IN_I_ENABLE) && (load_mat2 != 0 || DATA_A_IN_J_ENABLE)) begin
            if (load_mat2 == last_l) begin
              load_mat2 <= 0;
              if (load_mat1 == last_m) begin
                load_mat1 <= 0;
                if (load_mat0 == last_r) begin
                  load_mat0 <= 0;
                  active[0] <= 0;
                end else begin
                  load_mat0 <= load_mat0 + 1;
                end
              end else begin
                load_mat1 <= load_mat1 + 1;
              end
            end else begin
              load_mat2 <= load_mat2 + 1;
            end
          end
          if (active[1] && DATA_B_IN_J_ENABLE && (load_vec1 != 0 || DATA_B_IN_I_ENABLE)) begin
            if (load_vec1 == last_l) begin
              load_vec1 <= 0;
              if (load_vec0 == last_r) begin
                load_vec0 <= 0;
                active[1] <= 0;
              end else begin
                load_vec0 <= load_vec0 + 1;
              end
            end else begin
              load_vec1 <= load_vec1 + 1;
            end
          end
          if (active == 0) begin
            state <= DOT_PRODUCT;
          end
        end
        DOT_PRODUCT: begin
          left_arg <= mat_ram[{head_idx, m_idx, col_idx}];
          right_arg <= vec_ram[{head_idx, col_idx}];
          launch_mul <= 1;
          resume_state <= NEXT_TERM;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        NEXT_TERM: begin
          if (col_idx == last_l) begin
            col_idx <= 0;
            state <= PUBLISH;
          end else begin
            col_idx <= col_idx + 1;
            state <= DOT_PRODUCT;
          end
        end
        PUBLISH: begin
          DATA_OUT <= acc;
          acc <= 64'h0000000000000000;
          DATA_OUT_J_ENABLE <= 1;
          if (m_idx == 0) begin
            DATA_OUT_I_ENABLE <= 1;
          end
          if (m_idx == last_m) begin
            m_idx <= 0;
            if (head_idx == last_r) begin
              READY <= 1;
              state <= IDLE;
            end else begin
              head_idx <= head_idx + 1;
              state <= DOT_PRODUCT;
            end
          end else begin
            m_idx <= m_idx + 1;
            state <= DOT_PRODUCT;
          end
        end
        WAIT_MUL: begin
          if (product_ready) begin
            if (accumulate) begin
              accumulate <= 0;
              left_arg <= acc;
              right_arg <= product;
              launch_add <= 1;
              state <= WAIT_ADD;
            end else begin
              acc <= product;
              state <= resume_state;
            end
          end
        end
        WAIT_ADD: begin
          if (sum_ready) begin
            acc <= sum;
            state <= resume_state;
          end
        end
        default: state <= IDLE;
      endcase
    end
  end

endmodule
