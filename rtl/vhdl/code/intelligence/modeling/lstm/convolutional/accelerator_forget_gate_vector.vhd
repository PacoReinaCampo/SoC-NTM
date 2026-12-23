--------------------------------------------------------------------------------
--                                            __ _      _     _               --
--                                           / _(_)    | |   | |              --
--                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |              --
--               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |              --
--              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |              --
--               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|              --
--                  | |                                                       --
--                  |_|                                                       --
--                                                                            --
--                                                                            --
--              Peripheral-NTM for MPSoC                                      --
--              Neural Turing Machine for MPSoC                               --
--                                                                            --
--------------------------------------------------------------------------------

-- Copyright (c) 2020-2021 by the author(s)
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in
-- all copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
-- THE SOFTWARE.
--
--------------------------------------------------------------------------------
-- Author(s):
--   Paco Reina Campo <pacoreinacampo@queenfield.tech>

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.accelerator_arithmetic_vhdl_pkg.all;
  use work.accelerator_math_vhdl_pkg.all;
  use work.accelerator_lstm_controller_vhdl_pkg.all;

-- Control the forget gate vector operation through the START and READY handshake.

entity accelerator_forget_gate_vector is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the forget gate vector.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the forget gate vector.
    start : in    std_logic;
    ready : out   std_logic;

    w_in_l_enable : in    std_logic; -- for l in 0 to L-1
    w_in_x_enable : in    std_logic; -- for x in 0 to X-1

    w_out_l_enable : out   std_logic; -- for l in 0 to L-1
    w_out_x_enable : out   std_logic; -- for x in 0 to X-1

    k_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    k_in_l_enable : in    std_logic; -- for l in 0 to L-1
    k_in_k_enable : in    std_logic; -- for k in 0 to W-1

    k_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    k_out_l_enable : out   std_logic; -- for l in 0 to L-1
    k_out_k_enable : out   std_logic; -- for k in 0 to W-1

    d_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    d_in_l_enable : in    std_logic; -- for l in 0 to L-1
    d_in_m_enable : in    std_logic; -- for m in 0 to M-1

    d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    d_out_l_enable : out   std_logic; -- for l in 0 to L-1
    d_out_m_enable : out   std_logic; -- for m in 0 to M-1

    u_in_l_enable : in    std_logic; -- for l in 0 to L-1
    u_in_p_enable : in    std_logic; -- for p in 0 to L-1

    u_out_l_enable : out   std_logic; -- for l in 0 to L-1
    u_out_p_enable : out   std_logic; -- for p in 0 to L-1

    v_in_l_enable : in    std_logic; -- for l in 0 to L-1
    v_in_s_enable : in    std_logic; -- for s in 0 to S-1

    v_out_l_enable : out   std_logic; -- for l in 0 to L-1
    v_out_s_enable : out   std_logic; -- for s in 0 to S-1

    b_in_enable : in    std_logic; -- for l in 0 to L-1

    b_out_enable : out   std_logic; -- for l in 0 to L-1

    x_in_enable : in    std_logic; -- for x in 0 to X-1

    x_out_enable : out   std_logic; -- for x in 0 to X-1

    r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    r_in_k_enable : in    std_logic; -- for k in 0 to W-1

    r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    r_out_k_enable : out   std_logic; -- for k in 0 to W-1

    rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

    rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

    xi_in_enable : in    std_logic; -- for s in 0 to S-1

    xi_out_enable : out   std_logic; -- for s in 0 to S-1

    h_in_enable : in    std_logic; -- for l in 0 to L-1

    h_out_enable : out   std_logic; -- for l in 0 to L-1

    f_out_enable : out   std_logic; -- for l in 0 to L-1

    -- DATA
    -- Dimension limits for the forget gate vector.
    size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the W channel.
    w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Input data for the X channel.
    x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the F channel.
    f_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_forget_gate_vector;

-- Internal datapath and control for the forget gate vector.

