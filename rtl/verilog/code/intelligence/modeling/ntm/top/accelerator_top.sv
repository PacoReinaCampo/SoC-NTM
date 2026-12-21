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

module accelerator_top #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4,
  parameter integer SIZE_T = 3,
  parameter USE_LSTM = 0
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input W_IN_L_ENABLE,
  input W_IN_X_ENABLE,

  output wire W_OUT_L_ENABLE,
  output wire W_OUT_X_ENABLE,

  input K_IN_I_ENABLE,
  input K_IN_L_ENABLE,
  input K_IN_K_ENABLE,

  output wire K_OUT_I_ENABLE,
  output wire K_OUT_L_ENABLE,
  output wire K_OUT_K_ENABLE,

  input U_IN_L_ENABLE,
  input U_IN_P_ENABLE,

  output wire U_OUT_L_ENABLE,
  output wire U_OUT_P_ENABLE,

  input V_IN_L_ENABLE,
  input V_IN_S_ENABLE,

  output wire V_OUT_L_ENABLE,
  output wire V_OUT_S_ENABLE,

  input D_IN_I_ENABLE,
  input D_IN_L_ENABLE,
  input D_IN_M_ENABLE,

  output wire D_OUT_I_ENABLE,
  output wire D_OUT_L_ENABLE,
  output wire D_OUT_M_ENABLE,

  input B_IN_ENABLE,

  output wire B_OUT_ENABLE,

  input X_IN_ENABLE,

  output wire X_OUT_ENABLE,

  input P_IN_I_ENABLE,
  input P_IN_Y_ENABLE,
  input P_IN_K_ENABLE,

  output wire P_OUT_I_ENABLE,
  output wire P_OUT_Y_ENABLE,
  output wire P_OUT_K_ENABLE,

  input Q_IN_Y_ENABLE,
  input Q_IN_L_ENABLE,

  output wire Q_OUT_Y_ENABLE,
  output wire Q_OUT_L_ENABLE,

  output reg Y_OUT_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_X_IN,
  input [CONTROL_SIZE-1:0] SIZE_Y_IN,
  input [CONTROL_SIZE-1:0] SIZE_N_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,
  input [CONTROL_SIZE-1:0] SIZE_R_IN,

  input [DATA_SIZE-1:0] W_IN,
  input [DATA_SIZE-1:0] K_IN,
  input [DATA_SIZE-1:0] U_IN,
  input [DATA_SIZE-1:0] V_IN,
  input [DATA_SIZE-1:0] D_IN,
  input [DATA_SIZE-1:0] B_IN,

  input [DATA_SIZE-1:0] X_IN,

  input [DATA_SIZE-1:0] P_IN,
  input [DATA_SIZE-1:0] Q_IN,

  output reg [DATA_SIZE-1:0] Y_OUT
);

  // Each frame begins with zero hidden state, memory, cell state and attention.
  // SIZE_T includes the reset step, as in model_top. USE_LSTM selects the shared-gate cell.
  // Inputs are binary64 in row-major order. All six external extents are 1..4.
  typedef enum logic [4:0] {
    IDLE, LOAD_FRAME, LAUNCH_XI, WAIT_XI, LAUNCH_RHO,
    WAIT_RHO, LAUNCH_ERASE, WAIT_ERASE, LAUNCH_WRITE, WAIT_WRITE,
    LAUNCH_READ, WAIT_READ, LAUNCH_ADDR, WAIT_ADDR, LAUNCH_CTRL,
    WAIT_CTRL, LAUNCH_OUT, WAIT_OUT
  } state_t;
  state_t state;
  wire valid_sizes = (SIZE_X_IN >= 1 && SIZE_X_IN <= 4) &&
                     (SIZE_Y_IN >= 1 && SIZE_Y_IN <= 4) &&
                     (SIZE_N_IN >= 1 && SIZE_N_IN <= 4) &&
                     (SIZE_W_IN >= 1 && SIZE_W_IN <= 4) &&
                     (SIZE_L_IN >= 1 && SIZE_L_IN <= 4) &&
                     (SIZE_R_IN >= 1 && SIZE_R_IN <= 4);
  reg [8:0] active;
  reg [1:0] last_x;
  reg [1:0] last_y;
  reg [1:0] last_w;
  reg [1:0] last_l;
  reg [1:0] last_r;
  reg [2:0] last_s;
  reg [3:0] last_m;
  reg [1:0] w0;
  reg [1:0] w1;
  reg [1:0] k0;
  reg [1:0] k1;
  reg [1:0] k2;
  reg [1:0] u0;
  reg [1:0] u1;
  reg [1:0] v0;
  reg [2:0] v1;
  reg [1:0] d0;
  reg [1:0] d1;
  reg [3:0] d2;
  reg [1:0] b0;
  reg [1:0] x0;
  reg [1:0] p0;
  reg [1:0] p1;
  reg [1:0] p2;
  reg [1:0] q0;
  reg [1:0] q1;
  reg [1:0] last_n;
  reg [15:0] step_idx;
  reg ctrl_rst;
  wire [3:0] dim_x;
  wire [3:0] dim_y;
  wire [3:0] dim_n;
  wire [3:0] dim_w;
  wire [3:0] dim_l;
  wire [3:0] dim_r;
  wire [3:0] dim_s;
  wire [3:0] dim_m;
  reg [63:0] b_ram [0:3];
  reg [63:0] x_ram [0:3];
  reg [63:0] hidden_ram [0:3];
  reg [63:0] xi_ram [0:7];
  reg [63:0] w_ram [0:15];
  reg [63:0] u_ram [0:15];
  reg [63:0] q_ram [0:15];
  reg [63:0] reads_ram [0:15];
  reg [63:0] memory_ram [0:15];
  reg [63:0] weights_ram [0:15];
  reg [63:0] v_ram [0:31];
  reg [63:0] k_ram [0:63];
  reg [63:0] p_ram [0:63];
  reg [63:0] rho_ram [0:63];
  reg [63:0] d_ram [0:255];

  reg sending_l;
  reg [1:0] send_l0;
  reg sending_ll;
  reg [1:0] send_ll0;
  reg [1:0] send_ll1;
  reg sending_ls;
  reg [1:0] send_ls0;
  reg [2:0] send_ls1;
  reg sending_lx;
  reg [1:0] send_lx0;
  reg [1:0] send_lx1;
  reg sending_nw;
  reg [1:0] send_nw0;
  reg [1:0] send_nw1;
  reg sending_r;
  reg [1:0] send_r0;
  reg sending_rl;
  reg [1:0] send_rl0;
  reg [1:0] send_rl1;
  reg sending_rlm;
  reg [1:0] send_rlm0;
  reg [1:0] send_rlm1;
  reg [3:0] send_rlm2;
  reg sending_rlw;
  reg [1:0] send_rlw0;
  reg [1:0] send_rlw1;
  reg [1:0] send_rlw2;
  reg sending_rm;
  reg [1:0] send_rm0;
  reg [3:0] send_rm1;
  reg sending_rml;
  reg [1:0] send_rml0;
  reg [3:0] send_rml1;
  reg [1:0] send_rml2;
  reg sending_rn;
  reg [1:0] send_rn0;
  reg [1:0] send_rn1;
  reg sending_rw;
  reg [1:0] send_rw0;
  reg [1:0] send_rw1;
  reg sending_ryw;
  reg [1:0] send_ryw0;
  reg [1:0] send_ryw1;
  reg [1:0] send_ryw2;
  reg sending_s;
  reg [2:0] send_s0;
  reg sending_sl;
  reg [2:0] send_sl0;
  reg [1:0] send_sl1;
  reg sending_w;
  reg [1:0] send_w0;
  reg sending_x;
  reg [1:0] send_x0;
  reg sending_yl;
  reg [1:0] send_yl0;
  reg [1:0] send_yl1;
  reg [1:0] recv_l0;
  reg [1:0] recv_nw0;
  reg [1:0] recv_nw1;
  reg [1:0] recv_rm0;
  reg [3:0] recv_rm1;
  reg [1:0] recv_rn0;
  reg [1:0] recv_rn1;
  reg [1:0] recv_rw0;
  reg [1:0] recv_rw1;
  reg [2:0] recv_s0;
  wire start_xi, ready_xi, valid_xi;
  wire [63:0] result_xi;
  wire [63:0] xi_proj_word;
  wire [63:0] xi_hidden_word;
  wire start_rho, ready_rho, valid_rho;
  wire [63:0] result_rho;
  wire [63:0] rho_decoder_word;
  wire [63:0] rho_heads_word;
  wire start_erase, ready_erase, valid_erase;
  wire [63:0] result_erase;
  wire [63:0] erase_memory_word;
  wire [63:0] erase_weights_word;
  wire [63:0] erase_update_word;
  wire start_write, ready_write, valid_write;
  wire [63:0] result_write;
  wire [63:0] write_memory_word;
  wire [63:0] write_weights_word;
  wire [63:0] write_update_word;
  wire start_read, ready_read, valid_read;
  wire [63:0] result_read;
  wire [63:0] read_memory_word;
  wire [63:0] read_weights_word;
  wire start_addr, ready_addr, valid_addr;
  wire [63:0] result_addr;
  wire [63:0] addr_keys_word;
  wire [63:0] addr_beta_word;
  wire [63:0] addr_gate_word;
  wire [63:0] addr_shift_word;
  wire [63:0] addr_gamma_word;
  wire [63:0] addr_memory_word;
  wire [63:0] addr_weights_word;
  wire start_ctrl, ready_ctrl, valid_ctrl;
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
  wire start_out, ready_out, valid_out;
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
  assign W_OUT_L_ENABLE = active[0] && w1 == 0;
  assign W_OUT_X_ENABLE = active[0];
  assign K_OUT_I_ENABLE = active[1] && k1 == 0 && k2 == 0;
  assign K_OUT_L_ENABLE = active[1] && k2 == 0;
  assign K_OUT_K_ENABLE = active[1];
  assign U_OUT_L_ENABLE = active[2] && u1 == 0;
  assign U_OUT_P_ENABLE = active[2];
  assign V_OUT_L_ENABLE = active[3] && v1 == 0;
  assign V_OUT_S_ENABLE = active[3];
  assign D_OUT_I_ENABLE = active[4] && d1 == 0 && d2 == 0;
  assign D_OUT_L_ENABLE = active[4] && d2 == 0;
  assign D_OUT_M_ENABLE = active[4];
  assign B_OUT_ENABLE = active[5];
  assign X_OUT_ENABLE = active[6];
  assign P_OUT_I_ENABLE = active[7] && p1 == 0 && p2 == 0;
  assign P_OUT_Y_ENABLE = active[7] && p2 == 0;
  assign P_OUT_K_ENABLE = active[7];
  assign Q_OUT_Y_ENABLE = active[8] && q1 == 0;
  assign Q_OUT_L_ENABLE = active[8];

  // Do not clear the operand RAMs on reset. Each frame overwrites every used word.
  always @(posedge CLK) begin
    if (active[0] && W_IN_X_ENABLE &&
          (w1 != 0 || W_IN_L_ENABLE)) begin
      w_ram[{w0, w1}] <= W_IN;
    end
    if (active[1] && K_IN_K_ENABLE &&
          (k1 != 0 || k2 != 0 || K_IN_I_ENABLE) &&
          (k2 != 0 || K_IN_L_ENABLE)) begin
      k_ram[{k0, k1, k2}] <= K_IN;
    end
    if (active[2] && U_IN_P_ENABLE &&
          (u1 != 0 || U_IN_L_ENABLE)) begin
      u_ram[{u0, u1}] <= U_IN;
    end
    if (active[3] && V_IN_S_ENABLE &&
          (v1 != 0 || V_IN_L_ENABLE)) begin
      v_ram[{v0, v1}] <= V_IN;
    end
    if (active[4] && D_IN_M_ENABLE &&
          (d1 != 0 || d2 != 0 || D_IN_I_ENABLE) &&
          (d2 != 0 || D_IN_L_ENABLE)) begin
      d_ram[{d0, d1, d2}] <= D_IN;
    end
    if (active[5] && B_IN_ENABLE) begin
      b_ram[b0] <= B_IN;
    end
    if (active[6] && X_IN_ENABLE) begin
      x_ram[x0] <= X_IN;
    end
    if (active[7] && P_IN_K_ENABLE &&
          (p1 != 0 || p2 != 0 || P_IN_I_ENABLE) &&
          (p2 != 0 || P_IN_Y_ENABLE)) begin
      p_ram[{p0, p1, p2}] <= P_IN;
    end
    if (active[8] && Q_IN_L_ENABLE &&
          (q1 != 0 || Q_IN_Y_ENABLE)) begin
      q_ram[{q0, q1}] <= Q_IN;
    end
  end

  always @(posedge CLK or negedge RST) begin
    if (!RST) begin
      active <= 0;
    end else begin
      if (state == IDLE && START && valid_sizes) begin
        active <= 9'h1ff;
        w0 <= 0;
        w1 <= 0;
        k0 <= 0;
        k1 <= 0;
        k2 <= 0;
        u0 <= 0;
        u1 <= 0;
        v0 <= 0;
        v1 <= 0;
        d0 <= 0;
        d1 <= 0;
        d2 <= 0;
        b0 <= 0;
        x0 <= 0;
        p0 <= 0;
        p1 <= 0;
        p2 <= 0;
        q0 <= 0;
        q1 <= 0;
      end else begin
        if (active[0] && W_IN_X_ENABLE &&
          (w1 != 0 || W_IN_L_ENABLE)) begin
          if (w1 == last_x) begin
            w1 <= 0;
            if (w0 == last_l) begin
              w0 <= 0;
              active[0] <= 0;
            end else begin
              w0 <= w0 + 1;
            end
          end else begin
            w1 <= w1 + 1;
          end
        end
        if (active[1] && K_IN_K_ENABLE &&
          (k1 != 0 || k2 != 0 || K_IN_I_ENABLE) &&
          (k2 != 0 || K_IN_L_ENABLE)) begin
          if (k2 == last_w) begin
            k2 <= 0;
            if (k1 == last_l) begin
              k1 <= 0;
              if (k0 == last_r) begin
                k0 <= 0;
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
        if (active[2] && U_IN_P_ENABLE &&
          (u1 != 0 || U_IN_L_ENABLE)) begin
          if (u1 == last_l) begin
            u1 <= 0;
            if (u0 == last_l) begin
              u0 <= 0;
              active[2] <= 0;
            end else begin
              u0 <= u0 + 1;
            end
          end else begin
            u1 <= u1 + 1;
          end
        end
        if (active[3] && V_IN_S_ENABLE &&
          (v1 != 0 || V_IN_L_ENABLE)) begin
          if (v1 == last_s) begin
            v1 <= 0;
            if (v0 == last_l) begin
              v0 <= 0;
              active[3] <= 0;
            end else begin
              v0 <= v0 + 1;
            end
          end else begin
            v1 <= v1 + 1;
          end
        end
        if (active[4] && D_IN_M_ENABLE &&
          (d1 != 0 || d2 != 0 || D_IN_I_ENABLE) &&
          (d2 != 0 || D_IN_L_ENABLE)) begin
          if (d2 == last_m) begin
            d2 <= 0;
            if (d1 == last_l) begin
              d1 <= 0;
              if (d0 == last_r) begin
                d0 <= 0;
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
        if (active[5] && B_IN_ENABLE) begin
          if (b0 == last_l) begin
            b0 <= 0;
            active[5] <= 0;
          end else begin
            b0 <= b0 + 1;
          end
        end
        if (active[6] && X_IN_ENABLE) begin
          if (x0 == last_x) begin
            x0 <= 0;
            active[6] <= 0;
          end else begin
            x0 <= x0 + 1;
          end
        end
        if (active[7] && P_IN_K_ENABLE &&
          (p1 != 0 || p2 != 0 || P_IN_I_ENABLE) &&
          (p2 != 0 || P_IN_Y_ENABLE)) begin
          if (p2 == last_w) begin
            p2 <= 0;
            if (p1 == last_y) begin
              p1 <= 0;
              if (p0 == last_r) begin
                p0 <= 0;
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
        if (active[8] && Q_IN_L_ENABLE &&
          (q1 != 0 || Q_IN_Y_ENABLE)) begin
          if (q1 == last_l) begin
            q1 <= 0;
            if (q0 == last_y) begin
              q0 <= 0;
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
  assign start_xi = (state == LAUNCH_XI ? 1 : 0);
  assign xi_proj_word = v_ram[{send_sl1, send_sl0}];
  assign xi_hidden_word = (step_idx == 1 ? 64'h0000000000000000 : hidden_ram[send_l0]);
  accelerator_interface_vector interface_vector (
    .CLK(CLK),
    .RST(RST),
    .START(start_xi),
    .READY(ready_xi),
    .U_IN_S_ENABLE(sending_sl),
    .U_IN_L_ENABLE(sending_sl),
    .U_OUT_S_ENABLE(),
    .U_OUT_L_ENABLE(),
    .H_IN_ENABLE(sending_l),
    .H_OUT_ENABLE(),
    .XI_OUT_ENABLE(valid_xi),
    .SIZE_S_IN(dim_s),
    .SIZE_L_IN(dim_l),
    .U_IN(xi_proj_word),
    .H_IN(xi_hidden_word),
    .XI_OUT(result_xi)
  );

  assign start_rho = (state == LAUNCH_RHO ? 1 : 0);
  assign rho_decoder_word = d_ram[{send_rml0, send_rml2, send_rml1}];
  assign rho_heads_word = (step_idx == 1 ? 64'h0000000000000000 : hidden_ram[send_rl1]);
  accelerator_interface_matrix interface_matrix (
    .CLK(CLK),
    .RST(RST),
    .START(start_rho),
    .READY(ready_rho),
    .U_IN_I_ENABLE(sending_rml),
    .U_IN_M_ENABLE(sending_rml),
    .U_IN_L_ENABLE(sending_rml),
    .U_OUT_I_ENABLE(),
    .U_OUT_M_ENABLE(),
    .U_OUT_L_ENABLE(),
    .H_IN_I_ENABLE(sending_rl),
    .H_IN_L_ENABLE(sending_rl),
    .H_OUT_I_ENABLE(),
    .H_OUT_L_ENABLE(),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(valid_rho),
    .SIZE_M_IN(dim_m),
    .SIZE_R_IN(dim_r),
    .SIZE_L_IN(dim_l),
    .U_IN(rho_decoder_word),
    .H_IN(rho_heads_word),
    .RHO_OUT(result_rho)
  );

  assign start_erase = (state == LAUNCH_ERASE ? 1 : 0);
  assign erase_memory_word = (step_idx == 1 ? 64'h0000000000000000 : memory_ram[{send_nw0, send_nw1}]);
  assign erase_weights_word = (step_idx == 1 ? 64'h0000000000000000 : weights_ram[{send_rn0, send_rn1}]);
  assign erase_update_word = xi_ram[3'(send_w0) + dim_w[2:0]];
  accelerator_erasing erasing (
    .CLK(CLK),
    .RST(RST),
    .START(start_erase),
    .READY(ready_erase),
    .M_IN_J_ENABLE(sending_nw),
    .M_IN_K_ENABLE(sending_nw),
    .W_IN_I_ENABLE(sending_rn),
    .W_IN_J_ENABLE(sending_rn),
    .E_IN_ENABLE(sending_w),
    .W_OUT_I_ENABLE(),
    .W_OUT_J_ENABLE(),
    .E_OUT_ENABLE(),
    .M_OUT_J_ENABLE(),
    .M_OUT_K_ENABLE(valid_erase),
    .SIZE_R_IN(dim_r),
    .SIZE_N_IN(dim_n),
    .SIZE_W_IN(dim_w),
    .M_IN(erase_memory_word),
    .E_IN(erase_update_word),
    .W_IN(erase_weights_word),
    .M_OUT(result_erase)
  );

  assign start_write = (state == LAUNCH_WRITE ? 1 : 0);
  assign write_memory_word = memory_ram[{send_nw0, send_nw1}];
  assign write_weights_word = (step_idx == 1 ? 64'h0000000000000000 : weights_ram[{send_rn0, send_rn1}]);
  assign write_update_word = xi_ram[3'(send_w0)];
  accelerator_writing writing (
    .CLK(CLK),
    .RST(RST),
    .START(start_write),
    .READY(ready_write),
    .M_IN_J_ENABLE(sending_nw),
    .M_IN_K_ENABLE(sending_nw),
    .W_IN_I_ENABLE(sending_rn),
    .W_IN_J_ENABLE(sending_rn),
    .A_IN_ENABLE(sending_w),
    .W_OUT_I_ENABLE(),
    .W_OUT_J_ENABLE(),
    .A_OUT_ENABLE(),
    .M_OUT_J_ENABLE(),
    .M_OUT_K_ENABLE(valid_write),
    .SIZE_R_IN(dim_r),
    .SIZE_N_IN(dim_n),
    .SIZE_W_IN(dim_w),
    .M_IN(write_memory_word),
    .A_IN(write_update_word),
    .W_IN(write_weights_word),
    .M_OUT(result_write)
  );

  assign start_read = (state == LAUNCH_READ ? 1 : 0);
  assign read_memory_word = memory_ram[{send_nw0, send_nw1}];
  assign read_weights_word = (step_idx == 1 ? 64'h0000000000000000 : weights_ram[{send_rn0, send_rn1}]);
  accelerator_reading reading (
    .CLK(CLK),
    .RST(RST),
    .START(start_read),
    .READY(ready_read),
    .M_IN_J_ENABLE(sending_nw),
    .M_IN_K_ENABLE(sending_nw),
    .W_IN_I_ENABLE(sending_rn),
    .W_IN_J_ENABLE(sending_rn),
    .M_OUT_J_ENABLE(),
    .M_OUT_K_ENABLE(),
    .W_OUT_I_ENABLE(),
    .W_OUT_J_ENABLE(),
    .R_OUT_I_ENABLE(),
    .R_OUT_K_ENABLE(valid_read),
    .SIZE_R_IN(dim_r),
    .SIZE_N_IN(dim_n),
    .SIZE_W_IN(dim_w),
    .W_IN(read_weights_word),
    .M_IN(read_memory_word),
    .R_OUT(result_read)
  );

  assign start_addr = (state == LAUNCH_ADDR ? 1 : 0);
  assign addr_keys_word = rho_ram[{send_rw0, 4'(last_n) + 4'd4 + 4'(send_rw1)}];
  assign addr_beta_word = rho_ram[{send_r0, 4'(last_n) + 4'd3}];
  assign addr_gate_word = rho_ram[{send_r0, 4'(last_n) + 4'd2}];
  assign addr_shift_word = rho_ram[{send_rn0, 4'(send_rn1) + 4'd1}];
  assign addr_gamma_word = rho_ram[{send_r0, 4'(0)}];
  assign addr_memory_word = memory_ram[{send_nw0, send_nw1}];
  assign addr_weights_word = (step_idx == 1 ? 64'h0000000000000000 : weights_ram[{send_rn0, send_rn1}]);
  accelerator_addressing addressing (
    .CLK(CLK),
    .RST(RST),
    .START(start_addr),
    .READY(ready_addr),
    .K_IN_I_ENABLE(sending_rw),
    .K_IN_K_ENABLE(sending_rw),
    .BETA_IN_ENABLE(sending_r),
    .G_IN_ENABLE(sending_r),
    .S_IN_I_ENABLE(sending_rn),
    .S_IN_J_ENABLE(sending_rn),
    .GAMMA_IN_ENABLE(sending_r),
    .K_OUT_I_ENABLE(),
    .K_OUT_K_ENABLE(),
    .BETA_OUT_ENABLE(),
    .G_OUT_ENABLE(),
    .S_OUT_I_ENABLE(),
    .S_OUT_J_ENABLE(),
    .GAMMA_OUT_ENABLE(),
    .M_IN_J_ENABLE(sending_nw),
    .M_IN_K_ENABLE(sending_nw),
    .M_OUT_J_ENABLE(),
    .M_OUT_K_ENABLE(),
    .W_IN_I_ENABLE(sending_rn),
    .W_IN_J_ENABLE(sending_rn),
    .W_OUT_I_ENABLE(),
    .W_OUT_J_ENABLE(valid_addr),
    .SIZE_R_IN(dim_r),
    .SIZE_N_IN(dim_n),
    .SIZE_W_IN(dim_w),
    .K_IN(addr_keys_word),
    .BETA_IN(addr_beta_word),
    .G_IN(addr_gate_word),
    .S_IN(addr_shift_word),
    .GAMMA_IN(addr_gamma_word),
    .M_IN(addr_memory_word),
    .W_IN(addr_weights_word),
    .W_OUT(result_addr)
  );

  assign start_ctrl = (state == LAUNCH_CTRL ? 1 : 0);
  assign ctrl_w_word = w_ram[{send_lx0, send_lx1}];
  assign ctrl_k_word = k_ram[{send_rlw0, send_rlw1, send_rlw2}];
  assign ctrl_u_word = u_ram[{send_ll0, send_ll1}];
  assign ctrl_v_word = v_ram[{send_ls0, send_ls1}];
  assign ctrl_d_word = d_ram[{send_rlm0, send_rlm1, send_rlm2}];
  assign ctrl_b_word = b_ram[send_l0];
  assign ctrl_x_word = x_ram[send_x0];
  assign ctrl_reads_word = reads_ram[{send_rw0, send_rw1}];
  assign ctrl_rho_word = rho_ram[{send_rm0, send_rm1}];
  assign ctrl_xi_word = xi_ram[send_s0];
  assign ctrl_hidden_word = (step_idx == 1 ? 64'h0000000000000000 : hidden_ram[send_l0]);
  accelerator_controller #(.USE_LSTM(USE_LSTM)) controller (
    .CLK(CLK),
    .RST(ctrl_rst),
    .START(start_ctrl),
    .READY(ready_ctrl),
    .W_IN_L_ENABLE(sending_lx),
    .W_IN_X_ENABLE(sending_lx),
    .W_OUT_L_ENABLE(),
    .W_OUT_X_ENABLE(),
    .K_IN_I_ENABLE(sending_rlw),
    .K_IN_L_ENABLE(sending_rlw),
    .K_IN_K_ENABLE(sending_rlw),
    .K_OUT_I_ENABLE(),
    .K_OUT_L_ENABLE(),
    .K_OUT_K_ENABLE(),
    .D_IN_I_ENABLE(sending_rlm),
    .D_IN_L_ENABLE(sending_rlm),
    .D_IN_M_ENABLE(sending_rlm),
    .D_OUT_I_ENABLE(),
    .D_OUT_L_ENABLE(),
    .D_OUT_M_ENABLE(),
    .U_IN_L_ENABLE(sending_ll),
    .U_IN_P_ENABLE(sending_ll),
    .U_OUT_L_ENABLE(),
    .U_OUT_P_ENABLE(),
    .V_IN_L_ENABLE(sending_ls),
    .V_IN_S_ENABLE(sending_ls),
    .V_OUT_L_ENABLE(),
    .V_OUT_S_ENABLE(),
    .B_IN_ENABLE(sending_l),
    .B_OUT_ENABLE(),
    .X_IN_ENABLE(sending_x),
    .X_OUT_ENABLE(),
    .R_IN_I_ENABLE(sending_rw),
    .R_IN_K_ENABLE(sending_rw),
    .R_OUT_I_ENABLE(),
    .R_OUT_K_ENABLE(),
    .RHO_IN_I_ENABLE(sending_rm),
    .RHO_IN_M_ENABLE(sending_rm),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE(sending_s),
    .XI_OUT_ENABLE(),
    .H_IN_ENABLE(sending_l),
    .H_OUT_ENABLE(valid_ctrl),
    .SIZE_X_IN(dim_x),
    .SIZE_W_IN(dim_w),
    .SIZE_L_IN(dim_l),
    .SIZE_R_IN(dim_r),
    .SIZE_S_IN(dim_s),
    .SIZE_M_IN(dim_m),
    .W_IN(ctrl_w_word),
    .D_IN(ctrl_d_word),
    .K_IN(ctrl_k_word),
    .U_IN(ctrl_u_word),
    .V_IN(ctrl_v_word),
    .B_IN(ctrl_b_word),
    .X_IN(ctrl_x_word),
    .R_IN(ctrl_reads_word),
    .RHO_IN(ctrl_rho_word),
    .XI_IN(ctrl_xi_word),
    .H_IN(ctrl_hidden_word),
    .H_OUT(result_ctrl)
  );

  assign start_out = (state == LAUNCH_OUT ? 1 : 0);
  assign out_p_word = p_ram[{send_ryw0, send_ryw1, send_ryw2}];
  assign out_q_word = q_ram[{send_yl0, send_yl1}];
  assign out_reads_word = reads_ram[{send_rw0, send_rw1}];
  assign out_hidden_word = hidden_ram[send_l0];
  accelerator_output_vector output_vector (
    .CLK(CLK),
    .RST(RST),
    .START(start_out),
    .READY(ready_out),
    .P_IN_I_ENABLE(sending_ryw),
    .P_IN_Y_ENABLE(sending_ryw),
    .P_IN_K_ENABLE(sending_ryw),
    .P_OUT_I_ENABLE(),
    .P_OUT_Y_ENABLE(),
    .P_OUT_K_ENABLE(),
    .R_IN_I_ENABLE(sending_rw),
    .R_IN_K_ENABLE(sending_rw),
    .R_OUT_I_ENABLE(),
    .R_OUT_K_ENABLE(),
    .Q_IN_Y_ENABLE(sending_yl),
    .Q_IN_L_ENABLE(sending_yl),
    .Q_OUT_Y_ENABLE(),
    .Q_OUT_L_ENABLE(),
    .H_IN_ENABLE(sending_l),
    .H_OUT_ENABLE(),
    .Y_OUT_ENABLE(valid_out),
    .SIZE_Y_IN(dim_y),
    .SIZE_L_IN(dim_l),
    .SIZE_W_IN(dim_w),
    .SIZE_R_IN(dim_r),
    .P_IN(out_p_word),
    .R_IN(out_reads_word),
    .Q_IN(out_q_word),
    .H_IN(out_hidden_word),
    .Y_OUT(result_out)
  );

  // A start edge arms each stream. Stop at its last element independently.
  always @(posedge CLK or negedge RST) begin
    if (!RST) begin
      sending_l <= 0;
      sending_ll <= 0;
      sending_ls <= 0;
      sending_lx <= 0;
      sending_nw <= 0;
      sending_r <= 0;
      sending_rl <= 0;
      sending_rlm <= 0;
      sending_rlw <= 0;
      sending_rm <= 0;
      sending_rml <= 0;
      sending_rn <= 0;
      sending_rw <= 0;
      sending_ryw <= 0;
      sending_s <= 0;
      sending_sl <= 0;
      sending_w <= 0;
      sending_x <= 0;
      sending_yl <= 0;
    end else begin
      if (start_xi || start_ctrl || start_out) begin
        sending_l <= 1;
        send_l0 <= 0;
      end else begin
        if (sending_l) begin
          if (send_l0 == last_l) begin
            send_l0 <= 0;
            sending_l <= 0;
          end else begin
            send_l0 <= send_l0 + 1;
          end
        end
      end
      if (start_ctrl) begin
        sending_ll <= 1;
        send_ll0 <= 0;
        send_ll1 <= 0;
      end else begin
        if (sending_ll) begin
          if (send_ll1 == last_l) begin
            send_ll1 <= 0;
            if (send_ll0 == last_l) begin
              send_ll0 <= 0;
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
        send_ls0 <= 0;
        send_ls1 <= 0;
      end else begin
        if (sending_ls) begin
          if (send_ls1 == last_s) begin
            send_ls1 <= 0;
            if (send_ls0 == last_l) begin
              send_ls0 <= 0;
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
        send_lx0 <= 0;
        send_lx1 <= 0;
      end else begin
        if (sending_lx) begin
          if (send_lx1 == last_x) begin
            send_lx1 <= 0;
            if (send_lx0 == last_l) begin
              send_lx0 <= 0;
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
        send_nw0 <= 0;
        send_nw1 <= 0;
      end else begin
        if (sending_nw) begin
          if (send_nw1 == last_w) begin
            send_nw1 <= 0;
            if (send_nw0 == last_n) begin
              send_nw0 <= 0;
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
        send_r0 <= 0;
      end else begin
        if (sending_r) begin
          if (send_r0 == last_r) begin
            send_r0 <= 0;
            sending_r <= 0;
          end else begin
            send_r0 <= send_r0 + 1;
          end
        end
      end
      if (start_rho) begin
        sending_rl <= 1;
        send_rl0 <= 0;
        send_rl1 <= 0;
      end else begin
        if (sending_rl) begin
          if (send_rl1 == last_l) begin
            send_rl1 <= 0;
            if (send_rl0 == last_r) begin
              send_rl0 <= 0;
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
        send_rlm0 <= 0;
        send_rlm1 <= 0;
        send_rlm2 <= 0;
      end else begin
        if (sending_rlm) begin
          if (send_rlm2 == last_m) begin
            send_rlm2 <= 0;
            if (send_rlm1 == last_l) begin
              send_rlm1 <= 0;
              if (send_rlm0 == last_r) begin
                send_rlm0 <= 0;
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
        send_rlw0 <= 0;
        send_rlw1 <= 0;
        send_rlw2 <= 0;
      end else begin
        if (sending_rlw) begin
          if (send_rlw2 == last_w) begin
            send_rlw2 <= 0;
            if (send_rlw1 == last_l) begin
              send_rlw1 <= 0;
              if (send_rlw0 == last_r) begin
                send_rlw0 <= 0;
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
        send_rm0 <= 0;
        send_rm1 <= 0;
      end else begin
        if (sending_rm) begin
          if (send_rm1 == last_m) begin
            send_rm1 <= 0;
            if (send_rm0 == last_r) begin
              send_rm0 <= 0;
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
        send_rml0 <= 0;
        send_rml1 <= 0;
        send_rml2 <= 0;
      end else begin
        if (sending_rml) begin
          if (send_rml2 == last_l) begin
            send_rml2 <= 0;
            if (send_rml1 == last_m) begin
              send_rml1 <= 0;
              if (send_rml0 == last_r) begin
                send_rml0 <= 0;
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
        send_rn0 <= 0;
        send_rn1 <= 0;
      end else begin
        if (sending_rn) begin
          if (send_rn1 == last_n) begin
            send_rn1 <= 0;
            if (send_rn0 == last_r) begin
              send_rn0 <= 0;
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
        send_rw0 <= 0;
        send_rw1 <= 0;
      end else begin
        if (sending_rw) begin
          if (send_rw1 == last_w) begin
            send_rw1 <= 0;
            if (send_rw0 == last_r) begin
              send_rw0 <= 0;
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
        send_ryw0 <= 0;
        send_ryw1 <= 0;
        send_ryw2 <= 0;
      end else begin
        if (sending_ryw) begin
          if (send_ryw2 == last_w) begin
            send_ryw2 <= 0;
            if (send_ryw1 == last_y) begin
              send_ryw1 <= 0;
              if (send_ryw0 == last_r) begin
                send_ryw0 <= 0;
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
        send_s0 <= 0;
      end else begin
        if (sending_s) begin
          if (send_s0 == last_s) begin
            send_s0 <= 0;
            sending_s <= 0;
          end else begin
            send_s0 <= send_s0 + 1;
          end
        end
      end
      if (start_xi) begin
        sending_sl <= 1;
        send_sl0 <= 0;
        send_sl1 <= 0;
      end else begin
        if (sending_sl) begin
          if (send_sl1 == last_l) begin
            send_sl1 <= 0;
            if (send_sl0 == last_s) begin
              send_sl0 <= 0;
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
        send_w0 <= 0;
      end else begin
        if (sending_w) begin
          if (send_w0 == last_w) begin
            send_w0 <= 0;
            sending_w <= 0;
          end else begin
            send_w0 <= send_w0 + 1;
          end
        end
      end
      if (start_ctrl) begin
        sending_x <= 1;
        send_x0 <= 0;
      end else begin
        if (sending_x) begin
          if (send_x0 == last_x) begin
            send_x0 <= 0;
            sending_x <= 0;
          end else begin
            send_x0 <= send_x0 + 1;
          end
        end
      end
      if (start_out) begin
        sending_yl <= 1;
        send_yl0 <= 0;
        send_yl1 <= 0;
      end else begin
        if (sending_yl) begin
          if (send_yl1 == last_l) begin
            send_yl1 <= 0;
            if (send_yl0 == last_y) begin
              send_yl0 <= 0;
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
  always @(posedge CLK) begin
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

  always @(posedge CLK or negedge RST) begin
    if (!RST) begin
      state <= IDLE;
      READY <= 0;
      Y_OUT_ENABLE <= 0;
      Y_OUT <= 64'h0000000000000000;
      ctrl_rst <= 0;
      step_idx <= 1;
    end else begin
      READY <= 0;
      Y_OUT_ENABLE <= 0;
      case (state)
        IDLE: begin
          if (START && valid_sizes) begin
            ctrl_rst <= 0;
            step_idx <= 1;
            last_x <= 2'(SIZE_X_IN - 4'd1);
            last_y <= 2'(SIZE_Y_IN - 4'd1);
            last_n <= 2'(SIZE_N_IN - 4'd1);
            last_w <= 2'(SIZE_W_IN - 4'd1);
            last_l <= 2'(SIZE_L_IN - 4'd1);
            last_r <= 2'(SIZE_R_IN - 4'd1);
            last_s <= 3'(SIZE_W_IN * 4'd2 - 4'd1);
            last_m <= 4'(SIZE_N_IN + SIZE_W_IN + 4'd2);
            state <= LOAD_FRAME;
          end
        end
        LOAD_FRAME: begin
          if (active == 0) begin
            ctrl_rst <= 1;
            state <= LAUNCH_XI;
          end
        end
        LAUNCH_XI: begin
          state <= WAIT_XI;
        end
        WAIT_XI: begin
          if (ready_xi) begin
            state <= LAUNCH_RHO;
          end
        end
        LAUNCH_RHO: begin
          state <= WAIT_RHO;
        end
        WAIT_RHO: begin
          if (ready_rho) begin
            state <= LAUNCH_ERASE;
          end
        end
        LAUNCH_ERASE: begin
          state <= WAIT_ERASE;
        end
        WAIT_ERASE: begin
          if (ready_erase) begin
            state <= LAUNCH_WRITE;
          end
        end
        LAUNCH_WRITE: begin
          state <= WAIT_WRITE;
        end
        WAIT_WRITE: begin
          if (ready_write) begin
            state <= LAUNCH_READ;
          end
        end
        LAUNCH_READ: begin
          state <= WAIT_READ;
        end
        WAIT_READ: begin
          if (ready_read) begin
            // New attention is only used on the following time step.
            if (step_idx < 16'(SIZE_T - 1)) begin
              state <= LAUNCH_ADDR;
            end else begin
              state <= LAUNCH_CTRL;
            end
          end
        end
        LAUNCH_ADDR: begin
          state <= WAIT_ADDR;
        end
        WAIT_ADDR: begin
          if (ready_addr) begin
            state <= LAUNCH_CTRL;
          end
        end
        LAUNCH_CTRL: begin
          state <= WAIT_CTRL;
        end
        WAIT_CTRL: begin
          if (ready_ctrl) begin
            if (step_idx < 16'(SIZE_T - 1)) begin
              step_idx <= step_idx + 1;
              state <= LAUNCH_XI;
            end else begin
              state <= LAUNCH_OUT;
            end
          end
        end
        LAUNCH_OUT: begin
          state <= WAIT_OUT;
        end
        WAIT_OUT: begin
          if (valid_out) begin
            Y_OUT_ENABLE <= 1;
            Y_OUT <= result_out;
          end
          if (ready_out) begin
            READY <= 1;
            state <= IDLE;
          end
        end
        default: state <= IDLE;
      endcase
    end
  end

endmodule
