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

module accelerator_hidden_gate_vector #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input S_IN_ENABLE,
  input O_IN_ENABLE,

  output reg S_OUT_ENABLE,
  output reg O_OUT_ENABLE,

  output reg H_OUT_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_L_IN,

  input [DATA_SIZE-1:0] S_IN,
  input [DATA_SIZE-1:0] O_IN,

  output reg [DATA_SIZE-1:0] H_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // S_IN [L]
  // O_IN [L]

  // Outputs:
  // H_OUT [L]

  // States:
  // INPUT_S_STATE, CLEAN_IN_S_STATE
  // INPUT_O_STATE, CLEAN_IN_O_STATE

  // OUTPUT_L_STATE, CLEAN_OUT_L_STATE

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  typedef enum logic [1:0] {
    STARTER_STATE,
    INPUT_STATE,
    CLEAN_STATE
  } controller_in_fsm;

  // Ops
  typedef enum logic [1:0] {
    STARTER_VECTOR_TANH_STATE,
    INPUT_VECTOR_TANH_STATE,
    CLEAN_VECTOR_TANH_STATE
  } controller_vector_tanh_fsm;

  typedef enum logic [1:0] {
    STARTER_VECTOR_FLOAT_MULTIPLIER_STATE,
    INPUT_VECTOR_FLOAT_MULTIPLIER_STATE,
    CLEAN_VECTOR_FLOAT_MULTIPLIER_STATE
  } controller_vector_float_multiplier_fsm;

  // Output
  typedef enum logic [1:0] {
    STARTER_H_OUT_STATE,
    CLEAN_H_OUT_L_STATE,
    OUTPUT_H_OUT_L_STATE
  } controller_h_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  controller_in_fsm                                         controller_in_fsm_int = STARTER_STATE;

  // Ops
  controller_vector_tanh_fsm                                controller_vector_tanh_fsm_int = STARTER_VECTOR_TANH_STATE;
  controller_vector_float_multiplier_fsm                    controller_vector_float_multiplier_fsm_int = STARTER_VECTOR_FLOAT_MULTIPLIER_STATE;

  // Output
  controller_h_out_fsm                                      controller_h_out_fsm_int = STARTER_H_OUT_STATE;

  // Buffer
  // Input
  vector_buffer                                             vector_s_in_int;
  vector_buffer                                             vector_o_in_int;

  // Ops
  wire vector_buffer                                        vector_operation_int;

  // Output
  vector_buffer                                             vector_h_out_int;

  // Control Internal - Index
  // Input
  reg                                    [CONTROL_SIZE-1:0] index_l_in_loop;

  // Ops
  reg                                    [CONTROL_SIZE-1:0] index_vector_tanh_loop;
  reg                                    [CONTROL_SIZE-1:0] index_vector_float_multiplier_loop;

  // Output
  reg                                    [CONTROL_SIZE-1:0] index_l_h_out_loop;

  // Control Internal - Enable
  // Input
  reg                                                       data_s_in_enable_int;
  reg                                                       data_o_in_enable_int;

  reg                                                       data_in_enable_int;

  // Ops
  reg                                                       data_vector_float_multiplier_enable_int;
  reg                                                       data_vector_tanh_enable_int;

  // VECTOR MULTIPLIER
  // CONTROL
  reg                                                       start_vector_float_multiplier;
  wire                                                      ready_vector_float_multiplier;

  reg                                                       data_a_in_enable_vector_float_multiplier;
  reg                                                       data_b_in_enable_vector_float_multiplier;

  wire                                                      data_out_enable_vector_float_multiplier;

  // DATA
  reg                                    [CONTROL_SIZE-1:0] size_in_vector_float_multiplier;
  reg                                    [   DATA_SIZE-1:0] data_a_in_vector_float_multiplier;
  reg                                    [   DATA_SIZE-1:0] data_b_in_vector_float_multiplier;
  wire                                   [   DATA_SIZE-1:0] data_out_vector_float_multiplier;

  // VECTOR TANH
  // CONTROL
  reg                                                       start_vector_tanh;
  wire                                                      ready_vector_tanh;

  reg                                                       data_in_enable_vector_tanh;

  wire                                                      data_out_enable_vector_tanh;

  // DATA
  reg                                    [CONTROL_SIZE-1:0] size_in_vector_tanh;
  reg                                    [   DATA_SIZE-1:0] data_in_vector_tanh;
  wire                                   [   DATA_SIZE-1:0] data_out_vector_tanh;

  // Resolve independent process drivers as in std_logic.
  vector_buffer                                             vector_operation_int_vector_tanh_driver;
  vector_buffer                                             vector_operation_int_vector_float_multiplier_driver;
  assign vector_operation_int = vector_operation_int_vector_tanh_driver;
  assign vector_operation_int = vector_operation_int_vector_float_multiplier_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // h(t;l) = o(t;l) o tanh(s(t;l))

  // h(t=0;l) = 0; h(t;l=0) = 0

  // INPUT CONTROL
  always @(posedge CLK or negedge RST) begin : in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      S_OUT_ENABLE         <= 1'b0;
      O_OUT_ENABLE         <= 1'b0;

      // Control Internal
      index_l_in_loop      <= ZERO_CONTROL;

      data_s_in_enable_int <= 1'b0;
      data_o_in_enable_int <= 1'b0;

      data_in_enable_int   <= 1'b0;

    end else begin
      case (controller_in_fsm_int)
        STARTER_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            S_OUT_ENABLE          <= 1'b1;
            O_OUT_ENABLE          <= 1'b1;

            // Control Internal
            index_l_in_loop       <= ZERO_CONTROL;

            data_s_in_enable_int  <= 1'b0;
            data_o_in_enable_int  <= 1'b0;

            data_in_enable_int    <= 1'b0;

            // FSM Control
            controller_in_fsm_int <= INPUT_STATE;
          end else begin
            // Control Outputs
            S_OUT_ENABLE <= 1'b0;
            O_OUT_ENABLE <= 1'b0;
          end

        end
        INPUT_STATE: begin  // STEP 1 s,o

          if (S_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_s_in_int[index_l_in_loop] <= S_IN;

            // Control Internal
            data_s_in_enable_int             <= 1'b1;
          end

          if (O_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_o_in_int[index_l_in_loop] <= O_IN;

            // Control Internal
            data_o_in_enable_int             <= 1'b1;
          end

          // Control Outputs
          S_OUT_ENABLE <= 1'b0;
          O_OUT_ENABLE <= 1'b0;

          if (data_s_in_enable_int == 1'b1 && data_o_in_enable_int == 1'b1) begin
            // Control Internal
            data_s_in_enable_int  <= 1'b0;
            data_o_in_enable_int  <= 1'b0;

            // FSM Control
            controller_in_fsm_int <= CLEAN_STATE;
          end

        end
        CLEAN_STATE: begin  // STEP 2

          if (index_l_in_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            S_OUT_ENABLE          <= 1'b1;
            O_OUT_ENABLE          <= 1'b1;

            // Control Internal
            index_l_in_loop       <= ZERO_CONTROL;

            data_in_enable_int    <= 1'b1;

            // FSM Control
            controller_in_fsm_int <= STARTER_STATE;
          end else if (index_l_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            S_OUT_ENABLE          <= 1'b1;
            O_OUT_ENABLE          <= 1'b1;

            // Control Internal
            index_l_in_loop       <= index_l_in_loop + ONE_CONTROL;

            // FSM Control
            controller_in_fsm_int <= INPUT_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_in_fsm_int <= STARTER_STATE;
        end
      endcase
    end
  end

  // OPS CONTROL
  always @(posedge CLK or negedge RST) begin : vector_tanh_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_in_enable_vector_tanh  <= 1'b0;

      data_vector_tanh_enable_int <= 1'b0;

      index_vector_tanh_loop      <= ZERO_CONTROL;

    end else begin
      case (controller_vector_tanh_fsm_int)
        STARTER_VECTOR_TANH_STATE: begin  // STEP 0
          // Control Internal
          data_in_enable_vector_tanh  <= 1'b0;

          data_vector_tanh_enable_int <= 1'b0;

          if (data_s_in_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_tanh            <= SIZE_L_IN;

            // Control Internal
            index_vector_tanh_loop         <= ZERO_CONTROL;

            // FSM Control
            controller_vector_tanh_fsm_int <= INPUT_VECTOR_TANH_STATE;
          end

        end
        INPUT_VECTOR_TANH_STATE: begin  // STEP 5

          // Data Inputs
          data_in_vector_tanh <= vector_operation_int[index_vector_tanh_loop];

          // Control Internal
          if (index_vector_tanh_loop == ZERO_CONTROL) begin
            start_vector_tanh <= 1'b1;
          end

          data_in_enable_vector_tanh     <= 1'b1;

          // FSM Control
          controller_vector_tanh_fsm_int <= CLEAN_VECTOR_TANH_STATE;

        end
        CLEAN_VECTOR_TANH_STATE: begin  // STEP 7

          if (data_out_enable_vector_tanh == 1'b1 && data_out_enable_vector_tanh == 1'b1) begin
            if (index_vector_tanh_loop == SIZE_L_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_tanh_driver[index_vector_tanh_loop] <= data_out_vector_tanh;

              // Control Internal
              data_vector_tanh_enable_int                                     <= 1'b1;

              index_vector_tanh_loop                                          <= ZERO_CONTROL;

              // FSM Control
              controller_vector_tanh_fsm_int                                  <= STARTER_VECTOR_TANH_STATE;
            end else if (index_vector_tanh_loop < SIZE_L_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_tanh_driver[index_vector_tanh_loop] <= data_out_vector_tanh;

              // Control Internal
              index_vector_tanh_loop                                          <= index_vector_tanh_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_tanh_fsm_int                                  <= INPUT_VECTOR_TANH_STATE;
            end
          end else begin
            // Control Internal
            start_vector_tanh          <= 1'b0;

            data_in_enable_vector_tanh <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_tanh_fsm_int <= STARTER_VECTOR_TANH_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : vector_float_multiplier_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_float_multiplier <= 1'b0;
      data_b_in_enable_vector_float_multiplier <= 1'b0;

      data_vector_float_multiplier_enable_int  <= 1'b0;

      index_vector_float_multiplier_loop       <= ZERO_CONTROL;

    end else begin
      case (controller_vector_float_multiplier_fsm_int)
        STARTER_VECTOR_FLOAT_MULTIPLIER_STATE: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_float_multiplier <= 1'b0;
          data_b_in_enable_vector_float_multiplier <= 1'b0;

          data_vector_float_multiplier_enable_int  <= 1'b0;

          if (data_o_in_enable_int == 1'b1 && data_vector_tanh_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_float_multiplier            <= SIZE_L_IN;

            // Control Internal
            index_vector_float_multiplier_loop         <= ZERO_CONTROL;

            // FSM Control
            controller_vector_float_multiplier_fsm_int <= INPUT_VECTOR_FLOAT_MULTIPLIER_STATE;
          end

        end
        INPUT_VECTOR_FLOAT_MULTIPLIER_STATE: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_float_multiplier <= vector_operation_int[index_vector_float_multiplier_loop];
          data_b_in_vector_float_multiplier <= vector_operation_int[index_vector_float_multiplier_loop];

          // Control Internal
          if (index_vector_float_multiplier_loop == ZERO_CONTROL) begin
            start_vector_float_multiplier <= 1'b1;
          end

          data_a_in_enable_vector_float_multiplier   <= 1'b1;
          data_b_in_enable_vector_float_multiplier   <= 1'b1;

          // FSM Control
          controller_vector_float_multiplier_fsm_int <= CLEAN_VECTOR_FLOAT_MULTIPLIER_STATE;

        end
        CLEAN_VECTOR_FLOAT_MULTIPLIER_STATE: begin  // STEP 7

          if (data_out_enable_vector_float_multiplier == 1'b1 && data_out_enable_vector_float_multiplier == 1'b1) begin
            if (index_vector_float_multiplier_loop == SIZE_L_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_multiplier_driver[index_vector_float_multiplier_loop] <= data_out_vector_float_multiplier;

              // Control Internal
              data_vector_float_multiplier_enable_int                                                 <= 1'b1;

              index_vector_float_multiplier_loop                                                      <= ZERO_CONTROL;

              // FSM Control
              controller_vector_float_multiplier_fsm_int                                              <= STARTER_VECTOR_FLOAT_MULTIPLIER_STATE;
            end else if (index_vector_float_multiplier_loop < SIZE_L_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_multiplier_driver[index_vector_float_multiplier_loop] <= data_out_vector_float_multiplier;

              // Control Internal
              index_vector_float_multiplier_loop                                                      <= index_vector_float_multiplier_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_float_multiplier_fsm_int                                              <= INPUT_VECTOR_FLOAT_MULTIPLIER_STATE;
            end
          end else begin
            // Control Internal
            start_vector_float_multiplier            <= 1'b0;

            data_a_in_enable_vector_float_multiplier <= 1'b0;
            data_b_in_enable_vector_float_multiplier <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_float_multiplier_fsm_int <= STARTER_VECTOR_FLOAT_MULTIPLIER_STATE;
        end
      endcase
    end
  end

  // OUTPUT CONTROL
  always @(posedge CLK or negedge RST) begin : h_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      H_OUT              <= ZERO_DATA;

      // Control Outputs
      READY              <= 1'b0;

      H_OUT_ENABLE       <= 1'b0;

      // Control Internal
      index_l_h_out_loop <= ZERO_CONTROL;

    end else begin
      case (controller_h_out_fsm_int)
        STARTER_H_OUT_STATE: begin  // STEP 0
          if (data_in_enable_int == 1'b1) begin
            // Data Internal

            // Control Internal
            index_l_h_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= CLEAN_H_OUT_L_STATE;
          end

        end
        CLEAN_H_OUT_L_STATE: begin  // STEP 1
          // Control Outputs
          H_OUT_ENABLE             <= 1'b0;

          // FSM Control
          controller_h_out_fsm_int <= OUTPUT_H_OUT_L_STATE;

        end
        OUTPUT_H_OUT_L_STATE: begin  // STEP 2

          if (index_l_h_out_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Data Outputs
            H_OUT                    <= vector_h_out_int[index_l_h_out_loop];

            // Control Outputs
            READY                    <= 1'b1;

            H_OUT_ENABLE             <= 1'b1;

            // Control Internal
            index_l_h_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STARTER_H_OUT_STATE;
          end else if (index_l_h_out_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Data Outputs
            H_OUT                    <= vector_h_out_int[index_l_h_out_loop];

            // Control Outputs
            H_OUT_ENABLE             <= 1'b1;

            // Control Internal
            index_l_h_out_loop       <= index_l_h_out_loop + ONE_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= CLEAN_H_OUT_L_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_h_out_fsm_int <= STARTER_H_OUT_STATE;
        end
      endcase
    end
  end

  // VECTOR MULTIPLIER
  accelerator_vector_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_float_multiplier (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_float_multiplier),
    .READY(ready_vector_float_multiplier),

    .DATA_A_IN_ENABLE(data_a_in_enable_vector_float_multiplier),
    .DATA_B_IN_ENABLE(data_b_in_enable_vector_float_multiplier),

    .DATA_OUT_ENABLE(data_out_enable_vector_float_multiplier),

    // DATA
    .SIZE_IN  (size_in_vector_float_multiplier),
    .DATA_A_IN(data_a_in_vector_float_multiplier),
    .DATA_B_IN(data_b_in_vector_float_multiplier),
    .DATA_OUT (data_out_vector_float_multiplier)
  );

  // VECTOR TANH
  accelerator_vector_tanh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_tanh_function (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_tanh),
    .READY(ready_vector_tanh),

    .DATA_IN_ENABLE(data_in_enable_vector_tanh),

    .DATA_OUT_ENABLE(data_out_enable_vector_tanh),

    // DATA
    .SIZE_IN (size_in_vector_tanh),
    .DATA_IN (data_in_vector_tanh),
    .DATA_OUT(data_out_vector_tanh)
  );

endmodule
