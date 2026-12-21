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

module accelerator_output_vector #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input P_IN_I_ENABLE,
  input P_IN_Y_ENABLE,
  input P_IN_K_ENABLE,

  output wire P_OUT_I_ENABLE,
  output wire P_OUT_Y_ENABLE,
  output wire P_OUT_K_ENABLE,

  input R_IN_I_ENABLE,
  input R_IN_K_ENABLE,

  output wire R_OUT_I_ENABLE,
  output wire R_OUT_K_ENABLE,

  input Q_IN_Y_ENABLE,
  input Q_IN_L_ENABLE,

  output wire Q_OUT_Y_ENABLE,
  output wire Q_OUT_L_ENABLE,

  input H_IN_ENABLE,

  output wire H_OUT_ENABLE,

  output reg Y_OUT_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_Y_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,
  input [CONTROL_SIZE-1:0] SIZE_R_IN,

  input [DATA_SIZE-1:0] P_IN,
  input [DATA_SIZE-1:0] R_IN,

  input [DATA_SIZE-1:0] Q_IN,
  input [DATA_SIZE-1:0] H_IN,

  output reg [DATA_SIZE-1:0] Y_OUT
);

  // Y[y] = Q[y,:] * H + sum_i P[i,y,:] * R[i,:].
  typedef enum logic [3:0] {
    IDLE, LOAD_INPUTS, DIRECT_MAC, NEXT_DIRECT, READ_MAC,
    NEXT_READ, PUBLISH, WAIT_MUL, WAIT_ADD
  } state_t;
  state_t state, resume_state;
  reg [3:0] active;
  reg [1:0] last_l;
  reg [1:0] last_r;
  reg [1:0] last_w;
  reg [1:0] last_y;
  reg [1:0] load_p0;
  reg [1:0] load_p1;
  reg [1:0] load_p2;
  reg [1:0] load_q0;
  reg [1:0] load_q1;
  reg [1:0] load_reads0;
  reg [1:0] load_reads1;
  reg [1:0] load_hidden0;
  reg [1:0] head_idx, row_idx, col_idx, key_idx;
  reg [63:0] hidden_ram [0:3];
  reg [63:0] q_ram [0:15];
  reg [63:0] reads_ram [0:15];
  reg [63:0] p_ram [0:63];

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
  assign P_OUT_I_ENABLE = (load_p1 == 0 && load_p2 == 0 ? active[0] : 0);
  assign P_OUT_Y_ENABLE = (load_p2 == 0 ? active[0] : 0);
  assign P_OUT_K_ENABLE = active[0];
  assign Q_OUT_Y_ENABLE = (load_q1 == 0 ? active[1] : 0);
  assign Q_OUT_L_ENABLE = active[1];
  assign R_OUT_I_ENABLE = (load_reads1 == 0 ? active[2] : 0);
  assign R_OUT_K_ENABLE = active[2];
  assign H_OUT_ENABLE = active[3];

  always @(posedge CLK) begin
    if (active[0] && P_IN_K_ENABLE && (load_p1 != 0 || load_p2 != 0 || P_IN_I_ENABLE) && (load_p2 != 0 || P_IN_Y_ENABLE)) begin
      p_ram[{load_p0, load_p1, load_p2}] <= P_IN;
    end
    if (active[1] && Q_IN_L_ENABLE && (load_q1 != 0 || Q_IN_Y_ENABLE)) begin
      q_ram[{load_q0, load_q1}] <= Q_IN;
    end
    if (active[2] && R_IN_K_ENABLE && (load_reads1 != 0 || R_IN_I_ENABLE)) begin
      reads_ram[{load_reads0, load_reads1}] <= R_IN;
    end
    if (active[3] && H_IN_ENABLE) begin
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
      Y_OUT_ENABLE <= 0;
      Y_OUT <= 64'h0000000000000000;
    end else begin
      READY <= 0;
      launch_mul <= 0;
      launch_add <= 0;
      Y_OUT_ENABLE <= 0;
      case (state)
        IDLE: begin
          if (START) begin
            last_l <= 2'(SIZE_L_IN - 4'd1);
            last_r <= 2'(SIZE_R_IN - 4'd1);
            last_w <= 2'(SIZE_W_IN - 4'd1);
            last_y <= 2'(SIZE_Y_IN - 4'd1);
            active <= 4'b1111;
            load_p0 <= 0;
            load_p1 <= 0;
            load_p2 <= 0;
            load_q0 <= 0;
            load_q1 <= 0;
            load_reads0 <= 0;
            load_reads1 <= 0;
            load_hidden0 <= 0;
            head_idx <= 0;
            row_idx <= 0;
            col_idx <= 0;
            key_idx <= 0;
            acc <= 64'h0000000000000000;
            state <= LOAD_INPUTS;
          end
        end
        LOAD_INPUTS: begin
          if (active[0] && P_IN_K_ENABLE && (load_p1 != 0 || load_p2 != 0 || P_IN_I_ENABLE) && (load_p2 != 0 || P_IN_Y_ENABLE)) begin
            if (load_p2 == last_w) begin
              load_p2 <= 0;
              if (load_p1 == last_y) begin
                load_p1 <= 0;
                if (load_p0 == last_r) begin
                  load_p0 <= 0;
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
          if (active[1] && Q_IN_L_ENABLE && (load_q1 != 0 || Q_IN_Y_ENABLE)) begin
            if (load_q1 == last_l) begin
              load_q1 <= 0;
              if (load_q0 == last_y) begin
                load_q0 <= 0;
                active[1] <= 0;
              end else begin
                load_q0 <= load_q0 + 1;
              end
            end else begin
              load_q1 <= load_q1 + 1;
            end
          end
          if (active[2] && R_IN_K_ENABLE && (load_reads1 != 0 || R_IN_I_ENABLE)) begin
            if (load_reads1 == last_w) begin
              load_reads1 <= 0;
              if (load_reads0 == last_r) begin
                load_reads0 <= 0;
                active[2] <= 0;
              end else begin
                load_reads0 <= load_reads0 + 1;
              end
            end else begin
              load_reads1 <= load_reads1 + 1;
            end
          end
          if (active[3] && H_IN_ENABLE) begin
            if (load_hidden0 == last_l) begin
              load_hidden0 <= 0;
              active[3] <= 0;
            end else begin
              load_hidden0 <= load_hidden0 + 1;
            end
          end
          if (active == 0) begin
            state <= DIRECT_MAC;
          end
        end
        DIRECT_MAC: begin
          left_arg <= q_ram[{row_idx, col_idx}];
          right_arg <= hidden_ram[col_idx];
          launch_mul <= 1;
          resume_state <= NEXT_DIRECT;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        NEXT_DIRECT: begin
          if (col_idx == last_l) begin
            col_idx <= 0;
            state <= READ_MAC;
          end else begin
            col_idx <= col_idx + 1;
            state <= DIRECT_MAC;
          end
        end
        READ_MAC: begin
          left_arg <= p_ram[{head_idx, row_idx, key_idx}];
          right_arg <= reads_ram[{head_idx, key_idx}];
          launch_mul <= 1;
          resume_state <= NEXT_READ;
          state <= WAIT_MUL;
          accumulate <= 1;
        end
        NEXT_READ: begin
          if (key_idx == last_w) begin
            key_idx <= 0;
            if (head_idx == last_r) begin
              head_idx <= 0;
              state <= PUBLISH;
            end else begin
              head_idx <= head_idx + 1;
              state <= READ_MAC;
            end
          end else begin
            key_idx <= key_idx + 1;
            state <= READ_MAC;
          end
        end
        PUBLISH: begin
          acc <= 64'h0000000000000000;
          Y_OUT <= acc;
          Y_OUT_ENABLE <= 1;
          if (row_idx == last_y) begin
            READY <= 1;
            state <= IDLE;
          end else begin
            row_idx <= row_idx + 1;
            state <= DIRECT_MAC;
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
