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

// Apply the head-weighted erase mask to the previous memory contents.
module accelerator_erasing #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the erasing.
  input      start,
  output reg ready,

  // Transfer strobes for the M input.
  input m_in_j_enable,
  input m_in_k_enable,

  // Transfer strobes for the W input.
  input w_in_i_enable,
  input w_in_j_enable,

  // Transfer strobes for the E input.
  input e_in_enable,

  // Transfer strobes for the W output.
  output wire w_out_i_enable,
  output wire w_out_j_enable,

  // Transfer strobes for the E output.
  output wire e_out_enable,

  // Transfer strobes for the M output.
  output reg m_out_j_enable,
  output reg m_out_k_enable,

  // DATA
  // Dimension limits for the erasing.
  input [CONTROL_SIZE-1:0] size_r_in,
  input [CONTROL_SIZE-1:0] size_n_in,
  input [CONTROL_SIZE-1:0] size_w_in,

  // Input data for the M channel.
  input [DATA_SIZE-1:0] m_in,
  input [DATA_SIZE-1:0] e_in,
  input [DATA_SIZE-1:0] w_in,

  // Output data for the M channel.
  output reg [DATA_SIZE-1:0] m_out
);

  // M[j,k] * (1 - sum_i W[i,j] * E[k]).
  // Legal phases of the erasing sequence.
  typedef enum logic [3:0] {
    STATE_IDLE,
    STATE_LOAD_INPUTS,
    STATE_BEGIN_WORD,
    STATE_HEAD_MAC,
    STATE_NEXT_HEAD,
    STATE_APPLY_WORD,
    STATE_PUBLISH,
    STATE_WAIT_MUL,
    STATE_WAIT_ADD
  } state_t;
  // Current control phase and working data.
  state_t        state;
  state_t        resume_state;
  // Working values for active.
  reg     [ 2:0] active;
  reg     [ 1:0] last_n;
  reg     [ 1:0] last_r;
  reg     [ 1:0] last_w;
  reg     [ 1:0] load_memory0;
  reg     [ 1:0] load_memory1;
  reg     [ 1:0] load_weights0;
  reg     [ 1:0] load_weights1;
  reg     [ 1:0] load_update0;
  reg     [ 1:0] head_idx;
  reg     [ 1:0] row_idx;
  reg     [ 1:0] key_idx;
  reg     [63:0] update_ram    [ 0:3];
  reg     [63:0] memory_ram    [0:15];
  reg     [63:0] weights_ram   [0:15];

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
  assign w_out_i_enable = (load_weights1 == 0 ? active[1] : 0);
  assign w_out_j_enable = active[1];
  assign e_out_enable   = active[2];

  // Capture incoming values for subsequent processing.
  always @(posedge clk) begin : p_store_inputs
    if (active[0] && m_in_k_enable && (load_memory1 != 0 || m_in_j_enable)) begin
      memory_ram[{load_memory0, load_memory1}] <= m_in;
    end
    if (active[1] && w_in_j_enable && (load_weights1 != 0 || w_in_i_enable)) begin
      weights_ram[{load_weights0, load_weights1}] <= w_in;
    end
    if (active[2] && e_in_enable) begin
      update_ram[load_update0] <= e_in;
    end
  end

  // Sequence the erasing operations.
  always @(posedge clk or negedge rst) begin : p_control
    if (!rst) begin
      state          <= STATE_IDLE;
      active         <= 0;
      ready          <= 0;
      launch_mul     <= 0;
      launch_add     <= 0;
      accumulate     <= 0;
      m_out_j_enable <= 0;
      m_out_k_enable <= 0;
      m_out          <= 64'h0000000000000000;
    end else begin
      ready          <= 0;
      launch_mul     <= 0;
      launch_add     <= 0;
      m_out_j_enable <= 0;
      m_out_k_enable <= 0;
      case (state)
        STATE_IDLE: begin
          if (start) begin
            last_n        <= 2'(size_n_in - 4'd1);
            last_r        <= 2'(size_r_in - 4'd1);
            last_w        <= 2'(size_w_in - 4'd1);
            active        <= 3'b111;
            load_memory0  <= 0;
            load_memory1  <= 0;
            load_weights0 <= 0;
            load_weights1 <= 0;
            load_update0  <= 0;
            head_idx      <= 0;
            row_idx       <= 0;
            key_idx       <= 0;
            acc           <= 64'h0000000000000000;
            state         <= STATE_LOAD_INPUTS;
          end
        end
        STATE_LOAD_INPUTS: begin
          if (active[0] && m_in_k_enable && (load_memory1 != 0 || m_in_j_enable)) begin
            if (load_memory1 == last_w) begin
              load_memory1 <= 0;
              if (load_memory0 == last_n) begin
                load_memory0 <= 0;
                active[0]    <= 0;
              end else begin
                load_memory0 <= load_memory0 + 1;
              end
            end else begin
              load_memory1 <= load_memory1 + 1;
            end
          end
          if (active[1] && w_in_j_enable && (load_weights1 != 0 || w_in_i_enable)) begin
            if (load_weights1 == last_n) begin
              load_weights1 <= 0;
              if (load_weights0 == last_r) begin
                load_weights0 <= 0;
                active[1]     <= 0;
              end else begin
                load_weights0 <= load_weights0 + 1;
              end
            end else begin
              load_weights1 <= load_weights1 + 1;
            end
          end
          if (active[2] && e_in_enable) begin
            if (load_update0 == last_w) begin
              load_update0 <= 0;
              active[2]    <= 0;
            end else begin
              load_update0 <= load_update0 + 1;
            end
          end
          if (active == 0) begin
            state <= STATE_BEGIN_WORD;
          end
        end
        STATE_BEGIN_WORD: begin
          acc   <= 64'h3ff0000000000000;
          state <= STATE_HEAD_MAC;
        end
        STATE_HEAD_MAC: begin
          left_arg     <= {~weights_ram[{head_idx, row_idx}][63], weights_ram[{head_idx, row_idx}][62:0]};
          right_arg    <= update_ram[key_idx];
          launch_mul   <= 1;
          resume_state <= STATE_NEXT_HEAD;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_NEXT_HEAD: begin
          if (head_idx == last_r) begin
            head_idx <= 0;
            state    <= STATE_APPLY_WORD;
          end else begin
            head_idx <= head_idx + 1;
            state    <= STATE_HEAD_MAC;
          end
        end
        STATE_APPLY_WORD: begin
          left_arg     <= memory_ram[{row_idx, key_idx}];
          right_arg    <= acc;
          launch_mul   <= 1;
          resume_state <= STATE_PUBLISH;
          state        <= STATE_WAIT_MUL;
        end
        STATE_PUBLISH: begin
          m_out          <= acc;
          m_out_k_enable <= 1;
          if (key_idx == 0) begin
            m_out_j_enable <= 1;
          end
          if (key_idx == last_w) begin
            key_idx <= 0;
            if (row_idx == last_n) begin
              ready <= 1;
              state <= STATE_IDLE;
            end else begin
              row_idx <= row_idx + 1;
              state   <= STATE_BEGIN_WORD;
            end
          end else begin
            key_idx <= key_idx + 1;
            state   <= STATE_BEGIN_WORD;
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
