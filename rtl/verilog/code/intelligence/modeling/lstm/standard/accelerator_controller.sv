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

module accelerator_controller #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4,
  parameter USE_LSTM = 1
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

  input D_IN_I_ENABLE,
  input D_IN_L_ENABLE,
  input D_IN_M_ENABLE,

  output wire D_OUT_I_ENABLE,
  output wire D_OUT_L_ENABLE,
  output wire D_OUT_M_ENABLE,

  input U_IN_L_ENABLE,
  input U_IN_P_ENABLE,

  output wire U_OUT_L_ENABLE,
  output wire U_OUT_P_ENABLE,

  input V_IN_L_ENABLE,
  input V_IN_S_ENABLE,

  output wire V_OUT_L_ENABLE,
  output wire V_OUT_S_ENABLE,

  input B_IN_ENABLE,

  output wire B_OUT_ENABLE,

  input X_IN_ENABLE,

  output wire X_OUT_ENABLE,

  input R_IN_I_ENABLE,
  input R_IN_K_ENABLE,

  output wire R_OUT_I_ENABLE,
  output wire R_OUT_K_ENABLE,

  input RHO_IN_I_ENABLE,
  input RHO_IN_M_ENABLE,

  output wire RHO_OUT_I_ENABLE,
  output wire RHO_OUT_M_ENABLE,

  input XI_IN_ENABLE,

  output wire XI_OUT_ENABLE,

  input H_IN_ENABLE,

  output reg H_OUT_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_X_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_S_IN,
  input [CONTROL_SIZE-1:0] SIZE_M_IN,

  input [DATA_SIZE-1:0] W_IN,
  input [DATA_SIZE-1:0] D_IN,
  input [DATA_SIZE-1:0] K_IN,
  input [DATA_SIZE-1:0] U_IN,
  input [DATA_SIZE-1:0] V_IN,
  input [DATA_SIZE-1:0] B_IN,

  input [DATA_SIZE-1:0] X_IN,
  input [DATA_SIZE-1:0] R_IN,
  input [DATA_SIZE-1:0] RHO_IN,
  input [DATA_SIZE-1:0] XI_IN,
  input [DATA_SIZE-1:0] H_IN,

  output reg [DATA_SIZE-1:0] H_OUT
);

  // The NTM supplies one set of W,K,D,V,U,B for every gate.
  // FNN uses sigmoid(z). LSTM shares i=f=o=sigmoid(z) and uses a=tanh(z).
  // Reset clears the cell state. Each START consumes one complete time step.
  typedef enum logic [5:0] {
    IDLE, LOAD_INPUTS, BEGIN_ROW, INPUT_MAC, NEXT_INPUT,
    KEY_MAC, NEXT_KEY, DECODE_MAC, NEXT_DECODE, PROJECTION_MAC,
    NEXT_PROJECTION, RECURRENT_MAC, NEXT_RECURRENT, SAVE_ACTIVATION, ACTIVATE,
    REDUCE_ARG, POLYNOMIAL, COEFFICIENT, SQUARE_EXP, NEXT_SQUARE,
    DENOMINATOR, RECIPROCAL_INIT, REFINE, CORRECTION, NEW_ESTIMATE,
    CHECK_ESTIMATE, ACTIVATED, OFFSET_TANH, GATE_PRODUCT, NEXT_GATE,
    UPDATE_CELL, SAVE_CELL, PUBLISH, WAIT_MUL, WAIT_ADD
  } state_t;
  state_t state, resume_state;
  reg [10:0] active;
  reg [1:0] last_l;
  reg [3:0] last_m;
  reg [1:0] last_r;
  reg [2:0] last_s;
  reg [1:0] last_w;
  reg [1:0] last_x;
  reg [1:0] load_w0;
  reg [1:0] load_w1;
  reg [1:0] load_k0;
  reg [1:0] load_k1;
  reg [1:0] load_k2;
  reg [1:0] load_u0;
  reg [1:0] load_u1;
  reg [1:0] load_v0;
  reg [2:0] load_v1;
  reg [1:0] load_d0;
  reg [1:0] load_d1;
  reg [3:0] load_d2;
  reg [1:0] load_b0;
  reg [1:0] load_x0;
  reg [1:0] load_reads0;
  reg [1:0] load_reads1;
  reg [1:0] load_rho0;
  reg [3:0] load_rho1;
  reg [2:0] load_xi0;
  reg [1:0] load_hidden0;
  reg [1:0] head_idx, row_idx, col_idx, key_idx;
  reg [3:0] m_idx;
  reg [2:0] s_idx;
  reg [63:0] decay, reciprocal, factor, reduced, preactivation, gate, retained;
  reg [3:0] power_idx;
  reg [1:0] phase_idx;
  reg sign_q;
  reg [63:0] b_ram [0:3];
  reg [63:0] x_ram [0:3];
  reg [63:0] hidden_ram [0:3];
  reg [63:0] cell_ram [0:3];
  reg [63:0] xi_ram [0:7];
  reg [63:0] w_ram [0:15];
  reg [63:0] u_ram [0:15];
  reg [63:0] reads_ram [0:15];
  reg [63:0] v_ram [0:31];
  reg [63:0] k_ram [0:63];
  reg [63:0] rho_ram [0:63];
  reg [63:0] d_ram [0:255];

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
  assign W_OUT_L_ENABLE = (load_w1 == 0 ? active[0] : 0);
  assign W_OUT_X_ENABLE = active[0];
  assign K_OUT_I_ENABLE = (load_k1 == 0 && load_k2 == 0 ? active[1] : 0);
  assign K_OUT_L_ENABLE = (load_k2 == 0 ? active[1] : 0);
  assign K_OUT_K_ENABLE = active[1];
  assign U_OUT_L_ENABLE = (load_u1 == 0 ? active[2] : 0);
  assign U_OUT_P_ENABLE = active[2];
  assign V_OUT_L_ENABLE = (load_v1 == 0 ? active[3] : 0);
  assign V_OUT_S_ENABLE = active[3];
  assign D_OUT_I_ENABLE = (load_d1 == 0 && load_d2 == 0 ? active[4] : 0);
  assign D_OUT_L_ENABLE = (load_d2 == 0 ? active[4] : 0);
  assign D_OUT_M_ENABLE = active[4];
  assign B_OUT_ENABLE = active[5];
  assign X_OUT_ENABLE = active[6];
  assign R_OUT_I_ENABLE = (load_reads1 == 0 ? active[7] : 0);
  assign R_OUT_K_ENABLE = active[7];
  assign RHO_OUT_I_ENABLE = (load_rho1 == 0 ? active[8] : 0);
  assign RHO_OUT_M_ENABLE = active[8];
  assign XI_OUT_ENABLE = active[9];

  always @(posedge CLK) begin
    if (active[0] && W_IN_X_ENABLE && (load_w1 != 0 || W_IN_L_ENABLE)) begin
      w_ram[{load_w0, load_w1}] <= W_IN;
    end
    if (active[1] && K_IN_K_ENABLE && (load_k1 != 0 || load_k2 != 0 || K_IN_I_ENABLE) && (load_k2 != 0 || K_IN_L_ENABLE)) begin
      k_ram[{load_k0, load_k1, load_k2}] <= K_IN;
    end
    if (active[2] && U_IN_P_ENABLE && (load_u1 != 0 || U_IN_L_ENABLE)) begin
      u_ram[{load_u0, load_u1}] <= U_IN;
    end
    if (active[3] && V_IN_S_ENABLE && (load_v1 != 0 || V_IN_L_ENABLE)) begin
      v_ram[{load_v0, load_v1}] <= V_IN;
    end
    if (active[4] && D_IN_M_ENABLE && (load_d1 != 0 || load_d2 != 0 || D_IN_I_ENABLE) && (load_d2 != 0 || D_IN_L_ENABLE)) begin
      d_ram[{load_d0, load_d1, load_d2}] <= D_IN;
    end
    if (active[5] && B_IN_ENABLE) begin
      b_ram[load_b0] <= B_IN;
    end
    if (active[6] && X_IN_ENABLE) begin
      x_ram[load_x0] <= X_IN;
    end
    if (active[7] && R_IN_K_ENABLE && (load_reads1 != 0 || R_IN_I_ENABLE)) begin
      reads_ram[{load_reads0, load_reads1}] <= R_IN;
    end
    if (active[8] && RHO_IN_M_ENABLE && (load_rho1 != 0 || RHO_IN_I_ENABLE)) begin
      rho_ram[{load_rho0, load_rho1}] <= RHO_IN;
    end
    if (active[9] && XI_IN_ENABLE) begin
      xi_ram[load_xi0] <= XI_IN;
    end
    if (active[10] && H_IN_ENABLE) begin
      hidden_ram[load_hidden0] <= H_IN;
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
      H_OUT_ENABLE <= 0;
      H_OUT <= 64'h0000000000000000;
      gate <= 64'h0000000000000000;
      cell_ram[0] <= 64'h0000000000000000;
      cell_ram[1] <= 64'h0000000000000000;
      cell_ram[2] <= 64'h0000000000000000;
      cell_ram[3] <= 64'h0000000000000000;
    end else begin
      READY <= 0;
      launch_mul <= 0;
      launch_add <= 0;
      H_OUT_ENABLE <= 0;
      case (state)
        IDLE: begin
          if (START) begin
            last_l <= 2'(SIZE_L_IN - 4'd1);
            last_m <= 4'(SIZE_M_IN - 4'd1);
            last_r <= 2'(SIZE_R_IN - 4'd1);
            last_s <= 3'(SIZE_S_IN - 4'd1);
            last_w <= 2'(SIZE_W_IN - 4'd1);
            last_x <= 2'(SIZE_X_IN - 4'd1);
            active <= 11'b11111111111;
            load_w0 <= 0;
            load_w1 <= 0;
            load_k0 <= 0;
            load_k1 <= 0;
            load_k2 <= 0;
            load_u0 <= 0;
            load_u1 <= 0;
            load_v0 <= 0;
            load_v1 <= 0;
            load_d0 <= 0;
            load_d1 <= 0;
            load_d2 <= 0;
            load_b0 <= 0;
            load_x0 <= 0;
            load_reads0 <= 0;
            load_reads1 <= 0;
            load_rho0 <= 0;
            load_rho1 <= 0;
            load_xi0 <= 0;
            load_hidden0 <= 0;
            head_idx <= 0;
            row_idx <= 0;
            col_idx <= 0;
            key_idx <= 0;
            m_idx <= 0;
            s_idx <= 0;
            acc <= 64'h0000000000000000;
            state <= LOAD_INPUTS;
          end
        end
        LOAD_INPUTS: begin
          if (active[0] && W_IN_X_ENABLE && (load_w1 != 0 || W_IN_L_ENABLE)) begin
            if (load_w1 == last_x) begin
              load_w1 <= 0;
              if (load_w0 == last_l) begin
                load_w0 <= 0;
                active[0] <= 0;
              end else begin
                load_w0 <= load_w0 + 1;
              end
            end else begin
              load_w1 <= load_w1 + 1;
            end
          end
          if (active[1] && K_IN_K_ENABLE && (load_k1 != 0 || load_k2 != 0 || K_IN_I_ENABLE) && (load_k2 != 0 || K_IN_L_ENABLE)) begin
            if (load_k2 == last_w) begin
              load_k2 <= 0;
              if (load_k1 == last_l) begin
                load_k1 <= 0;
                if (load_k0 == last_r) begin
                  load_k0 <= 0;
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
          if (active[2] && U_IN_P_ENABLE && (load_u1 != 0 || U_IN_L_ENABLE)) begin
            if (load_u1 == last_l) begin
              load_u1 <= 0;
              if (load_u0 == last_l) begin
                load_u0 <= 0;
                active[2] <= 0;
              end else begin
                load_u0 <= load_u0 + 1;
              end
            end else begin
              load_u1 <= load_u1 + 1;
            end
          end
          if (active[3] && V_IN_S_ENABLE && (load_v1 != 0 || V_IN_L_ENABLE)) begin
            if (load_v1 == last_s) begin
              load_v1 <= 0;
              if (load_v0 == last_l) begin
                load_v0 <= 0;
                active[3] <= 0;
              end else begin
                load_v0 <= load_v0 + 1;
              end
            end else begin
              load_v1 <= load_v1 + 1;
            end
          end
          if (active[4] && D_IN_M_ENABLE && (load_d1 != 0 || load_d2 != 0 || D_IN_I_ENABLE) && (load_d2 != 0 || D_IN_L_ENABLE)) begin
            if (load_d2 == last_m) begin
              load_d2 <= 0;
              if (load_d1 == last_l) begin
                load_d1 <= 0;
                if (load_d0 == last_r) begin
                  load_d0 <= 0;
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
          if (active[5] && B_IN_ENABLE) begin
            if (load_b0 == last_l) begin
              load_b0 <= 0;
              active[5] <= 0;
            end else begin
              load_b0 <= load_b0 + 1;
            end
          end
          if (active[6] && X_IN_ENABLE) begin
            if (load_x0 == last_x) begin
              load_x0 <= 0;
              active[6] <= 0;
            end else begin
              load_x0 <= load_x0 + 1;
            end
          end
          if (active[7] && R_IN_K_ENABLE && (load_reads1 != 0 || R_IN_I_ENABLE)) begin
            if (load_reads1 == last_w) begin
              load_reads1 <= 0;
              if (load_reads0 == last_r) begin
                load_reads0 <= 0;
                active[7] <= 0;
              end else begin
                load_reads0 <= load_reads0 + 1;
              end
            end else begin
              load_reads1 <= load_reads1 + 1;
            end
          end
          if (active[8] && RHO_IN_M_ENABLE && (load_rho1 != 0 || RHO_IN_I_ENABLE)) begin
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
          if (active[9] && XI_IN_ENABLE) begin
            if (load_xi0 == last_s) begin
              load_xi0 <= 0;
              active[9] <= 0;
            end else begin
              load_xi0 <= load_xi0 + 1;
            end
          end
          if (active[10] && H_IN_ENABLE) begin
            if (load_hidden0 == last_l) begin
              load_hidden0 <= 0;
              active[10] <= 0;
            end else begin
              load_hidden0 <= load_hidden0 + 1;
            end
          end
          if (active == 0) begin
            state <= BEGIN_ROW;
          end
        end
        BEGIN_ROW: begin
          acc <= b_ram[row_idx];
          state <= INPUT_MAC;
        end
        INPUT_MAC: begin
          left_arg <= w_ram[{row_idx, col_idx}];
          right_arg <= x_ram[col_idx];
          launch_mul <= 1;
          resume_state <= NEXT_INPUT;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        NEXT_INPUT: begin
          if (col_idx == last_x) begin
            col_idx <= 0;
            state <= KEY_MAC;
          end else begin
            col_idx <= col_idx + 1;
            state <= INPUT_MAC;
          end
        end
        KEY_MAC: begin
          left_arg <= k_ram[{head_idx, row_idx, key_idx}];
          right_arg <= reads_ram[{head_idx, key_idx}];
          launch_mul <= 1;
          resume_state <= NEXT_KEY;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        NEXT_KEY: begin
          if (key_idx == last_w) begin
            key_idx <= 0;
            state <= DECODE_MAC;
          end else begin
            key_idx <= key_idx + 1;
            state <= KEY_MAC;
          end
        end
        DECODE_MAC: begin
          left_arg <= d_ram[{head_idx, row_idx, m_idx}];
          right_arg <= rho_ram[{head_idx, m_idx}];
          launch_mul <= 1;
          resume_state <= NEXT_DECODE;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        NEXT_DECODE: begin
          if (m_idx == last_m) begin
            m_idx <= 0;
            if (head_idx == last_r) begin
              head_idx <= 0;
              state <= PROJECTION_MAC;
            end else begin
              head_idx <= head_idx + 1;
              state <= KEY_MAC;
            end
          end else begin
            m_idx <= m_idx + 1;
            state <= DECODE_MAC;
          end
        end
        PROJECTION_MAC: begin
          left_arg <= v_ram[{row_idx, s_idx}];
          right_arg <= xi_ram[s_idx];
          launch_mul <= 1;
          resume_state <= NEXT_PROJECTION;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        NEXT_PROJECTION: begin
          if (s_idx == last_s) begin
            s_idx <= 0;
            state <= RECURRENT_MAC;
          end else begin
            s_idx <= s_idx + 1;
            state <= PROJECTION_MAC;
          end
        end
        RECURRENT_MAC: begin
          left_arg <= u_ram[{row_idx, col_idx}];
          right_arg <= hidden_ram[col_idx];
          launch_mul <= 1;
          resume_state <= NEXT_RECURRENT;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        NEXT_RECURRENT: begin
          if (col_idx == last_l) begin
            col_idx <= 0;
            state <= SAVE_ACTIVATION;
          end else begin
            col_idx <= col_idx + 1;
            state <= RECURRENT_MAC;
          end
        end
        SAVE_ACTIVATION: begin
          phase_idx <= 0;
          preactivation <= acc;
          state <= ACTIVATE;
        end
        ACTIVATE: begin
          // Stable logistic: exp(-abs(z)) by range reduction, Horner and squaring.
          sign_q <= acc[63];
          if (acc[62:0] == 0) begin
            acc <= 64'h3fe0000000000000;
            state <= ACTIVATED;
          end else begin
            if (acc[62:0] >= 63'h4087500000000000) begin
              if (acc[63]) begin
                acc <= 64'h0000000000000000;
              end else begin
                acc <= 64'h3ff0000000000000;
              end
              state <= ACTIVATED;
            end else begin
              left_arg <= {1'b1, acc[62:0]};
              right_arg <= 64'h3f50000000000000;
              launch_mul <= 1;
              resume_state <= REDUCE_ARG;
              state <= WAIT_MUL;
            end
          end
        end
        REDUCE_ARG: begin
          reduced <= acc;
          acc <= 64'h3d6ae7f3e733b81f;
          power_idx <= 14;
          state <= POLYNOMIAL;
        end
        POLYNOMIAL: begin
          left_arg <= acc;
          right_arg <= reduced;
          launch_mul <= 1;
          resume_state <= COEFFICIENT;
          state <= WAIT_MUL;
        end
        COEFFICIENT: begin
          left_arg <= acc;
          case (power_idx)
            14: right_arg <= 64'h3da93974a8c07c9d;
            13: right_arg <= 64'h3de6124613a86d09;
            12: right_arg <= 64'h3e21eed8eff8d898;
            11: right_arg <= 64'h3e5ae64567f544e4;
            10: right_arg <= 64'h3e927e4fb7789f5c;
            9: right_arg <= 64'h3ec71de3a556c734;
            8: right_arg <= 64'h3efa01a01a01a01a;
            7: right_arg <= 64'h3f2a01a01a01a01a;
            6: right_arg <= 64'h3f56c16c16c16c17;
            5: right_arg <= 64'h3f81111111111111;
            4: right_arg <= 64'h3fa5555555555555;
            3: right_arg <= 64'h3fc5555555555555;
            2: right_arg <= 64'h3fe0000000000000;
            1: right_arg <= 64'h3ff0000000000000;
            0: right_arg <= 64'h3ff0000000000000;
            default: right_arg <= 64'h3ff0000000000000;
          endcase
          launch_add <= 1;
          state <= WAIT_ADD;
          if (power_idx == 0) begin
            power_idx <= 9;
            resume_state <= SQUARE_EXP;
          end else begin
            power_idx <= power_idx - 1;
            resume_state <= POLYNOMIAL;
          end
        end
        SQUARE_EXP: begin
          left_arg <= acc;
          right_arg <= acc;
          launch_mul <= 1;
          resume_state <= NEXT_SQUARE;
          state <= WAIT_MUL;
        end
        NEXT_SQUARE: begin
          if (power_idx == 0) begin
            state <= DENOMINATOR;
          end else begin
            power_idx <= power_idx - 1;
            state <= SQUARE_EXP;
          end
        end
        DENOMINATOR: begin
          decay <= acc;
          left_arg <= acc;
          right_arg <= 64'h3ff0000000000000;
          launch_add <= 1;
          resume_state <= RECIPROCAL_INIT;
          state <= WAIT_ADD;
        end
        RECIPROCAL_INIT: begin
          // Six Newton iterations for 1/d with d in [1,2].
          factor <= acc;
          reciprocal <= 64'h3fe0000000000000;
          power_idx <= 0;
          state <= REFINE;
        end
        REFINE: begin
          left_arg <= factor;
          right_arg <= reciprocal;
          launch_mul <= 1;
          resume_state <= CORRECTION;
          state <= WAIT_MUL;
        end
        CORRECTION: begin
          left_arg <= 64'h4000000000000000;
          right_arg <= {~acc[63], acc[62:0]};
          launch_add <= 1;
          resume_state <= NEW_ESTIMATE;
          state <= WAIT_ADD;
        end
        NEW_ESTIMATE: begin
          left_arg <= acc;
          right_arg <= reciprocal;
          launch_mul <= 1;
          resume_state <= CHECK_ESTIMATE;
          state <= WAIT_MUL;
        end
        CHECK_ESTIMATE: begin
          if (power_idx == 5) begin
            if (sign_q) begin
              left_arg <= acc;
              right_arg <= decay;
              launch_mul <= 1;
              resume_state <= ACTIVATED;
              state <= WAIT_MUL;
            end else begin
              state <= ACTIVATED;
            end
          end else begin
            reciprocal <= acc;
            power_idx <= power_idx + 1;
            state <= REFINE;
          end
        end
        ACTIVATED: begin
          if (USE_LSTM) begin
            if (phase_idx == 0) begin
              gate <= acc;
              phase_idx <= phase_idx + 1;
              left_arg <= preactivation;
              right_arg <= 64'h4000000000000000;
              launch_mul <= 1;
              resume_state <= ACTIVATE;
              state <= WAIT_MUL;
            end else begin
              // tanh(x) = 2 sigmoid(2x) - 1.
              left_arg <= acc;
              right_arg <= 64'h4000000000000000;
              launch_mul <= 1;
              resume_state <= OFFSET_TANH;
              state <= WAIT_MUL;
            end
          end else begin
            state <= PUBLISH;
          end
        end
        OFFSET_TANH: begin
          left_arg <= acc;
          right_arg <= 64'hbff0000000000000;
          launch_add <= 1;
          resume_state <= GATE_PRODUCT;
          state <= WAIT_ADD;
        end
        GATE_PRODUCT: begin
          left_arg <= acc;
          right_arg <= gate;
          launch_mul <= 1;
          resume_state <= NEXT_GATE;
          state <= WAIT_MUL;
        end
        NEXT_GATE: begin
          if (phase_idx == 1) begin
            retained <= acc;
            left_arg <= gate;
            right_arg <= cell_ram[row_idx];
            launch_mul <= 1;
            resume_state <= UPDATE_CELL;
            state <= WAIT_MUL;
          end else begin
            state <= PUBLISH;
          end
        end
        UPDATE_CELL: begin
          left_arg <= acc;
          right_arg <= retained;
          launch_add <= 1;
          resume_state <= SAVE_CELL;
          state <= WAIT_ADD;
        end
        SAVE_CELL: begin
          cell_ram[row_idx] <= acc;
          phase_idx <= phase_idx + 1;
          left_arg <= acc;
          right_arg <= 64'h4000000000000000;
          launch_mul <= 1;
          resume_state <= ACTIVATE;
          state <= WAIT_MUL;
        end
        PUBLISH: begin
          H_OUT_ENABLE <= 1;
          H_OUT <= acc;
          if (row_idx == last_l) begin
            READY <= 1;
            state <= IDLE;
          end else begin
            row_idx <= row_idx + 1;
            state <= BEGIN_ROW;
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
