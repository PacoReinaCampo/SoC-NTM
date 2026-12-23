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

-- Control the controller operation through the START and READY handshake.

entity accelerator_controller is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the controller.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the controller.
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

    -- DATA
    -- Dimension limits for the controller.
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

    -- Output data for the H channel.
    h_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_controller;

-- Internal datapath and control for the controller.

architecture accelerator_controller_architecture of accelerator_controller is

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
  -- H_OUT [L]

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
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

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

  -- Legal phases of the controller h output sequence.

  type controller_h_out_fsm_t is (
    STATE_STARTER_H_OUT, -- STEP 0
    STATE_CLEAN_H_OUT_L, -- STEP 1
    STATE_OUTPUT_H_OUT_L -- STEP 2
  );

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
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

  -- Current phase of the controller h output.
  signal controller_h_out_fsm_int : controller_h_out_fsm_t;

  -- Buffer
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

  -- Local storage for vector h output internal.
  signal vector_h_out_int : vector_buffer_t;

  -- Control Internal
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

  -- Position counters for l h output loop.
  signal index_l_h_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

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

  -- ACTIVATION GATE VECTOR
  -- CONTROL
  -- Request and completion handshake for the activation gate vector.
  signal start_activation_gate_vector : std_logic;
  signal ready_activation_gate_vector : std_logic;

  -- Transfer strobes for the W input.
  signal w_in_l_enable_activation_gate_vector : std_logic;
  signal w_in_x_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the W output.
  signal w_out_l_enable_activation_gate_vector : std_logic;
  signal w_out_x_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the K input.
  signal k_in_i_enable_activation_gate_vector : std_logic;
  signal k_in_l_enable_activation_gate_vector : std_logic;
  signal k_in_k_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the K output.
  signal k_out_i_enable_activation_gate_vector : std_logic;
  signal k_out_l_enable_activation_gate_vector : std_logic;
  signal k_out_k_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the D input.
  signal d_in_i_enable_activation_gate_vector : std_logic;
  signal d_in_l_enable_activation_gate_vector : std_logic;
  signal d_in_m_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the D output.
  signal d_out_i_enable_activation_gate_vector : std_logic;
  signal d_out_l_enable_activation_gate_vector : std_logic;
  signal d_out_m_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the U input.
  signal u_in_l_enable_activation_gate_vector : std_logic;
  signal u_in_p_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the U output.
  signal u_out_l_enable_activation_gate_vector : std_logic;
  signal u_out_p_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the V input.
  signal v_in_l_enable_activation_gate_vector : std_logic;
  signal v_in_s_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the V output.
  signal v_out_l_enable_activation_gate_vector : std_logic;
  signal v_out_s_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the B input.
  signal b_in_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the B output.
  signal b_out_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the X input.
  signal x_in_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the X output.
  signal x_out_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the R input.
  signal r_in_i_enable_activation_gate_vector : std_logic;
  signal r_in_k_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the R output.
  signal r_out_i_enable_activation_gate_vector : std_logic;
  signal r_out_k_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the RHO input.
  signal rho_in_i_enable_activation_gate_vector : std_logic;
  signal rho_in_m_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the RHO output.
  signal rho_out_i_enable_activation_gate_vector : std_logic;
  signal rho_out_m_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the XI input.
  signal xi_in_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the XI output.
  signal xi_out_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the H input.
  signal h_in_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the H output.
  signal h_out_enable_activation_gate_vector : std_logic;

  -- Transfer strobes for the A output.
  signal a_out_enable_activation_gate_vector : std_logic;

  -- DATA
  -- Dimension limits for the controller.
  signal size_x_in_activation_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_w_in_activation_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_activation_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_r_in_activation_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_s_in_activation_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_m_in_activation_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Working values for w input activation gate vector.
  signal w_in_activation_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal x_in_activation_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for k input activation gate vector.
  signal k_in_activation_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal r_in_activation_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for u input activation gate vector.
  signal u_in_activation_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal h_in_activation_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for d input activation gate vector.
  signal d_in_activation_gate_vector   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal rho_in_activation_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for v input activation gate vector.
  signal v_in_activation_gate_vector  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal xi_in_activation_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Local storage for b input activation gate vector.
  signal b_in_activation_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Local storage for a output activation gate vector.
  signal a_out_activation_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- INTPUT GATE VECTOR
  -- CONTROL
  -- Request and completion handshake for the input gate vector.
  signal start_input_gate_vector : std_logic;
  signal ready_input_gate_vector : std_logic;

  -- Transfer strobes for the W input.
  signal w_in_l_enable_input_gate_vector : std_logic;
  signal w_in_x_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the W output.
  signal w_out_l_enable_input_gate_vector : std_logic;
  signal w_out_x_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the K input.
  signal k_in_i_enable_input_gate_vector : std_logic;
  signal k_in_l_enable_input_gate_vector : std_logic;
  signal k_in_k_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the K output.
  signal k_out_i_enable_input_gate_vector : std_logic;
  signal k_out_l_enable_input_gate_vector : std_logic;
  signal k_out_k_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the D input.
  signal d_in_i_enable_input_gate_vector : std_logic;
  signal d_in_l_enable_input_gate_vector : std_logic;
  signal d_in_m_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the D output.
  signal d_out_i_enable_input_gate_vector : std_logic;
  signal d_out_l_enable_input_gate_vector : std_logic;
  signal d_out_m_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the U input.
  signal u_in_l_enable_input_gate_vector : std_logic;
  signal u_in_p_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the U output.
  signal u_out_l_enable_input_gate_vector : std_logic;
  signal u_out_p_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the V input.
  signal v_in_l_enable_input_gate_vector : std_logic;
  signal v_in_s_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the V output.
  signal v_out_l_enable_input_gate_vector : std_logic;
  signal v_out_s_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the B input.
  signal b_in_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the B output.
  signal b_out_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the X input.
  signal x_in_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the X output.
  signal x_out_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the R input.
  signal r_in_i_enable_input_gate_vector : std_logic;
  signal r_in_k_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the R output.
  signal r_out_i_enable_input_gate_vector : std_logic;
  signal r_out_k_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the RHO input.
  signal rho_in_i_enable_input_gate_vector : std_logic;
  signal rho_in_m_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the RHO output.
  signal rho_out_i_enable_input_gate_vector : std_logic;
  signal rho_out_m_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the XI input.
  signal xi_in_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the XI output.
  signal xi_out_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the H input.
  signal h_in_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the H output.
  signal h_out_enable_input_gate_vector : std_logic;

  -- Transfer strobes for the I output.
  signal i_out_enable_input_gate_vector : std_logic;

  -- DATA
  -- Dimension limits for the controller.
  signal size_x_in_input_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_w_in_input_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_input_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_r_in_input_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_s_in_input_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_m_in_input_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Working values for w input input gate vector.
  signal w_in_input_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal x_in_input_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for k input input gate vector.
  signal k_in_input_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal r_in_input_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for u input input gate vector.
  signal u_in_input_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal h_in_input_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for d input input gate vector.
  signal d_in_input_gate_vector   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal rho_in_input_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for v input input gate vector.
  signal v_in_input_gate_vector  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal xi_in_input_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Local storage for b input input gate vector.
  signal b_in_input_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Local storage for i output input gate vector.
  signal i_out_input_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- OUTPUT GATE VECTOR
  -- CONTROL
  -- Request and completion handshake for the output gate vector.
  signal start_output_gate_vector : std_logic;
  signal ready_output_gate_vector : std_logic;

  -- Transfer strobes for the W input.
  signal w_in_l_enable_output_gate_vector : std_logic;
  signal w_in_x_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the W output.
  signal w_out_l_enable_output_gate_vector : std_logic;
  signal w_out_x_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the K input.
  signal k_in_i_enable_output_gate_vector : std_logic;
  signal k_in_l_enable_output_gate_vector : std_logic;
  signal k_in_k_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the K output.
  signal k_out_i_enable_output_gate_vector : std_logic;
  signal k_out_l_enable_output_gate_vector : std_logic;
  signal k_out_k_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the D input.
  signal d_in_i_enable_output_gate_vector : std_logic;
  signal d_in_l_enable_output_gate_vector : std_logic;
  signal d_in_m_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the D output.
  signal d_out_i_enable_output_gate_vector : std_logic;
  signal d_out_l_enable_output_gate_vector : std_logic;
  signal d_out_m_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the U input.
  signal u_in_l_enable_output_gate_vector : std_logic;
  signal u_in_p_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the U output.
  signal u_out_l_enable_output_gate_vector : std_logic;
  signal u_out_p_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the V input.
  signal v_in_l_enable_output_gate_vector : std_logic;
  signal v_in_s_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the V output.
  signal v_out_l_enable_output_gate_vector : std_logic;
  signal v_out_s_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the B input.
  signal b_in_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the B output.
  signal b_out_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the X input.
  signal x_in_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the X output.
  signal x_out_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the R input.
  signal r_in_i_enable_output_gate_vector : std_logic;
  signal r_in_k_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the R output.
  signal r_out_i_enable_output_gate_vector : std_logic;
  signal r_out_k_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the RHO input.
  signal rho_in_i_enable_output_gate_vector : std_logic;
  signal rho_in_m_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the RHO output.
  signal rho_out_i_enable_output_gate_vector : std_logic;
  signal rho_out_m_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the XI input.
  signal xi_in_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the XI output.
  signal xi_out_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the H input.
  signal h_in_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the H output.
  signal h_out_enable_output_gate_vector : std_logic;

  -- Transfer strobes for the O output.
  signal o_out_enable_output_gate_vector : std_logic;

  -- DATA
  -- Dimension limits for the controller.
  signal size_x_in_output_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_w_in_output_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_output_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_r_in_output_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_s_in_output_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_m_in_output_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Working values for w input output gate vector.
  signal w_in_output_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal x_in_output_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for k input output gate vector.
  signal k_in_output_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal r_in_output_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for u input output gate vector.
  signal u_in_output_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal h_in_output_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for d input output gate vector.
  signal d_in_output_gate_vector   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal rho_in_output_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for v input output gate vector.
  signal v_in_output_gate_vector  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal xi_in_output_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Local storage for b input output gate vector.
  signal b_in_output_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Local storage for o output gate vector.
  signal o_out_output_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- FORGET GATE VECTOR
  -- CONTROL
  -- Request and completion handshake for the forget gate vector.
  signal start_forget_gate_vector : std_logic;
  signal ready_forget_gate_vector : std_logic;

  -- Transfer strobes for the W input.
  signal w_in_l_enable_forget_gate_vector : std_logic;
  signal w_in_x_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the W output.
  signal w_out_l_enable_forget_gate_vector : std_logic;
  signal w_out_x_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the K input.
  signal k_in_i_enable_forget_gate_vector : std_logic;
  signal k_in_l_enable_forget_gate_vector : std_logic;
  signal k_in_k_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the K output.
  signal k_out_i_enable_forget_gate_vector : std_logic;
  signal k_out_l_enable_forget_gate_vector : std_logic;
  signal k_out_k_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the D input.
  signal d_in_i_enable_forget_gate_vector : std_logic;
  signal d_in_l_enable_forget_gate_vector : std_logic;
  signal d_in_m_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the D output.
  signal d_out_i_enable_forget_gate_vector : std_logic;
  signal d_out_l_enable_forget_gate_vector : std_logic;
  signal d_out_m_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the U input.
  signal u_in_l_enable_forget_gate_vector : std_logic;
  signal u_in_p_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the U output.
  signal u_out_l_enable_forget_gate_vector : std_logic;
  signal u_out_p_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the V input.
  signal v_in_l_enable_forget_gate_vector : std_logic;
  signal v_in_s_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the V output.
  signal v_out_l_enable_forget_gate_vector : std_logic;
  signal v_out_s_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the B input.
  signal b_in_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the B output.
  signal b_out_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the X input.
  signal x_in_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the X output.
  signal x_out_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the R input.
  signal r_in_i_enable_forget_gate_vector : std_logic;
  signal r_in_k_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the R output.
  signal r_out_i_enable_forget_gate_vector : std_logic;
  signal r_out_k_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the RHO input.
  signal rho_in_i_enable_forget_gate_vector : std_logic;
  signal rho_in_m_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the RHO output.
  signal rho_out_i_enable_forget_gate_vector : std_logic;
  signal rho_out_m_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the XI input.
  signal xi_in_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the XI output.
  signal xi_out_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the H input.
  signal h_in_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the H output.
  signal h_out_enable_forget_gate_vector : std_logic;

  -- Transfer strobes for the F output.
  signal f_out_enable_forget_gate_vector : std_logic;

  -- DATA
  -- Dimension limits for the controller.
  signal size_x_in_forget_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_w_in_forget_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_forget_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_r_in_forget_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_s_in_forget_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_m_in_forget_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Working values for w input forget gate vector.
  signal w_in_forget_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal x_in_forget_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for k input forget gate vector.
  signal k_in_forget_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal r_in_forget_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for u input forget gate vector.
  signal u_in_forget_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal h_in_forget_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for d input forget gate vector.
  signal d_in_forget_gate_vector   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal rho_in_forget_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Working values for v input forget gate vector.
  signal v_in_forget_gate_vector  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal xi_in_forget_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Local storage for b input forget gate vector.
  signal b_in_forget_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Local storage for f output forget gate vector.
  signal f_out_forget_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- STATE GATE VECTOR
  -- CONTROL
  -- Request and completion handshake for the state gate vector.
  signal start_state_gate_vector : std_logic;
  signal ready_state_gate_vector : std_logic;

  -- Transfer strobes for the I input.
  signal i_in_enable_state_gate_vector : std_logic;
  signal f_in_enable_state_gate_vector : std_logic;
  signal a_in_enable_state_gate_vector : std_logic;

  -- Transfer strobes for the I output.
  signal i_out_enable_state_gate_vector : std_logic;
  signal f_out_enable_state_gate_vector : std_logic;
  signal a_out_enable_state_gate_vector : std_logic;

  -- Transfer strobes for the S input.
  signal s_in_enable_state_gate_vector : std_logic;

  -- Transfer strobes for the S output.
  signal s_out_enable_state_gate_vector : std_logic;

  -- DATA
  -- Size of dimension L.
  signal size_l_in_state_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Working values for s input state gate vector.
  signal s_in_state_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal i_in_state_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal f_in_state_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal a_in_state_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Local storage for s output state gate vector.
  signal s_out_state_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- HIDDEN GATE VECTOR
  -- CONTROL
  -- Request and completion handshake for the hidden gate vector.
  signal start_hidden_gate_vector : std_logic;
  signal ready_hidden_gate_vector : std_logic;

  -- Transfer strobes for the S input.
  signal s_in_enable_hidden_gate_vector : std_logic;
  signal o_in_enable_hidden_gate_vector : std_logic;

  -- Transfer strobes for the S output.
  signal s_out_enable_hidden_gate_vector : std_logic;
  signal o_out_enable_hidden_gate_vector : std_logic;

  -- Transfer strobes for the H output.
  signal h_out_enable_hidden_gate_vector : std_logic;

  -- DATA
  -- Size of dimension L.
  signal size_l_in_hidden_gate_vector : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Working values for s input hidden gate vector.
  signal s_in_hidden_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal o_in_hidden_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Local storage for h output hidden gate vector.
  signal h_out_hidden_gate_vector : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- CONTROL
  -- Sequence the w input state machine.
  p_w_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      w_out_x_enable <= '0';
      w_out_l_enable <= '0';

      -- Control Internal
      index_x_w_in_loop <= ZERO_CONTROL;
      index_l_w_in_loop <= ZERO_CONTROL;

      data_w_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_w_in_fsm_int is

        when STATE_STARTER_W_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            w_out_x_enable <= '1';
            w_out_l_enable <= '1';

            -- Control Internal
            index_x_w_in_loop <= ZERO_CONTROL;
            index_l_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= '0';

            -- FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_X;
          else
            -- Control Outputs
            w_out_x_enable <= '0';
            w_out_l_enable <= '0';
          end if;

        when STATE_INPUT_W_IN_X => -- STEP 1

          if ((w_in_x_enable = '1') and (w_in_l_enable = '1')) then
            -- Data Inputs
            matrix_w_in_int(to_integer(unsigned(index_x_w_in_loop)), to_integer(unsigned(index_l_w_in_loop))) <= w_in;

            -- FSM Control
            controller_w_in_fsm_int <= STATE_CLEAN_W_IN_L;
          end if;

          -- Control Outputs
          w_out_x_enable <= '0';
          w_out_l_enable <= '0';

        when STATE_INPUT_W_IN_L => -- STEP 2

          if (w_in_l_enable = '1') then
            -- Data Inputs
            matrix_w_in_int(to_integer(unsigned(index_x_w_in_loop)), to_integer(unsigned(index_l_w_in_loop))) <= w_in;

            -- FSM Control
            if (unsigned(index_l_w_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_X;
            else
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_L;
            end if;
          end if;

          -- Control Outputs
          w_out_l_enable <= '0';

        when STATE_CLEAN_W_IN_X => -- STEP 3

          if ((unsigned(index_x_w_in_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_w_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            w_out_x_enable <= '1';
            w_out_l_enable <= '1';

            -- Control Internal
            index_x_w_in_loop <= ZERO_CONTROL;
            index_l_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= '1';

            -- FSM Control
            controller_w_in_fsm_int <= STATE_STARTER_W_IN;
          elsif ((unsigned(index_x_w_in_loop) < unsigned(size_x_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_w_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            w_out_x_enable <= '1';
            w_out_l_enable <= '1';

            -- Control Internal
            index_x_w_in_loop <= std_logic_vector(unsigned(index_x_w_in_loop) + unsigned(ONE_CONTROL));
            index_l_w_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_X;
          end if;

        when STATE_CLEAN_W_IN_L => -- STEP 4

          if (unsigned(index_l_w_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            w_out_l_enable <= '1';

            -- Control Internal
            index_l_w_in_loop <= std_logic_vector(unsigned(index_l_w_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_L;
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
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_L;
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
            controller_k_in_fsm_int <= STATE_CLEAN_K_IN_I;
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
            if (unsigned(index_k_k_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_I;
            else
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_L;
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
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_L;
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
            controller_d_in_fsm_int <= STATE_CLEAN_D_IN_I;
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
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_I;
            else
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_L;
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
            if ((unsigned(index_l_d_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_d_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_I;
            elsif (unsigned(index_m_d_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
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

  -- Sequence the h output state machine.
  p_h_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      h_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      h_out_enable <= '0';

      -- Control Internal
      index_l_h_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_h_out_fsm_int is

        when STATE_STARTER_H_OUT => -- STEP 0

          if (data_w_in_enable_int = '1' and data_k_in_enable_int = '1' and data_u_in_enable_int = '1' and data_d_in_enable_int = '1' and data_b_in_enable_int = '1' and data_x_in_enable_int = '1' and data_xi_in_enable_int = '1' and data_rho_in_enable_int = '1' and data_h_in_enable_int = '1') then
            -- Data Internal

            -- Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end if;

        when STATE_CLEAN_H_OUT_L => -- STEP 1

          -- Control Outputs
          h_out_enable <= '0';

          -- FSM Control
          controller_h_out_fsm_int <= STATE_OUTPUT_H_OUT_L;

        when STATE_OUTPUT_H_OUT_L => -- STEP 2

          if (unsigned(index_l_h_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            h_out <= vector_h_out_int(to_integer(unsigned(index_l_h_out_loop)));

            -- Control Outputs
            ready <= '1';

            h_out_enable <= '1';

            -- Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_h_out_fsm_int <= STATE_STARTER_H_OUT;
          elsif (unsigned(index_l_h_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            h_out <= vector_h_out_int(to_integer(unsigned(index_l_h_out_loop)));

            -- Control Outputs
            h_out_enable <= '1';

            -- Control Internal
            index_l_h_out_loop <= std_logic_vector(unsigned(index_l_h_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end if;

        when others =>

          -- FSM Control
          controller_h_out_fsm_int <= STATE_STARTER_H_OUT;

      end case;

    end if;

  end process p_h_out_fsm;

  -- ACTIVATION GATE VECTOR
  u_activation_gate_vector : accelerator_activation_gate_vector
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_activation_gate_vector,
      ready => ready_activation_gate_vector,

      w_in_l_enable => w_in_l_enable_activation_gate_vector,
      w_in_x_enable => w_in_x_enable_activation_gate_vector,

      w_out_l_enable => w_out_l_enable_activation_gate_vector,
      w_out_x_enable => w_out_x_enable_activation_gate_vector,

      k_in_i_enable => k_in_i_enable_activation_gate_vector,
      k_in_l_enable => k_in_l_enable_activation_gate_vector,
      k_in_k_enable => k_in_k_enable_activation_gate_vector,

      k_out_i_enable => k_out_i_enable_activation_gate_vector,
      k_out_l_enable => k_out_l_enable_activation_gate_vector,
      k_out_k_enable => k_out_k_enable_activation_gate_vector,

      d_in_i_enable => d_in_i_enable_activation_gate_vector,
      d_in_l_enable => d_in_l_enable_activation_gate_vector,
      d_in_m_enable => d_in_m_enable_activation_gate_vector,

      d_out_i_enable => d_out_i_enable_activation_gate_vector,
      d_out_l_enable => d_out_l_enable_activation_gate_vector,
      d_out_m_enable => d_out_m_enable_activation_gate_vector,

      u_in_l_enable => u_in_l_enable_activation_gate_vector,
      u_in_p_enable => u_in_p_enable_activation_gate_vector,

      u_out_l_enable => u_out_l_enable_activation_gate_vector,
      u_out_p_enable => u_out_p_enable_activation_gate_vector,

      v_in_l_enable => v_in_l_enable_activation_gate_vector,
      v_in_s_enable => v_in_s_enable_activation_gate_vector,

      v_out_l_enable => v_out_l_enable_activation_gate_vector,
      v_out_s_enable => v_out_s_enable_activation_gate_vector,

      b_in_enable => b_in_enable_activation_gate_vector,

      b_out_enable => b_out_enable_activation_gate_vector,

      x_in_enable => x_in_enable_activation_gate_vector,

      x_out_enable => x_out_enable_activation_gate_vector,

      r_in_i_enable => r_in_i_enable_activation_gate_vector,
      r_in_k_enable => r_in_k_enable_activation_gate_vector,

      r_out_i_enable => r_out_i_enable_activation_gate_vector,
      r_out_k_enable => r_out_k_enable_activation_gate_vector,

      rho_in_i_enable => rho_in_i_enable_activation_gate_vector,
      rho_in_m_enable => rho_in_m_enable_activation_gate_vector,

      rho_out_i_enable => rho_out_i_enable_activation_gate_vector,
      rho_out_m_enable => rho_out_m_enable_activation_gate_vector,

      xi_in_enable => xi_in_enable_activation_gate_vector,

      xi_out_enable => xi_out_enable_activation_gate_vector,

      h_in_enable => h_in_enable_activation_gate_vector,

      h_out_enable => h_out_enable_activation_gate_vector,

      A_OUT_ENABLE => a_out_enable_activation_gate_vector,

      -- DATA
      size_x_in => size_x_in_activation_gate_vector,
      size_w_in => size_w_in_activation_gate_vector,
      size_l_in => size_l_in_activation_gate_vector,
      size_r_in => size_r_in_activation_gate_vector,
      size_s_in => size_s_in_activation_gate_vector,
      size_m_in => size_m_in_activation_gate_vector,

      w_in => w_in_activation_gate_vector,
      x_in => x_in_activation_gate_vector,

      k_in => k_in_activation_gate_vector,
      r_in => r_in_activation_gate_vector,

      d_in   => d_in_activation_gate_vector,
      rho_in => rho_in_activation_gate_vector,

      u_in => u_in_activation_gate_vector,
      h_in => h_in_activation_gate_vector,

      v_in  => v_in_activation_gate_vector,
      xi_in => xi_in_activation_gate_vector,

      b_in => b_in_activation_gate_vector,

      A_OUT => a_out_activation_gate_vector
    );

  -- INTPUT GATE VECTOR
  u_input_gate_vector : accelerator_input_gate_vector
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_input_gate_vector,
      ready => ready_input_gate_vector,

      w_in_l_enable => w_in_l_enable_input_gate_vector,
      w_in_x_enable => w_in_x_enable_input_gate_vector,

      w_out_l_enable => w_out_l_enable_input_gate_vector,
      w_out_x_enable => w_out_x_enable_input_gate_vector,

      k_in_i_enable => k_in_i_enable_input_gate_vector,
      k_in_l_enable => k_in_l_enable_input_gate_vector,
      k_in_k_enable => k_in_k_enable_input_gate_vector,

      k_out_i_enable => k_out_i_enable_input_gate_vector,
      k_out_l_enable => k_out_l_enable_input_gate_vector,
      k_out_k_enable => k_out_k_enable_input_gate_vector,

      d_in_i_enable => d_in_i_enable_input_gate_vector,
      d_in_l_enable => d_in_l_enable_input_gate_vector,
      d_in_m_enable => d_in_m_enable_input_gate_vector,

      d_out_i_enable => d_out_i_enable_input_gate_vector,
      d_out_l_enable => d_out_l_enable_input_gate_vector,
      d_out_m_enable => d_out_m_enable_input_gate_vector,

      u_in_l_enable => u_in_l_enable_input_gate_vector,
      u_in_p_enable => u_in_p_enable_input_gate_vector,

      u_out_l_enable => u_out_l_enable_input_gate_vector,
      u_out_p_enable => u_out_p_enable_input_gate_vector,

      v_in_l_enable => v_in_l_enable_input_gate_vector,
      v_in_s_enable => v_in_s_enable_input_gate_vector,

      v_out_l_enable => v_out_l_enable_input_gate_vector,
      v_out_s_enable => v_out_s_enable_input_gate_vector,

      b_in_enable => b_in_enable_input_gate_vector,

      b_out_enable => b_out_enable_input_gate_vector,

      x_in_enable => x_in_enable_input_gate_vector,

      x_out_enable => x_out_enable_input_gate_vector,

      r_in_i_enable => r_in_i_enable_input_gate_vector,
      r_in_k_enable => r_in_k_enable_input_gate_vector,

      r_out_i_enable => r_out_i_enable_input_gate_vector,
      r_out_k_enable => r_out_k_enable_input_gate_vector,

      rho_in_i_enable => rho_in_i_enable_input_gate_vector,
      rho_in_m_enable => rho_in_m_enable_input_gate_vector,

      rho_out_i_enable => rho_out_i_enable_input_gate_vector,
      rho_out_m_enable => rho_out_m_enable_input_gate_vector,

      xi_in_enable => xi_in_enable_input_gate_vector,

      xi_out_enable => xi_out_enable_input_gate_vector,

      h_in_enable => h_in_enable_input_gate_vector,

      h_out_enable => h_out_enable_input_gate_vector,

      I_OUT_ENABLE => i_out_enable_input_gate_vector,

      -- DATA
      size_x_in => size_x_in_input_gate_vector,
      size_w_in => size_w_in_input_gate_vector,
      size_l_in => size_l_in_input_gate_vector,
      size_r_in => size_r_in_input_gate_vector,
      size_s_in => size_s_in_input_gate_vector,
      size_m_in => size_m_in_input_gate_vector,

      w_in => w_in_input_gate_vector,
      x_in => x_in_input_gate_vector,

      k_in => k_in_input_gate_vector,
      r_in => r_in_input_gate_vector,

      d_in   => d_in_input_gate_vector,
      rho_in => rho_in_input_gate_vector,

      u_in => u_in_input_gate_vector,
      h_in => h_in_input_gate_vector,

      v_in  => v_in_input_gate_vector,
      xi_in => xi_in_input_gate_vector,

      b_in => b_in_input_gate_vector,

      I_OUT => i_out_input_gate_vector
    );

  -- OUTPUT GATE VECTOR
  u_output_gate_vector : accelerator_output_gate_vector
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_output_gate_vector,
      ready => ready_output_gate_vector,

      w_in_l_enable => w_in_l_enable_output_gate_vector,
      w_in_x_enable => w_in_x_enable_output_gate_vector,

      w_out_l_enable => w_out_l_enable_output_gate_vector,
      w_out_x_enable => w_out_x_enable_output_gate_vector,

      k_in_i_enable => k_in_i_enable_output_gate_vector,
      k_in_l_enable => k_in_l_enable_output_gate_vector,
      k_in_k_enable => k_in_k_enable_output_gate_vector,

      k_out_i_enable => k_out_i_enable_output_gate_vector,
      k_out_l_enable => k_out_l_enable_output_gate_vector,
      k_out_k_enable => k_out_k_enable_output_gate_vector,

      d_in_i_enable => d_in_i_enable_output_gate_vector,
      d_in_l_enable => d_in_l_enable_output_gate_vector,
      d_in_m_enable => d_in_m_enable_output_gate_vector,

      d_out_i_enable => d_out_i_enable_output_gate_vector,
      d_out_l_enable => d_out_l_enable_output_gate_vector,
      d_out_m_enable => d_out_m_enable_output_gate_vector,

      u_in_l_enable => u_in_l_enable_output_gate_vector,
      u_in_p_enable => u_in_p_enable_output_gate_vector,

      u_out_l_enable => u_out_l_enable_output_gate_vector,
      u_out_p_enable => u_out_p_enable_output_gate_vector,

      v_in_l_enable => v_in_l_enable_output_gate_vector,
      v_in_s_enable => v_in_s_enable_output_gate_vector,

      v_out_l_enable => v_out_l_enable_output_gate_vector,
      v_out_s_enable => v_out_s_enable_output_gate_vector,

      b_in_enable => b_in_enable_output_gate_vector,

      b_out_enable => b_out_enable_output_gate_vector,

      x_in_enable => x_in_enable_output_gate_vector,

      x_out_enable => x_out_enable_output_gate_vector,

      r_in_i_enable => r_in_i_enable_output_gate_vector,
      r_in_k_enable => r_in_k_enable_output_gate_vector,

      r_out_i_enable => r_out_i_enable_output_gate_vector,
      r_out_k_enable => r_out_k_enable_output_gate_vector,

      rho_in_i_enable => rho_in_i_enable_output_gate_vector,
      rho_in_m_enable => rho_in_m_enable_output_gate_vector,

      rho_out_i_enable => rho_out_i_enable_output_gate_vector,
      rho_out_m_enable => rho_out_m_enable_output_gate_vector,

      xi_in_enable => xi_in_enable_output_gate_vector,

      xi_out_enable => xi_out_enable_output_gate_vector,

      h_in_enable => h_in_enable_output_gate_vector,

      h_out_enable => h_out_enable_output_gate_vector,

      O_OUT_ENABLE => o_out_enable_output_gate_vector,

      -- DATA
      size_x_in => size_x_in_output_gate_vector,
      size_w_in => size_w_in_output_gate_vector,
      size_l_in => size_l_in_output_gate_vector,
      size_r_in => size_r_in_output_gate_vector,
      size_s_in => size_s_in_output_gate_vector,
      size_m_in => size_m_in_output_gate_vector,

      w_in => w_in_output_gate_vector,
      x_in => x_in_output_gate_vector,

      k_in => k_in_output_gate_vector,
      r_in => r_in_output_gate_vector,

      d_in   => d_in_output_gate_vector,
      rho_in => rho_in_output_gate_vector,

      u_in => u_in_output_gate_vector,
      h_in => h_in_output_gate_vector,

      v_in  => v_in_output_gate_vector,
      xi_in => xi_in_output_gate_vector,

      b_in => b_in_output_gate_vector,

      O_OUT => o_out_output_gate_vector
    );

  -- FORGET GATE VECTOR
  u_forget_gate_vector : accelerator_forget_gate_vector
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_forget_gate_vector,
      ready => ready_forget_gate_vector,

      w_in_l_enable => w_in_l_enable_forget_gate_vector,
      w_in_x_enable => w_in_x_enable_forget_gate_vector,

      w_out_l_enable => w_out_l_enable_forget_gate_vector,
      w_out_x_enable => w_out_x_enable_forget_gate_vector,

      k_in_i_enable => k_in_i_enable_forget_gate_vector,
      k_in_l_enable => k_in_l_enable_forget_gate_vector,
      k_in_k_enable => k_in_k_enable_forget_gate_vector,

      k_out_i_enable => k_out_i_enable_forget_gate_vector,
      k_out_l_enable => k_out_l_enable_forget_gate_vector,
      k_out_k_enable => k_out_k_enable_forget_gate_vector,

      d_in_i_enable => d_in_i_enable_forget_gate_vector,
      d_in_l_enable => d_in_l_enable_forget_gate_vector,
      d_in_m_enable => d_in_m_enable_forget_gate_vector,

      d_out_i_enable => d_out_i_enable_forget_gate_vector,
      d_out_l_enable => d_out_l_enable_forget_gate_vector,
      d_out_m_enable => d_out_m_enable_forget_gate_vector,

      u_in_l_enable => u_in_l_enable_forget_gate_vector,
      u_in_p_enable => u_in_p_enable_forget_gate_vector,

      u_out_l_enable => u_out_l_enable_forget_gate_vector,
      u_out_p_enable => u_out_p_enable_forget_gate_vector,

      v_in_l_enable => v_in_l_enable_forget_gate_vector,
      v_in_s_enable => v_in_s_enable_forget_gate_vector,

      v_out_l_enable => v_out_l_enable_forget_gate_vector,
      v_out_s_enable => v_out_s_enable_forget_gate_vector,

      b_in_enable => b_in_enable_forget_gate_vector,

      b_out_enable => b_out_enable_forget_gate_vector,

      x_in_enable => x_in_enable_forget_gate_vector,

      x_out_enable => x_out_enable_forget_gate_vector,

      r_in_i_enable => r_in_i_enable_forget_gate_vector,
      r_in_k_enable => r_in_k_enable_forget_gate_vector,

      r_out_i_enable => r_out_i_enable_forget_gate_vector,
      r_out_k_enable => r_out_k_enable_forget_gate_vector,

      rho_in_i_enable => rho_in_i_enable_forget_gate_vector,
      rho_in_m_enable => rho_in_m_enable_forget_gate_vector,

      rho_out_i_enable => rho_out_i_enable_forget_gate_vector,
      rho_out_m_enable => rho_out_m_enable_forget_gate_vector,

      xi_in_enable => xi_in_enable_forget_gate_vector,

      xi_out_enable => xi_out_enable_forget_gate_vector,

      h_in_enable => h_in_enable_forget_gate_vector,

      h_out_enable => h_out_enable_forget_gate_vector,

      F_OUT_ENABLE => f_out_enable_forget_gate_vector,

      -- DATA
      size_x_in => size_x_in_forget_gate_vector,
      size_w_in => size_w_in_forget_gate_vector,
      size_l_in => size_l_in_forget_gate_vector,
      size_r_in => size_r_in_forget_gate_vector,
      size_s_in => size_s_in_forget_gate_vector,
      size_m_in => size_m_in_forget_gate_vector,

      w_in => w_in_forget_gate_vector,
      x_in => x_in_forget_gate_vector,

      k_in => k_in_forget_gate_vector,
      r_in => r_in_forget_gate_vector,

      d_in   => d_in_forget_gate_vector,
      rho_in => rho_in_forget_gate_vector,

      u_in => u_in_forget_gate_vector,
      h_in => h_in_forget_gate_vector,

      v_in  => v_in_forget_gate_vector,
      xi_in => xi_in_forget_gate_vector,

      b_in => b_in_forget_gate_vector,

      F_OUT => f_out_forget_gate_vector
    );

  -- STATE GATE VECTOR
  u_state_gate_vector : accelerator_state_gate_vector
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_state_gate_vector,
      ready => ready_state_gate_vector,

      I_IN_ENABLE => i_in_enable_state_gate_vector,
      F_IN_ENABLE => f_in_enable_state_gate_vector,
      A_IN_ENABLE => a_in_enable_state_gate_vector,

      I_OUT_ENABLE => i_out_enable_state_gate_vector,
      F_OUT_ENABLE => f_out_enable_state_gate_vector,
      A_OUT_ENABLE => a_out_enable_state_gate_vector,

      S_IN_ENABLE => s_in_enable_state_gate_vector,

      S_OUT_ENABLE => s_out_enable_state_gate_vector,

      -- DATA
      size_l_in => size_l_in_state_gate_vector,

      S_IN => s_in_state_gate_vector,
      I_IN => i_in_state_gate_vector,
      F_IN => f_in_state_gate_vector,
      A_IN => a_in_state_gate_vector,

      S_OUT => s_out_state_gate_vector
    );

  -- HIDDEN GATE VECTOR
  u_hidden_gate_vector : accelerator_hidden_gate_vector
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_hidden_gate_vector,
      ready => ready_hidden_gate_vector,

      S_IN_ENABLE => s_in_enable_hidden_gate_vector,
      O_IN_ENABLE => o_in_enable_hidden_gate_vector,

      S_OUT_ENABLE => s_out_enable_hidden_gate_vector,
      O_OUT_ENABLE => o_out_enable_hidden_gate_vector,

      h_out_enable => h_out_enable_hidden_gate_vector,

      -- DATA
      size_l_in => size_l_in_hidden_gate_vector,

      S_IN => s_in_hidden_gate_vector,
      O_IN => o_in_hidden_gate_vector,

      h_out => h_out_hidden_gate_vector
    );

end architecture accelerator_controller_architecture;
