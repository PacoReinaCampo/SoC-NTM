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

// Coordinate NTM frame loading, memory access, controller updates and the final Y stream.
module accelerator_top #(
  // Data and control widths in bits.
  parameter         DATA_SIZE    = 64,
  parameter         CONTROL_SIZE = 4,
  parameter integer SIZE_T       = 3,
  parameter         USE_LSTM     = 0
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the top.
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

  // Transfer strobes for the D input.
  input d_in_i_enable,
  input d_in_l_enable,
  input d_in_m_enable,

  // Transfer strobes for the D output.
  output wire d_out_i_enable,
  output wire d_out_l_enable,
  output wire d_out_m_enable,

  // Transfer strobes for the B input.
  input b_in_enable,

  // Transfer strobes for the B output.
  output wire b_out_enable,

  // Transfer strobes for the X input.
  input x_in_enable,

  // Transfer strobes for the X output.
  output wire x_out_enable,

  // Transfer strobes for the P input.
  input p_in_i_enable,
  input p_in_y_enable,
  input p_in_k_enable,

  // Transfer strobes for the P output.
  output wire p_out_i_enable,
  output wire p_out_y_enable,
  output wire p_out_k_enable,

  // Transfer strobes for the Q input.
  input q_in_y_enable,
  input q_in_l_enable,

  // Transfer strobes for the Q output.
  output wire q_out_y_enable,
  output wire q_out_l_enable,

  // Transfer strobes for the Y output.
  output reg y_out_enable,

  // DATA
  // Dimension limits for the top.
  input [CONTROL_SIZE-1:0] size_x_in,
  input [CONTROL_SIZE-1:0] size_y_in,
  input [CONTROL_SIZE-1:0] size_n_in,
  input [CONTROL_SIZE-1:0] size_w_in,
  input [CONTROL_SIZE-1:0] size_l_in,
  input [CONTROL_SIZE-1:0] size_r_in,

  // Input data for the W channel.
  input [DATA_SIZE-1:0] w_in,
  input [DATA_SIZE-1:0] k_in,
  input [DATA_SIZE-1:0] u_in,
  input [DATA_SIZE-1:0] v_in,
  input [DATA_SIZE-1:0] d_in,
  input [DATA_SIZE-1:0] b_in,

  // Input data for the X channel.
  input [DATA_SIZE-1:0] x_in,

  // Input data for the P channel.
  input [DATA_SIZE-1:0] p_in,
  input [DATA_SIZE-1:0] q_in,

  // Output data for the Y channel.
  output reg [DATA_SIZE-1:0] y_out
);

  // Each frame begins with zero hidden state, memory, cell state and attention.
  // SIZE_T includes the reset step, as in model_top. USE_LSTM selects the shared-gate cell.
  // Inputs are binary64 in row-major order. All six external extents are 1..4.
  typedef enum logic [4:0] {
    STATE_IDLE,
    STATE_LOAD_FRAME,
    STATE_LAUNCH_XI,
    STATE_WAIT_XI,
    STATE_LAUNCH_RHO,
    STATE_WAIT_RHO,
    STATE_LAUNCH_ERASE,
    STATE_WAIT_ERASE,
    STATE_LAUNCH_WRITE,
    STATE_WAIT_WRITE,
    STATE_LAUNCH_READ,
    STATE_WAIT_READ,
    STATE_LAUNCH_ADDR,
    STATE_WAIT_ADDR,
    STATE_LAUNCH_CTRL,
    STATE_WAIT_CTRL,
    STATE_LAUNCH_OUT,
    STATE_WAIT_OUT
  } state_t;
  // Current control phase and working data.
  state_t state;
  wire    valid_sizes;
  assign valid_sizes = (size_x_in >= 1 && size_x_in <= 4) && (size_y_in >= 1 && size_y_in <= 4) &&
    (size_n_in >= 1 && size_n_in <= 4) && (size_w_in >= 1 && size_w_in <= 4) && (size_l_in >= 1 && size_l_in <= 4) &&
    (size_r_in >= 1 && size_r_in <= 4);
  // Working values for active.
  reg  [ 8:0] active;
  reg  [ 1:0] last_x;
  reg  [ 1:0] last_y;
  reg  [ 1:0] last_w;
  reg  [ 1:0] last_l;
  reg  [ 1:0] last_r;
  reg  [ 2:0] last_s;
  reg  [ 3:0] last_m;
  reg  [ 1:0] w0;
  reg  [ 1:0] w1;
  reg  [ 1:0] k0;
  reg  [ 1:0] k1;
  reg  [ 1:0] k2;
  reg  [ 1:0] u0;
  reg  [ 1:0] u1;
  reg  [ 1:0] v0;
  reg  [ 2:0] v1;
  reg  [ 1:0] d0;
  reg  [ 1:0] d1;
  reg  [ 3:0] d2;
  reg  [ 1:0] b0;
  reg  [ 1:0] x0;
  reg  [ 1:0] p0;
  reg  [ 1:0] p1;
  reg  [ 1:0] p2;
  reg  [ 1:0] q0;
  reg  [ 1:0] q1;
  reg  [ 1:0] last_n;
  reg  [15:0] step_idx;
  reg         ctrl_rst;
  // Working values for dim x.
  wire [ 3:0] dim_x;
  wire [ 3:0] dim_y;
  wire [ 3:0] dim_n;
  wire [ 3:0] dim_w;
  wire [ 3:0] dim_l;
  wire [ 3:0] dim_r;
  wire [ 3:0] dim_s;
  wire [ 3:0] dim_m;
  // Working values for b ram.
  reg  [63:0] b_ram      [  0:3];
  reg  [63:0] x_ram      [  0:3];
  reg  [63:0] hidden_ram [  0:3];
  reg  [63:0] xi_ram     [  0:7];
  reg  [63:0] w_ram      [ 0:15];
  reg  [63:0] u_ram      [ 0:15];
  reg  [63:0] q_ram      [ 0:15];
  reg  [63:0] reads_ram  [ 0:15];
  reg  [63:0] memory_ram [ 0:15];
  reg  [63:0] weights_ram[ 0:15];
  reg  [63:0] v_ram      [ 0:31];
  reg  [63:0] k_ram      [ 0:63];
  reg  [63:0] p_ram      [ 0:63];
  reg  [63:0] rho_ram    [ 0:63];
  reg  [63:0] d_ram      [0:255];

  // Working values for sending l.
  reg         sending_l;
  reg  [ 1:0] send_l0;
  reg         sending_ll;
  reg  [ 1:0] send_ll0;
  reg  [ 1:0] send_ll1;
  reg         sending_ls;
  reg  [ 1:0] send_ls0;
  reg  [ 2:0] send_ls1;
  reg         sending_lx;
  reg  [ 1:0] send_lx0;
  reg  [ 1:0] send_lx1;
  reg         sending_nw;
  reg  [ 1:0] send_nw0;
  reg  [ 1:0] send_nw1;
  reg         sending_r;
  reg  [ 1:0] send_r0;
  reg         sending_rl;
  reg  [ 1:0] send_rl0;
  reg  [ 1:0] send_rl1;
  reg         sending_rlm;
  reg  [ 1:0] send_rlm0;
  reg  [ 1:0] send_rlm1;
  reg  [ 3:0] send_rlm2;
  reg         sending_rlw;
  reg  [ 1:0] send_rlw0;
  reg  [ 1:0] send_rlw1;
  reg  [ 1:0] send_rlw2;
  reg         sending_rm;
  reg  [ 1:0] send_rm0;
  reg  [ 3:0] send_rm1;
  reg         sending_rml;
  reg  [ 1:0] send_rml0;
  reg  [ 3:0] send_rml1;
  reg  [ 1:0] send_rml2;
  reg         sending_rn;
  reg  [ 1:0] send_rn0;
  reg  [ 1:0] send_rn1;
  reg         sending_rw;
  reg  [ 1:0] send_rw0;
  reg  [ 1:0] send_rw1;
  reg         sending_ryw;
  reg  [ 1:0] send_ryw0;
  reg  [ 1:0] send_ryw1;
  reg  [ 1:0] send_ryw2;
  reg         sending_s;
  reg  [ 2:0] send_s0;
  reg         sending_sl;
  reg  [ 2:0] send_sl0;
  reg  [ 1:0] send_sl1;
  reg         sending_w;
  reg  [ 1:0] send_w0;
  reg         sending_x;
  reg  [ 1:0] send_x0;
  reg         sending_yl;
  reg  [ 1:0] send_yl0;
  reg  [ 1:0] send_yl1;
  reg  [ 1:0] recv_l0;
  reg  [ 1:0] recv_nw0;
  reg  [ 1:0] recv_nw1;
  reg  [ 1:0] recv_rm0;
  reg  [ 3:0] recv_rm1;
  reg  [ 1:0] recv_rn0;
  reg  [ 1:0] recv_rn1;
  reg  [ 1:0] recv_rw0;
  reg  [ 1:0] recv_rw1;
  reg  [ 2:0] recv_s0;
  // Request and completion handshake for the xi.
  wire        start_xi;
  wire        ready_xi;
  wire        valid_xi;
  wire [63:0] result_xi;
  wire [63:0] xi_proj_word;
  wire [63:0] xi_hidden_word;
  wire        start_rho;
  wire        ready_rho;
  wire        valid_rho;
  wire [63:0] result_rho;
  wire [63:0] rho_decoder_word;
  wire [63:0] rho_heads_word;
  wire        start_erase;
  wire        ready_erase;
  wire        valid_erase;
  wire [63:0] result_erase;
  wire [63:0] erase_memory_word;
  wire [63:0] erase_weights_word;
  wire [63:0] erase_update_word;
  wire        start_write;
  wire        ready_write;
  wire        valid_write;
  wire [63:0] result_write;
  wire [63:0] write_memory_word;
  wire [63:0] write_weights_word;
  wire [63:0] write_update_word;
  wire        start_read;
  wire        ready_read;
  wire        valid_read;
  wire [63:0] result_read;
  wire [63:0] read_memory_word;
  wire [63:0] read_weights_word;
  wire        start_addr;
  wire        ready_addr;
  wire        valid_addr;
  wire [63:0] result_addr;
  wire [63:0] addr_keys_word;
  wire [63:0] addr_beta_word;
  wire [63:0] addr_gate_word;
  wire [63:0] addr_shift_word;
  wire [63:0] addr_gamma_word;
  wire [63:0] addr_memory_word;
  wire [63:0] addr_weights_word;
  wire        start_ctrl;
  wire        ready_ctrl;
  wire        valid_ctrl;
  wire [63:0] result_ctrl;
  wire [63:0] ctrl_w_word;
  wire [63:0] ctrl_k_word;
  wire [63:0] ctrl_u_word;
  wire [63:0] ctrl_v_word;
  wire [63:0] ctrl_d_word;
  wire [63:0] ctrl_b_word;
  wire [63:0] ctrl_x_word;
  wire [63:0] ctrl_reads_word;
  wire [63:0] ctrl_rho_word;
  wire [63:0] ctrl_xi_word;
  wire [63:0] ctrl_hidden_word;
  wire        start_out;
  wire        ready_out;
  wire        valid_out;
  wire [63:0] result_out;
  wire [63:0] out_p_word;
  wire [63:0] out_q_word;
  wire [63:0] out_reads_word;
  wire [63:0] out_hidden_word;

  assign dim_x = 4'(last_x) + 4'd1;
  assign dim_y = 4'(last_y) + 4'd1;
  assign dim_n = 4'(last_n) + 4'd1;
  assign dim_w = 4'(last_w) + 4'd1;
  assign dim_l = 4'(last_l) + 4'd1;
  assign dim_r = 4'(last_r) + 4'd1;
  assign dim_s = 4'(last_s) + 4'd1;
  assign dim_m = 4'(last_m) + 4'd1;

  // A request stays asserted until its innermost enable transfers one word.
  // Outer enables mark row and plane boundaries. Independent banks may stall.
  assign w_out_l_enable = active[0] && w1 == 0;
  assign w_out_x_enable = active[0];
  assign k_out_i_enable = active[1] && k1 == 0 && k2 == 0;
  assign k_out_l_enable = active[1] && k2 == 0;
  assign k_out_k_enable = active[1];
  assign u_out_l_enable = active[2] && u1 == 0;
  assign u_out_p_enable = active[2];
  assign v_out_l_enable = active[3] && v1 == 0;
  assign v_out_s_enable = active[3];
  assign d_out_i_enable = active[4] && d1 == 0 && d2 == 0;
  assign d_out_l_enable = active[4] && d2 == 0;
  assign d_out_m_enable = active[4];
  assign b_out_enable   = active[5];
  assign x_out_enable   = active[6];
  assign p_out_i_enable = active[7] && p1 == 0 && p2 == 0;
  assign p_out_y_enable = active[7] && p2 == 0;
  assign p_out_k_enable = active[7];
  assign q_out_y_enable = active[8] && q1 == 0;
  assign q_out_l_enable = active[8];

  // Do not clear the operand RAMs on reset. Each frame overwrites every used word.
  always @(posedge clk) begin : p_load_operands
    if (active[0] && w_in_x_enable && (w1 != 0 || w_in_l_enable)) begin
      w_ram[{w0, w1}] <= w_in;
    end
    if (active[1] && k_in_k_enable && (k1 != 0 || k2 != 0 || k_in_i_enable) && (k2 != 0 || k_in_l_enable)) begin
      k_ram[{k0, k1, k2}] <= k_in;
    end
    if (active[2] && u_in_p_enable && (u1 != 0 || u_in_l_enable)) begin
      u_ram[{u0, u1}] <= u_in;
    end
    if (active[3] && v_in_s_enable && (v1 != 0 || v_in_l_enable)) begin
      v_ram[{v0, v1}] <= v_in;
    end
    if (active[4] && d_in_m_enable && (d1 != 0 || d2 != 0 || d_in_i_enable) && (d2 != 0 || d_in_l_enable)) begin
      d_ram[{d0, d1, d2}] <= d_in;
    end
    if (active[5] && b_in_enable) begin
      b_ram[b0] <= b_in;
    end
    if (active[6] && x_in_enable) begin
      x_ram[x0] <= x_in;
    end
    if (active[7] && p_in_k_enable && (p1 != 0 || p2 != 0 || p_in_i_enable) && (p2 != 0 || p_in_y_enable)) begin
      p_ram[{p0, p1, p2}] <= p_in;
    end
    if (active[8] && q_in_l_enable && (q1 != 0 || q_in_y_enable)) begin
      q_ram[{q0, q1}] <= q_in;
    end
  end

  // Handle the track inputs.
  always @(posedge clk or negedge rst) begin : p_track_inputs
    if (!rst) begin
      active <= 0;
    end else begin
      if (state == STATE_IDLE && start && valid_sizes) begin
        active <= 9'h1ff;
        w0     <= 0;
        w1     <= 0;
        k0     <= 0;
        k1     <= 0;
        k2     <= 0;
        u0     <= 0;
        u1     <= 0;
        v0     <= 0;
        v1     <= 0;
        d0     <= 0;
        d1     <= 0;
        d2     <= 0;
        b0     <= 0;
        x0     <= 0;
        p0     <= 0;
        p1     <= 0;
        p2     <= 0;
        q0     <= 0;
        q1     <= 0;
      end else begin
        if (active[0] && w_in_x_enable && (w1 != 0 || w_in_l_enable)) begin
          if (w1 == last_x) begin
            w1 <= 0;
            if (w0 == last_l) begin
              w0        <= 0;
              active[0] <= 0;
            end else begin
              w0 <= w0 + 1;
            end
          end else begin
            w1 <= w1 + 1;
          end
        end
        if (active[1] && k_in_k_enable && (k1 != 0 || k2 != 0 || k_in_i_enable) && (k2 != 0 || k_in_l_enable)) begin
          if (k2 == last_w) begin
            k2 <= 0;
            if (k1 == last_l) begin
              k1 <= 0;
              if (k0 == last_r) begin
                k0        <= 0;
                active[1] <= 0;
              end else begin
                k0 <= k0 + 1;
              end
            end else begin
              k1 <= k1 + 1;
            end
          end else begin
            k2 <= k2 + 1;
          end
        end
        if (active[2] && u_in_p_enable && (u1 != 0 || u_in_l_enable)) begin
          if (u1 == last_l) begin
            u1 <= 0;
            if (u0 == last_l) begin
              u0        <= 0;
              active[2] <= 0;
            end else begin
              u0 <= u0 + 1;
            end
          end else begin
            u1 <= u1 + 1;
          end
        end
        if (active[3] && v_in_s_enable && (v1 != 0 || v_in_l_enable)) begin
          if (v1 == last_s) begin
            v1 <= 0;
            if (v0 == last_l) begin
              v0        <= 0;
              active[3] <= 0;
            end else begin
              v0 <= v0 + 1;
            end
          end else begin
            v1 <= v1 + 1;
          end
        end
        if (active[4] && d_in_m_enable && (d1 != 0 || d2 != 0 || d_in_i_enable) && (d2 != 0 || d_in_l_enable)) begin
          if (d2 == last_m) begin
            d2 <= 0;
            if (d1 == last_l) begin
              d1 <= 0;
              if (d0 == last_r) begin
                d0        <= 0;
                active[4] <= 0;
              end else begin
                d0 <= d0 + 1;
              end
            end else begin
              d1 <= d1 + 1;
            end
          end else begin
            d2 <= d2 + 1;
          end
        end
        if (active[5] && b_in_enable) begin
          if (b0 == last_l) begin
            b0        <= 0;
            active[5] <= 0;
          end else begin
            b0 <= b0 + 1;
          end
        end
        if (active[6] && x_in_enable) begin
          if (x0 == last_x) begin
            x0        <= 0;
            active[6] <= 0;
          end else begin
            x0 <= x0 + 1;
          end
        end
        if (active[7] && p_in_k_enable && (p1 != 0 || p2 != 0 || p_in_i_enable) && (p2 != 0 || p_in_y_enable)) begin
          if (p2 == last_w) begin
            p2 <= 0;
            if (p1 == last_y) begin
              p1 <= 0;
              if (p0 == last_r) begin
                p0        <= 0;
                active[7] <= 0;
              end else begin
                p0 <= p0 + 1;
              end
            end else begin
              p1 <= p1 + 1;
            end
          end else begin
            p2 <= p2 + 1;
          end
        end
        if (active[8] && q_in_l_enable && (q1 != 0 || q_in_y_enable)) begin
          if (q1 == last_l) begin
            q1 <= 0;
            if (q0 == last_y) begin
              q0        <= 0;
              active[8] <= 0;
            end else begin
              q0 <= q0 + 1;
            end
          end else begin
            q1 <= q1 + 1;
          end
        end
      end
    end
  end

  // Stream V and D in transposed order for the two dot products. The controller
  // consumes their original order. No read uses a partially updated hidden vector.
  assign start_xi       = (state == STATE_LAUNCH_XI ? 1 : 0);
  assign xi_proj_word   = v_ram[{send_sl1, send_sl0}];
  assign xi_hidden_word = (step_idx == 1 ? 64'h0000000000000000 : hidden_ram[send_l0]);
  // Connect the interface vector to its local interface.
  accelerator_interface_vector u_interface_vector (
    .clk           (clk),
    .rst           (rst),
    .start         (start_xi),
    .ready         (ready_xi),
    .u_in_s_enable (sending_sl),
    .u_in_l_enable (sending_sl),
    .u_out_s_enable(),
    .u_out_l_enable(),
    .h_in_enable   (sending_l),
    .h_out_enable  (),
    .xi_out_enable (valid_xi),
    .size_s_in     (dim_s),
    .size_l_in     (dim_l),
    .u_in          (xi_proj_word),
    .h_in          (xi_hidden_word),
    .xi_out        (result_xi)
  );

  assign start_rho        = (state == STATE_LAUNCH_RHO ? 1 : 0);
  assign rho_decoder_word = d_ram[{send_rml0, send_rml2, send_rml1}];
  assign rho_heads_word   = (step_idx == 1 ? 64'h0000000000000000 : hidden_ram[send_rl1]);
  // Connect the interface matrix to its local interface.
  accelerator_interface_matrix u_interface_matrix (
    .clk             (clk),
    .rst             (rst),
    .start           (start_rho),
    .ready           (ready_rho),
    .u_in_i_enable   (sending_rml),
    .u_in_m_enable   (sending_rml),
    .u_in_l_enable   (sending_rml),
    .u_out_i_enable  (),
    .u_out_m_enable  (),
    .u_out_l_enable  (),
    .h_in_i_enable   (sending_rl),
    .h_in_l_enable   (sending_rl),
    .h_out_i_enable  (),
    .h_out_l_enable  (),
    .rho_out_i_enable(),
    .rho_out_m_enable(valid_rho),
    .size_m_in       (dim_m),
    .size_r_in       (dim_r),
    .size_l_in       (dim_l),
    .u_in            (rho_decoder_word),
    .h_in            (rho_heads_word),
    .rho_out         (result_rho)
  );

  assign start_erase        = (state == STATE_LAUNCH_ERASE ? 1 : 0);
  assign erase_memory_word  = (step_idx == 1 ? 64'h0000000000000000 : memory_ram[{send_nw0, send_nw1}]);
  assign erase_weights_word = (step_idx == 1 ? 64'h0000000000000000 : weights_ram[{send_rn0, send_rn1}]);
  assign erase_update_word  = xi_ram[3'(send_w0)+dim_w[2:0]];
  // Connect the erasing to its local interface.
  accelerator_erasing u_erasing (
    .clk           (clk),
    .rst           (rst),
    .start         (start_erase),
    .ready         (ready_erase),
    .m_in_j_enable (sending_nw),
    .m_in_k_enable (sending_nw),
    .w_in_i_enable (sending_rn),
    .w_in_j_enable (sending_rn),
    .e_in_enable   (sending_w),
    .w_out_i_enable(),
    .w_out_j_enable(),
    .e_out_enable  (),
    .m_out_j_enable(),
    .m_out_k_enable(valid_erase),
    .size_r_in     (dim_r),
    .size_n_in     (dim_n),
    .size_w_in     (dim_w),
    .m_in          (erase_memory_word),
    .e_in          (erase_update_word),
    .w_in          (erase_weights_word),
    .m_out         (result_erase)
  );

  assign start_write        = (state == STATE_LAUNCH_WRITE ? 1 : 0);
  assign write_memory_word  = memory_ram[{send_nw0, send_nw1}];
  assign write_weights_word = (step_idx == 1 ? 64'h0000000000000000 : weights_ram[{send_rn0, send_rn1}]);
  assign write_update_word  = xi_ram[3'(send_w0)];
  // Connect the writing to its local interface.
  accelerator_writing u_writing (
    .clk           (clk),
    .rst           (rst),
    .start         (start_write),
    .ready         (ready_write),
    .m_in_j_enable (sending_nw),
    .m_in_k_enable (sending_nw),
    .w_in_i_enable (sending_rn),
    .w_in_j_enable (sending_rn),
    .a_in_enable   (sending_w),
    .w_out_i_enable(),
    .w_out_j_enable(),
    .a_out_enable  (),
    .m_out_j_enable(),
    .m_out_k_enable(valid_write),
    .size_r_in     (dim_r),
    .size_n_in     (dim_n),
    .size_w_in     (dim_w),
    .m_in          (write_memory_word),
    .a_in          (write_update_word),
    .w_in          (write_weights_word),
    .m_out         (result_write)
  );

  assign start_read        = (state == STATE_LAUNCH_READ ? 1 : 0);
  assign read_memory_word  = memory_ram[{send_nw0, send_nw1}];
  assign read_weights_word = (step_idx == 1 ? 64'h0000000000000000 : weights_ram[{send_rn0, send_rn1}]);
  // Connect the reading to its local interface.
  accelerator_reading u_reading (
    .clk           (clk),
    .rst           (rst),
    .start         (start_read),
    .ready         (ready_read),
    .m_in_j_enable (sending_nw),
    .m_in_k_enable (sending_nw),
    .w_in_i_enable (sending_rn),
    .w_in_j_enable (sending_rn),
    .m_out_j_enable(),
    .m_out_k_enable(),
    .w_out_i_enable(),
    .w_out_j_enable(),
    .r_out_i_enable(),
    .r_out_k_enable(valid_read),
    .size_r_in     (dim_r),
    .size_n_in     (dim_n),
    .size_w_in     (dim_w),
    .w_in          (read_weights_word),
    .m_in          (read_memory_word),
    .r_out         (result_read)
  );

  assign start_addr        = (state == STATE_LAUNCH_ADDR ? 1 : 0);
  assign addr_keys_word    = rho_ram[{send_rw0, 4'(last_n)+4'd4+4'(send_rw1)}];
  assign addr_beta_word    = rho_ram[{send_r0, 4'(last_n)+4'd3}];
  assign addr_gate_word    = rho_ram[{send_r0, 4'(last_n)+4'd2}];
  assign addr_shift_word   = rho_ram[{send_rn0, 4'(send_rn1)+4'd1}];
  assign addr_gamma_word   = rho_ram[{send_r0, 4'(0)}];
  assign addr_memory_word  = memory_ram[{send_nw0, send_nw1}];
  assign addr_weights_word = (step_idx == 1 ? 64'h0000000000000000 : weights_ram[{send_rn0, send_rn1}]);
  // Connect the addressing to its local interface.
  accelerator_addressing u_addressing (
    .clk             (clk),
    .rst             (rst),
    .start           (start_addr),
    .ready           (ready_addr),
    .k_in_i_enable   (sending_rw),
    .k_in_k_enable   (sending_rw),
    .beta_in_enable  (sending_r),
    .g_in_enable     (sending_r),
    .s_in_i_enable   (sending_rn),
    .s_in_j_enable   (sending_rn),
    .gamma_in_enable (sending_r),
    .k_out_i_enable  (),
    .k_out_k_enable  (),
    .beta_out_enable (),
    .g_out_enable    (),
    .s_out_i_enable  (),
    .s_out_j_enable  (),
    .gamma_out_enable(),
    .m_in_j_enable   (sending_nw),
    .m_in_k_enable   (sending_nw),
    .m_out_j_enable  (),
    .m_out_k_enable  (),
    .w_in_i_enable   (sending_rn),
    .w_in_j_enable   (sending_rn),
    .w_out_i_enable  (),
    .w_out_j_enable  (valid_addr),
    .size_r_in       (dim_r),
    .size_n_in       (dim_n),
    .size_w_in       (dim_w),
    .k_in            (addr_keys_word),
    .beta_in         (addr_beta_word),
    .g_in            (addr_gate_word),
    .s_in            (addr_shift_word),
    .gamma_in        (addr_gamma_word),
    .m_in            (addr_memory_word),
    .w_in            (addr_weights_word),
    .w_out           (result_addr)
  );

  assign start_ctrl       = (state == STATE_LAUNCH_CTRL ? 1 : 0);
  assign ctrl_w_word      = w_ram[{send_lx0, send_lx1}];
  assign ctrl_k_word      = k_ram[{send_rlw0, send_rlw1, send_rlw2}];
  assign ctrl_u_word      = u_ram[{send_ll0, send_ll1}];
  assign ctrl_v_word      = v_ram[{send_ls0, send_ls1}];
  assign ctrl_d_word      = d_ram[{send_rlm0, send_rlm1, send_rlm2}];
  assign ctrl_b_word      = b_ram[send_l0];
  assign ctrl_x_word      = x_ram[send_x0];
  assign ctrl_reads_word  = reads_ram[{send_rw0, send_rw1}];
  assign ctrl_rho_word    = rho_ram[{send_rm0, send_rm1}];
  assign ctrl_xi_word     = xi_ram[send_s0];
  assign ctrl_hidden_word = (step_idx == 1 ? 64'h0000000000000000 : hidden_ram[send_l0]);
  // Connect the controller to its local interface.
  accelerator_controller #(
    .USE_LSTM(USE_LSTM)
  ) controller (
    .clk             (clk),
    .rst             (ctrl_rst),
    .start           (start_ctrl),
    .ready           (ready_ctrl),
    .w_in_l_enable   (sending_lx),
    .w_in_x_enable   (sending_lx),
    .w_out_l_enable  (),
    .w_out_x_enable  (),
    .k_in_i_enable   (sending_rlw),
    .k_in_l_enable   (sending_rlw),
    .k_in_k_enable   (sending_rlw),
    .k_out_i_enable  (),
    .k_out_l_enable  (),
    .k_out_k_enable  (),
    .d_in_i_enable   (sending_rlm),
    .d_in_l_enable   (sending_rlm),
    .d_in_m_enable   (sending_rlm),
    .d_out_i_enable  (),
    .d_out_l_enable  (),
    .d_out_m_enable  (),
    .u_in_l_enable   (sending_ll),
    .u_in_p_enable   (sending_ll),
    .u_out_l_enable  (),
    .u_out_p_enable  (),
    .v_in_l_enable   (sending_ls),
    .v_in_s_enable   (sending_ls),
    .v_out_l_enable  (),
    .v_out_s_enable  (),
    .b_in_enable     (sending_l),
    .b_out_enable    (),
    .x_in_enable     (sending_x),
    .x_out_enable    (),
    .r_in_i_enable   (sending_rw),
    .r_in_k_enable   (sending_rw),
    .r_out_i_enable  (),
    .r_out_k_enable  (),
    .rho_in_i_enable (sending_rm),
    .rho_in_m_enable (sending_rm),
    .rho_out_i_enable(),
    .rho_out_m_enable(),
    .xi_in_enable    (sending_s),
    .xi_out_enable   (),
    .h_in_enable     (sending_l),
    .h_out_enable    (valid_ctrl),
    .size_x_in       (dim_x),
    .size_w_in       (dim_w),
    .size_l_in       (dim_l),
    .size_r_in       (dim_r),
    .size_s_in       (dim_s),
    .size_m_in       (dim_m),
    .w_in            (ctrl_w_word),
    .d_in            (ctrl_d_word),
    .k_in            (ctrl_k_word),
    .u_in            (ctrl_u_word),
    .v_in            (ctrl_v_word),
    .b_in            (ctrl_b_word),
    .x_in            (ctrl_x_word),
    .r_in            (ctrl_reads_word),
    .rho_in          (ctrl_rho_word),
    .xi_in           (ctrl_xi_word),
    .h_in            (ctrl_hidden_word),
    .h_out           (result_ctrl)
  );

  assign start_out       = (state == STATE_LAUNCH_OUT ? 1 : 0);
  assign out_p_word      = p_ram[{send_ryw0, send_ryw1, send_ryw2}];
  assign out_q_word      = q_ram[{send_yl0, send_yl1}];
  assign out_reads_word  = reads_ram[{send_rw0, send_rw1}];
  assign out_hidden_word = hidden_ram[send_l0];
  // Connect the output vector to its local interface.
  accelerator_output_vector u_output_vector (
    .clk           (clk),
    .rst           (rst),
    .start         (start_out),
    .ready         (ready_out),
    .p_in_i_enable (sending_ryw),
    .p_in_y_enable (sending_ryw),
    .p_in_k_enable (sending_ryw),
    .p_out_i_enable(),
    .p_out_y_enable(),
    .p_out_k_enable(),
    .r_in_i_enable (sending_rw),
    .r_in_k_enable (sending_rw),
    .r_out_i_enable(),
    .r_out_k_enable(),
    .q_in_y_enable (sending_yl),
    .q_in_l_enable (sending_yl),
    .q_out_y_enable(),
    .q_out_l_enable(),
    .h_in_enable   (sending_l),
    .h_out_enable  (),
    .y_out_enable  (valid_out),
    .size_y_in     (dim_y),
    .size_l_in     (dim_l),
    .size_w_in     (dim_w),
    .size_r_in     (dim_r),
    .p_in          (out_p_word),
    .r_in          (out_reads_word),
    .q_in          (out_q_word),
    .h_in          (out_hidden_word),
    .y_out         (result_out)
  );

  // A start edge arms each stream. Stop at its last element independently.
  always @(posedge clk or negedge rst) begin : p_send_operands
    if (!rst) begin
      sending_l   <= 0;
      sending_ll  <= 0;
      sending_ls  <= 0;
      sending_lx  <= 0;
      sending_nw  <= 0;
      sending_r   <= 0;
      sending_rl  <= 0;
      sending_rlm <= 0;
      sending_rlw <= 0;
      sending_rm  <= 0;
      sending_rml <= 0;
      sending_rn  <= 0;
      sending_rw  <= 0;
      sending_ryw <= 0;
      sending_s   <= 0;
      sending_sl  <= 0;
      sending_w   <= 0;
      sending_x   <= 0;
      sending_yl  <= 0;
    end else begin
      if (start_xi || start_ctrl || start_out) begin
        sending_l <= 1;
        send_l0   <= 0;
      end else begin
        if (sending_l) begin
          if (send_l0 == last_l) begin
            send_l0   <= 0;
            sending_l <= 0;
          end else begin
            send_l0 <= send_l0 + 1;
          end
        end
      end
      if (start_ctrl) begin
        sending_ll <= 1;
        send_ll0   <= 0;
        send_ll1   <= 0;
      end else begin
        if (sending_ll) begin
          if (send_ll1 == last_l) begin
            send_ll1 <= 0;
            if (send_ll0 == last_l) begin
              send_ll0   <= 0;
              sending_ll <= 0;
            end else begin
              send_ll0 <= send_ll0 + 1;
            end
          end else begin
            send_ll1 <= send_ll1 + 1;
          end
        end
      end
      if (start_ctrl) begin
        sending_ls <= 1;
        send_ls0   <= 0;
        send_ls1   <= 0;
      end else begin
        if (sending_ls) begin
          if (send_ls1 == last_s) begin
            send_ls1 <= 0;
            if (send_ls0 == last_l) begin
              send_ls0   <= 0;
              sending_ls <= 0;
            end else begin
              send_ls0 <= send_ls0 + 1;
            end
          end else begin
            send_ls1 <= send_ls1 + 1;
          end
        end
      end
      if (start_ctrl) begin
        sending_lx <= 1;
        send_lx0   <= 0;
        send_lx1   <= 0;
      end else begin
        if (sending_lx) begin
          if (send_lx1 == last_x) begin
            send_lx1 <= 0;
            if (send_lx0 == last_l) begin
              send_lx0   <= 0;
              sending_lx <= 0;
            end else begin
              send_lx0 <= send_lx0 + 1;
            end
          end else begin
            send_lx1 <= send_lx1 + 1;
          end
        end
      end
      if (start_erase || start_write || start_read || start_addr) begin
        sending_nw <= 1;
        send_nw0   <= 0;
        send_nw1   <= 0;
      end else begin
        if (sending_nw) begin
          if (send_nw1 == last_w) begin
            send_nw1 <= 0;
            if (send_nw0 == last_n) begin
              send_nw0   <= 0;
              sending_nw <= 0;
            end else begin
              send_nw0 <= send_nw0 + 1;
            end
          end else begin
            send_nw1 <= send_nw1 + 1;
          end
        end
      end
      if (start_addr) begin
        sending_r <= 1;
        send_r0   <= 0;
      end else begin
        if (sending_r) begin
          if (send_r0 == last_r) begin
            send_r0   <= 0;
            sending_r <= 0;
          end else begin
            send_r0 <= send_r0 + 1;
          end
        end
      end
      if (start_rho) begin
        sending_rl <= 1;
        send_rl0   <= 0;
        send_rl1   <= 0;
      end else begin
        if (sending_rl) begin
          if (send_rl1 == last_l) begin
            send_rl1 <= 0;
            if (send_rl0 == last_r) begin
              send_rl0   <= 0;
              sending_rl <= 0;
            end else begin
              send_rl0 <= send_rl0 + 1;
            end
          end else begin
            send_rl1 <= send_rl1 + 1;
          end
        end
      end
      if (start_ctrl) begin
        sending_rlm <= 1;
        send_rlm0   <= 0;
        send_rlm1   <= 0;
        send_rlm2   <= 0;
      end else begin
        if (sending_rlm) begin
          if (send_rlm2 == last_m) begin
            send_rlm2 <= 0;
            if (send_rlm1 == last_l) begin
              send_rlm1 <= 0;
              if (send_rlm0 == last_r) begin
                send_rlm0   <= 0;
                sending_rlm <= 0;
              end else begin
                send_rlm0 <= send_rlm0 + 1;
              end
            end else begin
              send_rlm1 <= send_rlm1 + 1;
            end
          end else begin
            send_rlm2 <= send_rlm2 + 1;
          end
        end
      end
      if (start_ctrl) begin
        sending_rlw <= 1;
        send_rlw0   <= 0;
        send_rlw1   <= 0;
        send_rlw2   <= 0;
      end else begin
        if (sending_rlw) begin
          if (send_rlw2 == last_w) begin
            send_rlw2 <= 0;
            if (send_rlw1 == last_l) begin
              send_rlw1 <= 0;
              if (send_rlw0 == last_r) begin
                send_rlw0   <= 0;
                sending_rlw <= 0;
              end else begin
                send_rlw0 <= send_rlw0 + 1;
              end
            end else begin
              send_rlw1 <= send_rlw1 + 1;
            end
          end else begin
            send_rlw2 <= send_rlw2 + 1;
          end
        end
      end
      if (start_ctrl) begin
        sending_rm <= 1;
        send_rm0   <= 0;
        send_rm1   <= 0;
      end else begin
        if (sending_rm) begin
          if (send_rm1 == last_m) begin
            send_rm1 <= 0;
            if (send_rm0 == last_r) begin
              send_rm0   <= 0;
              sending_rm <= 0;
            end else begin
              send_rm0 <= send_rm0 + 1;
            end
          end else begin
            send_rm1 <= send_rm1 + 1;
          end
        end
      end
      if (start_rho) begin
        sending_rml <= 1;
        send_rml0   <= 0;
        send_rml1   <= 0;
        send_rml2   <= 0;
      end else begin
        if (sending_rml) begin
          if (send_rml2 == last_l) begin
            send_rml2 <= 0;
            if (send_rml1 == last_m) begin
              send_rml1 <= 0;
              if (send_rml0 == last_r) begin
                send_rml0   <= 0;
                sending_rml <= 0;
              end else begin
                send_rml0 <= send_rml0 + 1;
              end
            end else begin
              send_rml1 <= send_rml1 + 1;
            end
          end else begin
            send_rml2 <= send_rml2 + 1;
          end
        end
      end
      if (start_erase || start_write || start_read || start_addr) begin
        sending_rn <= 1;
        send_rn0   <= 0;
        send_rn1   <= 0;
      end else begin
        if (sending_rn) begin
          if (send_rn1 == last_n) begin
            send_rn1 <= 0;
            if (send_rn0 == last_r) begin
              send_rn0   <= 0;
              sending_rn <= 0;
            end else begin
              send_rn0 <= send_rn0 + 1;
            end
          end else begin
            send_rn1 <= send_rn1 + 1;
          end
        end
      end
      if (start_addr || start_ctrl || start_out) begin
        sending_rw <= 1;
        send_rw0   <= 0;
        send_rw1   <= 0;
      end else begin
        if (sending_rw) begin
          if (send_rw1 == last_w) begin
            send_rw1 <= 0;
            if (send_rw0 == last_r) begin
              send_rw0   <= 0;
              sending_rw <= 0;
            end else begin
              send_rw0 <= send_rw0 + 1;
            end
          end else begin
            send_rw1 <= send_rw1 + 1;
          end
        end
      end
      if (start_out) begin
        sending_ryw <= 1;
        send_ryw0   <= 0;
        send_ryw1   <= 0;
        send_ryw2   <= 0;
      end else begin
        if (sending_ryw) begin
          if (send_ryw2 == last_w) begin
            send_ryw2 <= 0;
            if (send_ryw1 == last_y) begin
              send_ryw1 <= 0;
              if (send_ryw0 == last_r) begin
                send_ryw0   <= 0;
                sending_ryw <= 0;
              end else begin
                send_ryw0 <= send_ryw0 + 1;
              end
            end else begin
              send_ryw1 <= send_ryw1 + 1;
            end
          end else begin
            send_ryw2 <= send_ryw2 + 1;
          end
        end
      end
      if (start_ctrl) begin
        sending_s <= 1;
        send_s0   <= 0;
      end else begin
        if (sending_s) begin
          if (send_s0 == last_s) begin
            send_s0   <= 0;
            sending_s <= 0;
          end else begin
            send_s0 <= send_s0 + 1;
          end
        end
      end
      if (start_xi) begin
        sending_sl <= 1;
        send_sl0   <= 0;
        send_sl1   <= 0;
      end else begin
        if (sending_sl) begin
          if (send_sl1 == last_l) begin
            send_sl1 <= 0;
            if (send_sl0 == last_s) begin
              send_sl0   <= 0;
              sending_sl <= 0;
            end else begin
              send_sl0 <= send_sl0 + 1;
            end
          end else begin
            send_sl1 <= send_sl1 + 1;
          end
        end
      end
      if (start_erase || start_write) begin
        sending_w <= 1;
        send_w0   <= 0;
      end else begin
        if (sending_w) begin
          if (send_w0 == last_w) begin
            send_w0   <= 0;
            sending_w <= 0;
          end else begin
            send_w0 <= send_w0 + 1;
          end
        end
      end
      if (start_ctrl) begin
        sending_x <= 1;
        send_x0   <= 0;
      end else begin
        if (sending_x) begin
          if (send_x0 == last_x) begin
            send_x0   <= 0;
            sending_x <= 0;
          end else begin
            send_x0 <= send_x0 + 1;
          end
        end
      end
      if (start_out) begin
        sending_yl <= 1;
        send_yl0   <= 0;
        send_yl1   <= 0;
      end else begin
        if (sending_yl) begin
          if (send_yl1 == last_l) begin
            send_yl1 <= 0;
            if (send_yl0 == last_y) begin
              send_yl0   <= 0;
              sending_yl <= 0;
            end else begin
              send_yl0 <= send_yl0 + 1;
            end
          end else begin
            send_yl1 <= send_yl1 + 1;
          end
        end
      end
    end
  end

  // Consume the final data word on the same rising edge as READY.
  always @(posedge clk) begin : p_capture_results
    if (start_ctrl) begin
      recv_l0 <= 0;
    end else begin
      if (valid_ctrl) begin
        hidden_ram[recv_l0] <= result_ctrl;
        if (recv_l0 != last_l) begin
          recv_l0 <= recv_l0 + 1;
        end
      end
    end
    if (start_erase || start_write) begin
      recv_nw0 <= 0;
      recv_nw1 <= 0;
    end else begin
      if (valid_erase) begin
        memory_ram[{recv_nw0, recv_nw1}] <= result_erase;
        if (recv_nw1 == last_w) begin
          recv_nw1 <= 0;
          if (recv_nw0 != last_n) begin
            recv_nw0 <= recv_nw0 + 1;
          end
        end else begin
          recv_nw1 <= recv_nw1 + 1;
        end
      end
      if (valid_write) begin
        memory_ram[{recv_nw0, recv_nw1}] <= result_write;
        if (recv_nw1 == last_w) begin
          recv_nw1 <= 0;
          if (recv_nw0 != last_n) begin
            recv_nw0 <= recv_nw0 + 1;
          end
        end else begin
          recv_nw1 <= recv_nw1 + 1;
        end
      end
    end
    if (start_rho) begin
      recv_rm0 <= 0;
      recv_rm1 <= 0;
    end else begin
      if (valid_rho) begin
        rho_ram[{recv_rm0, recv_rm1}] <= result_rho;
        if (recv_rm1 == last_m) begin
          recv_rm1 <= 0;
          if (recv_rm0 != last_r) begin
            recv_rm0 <= recv_rm0 + 1;
          end
        end else begin
          recv_rm1 <= recv_rm1 + 1;
        end
      end
    end
    if (start_addr) begin
      recv_rn0 <= 0;
      recv_rn1 <= 0;
    end else begin
      if (valid_addr) begin
        weights_ram[{recv_rn0, recv_rn1}] <= result_addr;
        if (recv_rn1 == last_n) begin
          recv_rn1 <= 0;
          if (recv_rn0 != last_r) begin
            recv_rn0 <= recv_rn0 + 1;
          end
        end else begin
          recv_rn1 <= recv_rn1 + 1;
        end
      end
    end
    if (start_read) begin
      recv_rw0 <= 0;
      recv_rw1 <= 0;
    end else begin
      if (valid_read) begin
        reads_ram[{recv_rw0, recv_rw1}] <= result_read;
        if (recv_rw1 == last_w) begin
          recv_rw1 <= 0;
          if (recv_rw0 != last_r) begin
            recv_rw0 <= recv_rw0 + 1;
          end
        end else begin
          recv_rw1 <= recv_rw1 + 1;
        end
      end
    end
    if (start_xi) begin
      recv_s0 <= 0;
    end else begin
      if (valid_xi) begin
        xi_ram[recv_s0] <= result_xi;
        if (recv_s0 != last_s) begin
          recv_s0 <= recv_s0 + 1;
        end
      end
    end
  end

  // Handle the sequence frame.
  always @(posedge clk or negedge rst) begin : p_sequence_frame
    if (!rst) begin
      state        <= STATE_IDLE;
      ready        <= 0;
      y_out_enable <= 0;
      y_out        <= 64'h0000000000000000;
      ctrl_rst     <= 0;
      step_idx     <= 1;
    end else begin
      ready        <= 0;
      y_out_enable <= 0;
      case (state)
        STATE_IDLE: begin
          if (start && valid_sizes) begin
            ctrl_rst <= 0;
            step_idx <= 1;
            last_x   <= 2'(size_x_in - 4'd1);
            last_y   <= 2'(size_y_in - 4'd1);
            last_n   <= 2'(size_n_in - 4'd1);
            last_w   <= 2'(size_w_in - 4'd1);
            last_l   <= 2'(size_l_in - 4'd1);
            last_r   <= 2'(size_r_in - 4'd1);
            last_s   <= 3'(size_w_in * 4'd2 - 4'd1);
            last_m   <= 4'(size_n_in + size_w_in + 4'd2);
            state    <= STATE_LOAD_FRAME;
          end
        end
        STATE_LOAD_FRAME: begin
          if (active == 0) begin
            ctrl_rst <= 1;
            state    <= STATE_LAUNCH_XI;
          end
        end
        STATE_LAUNCH_XI: begin
          state <= STATE_WAIT_XI;
        end
        STATE_WAIT_XI: begin
          if (ready_xi) begin
            state <= STATE_LAUNCH_RHO;
          end
        end
        STATE_LAUNCH_RHO: begin
          state <= STATE_WAIT_RHO;
        end
        STATE_WAIT_RHO: begin
          if (ready_rho) begin
            state <= STATE_LAUNCH_ERASE;
          end
        end
        STATE_LAUNCH_ERASE: begin
          state <= STATE_WAIT_ERASE;
        end
        STATE_WAIT_ERASE: begin
          if (ready_erase) begin
            state <= STATE_LAUNCH_WRITE;
          end
        end
        STATE_LAUNCH_WRITE: begin
          state <= STATE_WAIT_WRITE;
        end
        STATE_WAIT_WRITE: begin
          if (ready_write) begin
            state <= STATE_LAUNCH_READ;
          end
        end
        STATE_LAUNCH_READ: begin
          state <= STATE_WAIT_READ;
        end
        STATE_WAIT_READ: begin
          if (ready_read) begin
            // New attention is only used on the following time step.
            if (step_idx < 16'(SIZE_T - 1)) begin
              state <= STATE_LAUNCH_ADDR;
            end else begin
              state <= STATE_LAUNCH_CTRL;
            end
          end
        end
        STATE_LAUNCH_ADDR: begin
          state <= STATE_WAIT_ADDR;
        end
        STATE_WAIT_ADDR: begin
          if (ready_addr) begin
            state <= STATE_LAUNCH_CTRL;
          end
        end
        STATE_LAUNCH_CTRL: begin
          state <= STATE_WAIT_CTRL;
        end
        STATE_WAIT_CTRL: begin
          if (ready_ctrl) begin
            if (step_idx < 16'(SIZE_T - 1)) begin
              step_idx <= step_idx + 1;
              state    <= STATE_LAUNCH_XI;
            end else begin
              state <= STATE_LAUNCH_OUT;
            end
          end
        end
        STATE_LAUNCH_OUT: begin
          state <= STATE_WAIT_OUT;
        end
        STATE_WAIT_OUT: begin
          if (valid_out) begin
            y_out_enable <= 1;
            y_out        <= result_out;
          end
          if (ready_out) begin
            ready <= 1;
            state <= STATE_IDLE;
          end
        end
        default: state <= STATE_IDLE;
      endcase
    end
  end

endmodule
