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

// Combine read-head data and the controller state into the output vector.
module accelerator_output_vector #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the output vector.
  input      start,
  output reg ready,

  // Transfer strobes for the P input.
  input p_in_i_enable,
  input p_in_y_enable,
  input p_in_k_enable,

  // Transfer strobes for the P output.
  output wire p_out_i_enable,
  output wire p_out_y_enable,
  output wire p_out_k_enable,

  // Transfer strobes for the R input.
  input r_in_i_enable,
  input r_in_k_enable,

  // Transfer strobes for the R output.
  output wire r_out_i_enable,
  output wire r_out_k_enable,

  // Transfer strobes for the Q input.
  input q_in_y_enable,
  input q_in_l_enable,

  // Transfer strobes for the Q output.
  output wire q_out_y_enable,
  output wire q_out_l_enable,

  // Transfer strobes for the H input.
  input h_in_enable,

  // Transfer strobes for the H output.
  output wire h_out_enable,

  // Transfer strobes for the Y output.
  output reg y_out_enable,

  // DATA
  // Dimension limits for the output vector.
  input [CONTROL_SIZE-1:0] size_y_in,
  input [CONTROL_SIZE-1:0] size_l_in,
  input [CONTROL_SIZE-1:0] size_w_in,
  input [CONTROL_SIZE-1:0] size_r_in,

  // Input data for the P channel.
  input [DATA_SIZE-1:0] p_in,
  input [DATA_SIZE-1:0] r_in,

  // Input data for the Q channel.
  input [DATA_SIZE-1:0] q_in,
  input [DATA_SIZE-1:0] h_in,

  // Output data for the Y channel.
  output reg [DATA_SIZE-1:0] y_out
);

  // Y[y] = Q[y,:] * H + sum_i P[i,y,:] * R[i,:].
  // Legal phases of the output vector sequence.
  typedef enum logic [3:0] {
    STATE_IDLE,
    STATE_LOAD_INPUTS,
    STATE_DIRECT_MAC,
    STATE_NEXT_DIRECT,
    STATE_READ_MAC,
    STATE_NEXT_READ,
    STATE_PUBLISH,
    STATE_WAIT_MUL,
    STATE_WAIT_ADD
  } state_t;
  // Current control phase and working data.
  state_t        state;
  state_t        resume_state;
  // Working values for active.
  reg     [ 3:0] active;
  reg     [ 1:0] last_l;
  reg     [ 1:0] last_r;
  reg     [ 1:0] last_w;
  reg     [ 1:0] last_y;
  reg     [ 1:0] load_p0;
  reg     [ 1:0] load_p1;
  reg     [ 1:0] load_p2;
  reg     [ 1:0] load_q0;
  reg     [ 1:0] load_q1;
  reg     [ 1:0] load_reads0;
  reg     [ 1:0] load_reads1;
  reg     [ 1:0] load_hidden0;
  reg     [ 1:0] head_idx;
  reg     [ 1:0] row_idx;
  reg     [ 1:0] col_idx;
  reg     [ 1:0] key_idx;
  reg     [63:0] hidden_ram   [ 0:3];
  reg     [63:0] q_ram        [0:15];
  reg     [63:0] reads_ram    [0:15];
  reg     [63:0] p_ram        [0:63];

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
  assign p_out_i_enable = (load_p1 == 0 && load_p2 == 0 ? active[0] : 0);
  assign p_out_y_enable = (load_p2 == 0 ? active[0] : 0);
  assign p_out_k_enable = active[0];
  assign q_out_y_enable = (load_q1 == 0 ? active[1] : 0);
  assign q_out_l_enable = active[1];
  assign r_out_i_enable = (load_reads1 == 0 ? active[2] : 0);
  assign r_out_k_enable = active[2];
  assign h_out_enable   = active[3];

  // Capture incoming values for subsequent processing.
  always @(posedge clk) begin : p_store_inputs
    if (active[0] && p_in_k_enable && (load_p1 != 0 || load_p2 != 0 || p_in_i_enable) &&
        (load_p2 != 0 || p_in_y_enable)) begin
      p_ram[{load_p0, load_p1, load_p2}] <= p_in;
    end
    if (active[1] && q_in_l_enable && (load_q1 != 0 || q_in_y_enable)) begin
      q_ram[{load_q0, load_q1}] <= q_in;
    end
    if (active[2] && r_in_k_enable && (load_reads1 != 0 || r_in_i_enable)) begin
      reads_ram[{load_reads0, load_reads1}] <= r_in;
    end
    if (active[3] && h_in_enable) begin
      hidden_ram[load_hidden0] <= h_in;
    end
  end

  // Sequence the output vector operations.
  always @(posedge clk or negedge rst) begin : p_control
    if (!rst) begin
      state        <= STATE_IDLE;
      active       <= 0;
      ready        <= 0;
      launch_mul   <= 0;
      launch_add   <= 0;
      accumulate   <= 0;
      y_out_enable <= 0;
      y_out        <= 64'h0000000000000000;
    end else begin
      ready        <= 0;
      launch_mul   <= 0;
      launch_add   <= 0;
      y_out_enable <= 0;
      case (state)
        STATE_IDLE: begin
          if (start) begin
            last_l       <= 2'(size_l_in - 4'd1);
            last_r       <= 2'(size_r_in - 4'd1);
            last_w       <= 2'(size_w_in - 4'd1);
            last_y       <= 2'(size_y_in - 4'd1);
            active       <= 4'b1111;
            load_p0      <= 0;
            load_p1      <= 0;
            load_p2      <= 0;
            load_q0      <= 0;
            load_q1      <= 0;
            load_reads0  <= 0;
            load_reads1  <= 0;
            load_hidden0 <= 0;
            head_idx     <= 0;
            row_idx      <= 0;
            col_idx      <= 0;
            key_idx      <= 0;
            acc          <= 64'h0000000000000000;
            state        <= STATE_LOAD_INPUTS;
          end
        end
        STATE_LOAD_INPUTS: begin
          if (active[0] && p_in_k_enable && (load_p1 != 0 || load_p2 != 0 || p_in_i_enable) &&
              (load_p2 != 0 || p_in_y_enable)) begin
            if (load_p2 == last_w) begin
              load_p2 <= 0;
              if (load_p1 == last_y) begin
                load_p1 <= 0;
                if (load_p0 == last_r) begin
                  load_p0   <= 0;
                  active[0] <= 0;
                end else begin
                  load_p0 <= load_p0 + 1;
                end
              end else begin
                load_p1 <= load_p1 + 1;
              end
            end else begin
              load_p2 <= load_p2 + 1;
            end
          end
          if (active[1] && q_in_l_enable && (load_q1 != 0 || q_in_y_enable)) begin
            if (load_q1 == last_l) begin
              load_q1 <= 0;
              if (load_q0 == last_y) begin
                load_q0   <= 0;
                active[1] <= 0;
              end else begin
                load_q0 <= load_q0 + 1;
              end
            end else begin
              load_q1 <= load_q1 + 1;
            end
          end
          if (active[2] && r_in_k_enable && (load_reads1 != 0 || r_in_i_enable)) begin
            if (load_reads1 == last_w) begin
              load_reads1 <= 0;
              if (load_reads0 == last_r) begin
                load_reads0 <= 0;
                active[2]   <= 0;
              end else begin
                load_reads0 <= load_reads0 + 1;
              end
            end else begin
              load_reads1 <= load_reads1 + 1;
            end
          end
          if (active[3] && h_in_enable) begin
            if (load_hidden0 == last_l) begin
              load_hidden0 <= 0;
              active[3]    <= 0;
            end else begin
              load_hidden0 <= load_hidden0 + 1;
            end
          end
          if (active == 0) begin
            state <= STATE_DIRECT_MAC;
          end
        end
        STATE_DIRECT_MAC: begin
          left_arg     <= q_ram[{row_idx, col_idx}];
          right_arg    <= hidden_ram[col_idx];
          launch_mul   <= 1;
          resume_state <= STATE_NEXT_DIRECT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_NEXT_DIRECT: begin
          if (col_idx == last_l) begin
            col_idx <= 0;
            state   <= STATE_READ_MAC;
          end else begin
            col_idx <= col_idx + 1;
            state   <= STATE_DIRECT_MAC;
          end
        end
        STATE_READ_MAC: begin
          left_arg     <= p_ram[{head_idx, row_idx, key_idx}];
          right_arg    <= reads_ram[{head_idx, key_idx}];
          launch_mul   <= 1;
          resume_state <= STATE_NEXT_READ;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_NEXT_READ: begin
          if (key_idx == last_w) begin
            key_idx <= 0;
            if (head_idx == last_r) begin
              head_idx <= 0;
              state    <= STATE_PUBLISH;
            end else begin
              head_idx <= head_idx + 1;
              state    <= STATE_READ_MAC;
            end
          end else begin
            key_idx <= key_idx + 1;
            state   <= STATE_READ_MAC;
          end
        end
        STATE_PUBLISH: begin
          acc          <= 64'h0000000000000000;
          y_out        <= acc;
          y_out_enable <= 1;
          if (row_idx == last_y) begin
            ready <= 1;
            state <= STATE_IDLE;
          end else begin
            row_idx <= row_idx + 1;
            state   <= STATE_DIRECT_MAC;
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
