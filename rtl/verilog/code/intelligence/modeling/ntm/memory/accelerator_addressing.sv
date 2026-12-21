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

module accelerator_addressing #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input K_IN_I_ENABLE,
  input K_IN_K_ENABLE,

  input BETA_IN_ENABLE,

  input G_IN_ENABLE,

  input S_IN_I_ENABLE,
  input S_IN_J_ENABLE,

  input GAMMA_IN_ENABLE,

  output wire K_OUT_I_ENABLE,
  output wire K_OUT_K_ENABLE,

  output wire BETA_OUT_ENABLE,

  output wire G_OUT_ENABLE,

  output wire S_OUT_I_ENABLE,
  output wire S_OUT_J_ENABLE,

  output wire GAMMA_OUT_ENABLE,

  input M_IN_J_ENABLE,
  input M_IN_K_ENABLE,

  output wire M_OUT_J_ENABLE,
  output wire M_OUT_K_ENABLE,

  input W_IN_I_ENABLE,
  input W_IN_J_ENABLE,

  output reg W_OUT_I_ENABLE,
  output reg W_OUT_J_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_N_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,

  input [DATA_SIZE-1:0] K_IN,
  input [DATA_SIZE-1:0] BETA_IN,
  input [DATA_SIZE-1:0] G_IN,
  input [DATA_SIZE-1:0] S_IN,
  input [DATA_SIZE-1:0] GAMMA_IN,

  input [DATA_SIZE-1:0] M_IN,

  input      [DATA_SIZE-1:0] W_IN,
  output reg [DATA_SIZE-1:0] W_OUT
);

  // RHO = [gamma, shift[0:N], g, beta, key[0:W]].
  // Cosine similarity, stable softmax, interpolation, causal convolution,
  // sharpening and normalization are computed separately for each head.
  typedef enum logic [6:0] {
    IDLE, LOAD_INPUTS, BEGIN_HEAD, UNIFORM, BEGIN_SLOT,
    DOT_MAC, DOT_NEXT, DOT_SAVE, KEY_MAC, KEY_NEXT,
    KEY_SAVE, ROW_MAC, ROW_NEXT, ROW_SAVE, SQRT_SEED,
    SQRT_SQUARE, SQRT_SCALE, SQRT_ERROR, SQRT_HALF, SQRT_REFINE,
    SQRT_CHECK, SCALE_SCORE, SAVE_SCORE, COMPARE_PEAK, NEXT_SCORE,
    SUBTRACT_PEAK, SOFTMAX_EXP, SOFTMAX_SUM, NEXT_EXP, SOFTMAX_INVERSE,
    BLEND_SCALE, BLEND_GAIN, BLEND_INIT, BLEND_PREVIOUS, BLEND_CONTENT,
    BLEND_NEXT, SHIFT_MAC, SHIFT_NEXT, SHARPEN, NORMALIZE_LOG,
    LOG_DOWN, LOG_UP, ADJUST_LOG, LOG_DIVISOR, LOG_NUMERATOR,
    LOG_DIVIDE, LOG_SQUARED, LOG_PREPARE, LOG_HORNER, LOG_COEFFICIENT,
    LOG_TERM, LOG_RESTORE, LOG_POWER, POWER_EXP, SUM_WEIGHTS,
    NEXT_WEIGHT, NORMALIZE_WEIGHTS, SAVE_GAIN, SCALE_WEIGHT, PUBLISH,
    INV_INIT, INV_NORMALIZE, INV_DOUBLE, INV_HALF, INV_ADJUST,
    REFINE, CORRECTION, NEW_ESTIMATE, CHECK_ESTIMATE, INV_RETURN,
    EXP_INIT, REDUCE_ARG, POLYNOMIAL, COEFFICIENT, SQUARE_EXP,
    NEXT_SQUARE, WAIT_MUL, WAIT_ADD
  } state_t;
  state_t state, resume_state;
  reg [6:0] active;
  reg [1:0] last_n;
  reg [1:0] last_r;
  reg [1:0] last_w;
  reg [1:0] load_keys0;
  reg [1:0] load_keys1;
  reg [1:0] load_beta0;
  reg [1:0] load_gate0;
  reg [1:0] load_shift0;
  reg [1:0] load_shift1;
  reg [1:0] load_gamma0;
  reg [1:0] load_memory0;
  reg [1:0] load_memory1;
  reg [1:0] load_weights0;
  reg [1:0] load_weights1;
  reg [1:0] head_idx, row_idx, col_idx, key_idx;
  reg [63:0] dot, norm_key, norm_row, inv_norm, peak, total, scalar, factor, reciprocal, reduced, log_offset, log_ratio, log_square;
  reg [4:0] power_idx;
  state_t after_inv, after_exp;
  reg have_peak;
  reg [63:0] beta_ram [0:3];
  reg [63:0] gate_ram [0:3];
  reg [63:0] gamma_ram [0:3];
  reg [63:0] score_ram [0:3];
  reg [63:0] blend_ram [0:3];
  reg [63:0] weight_ram [0:3];
  reg [63:0] keys_ram [0:15];
  reg [63:0] shift_ram [0:15];
  reg [63:0] memory_ram [0:15];
  reg [63:0] weights_ram [0:15];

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
  assign K_OUT_I_ENABLE = (load_keys1 == 0 ? active[0] : 0);
  assign K_OUT_K_ENABLE = active[0];
  assign BETA_OUT_ENABLE = active[1];
  assign G_OUT_ENABLE = active[2];
  assign S_OUT_I_ENABLE = (load_shift1 == 0 ? active[3] : 0);
  assign S_OUT_J_ENABLE = active[3];
  assign GAMMA_OUT_ENABLE = active[4];
  assign M_OUT_J_ENABLE = (load_memory1 == 0 ? active[5] : 0);
  assign M_OUT_K_ENABLE = active[5];

  always @(posedge CLK) begin
    if (active[0] && K_IN_K_ENABLE && (load_keys1 != 0 || K_IN_I_ENABLE)) begin
      keys_ram[{load_keys0, load_keys1}] <= K_IN;
    end
    if (active[1] && BETA_IN_ENABLE) begin
      beta_ram[load_beta0] <= BETA_IN;
    end
    if (active[2] && G_IN_ENABLE) begin
      gate_ram[load_gate0] <= G_IN;
    end
    if (active[3] && S_IN_J_ENABLE && (load_shift1 != 0 || S_IN_I_ENABLE)) begin
      shift_ram[{load_shift0, load_shift1}] <= S_IN;
    end
    if (active[4] && GAMMA_IN_ENABLE) begin
      gamma_ram[load_gamma0] <= GAMMA_IN;
    end
    if (active[5] && M_IN_K_ENABLE && (load_memory1 != 0 || M_IN_J_ENABLE)) begin
      memory_ram[{load_memory0, load_memory1}] <= M_IN;
    end
    if (active[6] && W_IN_J_ENABLE && (load_weights1 != 0 || W_IN_I_ENABLE)) begin
      weights_ram[{load_weights0, load_weights1}] <= W_IN;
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
      W_OUT_I_ENABLE <= 0;
      W_OUT_J_ENABLE <= 0;
      W_OUT <= 64'h0000000000000000;
    end else begin
      READY <= 0;
      launch_mul <= 0;
      launch_add <= 0;
      W_OUT_I_ENABLE <= 0;
      W_OUT_J_ENABLE <= 0;
      case (state)
        IDLE: begin
          if (START) begin
            last_n <= 2'(SIZE_N_IN - 4'd1);
            last_r <= 2'(SIZE_R_IN - 4'd1);
            last_w <= 2'(SIZE_W_IN - 4'd1);
            active <= 7'b1111111;
            load_keys0 <= 0;
            load_keys1 <= 0;
            load_beta0 <= 0;
            load_gate0 <= 0;
            load_shift0 <= 0;
            load_shift1 <= 0;
            load_gamma0 <= 0;
            load_memory0 <= 0;
            load_memory1 <= 0;
            load_weights0 <= 0;
            load_weights1 <= 0;
            head_idx <= 0;
            row_idx <= 0;
            col_idx <= 0;
            key_idx <= 0;
            acc <= 64'h0000000000000000;
            state <= LOAD_INPUTS;
          end
        end
        LOAD_INPUTS: begin
          if (active[0] && K_IN_K_ENABLE && (load_keys1 != 0 || K_IN_I_ENABLE)) begin
            if (load_keys1 == last_w) begin
              load_keys1 <= 0;
              if (load_keys0 == last_r) begin
                load_keys0 <= 0;
                active[0] <= 0;
              end else begin
                load_keys0 <= load_keys0 + 1;
              end
            end else begin
              load_keys1 <= load_keys1 + 1;
            end
          end
          if (active[1] && BETA_IN_ENABLE) begin
            if (load_beta0 == last_r) begin
              load_beta0 <= 0;
              active[1] <= 0;
            end else begin
              load_beta0 <= load_beta0 + 1;
            end
          end
          if (active[2] && G_IN_ENABLE) begin
            if (load_gate0 == last_r) begin
              load_gate0 <= 0;
              active[2] <= 0;
            end else begin
              load_gate0 <= load_gate0 + 1;
            end
          end
          if (active[3] && S_IN_J_ENABLE && (load_shift1 != 0 || S_IN_I_ENABLE)) begin
            if (load_shift1 == last_n) begin
              load_shift1 <= 0;
              if (load_shift0 == last_r) begin
                load_shift0 <= 0;
                active[3] <= 0;
              end else begin
                load_shift0 <= load_shift0 + 1;
              end
            end else begin
              load_shift1 <= load_shift1 + 1;
            end
          end
          if (active[4] && GAMMA_IN_ENABLE) begin
            if (load_gamma0 == last_r) begin
              load_gamma0 <= 0;
              active[4] <= 0;
            end else begin
              load_gamma0 <= load_gamma0 + 1;
            end
          end
          if (active[5] && M_IN_K_ENABLE && (load_memory1 != 0 || M_IN_J_ENABLE)) begin
            if (load_memory1 == last_w) begin
              load_memory1 <= 0;
              if (load_memory0 == last_n) begin
                load_memory0 <= 0;
                active[5] <= 0;
              end else begin
                load_memory0 <= load_memory0 + 1;
              end
            end else begin
              load_memory1 <= load_memory1 + 1;
            end
          end
          if (active[6] && W_IN_J_ENABLE && (load_weights1 != 0 || W_IN_I_ENABLE)) begin
            if (load_weights1 == last_n) begin
              load_weights1 <= 0;
              if (load_weights0 == last_r) begin
                load_weights0 <= 0;
                active[6] <= 0;
              end else begin
                load_weights0 <= load_weights0 + 1;
              end
            end else begin
              load_weights1 <= load_weights1 + 1;
            end
          end
          if (active == 0) begin
            state <= BEGIN_HEAD;
          end
        end
        BEGIN_HEAD: begin
          have_peak <= 0;
          total <= 64'h0000000000000000;
          // gamma=0 gives equal weights even for zero keys and empty memory.
          if (gamma_ram[head_idx][62:0] == 0) begin
            state <= UNIFORM;
          end else begin
            state <= BEGIN_SLOT;
          end
        end
        UNIFORM: begin
          case (last_n)
            0: acc <= 64'h3ff0000000000000;
            1: acc <= 64'h3fe0000000000000;
            2: acc <= 64'h3fd5555555555555;
            default: acc <= 64'h3fd0000000000000;
          endcase
          state <= PUBLISH;
        end
        BEGIN_SLOT: begin
          acc <= 64'h0000000000000000;
          state <= DOT_MAC;
        end
        DOT_MAC: begin
          left_arg <= keys_ram[{head_idx, key_idx}];
          right_arg <= memory_ram[{row_idx, key_idx}];
          launch_mul <= 1;
          resume_state <= DOT_NEXT;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        DOT_NEXT: begin
          if (key_idx == last_w) begin
            key_idx <= 0;
            state <= DOT_SAVE;
          end else begin
            key_idx <= key_idx + 1;
            state <= DOT_MAC;
          end
        end
        DOT_SAVE: begin
          dot <= acc;
          acc <= 64'h0000000000000000;
          state <= KEY_MAC;
        end
        KEY_MAC: begin
          left_arg <= keys_ram[{head_idx, key_idx}];
          right_arg <= keys_ram[{head_idx, key_idx}];
          launch_mul <= 1;
          resume_state <= KEY_NEXT;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        KEY_NEXT: begin
          if (key_idx == last_w) begin
            key_idx <= 0;
            state <= KEY_SAVE;
          end else begin
            key_idx <= key_idx + 1;
            state <= KEY_MAC;
          end
        end
        KEY_SAVE: begin
          norm_key <= acc;
          acc <= 64'h0000000000000000;
          state <= ROW_MAC;
        end
        ROW_MAC: begin
          left_arg <= memory_ram[{row_idx, key_idx}];
          right_arg <= memory_ram[{row_idx, key_idx}];
          launch_mul <= 1;
          resume_state <= ROW_NEXT;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        ROW_NEXT: begin
          if (key_idx == last_w) begin
            key_idx <= 0;
            state <= ROW_SAVE;
          end else begin
            key_idx <= key_idx + 1;
            state <= ROW_MAC;
          end
        end
        ROW_SAVE: begin
          if (acc[62:0] == 0 || norm_key[62:0] == 0 || dot[62:0] == 0) begin
            acc <= 64'h0000000000000000;
            state <= SAVE_SCORE;
          end else begin
            left_arg <= acc;
            right_arg <= norm_key;
            launch_mul <= 1;
            resume_state <= SQRT_SEED;
            state <= WAIT_MUL;
          end
        end
        SQRT_SEED: begin
          // Inverse square root seed followed by six Newton refinements.
          norm_row <= acc;
          inv_norm <= 64'h5fe6eb50c7b537a9 - (acc >> 1);
          power_idx <= 0;
          state <= SQRT_SQUARE;
        end
        SQRT_SQUARE: begin
          left_arg <= inv_norm;
          right_arg <= inv_norm;
          launch_mul <= 1;
          resume_state <= SQRT_SCALE;
          state <= WAIT_MUL;
        end
        SQRT_SCALE: begin
          left_arg <= acc;
          right_arg <= norm_row;
          launch_mul <= 1;
          resume_state <= SQRT_ERROR;
          state <= WAIT_MUL;
        end
        SQRT_ERROR: begin
          left_arg <= 64'h4008000000000000;
          right_arg <= {~acc[63], acc[62:0]};
          launch_add <= 1;
          resume_state <= SQRT_HALF;
          state <= WAIT_ADD;
        end
        SQRT_HALF: begin
          left_arg <= acc;
          right_arg <= 64'h3fe0000000000000;
          launch_mul <= 1;
          resume_state <= SQRT_REFINE;
          state <= WAIT_MUL;
        end
        SQRT_REFINE: begin
          left_arg <= acc;
          right_arg <= inv_norm;
          launch_mul <= 1;
          resume_state <= SQRT_CHECK;
          state <= WAIT_MUL;
        end
        SQRT_CHECK: begin
          if (power_idx == 5) begin
            left_arg <= acc;
            right_arg <= dot;
            launch_mul <= 1;
            resume_state <= SCALE_SCORE;
            state <= WAIT_MUL;
          end else begin
            inv_norm <= acc;
            power_idx <= power_idx + 1;
            state <= SQRT_SQUARE;
          end
        end
        SCALE_SCORE: begin
          left_arg <= acc;
          right_arg <= beta_ram[head_idx];
          launch_mul <= 1;
          resume_state <= SAVE_SCORE;
          state <= WAIT_MUL;
        end
        SAVE_SCORE: begin
          score_ram[row_idx] <= acc;
          if (have_peak == 0) begin
            peak <= acc;
            have_peak <= 1;
            state <= NEXT_SCORE;
          end else begin
            left_arg <= acc;
            right_arg <= {~peak[63], peak[62:0]};
            launch_add <= 1;
            resume_state <= COMPARE_PEAK;
            state <= WAIT_ADD;
          end
        end
        COMPARE_PEAK: begin
          if (acc[63] == 0) begin
            peak <= score_ram[row_idx];
          end
          state <= NEXT_SCORE;
        end
        NEXT_SCORE: begin
          if (row_idx == last_n) begin
            row_idx <= 0;
            state <= SUBTRACT_PEAK;
          end else begin
            row_idx <= row_idx + 1;
            state <= BEGIN_SLOT;
          end
        end
        SUBTRACT_PEAK: begin
          left_arg <= score_ram[row_idx];
          right_arg <= {~peak[63], peak[62:0]};
          launch_add <= 1;
          resume_state <= SOFTMAX_EXP;
          state <= WAIT_ADD;
        end
        SOFTMAX_EXP: begin
          after_exp <= SOFTMAX_SUM;
          state <= EXP_INIT;
        end
        SOFTMAX_SUM: begin
          score_ram[row_idx] <= acc;
          left_arg <= total;
          right_arg <= acc;
          launch_add <= 1;
          resume_state <= NEXT_EXP;
          state <= WAIT_ADD;
        end
        NEXT_EXP: begin
          total <= acc;
          if (row_idx == last_n) begin
            row_idx <= 0;
            state <= SOFTMAX_INVERSE;
          end else begin
            row_idx <= row_idx + 1;
            state <= SUBTRACT_PEAK;
          end
        end
        SOFTMAX_INVERSE: begin
          factor <= total;
          after_inv <= BLEND_SCALE;
          state <= INV_INIT;
        end
        BLEND_SCALE: begin
          left_arg <= acc;
          right_arg <= gate_ram[head_idx];
          launch_mul <= 1;
          resume_state <= BLEND_GAIN;
          state <= WAIT_MUL;
        end
        BLEND_GAIN: begin
          scalar <= acc;
          left_arg <= 64'h3ff0000000000000;
          right_arg <= {~gate_ram[head_idx][63], gate_ram[head_idx][62:0]};
          launch_add <= 1;
          resume_state <= BLEND_INIT;
          state <= WAIT_ADD;
        end
        BLEND_INIT: begin
          factor <= acc;
          state <= BLEND_PREVIOUS;
        end
        BLEND_PREVIOUS: begin
          left_arg <= weights_ram[{head_idx, row_idx}];
          right_arg <= factor;
          launch_mul <= 1;
          resume_state <= BLEND_CONTENT;
          state <= WAIT_MUL;
        end
        BLEND_CONTENT: begin
          left_arg <= scalar;
          right_arg <= score_ram[row_idx];
          launch_mul <= 1;
          resume_state <= BLEND_NEXT;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        BLEND_NEXT: begin
          blend_ram[row_idx] <= acc;
          acc <= 64'h0000000000000000;
          total <= 64'h0000000000000000;
          if (row_idx == last_n) begin
            row_idx <= 0;
            state <= SHIFT_MAC;
          end else begin
            row_idx <= row_idx + 1;
            state <= BLEND_PREVIOUS;
          end
        end
        SHIFT_MAC: begin
          left_arg <= blend_ram[col_idx];
          right_arg <= shift_ram[{head_idx, (row_idx - col_idx)}];
          launch_mul <= 1;
          resume_state <= SHIFT_NEXT;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        SHIFT_NEXT: begin
          if (col_idx == row_idx) begin
            col_idx <= 0;
            state <= SHARPEN;
          end else begin
            col_idx <= col_idx + 1;
            state <= SHIFT_MAC;
          end
        end
        SHARPEN: begin
          // For positive bases, x**gamma = exp(gamma * log(x)).
          if (acc[62:0] == 0 || gamma_ram[head_idx] == 64'h3ff0000000000000) begin
            state <= SUM_WEIGHTS;
          end else begin
            if (gamma_ram[head_idx] == 64'h4000000000000000) begin
              left_arg <= acc;
              right_arg <= acc;
              launch_mul <= 1;
              resume_state <= SUM_WEIGHTS;
              state <= WAIT_MUL;
            end else begin
              if (acc[63]) begin
                acc <= 64'h0000000000000000;
                state <= SUM_WEIGHTS;
              end else begin
                log_offset <= 64'h0000000000000000;
                state <= NORMALIZE_LOG;
              end
            end
          end
        end
        NORMALIZE_LOG: begin
          // A non-finite intermediate cannot be normalized by repeated scaling.
          if (acc[62:52] == 11'h7ff) begin
            acc <= 64'h0000000000000000;
            state <= SUM_WEIGHTS;
          end else begin
            // Reduce to [1,2), then use log(x) = 2 atanh((x-1)/(x+1)).
            if (acc[62:0] < 63'h3ff0000000000000) begin
              left_arg <= acc;
              right_arg <= 64'h4000000000000000;
              launch_mul <= 1;
              resume_state <= LOG_DOWN;
              state <= WAIT_MUL;
            end else begin
              if (acc[62:0] >= 63'h4000000000000000) begin
                left_arg <= acc;
                right_arg <= 64'h3fe0000000000000;
                launch_mul <= 1;
                resume_state <= LOG_UP;
                state <= WAIT_MUL;
              end else begin
                scalar <= acc;
                left_arg <= acc;
                right_arg <= 64'h3ff0000000000000;
                launch_add <= 1;
                resume_state <= LOG_DIVISOR;
                state <= WAIT_ADD;
              end
            end
          end
        end
        LOG_DOWN: begin
          scalar <= acc;
          left_arg <= log_offset;
          right_arg <= 64'hbfe62e42fefa39ef;
          launch_add <= 1;
          resume_state <= ADJUST_LOG;
          state <= WAIT_ADD;
        end
        LOG_UP: begin
          scalar <= acc;
          left_arg <= log_offset;
          right_arg <= 64'h3fe62e42fefa39ef;
          launch_add <= 1;
          resume_state <= ADJUST_LOG;
          state <= WAIT_ADD;
        end
        ADJUST_LOG: begin
          log_offset <= acc;
          acc <= scalar;
          state <= NORMALIZE_LOG;
        end
        LOG_DIVISOR: begin
          factor <= acc;
          after_inv <= LOG_NUMERATOR;
          state <= INV_INIT;
        end
        LOG_NUMERATOR: begin
          factor <= acc;
          left_arg <= scalar;
          right_arg <= 64'hbff0000000000000;
          launch_add <= 1;
          resume_state <= LOG_DIVIDE;
          state <= WAIT_ADD;
        end
        LOG_DIVIDE: begin
          left_arg <= acc;
          right_arg <= factor;
          launch_mul <= 1;
          resume_state <= LOG_SQUARED;
          state <= WAIT_MUL;
        end
        LOG_SQUARED: begin
          log_ratio <= acc;
          left_arg <= acc;
          right_arg <= acc;
          launch_mul <= 1;
          resume_state <= LOG_PREPARE;
          state <= WAIT_MUL;
        end
        LOG_PREPARE: begin
          log_square <= acc;
          acc <= 64'h3fad41d41d41d41d;
          power_idx <= 16;
          state <= LOG_HORNER;
        end
        LOG_HORNER: begin
          left_arg <= acc;
          right_arg <= log_square;
          launch_mul <= 1;
          resume_state <= LOG_COEFFICIENT;
          state <= WAIT_MUL;
        end
        LOG_COEFFICIENT: begin
          left_arg <= acc;
          case (power_idx)
            16: right_arg <= 64'h3faf07c1f07c1f08;
            15: right_arg <= 64'h3fb0842108421084;
            14: right_arg <= 64'h3fb1a7b9611a7b96;
            13: right_arg <= 64'h3fb2f684bda12f68;
            12: right_arg <= 64'h3fb47ae147ae147b;
            11: right_arg <= 64'h3fb642c8590b2164;
            10: right_arg <= 64'h3fb8618618618618;
            9: right_arg <= 64'h3fbaf286bca1af28;
            8: right_arg <= 64'h3fbe1e1e1e1e1e1e;
            7: right_arg <= 64'h3fc1111111111111;
            6: right_arg <= 64'h3fc3b13b13b13b14;
            5: right_arg <= 64'h3fc745d1745d1746;
            4: right_arg <= 64'h3fcc71c71c71c71c;
            3: right_arg <= 64'h3fd2492492492492;
            2: right_arg <= 64'h3fd999999999999a;
            1: right_arg <= 64'h3fe5555555555555;
            0: right_arg <= 64'h4000000000000000;
            default: right_arg <= 64'h4000000000000000;
          endcase
          launch_add <= 1;
          state <= WAIT_ADD;
          if (power_idx == 0) begin
            resume_state <= LOG_TERM;
          end else begin
            power_idx <= power_idx - 1;
            resume_state <= LOG_HORNER;
          end
        end
        LOG_TERM: begin
          left_arg <= acc;
          right_arg <= log_ratio;
          launch_mul <= 1;
          resume_state <= LOG_RESTORE;
          state <= WAIT_MUL;
        end
        LOG_RESTORE: begin
          left_arg <= acc;
          right_arg <= log_offset;
          launch_add <= 1;
          resume_state <= LOG_POWER;
          state <= WAIT_ADD;
        end
        LOG_POWER: begin
          left_arg <= acc;
          right_arg <= gamma_ram[head_idx];
          launch_mul <= 1;
          resume_state <= POWER_EXP;
          state <= WAIT_MUL;
        end
        POWER_EXP: begin
          after_exp <= SUM_WEIGHTS;
          state <= EXP_INIT;
        end
        SUM_WEIGHTS: begin
          weight_ram[row_idx] <= acc;
          left_arg <= total;
          right_arg <= acc;
          launch_add <= 1;
          resume_state <= NEXT_WEIGHT;
          state <= WAIT_ADD;
        end
        NEXT_WEIGHT: begin
          total <= acc;
          acc <= 64'h0000000000000000;
          if (row_idx == last_n) begin
            row_idx <= 0;
            state <= NORMALIZE_WEIGHTS;
          end else begin
            row_idx <= row_idx + 1;
            state <= SHIFT_MAC;
          end
        end
        NORMALIZE_WEIGHTS: begin
          if (total[62:0] == 0) begin
            scalar <= 64'h0000000000000000;
            state <= SCALE_WEIGHT;
          end else begin
            factor <= total;
            after_inv <= SAVE_GAIN;
            state <= INV_INIT;
          end
        end
        SAVE_GAIN: begin
          scalar <= acc;
          state <= SCALE_WEIGHT;
        end
        SCALE_WEIGHT: begin
          left_arg <= scalar;
          right_arg <= weight_ram[row_idx];
          launch_mul <= 1;
          resume_state <= PUBLISH;
          state <= WAIT_MUL;
        end
        PUBLISH: begin
          W_OUT_J_ENABLE <= 1;
          if (row_idx == 0) begin
            W_OUT_I_ENABLE <= 1;
          end
          W_OUT <= acc;
          if (row_idx == last_n) begin
            row_idx <= 0;
            if (head_idx == last_r) begin
              READY <= 1;
              state <= IDLE;
            end else begin
              head_idx <= head_idx + 1;
              state <= BEGIN_HEAD;
            end
          end else begin
            row_idx <= row_idx + 1;
            if (gamma_ram[head_idx][62:0] == 0) begin
              state <= UNIFORM;
            end else begin
              state <= SCALE_WEIGHT;
            end
          end
        end
        INV_INIT: begin
          // Scale denominator and reciprocal seed together. Six Newton steps.
          reciprocal <= 64'h3ff0000000000000;
          power_idx <= 0;
          state <= INV_NORMALIZE;
        end
        INV_NORMALIZE: begin
          if (factor[62:52] == 11'h7ff || factor[62:0] == 0) begin
            acc <= 64'h0000000000000000;
            state <= after_inv;
          end else begin
            if (factor[62:0] < 63'h3ff0000000000000) begin
              left_arg <= factor;
              right_arg <= 64'h4000000000000000;
              launch_mul <= 1;
              resume_state <= INV_DOUBLE;
              state <= WAIT_MUL;
            end else begin
              if (factor[62:0] >= 63'h4000000000000000) begin
                left_arg <= factor;
                right_arg <= 64'h3fe0000000000000;
                launch_mul <= 1;
                resume_state <= INV_HALF;
                state <= WAIT_MUL;
              end else begin
                reduced <= reciprocal;
                reciprocal <= 64'h3fe0000000000000;
                state <= REFINE;
              end
            end
          end
        end
        INV_DOUBLE: begin
          factor <= acc;
          left_arg <= reciprocal;
          right_arg <= 64'h4000000000000000;
          launch_mul <= 1;
          resume_state <= INV_ADJUST;
          state <= WAIT_MUL;
        end
        INV_HALF: begin
          factor <= acc;
          left_arg <= reciprocal;
          right_arg <= 64'h3fe0000000000000;
          launch_mul <= 1;
          resume_state <= INV_ADJUST;
          state <= WAIT_MUL;
        end
        INV_ADJUST: begin
          reciprocal <= acc;
          state <= INV_NORMALIZE;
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
            left_arg <= acc;
            right_arg <= reduced;
            launch_mul <= 1;
            resume_state <= INV_RETURN;
            state <= WAIT_MUL;
          end else begin
            reciprocal <= acc;
            power_idx <= power_idx + 1;
            state <= REFINE;
          end
        end
        INV_RETURN: begin
          state <= after_inv;
        end
        EXP_INIT: begin
          if (acc[62:0] == 0) begin
            acc <= 64'h3ff0000000000000;
            state <= after_exp;
          end else begin
            left_arg <= acc;
            right_arg <= 64'h3f50000000000000;
            launch_mul <= 1;
            resume_state <= REDUCE_ARG;
            state <= WAIT_MUL;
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
            state <= after_exp;
          end else begin
            power_idx <= power_idx - 1;
            state <= SQUARE_EXP;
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