architecture accelerator_forget_gate_vector_architecture of accelerator_forget_gate_vector is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Inputs:
  -- W_IN [L,X],   X_IN   [X]
  -- K_IN [R,L,W], R_IN   [R,W]
  -- D_IN [R,L,M], RHO_IN [R,M]
  -- V_IN [L,S],   XI_IN  [S]
  -- U_IN [L,L],   H_IN   [L]
  -- B_IN [L]

  -- Outputs:
  -- F_OUT [L]

  -- States:
  -- INPUT_R_STATE, CLEAN_IN_R_STATE
  -- INPUT_L_STATE, CLEAN_IN_L_STATE
  -- INPUT_M_STATE, CLEAN_IN_M_STATE
  -- INPUT_P_STATE, CLEAN_IN_P_STATE
  -- INPUT_S_STATE, CLEAN_IN_S_STATE
  -- INPUT_W_STATE, CLEAN_IN_W_STATE
  -- INPUT_X_STATE, CLEAN_IN_X_STATE

  -- OUTPUT_L_STATE, CLEAN_OUT_L_STATE

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine
  -- Input

  -- Legal phases of the controller w in sequence.

  type controller_w_in_fsm_t is (
    STATE_STARTER_W_IN, -- STEP 0
    STATE_INPUT_W_IN_L, -- STEP 1
    STATE_INPUT_W_IN_X, -- STEP 2
    STATE_CLEAN_W_IN_L, -- STEP 3
    STATE_CLEAN_W_IN_X  -- STEP 4
  );

  -- Legal phases of the controller k in sequence.

  type controller_k_in_fsm_t is (
    STATE_STARTER_K_IN, -- STEP 0
    STATE_INPUT_K_IN_I, -- STEP 1
    STATE_INPUT_K_IN_L, -- STEP 2
    STATE_INPUT_K_IN_K, -- STEP 3
    STATE_CLEAN_K_IN_I, -- STEP 4
    STATE_CLEAN_K_IN_L, -- STEP 5
    STATE_CLEAN_K_IN_K  -- STEP 6
  );

  -- Legal phases of the controller u in sequence.

  type controller_u_in_fsm_t is (
    STATE_STARTER_U_IN, -- STEP 0
    STATE_INPUT_U_IN_L, -- STEP 1
    STATE_INPUT_U_IN_P, -- STEP 2
    STATE_CLEAN_U_IN_L, -- STEP 3
    STATE_CLEAN_U_IN_P  -- STEP 4
  );

  -- Legal phases of the controller v in sequence.

  type controller_v_in_fsm_t is (
    STATE_STARTER_V_IN, -- STEP 0
    STATE_INPUT_V_IN_L, -- STEP 1
    STATE_INPUT_V_IN_S, -- STEP 2
    STATE_CLEAN_V_IN_L, -- STEP 3
    STATE_CLEAN_V_IN_S  -- STEP 4
  );

  -- Legal phases of the controller d in sequence.

  type controller_d_in_fsm_t is (
    STATE_STARTER_D_IN, -- STEP 0
    STATE_INPUT_D_IN_I, -- STEP 1
    STATE_INPUT_D_IN_L, -- STEP 2
    STATE_INPUT_D_IN_M, -- STEP 3
    STATE_CLEAN_D_IN_I, -- STEP 4
    STATE_CLEAN_D_IN_L, -- STEP 5
    STATE_CLEAN_D_IN_M  -- STEP 6
  );

  -- Legal phases of the controller b in sequence.

  type controller_b_in_fsm_t is (
    STATE_STARTER_B_IN, -- STEP 0
    STATE_INPUT_B_IN_L, -- STEP 1
    STATE_CLEAN_B_IN_L  -- STEP 2
  );

  -- Legal phases of the controller x in sequence.

  type controller_x_in_fsm_t is (
    STATE_STARTER_X_IN, -- STEP 0
    STATE_INPUT_X_IN_X, -- STEP 1
    STATE_CLEAN_X_IN_X  -- STEP 2
  );

  -- Legal phases of the controller r in sequence.

  type controller_r_in_fsm_t is (
    STATE_STARTER_R_IN, -- STEP 0
    STATE_INPUT_R_IN_I, -- STEP 1
    STATE_INPUT_R_IN_K, -- STEP 2
    STATE_CLEAN_R_IN_I, -- STEP 3
    STATE_CLEAN_R_IN_K  -- STEP 4
  );

  -- Legal phases of the controller rho in sequence.

  type controller_rho_in_fsm_t is (
    STATE_STARTER_RHO_IN, -- STEP 0
    STATE_INPUT_RHO_IN_I, -- STEP 1
    STATE_INPUT_RHO_IN_M, -- STEP 2
    STATE_CLEAN_RHO_IN_I, -- STEP 3
    STATE_CLEAN_RHO_IN_M  -- STEP 4
  );

  -- Legal phases of the controller xi in sequence.

  type controller_xi_in_fsm_t is (
    STATE_STARTER_XI_IN, -- STEP 0
    STATE_INPUT_XI_IN_S, -- STEP 1
    STATE_CLEAN_XI_IN_S  -- STEP 2
  );

  -- Legal phases of the controller h in sequence.

  type controller_h_in_fsm_t is (
    STATE_STARTER_H_IN, -- STEP 0
    STATE_CLEAN_H_IN_L, -- STEP 1
    STATE_INPUT_H_IN_L  -- STEP 2
  );

  -- Ops

  -- K(i;l;k)*r(t;i;k)

  -- Legal phases of the controller first tensor matrix convolution sequence.

  type controller_first_tensor_matrix_convolution_fsm_t is (
    STATE_STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION,  -- STEP 0
    STATE_ENABLER_FIRST_TENSOR_MATRIX_CONVOLUTION,  -- STEP 1
    STATE_OPERATION_FIRST_TENSOR_MATRIX_CONVOLUTION -- STEP 2
  );

  -- Legal phases of the controller first vector summation sequence.

  type controller_first_vector_summation_fsm_t is (
    STATE_STARTER_FIRST_VECTOR_SUMMATION,  -- STEP 0
    STATE_ENABLER_FIRST_VECTOR_SUMMATION,  -- STEP 1
    STATE_OPERATION_FIRST_VECTOR_SUMMATION -- STEP 2
  );

  -- W(l;x)*x(t;x)

  -- Legal phases of the controller first matrix vector convolution sequence.

  type controller_first_matrix_vector_convolution_fsm_t is (
    STATE_STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION,  -- STEP 0
    STATE_ENABLER_FIRST_MATRIX_VECTOR_CONVOLUTION,  -- STEP 1
    STATE_OPERATION_FIRST_MATRIX_VECTOR_CONVOLUTION -- STEP 2
  );

  -- Legal phases of the controller first vector float adder sequence.

  type controller_first_vector_float_adder_fsm_t is (
    STATE_STARTER_FIRST_VECTOR_FLOAT_ADDER,  -- STEP 0
    STATE_ENABLER_FIRST_VECTOR_FLOAT_ADDER,  -- STEP 1
    STATE_OPERATION_FIRST_VECTOR_FLOAT_ADDER -- STEP 2
  );

  -- V(l;s)*xi(t;s)

  -- Legal phases of the controller second matrix vector convolution sequence.

  type controller_second_matrix_vector_convolution_fsm_t is (
    STATE_STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION,  -- STEP 0
    STATE_ENABLER_SECOND_MATRIX_VECTOR_CONVOLUTION,  -- STEP 1
    STATE_OPERATION_SECOND_MATRIX_VECTOR_CONVOLUTION -- STEP 2
  );

  -- Legal phases of the controller second vector float adder sequence.

  type controller_second_vector_float_adder_fsm_t is (
    STATE_STARTER_SECOND_VECTOR_FLOAT_ADDER,  -- STEP 0
    STATE_ENABLER_SECOND_VECTOR_FLOAT_ADDER,  -- STEP 1
    STATE_OPERATION_SECOND_VECTOR_FLOAT_ADDER -- STEP 2
  );

  -- D(i;l;m)*rho(t;i;m)

  -- Legal phases of the controller second tensor matrix convolution sequence.

  type controller_second_tensor_matrix_convolution_fsm_t is (
    STATE_STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION,  -- STEP 0
    STATE_ENABLER_SECOND_TENSOR_MATRIX_CONVOLUTION,  -- STEP 1
    STATE_OPERATION_SECOND_TENSOR_MATRIX_CONVOLUTION -- STEP 2
  );

  -- Legal phases of the controller second vector summation sequence.

  type controller_second_vector_summation_fsm_t is (
    STATE_STARTER_SECOND_VECTOR_SUMMATION,  -- STEP 0
    STATE_ENABLER_SECOND_VECTOR_SUMMATION,  -- STEP 1
    STATE_OPERATION_SECOND_VECTOR_SUMMATION -- STEP 2
  );

  -- b(l)

  -- Legal phases of the controller third vector float adder sequence.

  type controller_third_vector_float_adder_fsm_t is (
    STATE_STARTER_THIRD_VECTOR_FLOAT_ADDER,  -- STEP 0
    STATE_ENABLER_THIRD_VECTOR_FLOAT_ADDER,  -- STEP 1
    STATE_OPERATION_THIRD_VECTOR_FLOAT_ADDER -- STEP 2
  );

  -- Legal phases of the controller fourth vector float adder sequence.

  type controller_fourth_vector_float_adder_fsm_t is (
    STATE_STARTER_FOURTH_VECTOR_FLOAT_ADDER,  -- STEP 0
    STATE_ENABLER_FOURTH_VECTOR_FLOAT_ADDER,  -- STEP 1
    STATE_OPERATION_FOURTH_VECTOR_FLOAT_ADDER -- STEP 2
  );

  -- U(l;l)*h(t-1;l)

  -- Legal phases of the controller third matrix vector convolution sequence.

  type controller_third_matrix_vector_convolution_fsm_t is (
    STATE_STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION,  -- STEP 0
    STATE_ENABLER_THIRD_MATRIX_VECTOR_CONVOLUTION,  -- STEP 1
    STATE_OPERATION_THIRD_MATRIX_VECTOR_CONVOLUTION -- STEP 2
  );

  -- Legal phases of the controller fifth vector float adder sequence.

  type controller_fiveth_vector_float_adder_fsm_t is (
    STATE_STARTER_FIVETH_VECTOR_FLOAT_ADDER,  -- STEP 0
    STATE_ENABLER_FIVETH_VECTOR_FLOAT_ADDER,  -- STEP 1
    STATE_OPERATION_FIVETH_VECTOR_FLOAT_ADDER -- STEP 2
  );

  -- logistic(f(t;l))

  -- Legal phases of the controller vector logistic sequence.

  type controller_vector_logistic_fsm_t is (
    STATE_STARTER_VECTOR_LOGISTIC,  -- STEP 0
    STATE_ENABLER_VECTOR_LOGISTIC,  -- STEP 1
    STATE_OPERATION_VECTOR_LOGISTIC -- STEP 2
  );

  -- Output

  -- Legal phases of the controller h output sequence.

  type controller_h_out_fsm_t is (
    STATE_STARTER_H_OUT, -- STEP 0
    STATE_CLEAN_H_OUT_L, -- STEP 1
    STATE_OUTPUT_H_OUT_L -- STEP 2
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  -- Input
  -- Current phase of the controller w in.
  signal controller_w_in_fsm_int : controller_w_in_fsm_t;
  signal controller_k_in_fsm_int : controller_k_in_fsm_t;
  signal controller_u_in_fsm_int : controller_u_in_fsm_t;
  signal controller_v_in_fsm_int : controller_v_in_fsm_t;
  signal controller_d_in_fsm_int : controller_d_in_fsm_t;
  signal controller_b_in_fsm_int : controller_b_in_fsm_t;

  -- Current phase of the controller x in.
  signal controller_x_in_fsm_int   : controller_x_in_fsm_t;
  signal controller_r_in_fsm_int   : controller_r_in_fsm_t;
  signal controller_xi_in_fsm_int  : controller_xi_in_fsm_t;
  signal controller_rho_in_fsm_int : controller_rho_in_fsm_t;
  signal controller_h_in_fsm_int   : controller_h_in_fsm_t;

  -- Ops
  -- Current phase of the controller first tensor matrix convolution.
  signal controller_first_tensor_matrix_convolution_fsm_int  : controller_first_tensor_matrix_convolution_fsm_t;
  signal controller_second_tensor_matrix_convolution_fsm_int : controller_second_tensor_matrix_convolution_fsm_t;
  signal controller_first_matrix_vector_convolution_fsm_int  : controller_first_matrix_vector_convolution_fsm_t;
  signal controller_second_matrix_vector_convolution_fsm_int : controller_second_matrix_vector_convolution_fsm_t;
  signal controller_third_matrix_vector_convolution_fsm_int  : controller_third_matrix_vector_convolution_fsm_t;
  signal controller_first_vector_summation_fsm_int           : controller_first_vector_summation_fsm_t;
  signal controller_second_vector_summation_fsm_int          : controller_second_vector_summation_fsm_t;
  signal controller_first_vector_float_adder_fsm_int         : controller_first_vector_float_adder_fsm_t;
  signal controller_second_vector_float_adder_fsm_int        : controller_second_vector_float_adder_fsm_t;
  signal controller_third_vector_float_adder_fsm_int         : controller_third_vector_float_adder_fsm_t;
  signal controller_fourth_vector_float_adder_fsm_int        : controller_fourth_vector_float_adder_fsm_t;
  signal controller_fiveth_vector_float_adder_fsm_int        : controller_fiveth_vector_float_adder_fsm_t;
  signal controller_vector_logistic_fsm_int                  : controller_vector_logistic_fsm_t;

  -- Output
  -- Current phase of the controller h output.
  signal controller_h_out_fsm_int : controller_h_out_fsm_t;

  -- Buffer
  -- Input
  -- Working values for matrix w input internal.
  signal matrix_w_in_int : matrix_buffer_t;
  signal tensor_k_in_int : tensor_buffer_t;
  signal matrix_u_in_int : matrix_buffer_t;
  signal matrix_v_in_int : matrix_buffer_t;
  signal tensor_d_in_int : tensor_buffer_t;
  signal vector_b_in_int : vector_buffer_t;

  -- Working values for vector x input internal.
  signal vector_x_in_int   : vector_buffer_t;
  signal matrix_r_in_int   : matrix_buffer_t;
  signal vector_xi_in_int  : vector_buffer_t;
  signal matrix_rho_in_int : matrix_buffer_t;
  signal vector_h_in_int   : vector_buffer_t;

  -- Ops
  -- Working values for matrix one operation internal.
  signal matrix_one_operation_int : matrix_buffer_t;
  signal matrix_two_operation_int : matrix_buffer_t;

  -- Working values for vector one operation internal.
  signal vector_one_operation_int    : vector_buffer_t;
  signal vector_two_operation_int    : vector_buffer_t;
  signal vector_three_operation_int  : vector_buffer_t;
  signal vector_four_operation_int   : vector_buffer_t;
  signal vector_five_operation_int   : vector_buffer_t;
  signal vector_six_operation_int    : vector_buffer_t;
  signal vector_seven_operation_int  : vector_buffer_t;
  signal vector_eight_operation_int  : vector_buffer_t;
  signal vector_nine_operation_int   : vector_buffer_t;
  signal vector_ten_operation_int    : vector_buffer_t;
  signal vector_eleven_operation_int : vector_buffer_t;

  -- Control Internal - Index
  -- Input
  -- Position counters for l w input loop.
  signal index_l_w_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_x_w_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i k input loop.
  signal index_i_k_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_l_k_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_k_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l u input loop.
  signal index_l_u_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_p_u_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l v input loop.
  signal index_l_v_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_s_v_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i d input loop.
  signal index_i_d_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_l_d_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_m_d_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l b input loop.
  signal index_l_b_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for x x input loop.
  signal index_x_x_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i r input loop.
  signal index_i_r_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_r_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i rho input loop.
  signal index_i_rho_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_m_rho_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for s xi input loop.
  signal index_s_xi_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l h input loop.
  signal index_l_h_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Ops
  -- Position counters for i first tensor matrix convolution loop.
  signal index_i_first_tensor_matrix_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_first_tensor_matrix_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_first_tensor_matrix_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i output first tensor matrix convolution loop.
  signal index_i_out_first_tensor_matrix_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_out_first_tensor_matrix_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i second tensor matrix convolution loop.
  signal index_i_second_tensor_matrix_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_second_tensor_matrix_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_second_tensor_matrix_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i output second tensor matrix convolution loop.
  signal index_i_out_second_tensor_matrix_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_out_second_tensor_matrix_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i first matrix vector convolution loop.
  signal index_i_first_matrix_vector_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_first_matrix_vector_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i output first matrix vector convolution loop.
  signal index_i_out_first_matrix_vector_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i second matrix vector convolution loop.
  signal index_i_second_matrix_vector_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_second_matrix_vector_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i output second matrix vector convolution loop.
  signal index_i_out_second_matrix_vector_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i third matrix vector convolution loop.
  signal index_i_third_matrix_vector_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_third_matrix_vector_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i output third matrix vector convolution loop.
  signal index_i_out_third_matrix_vector_convolution_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for length first vector summation loop.
  signal index_length_first_vector_summation_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_first_vector_summation_loop        : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for output length first vector summation loop.
  signal index_out_length_first_vector_summation_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for length second vector summation loop.
  signal index_length_second_vector_summation_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_second_vector_summation_loop        : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for output length second vector summation loop.
  signal index_out_length_second_vector_summation_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for first vector float adder loop.
  signal index_first_vector_float_adder_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for second vector float adder loop.
  signal index_second_vector_float_adder_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for third vector float adder loop.
  signal index_third_vector_float_adder_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for fourth vector float adder loop.
  signal index_fourth_vector_float_adder_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for fifth vector float adder loop.
  signal index_fiveth_vector_float_adder_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for vector logistic loop.
  signal index_vector_logistic_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Output
  -- Position counters for l h output loop.
  signal index_l_h_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Control Internal - Enable
  -- Input
  -- Enable transfers on the data w in path.
  signal data_w_in_enable_int : std_logic;
  signal data_k_in_enable_int : std_logic;
  signal data_u_in_enable_int : std_logic;
  signal data_v_in_enable_int : std_logic;
  signal data_d_in_enable_int : std_logic;
  signal data_b_in_enable_int : std_logic;

  -- Enable transfers on the data x in path.
  signal data_x_in_enable_int   : std_logic;
  signal data_r_in_enable_int   : std_logic;
  signal data_xi_in_enable_int  : std_logic;
  signal data_rho_in_enable_int : std_logic;
  signal data_h_in_enable_int   : std_logic;

  -- Ops
  -- Enable transfers on the data first tensor matrix convolution path.
  signal data_first_tensor_matrix_convolution_enable_int  : std_logic;
  signal data_second_tensor_matrix_convolution_enable_int : std_logic;
  signal data_first_matrix_vector_convolution_enable_int  : std_logic;
  signal data_second_matrix_vector_convolution_enable_int : std_logic;
  signal data_third_matrix_vector_convolution_enable_int  : std_logic;
  signal data_first_vector_summation_enable_int           : std_logic;
  signal data_second_vector_summation_enable_int          : std_logic;
  signal data_first_vector_float_adder_enable_int         : std_logic;
  signal data_second_vector_float_adder_enable_int        : std_logic;
  signal data_third_vector_float_adder_enable_int         : std_logic;
  signal data_fourth_vector_float_adder_enable_int        : std_logic;
  signal data_fiveth_vector_float_adder_enable_int        : std_logic;
  signal data_vector_logistic_enable_int                  : std_logic;

  -- VECTOR ADDER
  -- CONTROL
  -- Request and completion handshake for the first vector float adder.
  signal start_first_vector_float_adder : std_logic;
  signal ready_first_vector_float_adder : std_logic;

  -- Operation selector for the first vector float adder.
  signal operation_first_vector_float_adder : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_enable_first_vector_float_adder : std_logic;
  signal data_b_in_enable_first_vector_float_adder : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_first_vector_float_adder : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_in_first_vector_float_adder   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_first_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_first_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_first_vector_float_adder  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- CONTROL
  -- Request and completion handshake for the second vector float adder.
  signal start_second_vector_float_adder : std_logic;
  signal ready_second_vector_float_adder : std_logic;

  -- Operation selector for the second vector float adder.
  signal operation_second_vector_float_adder : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_enable_second_vector_float_adder : std_logic;
  signal data_b_in_enable_second_vector_float_adder : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_second_vector_float_adder : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_in_second_vector_float_adder   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_second_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_second_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_second_vector_float_adder  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- CONTROL
  -- Request and completion handshake for the third vector float adder.
  signal start_third_vector_float_adder : std_logic;
  signal ready_third_vector_float_adder : std_logic;

  -- Operation selector for the third vector float adder.
  signal operation_third_vector_float_adder : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_enable_third_vector_float_adder : std_logic;
  signal data_b_in_enable_third_vector_float_adder : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_third_vector_float_adder : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_in_third_vector_float_adder   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_third_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_third_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_third_vector_float_adder  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- CONTROL
  -- Request and completion handshake for the fourth vector float adder.
  signal start_fourth_vector_float_adder : std_logic;
  signal ready_fourth_vector_float_adder : std_logic;

  -- Operation selector for the fourth vector float adder.
  signal operation_fourth_vector_float_adder : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_enable_fourth_vector_float_adder : std_logic;
  signal data_b_in_enable_fourth_vector_float_adder : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_fourth_vector_float_adder : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_in_fourth_vector_float_adder   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_fourth_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_fourth_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_fourth_vector_float_adder  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- CONTROL
  -- Request and completion handshake for the fifth vector float adder.
  signal start_fiveth_vector_float_adder : std_logic;
  signal ready_fiveth_vector_float_adder : std_logic;

  -- Operation selector for the fifth vector float adder.
  signal operation_fiveth_vector_float_adder : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_enable_fiveth_vector_float_adder : std_logic;
  signal data_b_in_enable_fiveth_vector_float_adder : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_fiveth_vector_float_adder : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_in_fiveth_vector_float_adder   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_fiveth_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_fiveth_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_fiveth_vector_float_adder  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR SUMMATION
  -- CONTROL
  -- Request and completion handshake for the first vector summation.
  signal start_first_vector_summation : std_logic;
  signal ready_first_vector_summation : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_enable_first_vector_summation        : std_logic;
  signal data_in_length_enable_first_vector_summation : std_logic;

  -- Enable transfers on the data path.
  signal data_enable_first_vector_summation        : std_logic;
  signal data_length_enable_first_vector_summation : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_first_vector_summation : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_in_first_vector_summation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_first_vector_summation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_first_vector_summation   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_first_vector_summation  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- CONTROL
  -- Request and completion handshake for the second vector summation.
  signal start_second_vector_summation : std_logic;
  signal ready_second_vector_summation : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_enable_second_vector_summation        : std_logic;
  signal data_in_length_enable_second_vector_summation : std_logic;

  -- Enable transfers on the data path.
  signal data_enable_second_vector_summation        : std_logic;
  signal data_length_enable_second_vector_summation : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_second_vector_summation : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_in_second_vector_summation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_second_vector_summation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_second_vector_summation   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_second_vector_summation  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR MATRIX CONVOLUTION
  -- CONTROL
  -- Request and completion handshake for the first tensor matrix convolution.
  signal start_first_tensor_matrix_convolution : std_logic;
  signal ready_first_tensor_matrix_convolution : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_i_enable_first_tensor_matrix_convolution : std_logic;
  signal data_a_in_j_enable_first_tensor_matrix_convolution : std_logic;
  signal data_a_in_k_enable_first_tensor_matrix_convolution : std_logic;
  signal data_b_in_i_enable_first_tensor_matrix_convolution : std_logic;
  signal data_b_in_j_enable_first_tensor_matrix_convolution : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_first_tensor_matrix_convolution : std_logic;
  signal data_j_enable_first_tensor_matrix_convolution : std_logic;
  signal data_k_enable_first_tensor_matrix_convolution : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_first_tensor_matrix_convolution : std_logic;
  signal data_out_j_enable_first_tensor_matrix_convolution : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_a_i_in_first_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_first_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_k_in_first_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_i_in_first_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_j_in_first_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_first_tensor_matrix_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_first_tensor_matrix_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_first_tensor_matrix_convolution    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- CONTROL
  -- Request and completion handshake for the second tensor matrix convolution.
  signal start_second_tensor_matrix_convolution : std_logic;
  signal ready_second_tensor_matrix_convolution : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_i_enable_second_tensor_matrix_convolution : std_logic;
  signal data_a_in_j_enable_second_tensor_matrix_convolution : std_logic;
  signal data_a_in_k_enable_second_tensor_matrix_convolution : std_logic;
  signal data_b_in_i_enable_second_tensor_matrix_convolution : std_logic;
  signal data_b_in_j_enable_second_tensor_matrix_convolution : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_second_tensor_matrix_convolution : std_logic;
  signal data_j_enable_second_tensor_matrix_convolution : std_logic;
  signal data_k_enable_second_tensor_matrix_convolution : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_i_enable_second_tensor_matrix_convolution : std_logic;
  signal data_out_j_enable_second_tensor_matrix_convolution : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_a_i_in_second_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_second_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_k_in_second_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_i_in_second_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_j_in_second_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_second_tensor_matrix_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_second_tensor_matrix_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_second_tensor_matrix_convolution    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX VECTOR CONVOLUTION
  -- CONTROL
  -- Request and completion handshake for the first matrix vector convolution.
  signal start_first_matrix_vector_convolution : std_logic;
  signal ready_first_matrix_vector_convolution : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_i_enable_first_matrix_vector_convolution : std_logic;
  signal data_a_in_j_enable_first_matrix_vector_convolution : std_logic;
  signal data_b_in_enable_first_matrix_vector_convolution   : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_first_matrix_vector_convolution : std_logic;
  signal data_j_enable_first_matrix_vector_convolution : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_first_matrix_vector_convolution : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_a_i_in_first_matrix_vector_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_first_matrix_vector_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_in_first_matrix_vector_convolution   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_first_matrix_vector_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_first_matrix_vector_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_first_matrix_vector_convolution    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- CONTROL
  -- Request and completion handshake for the second matrix vector convolution.
  signal start_second_matrix_vector_convolution : std_logic;
  signal ready_second_matrix_vector_convolution : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_i_enable_second_matrix_vector_convolution : std_logic;
  signal data_a_in_j_enable_second_matrix_vector_convolution : std_logic;
  signal data_b_in_enable_second_matrix_vector_convolution   : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_second_matrix_vector_convolution : std_logic;
  signal data_j_enable_second_matrix_vector_convolution : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_second_matrix_vector_convolution : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_a_i_in_second_matrix_vector_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_second_matrix_vector_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_in_second_matrix_vector_convolution   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_second_matrix_vector_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_second_matrix_vector_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_second_matrix_vector_convolution    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- CONTROL
  -- Request and completion handshake for the third matrix vector convolution.
  signal start_third_matrix_vector_convolution : std_logic;
  signal ready_third_matrix_vector_convolution : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_i_enable_third_matrix_vector_convolution : std_logic;
  signal data_a_in_j_enable_third_matrix_vector_convolution : std_logic;
  signal data_b_in_enable_third_matrix_vector_convolution   : std_logic;

  -- Enable transfers on the data i path.
  signal data_i_enable_third_matrix_vector_convolution : std_logic;
  signal data_j_enable_third_matrix_vector_convolution : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_third_matrix_vector_convolution : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_a_i_in_third_matrix_vector_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_third_matrix_vector_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_in_third_matrix_vector_convolution   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_third_matrix_vector_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_third_matrix_vector_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_third_matrix_vector_convolution    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR LOGISTIC
  -- CONTROL
  -- Request and completion handshake for the vector logistic.
  signal start_vector_logistic : std_logic;
  signal ready_vector_logistic : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_enable_vector_logistic : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_logistic : std_logic;

  -- DATA
  -- Dimension limits for the forget gate vector.
  signal size_in_vector_logistic  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_logistic  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_logistic : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- f(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

  -- K(i;l;k)*r(t;i;k)
  --   matrix_one_operation_int = first_tensor_matrix_convolution_fsm(K, r) [data_k_in_enable_int, data_r_in_enable_int]
  --   vector_one_operation_int = first_vector_summation_fsm(matrix_one_operation_int) [data_first_tensor_matrix_convolution_enable_int]

  -- W(l;x)*x(t;x)
  --   vector_two_operation_int = first_matrix_vector_convolution_fsm(W, x) [data_w_in_enable_int, data_x_in_enable_int]
  --   vector_three_operation_int = first_vector_float_adder_fsm(vector_one_operation_int, vector_two_operation_int) [data_first_vector_summation_enable_int, data_first_matrix_vector_convolution_enable_int]

  -- V(l;s)*xi(t;s)
  --   vector_four_operation_int = second_matrix_vector_convolution_fsm(V, xi) [data_v_in_enable_int, data_xi_in_enable_int]
  --   vector_five_operation_int = second_vector_float_adder_fsm(vector_three_operation_int, vector_four_operation_int) [data_first_vector_float_adder_enable_int, data_second_matrix_vector_convolution_enable_int]

  -- D(i;l;m)*rho(t;i;m)
  --   matrix_two_operation_int = second_tensor_matrix_convolution_fsm(D, rho) [data_d_in_enable_int, data_rho_in_enable_int]
  --   vector_six_operation_int = second_vector_summation_fsm(matrix_two_operation_int) [data_second_tensor_matrix_convolution_enable_int]

  -- b(l)
  --   vector_seven_operation_int = third_vector_float_adder_fsm(vector_five_operation_int, vector_six_operation_int) [data_second_vector_float_adder_enable_int, data_second_vector_summation_enable_int]
  --   vector_eight_operation_int = fourth_vector_float_adder_fsm(b, vector_seven_operation_int) [data_b_in_enable_int, data_third_vector_float_adder_enable_int]

  -- U(l;l)*h(t-1;l)
  --   vector_nine_operation_int = third_matrix_vector_convolution_fsm(U, h) [data_u_in_enable_int, data_h_in_enable_int]
  --   vector_ten_operation_int = fiveth_vector_float_adder_fsm(vector_eight_operation_int, vector_nine_operation_int) [data_third_matrix_vector_convolution_enable_int, data_fourth_vector_float_adder_enable_int]

  -- logistic(f(t;l))
  --   vector_eleven_operation_int = vector_logistic_fsm(vector_ten_operation_int) [data_fiveth_vector_float_adder_enable_int]

  -- INPUT CONTROL
  p_w_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      w_out_l_enable <= '0';
      w_out_x_enable <= '0';

      -- Control Internal
      index_l_w_in_loop <= ZERO_CONTROL;
      index_x_w_in_loop <= ZERO_CONTROL;

      data_w_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_w_in_fsm_int is

        when STATE_STARTER_W_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            w_out_l_enable <= '1';
            w_out_x_enable <= '1';

            -- Control Internal
            index_l_w_in_loop <= ZERO_CONTROL;
            index_x_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= '0';

            -- FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_L;
          else
            -- Control Outputs
            w_out_l_enable <= '0';
            w_out_x_enable <= '0';
          end if;

        when STATE_INPUT_W_IN_L => -- STEP 1

          if ((w_in_l_enable = '1') and (w_in_x_enable = '1')) then
            -- Data Inputs
            matrix_w_in_int(to_integer(unsigned(index_l_w_in_loop)), to_integer(unsigned(index_x_w_in_loop))) <= w_in;

            -- FSM Control
            controller_w_in_fsm_int <= STATE_CLEAN_W_IN_X;
          end if;

          -- Control Outputs
          w_out_l_enable <= '0';
          w_out_x_enable <= '0';

        when STATE_INPUT_W_IN_X => -- STEP 2

          if (w_in_x_enable = '1') then
            -- Data Inputs
            matrix_w_in_int(to_integer(unsigned(index_l_w_in_loop)), to_integer(unsigned(index_x_w_in_loop))) <= w_in;

            -- FSM Control
            if (unsigned(index_x_w_in_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_L;
            else
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_X;
            end if;
          end if;

          -- Control Outputs
          w_out_x_enable <= '0';

        when STATE_CLEAN_W_IN_L => -- STEP 3

          if ((unsigned(index_l_w_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_w_in_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            w_out_l_enable <= '1';
            w_out_x_enable <= '1';

            -- Control Internal
            index_l_w_in_loop <= ZERO_CONTROL;
            index_x_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= '1';

            -- FSM Control
            controller_w_in_fsm_int <= STATE_STARTER_W_IN;
          elsif ((unsigned(index_l_w_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_w_in_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            w_out_l_enable <= '1';
            w_out_x_enable <= '1';

            -- Control Internal
            index_l_w_in_loop <= std_logic_vector(unsigned(index_l_w_in_loop) + unsigned(ONE_CONTROL));
            index_x_w_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_L;
          end if;

        when STATE_CLEAN_W_IN_X => -- STEP 4

          if (unsigned(index_x_w_in_loop) < unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            w_out_x_enable <= '1';

            -- Control Internal
            index_x_w_in_loop <= std_logic_vector(unsigned(index_x_w_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_X;
          end if;

        when others =>

          -- FSM Control
          controller_w_in_fsm_int <= STATE_STARTER_W_IN;

      end case;

    end if;

  end process p_w_in_fsm;

  -- Sequence the k input state machine.
  p_k_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      k_out_i_enable <= '0';
      k_out_l_enable <= '0';
      k_out_k_enable <= '0';

      -- Control Internal
      index_i_k_in_loop <= ZERO_CONTROL;
      index_l_k_in_loop <= ZERO_CONTROL;
      index_k_k_in_loop <= ZERO_CONTROL;

      data_k_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_k_in_fsm_int is

        when STATE_STARTER_K_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            k_out_i_enable <= '1';
            k_out_l_enable <= '1';
            k_out_k_enable <= '1';

            -- Control Internal
            index_i_k_in_loop <= ZERO_CONTROL;
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= '0';

            -- FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_I;
          else
            -- Control Outputs
            k_out_i_enable <= '0';
            k_out_l_enable <= '0';
            k_out_k_enable <= '0';
          end if;

        when STATE_INPUT_K_IN_I => -- STEP 1

          if ((k_in_i_enable = '1') and (k_in_l_enable = '1') and (k_in_k_enable = '1')) then
            -- Data Inputs
            tensor_k_in_int(to_integer(unsigned(index_i_k_in_loop)), to_integer(unsigned(index_l_k_in_loop)), to_integer(unsigned(index_k_k_in_loop))) <= k_in;

            -- FSM Control
            controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
          end if;

          -- Control Outputs
          k_out_i_enable <= '0';
          k_out_l_enable <= '0';
          k_out_k_enable <= '0';

        when STATE_INPUT_K_IN_L => -- STEP 2

          if ((k_in_l_enable = '1') and (k_in_k_enable = '1')) then
            -- Data Inputs
            tensor_k_in_int(to_integer(unsigned(index_i_k_in_loop)), to_integer(unsigned(index_l_k_in_loop)), to_integer(unsigned(index_k_k_in_loop))) <= k_in;

            -- FSM Control
            if (unsigned(index_k_k_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_L;
            else
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
            end if;
          end if;

          -- Control Outputs
          k_out_l_enable <= '0';
          k_out_k_enable <= '0';

        when STATE_INPUT_K_IN_K => -- STEP 3

          if (k_in_k_enable = '1') then
            -- Data Inputs
            tensor_k_in_int(to_integer(unsigned(index_i_k_in_loop)), to_integer(unsigned(index_l_k_in_loop)), to_integer(unsigned(index_k_k_in_loop))) <= k_in;

            -- FSM Control
            if ((unsigned(index_l_k_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_I;
            elsif (unsigned(index_k_k_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_L;
            else
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
            end if;
          end if;

          -- Control Outputs
          k_out_k_enable <= '0';

        when STATE_CLEAN_K_IN_I => -- STEP 3

          if ((unsigned(index_i_k_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_k_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            k_out_i_enable <= '1';
            k_out_l_enable <= '1';
            k_out_k_enable <= '1';

            -- Control Internal
            index_i_k_in_loop <= ZERO_CONTROL;
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= '1';

            -- FSM Control
            controller_k_in_fsm_int <= STATE_STARTER_K_IN;
          elsif ((unsigned(index_i_k_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_k_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            k_out_i_enable <= '1';
            k_out_l_enable <= '1';
            k_out_k_enable <= '1';

            -- Control Internal
            index_i_k_in_loop <= std_logic_vector(unsigned(index_i_k_in_loop) + unsigned(ONE_CONTROL));
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_I;
          end if;

        when STATE_CLEAN_K_IN_L => -- STEP 3

          if ((unsigned(index_l_k_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            k_out_l_enable <= '1';
            k_out_k_enable <= '1';

            -- Control Internal
            index_l_k_in_loop <= std_logic_vector(unsigned(index_l_k_in_loop) + unsigned(ONE_CONTROL));
            index_k_k_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_L;
          end if;

        when STATE_CLEAN_K_IN_K => -- STEP 4

          if (unsigned(index_k_k_in_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            k_out_k_enable <= '1';

            -- Control Internal
            index_k_k_in_loop <= std_logic_vector(unsigned(index_k_k_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_K;
          end if;

        when others =>

          -- FSM Control
          controller_k_in_fsm_int <= STATE_STARTER_K_IN;

      end case;

    end if;

  end process p_k_in_fsm;

  -- Sequence the u input state machine.
  p_u_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      u_out_l_enable <= '0';
      u_out_p_enable <= '0';

      -- Control Internal
      index_l_u_in_loop <= ZERO_CONTROL;
      index_p_u_in_loop <= ZERO_CONTROL;

      data_u_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_u_in_fsm_int is

        when STATE_STARTER_U_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            u_out_l_enable <= '1';
            u_out_p_enable <= '1';

            -- Control Internal
            index_l_u_in_loop <= ZERO_CONTROL;
            index_p_u_in_loop <= ZERO_CONTROL;

            data_u_in_enable_int <= '0';

            -- FSM Control
            controller_u_in_fsm_int <= STATE_INPUT_U_IN_L;
          else
            -- Control Outputs
            u_out_l_enable <= '0';
            u_out_p_enable <= '0';
          end if;

        when STATE_INPUT_U_IN_L => -- STEP 1

          if ((u_in_l_enable = '1') and (u_in_p_enable = '1')) then
            -- Data Inputs
            matrix_u_in_int(to_integer(unsigned(index_l_u_in_loop)), to_integer(unsigned(index_p_u_in_loop))) <= u_in;

            -- FSM Control
            controller_u_in_fsm_int <= STATE_CLEAN_U_IN_P;
          end if;

          -- Control Outputs
          u_out_l_enable <= '0';
          u_out_p_enable <= '0';

        when STATE_INPUT_U_IN_P => -- STEP 2

          if (u_in_p_enable = '1') then
            -- Data Inputs
            matrix_u_in_int(to_integer(unsigned(index_l_u_in_loop)), to_integer(unsigned(index_p_u_in_loop))) <= u_in;

            -- FSM Control
            if (unsigned(index_p_u_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              controller_u_in_fsm_int <= STATE_CLEAN_U_IN_L;
            else
              controller_u_in_fsm_int <= STATE_CLEAN_U_IN_P;
            end if;
          end if;

          -- Control Outputs
          u_out_p_enable <= '0';

        when STATE_CLEAN_U_IN_L => -- STEP 3

          if ((unsigned(index_l_u_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_p_u_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            u_out_l_enable <= '1';
            u_out_p_enable <= '1';

            -- Control Internal
            index_l_u_in_loop <= ZERO_CONTROL;
            index_p_u_in_loop <= ZERO_CONTROL;

            data_u_in_enable_int <= '1';

            -- FSM Control
            controller_u_in_fsm_int <= STATE_STARTER_U_IN;
          elsif ((unsigned(index_l_u_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_p_u_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            u_out_l_enable <= '1';
            u_out_p_enable <= '1';

            -- Control Internal
            index_l_u_in_loop <= std_logic_vector(unsigned(index_l_u_in_loop) + unsigned(ONE_CONTROL));
            index_p_u_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_u_in_fsm_int <= STATE_INPUT_U_IN_L;
          end if;

        when STATE_CLEAN_U_IN_P => -- STEP 4

          if (unsigned(index_p_u_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            u_out_p_enable <= '1';

            -- Control Internal
            index_p_u_in_loop <= std_logic_vector(unsigned(index_p_u_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_u_in_fsm_int <= STATE_INPUT_U_IN_P;
          end if;

        when others =>

          -- FSM Control
          controller_u_in_fsm_int <= STATE_STARTER_U_IN;

      end case;

    end if;

  end process p_u_in_fsm;

  -- Sequence the v input state machine.
  p_v_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      v_out_l_enable <= '0';
      v_out_s_enable <= '0';

      -- Control Internal
      index_l_v_in_loop <= ZERO_CONTROL;
      index_s_v_in_loop <= ZERO_CONTROL;

      data_v_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_v_in_fsm_int is

        when STATE_STARTER_V_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            v_out_l_enable <= '1';
            v_out_s_enable <= '1';

            -- Control Internal
            index_l_v_in_loop <= ZERO_CONTROL;
            index_s_v_in_loop <= ZERO_CONTROL;

            data_v_in_enable_int <= '0';

            -- FSM Control
            controller_v_in_fsm_int <= STATE_INPUT_V_IN_L;
          else
            -- Control Outputs
            v_out_l_enable <= '0';
            v_out_s_enable <= '0';
          end if;

        when STATE_INPUT_V_IN_L => -- STEP 1

          if ((v_in_l_enable = '1') and (v_in_s_enable = '1')) then
            -- Data Inputs
            matrix_v_in_int(to_integer(unsigned(index_l_v_in_loop)), to_integer(unsigned(index_s_v_in_loop))) <= v_in;

            -- FSM Control
            controller_v_in_fsm_int <= STATE_CLEAN_V_IN_S;
          end if;

          -- Control Outputs
          v_out_l_enable <= '0';
          v_out_s_enable <= '0';

        when STATE_INPUT_V_IN_S => -- STEP 2

          if (v_in_s_enable = '1') then
            -- Data Inputs
            matrix_v_in_int(to_integer(unsigned(index_l_v_in_loop)), to_integer(unsigned(index_s_v_in_loop))) <= v_in;

            -- FSM Control
            if (unsigned(index_s_v_in_loop) = unsigned(size_s_in) - unsigned(ONE_CONTROL)) then
              controller_v_in_fsm_int <= STATE_CLEAN_V_IN_L;
            else
              controller_v_in_fsm_int <= STATE_CLEAN_V_IN_S;
            end if;
          end if;

          -- Control Outputs
          v_out_s_enable <= '0';

        when STATE_CLEAN_V_IN_L => -- STEP 3

          if ((unsigned(index_l_v_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_s_v_in_loop) = unsigned(size_s_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            v_out_l_enable <= '1';
            v_out_s_enable <= '1';

            -- Control Internal
            index_l_v_in_loop <= ZERO_CONTROL;
            index_s_v_in_loop <= ZERO_CONTROL;

            data_v_in_enable_int <= '1';

            -- FSM Control
            controller_v_in_fsm_int <= STATE_STARTER_V_IN;
          elsif ((unsigned(index_l_v_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_s_v_in_loop) = unsigned(size_s_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            v_out_l_enable <= '1';
            v_out_s_enable <= '1';

            -- Control Internal
            index_l_v_in_loop <= std_logic_vector(unsigned(index_l_v_in_loop) + unsigned(ONE_CONTROL));
            index_s_v_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_v_in_fsm_int <= STATE_INPUT_V_IN_L;
          end if;

        when STATE_CLEAN_V_IN_S => -- STEP 4

          if (unsigned(index_s_v_in_loop) < unsigned(size_s_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            v_out_s_enable <= '1';

            -- Control Internal
            index_s_v_in_loop <= std_logic_vector(unsigned(index_s_v_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_v_in_fsm_int <= STATE_INPUT_V_IN_S;
          end if;

        when others =>

          -- FSM Control
          controller_v_in_fsm_int <= STATE_STARTER_V_IN;

      end case;

    end if;

  end process p_v_in_fsm;

  -- Sequence the d input state machine.
  p_d_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      d_out_i_enable <= '0';
      d_out_l_enable <= '0';
      d_out_m_enable <= '0';

      -- Control Internal
      index_i_d_in_loop <= ZERO_CONTROL;
      index_l_d_in_loop <= ZERO_CONTROL;
      index_m_d_in_loop <= ZERO_CONTROL;

      data_d_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_d_in_fsm_int is

        when STATE_STARTER_D_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            d_out_i_enable <= '1';
            d_out_l_enable <= '1';
            d_out_m_enable <= '1';

            -- Control Internal
            index_i_d_in_loop <= ZERO_CONTROL;
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;

            data_d_in_enable_int <= '0';

            -- FSM Control
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_I;
          else
            -- Control Outputs
            d_out_i_enable <= '0';
            d_out_l_enable <= '0';
            d_out_m_enable <= '0';
          end if;

        when STATE_INPUT_D_IN_I => -- STEP 1

          if ((d_in_i_enable = '1') and (d_in_l_enable = '1') and (d_in_m_enable = '1')) then
            -- Data Inputs
            tensor_d_in_int(to_integer(unsigned(index_i_d_in_loop)), to_integer(unsigned(index_l_d_in_loop)), to_integer(unsigned(index_m_d_in_loop))) <= d_in;

            -- FSM Control
            controller_d_in_fsm_int <= STATE_CLEAN_D_IN_M;
          end if;

          -- Control Outputs
          d_out_i_enable <= '0';
          d_out_l_enable <= '0';
          d_out_m_enable <= '0';

        when STATE_INPUT_D_IN_L => -- STEP 2

          if ((d_in_l_enable = '1') and (d_in_m_enable = '1')) then
            -- Data Inputs
            tensor_d_in_int(to_integer(unsigned(index_i_d_in_loop)), to_integer(unsigned(index_l_d_in_loop)), to_integer(unsigned(index_m_d_in_loop))) <= d_in;

            -- FSM Control
            if (unsigned(index_m_d_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL)) then
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_L;
            else
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_M;
            end if;
          end if;

          -- Control Outputs
          d_out_l_enable <= '0';
          d_out_m_enable <= '0';

        when STATE_INPUT_D_IN_M => -- STEP 3

          if (d_in_m_enable = '1') then
            -- Data Inputs
            tensor_d_in_int(to_integer(unsigned(index_i_d_in_loop)), to_integer(unsigned(index_l_d_in_loop)), to_integer(unsigned(index_m_d_in_loop))) <= d_in;

            -- FSM Control
            if ((unsigned(index_l_d_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_d_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_I;
            elsif (unsigned(index_m_d_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL)) then
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_L;
            else
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_M;
            end if;
          end if;

          -- Control Outputs
          d_out_m_enable <= '0';

        when STATE_CLEAN_D_IN_I => -- STEP 3

          if ((unsigned(index_i_d_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_d_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_d_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            d_out_i_enable <= '1';
            d_out_l_enable <= '1';
            d_out_m_enable <= '1';

            -- Control Internal
            index_i_d_in_loop <= ZERO_CONTROL;
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;

            data_d_in_enable_int <= '1';

            -- FSM Control
            controller_d_in_fsm_int <= STATE_STARTER_D_IN;
          elsif ((unsigned(index_i_d_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_d_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_d_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            d_out_i_enable <= '1';
            d_out_l_enable <= '1';
            d_out_m_enable <= '1';

            -- Control Internal
            index_i_d_in_loop <= std_logic_vector(unsigned(index_i_d_in_loop) + unsigned(ONE_CONTROL));
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_I;
          end if;

        when STATE_CLEAN_D_IN_L => -- STEP 3

          if ((unsigned(index_l_d_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_d_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            d_out_l_enable <= '1';
            d_out_m_enable <= '1';

            -- Control Internal
            index_l_d_in_loop <= std_logic_vector(unsigned(index_l_d_in_loop) + unsigned(ONE_CONTROL));
            index_m_d_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_L;
          end if;

        when STATE_CLEAN_D_IN_M => -- STEP 4

          if (unsigned(index_m_d_in_loop) < unsigned(size_m_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            d_out_m_enable <= '1';

            -- Control Internal
            index_m_d_in_loop <= std_logic_vector(unsigned(index_m_d_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_M;
          end if;

        when others =>

          -- FSM Control
          controller_d_in_fsm_int <= STATE_STARTER_D_IN;

      end case;

    end if;

  end process p_d_in_fsm;

  -- Sequence the b input state machine.
  p_b_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      b_out_enable <= '0';

      -- Control Internal
      index_l_b_in_loop <= ZERO_CONTROL;

      data_b_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_b_in_fsm_int is

        when STATE_STARTER_B_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            b_out_enable <= '1';

            -- Control Internal
            index_l_b_in_loop <= ZERO_CONTROL;

            data_b_in_enable_int <= '0';

            -- FSM Control
            controller_b_in_fsm_int <= STATE_INPUT_B_IN_L;
          else
            -- Control Outputs
            b_out_enable <= '0';
          end if;

        when STATE_INPUT_B_IN_L => -- STEP 1

          if (b_in_enable = '1') then
            -- Data Inputs
            vector_b_in_int(to_integer(unsigned(index_l_b_in_loop))) <= b_in;

            -- FSM Control
            controller_b_in_fsm_int <= STATE_CLEAN_B_IN_L;
          end if;

          -- Control Outputs
          b_out_enable <= '0';

        when STATE_CLEAN_B_IN_L => -- STEP 2

          if (unsigned(index_l_b_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            b_out_enable <= '1';

            -- Control Internal
            index_l_b_in_loop <= ZERO_CONTROL;

            data_b_in_enable_int <= '1';

            -- FSM Control
            controller_b_in_fsm_int <= STATE_STARTER_B_IN;
          elsif (unsigned(index_l_b_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            b_out_enable <= '1';

            -- Control Internal
            index_l_b_in_loop <= std_logic_vector(unsigned(index_l_b_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_b_in_fsm_int <= STATE_INPUT_B_IN_L;
          end if;

        when others =>

          -- FSM Control
          controller_b_in_fsm_int <= STATE_STARTER_B_IN;

      end case;

    end if;

  end process p_b_in_fsm;

  -- Sequence the x input state machine.
  p_x_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      x_out_enable <= '0';

      -- Control Internal
      index_x_x_in_loop <= ZERO_CONTROL;

      data_x_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_x_in_fsm_int is

        when STATE_STARTER_X_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            x_out_enable <= '1';

            -- Control Internal
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= '0';

            -- FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_X;
          else
            -- Control Outputs
            x_out_enable <= '0';
          end if;

        when STATE_INPUT_X_IN_X => -- STEP 1

          if (x_in_enable = '1') then
            -- Data Inputs
            vector_x_in_int(to_integer(unsigned(index_x_x_in_loop))) <= x_in;

            -- FSM Control
            controller_x_in_fsm_int <= STATE_CLEAN_X_IN_X;
          end if;

          -- Control Outputs
          x_out_enable <= '0';

        when STATE_CLEAN_X_IN_X => -- STEP 2

          if (unsigned(index_x_x_in_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            x_out_enable <= '1';

            -- Control Internal
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= '1';

            -- FSM Control
            controller_x_in_fsm_int <= STATE_STARTER_X_IN;
          elsif (unsigned(index_x_x_in_loop) < unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            x_out_enable <= '1';

            -- Control Internal
            index_x_x_in_loop <= std_logic_vector(unsigned(index_x_x_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_X;
          end if;

        when others =>

          -- FSM Control
          controller_x_in_fsm_int <= STATE_STARTER_X_IN;

      end case;

    end if;

  end process p_x_in_fsm;

  -- Sequence the r input state machine.
  p_r_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      r_out_i_enable <= '0';
      r_out_k_enable <= '0';

      -- Control Internal
      index_i_r_in_loop <= ZERO_CONTROL;
      index_k_r_in_loop <= ZERO_CONTROL;

      data_r_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_r_in_fsm_int is

        when STATE_STARTER_R_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            r_out_i_enable <= '1';
            r_out_k_enable <= '1';

            -- Control Internal
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= '0';

            -- FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_I;
          else
            -- Control Outputs
            r_out_i_enable <= '0';
            r_out_k_enable <= '0';
          end if;

        when STATE_INPUT_R_IN_I => -- STEP 1

          if ((r_in_i_enable = '1') and (r_in_k_enable = '1')) then
            -- Data Inputs
            matrix_r_in_int(to_integer(unsigned(index_i_r_in_loop)), to_integer(unsigned(index_k_r_in_loop))) <= r_in;

            -- FSM Control
            controller_r_in_fsm_int <= STATE_CLEAN_R_IN_K;
          end if;

          -- Control Outputs
          r_out_i_enable <= '0';
          r_out_k_enable <= '0';

        when STATE_INPUT_R_IN_K => -- STEP 2

          if (r_in_k_enable = '1') then
            -- Data Inputs
            matrix_r_in_int(to_integer(unsigned(index_i_r_in_loop)), to_integer(unsigned(index_k_r_in_loop))) <= r_in;

            -- FSM Control
            if (unsigned(index_k_r_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_I;
            else
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_K;
            end if;
          end if;

          -- Control Outputs
          r_out_k_enable <= '0';

        when STATE_CLEAN_R_IN_I => -- STEP 3

          if ((unsigned(index_i_r_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_r_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            r_out_i_enable <= '1';
            r_out_k_enable <= '1';

            -- Control Internal
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= '1';

            -- FSM Control
            controller_r_in_fsm_int <= STATE_STARTER_R_IN;
          elsif ((unsigned(index_i_r_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_r_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            r_out_i_enable <= '1';
            r_out_k_enable <= '1';

            -- Control Internal
            index_i_r_in_loop <= std_logic_vector(unsigned(index_i_r_in_loop) + unsigned(ONE_CONTROL));
            index_k_r_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_I;
          end if;

        when STATE_CLEAN_R_IN_K => -- STEP 4

          if (unsigned(index_k_r_in_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            r_out_k_enable <= '1';

            -- Control Internal
            index_k_r_in_loop <= std_logic_vector(unsigned(index_k_r_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_K;
          end if;

        when others =>

          -- FSM Control
          controller_r_in_fsm_int <= STATE_STARTER_R_IN;

      end case;

    end if;

  end process p_r_in_fsm;

  -- Sequence the rho input state machine.
  p_rho_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      rho_out_i_enable <= '0';
      rho_out_m_enable <= '0';

      -- Control Internal
      index_i_rho_in_loop <= ZERO_CONTROL;
      index_m_rho_in_loop <= ZERO_CONTROL;

      data_rho_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_rho_in_fsm_int is

        when STATE_STARTER_RHO_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            rho_out_i_enable <= '1';
            rho_out_m_enable <= '1';

            -- Control Internal
            index_i_rho_in_loop <= ZERO_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            data_rho_in_enable_int <= '0';

            -- FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_I;
          else
            -- Control Outputs
            rho_out_i_enable <= '0';
            rho_out_m_enable <= '0';
          end if;

        when STATE_INPUT_RHO_IN_I => -- STEP 1

          if ((rho_in_i_enable = '1') and (rho_in_m_enable = '1')) then
            -- Data Inputs
            matrix_rho_in_int(to_integer(unsigned(index_i_rho_in_loop)), to_integer(unsigned(index_m_rho_in_loop))) <= rho_in;

            -- FSM Control
            controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_M;
          end if;

          -- Control Outputs
          rho_out_i_enable <= '0';
          rho_out_m_enable <= '0';

        when STATE_INPUT_RHO_IN_M => -- STEP 2

          if (rho_in_m_enable = '1') then
            -- Data Inputs
            matrix_rho_in_int(to_integer(unsigned(index_i_rho_in_loop)), to_integer(unsigned(index_m_rho_in_loop))) <= rho_in;

            -- FSM Control
            if (unsigned(index_m_rho_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL)) then
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_I;
            else
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_M;
            end if;
          end if;

          -- Control Outputs
          rho_out_m_enable <= '0';

        when STATE_CLEAN_RHO_IN_I => -- STEP 3

          if ((unsigned(index_i_rho_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_rho_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            rho_out_i_enable <= '1';
            rho_out_m_enable <= '1';

            -- Control Internal
            index_i_rho_in_loop <= ZERO_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            data_rho_in_enable_int <= '1';

            -- FSM Control
            controller_rho_in_fsm_int <= STATE_STARTER_RHO_IN;
          elsif ((unsigned(index_i_rho_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_rho_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            rho_out_i_enable <= '1';
            rho_out_m_enable <= '1';

            -- Control Internal
            index_i_rho_in_loop <= std_logic_vector(unsigned(index_i_rho_in_loop) + unsigned(ONE_CONTROL));
            index_m_rho_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_I;
          end if;

        when STATE_CLEAN_RHO_IN_M => -- STEP 4

          if (unsigned(index_m_rho_in_loop) < unsigned(size_m_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            rho_out_m_enable <= '1';

            -- Control Internal
            index_m_rho_in_loop <= std_logic_vector(unsigned(index_m_rho_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_M;
          end if;

        when others =>

          -- FSM Control
          controller_rho_in_fsm_int <= STATE_STARTER_RHO_IN;

      end case;

    end if;

  end process p_rho_in_fsm;

  -- Sequence the xi input state machine.
  p_xi_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      xi_out_enable <= '0';

      -- Control Internal
      index_s_xi_in_loop <= ZERO_CONTROL;

      data_xi_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_xi_in_fsm_int is

        when STATE_STARTER_XI_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            xi_out_enable <= '1';

            -- Control Internal
            index_s_xi_in_loop <= ZERO_CONTROL;

            data_xi_in_enable_int <= '0';

            -- FSM Control
            controller_xi_in_fsm_int <= STATE_INPUT_XI_IN_S;
          else
            -- Control Outputs
            xi_out_enable <= '0';
          end if;

        when STATE_INPUT_XI_IN_S => -- STEP 1

          if (xi_in_enable = '1') then
            -- Data Inputs
            vector_xi_in_int(to_integer(unsigned(index_s_xi_in_loop))) <= xi_in;

            -- FSM Control
            controller_xi_in_fsm_int <= STATE_CLEAN_XI_IN_S;
          end if;

          -- Control Outputs
          xi_out_enable <= '0';

        when STATE_CLEAN_XI_IN_S => -- STEP 2

          if (unsigned(index_s_xi_in_loop) = unsigned(size_s_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            xi_out_enable <= '1';

            -- Control Internal
            index_s_xi_in_loop <= ZERO_CONTROL;

            data_xi_in_enable_int <= '1';

            -- FSM Control
            controller_xi_in_fsm_int <= STATE_STARTER_XI_IN;
          elsif (unsigned(index_s_xi_in_loop) < unsigned(size_s_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            xi_out_enable <= '1';

            -- Control Internal
            index_s_xi_in_loop <= std_logic_vector(unsigned(index_s_xi_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_xi_in_fsm_int <= STATE_INPUT_XI_IN_S;
          end if;

        when others =>

          -- FSM Control
          controller_xi_in_fsm_int <= STATE_STARTER_XI_IN;

      end case;

    end if;

  end process p_xi_in_fsm;

  -- Sequence the h input state machine.
  p_h_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      h_out_enable <= '0';

      -- Control Internal
      index_l_h_in_loop <= ZERO_CONTROL;

      data_h_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_h_in_fsm_int is

        when STATE_STARTER_H_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            h_out_enable <= '1';

            -- Control Internal
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= '0';

            -- FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_L;
          else
            -- Control Outputs
            h_out_enable <= '0';
          end if;

        when STATE_INPUT_H_IN_L => -- STEP 1

          if (h_in_enable = '1') then
            -- Data Inputs
            vector_h_in_int(to_integer(unsigned(index_l_h_in_loop))) <= h_in;

            -- FSM Control
            controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
          end if;

          -- Control Outputs
          h_out_enable <= '0';

        when STATE_CLEAN_H_IN_L => -- STEP 2

          if (unsigned(index_l_h_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            h_out_enable <= '1';

            -- Control Internal
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= '1';

            -- FSM Control
            controller_h_in_fsm_int <= STATE_STARTER_H_IN;
          elsif (unsigned(index_l_h_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            h_out_enable <= '1';

            -- Control Internal
            index_l_h_in_loop <= std_logic_vector(unsigned(index_l_h_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_L;
          end if;

        when others =>

          -- FSM Control
          controller_h_in_fsm_int <= STATE_STARTER_H_IN;

      end case;

    end if;

  end process p_h_in_fsm;

  -- OPS CONTROL

  -- K(i;l;k)*r(t;i;k)
  -- Sequence the first tensor matrix convolution state machine.
  p_first_tensor_matrix_convolution_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_first_tensor_matrix_convolution <= '0';

      data_a_in_i_enable_first_tensor_matrix_convolution <= '0';
      data_a_in_j_enable_first_tensor_matrix_convolution <= '0';
      data_a_in_k_enable_first_tensor_matrix_convolution <= '0';
      data_b_in_i_enable_first_tensor_matrix_convolution <= '0';
      data_b_in_j_enable_first_tensor_matrix_convolution <= '0';

      data_first_tensor_matrix_convolution_enable_int <= '0';

      index_i_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
      index_j_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
      index_k_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

      index_i_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
      index_j_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

      -- Data Internal
      size_a_i_in_first_tensor_matrix_convolution <= ZERO_CONTROL;
      size_a_j_in_first_tensor_matrix_convolution <= ZERO_CONTROL;
      size_a_k_in_first_tensor_matrix_convolution <= ZERO_CONTROL;
      size_b_i_in_first_tensor_matrix_convolution <= ZERO_CONTROL;
      size_b_j_in_first_tensor_matrix_convolution <= ZERO_CONTROL;

      data_a_in_first_tensor_matrix_convolution <= ZERO_DATA;
      data_b_in_first_tensor_matrix_convolution <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_first_tensor_matrix_convolution_fsm_int is

        when STATE_STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION => -- STEP 0

          -- Control Internal
          start_first_tensor_matrix_convolution <= '0';

          data_a_in_i_enable_first_tensor_matrix_convolution <= '0';
          data_a_in_j_enable_first_tensor_matrix_convolution <= '0';
          data_a_in_k_enable_first_tensor_matrix_convolution <= '0';
          data_b_in_i_enable_first_tensor_matrix_convolution <= '0';
          data_b_in_j_enable_first_tensor_matrix_convolution <= '0';

          -- Data Internal
          data_a_in_first_tensor_matrix_convolution <= ZERO_DATA;
          data_b_in_first_tensor_matrix_convolution <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_first_tensor_matrix_convolution_enable_int <= '0';

            -- FSM Control
            controller_first_tensor_matrix_convolution_fsm_int <= STATE_ENABLER_FIRST_TENSOR_MATRIX_CONVOLUTION;
          end if;

        when STATE_ENABLER_FIRST_TENSOR_MATRIX_CONVOLUTION => -- STEP 1

          if (data_k_in_enable_int = '1' and data_r_in_enable_int = '1') then
            if (unsigned(index_i_first_tensor_matrix_convolution_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_first_tensor_matrix_convolution_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_first_tensor_matrix_convolution_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_first_tensor_matrix_convolution <= '1';

              index_i_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_j_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_k_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

              index_i_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_j_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;

              -- Data Inputs
              size_a_i_in_first_tensor_matrix_convolution <= size_r_in;
              size_a_j_in_first_tensor_matrix_convolution <= size_l_in;
              size_a_k_in_first_tensor_matrix_convolution <= size_w_in;
              size_b_i_in_first_tensor_matrix_convolution <= size_r_in;
              size_b_j_in_first_tensor_matrix_convolution <= size_w_in;
            end if;

            -- FSM Control
            controller_first_tensor_matrix_convolution_fsm_int <= STATE_OPERATION_FIRST_TENSOR_MATRIX_CONVOLUTION;
          end if;

        when STATE_OPERATION_FIRST_TENSOR_MATRIX_CONVOLUTION => -- STEP 2

          if (data_i_enable_first_tensor_matrix_convolution = '1' and data_j_enable_first_tensor_matrix_convolution = '1' and data_k_enable_first_tensor_matrix_convolution = '1') then
            -- Data Inputs
            data_a_in_first_tensor_matrix_convolution <= tensor_k_in_int(to_integer(unsigned(index_i_first_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_first_tensor_matrix_convolution_loop)), to_integer(unsigned(index_k_first_tensor_matrix_convolution_loop)));
            data_b_in_first_tensor_matrix_convolution <= matrix_r_in_int(to_integer(unsigned(index_i_first_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_first_tensor_matrix_convolution_loop)));

            -- Control Internal
            data_a_in_i_enable_first_tensor_matrix_convolution <= '1';
            data_a_in_j_enable_first_tensor_matrix_convolution <= '1';
            data_a_in_k_enable_first_tensor_matrix_convolution <= '1';
            data_b_in_i_enable_first_tensor_matrix_convolution <= '1';
            data_b_in_j_enable_first_tensor_matrix_convolution <= '1';

            if ((unsigned(index_i_first_tensor_matrix_convolution_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_first_tensor_matrix_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_first_tensor_matrix_convolution_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
              index_i_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            elsif ((unsigned(index_i_first_tensor_matrix_convolution_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_first_tensor_matrix_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_first_tensor_matrix_convolution_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
              index_i_first_tensor_matrix_convolution_loop <= std_logic_vector(unsigned(index_i_first_tensor_matrix_convolution_loop) + unsigned(ONE_CONTROL));
            end if;

            index_j_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
          elsif (data_j_enable_first_tensor_matrix_convolution = '1' and data_k_enable_first_tensor_matrix_convolution = '1') then
            -- Data Inputs
            data_a_in_first_tensor_matrix_convolution <= tensor_k_in_int(to_integer(unsigned(index_i_first_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_first_tensor_matrix_convolution_loop)), to_integer(unsigned(index_k_first_tensor_matrix_convolution_loop)));
            data_b_in_first_tensor_matrix_convolution <= matrix_r_in_int(to_integer(unsigned(index_i_first_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_first_tensor_matrix_convolution_loop)));

            -- Control Internal
            data_a_in_j_enable_first_tensor_matrix_convolution <= '1';
            data_a_in_k_enable_first_tensor_matrix_convolution <= '1';
            data_b_in_j_enable_first_tensor_matrix_convolution <= '1';

            if ((unsigned(index_j_first_tensor_matrix_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_first_tensor_matrix_convolution_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
              index_j_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            elsif ((unsigned(index_j_first_tensor_matrix_convolution_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_first_tensor_matrix_convolution_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
              index_j_first_tensor_matrix_convolution_loop <= std_logic_vector(unsigned(index_j_first_tensor_matrix_convolution_loop) + unsigned(ONE_CONTROL));
            end if;

            index_k_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
          elsif (data_k_enable_first_tensor_matrix_convolution = '1') then
            -- Data Inputs
            data_a_in_first_tensor_matrix_convolution <= tensor_k_in_int(to_integer(unsigned(index_i_first_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_first_tensor_matrix_convolution_loop)), to_integer(unsigned(index_k_first_tensor_matrix_convolution_loop)));

            -- Control Internal
            data_a_in_k_enable_first_tensor_matrix_convolution <= '1';

            if (unsigned(index_k_first_tensor_matrix_convolution_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
              index_k_first_tensor_matrix_convolution_loop <= std_logic_vector(unsigned(index_k_first_tensor_matrix_convolution_loop) + unsigned(ONE_CONTROL));
            end if;
          else
            -- Control Internal
            data_a_in_i_enable_first_tensor_matrix_convolution <= '0';
            data_a_in_j_enable_first_tensor_matrix_convolution <= '0';
            data_a_in_k_enable_first_tensor_matrix_convolution <= '0';
            data_b_in_i_enable_first_tensor_matrix_convolution <= '0';
            data_b_in_j_enable_first_tensor_matrix_convolution <= '0';
          end if;

          if (data_out_i_enable_first_tensor_matrix_convolution = '1' and data_out_j_enable_first_tensor_matrix_convolution = '1') then
            -- Data Internal
            matrix_one_operation_int(to_integer(unsigned(index_i_out_first_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_out_first_tensor_matrix_convolution_loop))) <= data_out_first_tensor_matrix_convolution;

            -- Control Internal
            if (unsigned(index_i_out_first_tensor_matrix_convolution_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
              index_i_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            else
              index_i_out_first_tensor_matrix_convolution_loop <= std_logic_vector(unsigned(index_i_out_first_tensor_matrix_convolution_loop) + unsigned(ONE_CONTROL));
            end if;

            index_j_out_first_tensor_matrix_convolution_loop <= ZERO_CONTROL;
          elsif (data_out_j_enable_first_tensor_matrix_convolution = '1') then
            -- Data Internal
            matrix_one_operation_int(to_integer(unsigned(index_i_out_first_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_out_first_tensor_matrix_convolution_loop))) <= data_out_first_tensor_matrix_convolution;

            -- Control Internal
            if (unsigned(index_j_out_first_tensor_matrix_convolution_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
              index_j_out_first_tensor_matrix_convolution_loop <= std_logic_vector(unsigned(index_j_out_first_tensor_matrix_convolution_loop) + unsigned(ONE_CONTROL));
            end if;
          end if;

          -- Control Internal
          start_first_tensor_matrix_convolution <= '0';

          if (ready_first_tensor_matrix_convolution = '1') then
            -- Control Internal
            data_first_tensor_matrix_convolution_enable_int <= '1';

            -- FSM Control
            controller_first_tensor_matrix_convolution_fsm_int <= STATE_STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION;
          end if;

        when others =>

          -- FSM Control
          controller_first_tensor_matrix_convolution_fsm_int <= STATE_STARTER_FIRST_TENSOR_MATRIX_CONVOLUTION;

      end case;

    end if;

  end process p_first_tensor_matrix_convolution_fsm;

  -- Sequence the first vector summation state machine.
  p_first_vector_summation_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_first_vector_summation <= '0';

      data_in_enable_first_vector_summation        <= '0';
      data_in_length_enable_first_vector_summation <= '0';

      data_first_vector_summation_enable_int <= '0';

      index_length_first_vector_summation_loop <= ZERO_CONTROL;
      index_first_vector_summation_loop        <= ZERO_CONTROL;

      index_out_length_first_vector_summation_loop <= ZERO_CONTROL;

      -- Data Internal
      length_in_first_vector_summation <= ZERO_CONTROL;
      size_in_first_vector_summation   <= ZERO_CONTROL;

      data_in_first_vector_summation <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_first_vector_summation_fsm_int is

        when STATE_STARTER_FIRST_VECTOR_SUMMATION => -- STEP 0

          -- Control Internal
          start_first_vector_summation <= '0';

          data_in_enable_first_vector_summation        <= '0';
          data_in_length_enable_first_vector_summation <= '0';

          -- Data Internal
          data_in_first_vector_summation <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_first_vector_summation_enable_int <= '0';

            -- FSM Control
            controller_first_vector_summation_fsm_int <= STATE_ENABLER_FIRST_VECTOR_SUMMATION;
          end if;

        when STATE_ENABLER_FIRST_VECTOR_SUMMATION => -- STEP 1

          if (data_first_tensor_matrix_convolution_enable_int = '1') then
            if (unsigned(index_length_first_vector_summation_loop) = unsigned(ZERO_CONTROL) and unsigned(index_first_vector_summation_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_first_vector_summation <= '1';

              index_length_first_vector_summation_loop <= ZERO_CONTROL;
              index_first_vector_summation_loop        <= ZERO_CONTROL;

              index_out_length_first_vector_summation_loop <= ZERO_CONTROL;

              -- Data Inputs
              length_in_first_vector_summation <= size_l_in;
              size_in_first_vector_summation   <= size_r_in;
            end if;

            -- FSM Control
            controller_first_vector_summation_fsm_int <= STATE_OPERATION_FIRST_VECTOR_SUMMATION;
          end if;

        when STATE_OPERATION_FIRST_VECTOR_SUMMATION => -- STEP 2

          if (data_enable_first_vector_summation = '1' and data_length_enable_first_vector_summation = '1') then
            -- Data Inputs
            data_in_first_vector_summation <= matrix_one_operation_int(to_integer(unsigned(index_length_first_vector_summation_loop)), to_integer(unsigned(index_first_vector_summation_loop)));

            -- Control Internal
            data_in_enable_first_vector_summation        <= '1';
            data_in_length_enable_first_vector_summation <= '1';

            if ((unsigned(index_length_first_vector_summation_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_first_vector_summation_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL))) then
              index_length_first_vector_summation_loop <= ZERO_CONTROL;
            elsif ((unsigned(index_length_first_vector_summation_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_first_vector_summation_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL))) then
              index_length_first_vector_summation_loop <= std_logic_vector(unsigned(index_length_first_vector_summation_loop) + unsigned(ONE_CONTROL));
            end if;

            index_first_vector_summation_loop <= ZERO_CONTROL;
          elsif (data_length_enable_first_vector_summation = '1') then
            -- Data Inputs
            data_in_first_vector_summation <= matrix_one_operation_int(to_integer(unsigned(index_length_first_vector_summation_loop)), to_integer(unsigned(index_first_vector_summation_loop)));

            -- Control Internal
            data_in_length_enable_first_vector_summation <= '1';

            if (unsigned(index_first_vector_summation_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
              index_first_vector_summation_loop <= std_logic_vector(unsigned(index_first_vector_summation_loop) + unsigned(ONE_CONTROL));
            end if;
          else
            -- Control Internal
            data_in_enable_first_vector_summation        <= '0';
            data_in_length_enable_first_vector_summation <= '0';
          end if;

          if (data_out_enable_first_vector_summation = '1') then
            -- Data Internal
            vector_one_operation_int(to_integer(unsigned(index_out_length_first_vector_summation_loop))) <= data_out_first_vector_summation;

            -- Control Internal
            if (unsigned(index_out_length_first_vector_summation_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              index_out_length_first_vector_summation_loop <= ZERO_CONTROL;
            else
              index_out_length_first_vector_summation_loop <= std_logic_vector(unsigned(index_out_length_first_vector_summation_loop) + unsigned(ONE_CONTROL));
            end if;
          end if;

          -- Control Internal
          start_first_vector_summation <= '0';

          if (ready_first_vector_summation = '1') then
            -- Control Internal
            data_first_vector_summation_enable_int <= '1';

            -- FSM Control
            controller_first_vector_summation_fsm_int <= STATE_STARTER_FIRST_VECTOR_SUMMATION;
          end if;

        when others =>

          -- FSM Control
          controller_first_vector_summation_fsm_int <= STATE_STARTER_FIRST_VECTOR_SUMMATION;

      end case;

    end if;

  end process p_first_vector_summation_fsm;

  -- W(l;x)*x(t;x)
  -- Sequence the first matrix vector convolution state machine.
  p_first_matrix_vector_convolution_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_first_matrix_vector_convolution <= '0';

      data_a_in_i_enable_first_matrix_vector_convolution <= '0';
      data_a_in_j_enable_first_matrix_vector_convolution <= '0';
      data_b_in_enable_first_matrix_vector_convolution   <= '0';

      data_first_matrix_vector_convolution_enable_int <= '0';

      index_i_first_matrix_vector_convolution_loop <= ZERO_CONTROL;
      index_j_first_matrix_vector_convolution_loop <= ZERO_CONTROL;

      index_i_out_first_matrix_vector_convolution_loop <= ZERO_CONTROL;

      -- Data Internal
      size_a_i_in_first_matrix_vector_convolution <= ZERO_CONTROL;
      size_a_j_in_first_matrix_vector_convolution <= ZERO_CONTROL;
      size_b_in_first_matrix_vector_convolution   <= ZERO_CONTROL;

      data_a_in_first_matrix_vector_convolution <= ZERO_DATA;
      data_b_in_first_matrix_vector_convolution <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_first_matrix_vector_convolution_fsm_int is

        when STATE_STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION => -- STEP 0

          -- Control Internal
          start_first_matrix_vector_convolution <= '0';

          data_a_in_i_enable_first_matrix_vector_convolution <= '0';
          data_a_in_j_enable_first_matrix_vector_convolution <= '0';
          data_b_in_enable_first_matrix_vector_convolution   <= '0';

          -- Data Internal
          data_a_in_first_matrix_vector_convolution <= ZERO_DATA;
          data_b_in_first_matrix_vector_convolution <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_first_matrix_vector_convolution_enable_int <= '0';

            -- FSM Control
            controller_first_matrix_vector_convolution_fsm_int <= STATE_ENABLER_FIRST_MATRIX_VECTOR_CONVOLUTION;
          end if;

        when STATE_ENABLER_FIRST_MATRIX_VECTOR_CONVOLUTION => -- STEP 1

          if (data_w_in_enable_int = '1' and data_x_in_enable_int = '1') then
            if (unsigned(index_i_first_matrix_vector_convolution_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_first_matrix_vector_convolution_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_first_matrix_vector_convolution <= '1';

              index_i_first_matrix_vector_convolution_loop <= ZERO_CONTROL;
              index_j_first_matrix_vector_convolution_loop <= ZERO_CONTROL;

              index_i_out_first_matrix_vector_convolution_loop <= ZERO_CONTROL;

              -- Data Inputs
              size_a_i_in_first_matrix_vector_convolution <= size_l_in;
              size_a_j_in_first_matrix_vector_convolution <= size_x_in;
              size_b_in_first_matrix_vector_convolution   <= size_x_in;
            end if;

            -- FSM Control
            controller_first_matrix_vector_convolution_fsm_int <= STATE_OPERATION_FIRST_MATRIX_VECTOR_CONVOLUTION;
          end if;

        when STATE_OPERATION_FIRST_MATRIX_VECTOR_CONVOLUTION => -- STEP 2

          if (data_i_enable_first_matrix_vector_convolution = '1' and data_j_enable_first_matrix_vector_convolution = '1') then
            -- Data Inputs
            data_a_in_first_matrix_vector_convolution <= matrix_w_in_int(to_integer(unsigned(index_i_first_matrix_vector_convolution_loop)), to_integer(unsigned(index_j_first_matrix_vector_convolution_loop)));
            data_b_in_first_matrix_vector_convolution <= vector_x_in_int(to_integer(unsigned(index_i_first_matrix_vector_convolution_loop)));

            -- Control Internal
            data_a_in_i_enable_first_matrix_vector_convolution <= '1';
            data_a_in_j_enable_first_matrix_vector_convolution <= '1';
            data_b_in_enable_first_matrix_vector_convolution   <= '1';

            if ((unsigned(index_i_first_matrix_vector_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_first_matrix_vector_convolution_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
              index_i_first_matrix_vector_convolution_loop <= ZERO_CONTROL;
            elsif ((unsigned(index_i_first_matrix_vector_convolution_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_first_matrix_vector_convolution_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
              index_i_first_matrix_vector_convolution_loop <= std_logic_vector(unsigned(index_i_first_matrix_vector_convolution_loop) + unsigned(ONE_CONTROL));
            end if;

            index_j_first_matrix_vector_convolution_loop <= ZERO_CONTROL;
          elsif (data_j_enable_first_matrix_vector_convolution = '1') then
            -- Data Inputs
            data_a_in_first_matrix_vector_convolution <= matrix_w_in_int(to_integer(unsigned(index_i_first_matrix_vector_convolution_loop)), to_integer(unsigned(index_j_first_matrix_vector_convolution_loop)));

            -- Control Internal
            data_a_in_j_enable_first_matrix_vector_convolution <= '1';

            if (unsigned(index_j_first_matrix_vector_convolution_loop) < unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
              index_j_first_matrix_vector_convolution_loop <= std_logic_vector(unsigned(index_j_first_matrix_vector_convolution_loop) + unsigned(ONE_CONTROL));
            end if;
          else
            -- Control Internal
            data_a_in_i_enable_first_matrix_vector_convolution <= '0';
            data_a_in_j_enable_first_matrix_vector_convolution <= '0';
            data_b_in_enable_first_matrix_vector_convolution   <= '0';
          end if;

          if (data_out_enable_first_matrix_vector_convolution = '1') then
            -- Data Internal
            vector_two_operation_int(to_integer(unsigned(index_i_out_first_matrix_vector_convolution_loop))) <= data_out_first_matrix_vector_convolution;

            -- Control Internal
            if (unsigned(index_i_out_first_matrix_vector_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              index_i_out_first_matrix_vector_convolution_loop <= ZERO_CONTROL;
            else
              index_i_out_first_matrix_vector_convolution_loop <= std_logic_vector(unsigned(index_i_out_first_matrix_vector_convolution_loop) + unsigned(ONE_CONTROL));
            end if;
          end if;

          -- Control Internal
          start_first_matrix_vector_convolution <= '0';

          if (ready_first_matrix_vector_convolution = '1') then
            -- Control Internal
            data_first_matrix_vector_convolution_enable_int <= '1';

            -- FSM Control
            controller_first_matrix_vector_convolution_fsm_int <= STATE_STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION;
          end if;

        when others =>

          -- FSM Control
          controller_first_matrix_vector_convolution_fsm_int <= STATE_STARTER_FIRST_MATRIX_VECTOR_CONVOLUTION;

      end case;

    end if;

  end process p_first_matrix_vector_convolution_fsm;

  -- Sequence the first vector float adder state machine.
  p_first_vector_float_adder_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_first_vector_float_adder <= '0';

      data_a_in_enable_first_vector_float_adder <= '0';
      data_b_in_enable_first_vector_float_adder <= '0';

      data_first_vector_float_adder_enable_int <= '0';

      index_first_vector_float_adder_loop <= ZERO_CONTROL;

      -- Data Internal
      operation_first_vector_float_adder <= '0';

      size_in_first_vector_float_adder <= ZERO_CONTROL;

      data_a_in_first_vector_float_adder <= ZERO_DATA;
      data_b_in_first_vector_float_adder <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_first_vector_float_adder_fsm_int is

        when STATE_STARTER_FIRST_VECTOR_FLOAT_ADDER => -- STEP 0

          -- Control Internal
          start_first_vector_float_adder <= '0';

          data_a_in_enable_first_vector_float_adder <= '0';
          data_b_in_enable_first_vector_float_adder <= '0';

          if (ready_first_vector_float_adder = '1') then
            data_first_vector_float_adder_enable_int <= '1';
          end if;

          -- Data Internal
          data_a_in_first_vector_float_adder <= ZERO_DATA;
          data_b_in_first_vector_float_adder <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_first_vector_float_adder_enable_int <= '0';

            -- FSM Control
            controller_first_vector_float_adder_fsm_int <= STATE_ENABLER_FIRST_VECTOR_FLOAT_ADDER;
          end if;

        when STATE_ENABLER_FIRST_VECTOR_FLOAT_ADDER => -- STEP 1

          if (data_first_vector_summation_enable_int = '1' and data_first_matrix_vector_convolution_enable_int = '1') then
            if (unsigned(index_first_vector_float_adder_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_first_vector_float_adder <= '1';

              index_first_vector_float_adder_loop <= ZERO_CONTROL;

              -- Data Inputs
              operation_first_vector_float_adder <= '0';

              size_in_first_vector_float_adder <= size_l_in;
            end if;

            -- FSM Control
            controller_first_vector_float_adder_fsm_int <= STATE_OPERATION_FIRST_VECTOR_FLOAT_ADDER;
          end if;

        when STATE_OPERATION_FIRST_VECTOR_FLOAT_ADDER => -- STEP 2

          if (data_out_enable_first_vector_float_adder = '1') then
            if (unsigned(index_first_vector_float_adder_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Inputs
              data_a_in_first_vector_float_adder <= vector_one_operation_int(to_integer(unsigned(index_first_vector_float_adder_loop)));
              data_b_in_first_vector_float_adder <= vector_two_operation_int(to_integer(unsigned(index_first_vector_float_adder_loop)));

              -- Control Internal
              data_a_in_enable_first_vector_float_adder <= '1';
              data_b_in_enable_first_vector_float_adder <= '1';

              index_first_vector_float_adder_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_first_vector_float_adder_fsm_int <= STATE_STARTER_FIRST_VECTOR_FLOAT_ADDER;
            else
              -- Data Inputs
              data_a_in_first_vector_float_adder <= vector_one_operation_int(to_integer(unsigned(index_first_vector_float_adder_loop)));
              data_b_in_first_vector_float_adder <= vector_two_operation_int(to_integer(unsigned(index_first_vector_float_adder_loop)));

              -- Control Internal
              data_a_in_enable_first_vector_float_adder <= '1';
              data_b_in_enable_first_vector_float_adder <= '1';

              index_first_vector_float_adder_loop <= std_logic_vector(unsigned(index_first_vector_float_adder_loop) + unsigned(ONE_CONTROL));
            end if;

            -- Data Internal
            vector_three_operation_int(to_integer(unsigned(index_first_vector_float_adder_loop))) <= data_out_first_vector_float_adder;
          else
            -- Control Internal
            start_first_vector_float_adder <= '0';

            data_a_in_enable_first_vector_float_adder <= '0';
            data_b_in_enable_first_vector_float_adder <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_first_vector_float_adder_fsm_int <= STATE_STARTER_FIRST_VECTOR_FLOAT_ADDER;

      end case;

    end if;

  end process p_first_vector_float_adder_fsm;

  -- V(l;s)*xi(t;s)
  -- Sequence the second matrix vector convolution state machine.
  p_second_matrix_vector_convolution_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_second_matrix_vector_convolution <= '0';

      data_a_in_i_enable_second_matrix_vector_convolution <= '0';
      data_a_in_j_enable_second_matrix_vector_convolution <= '0';
      data_b_in_enable_second_matrix_vector_convolution   <= '0';

      data_second_matrix_vector_convolution_enable_int <= '0';

      index_i_second_matrix_vector_convolution_loop <= ZERO_CONTROL;
      index_j_second_matrix_vector_convolution_loop <= ZERO_CONTROL;

      index_i_out_second_matrix_vector_convolution_loop <= ZERO_CONTROL;

      -- Data Internal
      size_a_i_in_second_matrix_vector_convolution <= ZERO_CONTROL;
      size_a_j_in_second_matrix_vector_convolution <= ZERO_CONTROL;
      size_b_in_second_matrix_vector_convolution   <= ZERO_CONTROL;

      data_a_in_second_matrix_vector_convolution <= ZERO_DATA;
      data_b_in_second_matrix_vector_convolution <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_second_matrix_vector_convolution_fsm_int is

        when STATE_STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION => -- STEP 0

          -- Control Internal
          start_second_matrix_vector_convolution <= '0';

          data_a_in_i_enable_second_matrix_vector_convolution <= '0';
          data_a_in_j_enable_second_matrix_vector_convolution <= '0';
          data_b_in_enable_second_matrix_vector_convolution   <= '0';

          -- Data Internal
          data_a_in_second_matrix_vector_convolution <= ZERO_DATA;
          data_b_in_second_matrix_vector_convolution <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_second_matrix_vector_convolution_enable_int <= '0';

            -- FSM Control
            controller_second_matrix_vector_convolution_fsm_int <= STATE_ENABLER_SECOND_MATRIX_VECTOR_CONVOLUTION;
          end if;

        when STATE_ENABLER_SECOND_MATRIX_VECTOR_CONVOLUTION => -- STEP 1

          if (data_v_in_enable_int = '1' and data_xi_in_enable_int = '1') then
            if (unsigned(index_i_second_matrix_vector_convolution_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_second_matrix_vector_convolution_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_second_matrix_vector_convolution <= '1';

              index_i_second_matrix_vector_convolution_loop <= ZERO_CONTROL;
              index_j_second_matrix_vector_convolution_loop <= ZERO_CONTROL;

              index_i_out_second_matrix_vector_convolution_loop <= ZERO_CONTROL;

              -- Data Inputs
              size_a_i_in_second_matrix_vector_convolution <= size_l_in;
              size_a_j_in_second_matrix_vector_convolution <= size_s_in;
              size_b_in_second_matrix_vector_convolution   <= size_s_in;
            end if;

            -- FSM Control
            controller_second_matrix_vector_convolution_fsm_int <= STATE_OPERATION_SECOND_MATRIX_VECTOR_CONVOLUTION;
          end if;

        when STATE_OPERATION_SECOND_MATRIX_VECTOR_CONVOLUTION => -- STEP 2

          if (data_i_enable_second_matrix_vector_convolution = '1' and data_j_enable_second_matrix_vector_convolution = '1') then
            -- Data Inputs
            data_a_in_second_matrix_vector_convolution <= matrix_v_in_int(to_integer(unsigned(index_i_second_matrix_vector_convolution_loop)), to_integer(unsigned(index_j_second_matrix_vector_convolution_loop)));
            data_b_in_second_matrix_vector_convolution <= vector_xi_in_int(to_integer(unsigned(index_i_second_matrix_vector_convolution_loop)));

            -- Control Internal
            data_a_in_i_enable_second_matrix_vector_convolution <= '1';
            data_a_in_j_enable_second_matrix_vector_convolution <= '1';
            data_b_in_enable_second_matrix_vector_convolution   <= '1';

            if ((unsigned(index_i_second_matrix_vector_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_second_matrix_vector_convolution_loop) = unsigned(size_s_in) - unsigned(ONE_CONTROL))) then
              index_i_second_matrix_vector_convolution_loop <= ZERO_CONTROL;
            elsif ((unsigned(index_i_second_matrix_vector_convolution_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_second_matrix_vector_convolution_loop) = unsigned(size_s_in) - unsigned(ONE_CONTROL))) then
              index_i_second_matrix_vector_convolution_loop <= std_logic_vector(unsigned(index_i_second_matrix_vector_convolution_loop) + unsigned(ONE_CONTROL));
            end if;

            index_j_second_matrix_vector_convolution_loop <= ZERO_CONTROL;
          elsif (data_j_enable_second_matrix_vector_convolution = '1') then
            -- Data Inputs
            data_a_in_second_matrix_vector_convolution <= matrix_v_in_int(to_integer(unsigned(index_i_second_matrix_vector_convolution_loop)), to_integer(unsigned(index_j_second_matrix_vector_convolution_loop)));

            -- Control Internal
            data_a_in_j_enable_second_matrix_vector_convolution <= '1';

            if (unsigned(index_j_second_matrix_vector_convolution_loop) < unsigned(size_s_in) - unsigned(ONE_CONTROL)) then
              index_j_second_matrix_vector_convolution_loop <= std_logic_vector(unsigned(index_j_second_matrix_vector_convolution_loop) + unsigned(ONE_CONTROL));
            end if;
          else
            -- Control Internal
            data_a_in_i_enable_second_matrix_vector_convolution <= '0';
            data_a_in_j_enable_second_matrix_vector_convolution <= '0';
            data_b_in_enable_second_matrix_vector_convolution   <= '0';
          end if;

          if (data_out_enable_second_matrix_vector_convolution = '1') then
            -- Data Internal
            vector_four_operation_int(to_integer(unsigned(index_i_out_second_matrix_vector_convolution_loop))) <= data_out_second_matrix_vector_convolution;

            -- Control Internal
            if (unsigned(index_i_out_second_matrix_vector_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              index_i_out_second_matrix_vector_convolution_loop <= ZERO_CONTROL;
            else
              index_i_out_second_matrix_vector_convolution_loop <= std_logic_vector(unsigned(index_i_out_second_matrix_vector_convolution_loop) + unsigned(ONE_CONTROL));
            end if;
          end if;

          -- Control Internal
          start_second_matrix_vector_convolution <= '0';

          if (ready_second_matrix_vector_convolution = '1') then
            -- Control Internal
            data_second_matrix_vector_convolution_enable_int <= '1';

            -- FSM Control
            controller_second_matrix_vector_convolution_fsm_int <= STATE_STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION;
          end if;

        when others =>

          -- FSM Control
          controller_second_matrix_vector_convolution_fsm_int <= STATE_STARTER_SECOND_MATRIX_VECTOR_CONVOLUTION;

      end case;

    end if;

  end process p_second_matrix_vector_convolution_fsm;

  -- Sequence the second vector float adder state machine.
  p_second_vector_float_adder_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_second_vector_float_adder <= '0';

      data_a_in_enable_second_vector_float_adder <= '0';
      data_b_in_enable_second_vector_float_adder <= '0';

      data_second_vector_float_adder_enable_int <= '0';

      index_second_vector_float_adder_loop <= ZERO_CONTROL;

      -- Data Internal
      operation_second_vector_float_adder <= '0';

      size_in_second_vector_float_adder <= ZERO_CONTROL;

      data_a_in_second_vector_float_adder <= ZERO_DATA;
      data_b_in_second_vector_float_adder <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_second_vector_float_adder_fsm_int is

        when STATE_STARTER_SECOND_VECTOR_FLOAT_ADDER => -- STEP 0

          -- Control Internal
          start_second_vector_float_adder <= '0';

          data_a_in_enable_second_vector_float_adder <= '0';
          data_b_in_enable_second_vector_float_adder <= '0';

          if (ready_second_vector_float_adder = '1') then
            data_second_vector_float_adder_enable_int <= '1';
          end if;

          -- Data Internal
          data_a_in_second_vector_float_adder <= ZERO_DATA;
          data_b_in_second_vector_float_adder <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_second_vector_float_adder_enable_int <= '0';

            -- FSM Control
            controller_second_vector_float_adder_fsm_int <= STATE_ENABLER_SECOND_VECTOR_FLOAT_ADDER;
          end if;

        when STATE_ENABLER_SECOND_VECTOR_FLOAT_ADDER => -- STEP 1

          if (data_first_vector_float_adder_enable_int = '1' and data_second_matrix_vector_convolution_enable_int = '1') then
            if (unsigned(index_second_vector_float_adder_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_second_vector_float_adder <= '1';

              index_second_vector_float_adder_loop <= ZERO_CONTROL;

              -- Data Inputs
              operation_second_vector_float_adder <= '0';

              size_in_second_vector_float_adder <= size_l_in;
            end if;

            -- FSM Control
            controller_second_vector_float_adder_fsm_int <= STATE_OPERATION_SECOND_VECTOR_FLOAT_ADDER;
          end if;

        when STATE_OPERATION_SECOND_VECTOR_FLOAT_ADDER => -- STEP 2

          if (data_out_enable_second_vector_float_adder = '1') then
            if (unsigned(index_second_vector_float_adder_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Inputs
              data_a_in_second_vector_float_adder <= vector_three_operation_int(to_integer(unsigned(index_second_vector_float_adder_loop)));
              data_b_in_second_vector_float_adder <= vector_four_operation_int(to_integer(unsigned(index_second_vector_float_adder_loop)));

              -- Control Internal
              data_a_in_enable_second_vector_float_adder <= '1';
              data_b_in_enable_second_vector_float_adder <= '1';

              index_second_vector_float_adder_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_second_vector_float_adder_fsm_int <= STATE_STARTER_SECOND_VECTOR_FLOAT_ADDER;
            else
              -- Data Inputs
              data_a_in_second_vector_float_adder <= vector_three_operation_int(to_integer(unsigned(index_second_vector_float_adder_loop)));
              data_b_in_second_vector_float_adder <= vector_four_operation_int(to_integer(unsigned(index_second_vector_float_adder_loop)));

              -- Control Internal
              data_a_in_enable_second_vector_float_adder <= '1';
              data_b_in_enable_second_vector_float_adder <= '1';

              index_second_vector_float_adder_loop <= std_logic_vector(unsigned(index_second_vector_float_adder_loop) + unsigned(ONE_CONTROL));
            end if;

            -- Data Internal
            vector_five_operation_int(to_integer(unsigned(index_second_vector_float_adder_loop))) <= data_out_second_vector_float_adder;
          else
            -- Control Internal
            start_second_vector_float_adder <= '0';

            data_a_in_enable_second_vector_float_adder <= '0';
            data_b_in_enable_second_vector_float_adder <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_second_vector_float_adder_fsm_int <= STATE_STARTER_SECOND_VECTOR_FLOAT_ADDER;

      end case;

    end if;

  end process p_second_vector_float_adder_fsm;

  -- D(i;l;m)*rho(t;i;m)
  -- Sequence the second tensor matrix convolution state machine.
  p_second_tensor_matrix_convolution_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_second_tensor_matrix_convolution <= '0';

      data_a_in_i_enable_second_tensor_matrix_convolution <= '0';
      data_a_in_j_enable_second_tensor_matrix_convolution <= '0';
      data_a_in_k_enable_second_tensor_matrix_convolution <= '0';
      data_b_in_i_enable_second_tensor_matrix_convolution <= '0';
      data_b_in_j_enable_second_tensor_matrix_convolution <= '0';

      data_second_tensor_matrix_convolution_enable_int <= '0';

      index_i_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
      index_j_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
      index_k_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

      index_i_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
      index_j_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

      -- Data Internal
      size_a_i_in_second_tensor_matrix_convolution <= ZERO_CONTROL;
      size_a_j_in_second_tensor_matrix_convolution <= ZERO_CONTROL;
      size_a_k_in_second_tensor_matrix_convolution <= ZERO_CONTROL;
      size_b_i_in_second_tensor_matrix_convolution <= ZERO_CONTROL;
      size_b_j_in_second_tensor_matrix_convolution <= ZERO_CONTROL;

      data_a_in_second_tensor_matrix_convolution <= ZERO_DATA;
      data_b_in_second_tensor_matrix_convolution <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_second_tensor_matrix_convolution_fsm_int is

        when STATE_STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION => -- STEP 0

          -- Control Internal
          start_second_tensor_matrix_convolution <= '0';

          data_a_in_i_enable_second_tensor_matrix_convolution <= '0';
          data_a_in_j_enable_second_tensor_matrix_convolution <= '0';
          data_a_in_k_enable_second_tensor_matrix_convolution <= '0';
          data_b_in_i_enable_second_tensor_matrix_convolution <= '0';
          data_b_in_j_enable_second_tensor_matrix_convolution <= '0';

          -- Data Internal
          data_a_in_second_tensor_matrix_convolution <= ZERO_DATA;
          data_b_in_second_tensor_matrix_convolution <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_second_tensor_matrix_convolution_enable_int <= '0';

            -- FSM Control
            controller_second_tensor_matrix_convolution_fsm_int <= STATE_ENABLER_SECOND_TENSOR_MATRIX_CONVOLUTION;
          end if;

        when STATE_ENABLER_SECOND_TENSOR_MATRIX_CONVOLUTION => -- STEP 1

          if (data_d_in_enable_int = '1' and data_rho_in_enable_int = '1') then
            if (unsigned(index_i_second_tensor_matrix_convolution_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_second_tensor_matrix_convolution_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_second_tensor_matrix_convolution_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_second_tensor_matrix_convolution <= '1';

              index_i_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_j_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_k_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

              index_i_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
              index_j_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;

              -- Data Inputs
              size_a_i_in_second_tensor_matrix_convolution <= size_r_in;
              size_a_j_in_second_tensor_matrix_convolution <= size_l_in;
              size_a_k_in_second_tensor_matrix_convolution <= size_m_in;
              size_b_i_in_second_tensor_matrix_convolution <= size_r_in;
              size_b_j_in_second_tensor_matrix_convolution <= size_m_in;
            end if;

            -- FSM Control
            controller_second_tensor_matrix_convolution_fsm_int <= STATE_OPERATION_SECOND_TENSOR_MATRIX_CONVOLUTION;
          end if;

        when STATE_OPERATION_SECOND_TENSOR_MATRIX_CONVOLUTION => -- STEP 2

          if (data_i_enable_second_tensor_matrix_convolution = '1' and data_j_enable_second_tensor_matrix_convolution = '1' and data_k_enable_second_tensor_matrix_convolution = '1') then
            -- Data Inputs
            data_a_in_second_tensor_matrix_convolution <= tensor_d_in_int(to_integer(unsigned(index_i_second_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_second_tensor_matrix_convolution_loop)), to_integer(unsigned(index_k_second_tensor_matrix_convolution_loop)));
            data_b_in_second_tensor_matrix_convolution <= matrix_rho_in_int(to_integer(unsigned(index_i_second_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_second_tensor_matrix_convolution_loop)));

            -- Control Internal
            data_a_in_i_enable_second_tensor_matrix_convolution <= '1';
            data_a_in_j_enable_second_tensor_matrix_convolution <= '1';
            data_a_in_k_enable_second_tensor_matrix_convolution <= '1';
            data_b_in_i_enable_second_tensor_matrix_convolution <= '1';
            data_b_in_j_enable_second_tensor_matrix_convolution <= '1';

            if ((unsigned(index_i_second_tensor_matrix_convolution_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_second_tensor_matrix_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_second_tensor_matrix_convolution_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
              index_i_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            elsif ((unsigned(index_i_second_tensor_matrix_convolution_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_second_tensor_matrix_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_second_tensor_matrix_convolution_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
              index_i_second_tensor_matrix_convolution_loop <= std_logic_vector(unsigned(index_i_second_tensor_matrix_convolution_loop) + unsigned(ONE_CONTROL));
            end if;

            index_j_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
          elsif (data_j_enable_second_tensor_matrix_convolution = '1' and data_k_enable_second_tensor_matrix_convolution = '1') then
            -- Data Inputs
            data_a_in_second_tensor_matrix_convolution <= tensor_d_in_int(to_integer(unsigned(index_i_second_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_second_tensor_matrix_convolution_loop)), to_integer(unsigned(index_k_second_tensor_matrix_convolution_loop)));
            data_b_in_second_tensor_matrix_convolution <= matrix_rho_in_int(to_integer(unsigned(index_i_second_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_second_tensor_matrix_convolution_loop)));

            -- Control Internal
            data_a_in_j_enable_second_tensor_matrix_convolution <= '1';
            data_a_in_k_enable_second_tensor_matrix_convolution <= '1';
            data_b_in_j_enable_second_tensor_matrix_convolution <= '1';

            if ((unsigned(index_j_second_tensor_matrix_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_second_tensor_matrix_convolution_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
              index_j_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            elsif ((unsigned(index_j_second_tensor_matrix_convolution_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_second_tensor_matrix_convolution_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
              index_j_second_tensor_matrix_convolution_loop <= std_logic_vector(unsigned(index_j_second_tensor_matrix_convolution_loop) + unsigned(ONE_CONTROL));
            end if;

            index_k_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
          elsif (data_k_enable_second_tensor_matrix_convolution = '1') then
            -- Data Inputs
            data_a_in_second_tensor_matrix_convolution <= tensor_d_in_int(to_integer(unsigned(index_i_second_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_second_tensor_matrix_convolution_loop)), to_integer(unsigned(index_k_second_tensor_matrix_convolution_loop)));

            -- Control Internal
            data_a_in_k_enable_second_tensor_matrix_convolution <= '1';

            if (unsigned(index_k_second_tensor_matrix_convolution_loop) < unsigned(size_m_in) - unsigned(ONE_CONTROL)) then
              index_k_second_tensor_matrix_convolution_loop <= std_logic_vector(unsigned(index_k_second_tensor_matrix_convolution_loop) + unsigned(ONE_CONTROL));
            end if;
          else
            -- Control Internal
            data_a_in_i_enable_second_tensor_matrix_convolution <= '0';
            data_a_in_j_enable_second_tensor_matrix_convolution <= '0';
            data_a_in_k_enable_second_tensor_matrix_convolution <= '0';
            data_b_in_i_enable_second_tensor_matrix_convolution <= '0';
            data_b_in_j_enable_second_tensor_matrix_convolution <= '0';
          end if;

          if (data_out_i_enable_second_tensor_matrix_convolution = '1' and data_out_j_enable_second_tensor_matrix_convolution = '1') then
            -- Data Internal
            matrix_two_operation_int(to_integer(unsigned(index_i_out_second_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_out_second_tensor_matrix_convolution_loop))) <= data_out_second_tensor_matrix_convolution;

            -- Control Internal
            if (unsigned(index_i_out_second_tensor_matrix_convolution_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
              index_i_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
            else
              index_i_out_second_tensor_matrix_convolution_loop <= std_logic_vector(unsigned(index_i_out_second_tensor_matrix_convolution_loop) + unsigned(ONE_CONTROL));
            end if;

            index_j_out_second_tensor_matrix_convolution_loop <= ZERO_CONTROL;
          elsif (data_out_j_enable_second_tensor_matrix_convolution = '1') then
            -- Data Internal
            matrix_two_operation_int(to_integer(unsigned(index_i_out_second_tensor_matrix_convolution_loop)), to_integer(unsigned(index_j_out_second_tensor_matrix_convolution_loop))) <= data_out_second_tensor_matrix_convolution;

            -- Control Internal
            if (unsigned(index_j_out_second_tensor_matrix_convolution_loop) < unsigned(size_m_in) - unsigned(ONE_CONTROL)) then
              index_j_out_second_tensor_matrix_convolution_loop <= std_logic_vector(unsigned(index_j_out_second_tensor_matrix_convolution_loop) + unsigned(ONE_CONTROL));
            end if;
          end if;

          -- Control Internal
          start_second_tensor_matrix_convolution <= '0';

          if (ready_second_tensor_matrix_convolution = '1') then
            -- Control Internal
            data_second_tensor_matrix_convolution_enable_int <= '1';

            -- FSM Control
            controller_second_tensor_matrix_convolution_fsm_int <= STATE_STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION;
          end if;

        when others =>

          -- FSM Control
          controller_second_tensor_matrix_convolution_fsm_int <= STATE_STARTER_SECOND_TENSOR_MATRIX_CONVOLUTION;

      end case;

    end if;

  end process p_second_tensor_matrix_convolution_fsm;

  -- Sequence the second vector summation state machine.
  p_second_vector_summation_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_second_vector_summation <= '0';

      data_in_enable_second_vector_summation        <= '0';
      data_in_length_enable_second_vector_summation <= '0';

      data_second_vector_summation_enable_int <= '0';

      index_length_second_vector_summation_loop <= ZERO_CONTROL;
      index_second_vector_summation_loop        <= ZERO_CONTROL;

      index_out_length_second_vector_summation_loop <= ZERO_CONTROL;

      -- Data Internal
      length_in_second_vector_summation <= ZERO_CONTROL;
      size_in_second_vector_summation   <= ZERO_CONTROL;

      data_in_second_vector_summation <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_second_vector_summation_fsm_int is

        when STATE_STARTER_SECOND_VECTOR_SUMMATION => -- STEP 0

          -- Control Internal
          start_second_vector_summation <= '0';

          data_in_enable_second_vector_summation        <= '0';
          data_in_length_enable_second_vector_summation <= '0';

          -- Data Internal
          data_in_second_vector_summation <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_second_vector_summation_enable_int <= '0';

            -- FSM Control
            controller_second_vector_summation_fsm_int <= STATE_ENABLER_SECOND_VECTOR_SUMMATION;
          end if;

        when STATE_ENABLER_SECOND_VECTOR_SUMMATION => -- STEP 1

          if (data_second_tensor_matrix_convolution_enable_int = '1') then
            if (unsigned(index_length_second_vector_summation_loop) = unsigned(ZERO_CONTROL) and unsigned(index_second_vector_summation_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_second_vector_summation <= '1';

              index_length_second_vector_summation_loop <= ZERO_CONTROL;
              index_second_vector_summation_loop        <= ZERO_CONTROL;

              index_out_length_second_vector_summation_loop <= ZERO_CONTROL;

              -- Data Inputs
              length_in_second_vector_summation <= size_l_in;
              size_in_second_vector_summation   <= size_r_in;
            end if;

            -- FSM Control
            controller_second_vector_summation_fsm_int <= STATE_OPERATION_SECOND_VECTOR_SUMMATION;
          end if;

        when STATE_OPERATION_SECOND_VECTOR_SUMMATION => -- STEP 2

          if (data_enable_second_vector_summation = '1' and data_length_enable_second_vector_summation = '1') then
            -- Data Inputs
            data_in_second_vector_summation <= matrix_two_operation_int(to_integer(unsigned(index_length_second_vector_summation_loop)), to_integer(unsigned(index_second_vector_summation_loop)));

            -- Control Internal
            data_in_enable_second_vector_summation        <= '1';
            data_in_length_enable_second_vector_summation <= '1';

            if ((unsigned(index_length_second_vector_summation_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_second_vector_summation_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL))) then
              index_length_second_vector_summation_loop <= ZERO_CONTROL;
            elsif ((unsigned(index_length_second_vector_summation_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_second_vector_summation_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL))) then
              index_length_second_vector_summation_loop <= std_logic_vector(unsigned(index_length_second_vector_summation_loop) + unsigned(ONE_CONTROL));
            end if;

            index_second_vector_summation_loop <= ZERO_CONTROL;
          elsif (data_length_enable_second_vector_summation = '1') then
            -- Data Inputs
            data_in_second_vector_summation <= matrix_two_operation_int(to_integer(unsigned(index_length_second_vector_summation_loop)), to_integer(unsigned(index_second_vector_summation_loop)));

            -- Control Internal
            data_in_length_enable_second_vector_summation <= '1';

            if (unsigned(index_second_vector_summation_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
              index_second_vector_summation_loop <= std_logic_vector(unsigned(index_second_vector_summation_loop) + unsigned(ONE_CONTROL));
            end if;
          else
            -- Control Internal
            data_in_enable_second_vector_summation        <= '0';
            data_in_length_enable_second_vector_summation <= '0';
          end if;

          if (data_out_enable_second_vector_summation = '1') then
            -- Data Internal
            vector_six_operation_int(to_integer(unsigned(index_out_length_second_vector_summation_loop))) <= data_out_second_vector_summation;

            -- Control Internal
            if (unsigned(index_out_length_second_vector_summation_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              index_out_length_second_vector_summation_loop <= ZERO_CONTROL;
            else
              index_out_length_second_vector_summation_loop <= std_logic_vector(unsigned(index_out_length_second_vector_summation_loop) + unsigned(ONE_CONTROL));
            end if;
          end if;

          -- Control Internal
          start_second_vector_summation <= '0';

          if (ready_second_vector_summation = '1') then
            -- Control Internal
            data_second_vector_summation_enable_int <= '1';

            -- FSM Control
            controller_second_vector_summation_fsm_int <= STATE_STARTER_SECOND_VECTOR_SUMMATION;
          end if;

        when others =>

          -- FSM Control
          controller_second_vector_summation_fsm_int <= STATE_STARTER_SECOND_VECTOR_SUMMATION;

      end case;

    end if;

  end process p_second_vector_summation_fsm;

  -- b(l)
  -- Sequence the third vector float adder state machine.
  p_third_vector_float_adder_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_third_vector_float_adder <= '0';

      data_a_in_enable_third_vector_float_adder <= '0';
      data_b_in_enable_third_vector_float_adder <= '0';

      data_third_vector_float_adder_enable_int <= '0';

      index_third_vector_float_adder_loop <= ZERO_CONTROL;

      -- Data Internal
      operation_third_vector_float_adder <= '0';

      size_in_third_vector_float_adder <= ZERO_CONTROL;

      data_a_in_third_vector_float_adder <= ZERO_DATA;
      data_b_in_third_vector_float_adder <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_third_vector_float_adder_fsm_int is

        when STATE_STARTER_THIRD_VECTOR_FLOAT_ADDER => -- STEP 0

          -- Control Internal
          start_third_vector_float_adder <= '0';

          data_a_in_enable_third_vector_float_adder <= '0';
          data_b_in_enable_third_vector_float_adder <= '0';

          if (ready_third_vector_float_adder = '1') then
            data_third_vector_float_adder_enable_int <= '1';
          end if;

          -- Data Internal
          data_a_in_third_vector_float_adder <= ZERO_DATA;
          data_b_in_third_vector_float_adder <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_third_vector_float_adder_enable_int <= '0';

            -- FSM Control
            controller_third_vector_float_adder_fsm_int <= STATE_ENABLER_THIRD_VECTOR_FLOAT_ADDER;
          end if;

        when STATE_ENABLER_THIRD_VECTOR_FLOAT_ADDER => -- STEP 1

          if (data_second_vector_float_adder_enable_int = '1' and data_second_vector_summation_enable_int = '1') then
            if (unsigned(index_third_vector_float_adder_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_third_vector_float_adder <= '1';

              index_third_vector_float_adder_loop <= ZERO_CONTROL;

              -- Data Inputs
              operation_third_vector_float_adder <= '0';

              size_in_third_vector_float_adder <= size_l_in;
            end if;

            -- FSM Control
            controller_third_vector_float_adder_fsm_int <= STATE_OPERATION_THIRD_VECTOR_FLOAT_ADDER;
          end if;

        when STATE_OPERATION_THIRD_VECTOR_FLOAT_ADDER => -- STEP 2

          if (data_out_enable_third_vector_float_adder = '1') then
            if (unsigned(index_third_vector_float_adder_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Inputs
              data_a_in_third_vector_float_adder <= vector_five_operation_int(to_integer(unsigned(index_third_vector_float_adder_loop)));
              data_b_in_third_vector_float_adder <= vector_six_operation_int(to_integer(unsigned(index_third_vector_float_adder_loop)));

              -- Control Internal
              data_a_in_enable_third_vector_float_adder <= '1';
              data_b_in_enable_third_vector_float_adder <= '1';

              index_third_vector_float_adder_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_third_vector_float_adder_fsm_int <= STATE_STARTER_THIRD_VECTOR_FLOAT_ADDER;
            else
              -- Data Inputs
              data_a_in_third_vector_float_adder <= vector_five_operation_int(to_integer(unsigned(index_third_vector_float_adder_loop)));
              data_b_in_third_vector_float_adder <= vector_six_operation_int(to_integer(unsigned(index_third_vector_float_adder_loop)));

              -- Control Internal
              data_a_in_enable_third_vector_float_adder <= '1';
              data_b_in_enable_third_vector_float_adder <= '1';

              index_third_vector_float_adder_loop <= std_logic_vector(unsigned(index_third_vector_float_adder_loop) + unsigned(ONE_CONTROL));
            end if;

            -- Data Internal
            vector_seven_operation_int(to_integer(unsigned(index_third_vector_float_adder_loop))) <= data_out_third_vector_float_adder;
          else
            -- Control Internal
            start_third_vector_float_adder <= '0';

            data_a_in_enable_third_vector_float_adder <= '0';
            data_b_in_enable_third_vector_float_adder <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_third_vector_float_adder_fsm_int <= STATE_STARTER_THIRD_VECTOR_FLOAT_ADDER;

      end case;

    end if;

  end process p_third_vector_float_adder_fsm;

  -- Sequence the fourth vector float adder state machine.
  p_fourth_vector_float_adder_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_fourth_vector_float_adder <= '0';

      data_a_in_enable_fourth_vector_float_adder <= '0';
      data_b_in_enable_fourth_vector_float_adder <= '0';

      data_fourth_vector_float_adder_enable_int <= '0';

      index_fourth_vector_float_adder_loop <= ZERO_CONTROL;

      -- Data Internal
      operation_fourth_vector_float_adder <= '0';

      size_in_fourth_vector_float_adder <= ZERO_CONTROL;

      data_a_in_fourth_vector_float_adder <= ZERO_DATA;
      data_b_in_fourth_vector_float_adder <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_fourth_vector_float_adder_fsm_int is

        when STATE_STARTER_FOURTH_VECTOR_FLOAT_ADDER => -- STEP 0

          -- Control Internal
          start_fourth_vector_float_adder <= '0';

          data_a_in_enable_fourth_vector_float_adder <= '0';
          data_b_in_enable_fourth_vector_float_adder <= '0';

          if (ready_fourth_vector_float_adder = '1') then
            data_fourth_vector_float_adder_enable_int <= '1';
          end if;

          -- Data Internal
          data_a_in_fourth_vector_float_adder <= ZERO_DATA;
          data_b_in_fourth_vector_float_adder <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_fourth_vector_float_adder_enable_int <= '0';

            -- FSM Control
            controller_fourth_vector_float_adder_fsm_int <= STATE_ENABLER_FOURTH_VECTOR_FLOAT_ADDER;
          end if;

        when STATE_ENABLER_FOURTH_VECTOR_FLOAT_ADDER => -- STEP 1

          if (data_b_in_enable_int = '1' and data_third_vector_float_adder_enable_int = '1') then
            if (unsigned(index_fourth_vector_float_adder_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_fourth_vector_float_adder <= '1';

              index_fourth_vector_float_adder_loop <= ZERO_CONTROL;

              -- Data Inputs
              operation_fourth_vector_float_adder <= '0';

              size_in_fourth_vector_float_adder <= size_l_in;
            end if;

            -- FSM Control
            controller_fourth_vector_float_adder_fsm_int <= STATE_OPERATION_FOURTH_VECTOR_FLOAT_ADDER;
          end if;

        when STATE_OPERATION_FOURTH_VECTOR_FLOAT_ADDER => -- STEP 2

          if (data_out_enable_fourth_vector_float_adder = '1') then
            if (unsigned(index_fourth_vector_float_adder_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Inputs
              data_a_in_fourth_vector_float_adder <= vector_b_in_int(to_integer(unsigned(index_fourth_vector_float_adder_loop)));
              data_b_in_fourth_vector_float_adder <= vector_seven_operation_int(to_integer(unsigned(index_fourth_vector_float_adder_loop)));

              -- Control Internal
              data_a_in_enable_fourth_vector_float_adder <= '1';
              data_b_in_enable_fourth_vector_float_adder <= '1';

              index_fourth_vector_float_adder_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_fourth_vector_float_adder_fsm_int <= STATE_STARTER_FOURTH_VECTOR_FLOAT_ADDER;
            else
              -- Data Inputs
              data_a_in_fourth_vector_float_adder <= vector_b_in_int(to_integer(unsigned(index_fourth_vector_float_adder_loop)));
              data_b_in_fourth_vector_float_adder <= vector_seven_operation_int(to_integer(unsigned(index_fourth_vector_float_adder_loop)));

              -- Control Internal
              data_a_in_enable_fourth_vector_float_adder <= '1';
              data_b_in_enable_fourth_vector_float_adder <= '1';

              index_fourth_vector_float_adder_loop <= std_logic_vector(unsigned(index_fourth_vector_float_adder_loop) + unsigned(ONE_CONTROL));
            end if;

            -- Data Internal
            vector_eight_operation_int(to_integer(unsigned(index_fourth_vector_float_adder_loop))) <= data_out_fourth_vector_float_adder;
          else
            -- Control Internal
            start_fourth_vector_float_adder <= '0';

            data_a_in_enable_fourth_vector_float_adder <= '0';
            data_b_in_enable_fourth_vector_float_adder <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_fourth_vector_float_adder_fsm_int <= STATE_STARTER_FOURTH_VECTOR_FLOAT_ADDER;

      end case;

    end if;

  end process p_fourth_vector_float_adder_fsm;

  -- U(l;l)*h(t-1;l)
  -- Sequence the third matrix vector convolution state machine.
  p_third_matrix_vector_convolution_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_third_matrix_vector_convolution <= '0';

      data_a_in_i_enable_third_matrix_vector_convolution <= '0';
      data_a_in_j_enable_third_matrix_vector_convolution <= '0';
      data_b_in_enable_third_matrix_vector_convolution   <= '0';

      data_third_matrix_vector_convolution_enable_int <= '0';

      index_i_third_matrix_vector_convolution_loop <= ZERO_CONTROL;
      index_j_third_matrix_vector_convolution_loop <= ZERO_CONTROL;

      index_i_out_third_matrix_vector_convolution_loop <= ZERO_CONTROL;

      -- Data Internal
      size_a_i_in_third_matrix_vector_convolution <= ZERO_CONTROL;
      size_a_j_in_third_matrix_vector_convolution <= ZERO_CONTROL;
      size_b_in_third_matrix_vector_convolution   <= ZERO_CONTROL;

      data_a_in_third_matrix_vector_convolution <= ZERO_DATA;
      data_b_in_third_matrix_vector_convolution <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_third_matrix_vector_convolution_fsm_int is

        when STATE_STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION => -- STEP 0

          -- Control Internal
          start_third_matrix_vector_convolution <= '0';

          data_a_in_i_enable_third_matrix_vector_convolution <= '0';
          data_a_in_j_enable_third_matrix_vector_convolution <= '0';
          data_b_in_enable_third_matrix_vector_convolution   <= '0';

          -- Data Internal
          data_a_in_third_matrix_vector_convolution <= ZERO_DATA;
          data_b_in_third_matrix_vector_convolution <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_third_matrix_vector_convolution_enable_int <= '0';

            -- FSM Control
            controller_third_matrix_vector_convolution_fsm_int <= STATE_ENABLER_THIRD_MATRIX_VECTOR_CONVOLUTION;
          end if;

        when STATE_ENABLER_THIRD_MATRIX_VECTOR_CONVOLUTION => -- STEP 1

          if (data_u_in_enable_int = '1' and data_h_in_enable_int = '1') then
            if (unsigned(index_i_third_matrix_vector_convolution_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_third_matrix_vector_convolution_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_third_matrix_vector_convolution <= '1';

              index_i_third_matrix_vector_convolution_loop <= ZERO_CONTROL;
              index_j_third_matrix_vector_convolution_loop <= ZERO_CONTROL;

              index_i_out_third_matrix_vector_convolution_loop <= ZERO_CONTROL;

              -- Data Inputs
              size_a_i_in_third_matrix_vector_convolution <= size_l_in;
              size_a_j_in_third_matrix_vector_convolution <= size_l_in;
              size_b_in_third_matrix_vector_convolution   <= size_l_in;
            end if;

            -- FSM Control
            controller_third_matrix_vector_convolution_fsm_int <= STATE_OPERATION_THIRD_MATRIX_VECTOR_CONVOLUTION;
          end if;

        when STATE_OPERATION_THIRD_MATRIX_VECTOR_CONVOLUTION => -- STEP 2

          if (data_i_enable_third_matrix_vector_convolution = '1' and data_j_enable_third_matrix_vector_convolution = '1') then
            -- Data Inputs
            data_a_in_third_matrix_vector_convolution <= matrix_u_in_int(to_integer(unsigned(index_i_third_matrix_vector_convolution_loop)), to_integer(unsigned(index_j_third_matrix_vector_convolution_loop)));
            data_b_in_third_matrix_vector_convolution <= vector_h_in_int(to_integer(unsigned(index_i_third_matrix_vector_convolution_loop)));

            -- Control Internal
            data_a_in_i_enable_third_matrix_vector_convolution <= '1';
            data_a_in_j_enable_third_matrix_vector_convolution <= '1';
            data_b_in_enable_third_matrix_vector_convolution   <= '1';

            if ((unsigned(index_i_third_matrix_vector_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_third_matrix_vector_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
              index_i_third_matrix_vector_convolution_loop <= ZERO_CONTROL;
            elsif ((unsigned(index_i_third_matrix_vector_convolution_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_third_matrix_vector_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
              index_i_third_matrix_vector_convolution_loop <= std_logic_vector(unsigned(index_i_third_matrix_vector_convolution_loop) + unsigned(ONE_CONTROL));
            end if;

            index_j_third_matrix_vector_convolution_loop <= ZERO_CONTROL;
          elsif (data_j_enable_third_matrix_vector_convolution = '1') then
            -- Data Inputs
            data_a_in_third_matrix_vector_convolution <= matrix_u_in_int(to_integer(unsigned(index_i_third_matrix_vector_convolution_loop)), to_integer(unsigned(index_j_third_matrix_vector_convolution_loop)));

            -- Control Internal
            data_a_in_j_enable_third_matrix_vector_convolution <= '1';

            if (unsigned(index_j_third_matrix_vector_convolution_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              index_j_third_matrix_vector_convolution_loop <= std_logic_vector(unsigned(index_j_third_matrix_vector_convolution_loop) + unsigned(ONE_CONTROL));
            end if;
          else
            -- Control Internal
            data_a_in_i_enable_third_matrix_vector_convolution <= '0';
            data_a_in_j_enable_third_matrix_vector_convolution <= '0';
            data_b_in_enable_third_matrix_vector_convolution   <= '0';
          end if;

          if (data_out_enable_third_matrix_vector_convolution = '1') then
            -- Data Internal
            vector_nine_operation_int(to_integer(unsigned(index_i_out_third_matrix_vector_convolution_loop))) <= data_out_third_matrix_vector_convolution;

            -- Control Internal
            if (unsigned(index_i_out_third_matrix_vector_convolution_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              index_i_out_third_matrix_vector_convolution_loop <= ZERO_CONTROL;
            else
              index_i_out_third_matrix_vector_convolution_loop <= std_logic_vector(unsigned(index_i_out_third_matrix_vector_convolution_loop) + unsigned(ONE_CONTROL));
            end if;
          end if;

          -- Control Internal
          start_third_matrix_vector_convolution <= '0';

          if (ready_third_matrix_vector_convolution = '1') then
            -- Control Internal
            data_third_matrix_vector_convolution_enable_int <= '1';

            -- FSM Control
            controller_third_matrix_vector_convolution_fsm_int <= STATE_STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION;
          end if;

        when others =>

          -- FSM Control
          controller_third_matrix_vector_convolution_fsm_int <= STATE_STARTER_THIRD_MATRIX_VECTOR_CONVOLUTION;

      end case;

    end if;

  end process p_third_matrix_vector_convolution_fsm;

  -- Sequence the fifth vector float adder state machine.
  p_fiveth_vector_float_adder_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_fiveth_vector_float_adder <= '0';

      data_a_in_enable_fiveth_vector_float_adder <= '0';
      data_b_in_enable_fiveth_vector_float_adder <= '0';

      data_fiveth_vector_float_adder_enable_int <= '0';

      index_fiveth_vector_float_adder_loop <= ZERO_CONTROL;

      -- Data Internal
      operation_fiveth_vector_float_adder <= '0';

      size_in_fiveth_vector_float_adder <= ZERO_CONTROL;

      data_a_in_fiveth_vector_float_adder <= ZERO_DATA;
      data_b_in_fiveth_vector_float_adder <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_fiveth_vector_float_adder_fsm_int is

        when STATE_STARTER_FIVETH_VECTOR_FLOAT_ADDER => -- STEP 0

          -- Control Internal
          start_fiveth_vector_float_adder <= '0';

          data_a_in_enable_fiveth_vector_float_adder <= '0';
          data_b_in_enable_fiveth_vector_float_adder <= '0';

          if (ready_fiveth_vector_float_adder = '1') then
            data_fiveth_vector_float_adder_enable_int <= '1';
          end if;

          -- Data Internal
          data_a_in_fiveth_vector_float_adder <= ZERO_DATA;
          data_b_in_fiveth_vector_float_adder <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_fiveth_vector_float_adder_enable_int <= '0';

            -- FSM Control
            controller_fiveth_vector_float_adder_fsm_int <= STATE_ENABLER_FIVETH_VECTOR_FLOAT_ADDER;
          end if;

        when STATE_ENABLER_FIVETH_VECTOR_FLOAT_ADDER => -- STEP 1

          if (data_third_matrix_vector_convolution_enable_int = '1' and data_fourth_vector_float_adder_enable_int = '1') then
            if (unsigned(index_fiveth_vector_float_adder_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_fiveth_vector_float_adder <= '1';

              index_fiveth_vector_float_adder_loop <= ZERO_CONTROL;

              -- Data Inputs
              operation_fiveth_vector_float_adder <= '0';

              size_in_fiveth_vector_float_adder <= size_l_in;
            end if;

            -- FSM Control
            controller_fiveth_vector_float_adder_fsm_int <= STATE_OPERATION_FIVETH_VECTOR_FLOAT_ADDER;
          end if;

        when STATE_OPERATION_FIVETH_VECTOR_FLOAT_ADDER => -- STEP 2

          if (data_out_enable_fiveth_vector_float_adder = '1') then
            if (unsigned(index_fiveth_vector_float_adder_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Inputs
              data_a_in_fiveth_vector_float_adder <= vector_eight_operation_int(to_integer(unsigned(index_fiveth_vector_float_adder_loop)));
              data_b_in_fiveth_vector_float_adder <= vector_nine_operation_int(to_integer(unsigned(index_fiveth_vector_float_adder_loop)));

              -- Control Internal
              data_a_in_enable_fiveth_vector_float_adder <= '1';
              data_b_in_enable_fiveth_vector_float_adder <= '1';

              index_fiveth_vector_float_adder_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_fiveth_vector_float_adder_fsm_int <= STATE_STARTER_FIVETH_VECTOR_FLOAT_ADDER;
            else
              -- Data Inputs
              data_a_in_fiveth_vector_float_adder <= vector_eight_operation_int(to_integer(unsigned(index_fiveth_vector_float_adder_loop)));
              data_b_in_fiveth_vector_float_adder <= vector_nine_operation_int(to_integer(unsigned(index_fiveth_vector_float_adder_loop)));

              -- Control Internal
              data_a_in_enable_fiveth_vector_float_adder <= '1';
              data_b_in_enable_fiveth_vector_float_adder <= '1';

              index_fiveth_vector_float_adder_loop <= std_logic_vector(unsigned(index_fiveth_vector_float_adder_loop) + unsigned(ONE_CONTROL));
            end if;

            -- Data Internal
            vector_ten_operation_int(to_integer(unsigned(index_fiveth_vector_float_adder_loop))) <= data_out_fiveth_vector_float_adder;
          else
            -- Control Internal
            start_fiveth_vector_float_adder <= '0';

            data_a_in_enable_fiveth_vector_float_adder <= '0';
            data_b_in_enable_fiveth_vector_float_adder <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_fiveth_vector_float_adder_fsm_int <= STATE_STARTER_FIVETH_VECTOR_FLOAT_ADDER;

      end case;

    end if;

  end process p_fiveth_vector_float_adder_fsm;

  -- logistic(f(t;l))
  -- Sequence the vector logistic state machine.
  p_vector_logistic_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      start_vector_logistic <= '0';

      data_in_enable_vector_logistic <= '0';

      data_vector_logistic_enable_int <= '0';

      index_vector_logistic_loop <= ZERO_CONTROL;

      -- Data Internal
      size_in_vector_logistic <= ZERO_CONTROL;

      data_in_vector_logistic <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_vector_logistic_fsm_int is

        when STATE_STARTER_VECTOR_LOGISTIC => -- STEP 0

          -- Control Internal
          start_vector_logistic <= '0';

          data_in_enable_vector_logistic <= '0';

          if (ready_vector_logistic = '1') then
            data_vector_logistic_enable_int <= '1';
          end if;

          -- Data Internal
          data_in_vector_logistic <= ZERO_DATA;

          if (start = '1') then
            -- Control Internal
            data_vector_logistic_enable_int <= '0';

            -- FSM Control
            controller_vector_logistic_fsm_int <= STATE_ENABLER_VECTOR_LOGISTIC;
          end if;

        when STATE_ENABLER_VECTOR_LOGISTIC => -- STEP 1

          if (data_fiveth_vector_float_adder_enable_int = '1') then
            if (unsigned(index_vector_logistic_loop) = unsigned(ZERO_CONTROL) and unsigned(index_vector_logistic_loop) = unsigned(ZERO_CONTROL)) then
              -- Control Internal
              start_vector_logistic <= '1';

              index_vector_logistic_loop <= ZERO_CONTROL;

              -- Data Inputs
              size_in_vector_logistic <= size_l_in;
            end if;

            -- FSM Control
            controller_vector_logistic_fsm_int <= STATE_OPERATION_VECTOR_LOGISTIC;
          end if;

        when STATE_OPERATION_VECTOR_LOGISTIC => -- STEP 2

          if (data_out_enable_vector_logistic = '1') then
            if (unsigned(index_vector_logistic_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Inputs
              data_in_vector_logistic <= vector_ten_operation_int(to_integer(unsigned(index_vector_logistic_loop)));

              -- Control Internal
              data_in_enable_vector_logistic <= '1';

              index_vector_logistic_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_vector_logistic_fsm_int <= STATE_STARTER_VECTOR_LOGISTIC;
            else
              -- Data Inputs
              data_in_vector_logistic <= vector_two_operation_int(to_integer(unsigned(index_vector_logistic_loop)));

              -- Control Internal
              data_in_enable_vector_logistic <= '1';

              index_vector_logistic_loop <= std_logic_vector(unsigned(index_vector_logistic_loop) + unsigned(ONE_CONTROL));
            end if;

            -- Data Internal
            vector_eleven_operation_int(to_integer(unsigned(index_vector_logistic_loop))) <= data_out_vector_logistic;
          else
            -- Control Internal
            start_vector_logistic <= '0';

            data_in_enable_vector_logistic <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_vector_logistic_fsm_int <= STATE_STARTER_VECTOR_LOGISTIC;

      end case;

    end if;

  end process p_vector_logistic_fsm;

  -- OUTPUT CONTROL
  p_h_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      f_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      f_out_enable <= '0';

      -- Control Internal
      index_l_h_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_h_out_fsm_int is

        when STATE_STARTER_H_OUT => -- STEP 0

          if (start = '1') then
            -- Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end if;

          -- Control Outputs
          ready <= '0';

          f_out_enable <= '0';

        when STATE_CLEAN_H_OUT_L => -- STEP 1

          -- Control Outputs
          f_out_enable <= '0';

          -- FSM Control
          if (data_vector_logistic_enable_int = '1') then
            controller_h_out_fsm_int <= STATE_OUTPUT_H_OUT_L;
          end if;

        when STATE_OUTPUT_H_OUT_L => -- STEP 2

          if (unsigned(index_l_h_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            ready <= '1';

            -- Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_h_out_fsm_int <= STATE_STARTER_H_OUT;
          else
            -- Control Internal
            index_l_h_out_loop <= std_logic_vector(unsigned(index_l_h_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end if;

          -- Data Outputs
          f_out <= vector_eleven_operation_int(to_integer(unsigned(index_l_h_out_loop)));

          -- Control Outputs
          f_out_enable <= '1';

        when others =>

          -- FSM Control
          controller_h_out_fsm_int <= STATE_STARTER_H_OUT;

      end case;

    end if;

  end process p_h_out_fsm;

  -- VECTOR ADDER
  u_first_vector_float_adder : accelerator_vector_float_adder
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_first_vector_float_adder,
      ready => ready_first_vector_float_adder,

      OPERATION => operation_first_vector_float_adder,

      DATA_A_IN_ENABLE => data_a_in_enable_first_vector_float_adder,
      DATA_B_IN_ENABLE => data_b_in_enable_first_vector_float_adder,

      DATA_OUT_ENABLE => data_out_enable_first_vector_float_adder,

      -- DATA
      SIZE_IN   => size_in_first_vector_float_adder,
      DATA_A_IN => data_a_in_first_vector_float_adder,
      DATA_B_IN => data_b_in_first_vector_float_adder,
      DATA_OUT  => data_out_first_vector_float_adder
    );

  -- Connect the second vector float adder to its local interface.
  u_second_vector_float_adder : accelerator_vector_float_adder
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_second_vector_float_adder,
      ready => ready_second_vector_float_adder,

      OPERATION => operation_second_vector_float_adder,

      DATA_A_IN_ENABLE => data_a_in_enable_second_vector_float_adder,
      DATA_B_IN_ENABLE => data_b_in_enable_second_vector_float_adder,

      DATA_OUT_ENABLE => data_out_enable_second_vector_float_adder,

      -- DATA
      SIZE_IN   => size_in_second_vector_float_adder,
      DATA_A_IN => data_a_in_second_vector_float_adder,
      DATA_B_IN => data_b_in_second_vector_float_adder,
      DATA_OUT  => data_out_second_vector_float_adder
    );

  -- Connect the third vector float adder to its local interface.
  u_third_vector_float_adder : accelerator_vector_float_adder
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_third_vector_float_adder,
      ready => ready_third_vector_float_adder,

      OPERATION => operation_third_vector_float_adder,

      DATA_A_IN_ENABLE => data_a_in_enable_third_vector_float_adder,
      DATA_B_IN_ENABLE => data_b_in_enable_third_vector_float_adder,

      DATA_OUT_ENABLE => data_out_enable_third_vector_float_adder,

      -- DATA
      SIZE_IN   => size_in_third_vector_float_adder,
      DATA_A_IN => data_a_in_third_vector_float_adder,
      DATA_B_IN => data_b_in_third_vector_float_adder,
      DATA_OUT  => data_out_third_vector_float_adder
    );

  -- Connect the fourth vector float adder to its local interface.
  u_fourth_vector_float_adder : accelerator_vector_float_adder
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_fourth_vector_float_adder,
      ready => ready_fourth_vector_float_adder,

      OPERATION => operation_fourth_vector_float_adder,

      DATA_A_IN_ENABLE => data_a_in_enable_fourth_vector_float_adder,
      DATA_B_IN_ENABLE => data_b_in_enable_fourth_vector_float_adder,

      DATA_OUT_ENABLE => data_out_enable_fourth_vector_float_adder,

      -- DATA
      SIZE_IN   => size_in_fourth_vector_float_adder,
      DATA_A_IN => data_a_in_fourth_vector_float_adder,
      DATA_B_IN => data_b_in_fourth_vector_float_adder,
      DATA_OUT  => data_out_fourth_vector_float_adder
    );

  -- Connect the fifth vector float adder to its local interface.
  u_fiveth_vector_float_adder : accelerator_vector_float_adder
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_fiveth_vector_float_adder,
      ready => ready_fiveth_vector_float_adder,

      OPERATION => operation_fiveth_vector_float_adder,

      DATA_A_IN_ENABLE => data_a_in_enable_fiveth_vector_float_adder,
      DATA_B_IN_ENABLE => data_b_in_enable_fiveth_vector_float_adder,

      DATA_OUT_ENABLE => data_out_enable_fiveth_vector_float_adder,

      -- DATA
      SIZE_IN   => size_in_fiveth_vector_float_adder,
      DATA_A_IN => data_a_in_fiveth_vector_float_adder,
      DATA_B_IN => data_b_in_fiveth_vector_float_adder,
      DATA_OUT  => data_out_fiveth_vector_float_adder
    );

  -- VECTOR SUMMATION
  u_first_vector_summation : accelerator_vector_summation
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_first_vector_summation,
      ready => ready_first_vector_summation,

      DATA_IN_ENABLE        => data_in_enable_first_vector_summation,
      DATA_IN_LENGTH_ENABLE => data_in_length_enable_first_vector_summation,

      DATA_ENABLE        => data_enable_first_vector_summation,
      DATA_LENGTH_ENABLE => data_length_enable_first_vector_summation,

      DATA_OUT_ENABLE => data_out_enable_first_vector_summation,

      -- DATA
      SIZE_IN   => size_in_first_vector_summation,
      LENGTH_IN => length_in_first_vector_summation,
      DATA_IN   => data_in_first_vector_summation,
      DATA_OUT  => data_out_first_vector_summation
    );

  -- Connect the second vector summation to its local interface.
  u_second_vector_summation : accelerator_vector_summation
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_second_vector_summation,
      ready => ready_second_vector_summation,

      DATA_IN_ENABLE        => data_in_enable_second_vector_summation,
      DATA_IN_LENGTH_ENABLE => data_in_length_enable_second_vector_summation,

      DATA_ENABLE        => data_enable_second_vector_summation,
      DATA_LENGTH_ENABLE => data_length_enable_second_vector_summation,

      DATA_OUT_ENABLE => data_out_enable_second_vector_summation,

      -- DATA
      SIZE_IN   => size_in_second_vector_summation,
      LENGTH_IN => length_in_second_vector_summation,
      DATA_IN   => data_in_second_vector_summation,
      DATA_OUT  => data_out_second_vector_summation
    );

  -- TENSOR MATRIX CONVOLUTION
  u_first_tensor_matrix_convolution : accelerator_tensor_matrix_convolution
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_first_tensor_matrix_convolution,
      ready => ready_first_tensor_matrix_convolution,

      DATA_A_IN_I_ENABLE => data_a_in_i_enable_first_tensor_matrix_convolution,
      DATA_A_IN_J_ENABLE => data_a_in_j_enable_first_tensor_matrix_convolution,
      DATA_A_IN_K_ENABLE => data_a_in_k_enable_first_tensor_matrix_convolution,
      DATA_B_IN_I_ENABLE => data_b_in_i_enable_first_tensor_matrix_convolution,
      DATA_B_IN_J_ENABLE => data_b_in_j_enable_first_tensor_matrix_convolution,

      DATA_I_ENABLE => data_i_enable_first_tensor_matrix_convolution,
      DATA_J_ENABLE => data_j_enable_first_tensor_matrix_convolution,
      DATA_K_ENABLE => data_k_enable_first_tensor_matrix_convolution,

      DATA_OUT_I_ENABLE => data_out_i_enable_first_tensor_matrix_convolution,
      DATA_OUT_J_ENABLE => data_out_j_enable_first_tensor_matrix_convolution,

      -- DATA
      SIZE_A_I_IN => size_a_i_in_first_tensor_matrix_convolution,
      SIZE_A_J_IN => size_a_j_in_first_tensor_matrix_convolution,
      SIZE_A_K_IN => size_a_k_in_first_tensor_matrix_convolution,
      SIZE_B_I_IN => size_b_i_in_first_tensor_matrix_convolution,
      SIZE_B_J_IN => size_b_j_in_first_tensor_matrix_convolution,
      DATA_A_IN   => data_a_in_first_tensor_matrix_convolution,
      DATA_B_IN   => data_b_in_first_tensor_matrix_convolution,
      DATA_OUT    => data_out_first_tensor_matrix_convolution
    );

  -- Connect the second tensor matrix convolution to its local interface.
  u_second_tensor_matrix_convolution : accelerator_tensor_matrix_convolution
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_second_tensor_matrix_convolution,
      ready => ready_second_tensor_matrix_convolution,

      DATA_A_IN_I_ENABLE => data_a_in_i_enable_second_tensor_matrix_convolution,
      DATA_A_IN_J_ENABLE => data_a_in_j_enable_second_tensor_matrix_convolution,
      DATA_A_IN_K_ENABLE => data_a_in_k_enable_second_tensor_matrix_convolution,
      DATA_B_IN_I_ENABLE => data_b_in_i_enable_second_tensor_matrix_convolution,
      DATA_B_IN_J_ENABLE => data_b_in_j_enable_second_tensor_matrix_convolution,

      DATA_I_ENABLE => data_i_enable_second_tensor_matrix_convolution,
      DATA_J_ENABLE => data_j_enable_second_tensor_matrix_convolution,
      DATA_K_ENABLE => data_k_enable_second_tensor_matrix_convolution,

      DATA_OUT_I_ENABLE => data_out_i_enable_second_tensor_matrix_convolution,
      DATA_OUT_J_ENABLE => data_out_j_enable_second_tensor_matrix_convolution,

      -- DATA
      SIZE_A_I_IN => size_a_i_in_second_tensor_matrix_convolution,
      SIZE_A_J_IN => size_a_j_in_second_tensor_matrix_convolution,
      SIZE_A_K_IN => size_a_k_in_second_tensor_matrix_convolution,
      SIZE_B_I_IN => size_b_i_in_second_tensor_matrix_convolution,
      SIZE_B_J_IN => size_b_j_in_second_tensor_matrix_convolution,
      DATA_A_IN   => data_a_in_second_tensor_matrix_convolution,
      DATA_B_IN   => data_b_in_second_tensor_matrix_convolution,
      DATA_OUT    => data_out_second_tensor_matrix_convolution
    );

  -- MATRIX VECTOR CONVOLUTION
  u_first_matrix_vector_convolution : accelerator_matrix_vector_convolution
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_first_matrix_vector_convolution,
      ready => ready_first_matrix_vector_convolution,

      DATA_A_IN_I_ENABLE => data_a_in_i_enable_first_matrix_vector_convolution,
      DATA_A_IN_J_ENABLE => data_a_in_j_enable_first_matrix_vector_convolution,
      DATA_B_IN_ENABLE   => data_b_in_enable_first_matrix_vector_convolution,

      DATA_I_ENABLE => data_i_enable_first_matrix_vector_convolution,
      DATA_J_ENABLE => data_j_enable_first_matrix_vector_convolution,

      DATA_OUT_ENABLE => data_out_enable_first_matrix_vector_convolution,

      -- DATA
      SIZE_A_I_IN => size_a_i_in_first_matrix_vector_convolution,
      SIZE_A_J_IN => size_a_j_in_first_matrix_vector_convolution,
      SIZE_B_IN   => size_b_in_first_matrix_vector_convolution,
      DATA_A_IN   => data_a_in_first_matrix_vector_convolution,
      DATA_B_IN   => data_b_in_first_matrix_vector_convolution,
      DATA_OUT    => data_out_first_matrix_vector_convolution
    );

  -- Connect the second matrix vector convolution to its local interface.
  u_second_matrix_vector_convolution : accelerator_matrix_vector_convolution
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_second_matrix_vector_convolution,
      ready => ready_second_matrix_vector_convolution,

      DATA_A_IN_I_ENABLE => data_a_in_i_enable_second_matrix_vector_convolution,
      DATA_A_IN_J_ENABLE => data_a_in_j_enable_second_matrix_vector_convolution,
      DATA_B_IN_ENABLE   => data_b_in_enable_second_matrix_vector_convolution,

      DATA_I_ENABLE => data_i_enable_second_matrix_vector_convolution,
      DATA_J_ENABLE => data_j_enable_second_matrix_vector_convolution,

      DATA_OUT_ENABLE => data_out_enable_second_matrix_vector_convolution,

      -- DATA
      SIZE_A_I_IN => size_a_i_in_second_matrix_vector_convolution,
      SIZE_A_J_IN => size_a_j_in_second_matrix_vector_convolution,
      SIZE_B_IN   => size_b_in_second_matrix_vector_convolution,
      DATA_A_IN   => data_a_in_second_matrix_vector_convolution,
      DATA_B_IN   => data_b_in_second_matrix_vector_convolution,
      DATA_OUT    => data_out_second_matrix_vector_convolution
    );

  -- Connect the third matrix vector convolution to its local interface.
  u_third_matrix_vector_convolution : accelerator_matrix_vector_convolution
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_third_matrix_vector_convolution,
      ready => ready_third_matrix_vector_convolution,

      DATA_A_IN_I_ENABLE => data_a_in_i_enable_third_matrix_vector_convolution,
      DATA_A_IN_J_ENABLE => data_a_in_j_enable_third_matrix_vector_convolution,
      DATA_B_IN_ENABLE   => data_b_in_enable_third_matrix_vector_convolution,

      DATA_I_ENABLE => data_i_enable_third_matrix_vector_convolution,
      DATA_J_ENABLE => data_j_enable_third_matrix_vector_convolution,

      DATA_OUT_ENABLE => data_out_enable_third_matrix_vector_convolution,

      -- DATA
      SIZE_A_I_IN => size_a_i_in_third_matrix_vector_convolution,
      SIZE_A_J_IN => size_a_j_in_third_matrix_vector_convolution,
      SIZE_B_IN   => size_b_in_third_matrix_vector_convolution,
      DATA_A_IN   => data_a_in_third_matrix_vector_convolution,
      DATA_B_IN   => data_b_in_third_matrix_vector_convolution,
      DATA_OUT    => data_out_third_matrix_vector_convolution
    );

  -- VECTOR LOGISTIC
  vector_logistic_function : accelerator_vector_logistic_function
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_vector_logistic,
      ready => ready_vector_logistic,

      DATA_IN_ENABLE => data_in_enable_vector_logistic,

      DATA_OUT_ENABLE => data_out_enable_vector_logistic,

      -- DATA
      SIZE_IN  => size_in_vector_logistic,
      DATA_IN  => data_in_vector_logistic,
      DATA_OUT => data_out_vector_logistic
    );

end architecture accelerator_forget_gate_vector_architecture;
