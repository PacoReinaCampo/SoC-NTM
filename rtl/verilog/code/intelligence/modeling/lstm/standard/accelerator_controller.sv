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

// Control the controller operation through the START and READY handshake.
module accelerator_controller #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4,
  parameter USE_LSTM     = 1
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the controller.
  input      start,
  output reg ready,

  // Transfer strobes for the W input.
  input w_in_l_enable,
  input w_in_x_enable,

  // Transfer strobes for the W output.
  output wire w_out_l_enable,
  output wire w_out_x_enable,

  // Transfer strobes for the K input.
  input k_in_i_enable,
  input k_in_l_enable,
  input k_in_k_enable,

  // Transfer strobes for the K output.
  output wire k_out_i_enable,
  output wire k_out_l_enable,
  output wire k_out_k_enable,

  // Transfer strobes for the D input.
  input d_in_i_enable,
  input d_in_l_enable,
  input d_in_m_enable,

  // Transfer strobes for the D output.
  output wire d_out_i_enable,
  output wire d_out_l_enable,
  output wire d_out_m_enable,

  // Transfer strobes for the U input.
  input u_in_l_enable,
  input u_in_p_enable,

  // Transfer strobes for the U output.
  output wire u_out_l_enable,
  output wire u_out_p_enable,

  // Transfer strobes for the V input.
  input v_in_l_enable,
  input v_in_s_enable,

  // Transfer strobes for the V output.
  output wire v_out_l_enable,
  output wire v_out_s_enable,

  // Transfer strobes for the B input.
  input b_in_enable,

  // Transfer strobes for the B output.
  output wire b_out_enable,

  // Transfer strobes for the X input.
  input x_in_enable,

  // Transfer strobes for the X output.
  output wire x_out_enable,

  // Transfer strobes for the R input.
  input r_in_i_enable,
  input r_in_k_enable,

  // Transfer strobes for the R output.
  output wire r_out_i_enable,
  output wire r_out_k_enable,

  // Transfer strobes for the RHO input.
  input rho_in_i_enable,
  input rho_in_m_enable,

  // Transfer strobes for the RHO output.
  output wire rho_out_i_enable,
  output wire rho_out_m_enable,

  // Transfer strobes for the XI input.
  input xi_in_enable,

  // Transfer strobes for the XI output.
  output wire xi_out_enable,

  // Transfer strobes for the H input.
  input h_in_enable,

  // Transfer strobes for the H output.
  output reg h_out_enable,

  // DATA
  // Dimension limits for the controller.
  input [CONTROL_SIZE-1:0] size_x_in,
  input [CONTROL_SIZE-1:0] size_w_in,
  input [CONTROL_SIZE-1:0] size_l_in,
  input [CONTROL_SIZE-1:0] size_r_in,
  input [CONTROL_SIZE-1:0] size_s_in,
  input [CONTROL_SIZE-1:0] size_m_in,

  // Input data for the W channel.
  input [DATA_SIZE-1:0] w_in,
  input [DATA_SIZE-1:0] d_in,
  input [DATA_SIZE-1:0] k_in,
  input [DATA_SIZE-1:0] u_in,
  input [DATA_SIZE-1:0] v_in,
  input [DATA_SIZE-1:0] b_in,

  // Input data for the X channel.
  input [DATA_SIZE-1:0] x_in,
  input [DATA_SIZE-1:0] r_in,
  input [DATA_SIZE-1:0] rho_in,
  input [DATA_SIZE-1:0] xi_in,
  input [DATA_SIZE-1:0] h_in,

  // Output data for the H channel.
  output reg [DATA_SIZE-1:0] h_out
);

  // The NTM supplies one set of W,K,D,V,U,B for every gate.
  // FNN uses sigmoid(z). LSTM shares i=f=o=sigmoid(z) and uses a=tanh(z).
  // Reset clears the cell state. Each START consumes one complete time step.
  typedef enum logic [5:0] {
    STATE_IDLE,
    STATE_LOAD_INPUTS,
    STATE_BEGIN_ROW,
    STATE_INPUT_MAC,
    STATE_NEXT_INPUT,
    STATE_KEY_MAC,
    STATE_NEXT_KEY,
    STATE_DECODE_MAC,
    STATE_NEXT_DECODE,
    STATE_PROJECTION_MAC,
    STATE_NEXT_PROJECTION,
    STATE_RECURRENT_MAC,
    STATE_NEXT_RECURRENT,
    STATE_SAVE_ACTIVATION,
    STATE_ACTIVATE,
    STATE_REDUCE_ARG,
    STATE_POLYNOMIAL,
    STATE_COEFFICIENT,
    STATE_SQUARE_EXP,
    STATE_NEXT_SQUARE,
    STATE_DENOMINATOR,
    STATE_RECIPROCAL_INIT,
    STATE_REFINE,
    STATE_CORRECTION,
    STATE_NEW_ESTIMATE,
    STATE_CHECK_ESTIMATE,
    STATE_ACTIVATED,
    STATE_OFFSET_TANH,
    STATE_GATE_PRODUCT,
    STATE_NEXT_GATE,
    STATE_UPDATE_CELL,
    STATE_SAVE_CELL,
    STATE_PUBLISH,
    STATE_WAIT_MUL,
    STATE_WAIT_ADD
  } state_t;
  // Current control phase and working data.
  state_t        state;
  state_t        resume_state;
  // Working values for active.
  reg     [10:0] active;
  reg     [ 1:0] last_l;
  reg     [ 3:0] last_m;
  reg     [ 1:0] last_r;
  reg     [ 2:0] last_s;
  reg     [ 1:0] last_w;
  reg     [ 1:0] last_x;
  reg     [ 1:0] load_w0;
  reg     [ 1:0] load_w1;
  reg     [ 1:0] load_k0;
  reg     [ 1:0] load_k1;
  reg     [ 1:0] load_k2;
  reg     [ 1:0] load_u0;
  reg     [ 1:0] load_u1;
  reg     [ 1:0] load_v0;
  reg     [ 2:0] load_v1;
  reg     [ 1:0] load_d0;
  reg     [ 1:0] load_d1;
  reg     [ 3:0] load_d2;
  reg     [ 1:0] load_b0;
  reg     [ 1:0] load_x0;
  reg     [ 1:0] load_reads0;
  reg     [ 1:0] load_reads1;
  reg     [ 1:0] load_rho0;
  reg     [ 3:0] load_rho1;
  reg     [ 2:0] load_xi0;
  reg     [ 1:0] load_hidden0;
  reg     [ 1:0] head_idx;
  reg     [ 1:0] row_idx;
  reg     [ 1:0] col_idx;
  reg     [ 1:0] key_idx;
  reg     [ 3:0] m_idx;
  reg     [ 2:0] s_idx;
  reg     [63:0] decay;
  reg     [63:0] reciprocal;
  reg     [63:0] factor;
  reg     [63:0] reduced;
  reg     [63:0] preactivation;
  reg     [63:0] gate;
  reg     [63:0] retained;
  reg     [ 3:0] power_idx;
  reg     [ 1:0] phase_idx;
  reg            sign_q;
  reg     [63:0] b_ram         [  0:3];
  reg     [63:0] x_ram         [  0:3];
  reg     [63:0] hidden_ram    [  0:3];
  reg     [63:0] cell_ram      [  0:3];
  reg     [63:0] xi_ram        [  0:7];
  reg     [63:0] w_ram         [ 0:15];
  reg     [63:0] u_ram         [ 0:15];
  reg     [63:0] reads_ram     [ 0:15];
  reg     [63:0] v_ram         [ 0:31];
  reg     [63:0] k_ram         [ 0:63];
  reg     [63:0] rho_ram       [ 0:63];
  reg     [63:0] d_ram         [0:255];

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
  assign w_out_l_enable   = (load_w1 == 0 ? active[0] : 0);
  assign w_out_x_enable   = active[0];
  assign k_out_i_enable   = (load_k1 == 0 && load_k2 == 0 ? active[1] : 0);
  assign k_out_l_enable   = (load_k2 == 0 ? active[1] : 0);
  assign k_out_k_enable   = active[1];
  assign u_out_l_enable   = (load_u1 == 0 ? active[2] : 0);
  assign u_out_p_enable   = active[2];
  assign v_out_l_enable   = (load_v1 == 0 ? active[3] : 0);
  assign v_out_s_enable   = active[3];
  assign d_out_i_enable   = (load_d1 == 0 && load_d2 == 0 ? active[4] : 0);
  assign d_out_l_enable   = (load_d2 == 0 ? active[4] : 0);
  assign d_out_m_enable   = active[4];
  assign b_out_enable     = active[5];
  assign x_out_enable     = active[6];
  assign r_out_i_enable   = (load_reads1 == 0 ? active[7] : 0);
  assign r_out_k_enable   = active[7];
  assign rho_out_i_enable = (load_rho1 == 0 ? active[8] : 0);
  assign rho_out_m_enable = active[8];
  assign xi_out_enable    = active[9];

  // Capture incoming values for subsequent processing.
  always @(posedge clk) begin : p_store_inputs
    if (active[0] && w_in_x_enable && (load_w1 != 0 || w_in_l_enable)) begin
      w_ram[{load_w0, load_w1}] <= w_in;
    end
    if (active[1] && k_in_k_enable && (load_k1 != 0 || load_k2 != 0 || k_in_i_enable) &&
        (load_k2 != 0 || k_in_l_enable)) begin
      k_ram[{load_k0, load_k1, load_k2}] <= k_in;
    end
    if (active[2] && u_in_p_enable && (load_u1 != 0 || u_in_l_enable)) begin
      u_ram[{load_u0, load_u1}] <= u_in;
    end
    if (active[3] && v_in_s_enable && (load_v1 != 0 || v_in_l_enable)) begin
      v_ram[{load_v0, load_v1}] <= v_in;
    end
    if (active[4] && d_in_m_enable && (load_d1 != 0 || load_d2 != 0 || d_in_i_enable) &&
        (load_d2 != 0 || d_in_l_enable)) begin
      d_ram[{load_d0, load_d1, load_d2}] <= d_in;
    end
    if (active[5] && b_in_enable) begin
      b_ram[load_b0] <= b_in;
    end
    if (active[6] && x_in_enable) begin
      x_ram[load_x0] <= x_in;
    end
    if (active[7] && r_in_k_enable && (load_reads1 != 0 || r_in_i_enable)) begin
      reads_ram[{load_reads0, load_reads1}] <= r_in;
    end
    if (active[8] && rho_in_m_enable && (load_rho1 != 0 || rho_in_i_enable)) begin
      rho_ram[{load_rho0, load_rho1}] <= rho_in;
    end
    if (active[9] && xi_in_enable) begin
      xi_ram[load_xi0] <= xi_in;
    end
    if (active[10] && h_in_enable) begin
      hidden_ram[load_hidden0] <= h_in;
    end
  end

  // Sequence the controller operations.
  always @(posedge clk or negedge rst) begin : p_control
    if (!rst) begin
      state        <= STATE_IDLE;
      active       <= 0;
      ready        <= 0;
      launch_mul   <= 0;
      launch_add   <= 0;
      accumulate   <= 0;
      h_out_enable <= 0;
      h_out        <= 64'h0000000000000000;
      gate         <= 64'h0000000000000000;
      cell_ram[0]  <= 64'h0000000000000000;
      cell_ram[1]  <= 64'h0000000000000000;
      cell_ram[2]  <= 64'h0000000000000000;
      cell_ram[3]  <= 64'h0000000000000000;
    end else begin
      ready        <= 0;
      launch_mul   <= 0;
      launch_add   <= 0;
      h_out_enable <= 0;
      case (state)
        STATE_IDLE: begin
          if (start) begin
            last_l       <= 2'(size_l_in - 4'd1);
            last_m       <= 4'(size_m_in - 4'd1);
            last_r       <= 2'(size_r_in - 4'd1);
            last_s       <= 3'(size_s_in - 4'd1);
            last_w       <= 2'(size_w_in - 4'd1);
            last_x       <= 2'(size_x_in - 4'd1);
            active       <= 11'b11111111111;
            load_w0      <= 0;
            load_w1      <= 0;
            load_k0      <= 0;
            load_k1      <= 0;
            load_k2      <= 0;
            load_u0      <= 0;
            load_u1      <= 0;
            load_v0      <= 0;
            load_v1      <= 0;
            load_d0      <= 0;
            load_d1      <= 0;
            load_d2      <= 0;
            load_b0      <= 0;
            load_x0      <= 0;
            load_reads0  <= 0;
            load_reads1  <= 0;
            load_rho0    <= 0;
            load_rho1    <= 0;
            load_xi0     <= 0;
            load_hidden0 <= 0;
            head_idx     <= 0;
            row_idx      <= 0;
            col_idx      <= 0;
            key_idx      <= 0;
            m_idx        <= 0;
            s_idx        <= 0;
            acc          <= 64'h0000000000000000;
            state        <= STATE_LOAD_INPUTS;
          end
        end
        STATE_LOAD_INPUTS: begin
          if (active[0] && w_in_x_enable && (load_w1 != 0 || w_in_l_enable)) begin
            if (load_w1 == last_x) begin
              load_w1 <= 0;
              if (load_w0 == last_l) begin
                load_w0   <= 0;
                active[0] <= 0;
              end else begin
                load_w0 <= load_w0 + 1;
              end
            end else begin
              load_w1 <= load_w1 + 1;
            end
          end
          if (active[1] && k_in_k_enable && (load_k1 != 0 || load_k2 != 0 || k_in_i_enable) &&
              (load_k2 != 0 || k_in_l_enable)) begin
            if (load_k2 == last_w) begin
              load_k2 <= 0;
              if (load_k1 == last_l) begin
                load_k1 <= 0;
                if (load_k0 == last_r) begin
                  load_k0   <= 0;
                  active[1] <= 0;
                end else begin
                  load_k0 <= load_k0 + 1;
                end
              end else begin
                load_k1 <= load_k1 + 1;
              end
            end else begin
              load_k2 <= load_k2 + 1;
            end
          end
          if (active[2] && u_in_p_enable && (load_u1 != 0 || u_in_l_enable)) begin
            if (load_u1 == last_l) begin
              load_u1 <= 0;
              if (load_u0 == last_l) begin
                load_u0   <= 0;
                active[2] <= 0;
              end else begin
                load_u0 <= load_u0 + 1;
              end
            end else begin
              load_u1 <= load_u1 + 1;
            end
          end
          if (active[3] && v_in_s_enable && (load_v1 != 0 || v_in_l_enable)) begin
            if (load_v1 == last_s) begin
              load_v1 <= 0;
              if (load_v0 == last_l) begin
                load_v0   <= 0;
                active[3] <= 0;
              end else begin
                load_v0 <= load_v0 + 1;
              end
            end else begin
              load_v1 <= load_v1 + 1;
            end
          end
          if (active[4] && d_in_m_enable && (load_d1 != 0 || load_d2 != 0 || d_in_i_enable) &&
              (load_d2 != 0 || d_in_l_enable)) begin
            if (load_d2 == last_m) begin
              load_d2 <= 0;
              if (load_d1 == last_l) begin
                load_d1 <= 0;
                if (load_d0 == last_r) begin
                  load_d0   <= 0;
                  active[4] <= 0;
                end else begin
                  load_d0 <= load_d0 + 1;
                end
              end else begin
                load_d1 <= load_d1 + 1;
              end
            end else begin
              load_d2 <= load_d2 + 1;
            end
          end
          if (active[5] && b_in_enable) begin
            if (load_b0 == last_l) begin
              load_b0   <= 0;
              active[5] <= 0;
            end else begin
              load_b0 <= load_b0 + 1;
            end
          end
          if (active[6] && x_in_enable) begin
            if (load_x0 == last_x) begin
              load_x0   <= 0;
              active[6] <= 0;
            end else begin
              load_x0 <= load_x0 + 1;
            end
          end
          if (active[7] && r_in_k_enable && (load_reads1 != 0 || r_in_i_enable)) begin
            if (load_reads1 == last_w) begin
              load_reads1 <= 0;
              if (load_reads0 == last_r) begin
                load_reads0 <= 0;
                active[7]   <= 0;
              end else begin
                load_reads0 <= load_reads0 + 1;
              end
            end else begin
              load_reads1 <= load_reads1 + 1;
            end
          end
          if (active[8] && rho_in_m_enable && (load_rho1 != 0 || rho_in_i_enable)) begin
            if (load_rho1 == last_m) begin
              load_rho1 <= 0;
              if (load_rho0 == last_r) begin
                load_rho0 <= 0;
                active[8] <= 0;
              end else begin
                load_rho0 <= load_rho0 + 1;
              end
            end else begin
              load_rho1 <= load_rho1 + 1;
            end
          end
          if (active[9] && xi_in_enable) begin
            if (load_xi0 == last_s) begin
              load_xi0  <= 0;
              active[9] <= 0;
            end else begin
              load_xi0 <= load_xi0 + 1;
            end
          end
          if (active[10] && h_in_enable) begin
            if (load_hidden0 == last_l) begin
              load_hidden0 <= 0;
              active[10]   <= 0;
            end else begin
              load_hidden0 <= load_hidden0 + 1;
            end
          end
          if (active == 0) begin
            state <= STATE_BEGIN_ROW;
          end
        end
        STATE_BEGIN_ROW: begin
          acc   <= b_ram[row_idx];
          state <= STATE_INPUT_MAC;
        end
        STATE_INPUT_MAC: begin
          left_arg     <= w_ram[{row_idx, col_idx}];
          right_arg    <= x_ram[col_idx];
          launch_mul   <= 1;
          resume_state <= STATE_NEXT_INPUT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_NEXT_INPUT: begin
          if (col_idx == last_x) begin
            col_idx <= 0;
            state   <= STATE_KEY_MAC;
          end else begin
            col_idx <= col_idx + 1;
            state   <= STATE_INPUT_MAC;
          end
        end
        STATE_KEY_MAC: begin
          left_arg     <= k_ram[{head_idx, row_idx, key_idx}];
          right_arg    <= reads_ram[{head_idx, key_idx}];
          launch_mul   <= 1;
          resume_state <= STATE_NEXT_KEY;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_NEXT_KEY: begin
          if (key_idx == last_w) begin
            key_idx <= 0;
            state   <= STATE_DECODE_MAC;
          end else begin
            key_idx <= key_idx + 1;
            state   <= STATE_KEY_MAC;
          end
        end
        STATE_DECODE_MAC: begin
          left_arg     <= d_ram[{head_idx, row_idx, m_idx}];
          right_arg    <= rho_ram[{head_idx, m_idx}];
          launch_mul   <= 1;
          resume_state <= STATE_NEXT_DECODE;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_NEXT_DECODE: begin
          if (m_idx == last_m) begin
            m_idx <= 0;
            if (head_idx == last_r) begin
              head_idx <= 0;
              state    <= STATE_PROJECTION_MAC;
            end else begin
              head_idx <= head_idx + 1;
              state    <= STATE_KEY_MAC;
            end
          end else begin
            m_idx <= m_idx + 1;
            state <= STATE_DECODE_MAC;
          end
        end
        STATE_PROJECTION_MAC: begin
          left_arg     <= v_ram[{row_idx, s_idx}];
          right_arg    <= xi_ram[s_idx];
          launch_mul   <= 1;
          resume_state <= STATE_NEXT_PROJECTION;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_NEXT_PROJECTION: begin
          if (s_idx == last_s) begin
            s_idx <= 0;
            state <= STATE_RECURRENT_MAC;
          end else begin
            s_idx <= s_idx + 1;
            state <= STATE_PROJECTION_MAC;
          end
        end
        STATE_RECURRENT_MAC: begin
          left_arg     <= u_ram[{row_idx, col_idx}];
          right_arg    <= hidden_ram[col_idx];
          launch_mul   <= 1;
          resume_state <= STATE_NEXT_RECURRENT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_NEXT_RECURRENT: begin
          if (col_idx == last_l) begin
            col_idx <= 0;
            state   <= STATE_SAVE_ACTIVATION;
          end else begin
            col_idx <= col_idx + 1;
            state   <= STATE_RECURRENT_MAC;
          end
        end
        STATE_SAVE_ACTIVATION: begin
          phase_idx     <= 0;
          preactivation <= acc;
          state         <= STATE_ACTIVATE;
        end
        STATE_ACTIVATE: begin
          // Stable logistic: exp(-abs(z)) by range reduction, Horner and squaring.
          sign_q <= acc[63];
          if (acc[62:0] == 0) begin
            acc   <= 64'h3fe0000000000000;
            state <= STATE_ACTIVATED;
          end else begin
            if (acc[62:0] >= 63'h4087500000000000) begin
              if (acc[63]) begin
                acc <= 64'h0000000000000000;
              end else begin
                acc <= 64'h3ff0000000000000;
              end
              state <= STATE_ACTIVATED;
            end else begin
              left_arg     <= {1'b1, acc[62:0]};
              right_arg    <= 64'h3f50000000000000;
              launch_mul   <= 1;
              resume_state <= STATE_REDUCE_ARG;
              state        <= STATE_WAIT_MUL;
            end
          end
        end
        STATE_REDUCE_ARG: begin
          reduced   <= acc;
          acc       <= 64'h3d6ae7f3e733b81f;
          power_idx <= 14;
          state     <= STATE_POLYNOMIAL;
        end
        STATE_POLYNOMIAL: begin
          left_arg     <= acc;
          right_arg    <= reduced;
          launch_mul   <= 1;
          resume_state <= STATE_COEFFICIENT;
          state        <= STATE_WAIT_MUL;
        end
        STATE_COEFFICIENT: begin
          left_arg <= acc;
          case (power_idx)
            14:      right_arg <= 64'h3da93974a8c07c9d;
            13:      right_arg <= 64'h3de6124613a86d09;
            12:      right_arg <= 64'h3e21eed8eff8d898;
            11:      right_arg <= 64'h3e5ae64567f544e4;
            10:      right_arg <= 64'h3e927e4fb7789f5c;
            9:       right_arg <= 64'h3ec71de3a556c734;
            8:       right_arg <= 64'h3efa01a01a01a01a;
            7:       right_arg <= 64'h3f2a01a01a01a01a;
            6:       right_arg <= 64'h3f56c16c16c16c17;
            5:       right_arg <= 64'h3f81111111111111;
            4:       right_arg <= 64'h3fa5555555555555;
            3:       right_arg <= 64'h3fc5555555555555;
            2:       right_arg <= 64'h3fe0000000000000;
            1:       right_arg <= 64'h3ff0000000000000;
            0:       right_arg <= 64'h3ff0000000000000;
            default: right_arg <= 64'h3ff0000000000000;
          endcase
          launch_add <= 1;
          state      <= STATE_WAIT_ADD;
          if (power_idx == 0) begin
            power_idx    <= 9;
            resume_state <= STATE_SQUARE_EXP;
          end else begin
            power_idx    <= power_idx - 1;
            resume_state <= STATE_POLYNOMIAL;
          end
        end
        STATE_SQUARE_EXP: begin
          left_arg     <= acc;
          right_arg    <= acc;
          launch_mul   <= 1;
          resume_state <= STATE_NEXT_SQUARE;
          state        <= STATE_WAIT_MUL;
        end
        STATE_NEXT_SQUARE: begin
          if (power_idx == 0) begin
            state <= STATE_DENOMINATOR;
          end else begin
            power_idx <= power_idx - 1;
            state     <= STATE_SQUARE_EXP;
          end
        end
        STATE_DENOMINATOR: begin
          decay        <= acc;
          left_arg     <= acc;
          right_arg    <= 64'h3ff0000000000000;
          launch_add   <= 1;
          resume_state <= STATE_RECIPROCAL_INIT;
          state        <= STATE_WAIT_ADD;
        end
        STATE_RECIPROCAL_INIT: begin
          // Six Newton iterations for 1/d with d in [1,2].
          factor     <= acc;
          reciprocal <= 64'h3fe0000000000000;
          power_idx  <= 0;
          state      <= STATE_REFINE;
        end
        STATE_REFINE: begin
          left_arg     <= factor;
          right_arg    <= reciprocal;
          launch_mul   <= 1;
          resume_state <= STATE_CORRECTION;
          state        <= STATE_WAIT_MUL;
        end
        STATE_CORRECTION: begin
          left_arg     <= 64'h4000000000000000;
          right_arg    <= {~acc[63], acc[62:0]};
          launch_add   <= 1;
          resume_state <= STATE_NEW_ESTIMATE;
          state        <= STATE_WAIT_ADD;
        end
        STATE_NEW_ESTIMATE: begin
          left_arg     <= acc;
          right_arg    <= reciprocal;
          launch_mul   <= 1;
          resume_state <= STATE_CHECK_ESTIMATE;
          state        <= STATE_WAIT_MUL;
        end
        STATE_CHECK_ESTIMATE: begin
          if (power_idx == 5) begin
            if (sign_q) begin
              left_arg     <= acc;
              right_arg    <= decay;
              launch_mul   <= 1;
              resume_state <= STATE_ACTIVATED;
              state        <= STATE_WAIT_MUL;
            end else begin
              state <= STATE_ACTIVATED;
            end
          end else begin
            reciprocal <= acc;
            power_idx  <= power_idx + 1;
            state      <= STATE_REFINE;
          end
        end
        STATE_ACTIVATED: begin
          if (USE_LSTM) begin
            if (phase_idx == 0) begin
              gate         <= acc;
              phase_idx    <= phase_idx + 1;
              left_arg     <= preactivation;
              right_arg    <= 64'h4000000000000000;
              launch_mul   <= 1;
              resume_state <= STATE_ACTIVATE;
              state        <= STATE_WAIT_MUL;
            end else begin
              // tanh(x) = 2 sigmoid(2x) - 1.
              left_arg     <= acc;
              right_arg    <= 64'h4000000000000000;
              launch_mul   <= 1;
              resume_state <= STATE_OFFSET_TANH;
              state        <= STATE_WAIT_MUL;
            end
          end else begin
            state <= STATE_PUBLISH;
          end
        end
        STATE_OFFSET_TANH: begin
          left_arg     <= acc;
          right_arg    <= 64'hbff0000000000000;
          launch_add   <= 1;
          resume_state <= STATE_GATE_PRODUCT;
          state        <= STATE_WAIT_ADD;
        end
        STATE_GATE_PRODUCT: begin
          left_arg     <= acc;
          right_arg    <= gate;
          launch_mul   <= 1;
          resume_state <= STATE_NEXT_GATE;
          state        <= STATE_WAIT_MUL;
        end
        STATE_NEXT_GATE: begin
          if (phase_idx == 1) begin
            retained     <= acc;
            left_arg     <= gate;
            right_arg    <= cell_ram[row_idx];
            launch_mul   <= 1;
            resume_state <= STATE_UPDATE_CELL;
            state        <= STATE_WAIT_MUL;
          end else begin
            state <= STATE_PUBLISH;
          end
        end
        STATE_UPDATE_CELL: begin
          left_arg     <= acc;
          right_arg    <= retained;
          launch_add   <= 1;
          resume_state <= STATE_SAVE_CELL;
          state        <= STATE_WAIT_ADD;
        end
        STATE_SAVE_CELL: begin
          cell_ram[row_idx] <= acc;
          phase_idx         <= phase_idx + 1;
          left_arg          <= acc;
          right_arg         <= 64'h4000000000000000;
          launch_mul        <= 1;
          resume_state      <= STATE_ACTIVATE;
          state             <= STATE_WAIT_MUL;
        end
        STATE_PUBLISH: begin
          h_out_enable <= 1;
          h_out        <= acc;
          if (row_idx == last_l) begin
            ready <= 1;
            state <= STATE_IDLE;
          end else begin
            row_idx <= row_idx + 1;
            state   <= STATE_BEGIN_ROW;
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
