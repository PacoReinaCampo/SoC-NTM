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

// Control the matrix vector product operation through the START and READY handshake.
module accelerator_matrix_vector_product #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the matrix vector product.
  input      start,
  output reg ready,

  // Transfer strobes for the operand A input.
  input data_a_in_i_enable,
  input data_a_in_j_enable,

  // Transfer strobes for the operand B input.
  input data_b_in_enable,

  // Enable transfers on the data i path.
  output wire data_i_enable,
  output wire data_j_enable,

  // Transfer strobes for the data output.
  output reg data_out_enable,

  // DATA
  // Dimension limits for the matrix vector product.
  input [CONTROL_SIZE-1:0] size_a_i_in,
  input [CONTROL_SIZE-1:0] size_a_j_in,

  // Size of dimension B.
  input [CONTROL_SIZE-1:0] size_b_in,

  // Input operands for the matrix vector product.
  input      [DATA_SIZE-1:0] data_a_in,
  input      [DATA_SIZE-1:0] data_b_in,
  output reg [DATA_SIZE-1:0] data_out
);

  // Row dot products A[i,:] * B[:].
  typedef enum logic [2:0] {
    STATE_IDLE,
    STATE_LOAD_INPUTS,
    STATE_DOT_PRODUCT,
    STATE_NEXT_TERM,
    STATE_PUBLISH,
    STATE_WAIT_MUL,
    STATE_WAIT_ADD
  } state_t;
  // Current control phase and working data.
  state_t        state;
  state_t        resume_state;
  // Working values for active.
  reg     [ 1:0] active;
  reg     [ 1:0] last_l;
  reg     [ 2:0] last_s;
  reg     [ 2:0] load_mat0;
  reg     [ 1:0] load_mat1;
  reg     [ 1:0] load_vec0;
  reg     [ 1:0] col_idx;
  reg     [ 2:0] s_idx;
  reg     [63:0] vec_ram      [ 0:3];
  reg     [63:0] mat_ram      [0:31];

  // Working values for acc.
  reg  [63:0] acc;
  reg  [63:0] left_arg;
  reg  [63:0] right_arg;
  reg         launch_add;
  reg         launch_mul;
  reg         accumulate;
  // Working values for sum ready.
  wire        sum_ready;
  wire        product_ready;
  wire [63:0] sum;
  wire [63:0] product;

  // Connect the add unit to its local interface.
  accelerator_scalar_float_adder u_add_unit (
    .clk         (clk),
    .rst         (rst),
    .start       (launch_add),
    .ready       (sum_ready),
    .operation   (1'b0),
    .data_a_in   (left_arg),
    .data_b_in   (right_arg),
    .data_out    (sum),
    .overflow_out()
  );

  // Connect the mul unit to its local interface.
  accelerator_scalar_float_multiplier u_mul_unit (
    .clk         (clk),
    .rst         (rst),
    .start       (launch_mul),
    .ready       (product_ready),
    .data_a_in   (left_arg),
    .data_b_in   (right_arg),
    .data_out    (product),
    .overflow_out()
  );

  // Each bank accepts one word on its innermost enable. Outer enables mark boundaries.
  assign data_i_enable = (load_mat1 == 0 ? active[0] : 0);
  assign data_j_enable = active[0];

  // Capture incoming values for subsequent processing.
  always @(posedge clk) begin : p_store_inputs
    if (active[0] && data_a_in_j_enable && (load_mat1 != 0 || data_a_in_i_enable)) begin
      mat_ram[{load_mat0, load_mat1}] <= data_a_in;
    end
    if (active[1] && data_b_in_enable) begin
      vec_ram[load_vec0] <= data_b_in;
    end
  end

  // Sequence the matrix vector product operations.
  always @(posedge clk or negedge rst) begin : p_control
    if (!rst) begin
      state           <= STATE_IDLE;
      active          <= 0;
      ready           <= 0;
      launch_mul      <= 0;
      launch_add      <= 0;
      accumulate      <= 0;
      data_out_enable <= 0;
      data_out        <= 64'h0000000000000000;
    end else begin
      ready           <= 0;
      launch_mul      <= 0;
      launch_add      <= 0;
      data_out_enable <= 0;
      case (state)
        STATE_IDLE: begin
          if (start) begin
            // Reject invalid shapes before indexing the local memories.
            if (size_a_j_in != size_b_in || size_a_j_in < 1 || size_a_j_in > 4 || size_a_i_in < 1 ||
                size_a_i_in > 8) begin
              ready <= 1;
            end else begin
              last_l    <= 2'(size_a_j_in - 4'd1);
              last_s    <= 3'(size_a_i_in - 4'd1);
              active    <= 2'b11;
              load_mat0 <= 0;
              load_mat1 <= 0;
              load_vec0 <= 0;
              col_idx   <= 0;
              s_idx     <= 0;
              acc       <= 64'h0000000000000000;
              state     <= STATE_LOAD_INPUTS;
            end
          end
        end
        STATE_LOAD_INPUTS: begin
          if (active[0] && data_a_in_j_enable && (load_mat1 != 0 || data_a_in_i_enable)) begin
            if (load_mat1 == last_l) begin
              load_mat1 <= 0;
              if (load_mat0 == last_s) begin
                load_mat0 <= 0;
                active[0] <= 0;
              end else begin
                load_mat0 <= load_mat0 + 1;
              end
            end else begin
              load_mat1 <= load_mat1 + 1;
            end
          end
          if (active[1] && data_b_in_enable) begin
            if (load_vec0 == last_l) begin
              load_vec0 <= 0;
              active[1] <= 0;
            end else begin
              load_vec0 <= load_vec0 + 1;
            end
          end
          if (active == 0) begin
            state <= STATE_DOT_PRODUCT;
          end
        end
        STATE_DOT_PRODUCT: begin
          left_arg     <= mat_ram[{s_idx, col_idx}];
          right_arg    <= vec_ram[col_idx];
          launch_mul   <= 1;
          resume_state <= STATE_NEXT_TERM;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_NEXT_TERM: begin
          if (col_idx == last_l) begin
            col_idx <= 0;
            state   <= STATE_PUBLISH;
          end else begin
            col_idx <= col_idx + 1;
            state   <= STATE_DOT_PRODUCT;
          end
        end
        STATE_PUBLISH: begin
          data_out        <= acc;
          acc             <= 64'h0000000000000000;
          data_out_enable <= 1;
          if (s_idx == last_s) begin
            ready <= 1;
            state <= STATE_IDLE;
          end else begin
            s_idx <= s_idx + 1;
            state <= STATE_DOT_PRODUCT;
          end
        end
        STATE_WAIT_MUL: begin
          if (product_ready) begin
            if (accumulate) begin
              accumulate <= 0;
              left_arg   <= acc;
              right_arg  <= product;
              launch_add <= 1;
              state      <= STATE_WAIT_ADD;
            end else begin
              acc   <= product;
              state <= resume_state;
            end
          end
        end
        STATE_WAIT_ADD: begin
          if (sum_ready) begin
            acc   <= sum;
            state <= resume_state;
          end
        end
        default: state <= STATE_IDLE;
      endcase
    end
  end

endmodule
