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
module model_top #(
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
  output reg w_out_l_enable,
  output reg w_out_x_enable,

  // Transfer strobes for the K input.
  input k_in_i_enable,
  input k_in_l_enable,
  input k_in_k_enable,

  // Transfer strobes for the K output.
  output reg k_out_i_enable,
  output reg k_out_l_enable,
  output reg k_out_k_enable,

  // Transfer strobes for the U input.
  input u_in_l_enable,
  input u_in_p_enable,

  // Transfer strobes for the U output.
  output reg u_out_l_enable,
  output reg u_out_p_enable,

  // Transfer strobes for the V input.
  input v_in_l_enable,
  input v_in_s_enable,

  // Transfer strobes for the V output.
  output reg v_out_l_enable,
  output reg v_out_s_enable,

  // Transfer strobes for the D input.
  input d_in_i_enable,
  input d_in_l_enable,
  input d_in_m_enable,

  // Transfer strobes for the D output.
  output reg d_out_i_enable,
  output reg d_out_l_enable,
  output reg d_out_m_enable,

  // Transfer strobes for the B input.
  input b_in_enable,

  // Transfer strobes for the B output.
  output reg b_out_enable,

  // Transfer strobes for the X input.
  input x_in_enable,

  // Transfer strobes for the X output.
  output reg x_out_enable,

  // Transfer strobes for the P input.
  input p_in_i_enable,
  input p_in_y_enable,
  input p_in_k_enable,

  // Transfer strobes for the P output.
  output reg p_out_i_enable,
  output reg p_out_y_enable,
  output reg p_out_k_enable,

  // Transfer strobes for the Q input.
  input q_in_y_enable,
  input q_in_l_enable,

  // Transfer strobes for the Q output.
  output reg q_out_y_enable,
  output reg q_out_l_enable,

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

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_ntm_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // W_IN [L,X],  X_IN [X]
  // K_IN [R,L,W]
  // D_IN [R,L,M]
  // V_IN [L,S]
  // U_IN [L,L]
  // B_IN [L]

  // P_IN [R,Y,W]
  // Q_IN [Y,L]

  // Outputs:
  // Y_OUT [Y]

  // Each input channel requests a sample, waits for its enables and advances independently.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [1:0] {
    STATE_IDLE,
    STATE_INPUT,
    STATE_REQUEST
  } input_fsm_t;

  // Legal phases of the controller y output sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_Y_OUT,
    STATE_CLEAN_Y_OUT_Y,
    STATE_OUTPUT_Y_OUT_Y
  } controller_y_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Size
  // Dimension limits for the top.
  wire [CONTROL_SIZE-1:0] size_m_in;
  wire [CONTROL_SIZE-1:0] size_s_in;

  // Finite State Machine
  input_fsm_t controller_w_in_fsm_int = STATE_IDLE;
  input_fsm_t controller_k_in_fsm_int = STATE_IDLE;
  input_fsm_t controller_u_in_fsm_int = STATE_IDLE;
  input_fsm_t controller_v_in_fsm_int = STATE_IDLE;
  input_fsm_t controller_d_in_fsm_int = STATE_IDLE;
  input_fsm_t controller_b_in_fsm_int = STATE_IDLE;

  // Current phase of the controller x in.
  input_fsm_t controller_x_in_fsm_int = STATE_IDLE;

  // Current phase of the controller p in.
  input_fsm_t controller_p_in_fsm_int = STATE_IDLE;
  input_fsm_t controller_q_in_fsm_int = STATE_IDLE;

  // Current phase of the controller y output.
  controller_y_out_fsm_t controller_y_out_fsm_int = STATE_STARTER_Y_OUT;

  // Local storage for computing.
  reg computing;

  // Buffer
  // Buffer the matrix W input for the current operation.
  matrix_buffer_t matrix_w_in_int;
  tensor_buffer_t tensor_k_in_int;
  matrix_buffer_t matrix_u_in_int;
  ntm_v_buffer_t  matrix_v_in_int;
  ntm_d_buffer_t  tensor_d_in_int;
  vector_buffer_t vector_b_in_int;

  // Buffer the vector X input for the current operation.
  vector_buffer_t vector_x_in_int;

  // Buffer the tensor P input for the current operation.
  tensor_buffer_t tensor_p_in_int;
  matrix_buffer_t matrix_q_in_int;

  // Buffer the vector Y output for the current operation.
  vector_buffer_t vector_y_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_l_w_in_loop;
  reg [CONTROL_SIZE-1:0] index_x_w_in_loop;

  // Position counters for i k input loop.
  reg [CONTROL_SIZE-1:0] index_i_k_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_k_in_loop;
  reg [CONTROL_SIZE-1:0] index_k_k_in_loop;

  // Position counters for l u input loop.
  reg [CONTROL_SIZE-1:0] index_l_u_in_loop;
  reg [CONTROL_SIZE-1:0] index_p_u_in_loop;

  // Position counters for l v input loop.
  reg [CONTROL_SIZE-1:0] index_l_v_in_loop;
  reg [CONTROL_SIZE-1:0] index_s_v_in_loop;

  // Position counters for i d input loop.
  reg [CONTROL_SIZE-1:0] index_i_d_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_d_in_loop;
  reg [CONTROL_SIZE-1:0] index_m_d_in_loop;

  // Position counters for l b input loop.
  reg [CONTROL_SIZE-1:0] index_l_b_in_loop;

  // Position counters for x x input loop.
  reg [CONTROL_SIZE-1:0] index_x_x_in_loop;

  // Position counters for i p input loop.
  reg [CONTROL_SIZE-1:0] index_i_p_in_loop;
  reg [CONTROL_SIZE-1:0] index_y_p_in_loop;
  reg [CONTROL_SIZE-1:0] index_k_p_in_loop;

  // Position counters for y q input loop.
  reg [CONTROL_SIZE-1:0] index_y_q_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_q_in_loop;

  // Position counters for y y output loop.
  reg [CONTROL_SIZE-1:0] index_y_y_out_loop;

  // Enable transfers on the data w in path.
  reg data_w_in_enable_int;
  reg data_k_in_enable_int;
  reg data_u_in_enable_int;
  reg data_v_in_enable_int;
  reg data_d_in_enable_int;
  reg data_b_in_enable_int;

  // Enable transfers on the data x in path.
  reg data_x_in_enable_int;

  // Enable transfers on the data p in path.
  reg data_p_in_enable_int;
  reg data_q_in_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // SIZE
  // ARITHMETIC M: [RHO] = N + W + 3
  assign size_m_in = size_n_in + size_w_in + (CONTROL_SIZE)'(3);

  // ARITHMETIC S: [XI] = 2·W
  assign size_s_in = size_w_in + size_w_in;

  // W_IN [L,X], X varies fastest
  initial begin : p_check_step_count
    if (SIZE_T < 2 || SIZE_T > 65535) $fatal(1, "SIZE_T must be in 2..65535");
  end

  // Sequence the w input state machine.
  always @(posedge clk or negedge rst) begin : p_w_in_fsm
    if (rst == 1'b0) begin
      controller_w_in_fsm_int <= STATE_IDLE;
      w_out_x_enable          <= 1'b0;
      w_out_l_enable          <= 1'b0;
      data_w_in_enable_int    <= 1'b0;
      index_x_w_in_loop       <= ZERO_CONTROL;
      index_l_w_in_loop       <= ZERO_CONTROL;
    end else begin
      w_out_x_enable <= 1'b0;
      w_out_l_enable <= 1'b0;

      case (controller_w_in_fsm_int)
        STATE_IDLE: begin
          if (start == 1'b1) begin
            index_x_w_in_loop       <= ZERO_CONTROL;
            index_l_w_in_loop       <= ZERO_CONTROL;
            w_out_x_enable          <= 1'b1;
            w_out_l_enable          <= 1'b1;
            data_w_in_enable_int    <= 1'b0;
            controller_w_in_fsm_int <= STATE_INPUT;
          end
        end

        STATE_INPUT: begin
          if ((w_in_l_enable == 1'b1 || index_x_w_in_loop != ZERO_CONTROL) && (w_in_x_enable == 1'b1)) begin
            matrix_w_in_int[matrix_index(index_l_w_in_loop, index_x_w_in_loop)] <= w_in;
            controller_w_in_fsm_int                                             <= STATE_REQUEST;
          end
        end

        STATE_REQUEST: begin
          if (index_x_w_in_loop < size_x_in - ONE_CONTROL) begin
            index_x_w_in_loop       <= index_x_w_in_loop + ONE_CONTROL;
            w_out_x_enable          <= 1'b1;
            controller_w_in_fsm_int <= STATE_INPUT;
          end else if (index_l_w_in_loop < size_l_in - ONE_CONTROL) begin
            index_l_w_in_loop       <= index_l_w_in_loop + ONE_CONTROL;
            index_x_w_in_loop       <= ZERO_CONTROL;
            w_out_l_enable          <= 1'b1;
            w_out_x_enable          <= 1'b1;
            controller_w_in_fsm_int <= STATE_INPUT;
          end else begin
            data_w_in_enable_int    <= 1'b1;
            controller_w_in_fsm_int <= STATE_IDLE;
          end
        end
        default: controller_w_in_fsm_int <= STATE_IDLE;
      endcase
    end
  end

  // K_IN [I,L,K]
  // Sequence the k input state machine.
  always @(posedge clk or negedge rst) begin : p_k_in_fsm
    if (rst == 1'b0) begin
      controller_k_in_fsm_int <= STATE_IDLE;
      k_out_i_enable          <= 1'b0;
      k_out_l_enable          <= 1'b0;
      k_out_k_enable          <= 1'b0;
      data_k_in_enable_int    <= 1'b0;
      index_i_k_in_loop       <= ZERO_CONTROL;
      index_l_k_in_loop       <= ZERO_CONTROL;
      index_k_k_in_loop       <= ZERO_CONTROL;
    end else begin
      k_out_i_enable <= 1'b0;
      k_out_l_enable <= 1'b0;
      k_out_k_enable <= 1'b0;

      case (controller_k_in_fsm_int)
        STATE_IDLE: begin
          if (start == 1'b1) begin
            index_i_k_in_loop       <= ZERO_CONTROL;
            index_l_k_in_loop       <= ZERO_CONTROL;
            index_k_k_in_loop       <= ZERO_CONTROL;
            k_out_i_enable          <= 1'b1;
            k_out_l_enable          <= 1'b1;
            k_out_k_enable          <= 1'b1;
            data_k_in_enable_int    <= 1'b0;
            controller_k_in_fsm_int <= STATE_INPUT;
          end
        end

        STATE_INPUT: begin
          if ((k_in_i_enable == 1'b1 || index_l_k_in_loop != ZERO_CONTROL || index_k_k_in_loop != ZERO_CONTROL) &&
              (k_in_l_enable == 1'b1 || index_k_k_in_loop != ZERO_CONTROL) && (k_in_k_enable == 1'b1)) begin
            tensor_k_in_int[tensor_index(index_i_k_in_loop, index_l_k_in_loop, index_k_k_in_loop)] <= k_in;
            controller_k_in_fsm_int                                                                <= STATE_REQUEST;
          end
        end

        STATE_REQUEST: begin
          if (index_k_k_in_loop < size_w_in - ONE_CONTROL) begin
            index_k_k_in_loop       <= index_k_k_in_loop + ONE_CONTROL;
            k_out_k_enable          <= 1'b1;
            controller_k_in_fsm_int <= STATE_INPUT;
          end else if (index_l_k_in_loop < size_l_in - ONE_CONTROL) begin
            index_l_k_in_loop       <= index_l_k_in_loop + ONE_CONTROL;
            index_k_k_in_loop       <= ZERO_CONTROL;
            k_out_l_enable          <= 1'b1;
            k_out_k_enable          <= 1'b1;
            controller_k_in_fsm_int <= STATE_INPUT;
          end else if (index_i_k_in_loop < size_r_in - ONE_CONTROL) begin
            index_i_k_in_loop       <= index_i_k_in_loop + ONE_CONTROL;
            index_l_k_in_loop       <= ZERO_CONTROL;
            index_k_k_in_loop       <= ZERO_CONTROL;
            k_out_i_enable          <= 1'b1;
            k_out_l_enable          <= 1'b1;
            k_out_k_enable          <= 1'b1;
            controller_k_in_fsm_int <= STATE_INPUT;
          end else begin
            data_k_in_enable_int    <= 1'b1;
            controller_k_in_fsm_int <= STATE_IDLE;
          end
        end
        default: controller_k_in_fsm_int <= STATE_IDLE;
      endcase
    end
  end

  // U_IN [L,P]
  // Sequence the u input state machine.
  always @(posedge clk or negedge rst) begin : p_u_in_fsm
    if (rst == 1'b0) begin
      controller_u_in_fsm_int <= STATE_IDLE;
      u_out_l_enable          <= 1'b0;
      u_out_p_enable          <= 1'b0;
      data_u_in_enable_int    <= 1'b0;
      index_l_u_in_loop       <= ZERO_CONTROL;
      index_p_u_in_loop       <= ZERO_CONTROL;
    end else begin
      u_out_l_enable <= 1'b0;
      u_out_p_enable <= 1'b0;

      case (controller_u_in_fsm_int)
        STATE_IDLE: begin
          if (start == 1'b1) begin
            index_l_u_in_loop       <= ZERO_CONTROL;
            index_p_u_in_loop       <= ZERO_CONTROL;
            u_out_l_enable          <= 1'b1;
            u_out_p_enable          <= 1'b1;
            data_u_in_enable_int    <= 1'b0;
            controller_u_in_fsm_int <= STATE_INPUT;
          end
        end

        STATE_INPUT: begin
          if ((u_in_l_enable == 1'b1 || index_p_u_in_loop != ZERO_CONTROL) && (u_in_p_enable == 1'b1)) begin
            matrix_u_in_int[matrix_index(index_l_u_in_loop, index_p_u_in_loop)] <= u_in;
            controller_u_in_fsm_int                                             <= STATE_REQUEST;
          end
        end

        STATE_REQUEST: begin
          if (index_p_u_in_loop < size_l_in - ONE_CONTROL) begin
            index_p_u_in_loop       <= index_p_u_in_loop + ONE_CONTROL;
            u_out_p_enable          <= 1'b1;
            controller_u_in_fsm_int <= STATE_INPUT;
          end else if (index_l_u_in_loop < size_l_in - ONE_CONTROL) begin
            index_l_u_in_loop       <= index_l_u_in_loop + ONE_CONTROL;
            index_p_u_in_loop       <= ZERO_CONTROL;
            u_out_l_enable          <= 1'b1;
            u_out_p_enable          <= 1'b1;
            controller_u_in_fsm_int <= STATE_INPUT;
          end else begin
            data_u_in_enable_int    <= 1'b1;
            controller_u_in_fsm_int <= STATE_IDLE;
          end
        end
        default: controller_u_in_fsm_int <= STATE_IDLE;
      endcase
    end
  end

  // V_IN [L,S]
  // Sequence the v input state machine.
  always @(posedge clk or negedge rst) begin : p_v_in_fsm
    if (rst == 1'b0) begin
      controller_v_in_fsm_int <= STATE_IDLE;
      v_out_l_enable          <= 1'b0;
      v_out_s_enable          <= 1'b0;
      data_v_in_enable_int    <= 1'b0;
      index_l_v_in_loop       <= ZERO_CONTROL;
      index_s_v_in_loop       <= ZERO_CONTROL;
    end else begin
      v_out_l_enable <= 1'b0;
      v_out_s_enable <= 1'b0;

      case (controller_v_in_fsm_int)
        STATE_IDLE: begin
          if (start == 1'b1) begin
            index_l_v_in_loop       <= ZERO_CONTROL;
            index_s_v_in_loop       <= ZERO_CONTROL;
            v_out_l_enable          <= 1'b1;
            v_out_s_enable          <= 1'b1;
            data_v_in_enable_int    <= 1'b0;
            controller_v_in_fsm_int <= STATE_INPUT;
          end
        end

        STATE_INPUT: begin
          if ((v_in_l_enable == 1'b1 || index_s_v_in_loop != ZERO_CONTROL) && (v_in_s_enable == 1'b1)) begin
            matrix_v_in_int[ntm_v_index(index_l_v_in_loop, index_s_v_in_loop)] <= v_in;
            controller_v_in_fsm_int                                            <= STATE_REQUEST;
          end
        end

        STATE_REQUEST: begin
          if (index_s_v_in_loop < size_s_in - ONE_CONTROL) begin
            index_s_v_in_loop       <= index_s_v_in_loop + ONE_CONTROL;
            v_out_s_enable          <= 1'b1;
            controller_v_in_fsm_int <= STATE_INPUT;
          end else if (index_l_v_in_loop < size_l_in - ONE_CONTROL) begin
            index_l_v_in_loop       <= index_l_v_in_loop + ONE_CONTROL;
            index_s_v_in_loop       <= ZERO_CONTROL;
            v_out_l_enable          <= 1'b1;
            v_out_s_enable          <= 1'b1;
            controller_v_in_fsm_int <= STATE_INPUT;
          end else begin
            data_v_in_enable_int    <= 1'b1;
            controller_v_in_fsm_int <= STATE_IDLE;
          end
        end
        default: controller_v_in_fsm_int <= STATE_IDLE;
      endcase
    end
  end

  // D_IN [I,L,M]
  // Sequence the d input state machine.
  always @(posedge clk or negedge rst) begin : p_d_in_fsm
    if (rst == 1'b0) begin
      controller_d_in_fsm_int <= STATE_IDLE;
      d_out_i_enable          <= 1'b0;
      d_out_l_enable          <= 1'b0;
      d_out_m_enable          <= 1'b0;
      data_d_in_enable_int    <= 1'b0;
      index_i_d_in_loop       <= ZERO_CONTROL;
      index_l_d_in_loop       <= ZERO_CONTROL;
      index_m_d_in_loop       <= ZERO_CONTROL;
    end else begin
      d_out_i_enable <= 1'b0;
      d_out_l_enable <= 1'b0;
      d_out_m_enable <= 1'b0;

      case (controller_d_in_fsm_int)
        STATE_IDLE: begin
          if (start == 1'b1) begin
            index_i_d_in_loop       <= ZERO_CONTROL;
            index_l_d_in_loop       <= ZERO_CONTROL;
            index_m_d_in_loop       <= ZERO_CONTROL;
            d_out_i_enable          <= 1'b1;
            d_out_l_enable          <= 1'b1;
            d_out_m_enable          <= 1'b1;
            data_d_in_enable_int    <= 1'b0;
            controller_d_in_fsm_int <= STATE_INPUT;
          end
        end

        STATE_INPUT: begin
          if ((d_in_i_enable == 1'b1 || index_l_d_in_loop != ZERO_CONTROL || index_m_d_in_loop != ZERO_CONTROL) &&
              (d_in_l_enable == 1'b1 || index_m_d_in_loop != ZERO_CONTROL) && (d_in_m_enable == 1'b1)) begin
            tensor_d_in_int[ntm_d_index(index_i_d_in_loop, index_l_d_in_loop, index_m_d_in_loop)] <= d_in;
            controller_d_in_fsm_int                                                               <= STATE_REQUEST;
          end
        end

        STATE_REQUEST: begin
          if (index_m_d_in_loop < size_m_in - ONE_CONTROL) begin
            index_m_d_in_loop       <= index_m_d_in_loop + ONE_CONTROL;
            d_out_m_enable          <= 1'b1;
            controller_d_in_fsm_int <= STATE_INPUT;
          end else if (index_l_d_in_loop < size_l_in - ONE_CONTROL) begin
            index_l_d_in_loop       <= index_l_d_in_loop + ONE_CONTROL;
            index_m_d_in_loop       <= ZERO_CONTROL;
            d_out_l_enable          <= 1'b1;
            d_out_m_enable          <= 1'b1;
            controller_d_in_fsm_int <= STATE_INPUT;
          end else if (index_i_d_in_loop < size_r_in - ONE_CONTROL) begin
            index_i_d_in_loop       <= index_i_d_in_loop + ONE_CONTROL;
            index_l_d_in_loop       <= ZERO_CONTROL;
            index_m_d_in_loop       <= ZERO_CONTROL;
            d_out_i_enable          <= 1'b1;
            d_out_l_enable          <= 1'b1;
            d_out_m_enable          <= 1'b1;
            controller_d_in_fsm_int <= STATE_INPUT;
          end else begin
            data_d_in_enable_int    <= 1'b1;
            controller_d_in_fsm_int <= STATE_IDLE;
          end
        end
        default: controller_d_in_fsm_int <= STATE_IDLE;
      endcase
    end
  end

  // B_IN [L]
  // Sequence the b input state machine.
  always @(posedge clk or negedge rst) begin : p_b_in_fsm
    if (rst == 1'b0) begin
      controller_b_in_fsm_int <= STATE_IDLE;
      b_out_enable            <= 1'b0;
      data_b_in_enable_int    <= 1'b0;
      index_l_b_in_loop       <= ZERO_CONTROL;
    end else begin
      b_out_enable <= 1'b0;

      case (controller_b_in_fsm_int)
        STATE_IDLE: begin
          if (start == 1'b1) begin
            index_l_b_in_loop       <= ZERO_CONTROL;
            b_out_enable            <= 1'b1;
            data_b_in_enable_int    <= 1'b0;
            controller_b_in_fsm_int <= STATE_INPUT;
          end
        end

        STATE_INPUT: begin
          if ((b_in_enable == 1'b1)) begin
            vector_b_in_int[index_l_b_in_loop] <= b_in;
            controller_b_in_fsm_int            <= STATE_REQUEST;
          end
        end

        STATE_REQUEST: begin
          if (index_l_b_in_loop < size_l_in - ONE_CONTROL) begin
            index_l_b_in_loop       <= index_l_b_in_loop + ONE_CONTROL;
            b_out_enable            <= 1'b1;
            controller_b_in_fsm_int <= STATE_INPUT;
          end else begin
            data_b_in_enable_int    <= 1'b1;
            controller_b_in_fsm_int <= STATE_IDLE;
          end
        end
        default: controller_b_in_fsm_int <= STATE_IDLE;
      endcase
    end
  end

  // X_IN [X]
  // Sequence the x input state machine.
  always @(posedge clk or negedge rst) begin : p_x_in_fsm
    if (rst == 1'b0) begin
      controller_x_in_fsm_int <= STATE_IDLE;
      x_out_enable            <= 1'b0;
      data_x_in_enable_int    <= 1'b0;
      index_x_x_in_loop       <= ZERO_CONTROL;
    end else begin
      x_out_enable <= 1'b0;

      case (controller_x_in_fsm_int)
        STATE_IDLE: begin
          if (start == 1'b1) begin
            index_x_x_in_loop       <= ZERO_CONTROL;
            x_out_enable            <= 1'b1;
            data_x_in_enable_int    <= 1'b0;
            controller_x_in_fsm_int <= STATE_INPUT;
          end
        end

        STATE_INPUT: begin
          if ((x_in_enable == 1'b1)) begin
            vector_x_in_int[index_x_x_in_loop] <= x_in;
            controller_x_in_fsm_int            <= STATE_REQUEST;
          end
        end

        STATE_REQUEST: begin
          if (index_x_x_in_loop < size_x_in - ONE_CONTROL) begin
            index_x_x_in_loop       <= index_x_x_in_loop + ONE_CONTROL;
            x_out_enable            <= 1'b1;
            controller_x_in_fsm_int <= STATE_INPUT;
          end else begin
            data_x_in_enable_int    <= 1'b1;
            controller_x_in_fsm_int <= STATE_IDLE;
          end
        end
        default: controller_x_in_fsm_int <= STATE_IDLE;
      endcase
    end
  end

  // P_IN [I,Y,K]
  // Sequence the in state machine.
  always @(posedge clk or negedge rst) begin : p_in_fsm
    if (rst == 1'b0) begin
      controller_p_in_fsm_int <= STATE_IDLE;
      p_out_i_enable          <= 1'b0;
      p_out_y_enable          <= 1'b0;
      p_out_k_enable          <= 1'b0;
      data_p_in_enable_int    <= 1'b0;
      index_i_p_in_loop       <= ZERO_CONTROL;
      index_y_p_in_loop       <= ZERO_CONTROL;
      index_k_p_in_loop       <= ZERO_CONTROL;
    end else begin
      p_out_i_enable <= 1'b0;
      p_out_y_enable <= 1'b0;
      p_out_k_enable <= 1'b0;

      case (controller_p_in_fsm_int)
        STATE_IDLE: begin
          if (start == 1'b1) begin
            index_i_p_in_loop       <= ZERO_CONTROL;
            index_y_p_in_loop       <= ZERO_CONTROL;
            index_k_p_in_loop       <= ZERO_CONTROL;
            p_out_i_enable          <= 1'b1;
            p_out_y_enable          <= 1'b1;
            p_out_k_enable          <= 1'b1;
            data_p_in_enable_int    <= 1'b0;
            controller_p_in_fsm_int <= STATE_INPUT;
          end
        end

        STATE_INPUT: begin
          if ((p_in_i_enable == 1'b1 || index_y_p_in_loop != ZERO_CONTROL || index_k_p_in_loop != ZERO_CONTROL) &&
              (p_in_y_enable == 1'b1 || index_k_p_in_loop != ZERO_CONTROL) && (p_in_k_enable == 1'b1)) begin
            tensor_p_in_int[tensor_index(index_i_p_in_loop, index_y_p_in_loop, index_k_p_in_loop)] <= p_in;
            controller_p_in_fsm_int                                                                <= STATE_REQUEST;
          end
        end

        STATE_REQUEST: begin
          if (index_k_p_in_loop < size_w_in - ONE_CONTROL) begin
            index_k_p_in_loop       <= index_k_p_in_loop + ONE_CONTROL;
            p_out_k_enable          <= 1'b1;
            controller_p_in_fsm_int <= STATE_INPUT;
          end else if (index_y_p_in_loop < size_y_in - ONE_CONTROL) begin
            index_y_p_in_loop       <= index_y_p_in_loop + ONE_CONTROL;
            index_k_p_in_loop       <= ZERO_CONTROL;
            p_out_y_enable          <= 1'b1;
            p_out_k_enable          <= 1'b1;
            controller_p_in_fsm_int <= STATE_INPUT;
          end else if (index_i_p_in_loop < size_r_in - ONE_CONTROL) begin
            index_i_p_in_loop       <= index_i_p_in_loop + ONE_CONTROL;
            index_y_p_in_loop       <= ZERO_CONTROL;
            index_k_p_in_loop       <= ZERO_CONTROL;
            p_out_i_enable          <= 1'b1;
            p_out_y_enable          <= 1'b1;
            p_out_k_enable          <= 1'b1;
            controller_p_in_fsm_int <= STATE_INPUT;
          end else begin
            data_p_in_enable_int    <= 1'b1;
            controller_p_in_fsm_int <= STATE_IDLE;
          end
        end
        default: controller_p_in_fsm_int <= STATE_IDLE;
      endcase
    end
  end

  // Q_IN [Y,L]
  // Sequence the q input state machine.
  always @(posedge clk or negedge rst) begin : p_q_in_fsm
    if (rst == 1'b0) begin
      controller_q_in_fsm_int <= STATE_IDLE;
      q_out_y_enable          <= 1'b0;
      q_out_l_enable          <= 1'b0;
      data_q_in_enable_int    <= 1'b0;
      index_y_q_in_loop       <= ZERO_CONTROL;
      index_l_q_in_loop       <= ZERO_CONTROL;
    end else begin
      q_out_y_enable <= 1'b0;
      q_out_l_enable <= 1'b0;

      case (controller_q_in_fsm_int)
        STATE_IDLE: begin
          if (start == 1'b1) begin
            index_y_q_in_loop       <= ZERO_CONTROL;
            index_l_q_in_loop       <= ZERO_CONTROL;
            q_out_y_enable          <= 1'b1;
            q_out_l_enable          <= 1'b1;
            data_q_in_enable_int    <= 1'b0;
            controller_q_in_fsm_int <= STATE_INPUT;
          end
        end

        STATE_INPUT: begin
          if ((q_in_y_enable == 1'b1 || index_l_q_in_loop != ZERO_CONTROL) && (q_in_l_enable == 1'b1)) begin
            matrix_q_in_int[matrix_index(index_y_q_in_loop, index_l_q_in_loop)] <= q_in;
            controller_q_in_fsm_int                                             <= STATE_REQUEST;
          end
        end

        STATE_REQUEST: begin
          if (index_l_q_in_loop < size_l_in - ONE_CONTROL) begin
            index_l_q_in_loop       <= index_l_q_in_loop + ONE_CONTROL;
            q_out_l_enable          <= 1'b1;
            controller_q_in_fsm_int <= STATE_INPUT;
          end else if (index_y_q_in_loop < size_y_in - ONE_CONTROL) begin
            index_y_q_in_loop       <= index_y_q_in_loop + ONE_CONTROL;
            index_l_q_in_loop       <= ZERO_CONTROL;
            q_out_y_enable          <= 1'b1;
            q_out_l_enable          <= 1'b1;
            controller_q_in_fsm_int <= STATE_INPUT;
          end else begin
            data_q_in_enable_int    <= 1'b1;
            controller_q_in_fsm_int <= STATE_IDLE;
          end
        end
        default: controller_q_in_fsm_int <= STATE_IDLE;
      endcase
    end
  end

  // Sequence the y output state machine.
  always @(posedge clk or negedge rst) begin : p_y_out_fsm
    if (rst == 1'b0) begin
      controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;
      computing                <= 1'b0;

      // Data Outputs
      y_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      y_out_enable <= 1'b0;

      // Control Internal
      index_y_y_out_loop <= ZERO_CONTROL;

    end else begin

      ready        <= 1'b0;
      y_out_enable <= 1'b0;

      case (controller_y_out_fsm_int)
        STATE_STARTER_Y_OUT: begin  // STEP 0
          if (start == 1'b1) begin
            computing <= 1'b1;
          end else if (computing == 1'b1 && data_w_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1 &&
                       data_u_in_enable_int == 1'b1 && data_v_in_enable_int == 1'b1 && data_d_in_enable_int == 1'b1 &&
                       data_b_in_enable_int == 1'b1 && data_x_in_enable_int == 1'b1 && data_p_in_enable_int == 1'b1 &&
                       data_q_in_enable_int == 1'b1) begin
            computing <= 1'b0;
            // Control Internal
            vector_y_out_int <= function_model_top(
              SIZE_T,
              size_x_in,
              size_y_in,
              size_n_in,
              size_w_in,
              size_l_in,
              size_r_in,
              matrix_w_in_int,
              tensor_k_in_int,
              matrix_u_in_int,
              matrix_v_in_int,
              tensor_d_in_int,
              vector_b_in_int,
              vector_x_in_int,
              tensor_p_in_int,
              matrix_q_in_int,
              USE_LSTM
            );

            // Control Internal
            index_y_y_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_Y;
          end

        end
        STATE_CLEAN_Y_OUT_Y: begin  // STEP 1
          // Control Outputs
          y_out_enable <= 1'b0;

          // FSM Control
          controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_Y;

        end
        STATE_OUTPUT_Y_OUT_Y: begin  // STEP 2

          if (index_y_y_out_loop == size_y_in - ONE_CONTROL) begin
            // Data Outputs
            y_out <= vector_y_out_int[index_y_y_out_loop];

            // Control Outputs
            ready <= 1'b1;

            y_out_enable <= 1'b1;

            // Control Internal
            index_y_y_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;
          end else if (index_y_y_out_loop < size_y_in - ONE_CONTROL) begin
            // Data Outputs
            y_out <= vector_y_out_int[index_y_y_out_loop];

            // Control Outputs
            y_out_enable <= 1'b1;

            // Control Internal
            index_y_y_out_loop <= index_y_y_out_loop + ONE_CONTROL;

            // FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_Y;
          end

        end
        default: begin
          // FSM Control
          controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;
        end
      endcase
    end
  end

endmodule
