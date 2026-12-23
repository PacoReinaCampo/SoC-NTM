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
module model_addressing #(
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
  output reg k_out_i_enable,
  output reg k_out_k_enable,

  // Enable transfers on the beta output path.
  output reg beta_out_enable,

  // Transfer strobes for the G output.
  output reg g_out_enable,

  // Transfer strobes for the S output.
  output reg s_out_i_enable,
  output reg s_out_j_enable,

  // Enable transfers on the gamma output path.
  output reg gamma_out_enable,

  // Transfer strobes for the M input.
  input m_in_j_enable,
  input m_in_k_enable,

  // Transfer strobes for the M output.
  output reg m_out_j_enable,
  output reg m_out_k_enable,

  // Transfer strobes for the W input.
  input w_in_i_enable,
  input w_in_j_enable,

  // Transfer strobes for the W output.
  output wire w_out_i_enable,
  output wire w_out_j_enable,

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
  input [DATA_SIZE-1:0] w_in,

  // Output data for the W channel.
  output reg [DATA_SIZE-1:0] w_out
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_ntm_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // K_IN [R,W]
  // BETA_IN [R]
  // G_IN [R]
  // S_IN [R,N]
  // GAMMA_IN [R]

  // Outputs:
  // W_OUT [R,N]

  // States:
  // INPUT_R_STATE, CLEAN_IN_R_STATE
  // INPUT_N_STATE, CLEAN_IN_N_STATE
  // INPUT_W_STATE, CLEAN_IN_W_STATE

  // OUTPUT_R_STATE, CLEAN_OUT_R_STATE
  // OUTPUT_N_STATE, CLEAN_OUT_N_STATE

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STATE_STARTER_K_IN,
    STATE_INPUT_K_IN_I,
    STATE_INPUT_K_IN_K,
    STATE_CLEAN_K_IN_I,
    STATE_CLEAN_K_IN_K
  } controller_k_in_fsm_t;

  // Legal phases of the controller beta in sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_BETA_IN,
    STATE_INPUT_BETA_IN_I,
    STATE_CLEAN_BETA_IN_I
  } controller_beta_in_fsm_t;

  // Legal phases of the controller g in sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_G_IN,
    STATE_INPUT_G_IN_I,
    STATE_CLEAN_G_IN_I
  } controller_g_in_fsm_t;

  // Legal phases of the controller s in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_S_IN,
    STATE_INPUT_S_IN_I,
    STATE_INPUT_S_IN_J,
    STATE_CLEAN_S_IN_I,
    STATE_CLEAN_S_IN_J
  } controller_s_in_fsm_t;

  // Legal phases of the controller gamma in sequence.
  typedef enum logic [1:0] {
    STATE_STARTER_GAMMA_IN,
    STATE_INPUT_GAMMA_IN_I,
    STATE_CLEAN_GAMMA_IN_I
  } controller_gamma_in_fsm_t;

  // Legal phases of the controller m in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_M_IN,
    STATE_INPUT_M_IN_J,
    STATE_INPUT_M_IN_K,
    STATE_CLEAN_M_IN_J,
    STATE_CLEAN_M_IN_K
  } controller_m_in_fsm_t;

  // Legal phases of the controller w in sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_W_IN,
    STATE_INPUT_W_IN_I,
    STATE_INPUT_W_IN_J,
    STATE_CLEAN_W_IN_I,
    STATE_CLEAN_W_IN_J
  } controller_w_in_fsm_t;

  // Legal phases of the controller w output sequence.
  typedef enum logic [2:0] {
    STATE_STARTER_W_OUT,
    STATE_CLEAN_W_OUT_I,
    STATE_CLEAN_W_OUT_K,
    STATE_OUTPUT_W_OUT_I,
    STATE_OUTPUT_W_OUT_K
  } controller_w_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_k_in_fsm_t     controller_k_in_fsm_int = STATE_STARTER_K_IN;
  controller_beta_in_fsm_t  controller_beta_in_fsm_int = STATE_STARTER_BETA_IN;
  controller_g_in_fsm_t     controller_g_in_fsm_int = STATE_STARTER_G_IN;
  controller_s_in_fsm_t     controller_s_in_fsm_int = STATE_STARTER_S_IN;
  controller_gamma_in_fsm_t controller_gamma_in_fsm_int = STATE_STARTER_GAMMA_IN;

  // Current phase of the controller m in.
  controller_m_in_fsm_t controller_m_in_fsm_int = STATE_STARTER_M_IN;
  controller_w_in_fsm_t controller_w_in_fsm_int = STATE_STARTER_W_IN;

  // Current phase of the controller w output.
  controller_w_out_fsm_t controller_w_out_fsm_int = STATE_STARTER_W_OUT;

  // Buffer
  // Buffer the matrix K input for the current operation.
  matrix_buffer_t matrix_k_in_int;
  vector_buffer_t vector_beta_in_int;
  vector_buffer_t vector_g_in_int;
  matrix_buffer_t matrix_s_in_int;
  vector_buffer_t vector_gamma_in_int;

  // Buffer the matrix M input for the current operation.
  matrix_buffer_t matrix_m_in_int;
  matrix_buffer_t matrix_w_in_int;

  // Buffer the matrix W output for the current operation.
  matrix_buffer_t matrix_w_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_i_k_in_loop;
  reg [CONTROL_SIZE-1:0] index_k_k_in_loop;

  // Position counters for i beta input loop.
  reg [CONTROL_SIZE-1:0] index_i_beta_in_loop;

  // Position counters for i g input loop.
  reg [CONTROL_SIZE-1:0] index_i_g_in_loop;

  // Position counters for i s input loop.
  reg [CONTROL_SIZE-1:0] index_i_s_in_loop;
  reg [CONTROL_SIZE-1:0] index_j_s_in_loop;

  // Position counters for i gamma input loop.
  reg [CONTROL_SIZE-1:0] index_i_gamma_in_loop;

  // Position counters for j m input loop.
  reg [CONTROL_SIZE-1:0] index_j_m_in_loop;
  reg [CONTROL_SIZE-1:0] index_k_m_in_loop;

  // Position counters for i w input loop.
  reg [CONTROL_SIZE-1:0] index_i_w_in_loop;
  reg [CONTROL_SIZE-1:0] index_j_w_in_loop;

  // Position counters for i w output loop.
  reg [CONTROL_SIZE-1:0] index_i_w_out_loop;
  reg [CONTROL_SIZE-1:0] index_k_w_out_loop;

  // Enable transfers on the data k in path.
  reg data_k_in_enable_int;
  reg data_beta_in_enable_int;
  reg data_g_in_enable_int;
  reg data_s_in_enable_int;
  reg data_gamma_in_enable_int;

  // Enable transfers on the data m in path.
  reg data_m_in_enable_int;
  reg data_w_in_enable_int;

  // Input requests and output strobes share the same port.
  reg w_out_i_enable_w_in_driver;
  reg w_out_i_enable_w_out_driver;
  assign w_out_i_enable = w_out_i_enable_w_in_driver || w_out_i_enable_w_out_driver;
  // Transfer strobes for the W output.
  reg w_out_j_enable_w_in_driver;
  reg w_out_j_enable_w_out_driver;
  assign w_out_j_enable = w_out_j_enable_w_in_driver || w_out_j_enable_w_out_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // wc(t;i;j) = C(M(t;j;k),k(t;i;k),beta(t;i))

  // wg(t;i;j) = g(t;i)·wc(t;i;j) + (1 - g(t;i))·w(t-1;i;j)

  // w(t;i;j) = wg(t;i;j)*s(t;i;j)

  // w(t;i;j) = exponentiation(w(t;i;j),gamma(t;i)) / summation(exponentiation(w(t;i;j),gamma(t;i)))[j in 0 to N-1]

  // CONTROL
  // Sequence the k input state machine.
  always @(posedge clk or negedge rst) begin : p_k_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      k_out_i_enable <= 1'b0;
      k_out_k_enable <= 1'b0;

      // Control Internal
      index_i_k_in_loop <= ZERO_CONTROL;
      index_k_k_in_loop <= ZERO_CONTROL;

      data_k_in_enable_int <= 1'b0;

    end else begin

      case (controller_k_in_fsm_int)
        STATE_STARTER_K_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            k_out_i_enable <= 1'b1;
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_i_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= 1'b0;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_I;
          end else begin
            // Control Outputs
            k_out_i_enable <= 1'b0;
            k_out_k_enable <= 1'b0;
          end

        end
        STATE_INPUT_K_IN_I: begin  // STEP 1

          if ((k_in_i_enable == 1'b1) && (k_in_k_enable == 1'b1)) begin
            // Data Inputs
            matrix_k_in_int[matrix_index(index_i_k_in_loop, index_k_k_in_loop)] <= k_in;

            // FSM Control
            controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
          end

          // Control Outputs
          k_out_i_enable <= 1'b0;
          k_out_k_enable <= 1'b0;

        end
        STATE_INPUT_K_IN_K: begin  // STEP 2

          if (k_in_k_enable == 1'b1) begin
            // Data Inputs
            matrix_k_in_int[matrix_index(index_i_k_in_loop, index_k_k_in_loop)] <= k_in;

            // FSM Control
            if (index_k_k_in_loop == size_w_in - ONE_CONTROL) begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_I;
            end else begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
            end
          end

          // Control Outputs
          k_out_k_enable <= 1'b0;

        end
        STATE_CLEAN_K_IN_I: begin  // STEP 3

          if ((index_i_k_in_loop == size_r_in - ONE_CONTROL) && (index_k_k_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            k_out_i_enable <= 1'b1;
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_i_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= 1'b1;

            // FSM Control
            controller_k_in_fsm_int <= STATE_STARTER_K_IN;
          end else
            if ((index_i_k_in_loop < size_r_in - ONE_CONTROL) && (index_k_k_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            k_out_i_enable <= 1'b1;
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_i_k_in_loop <= index_i_k_in_loop + ONE_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_I;
          end

        end
        STATE_CLEAN_K_IN_K: begin  // STEP 4

          if (index_k_k_in_loop < size_n_in - ONE_CONTROL) begin
            // Control Outputs
            k_out_k_enable <= 1'b1;

            // Control Internal
            index_k_k_in_loop <= index_k_k_in_loop + ONE_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_K;
          end

        end
        default: begin
          // FSM Control
          controller_k_in_fsm_int <= STATE_STARTER_K_IN;
        end
      endcase
    end
  end

  // Sequence the beta input state machine.
  always @(posedge clk or negedge rst) begin : p_beta_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      beta_out_enable <= 1'b0;

      // Control Internal
      index_i_beta_in_loop <= ZERO_CONTROL;

      data_beta_in_enable_int <= 1'b0;

    end else begin

      case (controller_beta_in_fsm_int)
        STATE_STARTER_BETA_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            beta_out_enable <= 1'b1;

            // Control Internal
            index_i_beta_in_loop <= ZERO_CONTROL;

            data_beta_in_enable_int <= 1'b0;

            // FSM Control
            controller_beta_in_fsm_int <= STATE_INPUT_BETA_IN_I;
          end else begin
            // Control Outputs
            beta_out_enable <= 1'b0;
          end

        end
        STATE_INPUT_BETA_IN_I: begin  // STEP 1

          if (beta_in_enable == 1'b1) begin
            // Data Inputs
            vector_beta_in_int[index_i_beta_in_loop] <= beta_in;

            // FSM Control
            controller_beta_in_fsm_int <= STATE_CLEAN_BETA_IN_I;
          end

          // Control Outputs
          beta_out_enable <= 1'b0;

        end
        STATE_CLEAN_BETA_IN_I: begin  // STEP 2

          if (index_i_beta_in_loop == size_r_in - ONE_CONTROL) begin
            // Control Outputs
            beta_out_enable <= 1'b1;

            // Control Internal
            index_i_beta_in_loop <= ZERO_CONTROL;

            data_beta_in_enable_int <= 1'b1;

            // FSM Control
            controller_beta_in_fsm_int <= STATE_STARTER_BETA_IN;
          end else if (index_i_beta_in_loop < size_r_in - ONE_CONTROL) begin
            // Control Outputs
            beta_out_enable <= 1'b1;

            // Control Internal
            index_i_beta_in_loop <= index_i_beta_in_loop + ONE_CONTROL;

            // FSM Control
            controller_beta_in_fsm_int <= STATE_INPUT_BETA_IN_I;
          end

        end
        default: begin
          // FSM Control
          controller_beta_in_fsm_int <= STATE_STARTER_BETA_IN;
        end
      endcase
    end
  end

  // Sequence the g input state machine.
  always @(posedge clk or negedge rst) begin : p_g_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      g_out_enable <= 1'b0;

      // Control Internal
      index_i_g_in_loop <= ZERO_CONTROL;

      data_g_in_enable_int <= 1'b0;

    end else begin

      case (controller_g_in_fsm_int)
        STATE_STARTER_G_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            g_out_enable <= 1'b1;

            // Control Internal
            index_i_g_in_loop <= ZERO_CONTROL;

            data_g_in_enable_int <= 1'b0;

            // FSM Control
            controller_g_in_fsm_int <= STATE_INPUT_G_IN_I;
          end else begin
            // Control Outputs
            g_out_enable <= 1'b0;
          end

        end
        STATE_INPUT_G_IN_I: begin  // STEP 1

          if (g_in_enable == 1'b1) begin
            // Data Inputs
            vector_g_in_int[index_i_g_in_loop] <= g_in;

            // FSM Control
            controller_g_in_fsm_int <= STATE_CLEAN_G_IN_I;
          end

          // Control Outputs
          g_out_enable <= 1'b0;

        end
        STATE_CLEAN_G_IN_I: begin  // STEP 2

          if (index_i_g_in_loop == size_r_in - ONE_CONTROL) begin
            // Control Outputs
            g_out_enable <= 1'b1;

            // Control Internal
            index_i_g_in_loop <= ZERO_CONTROL;

            data_g_in_enable_int <= 1'b1;

            // FSM Control
            controller_g_in_fsm_int <= STATE_STARTER_G_IN;
          end else if (index_i_g_in_loop < size_r_in - ONE_CONTROL) begin
            // Control Outputs
            g_out_enable <= 1'b1;

            // Control Internal
            index_i_g_in_loop <= index_i_g_in_loop + ONE_CONTROL;

            // FSM Control
            controller_g_in_fsm_int <= STATE_INPUT_G_IN_I;
          end

        end
        default: begin
          // FSM Control
          controller_g_in_fsm_int <= STATE_STARTER_G_IN;
        end
      endcase
    end
  end

  // Sequence the s input state machine.
  always @(posedge clk or negedge rst) begin : p_s_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      s_out_i_enable <= 1'b0;
      s_out_j_enable <= 1'b0;

      // Control Internal
      index_i_s_in_loop <= ZERO_CONTROL;
      index_j_s_in_loop <= ZERO_CONTROL;

      data_s_in_enable_int <= 1'b0;

    end else begin

      case (controller_s_in_fsm_int)
        STATE_STARTER_S_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            s_out_i_enable <= 1'b1;
            s_out_j_enable <= 1'b1;

            // Control Internal
            index_i_s_in_loop <= ZERO_CONTROL;
            index_j_s_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= 1'b0;

            // FSM Control
            controller_s_in_fsm_int <= STATE_INPUT_S_IN_I;
          end else begin
            // Control Outputs
            s_out_i_enable <= 1'b0;
            s_out_j_enable <= 1'b0;
          end

        end
        STATE_INPUT_S_IN_I: begin  // STEP 1

          if ((s_in_i_enable == 1'b1) && (s_in_j_enable == 1'b1)) begin
            // Data Inputs
            matrix_s_in_int[matrix_index(index_i_s_in_loop, index_j_s_in_loop)] <= s_in;

            // FSM Control
            controller_s_in_fsm_int <= STATE_CLEAN_S_IN_J;
          end

          // Control Outputs
          s_out_i_enable <= 1'b0;
          s_out_j_enable <= 1'b0;

        end
        STATE_INPUT_S_IN_J: begin  // STEP 2

          if (s_in_j_enable == 1'b1) begin
            // Data Inputs
            matrix_s_in_int[matrix_index(index_i_s_in_loop, index_j_s_in_loop)] <= s_in;

            // FSM Control
            if (index_j_s_in_loop == size_n_in - ONE_CONTROL) begin
              controller_s_in_fsm_int <= STATE_CLEAN_S_IN_I;
            end else begin
              controller_s_in_fsm_int <= STATE_CLEAN_S_IN_J;
            end
          end

          // Control Outputs
          s_out_j_enable <= 1'b0;

        end
        STATE_CLEAN_S_IN_I: begin  // STEP 3

          if ((index_i_s_in_loop == size_r_in - ONE_CONTROL) && (index_j_s_in_loop == size_n_in - ONE_CONTROL)) begin
            // Control Outputs
            s_out_i_enable <= 1'b1;
            s_out_j_enable <= 1'b1;

            // Control Internal
            index_i_s_in_loop <= ZERO_CONTROL;
            index_j_s_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= 1'b1;

            // FSM Control
            controller_s_in_fsm_int <= STATE_STARTER_S_IN;
          end else
            if ((index_i_s_in_loop < size_r_in - ONE_CONTROL) && (index_j_s_in_loop == size_n_in - ONE_CONTROL)) begin
            // Control Outputs
            s_out_i_enable <= 1'b1;
            s_out_j_enable <= 1'b1;

            // Control Internal
            index_i_s_in_loop <= index_i_s_in_loop + ONE_CONTROL;
            index_j_s_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_s_in_fsm_int <= STATE_INPUT_S_IN_I;
          end

        end
        STATE_CLEAN_S_IN_J: begin  // STEP 4

          if (index_j_s_in_loop < size_n_in - ONE_CONTROL) begin
            // Control Outputs
            s_out_j_enable <= 1'b1;

            // Control Internal
            index_j_s_in_loop <= index_j_s_in_loop + ONE_CONTROL;

            // FSM Control
            controller_s_in_fsm_int <= STATE_INPUT_S_IN_J;
          end

        end
        default: begin
          // FSM Control
          controller_s_in_fsm_int <= STATE_STARTER_S_IN;
        end
      endcase
    end
  end

  // Sequence the gamma input state machine.
  always @(posedge clk or negedge rst) begin : p_gamma_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      gamma_out_enable <= 1'b0;

      // Control Internal
      index_i_gamma_in_loop <= ZERO_CONTROL;

      data_gamma_in_enable_int <= 1'b0;

    end else begin

      case (controller_gamma_in_fsm_int)
        STATE_STARTER_GAMMA_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            gamma_out_enable <= 1'b1;

            // Control Internal
            index_i_gamma_in_loop <= ZERO_CONTROL;

            data_gamma_in_enable_int <= 1'b0;

            // FSM Control
            controller_gamma_in_fsm_int <= STATE_INPUT_GAMMA_IN_I;
          end else begin
            // Control Outputs
            gamma_out_enable <= 1'b0;
          end

        end
        STATE_INPUT_GAMMA_IN_I: begin  // STEP 1

          if (gamma_in_enable == 1'b1) begin
            // Data Inputs
            vector_gamma_in_int[index_i_gamma_in_loop] <= gamma_in;

            // FSM Control
            controller_gamma_in_fsm_int <= STATE_CLEAN_GAMMA_IN_I;
          end

          // Control Outputs
          gamma_out_enable <= 1'b0;

        end
        STATE_CLEAN_GAMMA_IN_I: begin  // STEP 2

          if (index_i_gamma_in_loop == size_r_in - ONE_CONTROL) begin
            // Control Outputs
            gamma_out_enable <= 1'b1;

            // Control Internal
            index_i_gamma_in_loop <= ZERO_CONTROL;

            data_gamma_in_enable_int <= 1'b1;

            // FSM Control
            controller_gamma_in_fsm_int <= STATE_STARTER_GAMMA_IN;
          end else if (index_i_gamma_in_loop < size_r_in - ONE_CONTROL) begin
            // Control Outputs
            gamma_out_enable <= 1'b1;

            // Control Internal
            index_i_gamma_in_loop <= index_i_gamma_in_loop + ONE_CONTROL;

            // FSM Control
            controller_gamma_in_fsm_int <= STATE_INPUT_GAMMA_IN_I;
          end

        end
        default: begin
          // FSM Control
          controller_gamma_in_fsm_int <= STATE_STARTER_GAMMA_IN;
        end
      endcase
    end
  end

  // Sequence the m input state machine.
  always @(posedge clk or negedge rst) begin : p_m_in_fsm
    if (rst == 1'b0) begin
      m_out_j_enable <= 1'b0;
      m_out_k_enable <= 1'b0;

      // Control Internal
      index_j_m_in_loop <= ZERO_CONTROL;
      index_k_m_in_loop <= ZERO_CONTROL;

      data_m_in_enable_int <= 1'b0;

    end else begin

      case (controller_m_in_fsm_int)
        STATE_STARTER_M_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            m_out_j_enable <= 1'b1;
            m_out_k_enable <= 1'b1;

            // Control Internal
            index_j_m_in_loop <= ZERO_CONTROL;
            index_k_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= 1'b0;

            // FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_J;
          end else begin
            // Control Outputs
            m_out_j_enable <= 1'b0;
            m_out_k_enable <= 1'b0;
          end

        end
        STATE_INPUT_M_IN_J: begin  // STEP 1

          if ((m_in_j_enable == 1'b1) && (m_in_k_enable == 1'b1)) begin
            // Data Inputs
            matrix_m_in_int[matrix_index(index_j_m_in_loop, index_k_m_in_loop)] <= m_in;

            // FSM Control
            controller_m_in_fsm_int <= STATE_CLEAN_M_IN_K;
          end

          // Control Outputs
          m_out_j_enable <= 1'b0;
          m_out_k_enable <= 1'b0;

        end
        STATE_INPUT_M_IN_K: begin  // STEP 2

          if (m_in_k_enable == 1'b1) begin
            // Data Inputs
            matrix_m_in_int[matrix_index(index_j_m_in_loop, index_k_m_in_loop)] <= m_in;

            // FSM Control
            if (index_k_m_in_loop == size_w_in - ONE_CONTROL) begin
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_J;
            end else begin
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_K;
            end
          end

          // Control Outputs
          m_out_k_enable <= 1'b0;

        end
        STATE_CLEAN_M_IN_J: begin  // STEP 3

          if ((index_j_m_in_loop == size_n_in - ONE_CONTROL) && (index_k_m_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            m_out_j_enable <= 1'b1;
            m_out_k_enable <= 1'b1;

            // Control Internal
            index_j_m_in_loop <= ZERO_CONTROL;
            index_k_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= 1'b1;

            // FSM Control
            controller_m_in_fsm_int <= STATE_STARTER_M_IN;
          end else
            if ((index_j_m_in_loop < size_n_in - ONE_CONTROL) && (index_k_m_in_loop == size_w_in - ONE_CONTROL)) begin
            // Control Outputs
            m_out_j_enable <= 1'b1;
            m_out_k_enable <= 1'b1;

            // Control Internal
            index_j_m_in_loop <= index_j_m_in_loop + ONE_CONTROL;
            index_k_m_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_J;
          end

        end
        STATE_CLEAN_M_IN_K: begin  // STEP 4

          if (index_k_m_in_loop < size_w_in - ONE_CONTROL) begin
            // Control Outputs
            m_out_k_enable <= 1'b1;

            // Control Internal
            index_k_m_in_loop <= index_k_m_in_loop + ONE_CONTROL;

            // FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_K;
          end

        end
        default: begin
          // FSM Control
          controller_m_in_fsm_int <= STATE_STARTER_M_IN;
        end
      endcase
    end
  end

  // Sequence the w input state machine.
  always @(posedge clk or negedge rst) begin : p_w_in_fsm
    if (rst == 1'b0) begin
      // Control Outputs
      w_out_i_enable_w_in_driver <= 1'b0;
      w_out_j_enable_w_in_driver <= 1'b0;

      // Control Internal
      index_i_w_in_loop <= ZERO_CONTROL;
      index_j_w_in_loop <= ZERO_CONTROL;

      data_w_in_enable_int <= 1'b0;

    end else begin

      case (controller_w_in_fsm_int)
        STATE_STARTER_W_IN: begin  // STEP 0
          if (start == 1'b1) begin
            // Control Outputs
            w_out_i_enable_w_in_driver <= 1'b1;
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_i_w_in_loop <= ZERO_CONTROL;
            index_j_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= 1'b0;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_I;
          end else begin
            // Control Outputs
            w_out_i_enable_w_in_driver <= 1'b0;
            w_out_j_enable_w_in_driver <= 1'b0;
          end

        end
        STATE_INPUT_W_IN_I: begin  // STEP 1

          if ((w_in_i_enable == 1'b1) && (w_in_j_enable == 1'b1)) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_i_w_in_loop, index_j_w_in_loop)] <= w_in;

            // FSM Control
            controller_w_in_fsm_int <= STATE_CLEAN_W_IN_J;
          end

          // Control Outputs
          w_out_i_enable_w_in_driver <= 1'b0;
          w_out_j_enable_w_in_driver <= 1'b0;

        end
        STATE_INPUT_W_IN_J: begin  // STEP 2

          if (w_in_j_enable == 1'b1) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(index_i_w_in_loop, index_j_w_in_loop)] <= w_in;

            // FSM Control
            if (index_j_w_in_loop == size_n_in - ONE_CONTROL) begin
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_I;
            end else begin
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_J;
            end
          end

          // Control Outputs
          w_out_j_enable_w_in_driver <= 1'b0;

        end
        STATE_CLEAN_W_IN_I: begin  // STEP 3

          if ((index_i_w_in_loop == size_r_in - ONE_CONTROL) && (index_j_w_in_loop == size_n_in - ONE_CONTROL)) begin
            // Control Outputs
            w_out_i_enable_w_in_driver <= 1'b1;
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_i_w_in_loop <= ZERO_CONTROL;
            index_j_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= 1'b1;

            // FSM Control
            controller_w_in_fsm_int <= STATE_STARTER_W_IN;
          end else
            if ((index_i_w_in_loop < size_r_in - ONE_CONTROL) && (index_j_w_in_loop == size_n_in - ONE_CONTROL)) begin
            // Control Outputs
            w_out_i_enable_w_in_driver <= 1'b1;
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_i_w_in_loop <= index_i_w_in_loop + ONE_CONTROL;
            index_j_w_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_I;
          end

        end
        STATE_CLEAN_W_IN_J: begin  // STEP 4

          if (index_j_w_in_loop < size_n_in - ONE_CONTROL) begin
            // Control Outputs
            w_out_j_enable_w_in_driver <= 1'b1;

            // Control Internal
            index_j_w_in_loop <= index_j_w_in_loop + ONE_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_J;
          end

        end
        default: begin
          // FSM Control
          controller_w_in_fsm_int <= STATE_STARTER_W_IN;
        end
      endcase
    end
  end

  // Sequence the w output state machine.
  always @(posedge clk or negedge rst) begin : p_w_out_fsm
    if (rst == 1'b0) begin
      // Data Outputs
      w_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      w_out_i_enable_w_out_driver <= 1'b0;
      w_out_j_enable_w_out_driver <= 1'b0;

      // Control Internal
      index_i_w_out_loop <= ZERO_CONTROL;
      index_k_w_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_w_out_fsm_int)
        STATE_STARTER_W_OUT: begin  // STEP 0
          if (data_k_in_enable_int == 1'b1 && data_beta_in_enable_int == 1'b1 && data_g_in_enable_int == 1'b1 &&
              data_s_in_enable_int == 1'b1 && data_gamma_in_enable_int == 1'b1 && data_m_in_enable_int == 1'b1 &&
              data_w_in_enable_int == 1'b1) begin
            // Data Internal
            matrix_w_out_int <= function_model_addressing(
              size_r_in,
              size_n_in,
              size_w_in,
              matrix_k_in_int,
              vector_beta_in_int,
              vector_g_in_int,
              matrix_s_in_int,
              vector_gamma_in_int,
              matrix_m_in_int,
              matrix_w_in_int
            );

            // Control Internal
            index_i_w_out_loop <= ZERO_CONTROL;
            index_k_w_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_I;
          end

        end
        STATE_CLEAN_W_OUT_I: begin  // STEP 1
          // Control Outputs
          w_out_i_enable_w_out_driver <= 1'b0;
          w_out_j_enable_w_out_driver <= 1'b0;

          // FSM Control
          controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_K;

        end
        STATE_CLEAN_W_OUT_K: begin  // STEP 2

          // Control Outputs
          w_out_j_enable_w_out_driver <= 1'b0;

          // FSM Control
          if (index_k_w_out_loop == size_w_in - ONE_CONTROL) begin
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_I;
          end else begin
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_K;
          end

        end
        STATE_OUTPUT_W_OUT_I: begin  // STEP 3

          if ((index_i_w_out_loop == size_r_in - ONE_CONTROL) && (index_k_w_out_loop == size_w_in - ONE_CONTROL)) begin
            // Data Outputs
            w_out <= matrix_w_out_int[matrix_index(index_i_w_out_loop, index_k_w_out_loop)];

            // Control Outputs
            ready <= 1'b1;

            w_out_i_enable_w_out_driver <= 1'b1;
            w_out_j_enable_w_out_driver <= 1'b1;

            // Control Internal
            index_i_w_out_loop <= ZERO_CONTROL;
            index_k_w_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_STARTER_W_OUT;
          end else
            if ((index_i_w_out_loop < size_r_in - ONE_CONTROL) && (index_k_w_out_loop == size_w_in - ONE_CONTROL)) begin
            // Data Outputs
            w_out <= matrix_w_out_int[matrix_index(index_i_w_out_loop, index_k_w_out_loop)];

            // Control Outputs
            w_out_i_enable_w_out_driver <= 1'b1;
            w_out_j_enable_w_out_driver <= 1'b1;

            // Control Internal
            index_i_w_out_loop <= index_i_w_out_loop + ONE_CONTROL;
            index_k_w_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_I;
          end

        end
        STATE_OUTPUT_W_OUT_K: begin  // STEP 4

          if (index_k_w_out_loop < size_w_in - ONE_CONTROL) begin
            // Data Outputs
            w_out <= matrix_w_out_int[matrix_index(index_i_w_out_loop, index_k_w_out_loop)];

            // Control Outputs
            w_out_j_enable_w_out_driver <= 1'b1;

            // Control Internal
            index_k_w_out_loop <= index_k_w_out_loop + ONE_CONTROL;

            // FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_K;
          end

        end
        default: begin
          // FSM Control
          controller_w_out_fsm_int <= STATE_STARTER_W_OUT;
        end
      endcase
    end
  end

endmodule
