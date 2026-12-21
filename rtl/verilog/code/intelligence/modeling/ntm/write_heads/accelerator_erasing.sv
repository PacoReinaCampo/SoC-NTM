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

module accelerator_erasing #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input M_IN_J_ENABLE,
  input M_IN_K_ENABLE,

  input W_IN_I_ENABLE,
  input W_IN_J_ENABLE,

  input E_IN_ENABLE,

  output wire W_OUT_I_ENABLE,
  output wire W_OUT_J_ENABLE,

  output wire E_OUT_ENABLE,

  output reg M_OUT_J_ENABLE,
  output reg M_OUT_K_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_N_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,

  input [DATA_SIZE-1:0] M_IN,
  input [DATA_SIZE-1:0] E_IN,
  input [DATA_SIZE-1:0] W_IN,

  output reg [DATA_SIZE-1:0] M_OUT
);

  // M[j,k] * (1 - sum_i W[i,j] * E[k]).
  typedef enum logic [3:0] {
    IDLE, LOAD_INPUTS, BEGIN_WORD, HEAD_MAC, NEXT_HEAD,
    APPLY_WORD, PUBLISH, WAIT_MUL, WAIT_ADD
  } state_t;
  state_t state, resume_state;
  reg [2:0] active;
  reg [1:0] last_n;
  reg [1:0] last_r;
  reg [1:0] last_w;
  reg [1:0] load_memory0;
  reg [1:0] load_memory1;
  reg [1:0] load_weights0;
  reg [1:0] load_weights1;
  reg [1:0] load_update0;
  reg [1:0] head_idx, row_idx, key_idx;
  reg [63:0] update_ram [0:3];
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
  assign W_OUT_I_ENABLE = (load_weights1 == 0 ? active[1] : 0);
  assign W_OUT_J_ENABLE = active[1];
  assign E_OUT_ENABLE = active[2];

  always @(posedge CLK) begin
    if (active[0] && M_IN_K_ENABLE && (load_memory1 != 0 || M_IN_J_ENABLE)) begin
      memory_ram[{load_memory0, load_memory1}] <= M_IN;
    end
    if (active[1] && W_IN_J_ENABLE && (load_weights1 != 0 || W_IN_I_ENABLE)) begin
      weights_ram[{load_weights0, load_weights1}] <= W_IN;
    end
    if (active[2] && E_IN_ENABLE) begin
      update_ram[load_update0] <= E_IN;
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
      M_OUT_J_ENABLE <= 0;
      M_OUT_K_ENABLE <= 0;
      M_OUT <= 64'h0000000000000000;
    end else begin
      READY <= 0;
      launch_mul <= 0;
      launch_add <= 0;
      M_OUT_J_ENABLE <= 0;
      M_OUT_K_ENABLE <= 0;
      case (state)
        IDLE: begin
          if (START) begin
            last_n <= 2'(SIZE_N_IN - 4'd1);
            last_r <= 2'(SIZE_R_IN - 4'd1);
            last_w <= 2'(SIZE_W_IN - 4'd1);
            active <= 3'b111;
            load_memory0 <= 0;
            load_memory1 <= 0;
            load_weights0 <= 0;
            load_weights1 <= 0;
            load_update0 <= 0;
            head_idx <= 0;
            row_idx <= 0;
            key_idx <= 0;
            acc <= 64'h0000000000000000;
            state <= LOAD_INPUTS;
          end
        end
        LOAD_INPUTS: begin
          if (active[0] && M_IN_K_ENABLE && (load_memory1 != 0 || M_IN_J_ENABLE)) begin
            if (load_memory1 == last_w) begin
              load_memory1 <= 0;
              if (load_memory0 == last_n) begin
                load_memory0 <= 0;
                active[0] <= 0;
              end else begin
                load_memory0 <= load_memory0 + 1;
              end
            end else begin
              load_memory1 <= load_memory1 + 1;
            end
          end
          if (active[1] && W_IN_J_ENABLE && (load_weights1 != 0 || W_IN_I_ENABLE)) begin
            if (load_weights1 == last_n) begin
              load_weights1 <= 0;
              if (load_weights0 == last_r) begin
                load_weights0 <= 0;
                active[1] <= 0;
              end else begin
                load_weights0 <= load_weights0 + 1;
              end
            end else begin
              load_weights1 <= load_weights1 + 1;
            end
          end
          if (active[2] && E_IN_ENABLE) begin
            if (load_update0 == last_w) begin
              load_update0 <= 0;
              active[2] <= 0;
            end else begin
              load_update0 <= load_update0 + 1;
            end
          end
          if (active == 0) begin
            state <= BEGIN_WORD;
          end
        end
        BEGIN_WORD: begin
          acc <= 64'h3ff0000000000000;
          state <= HEAD_MAC;
        end
        HEAD_MAC: begin
          left_arg <= {~weights_ram[{head_idx, row_idx}][63], weights_ram[{head_idx, row_idx}][62:0]};
          right_arg <= update_ram[key_idx];
          launch_mul <= 1;
          resume_state <= NEXT_HEAD;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        NEXT_HEAD: begin
          if (head_idx == last_r) begin
            head_idx <= 0;
            state <= APPLY_WORD;
          end else begin
            head_idx <= head_idx + 1;
            state <= HEAD_MAC;
          end
        end
        APPLY_WORD: begin
          left_arg <= memory_ram[{row_idx, key_idx}];
          right_arg <= acc;
          launch_mul <= 1;
          resume_state <= PUBLISH;
          state <= WAIT_MUL;
        end
        PUBLISH: begin
          M_OUT <= acc;
          M_OUT_K_ENABLE <= 1;
          if (key_idx == 0) begin
            M_OUT_J_ENABLE <= 1;
          end
          if (key_idx == last_w) begin
            key_idx <= 0;
            if (row_idx == last_n) begin
              READY <= 1;
              state <= IDLE;
            end else begin
              row_idx <= row_idx + 1;
              state <= BEGIN_WORD;
            end
          end else begin
            key_idx <= key_idx + 1;
            state <= BEGIN_WORD;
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
