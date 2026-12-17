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

module accelerator_state_gate_vector #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input I_IN_ENABLE,
  input F_IN_ENABLE,
  input A_IN_ENABLE,

  output reg I_OUT_ENABLE,
  output reg F_OUT_ENABLE,
  output reg A_OUT_ENABLE,

  input S_IN_ENABLE,

  output wire S_OUT_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_L_IN,

  input [DATA_SIZE-1:0] S_IN,
  input [DATA_SIZE-1:0] I_IN,
  input [DATA_SIZE-1:0] F_IN,
  input [DATA_SIZE-1:0] A_IN,

  output reg [DATA_SIZE-1:0] S_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // A_IN [L]
  // I_IN [L]
  // F_IN [L]
  // S_IN [L]

  // Outputs:
  // S_OUT [L]

  // States:
  // INPUT_L_STATE, CLEAN_IN_L_STATE

  // OUTPUT_L_STATE, CLEAN_OUT_L_STATE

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
    STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER_STATE,
    INPUT_FIRST_VECTOR_FLOAT_MULTIPLIER_STATE,
    CLEAN_FIRST_VECTOR_FLOAT_MULTIPLIER_STATE
  } controller_first_vector_float_multiplier_fsm;

  typedef enum logic [1:0] {
    STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER_STATE,
    INPUT_SECOND_VECTOR_FLOAT_MULTIPLIER_STATE,
    CLEAN_SECOND_VECTOR_FLOAT_MULTIPLIER_STATE
  } controller_second_vector_float_multiplier_fsm;

  typedef enum logic [1:0] {
    STARTER_VECTOR_FLOAT_ADDER_STATE,
    INPUT_VECTOR_FLOAT_ADDER_STATE,
    CLEAN_VECTOR_FLOAT_ADDER_STATE
  } controller_vector_float_adder_fsm;

  // Output
  typedef enum logic [1:0] {
    STARTER_S_OUT_STATE,
    CLEAN_S_OUT_L_STATE,
    OUTPUT_S_OUT_L_STATE
  } controller_s_out_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  // Input
  controller_in_fsm                                                controller_in_fsm_int = STARTER_STATE;

  // Ops
  controller_first_vector_float_multiplier_fsm                     controller_first_vector_float_multiplier_fsm_int = STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER_STATE;
  controller_second_vector_float_multiplier_fsm                    controller_second_vector_float_multiplier_fsm_int = STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER_STATE;
  controller_vector_float_adder_fsm                                controller_vector_float_adder_fsm_int = STARTER_VECTOR_FLOAT_ADDER_STATE;

  // Output
  controller_s_out_fsm                                             controller_s_out_fsm_int = STARTER_S_OUT_STATE;

  // Buffer
  // Input
  vector_buffer                                                    vector_s_in_int;
  vector_buffer                                                    vector_i_in_int;
  vector_buffer                                                    vector_f_in_int;
  vector_buffer                                                    vector_a_in_int;

  // Ops
  wire vector_buffer                                               vector_operation_int;

  // Output
  vector_buffer                                                    vector_s_out_int;

  // Control Internal - Index
  // Input
  reg                                           [CONTROL_SIZE-1:0] index_l_in_loop;

  // Ops
  wire                                          [CONTROL_SIZE-1:0] index_vector_float_multiplier_loop;
  reg                                           [CONTROL_SIZE-1:0] index_vector_float_adder_loop;

  // Output
  reg                                           [CONTROL_SIZE-1:0] index_l_s_out_loop;

  // Control Internal - Enable
  // Input
  reg                                                              data_s_in_enable_int;
  reg                                                              data_i_in_enable_int;
  reg                                                              data_f_in_enable_int;
  reg                                                              data_a_in_enable_int;

  reg                                                              data_in_enable_int;

  // Ops
  reg                                                              data_first_vector_float_multiplier_enable_int;
  reg                                                              data_second_vector_float_multiplier_enable_int;
  reg                                                              data_vector_float_adder_enable_int;

  // VECTOR ADDER
  // CONTROL
  reg                                                              start_vector_float_adder;
  wire                                                             ready_vector_float_adder;

  reg                                                              operation_vector_float_adder;

  reg                                                              data_a_in_enable_vector_float_adder;
  reg                                                              data_b_in_enable_vector_float_adder;

  wire                                                             data_out_enable_vector_float_adder;

  // DATA
  reg                                           [CONTROL_SIZE-1:0] size_in_vector_float_adder;
  reg                                           [   DATA_SIZE-1:0] data_a_in_vector_float_adder;
  reg                                           [   DATA_SIZE-1:0] data_b_in_vector_float_adder;
  wire                                          [   DATA_SIZE-1:0] data_out_vector_float_adder;

  // VECTOR MULTIPLIER
  // CONTROL
  wire                                                             start_vector_float_multiplier;
  wire                                                             ready_vector_float_multiplier;

  wire                                                             data_a_in_enable_vector_float_multiplier;
  wire                                                             data_b_in_enable_vector_float_multiplier;

  wire                                                             data_out_enable_vector_float_multiplier;

  // DATA
  wire                                          [CONTROL_SIZE-1:0] size_in_vector_float_multiplier;
  wire                                          [   DATA_SIZE-1:0] data_a_in_vector_float_multiplier;
  wire                                          [   DATA_SIZE-1:0] data_b_in_vector_float_multiplier;
  wire                                          [   DATA_SIZE-1:0] data_out_vector_float_multiplier;

  // Resolve independent process drivers as in std_logic.
  reg                                                              s_out_enable_in_driver;
  reg                                                              s_out_enable_s_out_driver;
  assign S_OUT_ENABLE = s_out_enable_in_driver;
  assign S_OUT_ENABLE = s_out_enable_s_out_driver;
  reg data_a_in_enable_vector_float_multiplier_first_driver;
  reg data_a_in_enable_vector_float_multiplier_second_driver;
  assign data_a_in_enable_vector_float_multiplier = data_a_in_enable_vector_float_multiplier_first_driver;
  assign data_a_in_enable_vector_float_multiplier = data_a_in_enable_vector_float_multiplier_second_driver;
  reg [DATA_SIZE-1:0] data_a_in_vector_float_multiplier_first_driver;
  reg [DATA_SIZE-1:0] data_a_in_vector_float_multiplier_second_driver;
  assign data_a_in_vector_float_multiplier = data_a_in_vector_float_multiplier_first_driver;
  assign data_a_in_vector_float_multiplier = data_a_in_vector_float_multiplier_second_driver;
  reg data_b_in_enable_vector_float_multiplier_first_driver;
  reg data_b_in_enable_vector_float_multiplier_second_driver;
  assign data_b_in_enable_vector_float_multiplier = data_b_in_enable_vector_float_multiplier_first_driver;
  assign data_b_in_enable_vector_float_multiplier = data_b_in_enable_vector_float_multiplier_second_driver;
  reg [DATA_SIZE-1:0] data_b_in_vector_float_multiplier_first_driver;
  reg [DATA_SIZE-1:0] data_b_in_vector_float_multiplier_second_driver;
  assign data_b_in_vector_float_multiplier = data_b_in_vector_float_multiplier_first_driver;
  assign data_b_in_vector_float_multiplier = data_b_in_vector_float_multiplier_second_driver;
  reg [CONTROL_SIZE-1:0] index_vector_float_multiplier_loop_first_driver;
  reg [CONTROL_SIZE-1:0] index_vector_float_multiplier_loop_second_driver;
  assign index_vector_float_multiplier_loop = index_vector_float_multiplier_loop_first_driver;
  assign index_vector_float_multiplier_loop = index_vector_float_multiplier_loop_second_driver;
  reg [CONTROL_SIZE-1:0] size_in_vector_float_multiplier_first_driver;
  reg [CONTROL_SIZE-1:0] size_in_vector_float_multiplier_second_driver;
  assign size_in_vector_float_multiplier = size_in_vector_float_multiplier_first_driver;
  assign size_in_vector_float_multiplier = size_in_vector_float_multiplier_second_driver;
  reg start_vector_float_multiplier_first_driver;
  reg start_vector_float_multiplier_second_driver;
  assign start_vector_float_multiplier = start_vector_float_multiplier_first_driver;
  assign start_vector_float_multiplier = start_vector_float_multiplier_second_driver;
  vector_buffer vector_operation_int_first_driver;
  vector_buffer vector_operation_int_second_driver;
  vector_buffer vector_operation_int_vector_float_adder_driver;
  assign vector_operation_int = vector_operation_int_first_driver;
  assign vector_operation_int = vector_operation_int_second_driver;
  assign vector_operation_int = vector_operation_int_vector_float_adder_driver;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)

  // s(t=0;l) = 0

  // INPUT CONTROL
  always @(posedge CLK or negedge RST) begin : in_fsm
    if (RST == 1'b0) begin
      // Control Outputs
      s_out_enable_in_driver <= 1'b0;
      I_OUT_ENABLE           <= 1'b0;
      F_OUT_ENABLE           <= 1'b0;
      A_OUT_ENABLE           <= 1'b0;

      // Control Internal
      index_l_in_loop        <= ZERO_CONTROL;

      data_s_in_enable_int   <= 1'b0;
      data_i_in_enable_int   <= 1'b0;
      data_f_in_enable_int   <= 1'b0;
      data_a_in_enable_int   <= 1'b0;

      data_in_enable_int     <= 1'b0;

    end else begin
      case (controller_in_fsm_int)
        STARTER_STATE: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            s_out_enable_in_driver <= 1'b1;
            I_OUT_ENABLE           <= 1'b1;
            F_OUT_ENABLE           <= 1'b1;
            A_OUT_ENABLE           <= 1'b1;

            // Control Internal
            index_l_in_loop        <= ZERO_CONTROL;

            data_s_in_enable_int   <= 1'b0;
            data_i_in_enable_int   <= 1'b0;
            data_f_in_enable_int   <= 1'b0;
            data_a_in_enable_int   <= 1'b0;

            data_in_enable_int     <= 1'b0;

            // FSM Control
            controller_in_fsm_int  <= INPUT_STATE;
          end else begin
            // Control Outputs
            s_out_enable_in_driver <= 1'b0;
            I_OUT_ENABLE           <= 1'b0;
            F_OUT_ENABLE           <= 1'b0;
            A_OUT_ENABLE           <= 1'b0;
          end

        end
        INPUT_STATE: begin  // STEP 1 i,f,a

          if (S_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_s_in_int[index_l_in_loop] <= S_IN;

            // Control Internal
            data_s_in_enable_int             <= 1'b1;
          end

          if (I_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_i_in_int[index_l_in_loop] <= I_IN;

            // Control Internal
            data_i_in_enable_int             <= 1'b1;
          end

          if (F_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_f_in_int[index_l_in_loop] <= F_IN;

            // Control Internal
            data_f_in_enable_int             <= 1'b1;
          end

          if (A_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_a_in_int[index_l_in_loop] <= A_IN;

            // Control Internal
            data_a_in_enable_int             <= 1'b1;
          end

          // Control Outputs
          s_out_enable_in_driver <= 1'b0;
          I_OUT_ENABLE           <= 1'b0;
          F_OUT_ENABLE           <= 1'b0;
          A_OUT_ENABLE           <= 1'b0;

          if (data_s_in_enable_int == 1'b1 && data_i_in_enable_int == 1'b1 && data_f_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1) begin
            // Control Internal
            data_s_in_enable_int  <= 1'b0;
            data_i_in_enable_int  <= 1'b0;
            data_f_in_enable_int  <= 1'b0;
            data_a_in_enable_int  <= 1'b0;

            // FSM Control
            controller_in_fsm_int <= CLEAN_STATE;
          end

        end
        CLEAN_STATE: begin  // STEP 2

          if (index_l_in_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            s_out_enable_in_driver <= 1'b1;
            I_OUT_ENABLE           <= 1'b1;
            F_OUT_ENABLE           <= 1'b1;
            A_OUT_ENABLE           <= 1'b1;

            // Control Internal
            index_l_in_loop        <= ZERO_CONTROL;

            data_in_enable_int     <= 1'b1;

            // FSM Control
            controller_in_fsm_int  <= STARTER_STATE;
          end else if (index_l_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            I_OUT_ENABLE           <= 1'b1;
            s_out_enable_in_driver <= 1'b1;
            F_OUT_ENABLE           <= 1'b1;
            A_OUT_ENABLE           <= 1'b1;

            // Control Internal
            index_l_in_loop        <= index_l_in_loop + ONE_CONTROL;

            // FSM Control
            controller_in_fsm_int  <= INPUT_STATE;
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
  always @(posedge CLK or negedge RST) begin : first_vector_float_multiplier_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_float_multiplier_first_driver <= 1'b0;
      data_b_in_enable_vector_float_multiplier_first_driver <= 1'b0;

      data_first_vector_float_multiplier_enable_int         <= 1'b0;

      index_vector_float_multiplier_loop_first_driver       <= ZERO_CONTROL;

    end else begin
      case (controller_first_vector_float_multiplier_fsm_int)
        STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER_STATE: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_float_multiplier_first_driver <= 1'b0;
          data_b_in_enable_vector_float_multiplier_first_driver <= 1'b0;

          data_first_vector_float_multiplier_enable_int         <= 1'b0;

          if (data_f_in_enable_int == 1'b1 && data_s_in_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_float_multiplier_first_driver     <= SIZE_L_IN;

            // Control Internal
            index_vector_float_multiplier_loop_first_driver  <= ZERO_CONTROL;

            // FSM Control
            controller_first_vector_float_multiplier_fsm_int <= INPUT_FIRST_VECTOR_FLOAT_MULTIPLIER_STATE;
          end

        end
        INPUT_FIRST_VECTOR_FLOAT_MULTIPLIER_STATE: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_float_multiplier_first_driver <= vector_operation_int[index_vector_float_multiplier_loop];
          data_b_in_vector_float_multiplier_first_driver <= vector_operation_int[index_vector_float_multiplier_loop];

          // Control Internal
          if (index_vector_float_multiplier_loop == ZERO_CONTROL) begin
            start_vector_float_multiplier_first_driver <= 1'b1;
          end

          data_a_in_enable_vector_float_multiplier_first_driver <= 1'b1;
          data_b_in_enable_vector_float_multiplier_first_driver <= 1'b1;

          // FSM Control
          controller_first_vector_float_multiplier_fsm_int      <= CLEAN_FIRST_VECTOR_FLOAT_MULTIPLIER_STATE;

        end
        CLEAN_FIRST_VECTOR_FLOAT_MULTIPLIER_STATE: begin  // STEP 7

          if (data_out_enable_vector_float_multiplier == 1'b1 && data_out_enable_vector_float_multiplier == 1'b1) begin
            if (index_vector_float_multiplier_loop == SIZE_L_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_first_driver[index_vector_float_multiplier_loop] <= data_out_vector_float_multiplier;

              // Control Internal
              data_first_vector_float_multiplier_enable_int                         <= 1'b1;

              index_vector_float_multiplier_loop_first_driver                       <= ZERO_CONTROL;

              // FSM Control
              controller_first_vector_float_multiplier_fsm_int                      <= STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER_STATE;
            end else if (index_vector_float_multiplier_loop < SIZE_L_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_first_driver[index_vector_float_multiplier_loop] <= data_out_vector_float_multiplier;

              // Control Internal
              index_vector_float_multiplier_loop_first_driver                       <= index_vector_float_multiplier_loop + ONE_CONTROL;

              // FSM Control
              controller_first_vector_float_multiplier_fsm_int                      <= INPUT_FIRST_VECTOR_FLOAT_MULTIPLIER_STATE;
            end
          end else begin
            // Control Internal
            start_vector_float_multiplier_first_driver            <= 1'b0;

            data_a_in_enable_vector_float_multiplier_first_driver <= 1'b0;
            data_b_in_enable_vector_float_multiplier_first_driver <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_first_vector_float_multiplier_fsm_int <= STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : second_vector_float_multiplier_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_float_multiplier_second_driver <= 1'b0;
      data_b_in_enable_vector_float_multiplier_second_driver <= 1'b0;

      data_second_vector_float_multiplier_enable_int         <= 1'b0;

      index_vector_float_multiplier_loop_second_driver       <= ZERO_CONTROL;

    end else begin
      case (controller_second_vector_float_multiplier_fsm_int)
        STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER_STATE: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_float_multiplier_second_driver <= 1'b0;
          data_b_in_enable_vector_float_multiplier_second_driver <= 1'b0;

          data_second_vector_float_multiplier_enable_int         <= 1'b0;

          if (data_i_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1) begin
            // Data Inputs
            size_in_vector_float_multiplier_second_driver     <= SIZE_L_IN;

            // Control Internal
            index_vector_float_multiplier_loop_second_driver  <= ZERO_CONTROL;

            // FSM Control
            controller_second_vector_float_multiplier_fsm_int <= INPUT_SECOND_VECTOR_FLOAT_MULTIPLIER_STATE;
          end

        end
        INPUT_SECOND_VECTOR_FLOAT_MULTIPLIER_STATE: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_float_multiplier_second_driver <= vector_operation_int[index_vector_float_multiplier_loop];
          data_b_in_vector_float_multiplier_second_driver <= vector_operation_int[index_vector_float_multiplier_loop];

          // Control Internal
          if (index_vector_float_multiplier_loop == ZERO_CONTROL) begin
            start_vector_float_multiplier_second_driver <= 1'b1;
          end

          data_a_in_enable_vector_float_multiplier_second_driver <= 1'b1;
          data_b_in_enable_vector_float_multiplier_second_driver <= 1'b1;

          // FSM Control
          controller_second_vector_float_multiplier_fsm_int      <= CLEAN_SECOND_VECTOR_FLOAT_MULTIPLIER_STATE;

        end
        CLEAN_SECOND_VECTOR_FLOAT_MULTIPLIER_STATE: begin  // STEP 7

          if (data_out_enable_vector_float_multiplier == 1'b1 && data_out_enable_vector_float_multiplier == 1'b1) begin
            if (index_vector_float_multiplier_loop == SIZE_L_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_second_driver[index_vector_float_multiplier_loop] <= data_out_vector_float_multiplier;

              // Control Internal
              data_second_vector_float_multiplier_enable_int                         <= 1'b1;

              index_vector_float_multiplier_loop_second_driver                       <= ZERO_CONTROL;

              // FSM Control
              controller_second_vector_float_multiplier_fsm_int                      <= STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER_STATE;
            end else if (index_vector_float_multiplier_loop < SIZE_L_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_second_driver[index_vector_float_multiplier_loop] <= data_out_vector_float_multiplier;

              // Control Internal
              index_vector_float_multiplier_loop_second_driver                       <= index_vector_float_multiplier_loop + ONE_CONTROL;

              // FSM Control
              controller_second_vector_float_multiplier_fsm_int                      <= INPUT_SECOND_VECTOR_FLOAT_MULTIPLIER_STATE;
            end
          end else begin
            // Control Internal
            start_vector_float_multiplier_second_driver            <= 1'b0;

            data_a_in_enable_vector_float_multiplier_second_driver <= 1'b0;
            data_b_in_enable_vector_float_multiplier_second_driver <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_second_vector_float_multiplier_fsm_int <= STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER_STATE;
        end
      endcase
    end
  end

  always @(posedge CLK or negedge RST) begin : vector_float_adder_fsm
    if (RST == 1'b0) begin
      // Control Internal
      data_a_in_enable_vector_float_adder <= 1'b0;
      data_b_in_enable_vector_float_adder <= 1'b0;

      data_vector_float_adder_enable_int  <= 1'b0;

      index_vector_float_adder_loop       <= ZERO_CONTROL;

    end else begin
      case (controller_vector_float_adder_fsm_int)
        STARTER_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 0
          // Control Internal
          data_a_in_enable_vector_float_adder <= 1'b0;
          data_b_in_enable_vector_float_adder <= 1'b0;

          data_vector_float_adder_enable_int  <= 1'b0;

          if (data_i_in_enable_int == 1'b1 && data_a_in_enable_int == 1'b1) begin
            // Data Inputs
            operation_vector_float_adder          <= 1'b0;

            size_in_vector_float_adder            <= SIZE_L_IN;

            // Control Internal
            index_vector_float_adder_loop         <= ZERO_CONTROL;

            // FSM Control
            controller_vector_float_adder_fsm_int <= INPUT_VECTOR_FLOAT_ADDER_STATE;
          end

        end
        INPUT_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 5

          // Data Inputs
          data_a_in_vector_float_adder <= vector_operation_int[index_vector_float_adder_loop];
          data_b_in_vector_float_adder <= vector_operation_int[index_vector_float_adder_loop];

          // Control Internal
          if (index_vector_float_adder_loop == ZERO_CONTROL) begin
            start_vector_float_adder <= 1'b1;
          end

          data_a_in_enable_vector_float_adder   <= 1'b1;
          data_b_in_enable_vector_float_adder   <= 1'b1;

          // FSM Control
          controller_vector_float_adder_fsm_int <= CLEAN_VECTOR_FLOAT_ADDER_STATE;

        end
        CLEAN_VECTOR_FLOAT_ADDER_STATE: begin  // STEP 7

          if (data_out_enable_vector_float_adder == 1'b1 && data_out_enable_vector_float_adder == 1'b1) begin
            if (index_vector_float_adder_loop == SIZE_L_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_adder_driver[index_vector_float_adder_loop] <= data_out_vector_float_adder;

              // Control Internal
              data_vector_float_adder_enable_int                                            <= 1'b1;

              index_vector_float_adder_loop                                                 <= ZERO_CONTROL;

              // FSM Control
              controller_vector_float_adder_fsm_int                                         <= STARTER_VECTOR_FLOAT_ADDER_STATE;
            end else if (index_vector_float_adder_loop < SIZE_L_IN - ONE_CONTROL) begin
              // Data Internal
              vector_operation_int_vector_float_adder_driver[index_vector_float_adder_loop] <= data_out_vector_float_adder;

              // Control Internal
              index_vector_float_adder_loop                                                 <= index_vector_float_adder_loop + ONE_CONTROL;

              // FSM Control
              controller_vector_float_adder_fsm_int                                         <= INPUT_VECTOR_FLOAT_ADDER_STATE;
            end
          end else begin
            // Control Internal
            start_vector_float_adder            <= 1'b0;

            data_a_in_enable_vector_float_adder <= 1'b0;
            data_b_in_enable_vector_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          controller_vector_float_adder_fsm_int <= STARTER_VECTOR_FLOAT_ADDER_STATE;
        end
      endcase
    end
  end

  // OUTPUT CONTROL
  always @(posedge CLK or negedge RST) begin : s_out_fsm
    if (RST == 1'b0) begin
      // Data Outputs
      S_OUT                     <= ZERO_DATA;

      // Control Outputs
      READY                     <= 1'b0;

      s_out_enable_s_out_driver <= 1'b0;

      // Control Internal
      index_l_s_out_loop        <= ZERO_CONTROL;

    end else begin
      case (controller_s_out_fsm_int)
        STARTER_S_OUT_STATE: begin  // STEP 0
          if (data_in_enable_int == 1'b1) begin
            // Data Internal

            // Control Internal
            index_l_s_out_loop       <= ZERO_CONTROL;

            // FSM Control
            controller_s_out_fsm_int <= CLEAN_S_OUT_L_STATE;
          end

        end
        CLEAN_S_OUT_L_STATE: begin  // STEP 1
          // Control Outputs
          s_out_enable_s_out_driver <= 1'b0;

          // FSM Control
          controller_s_out_fsm_int  <= OUTPUT_S_OUT_L_STATE;

        end
        OUTPUT_S_OUT_L_STATE: begin  // STEP 2

          if (index_l_s_out_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Data Outputs
            S_OUT                     <= vector_s_out_int[index_l_s_out_loop];

            // Control Outputs
            READY                     <= 1'b1;

            s_out_enable_s_out_driver <= 1'b1;

            // Control Internal
            index_l_s_out_loop        <= ZERO_CONTROL;

            // FSM Control
            controller_s_out_fsm_int  <= STARTER_S_OUT_STATE;
          end else if (index_l_s_out_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Data Outputs
            S_OUT                     <= vector_s_out_int[index_l_s_out_loop];

            // Control Outputs
            s_out_enable_s_out_driver <= 1'b1;

            // Control Internal
            index_l_s_out_loop        <= index_l_s_out_loop + ONE_CONTROL;

            // FSM Control
            controller_s_out_fsm_int  <= CLEAN_S_OUT_L_STATE;
          end

        end
        default: begin
          // FSM Control
          controller_s_out_fsm_int <= STARTER_S_OUT_STATE;
        end
      endcase
    end
  end

  // VECTOR ADDER
  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) vector_float_adder (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_vector_float_adder),
    .READY(ready_vector_float_adder),

    .OPERATION(operation_vector_float_adder),

    .DATA_A_IN_ENABLE(data_a_in_enable_vector_float_adder),
    .DATA_B_IN_ENABLE(data_b_in_enable_vector_float_adder),

    .DATA_OUT_ENABLE(data_out_enable_vector_float_adder),

    // DATA
    .SIZE_IN  (size_in_vector_float_adder),
    .DATA_A_IN(data_a_in_vector_float_adder),
    .DATA_B_IN(data_b_in_vector_float_adder),
    .DATA_OUT (data_out_vector_float_adder)
  );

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

endmodule
