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

module accelerator_tensor_convolution #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input DATA_A_IN_I_ENABLE,
  input DATA_A_IN_J_ENABLE,
  input DATA_A_IN_K_ENABLE,
  input DATA_B_IN_I_ENABLE,
  input DATA_B_IN_J_ENABLE,
  input DATA_B_IN_K_ENABLE,

  output reg DATA_I_ENABLE,
  output reg DATA_J_ENABLE,
  output reg DATA_K_ENABLE,

  output reg DATA_OUT_I_ENABLE,
  output reg DATA_OUT_J_ENABLE,
  output reg DATA_OUT_K_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_A_I_IN,
  input [CONTROL_SIZE-1:0] SIZE_A_J_IN,
  input [CONTROL_SIZE-1:0] SIZE_A_K_IN,
  input [CONTROL_SIZE-1:0] SIZE_B_I_IN,
  input [CONTROL_SIZE-1:0] SIZE_B_J_IN,
  input [CONTROL_SIZE-1:0] SIZE_B_K_IN,

  input      [DATA_SIZE-1:0] DATA_A_IN,
  input      [DATA_SIZE-1:0] DATA_B_IN,
  output reg [DATA_SIZE-1:0] DATA_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [3:0] {
    STARTER_STATE,
    INPUT_I_STATE,
    INPUT_J_STATE,
    INPUT_K_STATE,
    ENDER_I_STATE,
    ENDER_J_STATE,
    ENDER_K_STATE,
    CLEAN_I_STATE,
    CLEAN_J_STATE,
    CLEAN_K_STATE,
    SCALAR_MULTIPLIER_I_STATE,
    SCALAR_MULTIPLIER_J_STATE,
    SCALAR_MULTIPLIER_K_STATE,
    SCALAR_ADDER_I_STATE,
    SCALAR_ADDER_J_STATE,
    SCALAR_ADDER_K_STATE
  } convolution_ctrl_fsm;

  // Buffer

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  convolution_ctrl_fsm                    convolution_ctrl_fsm_int = STARTER_STATE;

  // Buffer
  tensor_buffer                           tensor_a_int;
  tensor_buffer                           tensor_b_int;

  // Control Internal
  reg                  [CONTROL_SIZE-1:0] index_i_loop;
  reg                  [CONTROL_SIZE-1:0] index_j_loop;
  reg                  [CONTROL_SIZE-1:0] index_k_loop;
  reg                  [CONTROL_SIZE-1:0] index_m_loop;
  reg                  [CONTROL_SIZE-1:0] index_n_loop;
  reg                  [CONTROL_SIZE-1:0] index_p_loop;

  reg                                     data_a_in_i_convolution_int;
  reg                                     data_a_in_j_convolution_int;
  reg                                     data_a_in_k_convolution_int;
  reg                                     data_b_in_i_convolution_int;
  reg                                     data_b_in_j_convolution_int;
  reg                                     data_b_in_k_convolution_int;

  // SCALAR ADDER
  // CONTROL
  reg                                     start_scalar_float_adder;
  wire                                    ready_scalar_float_adder;

  reg                                     operation_scalar_float_adder;

  // DATA
  reg                  [   DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  reg                  [   DATA_SIZE-1:0] data_b_in_scalar_float_adder;

  wire                 [   DATA_SIZE-1:0] data_out_scalar_float_adder;
  wire                                    overflow_out_scalar_float_adder;

  // SCALAR MULTIPLIER
  // CONTROL
  reg                                     start_scalar_float_multiplier;
  wire                                    ready_scalar_float_multiplier;

  // DATA
  reg                  [   DATA_SIZE-1:0] data_a_in_scalar_float_multiplier;
  reg                  [   DATA_SIZE-1:0] data_b_in_scalar_float_multiplier;

  wire                 [   DATA_SIZE-1:0] data_out_scalar_float_multiplier;
  wire                                    overflow_out_scalar_float_multiplier;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = DATA_A_IN · DATA_B_IN

  // CONTROL
  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      DATA_OUT                          <= ZERO_DATA;

      // Control Outputs
      READY                             <= 1'b0;

      DATA_I_ENABLE                     <= 1'b0;
      DATA_J_ENABLE                     <= 1'b0;
      DATA_K_ENABLE                     <= 1'b0;

      DATA_OUT_I_ENABLE                 <= 1'b0;
      DATA_OUT_J_ENABLE                 <= 1'b0;
      DATA_OUT_K_ENABLE                 <= 1'b0;

      // Control Internal
      start_scalar_float_adder          <= 1'b0;
      start_scalar_float_multiplier     <= 1'b0;

      operation_scalar_float_adder      <= 1'b0;

      index_i_loop                      <= ZERO_CONTROL;
      index_j_loop                      <= ZERO_CONTROL;
      index_k_loop                      <= ZERO_CONTROL;
      index_m_loop                      <= ZERO_CONTROL;
      index_n_loop                      <= ZERO_CONTROL;
      index_p_loop                      <= ZERO_CONTROL;

      data_a_in_i_convolution_int       <= 1'b0;
      data_a_in_j_convolution_int       <= 1'b0;
      data_a_in_k_convolution_int       <= 1'b0;
      data_b_in_i_convolution_int       <= 1'b0;
      data_b_in_j_convolution_int       <= 1'b0;
      data_b_in_k_convolution_int       <= 1'b0;

      // Data Internal
      data_a_in_scalar_float_adder      <= ZERO_DATA;
      data_b_in_scalar_float_adder      <= ZERO_DATA;

      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;

    end else begin
      case (convolution_ctrl_fsm_int)
        STARTER_STATE: begin  // STEP 0
          // Control Outputs
          DATA_OUT_I_ENABLE <= 1'b0;
          DATA_OUT_J_ENABLE <= 1'b0;
          DATA_OUT_K_ENABLE <= 1'b0;

          if (START == 1'b1) begin
            if ((SIZE_A_I_IN == SIZE_B_I_IN) && (SIZE_A_K_IN == SIZE_B_J_IN)) begin
              // Control Outputs
              DATA_I_ENABLE            <= 1'b1;
              DATA_J_ENABLE            <= 1'b1;
              DATA_K_ENABLE            <= 1'b1;

              // Control Internal
              index_i_loop             <= ZERO_CONTROL;
              index_j_loop             <= ZERO_CONTROL;
              index_k_loop             <= ZERO_CONTROL;
              index_m_loop             <= ZERO_CONTROL;
              index_n_loop             <= ZERO_CONTROL;
              index_p_loop             <= ZERO_CONTROL;

              // FSM Control
              convolution_ctrl_fsm_int <= INPUT_I_STATE;
            end else begin
              // Control Outputs
              READY <= 1'b1;
            end
          end else begin
            // Control Outputs
            READY         <= 1'b0;

            DATA_I_ENABLE <= 1'b0;
            DATA_J_ENABLE <= 1'b0;
            DATA_K_ENABLE <= 1'b0;
          end

        end
        INPUT_I_STATE: begin  // STEP 1

          if ((DATA_A_IN_I_ENABLE == 1'b1) && (DATA_A_IN_J_ENABLE == 1'b1) && (DATA_A_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_a_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= DATA_A_IN;

            // Control Internal
            data_a_in_i_convolution_int                                          <= 1'b1;
            data_a_in_j_convolution_int                                          <= 1'b1;
            data_a_in_k_convolution_int                                          <= 1'b1;
          end

          if ((DATA_B_IN_I_ENABLE == 1'b1) && (DATA_B_IN_J_ENABLE == 1'b1) && (DATA_B_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_b_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= DATA_B_IN;

            // Control Internal
            data_b_in_i_convolution_int                                          <= 1'b1;
            data_b_in_j_convolution_int                                          <= 1'b1;
            data_b_in_k_convolution_int                                          <= 1'b1;
          end

          // Control Outputs
          DATA_I_ENABLE <= 1'b0;
          DATA_J_ENABLE <= 1'b0;
          DATA_K_ENABLE <= 1'b0;

          if (data_a_in_i_convolution_int == 1'b1 && data_a_in_j_convolution_int == 1'b1 && data_a_in_k_convolution_int == 1'b1 && data_b_in_i_convolution_int == 1'b1 && data_b_in_j_convolution_int == 1'b1 && data_b_in_k_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_i_convolution_int <= 1'b0;
            data_a_in_j_convolution_int <= 1'b0;
            data_a_in_k_convolution_int <= 1'b0;
            data_b_in_i_convolution_int <= 1'b0;
            data_b_in_j_convolution_int <= 1'b0;
            data_b_in_k_convolution_int <= 1'b0;

            // FSM Control
            convolution_ctrl_fsm_int    <= ENDER_K_STATE;
          end

        end
        INPUT_J_STATE: begin  // STEP 2

          if ((DATA_A_IN_J_ENABLE == 1'b1) && (DATA_A_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_a_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= DATA_A_IN;

            // Control Internal
            data_a_in_j_convolution_int                                          <= 1'b1;
            data_a_in_k_convolution_int                                          <= 1'b1;
          end

          if ((DATA_B_IN_J_ENABLE == 1'b1) && (DATA_B_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_b_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= DATA_B_IN;

            // Control Internal
            data_b_in_j_convolution_int                                          <= 1'b1;
            data_b_in_k_convolution_int                                          <= 1'b1;
          end

          // Control Outputs
          DATA_J_ENABLE <= 1'b0;
          DATA_K_ENABLE <= 1'b0;

          if (data_a_in_j_convolution_int == 1'b1 && data_a_in_k_convolution_int == 1'b1 && data_b_in_j_convolution_int == 1'b1 && data_b_in_k_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_j_convolution_int <= 1'b0;
            data_a_in_k_convolution_int <= 1'b0;
            data_b_in_j_convolution_int <= 1'b0;
            data_b_in_k_convolution_int <= 1'b0;

            // FSM Control
            if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= ENDER_J_STATE;
            end else begin
              convolution_ctrl_fsm_int <= ENDER_K_STATE;
            end
          end

        end
        INPUT_K_STATE: begin  // STEP 3

          if (DATA_A_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_a_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= DATA_A_IN;

            // Control Internal
            data_a_in_k_convolution_int                                          <= 1'b1;
          end

          if (DATA_B_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_b_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= DATA_B_IN;

            // Control Internal
            data_b_in_k_convolution_int                                          <= 1'b1;
          end

          // Control Outputs
          DATA_K_ENABLE <= 1'b0;

          if (data_a_in_k_convolution_int == 1'b1 && data_b_in_k_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_k_convolution_int <= 1'b0;
            data_b_in_k_convolution_int <= 1'b0;

            // FSM Control
            if (index_j_loop == SIZE_A_J_IN - ONE_CONTROL && index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= ENDER_I_STATE;
            end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= ENDER_J_STATE;
            end else begin
              convolution_ctrl_fsm_int <= ENDER_K_STATE;
            end
          end

        end
        ENDER_I_STATE: begin  // STEP 4

          if ((index_i_loop == SIZE_A_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            index_i_loop             <= ZERO_CONTROL;
            index_j_loop             <= ZERO_CONTROL;
            index_k_loop             <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= CLEAN_I_STATE;
          end else if ((index_i_loop < SIZE_A_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            DATA_I_ENABLE            <= 1'b1;
            DATA_J_ENABLE            <= 1'b1;
            DATA_K_ENABLE            <= 1'b1;

            // Control Internal
            index_i_loop             <= index_i_loop + ONE_CONTROL;
            index_j_loop             <= ZERO_CONTROL;
            index_k_loop             <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= INPUT_I_STATE;
          end

        end
        ENDER_J_STATE: begin  // STEP 5

          if ((index_j_loop < SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            DATA_J_ENABLE            <= 1'b1;
            DATA_K_ENABLE            <= 1'b1;

            // Control Internal
            index_j_loop             <= index_j_loop + ONE_CONTROL;
            index_k_loop             <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= INPUT_J_STATE;
          end

        end
        ENDER_K_STATE: begin  // STEP 6

          if (index_k_loop < SIZE_B_K_IN - ONE_CONTROL) begin
            DATA_K_ENABLE            <= 1'b1;

            // Control Internal
            index_k_loop             <= index_k_loop + ONE_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= INPUT_K_STATE;
          end

        end
        CLEAN_I_STATE: begin  // STEP 7

          // Data Inputs
          data_a_in_scalar_float_multiplier <= tensor_a_int[tensor_index(index_m_loop, index_n_loop, index_p_loop)];
          data_b_in_scalar_float_multiplier <= tensor_b_int[tensor_index(index_i_loop-index_m_loop, index_j_loop-index_n_loop, index_k_loop-index_p_loop)];

          // Control Outputs
          DATA_I_ENABLE                     <= 1'b0;
          DATA_J_ENABLE                     <= 1'b0;
          DATA_K_ENABLE                     <= 1'b0;

          DATA_OUT_I_ENABLE                 <= 1'b0;
          DATA_OUT_J_ENABLE                 <= 1'b0;
          DATA_OUT_K_ENABLE                 <= 1'b0;

          // Control Internal
          start_scalar_float_multiplier     <= 1'b1;

          // FSM Control
          if ((index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            convolution_ctrl_fsm_int <= SCALAR_MULTIPLIER_I_STATE;
          end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
            convolution_ctrl_fsm_int <= SCALAR_MULTIPLIER_J_STATE;
          end else begin
            convolution_ctrl_fsm_int <= SCALAR_MULTIPLIER_K_STATE;
          end

        end
        CLEAN_J_STATE: begin  // STEP 8

          // Data Inputs
          data_a_in_scalar_float_multiplier <= tensor_a_int[tensor_index(index_m_loop, index_n_loop, index_p_loop)];
          data_b_in_scalar_float_multiplier <= tensor_b_int[tensor_index(index_i_loop-index_m_loop, index_j_loop-index_n_loop, index_k_loop-index_p_loop)];

          // Control Outputs
          DATA_J_ENABLE                     <= 1'b0;
          DATA_K_ENABLE                     <= 1'b0;

          DATA_OUT_J_ENABLE                 <= 1'b0;
          DATA_OUT_K_ENABLE                 <= 1'b0;

          // Control Internal
          start_scalar_float_multiplier     <= 1'b1;

          // FSM Control
          if ((index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            convolution_ctrl_fsm_int <= SCALAR_MULTIPLIER_I_STATE;
          end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
            convolution_ctrl_fsm_int <= SCALAR_MULTIPLIER_J_STATE;
          end else begin
            convolution_ctrl_fsm_int <= SCALAR_MULTIPLIER_K_STATE;
          end

        end
        CLEAN_K_STATE: begin  // STEP 9

          // Data Inputs
          data_a_in_scalar_float_multiplier <= tensor_a_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];
          data_b_in_scalar_float_multiplier <= tensor_b_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];

          // Control Outputs
          DATA_K_ENABLE                     <= 1'b0;

          DATA_OUT_K_ENABLE                 <= 1'b0;

          // Control Internal
          start_scalar_float_multiplier     <= 1'b1;

          // FSM Control
          if ((index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            convolution_ctrl_fsm_int <= SCALAR_MULTIPLIER_I_STATE;
          end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
            convolution_ctrl_fsm_int <= SCALAR_MULTIPLIER_J_STATE;
          end else begin
            convolution_ctrl_fsm_int <= SCALAR_MULTIPLIER_K_STATE;
          end

        end
        SCALAR_MULTIPLIER_I_STATE: begin  // STEP 10

          if (ready_scalar_float_multiplier == 1'b1) begin
            // Control Internal
            start_scalar_float_adder     <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (index_m_loop == ZERO_CONTROL) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            convolution_ctrl_fsm_int <= SCALAR_ADDER_I_STATE;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        SCALAR_MULTIPLIER_J_STATE: begin  // STEP 11

          if (ready_scalar_float_multiplier == 1'b1) begin
            // Control Internal
            start_scalar_float_adder     <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (index_n_loop == ZERO_CONTROL) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            convolution_ctrl_fsm_int <= SCALAR_ADDER_J_STATE;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        SCALAR_MULTIPLIER_K_STATE: begin  // STEP 12

          if (ready_scalar_float_multiplier == 1'b1) begin
            // Control Internal
            start_scalar_float_adder     <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (index_p_loop == ZERO_CONTROL) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            convolution_ctrl_fsm_int <= SCALAR_ADDER_K_STATE;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        SCALAR_ADDER_I_STATE: begin  // STEP 13

          if (ready_scalar_float_adder == 1'b1) begin
            if ((index_i_loop == SIZE_A_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
              if (index_m_loop == index_i_loop) begin
                // Data Outputs
                DATA_OUT                 <= data_out_scalar_float_adder;

                // Control Outputs
                DATA_OUT_I_ENABLE        <= 1'b1;
                DATA_OUT_J_ENABLE        <= 1'b1;
                DATA_OUT_K_ENABLE        <= 1'b1;

                READY                    <= 1'b1;

                // Control Internal
                index_i_loop             <= ZERO_CONTROL;
                index_j_loop             <= ZERO_CONTROL;
                index_k_loop             <= ZERO_CONTROL;
                index_m_loop             <= ZERO_CONTROL;

                // FSM Control
                convolution_ctrl_fsm_int <= STARTER_STATE;
              end else begin
                // Control Internal
                index_m_loop             <= index_m_loop + ONE_CONTROL;

                // FSM Control
                convolution_ctrl_fsm_int <= CLEAN_I_STATE;
              end
            end else if ((index_i_loop < SIZE_A_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
              if (index_m_loop == index_i_loop) begin
                // Data Outputs
                DATA_OUT          <= data_out_scalar_float_adder;

                // Control Outputs
                DATA_OUT_I_ENABLE <= 1'b1;
                DATA_OUT_J_ENABLE <= 1'b1;
                DATA_OUT_K_ENABLE <= 1'b1;

                // Control Internal
                index_i_loop      <= index_i_loop + ONE_CONTROL;
                index_j_loop      <= ZERO_CONTROL;
                index_k_loop      <= ZERO_CONTROL;
                index_m_loop      <= ZERO_CONTROL;
              end else begin
                // Control Internal
                index_m_loop <= index_m_loop + ONE_CONTROL;
              end

              // FSM Control
              convolution_ctrl_fsm_int <= CLEAN_I_STATE;
            end
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        SCALAR_ADDER_J_STATE: begin  // STEP 14

          if (ready_scalar_float_adder == 1'b1) begin
            if ((index_j_loop < SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
              if (index_n_loop == index_j_loop) begin
                // Data Outputs
                DATA_OUT          <= data_out_scalar_float_adder;

                // Control Outputs
                DATA_OUT_J_ENABLE <= 1'b1;
                DATA_OUT_K_ENABLE <= 1'b1;

                // Control Internal
                index_j_loop      <= index_j_loop + ONE_CONTROL;
                index_k_loop      <= ZERO_CONTROL;
                index_n_loop      <= ZERO_CONTROL;
              end else begin
                // Control Internal
                index_n_loop <= index_n_loop + ONE_CONTROL;
              end

              // FSM Control
              convolution_ctrl_fsm_int <= CLEAN_J_STATE;
            end
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        SCALAR_ADDER_K_STATE: begin  // STEP 15

          if (ready_scalar_float_adder == 1'b1) begin
            if (index_k_loop < SIZE_B_K_IN - ONE_CONTROL) begin
              if (index_p_loop == index_k_loop) begin
                // Data Outputs
                DATA_OUT          <= data_out_scalar_float_adder;

                // Control Outputs
                DATA_OUT_K_ENABLE <= 1'b1;

                // Control Internal
                index_k_loop      <= index_k_loop + ONE_CONTROL;
                index_p_loop      <= ZERO_CONTROL;
              end else begin
                // Control Internal
                index_p_loop <= index_p_loop + ONE_CONTROL;
              end

              // FSM Control
              convolution_ctrl_fsm_int <= CLEAN_K_STATE;
            end
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          convolution_ctrl_fsm_int <= STARTER_STATE;
        end
      endcase
    end
  end

  // SCALAR ADDER
  accelerator_scalar_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_adder (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_scalar_float_adder),
    .READY(ready_scalar_float_adder),

    .OPERATION(operation_scalar_float_adder),

    // DATA
    .DATA_A_IN(data_a_in_scalar_float_adder),
    .DATA_B_IN(data_b_in_scalar_float_adder),

    .DATA_OUT    (data_out_scalar_float_adder),
    .OVERFLOW_OUT(overflow_out_scalar_float_adder)
  );

  // SCALAR MULTIPLIER
  accelerator_scalar_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) scalar_float_multiplier (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_scalar_float_multiplier),
    .READY(ready_scalar_float_multiplier),

    // DATA
    .DATA_A_IN(data_a_in_scalar_float_multiplier),
    .DATA_B_IN(data_b_in_scalar_float_multiplier),

    .DATA_OUT    (data_out_scalar_float_multiplier),
    .OVERFLOW_OUT(overflow_out_scalar_float_multiplier)
  );

endmodule
