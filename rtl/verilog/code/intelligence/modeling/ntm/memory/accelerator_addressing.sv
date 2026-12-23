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

// Compute memory access weights for each head from its key and previous slot weights.
module accelerator_addressing #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // The control logic advances on rising clk edges. A falling rst asserts reset asynchronously.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the addressing.
  input      start,
  output reg ready,

  // Transfer strobes for the K input.
  input k_in_i_enable,
  input k_in_k_enable,

  // Enable transfers on the beta in path.
  input beta_in_enable,

  // Transfer strobes for the G input.
  input g_in_enable,

  // Transfer strobes for the S input.
  input s_in_i_enable,
  input s_in_j_enable,

  // Enable transfers on the gamma in path.
  input gamma_in_enable,

  // Transfer strobes for the K output.
  output wire k_out_i_enable,
  output wire k_out_k_enable,

  // Enable transfers on the beta output path.
  output wire beta_out_enable,

  // Transfer strobes for the G output.
  output wire g_out_enable,

  // Transfer strobes for the S output.
  output wire s_out_i_enable,
  output wire s_out_j_enable,

  // Enable transfers on the gamma output path.
  output wire gamma_out_enable,

  // Transfer strobes for the M input.
  input m_in_j_enable,
  input m_in_k_enable,

  // Transfer strobes for the M output.
  output wire m_out_j_enable,
  output wire m_out_k_enable,

  // Transfer strobes for the W input.
  input w_in_i_enable,
  input w_in_j_enable,

  // Transfer strobes for the W output.
  output reg w_out_i_enable,
  output reg w_out_j_enable,

  // DATA
  // Dimension limits for the addressing.
  input [CONTROL_SIZE-1:0] size_r_in,
  input [CONTROL_SIZE-1:0] size_n_in,
  input [CONTROL_SIZE-1:0] size_w_in,

  // Input data for the K channel.
  input [DATA_SIZE-1:0] k_in,
  input [DATA_SIZE-1:0] beta_in,
  input [DATA_SIZE-1:0] g_in,
  input [DATA_SIZE-1:0] s_in,
  input [DATA_SIZE-1:0] gamma_in,

  // Input data for the M channel.
  input [DATA_SIZE-1:0] m_in,

  // Input data for the W channel.
  input      [DATA_SIZE-1:0] w_in,
  output reg [DATA_SIZE-1:0] w_out
);

  // RHO = [gamma, shift[0:N], g, beta, key[0:W]].
  // Cosine similarity, stable softmax, interpolation, causal convolution,
  // sharpening and normalization are computed separately for each head.
  typedef enum logic [6:0] {
    STATE_IDLE,
    STATE_LOAD_INPUTS,
    STATE_BEGIN_HEAD,
    STATE_UNIFORM,
    STATE_BEGIN_SLOT,
    STATE_DOT_MAC,
    STATE_DOT_NEXT,
    STATE_DOT_SAVE,
    STATE_KEY_MAC,
    STATE_KEY_NEXT,
    STATE_KEY_SAVE,
    STATE_ROW_MAC,
    STATE_ROW_NEXT,
    STATE_ROW_SAVE,
    STATE_SQRT_SEED,
    STATE_SQRT_SQUARE,
    STATE_SQRT_SCALE,
    STATE_SQRT_ERROR,
    STATE_SQRT_HALF,
    STATE_SQRT_REFINE,
    STATE_SQRT_CHECK,
    STATE_SCALE_SCORE,
    STATE_SAVE_SCORE,
    STATE_COMPARE_PEAK,
    STATE_NEXT_SCORE,
    STATE_SUBTRACT_PEAK,
    STATE_SOFTMAX_EXP,
    STATE_SOFTMAX_SUM,
    STATE_NEXT_EXP,
    STATE_SOFTMAX_INVERSE,
    STATE_BLEND_SCALE,
    STATE_BLEND_GAIN,
    STATE_BLEND_INIT,
    STATE_BLEND_PREVIOUS,
    STATE_BLEND_CONTENT,
    STATE_BLEND_NEXT,
    STATE_SHIFT_MAC,
    STATE_SHIFT_NEXT,
    STATE_SHARPEN,
    STATE_NORMALIZE_LOG,
    STATE_LOG_DOWN,
    STATE_LOG_UP,
    STATE_ADJUST_LOG,
    STATE_LOG_DIVISOR,
    STATE_LOG_NUMERATOR,
    STATE_LOG_DIVIDE,
    STATE_LOG_SQUARED,
    STATE_LOG_PREPARE,
    STATE_LOG_HORNER,
    STATE_LOG_COEFFICIENT,
    STATE_LOG_TERM,
    STATE_LOG_RESTORE,
    STATE_LOG_POWER,
    STATE_POWER_EXP,
    STATE_SUM_WEIGHTS,
    STATE_NEXT_WEIGHT,
    STATE_NORMALIZE_WEIGHTS,
    STATE_SAVE_GAIN,
    STATE_SCALE_WEIGHT,
    STATE_PUBLISH,
    STATE_INV_INIT,
    STATE_INV_NORMALIZE,
    STATE_INV_DOUBLE,
    STATE_INV_HALF,
    STATE_INV_ADJUST,
    STATE_REFINE,
    STATE_CORRECTION,
    STATE_NEW_ESTIMATE,
    STATE_CHECK_ESTIMATE,
    STATE_INV_RETURN,
    STATE_EXP_INIT,
    STATE_REDUCE_ARG,
    STATE_POLYNOMIAL,
    STATE_COEFFICIENT,
    STATE_SQUARE_EXP,
    STATE_NEXT_SQUARE,
    STATE_WAIT_MUL,
    STATE_WAIT_ADD
  } state_t;
  // Current control phase and working data.
  state_t        state;
  state_t        resume_state;
  // Working values for active.
  reg     [ 6:0] active;
  reg     [ 1:0] last_n;
  reg     [ 1:0] last_r;
  reg     [ 1:0] last_w;
  reg     [ 1:0] load_keys0;
  reg     [ 1:0] load_keys1;
  reg     [ 1:0] load_beta0;
  reg     [ 1:0] load_gate0;
  reg     [ 1:0] load_shift0;
  reg     [ 1:0] load_shift1;
  reg     [ 1:0] load_gamma0;
  reg     [ 1:0] load_memory0;
  reg     [ 1:0] load_memory1;
  reg     [ 1:0] load_weights0;
  reg     [ 1:0] load_weights1;
  reg     [ 1:0] head_idx;
  reg     [ 1:0] row_idx;
  reg     [ 1:0] col_idx;
  reg     [ 1:0] key_idx;
  reg     [63:0] dot;
  reg     [63:0] norm_key;
  reg     [63:0] norm_row;
  reg     [63:0] inv_norm;
  reg     [63:0] peak;
  reg     [63:0] total;
  reg     [63:0] scalar;
  reg     [63:0] factor;
  reg     [63:0] reciprocal;
  reg     [63:0] reduced;
  reg     [63:0] log_offset;
  reg     [63:0] log_ratio;
  reg     [63:0] log_square;
  reg     [ 4:0] power_idx;
  // Working values for after inv.
  state_t        after_inv;
  state_t        after_exp;
  // Working values for have peak.
  reg            have_peak;
  reg     [63:0] beta_ram      [ 0:3];
  reg     [63:0] gate_ram      [ 0:3];
  reg     [63:0] gamma_ram     [ 0:3];
  reg     [63:0] score_ram     [ 0:3];
  reg     [63:0] blend_ram     [ 0:3];
  reg     [63:0] weight_ram    [ 0:3];
  reg     [63:0] keys_ram      [0:15];
  reg     [63:0] shift_ram     [0:15];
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
  assign k_out_i_enable   = (load_keys1 == 0 ? active[0] : 0);
  assign k_out_k_enable   = active[0];
  assign beta_out_enable  = active[1];
  assign g_out_enable     = active[2];
  assign s_out_i_enable   = (load_shift1 == 0 ? active[3] : 0);
  assign s_out_j_enable   = active[3];
  assign gamma_out_enable = active[4];
  assign m_out_j_enable   = (load_memory1 == 0 ? active[5] : 0);
  assign m_out_k_enable   = active[5];

  // Capture incoming values for subsequent processing.
  always @(posedge clk) begin : p_store_inputs
    if (active[0] && k_in_k_enable && (load_keys1 != 0 || k_in_i_enable)) begin
      keys_ram[{load_keys0, load_keys1}] <= k_in;
    end
    if (active[1] && beta_in_enable) begin
      beta_ram[load_beta0] <= beta_in;
    end
    if (active[2] && g_in_enable) begin
      gate_ram[load_gate0] <= g_in;
    end
    if (active[3] && s_in_j_enable && (load_shift1 != 0 || s_in_i_enable)) begin
      shift_ram[{load_shift0, load_shift1}] <= s_in;
    end
    if (active[4] && gamma_in_enable) begin
      gamma_ram[load_gamma0] <= gamma_in;
    end
    if (active[5] && m_in_k_enable && (load_memory1 != 0 || m_in_j_enable)) begin
      memory_ram[{load_memory0, load_memory1}] <= m_in;
    end
    if (active[6] && w_in_j_enable && (load_weights1 != 0 || w_in_i_enable)) begin
      weights_ram[{load_weights0, load_weights1}] <= w_in;
    end
  end

  // Sequence the addressing operations.
  always @(posedge clk or negedge rst) begin : p_control
    if (!rst) begin
      state          <= STATE_IDLE;
      active         <= 0;
      ready          <= 0;
      launch_mul     <= 0;
      launch_add     <= 0;
      accumulate     <= 0;
      w_out_i_enable <= 0;
      w_out_j_enable <= 0;
      w_out          <= 64'h0000000000000000;
    end else begin
      ready          <= 0;
      launch_mul     <= 0;
      launch_add     <= 0;
      w_out_i_enable <= 0;
      w_out_j_enable <= 0;
      case (state)
        STATE_IDLE: begin
          if (start) begin
            last_n        <= 2'(size_n_in - 4'd1);
            last_r        <= 2'(size_r_in - 4'd1);
            last_w        <= 2'(size_w_in - 4'd1);
            active        <= 7'b1111111;
            load_keys0    <= 0;
            load_keys1    <= 0;
            load_beta0    <= 0;
            load_gate0    <= 0;
            load_shift0   <= 0;
            load_shift1   <= 0;
            load_gamma0   <= 0;
            load_memory0  <= 0;
            load_memory1  <= 0;
            load_weights0 <= 0;
            load_weights1 <= 0;
            head_idx      <= 0;
            row_idx       <= 0;
            col_idx       <= 0;
            key_idx       <= 0;
            acc           <= 64'h0000000000000000;
            state         <= STATE_LOAD_INPUTS;
          end
        end
        STATE_LOAD_INPUTS: begin
          if (active[0] && k_in_k_enable && (load_keys1 != 0 || k_in_i_enable)) begin
            if (load_keys1 == last_w) begin
              load_keys1 <= 0;
              if (load_keys0 == last_r) begin
                load_keys0 <= 0;
                active[0]  <= 0;
              end else begin
                load_keys0 <= load_keys0 + 1;
              end
            end else begin
              load_keys1 <= load_keys1 + 1;
            end
          end
          if (active[1] && beta_in_enable) begin
            if (load_beta0 == last_r) begin
              load_beta0 <= 0;
              active[1]  <= 0;
            end else begin
              load_beta0 <= load_beta0 + 1;
            end
          end
          if (active[2] && g_in_enable) begin
            if (load_gate0 == last_r) begin
              load_gate0 <= 0;
              active[2]  <= 0;
            end else begin
              load_gate0 <= load_gate0 + 1;
            end
          end
          if (active[3] && s_in_j_enable && (load_shift1 != 0 || s_in_i_enable)) begin
            if (load_shift1 == last_n) begin
              load_shift1 <= 0;
              if (load_shift0 == last_r) begin
                load_shift0 <= 0;
                active[3]   <= 0;
              end else begin
                load_shift0 <= load_shift0 + 1;
              end
            end else begin
              load_shift1 <= load_shift1 + 1;
            end
          end
          if (active[4] && gamma_in_enable) begin
            if (load_gamma0 == last_r) begin
              load_gamma0 <= 0;
              active[4]   <= 0;
            end else begin
              load_gamma0 <= load_gamma0 + 1;
            end
          end
          if (active[5] && m_in_k_enable && (load_memory1 != 0 || m_in_j_enable)) begin
            if (load_memory1 == last_w) begin
              load_memory1 <= 0;
              if (load_memory0 == last_n) begin
                load_memory0 <= 0;
                active[5]    <= 0;
              end else begin
                load_memory0 <= load_memory0 + 1;
              end
            end else begin
              load_memory1 <= load_memory1 + 1;
            end
          end
          if (active[6] && w_in_j_enable && (load_weights1 != 0 || w_in_i_enable)) begin
            if (load_weights1 == last_n) begin
              load_weights1 <= 0;
              if (load_weights0 == last_r) begin
                load_weights0 <= 0;
                active[6]     <= 0;
              end else begin
                load_weights0 <= load_weights0 + 1;
              end
            end else begin
              load_weights1 <= load_weights1 + 1;
            end
          end
          if (active == 0) begin
            state <= STATE_BEGIN_HEAD;
          end
        end
        STATE_BEGIN_HEAD: begin
          have_peak <= 0;
          total     <= 64'h0000000000000000;
          // gamma=0 gives equal weights even for zero keys and empty memory.
          if (gamma_ram[head_idx][62:0] == 0) begin
            state <= STATE_UNIFORM;
          end else begin
            state <= STATE_BEGIN_SLOT;
          end
        end
        STATE_UNIFORM: begin
          case (last_n)
            0:       acc <= 64'h3ff0000000000000;
            1:       acc <= 64'h3fe0000000000000;
            2:       acc <= 64'h3fd5555555555555;
            default: acc <= 64'h3fd0000000000000;
          endcase
          state <= STATE_PUBLISH;
        end
        STATE_BEGIN_SLOT: begin
          acc   <= 64'h0000000000000000;
          state <= STATE_DOT_MAC;
        end
        STATE_DOT_MAC: begin
          left_arg     <= keys_ram[{head_idx, key_idx}];
          right_arg    <= memory_ram[{row_idx, key_idx}];
          launch_mul   <= 1;
          resume_state <= STATE_DOT_NEXT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_DOT_NEXT: begin
          if (key_idx == last_w) begin
            key_idx <= 0;
            state   <= STATE_DOT_SAVE;
          end else begin
            key_idx <= key_idx + 1;
            state   <= STATE_DOT_MAC;
          end
        end
        STATE_DOT_SAVE: begin
          dot   <= acc;
          acc   <= 64'h0000000000000000;
          state <= STATE_KEY_MAC;
        end
        STATE_KEY_MAC: begin
          left_arg     <= keys_ram[{head_idx, key_idx}];
          right_arg    <= keys_ram[{head_idx, key_idx}];
          launch_mul   <= 1;
          resume_state <= STATE_KEY_NEXT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_KEY_NEXT: begin
          if (key_idx == last_w) begin
            key_idx <= 0;
            state   <= STATE_KEY_SAVE;
          end else begin
            key_idx <= key_idx + 1;
            state   <= STATE_KEY_MAC;
          end
        end
        STATE_KEY_SAVE: begin
          norm_key <= acc;
          acc      <= 64'h0000000000000000;
          state    <= STATE_ROW_MAC;
        end
        STATE_ROW_MAC: begin
          left_arg     <= memory_ram[{row_idx, key_idx}];
          right_arg    <= memory_ram[{row_idx, key_idx}];
          launch_mul   <= 1;
          resume_state <= STATE_ROW_NEXT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_ROW_NEXT: begin
          if (key_idx == last_w) begin
            key_idx <= 0;
            state   <= STATE_ROW_SAVE;
          end else begin
            key_idx <= key_idx + 1;
            state   <= STATE_ROW_MAC;
          end
        end
        STATE_ROW_SAVE: begin
          if (acc[62:0] == 0 || norm_key[62:0] == 0 || dot[62:0] == 0) begin
            acc   <= 64'h0000000000000000;
            state <= STATE_SAVE_SCORE;
          end else begin
            left_arg     <= acc;
            right_arg    <= norm_key;
            launch_mul   <= 1;
            resume_state <= STATE_SQRT_SEED;
            state        <= STATE_WAIT_MUL;
          end
        end
        STATE_SQRT_SEED: begin
          // Inverse square root seed followed by six Newton refinements.
          norm_row  <= acc;
          inv_norm  <= 64'h5fe6eb50c7b537a9 - (acc >> 1);
          power_idx <= 0;
          state     <= STATE_SQRT_SQUARE;
        end
        STATE_SQRT_SQUARE: begin
          left_arg     <= inv_norm;
          right_arg    <= inv_norm;
          launch_mul   <= 1;
          resume_state <= STATE_SQRT_SCALE;
          state        <= STATE_WAIT_MUL;
        end
        STATE_SQRT_SCALE: begin
          left_arg     <= acc;
          right_arg    <= norm_row;
          launch_mul   <= 1;
          resume_state <= STATE_SQRT_ERROR;
          state        <= STATE_WAIT_MUL;
        end
        STATE_SQRT_ERROR: begin
          left_arg     <= 64'h4008000000000000;
          right_arg    <= {~acc[63], acc[62:0]};
          launch_add   <= 1;
          resume_state <= STATE_SQRT_HALF;
          state        <= STATE_WAIT_ADD;
        end
        STATE_SQRT_HALF: begin
          left_arg     <= acc;
          right_arg    <= 64'h3fe0000000000000;
          launch_mul   <= 1;
          resume_state <= STATE_SQRT_REFINE;
          state        <= STATE_WAIT_MUL;
        end
        STATE_SQRT_REFINE: begin
          left_arg     <= acc;
          right_arg    <= inv_norm;
          launch_mul   <= 1;
          resume_state <= STATE_SQRT_CHECK;
          state        <= STATE_WAIT_MUL;
        end
        STATE_SQRT_CHECK: begin
          if (power_idx == 5) begin
            left_arg     <= acc;
            right_arg    <= dot;
            launch_mul   <= 1;
            resume_state <= STATE_SCALE_SCORE;
            state        <= STATE_WAIT_MUL;
          end else begin
            inv_norm  <= acc;
            power_idx <= power_idx + 1;
            state     <= STATE_SQRT_SQUARE;
          end
        end
        STATE_SCALE_SCORE: begin
          left_arg     <= acc;
          right_arg    <= beta_ram[head_idx];
          launch_mul   <= 1;
          resume_state <= STATE_SAVE_SCORE;
          state        <= STATE_WAIT_MUL;
        end
        STATE_SAVE_SCORE: begin
          score_ram[row_idx] <= acc;
          if (have_peak == 0) begin
            peak      <= acc;
            have_peak <= 1;
            state     <= STATE_NEXT_SCORE;
          end else begin
            left_arg     <= acc;
            right_arg    <= {~peak[63], peak[62:0]};
            launch_add   <= 1;
            resume_state <= STATE_COMPARE_PEAK;
            state        <= STATE_WAIT_ADD;
          end
        end
        STATE_COMPARE_PEAK: begin
          if (acc[63] == 0) begin
            peak <= score_ram[row_idx];
          end
          state <= STATE_NEXT_SCORE;
        end
        STATE_NEXT_SCORE: begin
          if (row_idx == last_n) begin
            row_idx <= 0;
            state   <= STATE_SUBTRACT_PEAK;
          end else begin
            row_idx <= row_idx + 1;
            state   <= STATE_BEGIN_SLOT;
          end
        end
        STATE_SUBTRACT_PEAK: begin
          left_arg     <= score_ram[row_idx];
          right_arg    <= {~peak[63], peak[62:0]};
          launch_add   <= 1;
          resume_state <= STATE_SOFTMAX_EXP;
          state        <= STATE_WAIT_ADD;
        end
        STATE_SOFTMAX_EXP: begin
          after_exp <= STATE_SOFTMAX_SUM;
          state     <= STATE_EXP_INIT;
        end
        STATE_SOFTMAX_SUM: begin
          score_ram[row_idx] <= acc;
          left_arg           <= total;
          right_arg          <= acc;
          launch_add         <= 1;
          resume_state       <= STATE_NEXT_EXP;
          state              <= STATE_WAIT_ADD;
        end
        STATE_NEXT_EXP: begin
          total <= acc;
          if (row_idx == last_n) begin
            row_idx <= 0;
            state   <= STATE_SOFTMAX_INVERSE;
          end else begin
            row_idx <= row_idx + 1;
            state   <= STATE_SUBTRACT_PEAK;
          end
        end
        STATE_SOFTMAX_INVERSE: begin
          factor    <= total;
          after_inv <= STATE_BLEND_SCALE;
          state     <= STATE_INV_INIT;
        end
        STATE_BLEND_SCALE: begin
          left_arg     <= acc;
          right_arg    <= gate_ram[head_idx];
          launch_mul   <= 1;
          resume_state <= STATE_BLEND_GAIN;
          state        <= STATE_WAIT_MUL;
        end
        STATE_BLEND_GAIN: begin
          scalar       <= acc;
          left_arg     <= 64'h3ff0000000000000;
          right_arg    <= {~gate_ram[head_idx][63], gate_ram[head_idx][62:0]};
          launch_add   <= 1;
          resume_state <= STATE_BLEND_INIT;
          state        <= STATE_WAIT_ADD;
        end
        STATE_BLEND_INIT: begin
          factor <= acc;
          state  <= STATE_BLEND_PREVIOUS;
        end
        STATE_BLEND_PREVIOUS: begin
          left_arg     <= weights_ram[{head_idx, row_idx}];
          right_arg    <= factor;
          launch_mul   <= 1;
          resume_state <= STATE_BLEND_CONTENT;
          state        <= STATE_WAIT_MUL;
        end
        STATE_BLEND_CONTENT: begin
          left_arg     <= scalar;
          right_arg    <= score_ram[row_idx];
          launch_mul   <= 1;
          resume_state <= STATE_BLEND_NEXT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_BLEND_NEXT: begin
          blend_ram[row_idx] <= acc;
          acc                <= 64'h0000000000000000;
          total              <= 64'h0000000000000000;
          if (row_idx == last_n) begin
            row_idx <= 0;
            state   <= STATE_SHIFT_MAC;
          end else begin
            row_idx <= row_idx + 1;
            state   <= STATE_BLEND_PREVIOUS;
          end
        end
        STATE_SHIFT_MAC: begin
          left_arg     <= blend_ram[col_idx];
          right_arg    <= shift_ram[{head_idx, (row_idx-col_idx)}];
          launch_mul   <= 1;
          resume_state <= STATE_SHIFT_NEXT;
          state        <= STATE_WAIT_MUL;
          accumulate   <= 1;
        end
        STATE_SHIFT_NEXT: begin
          if (col_idx == row_idx) begin
            col_idx <= 0;
            state   <= STATE_SHARPEN;
          end else begin
            col_idx <= col_idx + 1;
            state   <= STATE_SHIFT_MAC;
          end
        end
        STATE_SHARPEN: begin
          // For positive bases, x**gamma = exp(gamma * log(x)).
          if (acc[62:0] == 0 || gamma_ram[head_idx] == 64'h3ff0000000000000) begin
            state <= STATE_SUM_WEIGHTS;
          end else begin
            if (gamma_ram[head_idx] == 64'h4000000000000000) begin
              left_arg     <= acc;
              right_arg    <= acc;
              launch_mul   <= 1;
              resume_state <= STATE_SUM_WEIGHTS;
              state        <= STATE_WAIT_MUL;
            end else begin
              if (acc[63]) begin
                acc   <= 64'h0000000000000000;
                state <= STATE_SUM_WEIGHTS;
              end else begin
                log_offset <= 64'h0000000000000000;
                state      <= STATE_NORMALIZE_LOG;
              end
            end
          end
        end
        STATE_NORMALIZE_LOG: begin
          // A non-finite intermediate cannot be normalized by repeated scaling.
          if (acc[62:52] == 11'h7ff) begin
            acc   <= 64'h0000000000000000;
            state <= STATE_SUM_WEIGHTS;
          end else begin
            // Reduce to [1,2), then use log(x) = 2 atanh((x-1)/(x+1)).
            if (acc[62:0] < 63'h3ff0000000000000) begin
              left_arg     <= acc;
              right_arg    <= 64'h4000000000000000;
              launch_mul   <= 1;
              resume_state <= STATE_LOG_DOWN;
              state        <= STATE_WAIT_MUL;
            end else begin
              if (acc[62:0] >= 63'h4000000000000000) begin
                left_arg     <= acc;
                right_arg    <= 64'h3fe0000000000000;
                launch_mul   <= 1;
                resume_state <= STATE_LOG_UP;
                state        <= STATE_WAIT_MUL;
              end else begin
                scalar       <= acc;
                left_arg     <= acc;
                right_arg    <= 64'h3ff0000000000000;
                launch_add   <= 1;
                resume_state <= STATE_LOG_DIVISOR;
                state        <= STATE_WAIT_ADD;
              end
            end
          end
        end
        STATE_LOG_DOWN: begin
          scalar       <= acc;
          left_arg     <= log_offset;
          right_arg    <= 64'hbfe62e42fefa39ef;
          launch_add   <= 1;
          resume_state <= STATE_ADJUST_LOG;
          state        <= STATE_WAIT_ADD;
        end
        STATE_LOG_UP: begin
          scalar       <= acc;
          left_arg     <= log_offset;
          right_arg    <= 64'h3fe62e42fefa39ef;
          launch_add   <= 1;
          resume_state <= STATE_ADJUST_LOG;
          state        <= STATE_WAIT_ADD;
        end
        STATE_ADJUST_LOG: begin
          log_offset <= acc;
          acc        <= scalar;
          state      <= STATE_NORMALIZE_LOG;
        end
        STATE_LOG_DIVISOR: begin
          factor    <= acc;
          after_inv <= STATE_LOG_NUMERATOR;
          state     <= STATE_INV_INIT;
        end
        STATE_LOG_NUMERATOR: begin
          factor       <= acc;
          left_arg     <= scalar;
          right_arg    <= 64'hbff0000000000000;
          launch_add   <= 1;
          resume_state <= STATE_LOG_DIVIDE;
          state        <= STATE_WAIT_ADD;
        end
        STATE_LOG_DIVIDE: begin
          left_arg     <= acc;
          right_arg    <= factor;
          launch_mul   <= 1;
          resume_state <= STATE_LOG_SQUARED;
          state        <= STATE_WAIT_MUL;
        end
        STATE_LOG_SQUARED: begin
          log_ratio    <= acc;
          left_arg     <= acc;
          right_arg    <= acc;
          launch_mul   <= 1;
          resume_state <= STATE_LOG_PREPARE;
          state        <= STATE_WAIT_MUL;
        end
        STATE_LOG_PREPARE: begin
          log_square <= acc;
          acc        <= 64'h3fad41d41d41d41d;
          power_idx  <= 16;
          state      <= STATE_LOG_HORNER;
        end
        STATE_LOG_HORNER: begin
          left_arg     <= acc;
          right_arg    <= log_square;
          launch_mul   <= 1;
          resume_state <= STATE_LOG_COEFFICIENT;
          state        <= STATE_WAIT_MUL;
        end
        STATE_LOG_COEFFICIENT: begin
          left_arg <= acc;
          case (power_idx)
            16:      right_arg <= 64'h3faf07c1f07c1f08;
            15:      right_arg <= 64'h3fb0842108421084;
            14:      right_arg <= 64'h3fb1a7b9611a7b96;
            13:      right_arg <= 64'h3fb2f684bda12f68;
            12:      right_arg <= 64'h3fb47ae147ae147b;
            11:      right_arg <= 64'h3fb642c8590b2164;
            10:      right_arg <= 64'h3fb8618618618618;
            9:       right_arg <= 64'h3fbaf286bca1af28;
            8:       right_arg <= 64'h3fbe1e1e1e1e1e1e;
            7:       right_arg <= 64'h3fc1111111111111;
            6:       right_arg <= 64'h3fc3b13b13b13b14;
            5:       right_arg <= 64'h3fc745d1745d1746;
            4:       right_arg <= 64'h3fcc71c71c71c71c;
            3:       right_arg <= 64'h3fd2492492492492;
            2:       right_arg <= 64'h3fd999999999999a;
            1:       right_arg <= 64'h3fe5555555555555;
            0:       right_arg <= 64'h4000000000000000;
            default: right_arg <= 64'h4000000000000000;
          endcase
          launch_add <= 1;
          state      <= STATE_WAIT_ADD;
          if (power_idx == 0) begin
            resume_state <= STATE_LOG_TERM;
          end else begin
            power_idx    <= power_idx - 1;
            resume_state <= STATE_LOG_HORNER;
          end
        end
        STATE_LOG_TERM: begin
          left_arg     <= acc;
          right_arg    <= log_ratio;
          launch_mul   <= 1;
          resume_state <= STATE_LOG_RESTORE;
          state        <= STATE_WAIT_MUL;
        end
        STATE_LOG_RESTORE: begin
          left_arg     <= acc;
          right_arg    <= log_offset;
          launch_add   <= 1;
          resume_state <= STATE_LOG_POWER;
          state        <= STATE_WAIT_ADD;
        end
        STATE_LOG_POWER: begin
          left_arg     <= acc;
          right_arg    <= gamma_ram[head_idx];
          launch_mul   <= 1;
          resume_state <= STATE_POWER_EXP;
          state        <= STATE_WAIT_MUL;
        end
        STATE_POWER_EXP: begin
          after_exp <= STATE_SUM_WEIGHTS;
          state     <= STATE_EXP_INIT;
        end
        STATE_SUM_WEIGHTS: begin
          weight_ram[row_idx] <= acc;
          left_arg            <= total;
          right_arg           <= acc;
          launch_add          <= 1;
          resume_state        <= STATE_NEXT_WEIGHT;
          state               <= STATE_WAIT_ADD;
        end
        STATE_NEXT_WEIGHT: begin
          total <= acc;
          acc   <= 64'h0000000000000000;
          if (row_idx == last_n) begin
            row_idx <= 0;
            state   <= STATE_NORMALIZE_WEIGHTS;
          end else begin
            row_idx <= row_idx + 1;
            state   <= STATE_SHIFT_MAC;
          end
        end
        STATE_NORMALIZE_WEIGHTS: begin
          if (total[62:0] == 0) begin
            scalar <= 64'h0000000000000000;
            state  <= STATE_SCALE_WEIGHT;
          end else begin
            factor    <= total;
            after_inv <= STATE_SAVE_GAIN;
            state     <= STATE_INV_INIT;
          end
        end
        STATE_SAVE_GAIN: begin
          scalar <= acc;
          state  <= STATE_SCALE_WEIGHT;
        end
        STATE_SCALE_WEIGHT: begin
          left_arg     <= scalar;
          right_arg    <= weight_ram[row_idx];
          launch_mul   <= 1;
          resume_state <= STATE_PUBLISH;
          state        <= STATE_WAIT_MUL;
        end
        STATE_PUBLISH: begin
          w_out_j_enable <= 1;
          if (row_idx == 0) begin
            w_out_i_enable <= 1;
          end
          w_out <= acc;
          if (row_idx == last_n) begin
            row_idx <= 0;
            if (head_idx == last_r) begin
              ready <= 1;
              state <= STATE_IDLE;
            end else begin
              head_idx <= head_idx + 1;
              state    <= STATE_BEGIN_HEAD;
            end
          end else begin
            row_idx <= row_idx + 1;
            if (gamma_ram[head_idx][62:0] == 0) begin
              state <= STATE_UNIFORM;
            end else begin
              state <= STATE_SCALE_WEIGHT;
            end
          end
        end
        STATE_INV_INIT: begin
          // Scale denominator and reciprocal seed together. Six Newton steps.
          reciprocal <= 64'h3ff0000000000000;
          power_idx  <= 0;
          state      <= STATE_INV_NORMALIZE;
        end
        STATE_INV_NORMALIZE: begin
          if (factor[62:52] == 11'h7ff || factor[62:0] == 0) begin
            acc   <= 64'h0000000000000000;
            state <= after_inv;
          end else begin
            if (factor[62:0] < 63'h3ff0000000000000) begin
              left_arg     <= factor;
              right_arg    <= 64'h4000000000000000;
              launch_mul   <= 1;
              resume_state <= STATE_INV_DOUBLE;
              state        <= STATE_WAIT_MUL;
            end else begin
              if (factor[62:0] >= 63'h4000000000000000) begin
                left_arg     <= factor;
                right_arg    <= 64'h3fe0000000000000;
                launch_mul   <= 1;
                resume_state <= STATE_INV_HALF;
                state        <= STATE_WAIT_MUL;
              end else begin
                reduced    <= reciprocal;
                reciprocal <= 64'h3fe0000000000000;
                state      <= STATE_REFINE;
              end
            end
          end
        end
        STATE_INV_DOUBLE: begin
          factor       <= acc;
          left_arg     <= reciprocal;
          right_arg    <= 64'h4000000000000000;
          launch_mul   <= 1;
          resume_state <= STATE_INV_ADJUST;
          state        <= STATE_WAIT_MUL;
        end
        STATE_INV_HALF: begin
          factor       <= acc;
          left_arg     <= reciprocal;
          right_arg    <= 64'h3fe0000000000000;
          launch_mul   <= 1;
          resume_state <= STATE_INV_ADJUST;
          state        <= STATE_WAIT_MUL;
        end
        STATE_INV_ADJUST: begin
          reciprocal <= acc;
          state      <= STATE_INV_NORMALIZE;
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
            left_arg     <= acc;
            right_arg    <= reduced;
            launch_mul   <= 1;
            resume_state <= STATE_INV_RETURN;
            state        <= STATE_WAIT_MUL;
          end else begin
            reciprocal <= acc;
            power_idx  <= power_idx + 1;
            state      <= STATE_REFINE;
          end
        end
        STATE_INV_RETURN: begin
          state <= after_inv;
        end
        STATE_EXP_INIT: begin
          if (acc[62:0] == 0) begin
            acc   <= 64'h3ff0000000000000;
            state <= after_exp;
          end else begin
            left_arg     <= acc;
            right_arg    <= 64'h3f50000000000000;
            launch_mul   <= 1;
            resume_state <= STATE_REDUCE_ARG;
            state        <= STATE_WAIT_MUL;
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
            state <= after_exp;
          end else begin
            power_idx <= power_idx - 1;
            state     <= STATE_SQUARE_EXP;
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
