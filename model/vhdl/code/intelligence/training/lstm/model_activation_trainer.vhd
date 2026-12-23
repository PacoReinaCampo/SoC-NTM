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
  use work.model_arithmetic_vhdl_pkg.all;
  use work.model_math_vhdl_pkg.all;
  use work.model_lstm_controller_vhdl_pkg.all;

-- Control the activation trainer operation through the START and READY handshake.

entity model_activation_trainer is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the activation trainer.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the activation trainer.
    start : in    std_logic;
    ready : out   std_logic;

    x_in_t_enable : in    std_logic; -- for t in 0 to X-1
    x_in_x_enable : in    std_logic; -- for x in 0 to X-1

    x_out_t_enable : out   std_logic; -- for t in 0 to X-1
    x_out_x_enable : out   std_logic; -- for x in 0 to X-1

    r_in_t_enable : in    std_logic; -- for t in 0 to T-1
    r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    r_in_k_enable : in    std_logic; -- for k in 0 to W-1

    r_out_t_enable : out   std_logic; -- for t in 0 to T-1
    r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    r_out_k_enable : out   std_logic; -- for k in 0 to W-1

    rho_in_t_enable : in    std_logic; -- for t in 0 to T-1
    rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

    rho_out_t_enable : out   std_logic; -- for t in 0 to T-1
    rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

    xi_in_t_enable : in    std_logic; -- for t in 0 to T-1
    xi_in_s_enable : in    std_logic; -- for s in 0 to S-1

    xi_out_t_enable : out   std_logic; -- for t in 0 to T-1
    xi_out_s_enable : out   std_logic; -- for s in 0 to S-1

    h_in_t_enable : in    std_logic; -- for t in 0 to T-1
    h_in_l_enable : in    std_logic; -- for l in 0 to L-1

    h_out_t_enable : out   std_logic; -- for t in 0 to T-1
    h_out_l_enable : out   std_logic; -- for l in 0 to L-1

    a_in_t_enable : in    std_logic; -- for t in 0 to T-1
    a_in_l_enable : in    std_logic; -- for l in 0 to L-1

    a_out_t_enable : out   std_logic; -- for t in 0 to T-1
    a_out_l_enable : out   std_logic; -- for l in 0 to L-1

    i_in_t_enable : in    std_logic; -- for t in 0 to T-1
    i_in_l_enable : in    std_logic; -- for l in 0 to L-1

    i_out_t_enable : out   std_logic; -- for t in 0 to T-1
    i_out_l_enable : out   std_logic; -- for l in 0 to L-1

    s_in_t_enable : in    std_logic; -- for t in 0 to T-1
    s_in_l_enable : in    std_logic; -- for l in 0 to L-1

    s_out_t_enable : out   std_logic; -- for t in 0 to T-1
    s_out_l_enable : out   std_logic; -- for l in 0 to L-1

    w_out_l_enable : out   std_logic; -- for l in 0 to L-1
    w_out_x_enable : out   std_logic; -- for x in 0 to X-1

    k_out_l_enable : out   std_logic; -- for l in 0 to L-1
    k_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    k_out_k_enable : out   std_logic; -- for k in 0 to W-1

    d_out_l_enable : out   std_logic; -- for l in 0 to L-1
    d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    d_out_m_enable : out   std_logic; -- for s in 0 to M-1

    u_out_l_enable : out   std_logic; -- for l in 0 to L-1
    u_out_p_enable : out   std_logic; -- for p in 0 to L-1

    v_out_l_enable : out   std_logic; -- for l in 0 to L-1
    v_out_s_enable : out   std_logic; -- for s in 0 to S-1

    b_out_l_enable : out   std_logic; -- for l in 0 to L-1

    -- DATA
    -- Dimension limits for the activation trainer.
    size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the X channel.
    x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Input data for the A channel.
    a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the W channel.
    w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    v_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_activation_trainer;

-- Internal datapath and control for the activation trainer.

architecture model_activation_trainer_architecture of model_activation_trainer is

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type controller_x_in_fsm_t is (
    STATE_STARTER_X_IN, -- STEP 0
    STATE_INPUT_X_IN_T, -- STEP 1
    STATE_INPUT_X_IN_X, -- STEP 2
    STATE_CLEAN_X_IN_T, -- STEP 3
    STATE_CLEAN_X_IN_X  -- STEP 4
  );

  -- Legal phases of the controller r in sequence.

  type controller_r_in_fsm_t is (
    STATE_STARTER_R_IN, -- STEP 0
    STATE_INPUT_R_IN_T, -- STEP 1
    STATE_INPUT_R_IN_I, -- STEP 2
    STATE_INPUT_R_IN_K, -- STEP 3
    STATE_CLEAN_R_IN_T, -- STEP 4
    STATE_CLEAN_R_IN_I, -- STEP 5
    STATE_CLEAN_R_IN_K  -- STEP 6
  );

  -- Legal phases of the controller rho in sequence.

  type controller_rho_in_fsm_t is (
    STATE_STARTER_RHO_IN, -- STEP 0
    STATE_INPUT_RHO_IN_T, -- STEP 1
    STATE_INPUT_RHO_IN_I, -- STEP 2
    STATE_INPUT_RHO_IN_M, -- STEP 3
    STATE_CLEAN_RHO_IN_T, -- STEP 4
    STATE_CLEAN_RHO_IN_I, -- STEP 5
    STATE_CLEAN_RHO_IN_M  -- STEP 6
  );

  -- Legal phases of the controller xi in sequence.

  type controller_xi_in_fsm_t is (
    STATE_STARTER_XI_IN, -- STEP 0
    STATE_INPUT_XI_IN_T, -- STEP 1
    STATE_INPUT_XI_IN_S, -- STEP 2
    STATE_CLEAN_XI_IN_T, -- STEP 3
    STATE_CLEAN_XI_IN_S  -- STEP 4
  );

  -- Legal phases of the controller h in sequence.

  type controller_h_in_fsm_t is (
    STATE_STARTER_H_IN, -- STEP 0
    STATE_INPUT_H_IN_T, -- STEP 1
    STATE_INPUT_H_IN_L, -- STEP 2
    STATE_CLEAN_H_IN_T, -- STEP 3
    STATE_CLEAN_H_IN_L  -- STEP 4
  );

  -- Legal phases of the controller a in sequence.

  type controller_a_in_fsm_t is (
    STATE_STARTER_A_IN, -- STEP 0
    STATE_INPUT_A_IN_T, -- STEP 1
    STATE_INPUT_A_IN_L, -- STEP 2
    STATE_CLEAN_A_IN_T, -- STEP 3
    STATE_CLEAN_A_IN_L  -- STEP 4
  );

  -- Legal phases of the controller i in sequence.

  type controller_i_in_fsm_t is (
    STATE_STARTER_I_IN, -- STEP 0
    STATE_INPUT_I_IN_T, -- STEP 1
    STATE_INPUT_I_IN_L, -- STEP 2
    STATE_CLEAN_I_IN_T, -- STEP 3
    STATE_CLEAN_I_IN_L  -- STEP 4
  );

  -- Legal phases of the controller s in sequence.

  type controller_s_in_fsm_t is (
    STATE_STARTER_S_IN, -- STEP 0
    STATE_INPUT_S_IN_T, -- STEP 1
    STATE_INPUT_S_IN_L, -- STEP 2
    STATE_CLEAN_S_IN_T, -- STEP 3
    STATE_CLEAN_S_IN_L  -- STEP 4
  );

  -- Legal phases of the controller k output sequence.

  type controller_k_out_fsm_t is (
    STATE_STARTER_K_OUT,  -- STEP 0
    STATE_CLEAN_K_OUT_L,  -- STEP 1
    STATE_CLEAN_K_OUT_I,  -- STEP 2
    STATE_CLEAN_K_OUT_K,  -- STEP 3
    STATE_OUTPUT_K_OUT_L, -- STEP 4
    STATE_OUTPUT_K_OUT_I, -- STEP 5
    STATE_OUTPUT_K_OUT_K  -- STEP 6
  );

  -- Legal phases of the controller d output sequence.

  type controller_d_out_fsm_t is (
    STATE_STARTER_D_OUT,  -- STEP 0
    STATE_CLEAN_D_OUT_L,  -- STEP 1
    STATE_CLEAN_D_OUT_I,  -- STEP 2
    STATE_CLEAN_D_OUT_M,  -- STEP 3
    STATE_OUTPUT_D_OUT_L, -- STEP 4
    STATE_OUTPUT_D_OUT_I, -- STEP 5
    STATE_OUTPUT_D_OUT_M  -- STEP 6
  );

  -- Legal phases of the controller w output sequence.

  type controller_w_out_fsm_t is (
    STATE_STARTER_W_OUT,  -- STEP 0
    STATE_CLEAN_W_OUT_L,  -- STEP 1
    STATE_CLEAN_W_OUT_X,  -- STEP 2
    STATE_OUTPUT_W_OUT_L, -- STEP 3
    STATE_OUTPUT_W_OUT_X  -- STEP 4
  );

  -- Legal phases of the controller v output sequence.

  type controller_v_out_fsm_t is (
    STATE_STARTER_V_OUT,  -- STEP 0
    STATE_CLEAN_V_OUT_L,  -- STEP 1
    STATE_CLEAN_V_OUT_S,  -- STEP 2
    STATE_OUTPUT_V_OUT_L, -- STEP 3
    STATE_OUTPUT_V_OUT_S  -- STEP 4
  );

  -- Legal phases of the controller u output sequence.

  type controller_u_out_fsm_t is (
    STATE_STARTER_U_OUT,  -- STEP 0
    STATE_CLEAN_U_OUT_L,  -- STEP 1
    STATE_CLEAN_U_OUT_P,  -- STEP 2
    STATE_OUTPUT_U_OUT_L, -- STEP 3
    STATE_OUTPUT_U_OUT_P  -- STEP 4
  );

  -- Legal phases of the controller b output sequence.

  type controller_b_out_fsm_t is (
    STATE_STARTER_B_OUT,  -- STEP 0
    STATE_CLEAN_B_OUT_T,  -- STEP 1
    STATE_CLEAN_B_OUT_L,  -- STEP 2
    STATE_OUTPUT_B_OUT_T, -- STEP 3
    STATE_OUTPUT_B_OUT_L  -- STEP 4
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal controller_x_in_fsm_int   : controller_x_in_fsm_t;
  signal controller_r_in_fsm_int   : controller_r_in_fsm_t;
  signal controller_rho_in_fsm_int : controller_rho_in_fsm_t;
  signal controller_xi_in_fsm_int  : controller_xi_in_fsm_t;
  signal controller_h_in_fsm_int   : controller_h_in_fsm_t;

  -- Current phase of the controller a in.
  signal controller_a_in_fsm_int : controller_a_in_fsm_t;
  signal controller_i_in_fsm_int : controller_i_in_fsm_t;
  signal controller_s_in_fsm_int : controller_s_in_fsm_t;

  -- Current phase of the controller w output.
  signal controller_w_out_fsm_int : controller_w_out_fsm_t;
  signal controller_k_out_fsm_int : controller_k_out_fsm_t;
  signal controller_d_out_fsm_int : controller_d_out_fsm_t;
  signal controller_u_out_fsm_int : controller_u_out_fsm_t;
  signal controller_v_out_fsm_int : controller_v_out_fsm_t;
  signal controller_b_out_fsm_int : controller_b_out_fsm_t;

  -- Buffer
  -- Working values for matrix x input internal.
  signal matrix_x_in_int   : matrix_buffer_t;
  signal tensor_r_in_int   : tensor_buffer_t;
  signal tensor_rho_in_int : tensor_buffer_t;
  signal matrix_xi_in_int  : matrix_buffer_t;
  signal matrix_h_in_int   : matrix_buffer_t;

  -- Working values for matrix a input internal.
  signal matrix_a_in_int : matrix_buffer_t;
  signal matrix_i_in_int : matrix_buffer_t;
  signal matrix_s_in_int : matrix_buffer_t;

  -- Working values for matrix w output internal.
  signal matrix_w_out_int : matrix_buffer_t;
  signal tensor_k_out_int : tensor_buffer_t;
  signal tensor_d_out_int : tensor_buffer_t;
  signal matrix_u_out_int : matrix_buffer_t;
  signal matrix_v_out_int : matrix_buffer_t;
  signal vector_b_out_int : vector_buffer_t;

  -- Control Internal
  signal index_t_x_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_x_x_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for t r input loop.
  signal index_t_r_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_i_r_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_r_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for t rho input loop.
  signal index_t_rho_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_i_rho_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_m_rho_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for t xi input loop.
  signal index_t_xi_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_s_xi_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for t h input loop.
  signal index_t_h_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_l_h_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for t a input loop.
  signal index_t_a_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_l_a_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for t i input loop.
  signal index_t_i_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_l_i_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for t s input loop.
  signal index_t_s_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_l_s_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l w output loop.
  signal index_l_w_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_x_w_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l k output loop.
  signal index_l_k_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_i_k_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_k_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l d output loop.
  signal index_l_d_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_i_d_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_m_d_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l u output loop.
  signal index_l_u_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_p_u_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l v output loop.
  signal index_l_v_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_s_v_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for l b output loop.
  signal index_l_b_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Enable transfers on the data x in path.
  signal data_x_in_enable_int   : std_logic;
  signal data_r_in_enable_int   : std_logic;
  signal data_rho_in_enable_int : std_logic;
  signal data_xi_in_enable_int  : std_logic;
  signal data_h_in_enable_int   : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_enable_int : std_logic;
  signal data_i_in_enable_int : std_logic;
  signal data_s_in_enable_int : std_logic;

  -- Working values for ready w output driver.
  signal ready_w_out_driver : std_logic;
  signal ready_k_out_driver : std_logic;
  signal ready_d_out_driver : std_logic;
  signal ready_u_out_driver : std_logic;
  signal ready_v_out_driver : std_logic;
  signal ready_b_out_driver : std_logic;

begin

  ready <= ready_w_out_driver and ready_k_out_driver and ready_d_out_driver and ready_u_out_driver and ready_v_out_driver and ready_b_out_driver;

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- CONTROL
  -- Sequence the x input state machine.
  p_x_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      x_out_t_enable <= '0';
      x_out_x_enable <= '0';

      -- Control Internal
      index_t_x_in_loop <= ZERO_CONTROL;
      index_x_x_in_loop <= ZERO_CONTROL;

      data_x_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_x_in_fsm_int is

        when STATE_STARTER_X_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            x_out_t_enable <= '1';
            x_out_x_enable <= '1';

            -- Control Internal
            index_t_x_in_loop <= ZERO_CONTROL;
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= '0';

            -- FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_T;
          else
            -- Control Outputs
            x_out_t_enable <= '0';
            x_out_x_enable <= '0';
          end if;

        when STATE_INPUT_X_IN_T => -- STEP 1

          if ((x_in_t_enable = '1') and (x_in_x_enable = '1')) then
            -- Data Inputs
            matrix_x_in_int(to_integer(unsigned(index_t_x_in_loop)), to_integer(unsigned(index_x_x_in_loop))) <= x_in;

            -- FSM Control
            controller_x_in_fsm_int <= STATE_CLEAN_X_IN_X;
          end if;

          -- Control Outputs
          x_out_t_enable <= '0';
          x_out_x_enable <= '0';

        when STATE_INPUT_X_IN_X => -- STEP 2

          if (x_in_x_enable = '1') then
            -- Data Inputs
            matrix_x_in_int(to_integer(unsigned(index_t_x_in_loop)), to_integer(unsigned(index_x_x_in_loop))) <= x_in;

            -- FSM Control
            if (unsigned(index_x_x_in_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_T;
            else
              controller_x_in_fsm_int <= STATE_CLEAN_X_IN_X;
            end if;
          end if;

          -- Control Outputs
          x_out_x_enable <= '0';

        when STATE_CLEAN_X_IN_T => -- STEP 3

          if ((unsigned(index_t_x_in_loop) = unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_x_in_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            x_out_t_enable <= '1';
            x_out_x_enable <= '1';

            -- Control Internal
            index_t_x_in_loop <= ZERO_CONTROL;
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= '1';

            -- FSM Control
            controller_x_in_fsm_int <= STATE_STARTER_X_IN;
          elsif ((unsigned(index_t_x_in_loop) < unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_x_in_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            x_out_t_enable <= '1';
            x_out_x_enable <= '1';

            -- Control Internal
            index_t_x_in_loop <= std_logic_vector(unsigned(index_t_x_in_loop) + unsigned(ONE_CONTROL));
            index_x_x_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_T;
          end if;

        when STATE_CLEAN_X_IN_X => -- STEP 4

          if (unsigned(index_x_x_in_loop) < unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            x_out_x_enable <= '1';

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
      r_out_t_enable <= '0';
      r_out_i_enable <= '0';
      r_out_k_enable <= '0';

      -- Control Internal
      index_t_r_in_loop <= ZERO_CONTROL;
      index_i_r_in_loop <= ZERO_CONTROL;
      index_k_r_in_loop <= ZERO_CONTROL;

      data_r_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_r_in_fsm_int is

        when STATE_STARTER_R_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            r_out_t_enable <= '1';
            r_out_i_enable <= '1';
            r_out_k_enable <= '1';

            -- Control Internal
            index_t_r_in_loop <= ZERO_CONTROL;
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= '0';

            -- FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_T;
          else
            -- Control Outputs
            r_out_t_enable <= '0';
            r_out_i_enable <= '0';
            r_out_k_enable <= '0';
          end if;

        when STATE_INPUT_R_IN_T | STATE_INPUT_R_IN_I | STATE_INPUT_R_IN_K =>

          if ((r_in_t_enable = '1' or controller_r_in_fsm_int = STATE_INPUT_R_IN_I or controller_r_in_fsm_int = STATE_INPUT_R_IN_K) and
              (r_in_i_enable = '1' or controller_r_in_fsm_int = STATE_INPUT_R_IN_K) and
              (r_in_k_enable = '1')) then
            -- Data Inputs
            tensor_r_in_int(to_integer(unsigned(index_t_r_in_loop)), to_integer(unsigned(index_i_r_in_loop)), to_integer(unsigned(index_k_r_in_loop))) <= r_in;

            -- FSM Control
            if ((unsigned(index_i_r_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_r_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_T;
            elsif (unsigned(index_k_r_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_I;
            else
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_K;
            end if;
          end if;

          -- Control Outputs
          r_out_t_enable <= '0';
          r_out_i_enable <= '0';
          r_out_k_enable <= '0';

        when STATE_CLEAN_R_IN_T => -- STEP 3

          if ((unsigned(index_t_r_in_loop) = unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_i_r_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_r_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            r_out_t_enable <= '1';
            r_out_i_enable <= '1';
            r_out_k_enable <= '1';

            -- Control Internal
            index_t_r_in_loop <= ZERO_CONTROL;
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= '1';

            -- FSM Control
            controller_r_in_fsm_int <= STATE_STARTER_R_IN;
          elsif ((unsigned(index_t_r_in_loop) < unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_i_r_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_r_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            r_out_t_enable <= '1';
            r_out_i_enable <= '1';
            r_out_k_enable <= '1';

            -- Control Internal
            index_t_r_in_loop <= std_logic_vector(unsigned(index_t_r_in_loop) + unsigned(ONE_CONTROL));
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_T;
          end if;

        when STATE_CLEAN_R_IN_I => -- STEP 3

          if ((unsigned(index_i_r_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_r_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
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
      rho_out_t_enable <= '0';
      rho_out_i_enable <= '0';
      rho_out_m_enable <= '0';

      -- Control Internal
      index_t_rho_in_loop <= ZERO_CONTROL;
      index_i_rho_in_loop <= ZERO_CONTROL;
      index_m_rho_in_loop <= ZERO_CONTROL;

      data_rho_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_rho_in_fsm_int is

        when STATE_STARTER_RHO_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            rho_out_t_enable <= '1';
            rho_out_i_enable <= '1';
            rho_out_m_enable <= '1';

            -- Control Internal
            index_t_rho_in_loop <= ZERO_CONTROL;
            index_i_rho_in_loop <= ZERO_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            data_rho_in_enable_int <= '0';

            -- FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_T;
          else
            -- Control Outputs
            rho_out_t_enable <= '0';
            rho_out_i_enable <= '0';
            rho_out_m_enable <= '0';
          end if;

        when STATE_INPUT_RHO_IN_T | STATE_INPUT_RHO_IN_I | STATE_INPUT_RHO_IN_M =>

          if ((rho_in_t_enable = '1' or controller_rho_in_fsm_int = STATE_INPUT_RHO_IN_I or controller_rho_in_fsm_int = STATE_INPUT_RHO_IN_M) and
              (rho_in_i_enable = '1' or controller_rho_in_fsm_int = STATE_INPUT_RHO_IN_M) and
              (rho_in_m_enable = '1')) then
            -- Data Inputs
            tensor_rho_in_int(to_integer(unsigned(index_t_rho_in_loop)), to_integer(unsigned(index_i_rho_in_loop)), to_integer(unsigned(index_m_rho_in_loop))) <= rho_in;

            -- FSM Control
            if ((unsigned(index_i_rho_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_rho_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_T;
            elsif (unsigned(index_m_rho_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL)) then
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_I;
            else
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_M;
            end if;
          end if;

          -- Control Outputs
          rho_out_t_enable <= '0';
          rho_out_i_enable <= '0';
          rho_out_m_enable <= '0';

        when STATE_CLEAN_RHO_IN_T => -- STEP 3

          if ((unsigned(index_t_rho_in_loop) = unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_i_rho_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_rho_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            rho_out_t_enable <= '1';
            rho_out_i_enable <= '1';
            rho_out_m_enable <= '1';

            -- Control Internal
            index_t_rho_in_loop <= ZERO_CONTROL;
            index_i_rho_in_loop <= ZERO_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            data_rho_in_enable_int <= '1';

            -- FSM Control
            controller_rho_in_fsm_int <= STATE_STARTER_RHO_IN;
          elsif ((unsigned(index_t_rho_in_loop) < unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_i_rho_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_rho_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            rho_out_t_enable <= '1';
            rho_out_i_enable <= '1';
            rho_out_m_enable <= '1';

            -- Control Internal
            index_t_rho_in_loop <= std_logic_vector(unsigned(index_t_rho_in_loop) + unsigned(ONE_CONTROL));
            index_i_rho_in_loop <= ZERO_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_T;
          end if;

        when STATE_CLEAN_RHO_IN_I => -- STEP 3

          if ((unsigned(index_i_rho_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_rho_in_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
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
      xi_out_t_enable <= '0';
      xi_out_s_enable <= '0';

      -- Control Internal
      index_t_xi_in_loop <= ZERO_CONTROL;
      index_s_xi_in_loop <= ZERO_CONTROL;

      data_xi_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_xi_in_fsm_int is

        when STATE_STARTER_XI_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            xi_out_t_enable <= '1';
            xi_out_s_enable <= '1';

            -- Control Internal
            index_t_xi_in_loop <= ZERO_CONTROL;
            index_s_xi_in_loop <= ZERO_CONTROL;

            data_xi_in_enable_int <= '0';

            -- FSM Control
            controller_xi_in_fsm_int <= STATE_INPUT_XI_IN_T;
          else
            -- Control Outputs
            xi_out_t_enable <= '0';
            xi_out_s_enable <= '0';
          end if;

        when STATE_INPUT_XI_IN_T => -- STEP 1

          if ((xi_in_t_enable = '1') and (xi_in_s_enable = '1')) then
            -- Data Inputs
            matrix_xi_in_int(to_integer(unsigned(index_t_xi_in_loop)), to_integer(unsigned(index_s_xi_in_loop))) <= xi_in;

            -- FSM Control
            controller_xi_in_fsm_int <= STATE_CLEAN_XI_IN_S;
          end if;

          -- Control Outputs
          xi_out_t_enable <= '0';
          xi_out_s_enable <= '0';

        when STATE_INPUT_XI_IN_S => -- STEP 2

          if (xi_in_s_enable = '1') then
            -- Data Inputs
            matrix_xi_in_int(to_integer(unsigned(index_t_xi_in_loop)), to_integer(unsigned(index_s_xi_in_loop))) <= xi_in;

            -- FSM Control
            if (unsigned(index_s_xi_in_loop) = unsigned(size_s_in) - unsigned(ONE_CONTROL)) then
              controller_xi_in_fsm_int <= STATE_CLEAN_XI_IN_T;
            else
              controller_xi_in_fsm_int <= STATE_CLEAN_XI_IN_S;
            end if;
          end if;

          -- Control Outputs
          xi_out_s_enable <= '0';

        when STATE_CLEAN_XI_IN_T => -- STEP 3

          if ((unsigned(index_t_xi_in_loop) = unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_s_xi_in_loop) = unsigned(size_s_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            xi_out_t_enable <= '1';
            xi_out_s_enable <= '1';

            -- Control Internal
            index_t_xi_in_loop <= ZERO_CONTROL;
            index_s_xi_in_loop <= ZERO_CONTROL;

            data_xi_in_enable_int <= '1';

            -- FSM Control
            controller_xi_in_fsm_int <= STATE_STARTER_XI_IN;
          elsif ((unsigned(index_t_xi_in_loop) < unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_s_xi_in_loop) = unsigned(size_s_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            xi_out_t_enable <= '1';
            xi_out_s_enable <= '1';

            -- Control Internal
            index_t_xi_in_loop <= std_logic_vector(unsigned(index_t_xi_in_loop) + unsigned(ONE_CONTROL));
            index_s_xi_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_xi_in_fsm_int <= STATE_INPUT_XI_IN_T;
          end if;

        when STATE_CLEAN_XI_IN_S => -- STEP 4

          if (unsigned(index_s_xi_in_loop) < unsigned(size_s_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            xi_out_s_enable <= '1';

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
      h_out_t_enable <= '0';
      h_out_l_enable <= '0';

      -- Control Internal
      index_t_h_in_loop <= ZERO_CONTROL;
      index_l_h_in_loop <= ZERO_CONTROL;

      data_h_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_h_in_fsm_int is

        when STATE_STARTER_H_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            h_out_t_enable <= '1';
            h_out_l_enable <= '1';

            -- Control Internal
            index_t_h_in_loop <= ZERO_CONTROL;
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= '0';

            -- FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_T;
          else
            -- Control Outputs
            h_out_t_enable <= '0';
            h_out_l_enable <= '0';
          end if;

        when STATE_INPUT_H_IN_T => -- STEP 1

          if ((h_in_t_enable = '1') and (h_in_l_enable = '1')) then
            -- Data Inputs
            matrix_h_in_int(to_integer(unsigned(index_t_h_in_loop)), to_integer(unsigned(index_l_h_in_loop))) <= h_in;

            -- FSM Control
            controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
          end if;

          -- Control Outputs
          h_out_t_enable <= '0';
          h_out_l_enable <= '0';

        when STATE_INPUT_H_IN_L => -- STEP 2

          if (h_in_l_enable = '1') then
            -- Data Inputs
            matrix_h_in_int(to_integer(unsigned(index_t_h_in_loop)), to_integer(unsigned(index_l_h_in_loop))) <= h_in;

            -- FSM Control
            if (unsigned(index_l_h_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              controller_h_in_fsm_int <= STATE_CLEAN_H_IN_T;
            else
              controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
            end if;
          end if;

          -- Control Outputs
          h_out_l_enable <= '0';

        when STATE_CLEAN_H_IN_T => -- STEP 3

          if ((unsigned(index_t_h_in_loop) = unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_h_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            h_out_t_enable <= '1';
            h_out_l_enable <= '1';

            -- Control Internal
            index_t_h_in_loop <= ZERO_CONTROL;
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= '1';

            -- FSM Control
            controller_h_in_fsm_int <= STATE_STARTER_H_IN;
          elsif ((unsigned(index_t_h_in_loop) < unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_h_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            h_out_t_enable <= '1';
            h_out_l_enable <= '1';

            -- Control Internal
            index_t_h_in_loop <= std_logic_vector(unsigned(index_t_h_in_loop) + unsigned(ONE_CONTROL));
            index_l_h_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_T;
          end if;

        when STATE_CLEAN_H_IN_L => -- STEP 4

          if (unsigned(index_l_h_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            h_out_l_enable <= '1';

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

  -- da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)
  p_a_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      a_out_t_enable <= '0';
      a_out_l_enable <= '0';

      -- Control Internal
      index_t_a_in_loop <= ZERO_CONTROL;
      index_l_a_in_loop <= ZERO_CONTROL;

      data_a_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_a_in_fsm_int is

        when STATE_STARTER_A_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            a_out_t_enable <= '1';
            a_out_l_enable <= '1';

            -- Control Internal
            index_t_a_in_loop <= ZERO_CONTROL;
            index_l_a_in_loop <= ZERO_CONTROL;

            data_a_in_enable_int <= '0';

            -- FSM Control
            controller_a_in_fsm_int <= STATE_INPUT_A_IN_T;
          else
            -- Control Outputs
            a_out_t_enable <= '0';
            a_out_l_enable <= '0';
          end if;

        when STATE_INPUT_A_IN_T => -- STEP 1

          if ((a_in_t_enable = '1') and (a_in_l_enable = '1')) then
            -- Data Inputs
            matrix_a_in_int(to_integer(unsigned(index_t_a_in_loop)), to_integer(unsigned(index_l_a_in_loop))) <= a_in;

            -- FSM Control
            controller_a_in_fsm_int <= STATE_CLEAN_A_IN_L;
          end if;

          -- Control Outputs
          a_out_t_enable <= '0';
          a_out_l_enable <= '0';

        when STATE_INPUT_A_IN_L => -- STEP 2

          if (a_in_l_enable = '1') then
            -- Data Inputs
            matrix_a_in_int(to_integer(unsigned(index_t_a_in_loop)), to_integer(unsigned(index_l_a_in_loop))) <= a_in;

            -- FSM Control
            if (unsigned(index_l_a_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              controller_a_in_fsm_int <= STATE_CLEAN_A_IN_T;
            else
              controller_a_in_fsm_int <= STATE_CLEAN_A_IN_L;
            end if;
          end if;

          -- Control Outputs
          a_out_l_enable <= '0';

        when STATE_CLEAN_A_IN_T => -- STEP 3

          if ((unsigned(index_t_a_in_loop) = unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_a_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            a_out_t_enable <= '1';
            a_out_l_enable <= '1';

            -- Control Internal
            index_t_a_in_loop <= ZERO_CONTROL;
            index_l_a_in_loop <= ZERO_CONTROL;

            data_a_in_enable_int <= '1';

            -- FSM Control
            controller_a_in_fsm_int <= STATE_STARTER_A_IN;
          elsif ((unsigned(index_t_a_in_loop) < unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_a_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            a_out_t_enable <= '1';
            a_out_l_enable <= '1';

            -- Control Internal
            index_t_a_in_loop <= std_logic_vector(unsigned(index_t_a_in_loop) + unsigned(ONE_CONTROL));
            index_l_a_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_a_in_fsm_int <= STATE_INPUT_A_IN_T;
          end if;

        when STATE_CLEAN_A_IN_L => -- STEP 4

          if (unsigned(index_l_a_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            a_out_l_enable <= '1';

            -- Control Internal
            index_l_a_in_loop <= std_logic_vector(unsigned(index_l_a_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_a_in_fsm_int <= STATE_INPUT_A_IN_L;
          end if;

        when others =>

          -- FSM Control
          controller_a_in_fsm_int <= STATE_STARTER_A_IN;

      end case;

    end if;

  end process p_a_in_fsm;

  -- Sequence the i input state machine.
  p_i_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      i_out_t_enable <= '0';
      i_out_l_enable <= '0';

      -- Control Internal
      index_t_i_in_loop <= ZERO_CONTROL;
      index_l_i_in_loop <= ZERO_CONTROL;

      data_i_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_i_in_fsm_int is

        when STATE_STARTER_I_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            i_out_t_enable <= '1';
            i_out_l_enable <= '1';

            -- Control Internal
            index_t_i_in_loop <= ZERO_CONTROL;
            index_l_i_in_loop <= ZERO_CONTROL;

            data_i_in_enable_int <= '0';

            -- FSM Control
            controller_i_in_fsm_int <= STATE_INPUT_I_IN_T;
          else
            -- Control Outputs
            i_out_t_enable <= '0';
            i_out_l_enable <= '0';
          end if;

        when STATE_INPUT_I_IN_T => -- STEP 1

          if ((i_in_t_enable = '1') and (i_in_l_enable = '1')) then
            -- Data Inputs
            matrix_i_in_int(to_integer(unsigned(index_t_i_in_loop)), to_integer(unsigned(index_l_i_in_loop))) <= i_in;

            -- FSM Control
            controller_i_in_fsm_int <= STATE_CLEAN_I_IN_L;
          end if;

          -- Control Outputs
          i_out_t_enable <= '0';
          i_out_l_enable <= '0';

        when STATE_INPUT_I_IN_L => -- STEP 2

          if (i_in_l_enable = '1') then
            -- Data Inputs
            matrix_i_in_int(to_integer(unsigned(index_t_i_in_loop)), to_integer(unsigned(index_l_i_in_loop))) <= i_in;

            -- FSM Control
            if (unsigned(index_l_i_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              controller_i_in_fsm_int <= STATE_CLEAN_I_IN_T;
            else
              controller_i_in_fsm_int <= STATE_CLEAN_I_IN_L;
            end if;
          end if;

          -- Control Outputs
          i_out_l_enable <= '0';

        when STATE_CLEAN_I_IN_T => -- STEP 3

          if ((unsigned(index_t_i_in_loop) = unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_i_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            i_out_t_enable <= '1';
            i_out_l_enable <= '1';

            -- Control Internal
            index_t_i_in_loop <= ZERO_CONTROL;
            index_l_i_in_loop <= ZERO_CONTROL;

            data_i_in_enable_int <= '1';

            -- FSM Control
            controller_i_in_fsm_int <= STATE_STARTER_I_IN;
          elsif ((unsigned(index_t_i_in_loop) < unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_i_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            i_out_t_enable <= '1';
            i_out_l_enable <= '1';

            -- Control Internal
            index_t_i_in_loop <= std_logic_vector(unsigned(index_t_i_in_loop) + unsigned(ONE_CONTROL));
            index_l_i_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_i_in_fsm_int <= STATE_INPUT_I_IN_T;
          end if;

        when STATE_CLEAN_I_IN_L => -- STEP 4

          if (unsigned(index_l_i_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            i_out_l_enable <= '1';

            -- Control Internal
            index_l_i_in_loop <= std_logic_vector(unsigned(index_l_i_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_i_in_fsm_int <= STATE_INPUT_I_IN_L;
          end if;

        when others =>

          -- FSM Control
          controller_i_in_fsm_int <= STATE_STARTER_I_IN;

      end case;

    end if;

  end process p_i_in_fsm;

  -- Sequence the s input state machine.
  p_s_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      s_out_t_enable <= '0';
      s_out_l_enable <= '0';

      -- Control Internal
      index_t_s_in_loop <= ZERO_CONTROL;
      index_l_s_in_loop <= ZERO_CONTROL;

      data_s_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_s_in_fsm_int is

        when STATE_STARTER_S_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            s_out_t_enable <= '1';
            s_out_l_enable <= '1';

            -- Control Internal
            index_t_s_in_loop <= ZERO_CONTROL;
            index_l_s_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= '0';

            -- FSM Control
            controller_s_in_fsm_int <= STATE_INPUT_S_IN_T;
          else
            -- Control Outputs
            s_out_t_enable <= '0';
            s_out_l_enable <= '0';
          end if;

        when STATE_INPUT_S_IN_T => -- STEP 1

          if ((s_in_t_enable = '1') and (s_in_l_enable = '1')) then
            -- Data Inputs
            matrix_s_in_int(to_integer(unsigned(index_t_s_in_loop)), to_integer(unsigned(index_l_s_in_loop))) <= s_in;

            -- FSM Control
            controller_s_in_fsm_int <= STATE_CLEAN_S_IN_L;
          end if;

          -- Control Outputs
          s_out_t_enable <= '0';
          s_out_l_enable <= '0';

        when STATE_INPUT_S_IN_L => -- STEP 2

          if (s_in_l_enable = '1') then
            -- Data Inputs
            matrix_s_in_int(to_integer(unsigned(index_t_s_in_loop)), to_integer(unsigned(index_l_s_in_loop))) <= s_in;

            -- FSM Control
            if (unsigned(index_l_s_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              controller_s_in_fsm_int <= STATE_CLEAN_S_IN_T;
            else
              controller_s_in_fsm_int <= STATE_CLEAN_S_IN_L;
            end if;
          end if;

          -- Control Outputs
          s_out_l_enable <= '0';

        when STATE_CLEAN_S_IN_T => -- STEP 3

          if ((unsigned(index_t_s_in_loop) = unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_s_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            s_out_t_enable <= '1';
            s_out_l_enable <= '1';

            -- Control Internal
            index_t_s_in_loop <= ZERO_CONTROL;
            index_l_s_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= '1';

            -- FSM Control
            controller_s_in_fsm_int <= STATE_STARTER_S_IN;
          elsif ((unsigned(index_t_s_in_loop) < unsigned(size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_l_s_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            s_out_t_enable <= '1';
            s_out_l_enable <= '1';

            -- Control Internal
            index_t_s_in_loop <= std_logic_vector(unsigned(index_t_s_in_loop) + unsigned(ONE_CONTROL));
            index_l_s_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_s_in_fsm_int <= STATE_INPUT_S_IN_T;
          end if;

        when STATE_CLEAN_S_IN_L => -- STEP 4

          if (unsigned(index_l_s_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            s_out_l_enable <= '1';

            -- Control Internal
            index_l_s_in_loop <= std_logic_vector(unsigned(index_l_s_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_s_in_fsm_int <= STATE_INPUT_S_IN_L;
          end if;

        when others =>

          -- FSM Control
          controller_s_in_fsm_int <= STATE_STARTER_S_IN;

      end case;

    end if;

  end process p_s_in_fsm;

  -- dW(l;x) = summation(do(t;l) · x(t;x))[t in 0 to T]
  p_w_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      w_out <= ZERO_DATA;

      -- Control Outputs
      ready_w_out_driver <= '0';

      w_out_l_enable <= '0';
      w_out_x_enable <= '0';

      -- Control Internal
      index_l_w_out_loop <= ZERO_CONTROL;
      index_x_w_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_w_out_fsm_int is

        when STATE_STARTER_W_OUT => -- STEP 0

          w_out_l_enable <= '0';
          w_out_x_enable <= '0';
          if (start = '1') then
            ready_w_out_driver <= '0';
          elsif (ready_w_out_driver = '0' and data_x_in_enable_int = '1' and data_h_in_enable_int = '1' and data_a_in_enable_int = '1' and data_i_in_enable_int = '1' and data_s_in_enable_int = '1') then
            -- Data Internal
            matrix_w_out_int <= function_model_lstm_activation_w_trainer (
                                                                          size_t_in      => size_t_in,
                                                                          size_x_in      => size_x_in,
                                                                          size_l_in      => size_l_in,

                                                                          vector_x_input => matrix_x_in_int,

                                                                          vector_a_input => matrix_a_in_int,
                                                                          vector_i_input => matrix_i_in_int,
                                                                          vector_s_input => matrix_s_in_int
                                                                        );

            -- Control Internal
            index_l_w_out_loop <= ZERO_CONTROL;
            index_x_w_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_L;
          end if;

        when STATE_CLEAN_W_OUT_L => -- STEP 1

          -- Control Outputs
          w_out_l_enable <= '0';
          w_out_x_enable <= '0';

          -- FSM Control
          controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_X;

        when STATE_CLEAN_W_OUT_X => -- STEP 2

          -- Control Outputs
          w_out_x_enable <= '0';

          -- FSM Control
          if (unsigned(index_x_w_out_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_L;
          else
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_X;
          end if;

        when STATE_OUTPUT_W_OUT_L => -- STEP 3

          if ((unsigned(index_l_w_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_w_out_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            w_out <= matrix_w_out_int(to_integer(unsigned(index_l_w_out_loop)), to_integer(unsigned(index_x_w_out_loop)));

            -- Control Outputs
            ready_w_out_driver <= '1';

            w_out_l_enable <= '1';
            w_out_x_enable <= '1';

            -- Control Internal
            index_l_w_out_loop <= ZERO_CONTROL;
            index_x_w_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_out_fsm_int <= STATE_STARTER_W_OUT;
          elsif ((unsigned(index_l_w_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_w_out_loop) = unsigned(size_x_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            w_out <= matrix_w_out_int(to_integer(unsigned(index_l_w_out_loop)), to_integer(unsigned(index_x_w_out_loop)));

            -- Control Outputs
            w_out_l_enable <= '1';
            w_out_x_enable <= '1';

            -- Control Internal
            index_l_w_out_loop <= std_logic_vector(unsigned(index_l_w_out_loop) + unsigned(ONE_CONTROL));
            index_x_w_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_L;
          end if;

        when STATE_OUTPUT_W_OUT_X => -- STEP 4

          if (unsigned(index_x_w_out_loop) < unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            w_out_x_enable <= '1';

            -- Control Internal
            index_x_w_out_loop <= std_logic_vector(unsigned(index_x_w_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_X;
          end if;

        when others =>

          -- FSM Control
          controller_w_out_fsm_int <= STATE_STARTER_W_OUT;

      end case;

    end if;

  end process p_w_out_fsm;

  -- dK(l;i;k) = summation(do(t;l) · r(t;i;k))[t in 0 to T-1]
  p_k_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      k_out <= ZERO_DATA;

      -- Control Outputs
      ready_k_out_driver <= '0';

      k_out_l_enable <= '0';
      k_out_i_enable <= '0';
      k_out_k_enable <= '0';

      -- Control Internal
      index_l_k_out_loop <= ZERO_CONTROL;
      index_i_k_out_loop <= ZERO_CONTROL;
      index_k_k_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_k_out_fsm_int is

        when STATE_STARTER_K_OUT => -- STEP 0

          k_out_l_enable <= '0';
          k_out_i_enable <= '0';
          k_out_k_enable <= '0';
          if (start = '1') then
            ready_k_out_driver <= '0';
          elsif (ready_k_out_driver = '0' and data_r_in_enable_int = '1' and data_h_in_enable_int = '1' and data_a_in_enable_int = '1' and data_i_in_enable_int = '1' and data_s_in_enable_int = '1') then
            -- Data Internal
            tensor_k_out_int <= function_model_lstm_activation_k_trainer (
                                                                          size_t_in      => size_t_in,
                                                                          size_w_in      => size_w_in,
                                                                          size_l_in      => size_l_in,
                                                                          size_r_in      => size_r_in,

                                                                          matrix_r_input => tensor_r_in_int,

                                                                          vector_a_input => matrix_a_in_int,
                                                                          vector_i_input => matrix_i_in_int,
                                                                          vector_s_input => matrix_s_in_int
                                                                        );

            -- Control Internal
            index_l_k_out_loop <= ZERO_CONTROL;
            index_i_k_out_loop <= ZERO_CONTROL;
            index_k_k_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_k_out_fsm_int <= STATE_CLEAN_K_OUT_L;
          end if;

        when STATE_CLEAN_K_OUT_L => -- STEP 1

          -- Control Outputs
          k_out_l_enable <= '0';
          k_out_i_enable <= '0';
          k_out_k_enable <= '0';

          -- FSM Control
          controller_k_out_fsm_int <= STATE_OUTPUT_K_OUT_K;

        when STATE_CLEAN_K_OUT_I => -- STEP 2

          -- Control Outputs
          k_out_i_enable <= '0';
          k_out_k_enable <= '0';

          -- FSM Control
          if (unsigned(index_k_k_out_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            controller_k_out_fsm_int <= STATE_OUTPUT_K_OUT_I;
          else
            controller_k_out_fsm_int <= STATE_OUTPUT_K_OUT_K;
          end if;

        when STATE_CLEAN_K_OUT_K => -- STEP 2

          -- Control Outputs
          k_out_k_enable <= '0';

          -- FSM Control
          if ((unsigned(index_i_k_out_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_out_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            controller_k_out_fsm_int <= STATE_OUTPUT_K_OUT_L;
          elsif (unsigned(index_k_k_out_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            controller_k_out_fsm_int <= STATE_OUTPUT_K_OUT_I;
          else
            controller_k_out_fsm_int <= STATE_OUTPUT_K_OUT_K;
          end if;

        when STATE_OUTPUT_K_OUT_L => -- STEP 3

          if ((unsigned(index_l_k_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_i_k_out_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_out_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            k_out <= tensor_k_out_int(to_integer(unsigned(index_l_k_out_loop)), to_integer(unsigned(index_i_k_out_loop)), to_integer(unsigned(index_k_k_out_loop)));

            -- Control Outputs
            ready_k_out_driver <= '1';

            k_out_l_enable <= '1';
            k_out_i_enable <= '1';
            k_out_k_enable <= '1';

            -- Control Internal
            index_l_k_out_loop <= ZERO_CONTROL;
            index_i_k_out_loop <= ZERO_CONTROL;
            index_k_k_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_k_out_fsm_int <= STATE_STARTER_K_OUT;
          elsif ((unsigned(index_l_k_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_i_k_out_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_out_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            k_out <= tensor_k_out_int(to_integer(unsigned(index_l_k_out_loop)), to_integer(unsigned(index_i_k_out_loop)), to_integer(unsigned(index_k_k_out_loop)));

            -- Control Outputs
            k_out_l_enable <= '1';
            k_out_i_enable <= '1';
            k_out_k_enable <= '1';

            -- Control Internal
            index_l_k_out_loop <= std_logic_vector(unsigned(index_l_k_out_loop) + unsigned(ONE_CONTROL));
            index_i_k_out_loop <= ZERO_CONTROL;
            index_k_k_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_k_out_fsm_int <= STATE_CLEAN_K_OUT_L;
          end if;

        when STATE_OUTPUT_K_OUT_I => -- STEP 3

          if ((unsigned(index_i_k_out_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_out_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            k_out <= tensor_k_out_int(to_integer(unsigned(index_l_k_out_loop)), to_integer(unsigned(index_i_k_out_loop)), to_integer(unsigned(index_k_k_out_loop)));

            -- Control Outputs
            k_out_i_enable <= '1';
            k_out_k_enable <= '1';

            -- Control Internal
            index_i_k_out_loop <= std_logic_vector(unsigned(index_i_k_out_loop) + unsigned(ONE_CONTROL));
            index_k_k_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_k_out_fsm_int <= STATE_CLEAN_K_OUT_I;
          end if;

        when STATE_OUTPUT_K_OUT_K => -- STEP 4

          if (unsigned(index_k_k_out_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            k_out <= tensor_k_out_int(to_integer(unsigned(index_l_k_out_loop)), to_integer(unsigned(index_i_k_out_loop)), to_integer(unsigned(index_k_k_out_loop)));

            -- Control Outputs
            k_out_k_enable <= '1';

            -- Control Internal
            index_k_k_out_loop <= std_logic_vector(unsigned(index_k_k_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_k_out_fsm_int <= STATE_CLEAN_K_OUT_K;
          end if;

        when others =>

          -- FSM Control
          controller_k_out_fsm_int <= STATE_STARTER_K_OUT;

      end case;

    end if;

  end process p_k_out_fsm;

  -- dD(l;i;m) = summation(do(t;l) · rho(t;i;m))[t in 0 to T-1]
  p_d_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      d_out <= ZERO_DATA;

      -- Control Outputs
      ready_d_out_driver <= '0';

      d_out_l_enable <= '0';
      d_out_i_enable <= '0';
      d_out_m_enable <= '0';

      -- Control Internal
      index_l_d_out_loop <= ZERO_CONTROL;
      index_i_d_out_loop <= ZERO_CONTROL;
      index_m_d_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_d_out_fsm_int is

        when STATE_STARTER_D_OUT => -- STEP 0

          d_out_l_enable <= '0';
          d_out_i_enable <= '0';
          d_out_m_enable <= '0';
          if (start = '1') then
            ready_d_out_driver <= '0';
          elsif (ready_d_out_driver = '0' and data_rho_in_enable_int = '1' and data_h_in_enable_int = '1' and data_a_in_enable_int = '1' and data_i_in_enable_int = '1' and data_s_in_enable_int = '1') then
            -- Data Internal
            tensor_d_out_int <= function_model_lstm_activation_d_trainer (
                                                                          size_t_in        => size_t_in,
                                                                          size_l_in        => size_l_in,
                                                                          size_r_in        => size_r_in,
                                                                          size_m_in        => size_m_in,

                                                                          matrix_rho_input => tensor_rho_in_int,

                                                                          vector_a_input   => matrix_a_in_int,
                                                                          vector_i_input   => matrix_i_in_int,
                                                                          vector_s_input   => matrix_s_in_int
                                                                        );

            -- Control Internal
            index_l_d_out_loop <= ZERO_CONTROL;
            index_i_d_out_loop <= ZERO_CONTROL;
            index_m_d_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_d_out_fsm_int <= STATE_CLEAN_D_OUT_L;
          end if;

        when STATE_CLEAN_D_OUT_L => -- STEP 1

          -- Control Outputs
          d_out_l_enable <= '0';
          d_out_i_enable <= '0';
          d_out_m_enable <= '0';

          -- FSM Control
          controller_d_out_fsm_int <= STATE_OUTPUT_D_OUT_M;

        when STATE_CLEAN_D_OUT_I => -- STEP 2

          -- Control Outputs
          d_out_i_enable <= '0';
          d_out_m_enable <= '0';

          -- FSM Control
          if (unsigned(index_m_d_out_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL)) then
            controller_d_out_fsm_int <= STATE_OUTPUT_D_OUT_I;
          else
            controller_d_out_fsm_int <= STATE_OUTPUT_D_OUT_M;
          end if;

        when STATE_CLEAN_D_OUT_M => -- STEP 2

          -- Control Outputs
          d_out_m_enable <= '0';

          -- FSM Control
          if ((unsigned(index_i_d_out_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_d_out_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
            controller_d_out_fsm_int <= STATE_OUTPUT_D_OUT_L;
          elsif (unsigned(index_m_d_out_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL)) then
            controller_d_out_fsm_int <= STATE_OUTPUT_D_OUT_I;
          else
            controller_d_out_fsm_int <= STATE_OUTPUT_D_OUT_M;
          end if;

        when STATE_OUTPUT_D_OUT_L => -- STEP 3

          if ((unsigned(index_l_d_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_i_d_out_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_d_out_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            d_out <= tensor_d_out_int(to_integer(unsigned(index_l_d_out_loop)), to_integer(unsigned(index_i_d_out_loop)), to_integer(unsigned(index_m_d_out_loop)));

            -- Control Outputs
            ready_d_out_driver <= '1';

            d_out_l_enable <= '1';
            d_out_i_enable <= '1';
            d_out_m_enable <= '1';

            -- Control Internal
            index_l_d_out_loop <= ZERO_CONTROL;
            index_i_d_out_loop <= ZERO_CONTROL;
            index_m_d_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_d_out_fsm_int <= STATE_STARTER_D_OUT;
          elsif ((unsigned(index_l_d_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_i_d_out_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_d_out_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            d_out <= tensor_d_out_int(to_integer(unsigned(index_l_d_out_loop)), to_integer(unsigned(index_i_d_out_loop)), to_integer(unsigned(index_m_d_out_loop)));

            -- Control Outputs
            d_out_l_enable <= '1';
            d_out_i_enable <= '1';
            d_out_m_enable <= '1';

            -- Control Internal
            index_l_d_out_loop <= std_logic_vector(unsigned(index_l_d_out_loop) + unsigned(ONE_CONTROL));
            index_i_d_out_loop <= ZERO_CONTROL;
            index_m_d_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_d_out_fsm_int <= STATE_CLEAN_D_OUT_L;
          end if;

        when STATE_OUTPUT_D_OUT_I => -- STEP 3

          if ((unsigned(index_i_d_out_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_m_d_out_loop) = unsigned(size_m_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            d_out <= tensor_d_out_int(to_integer(unsigned(index_l_d_out_loop)), to_integer(unsigned(index_i_d_out_loop)), to_integer(unsigned(index_m_d_out_loop)));

            -- Control Outputs
            d_out_i_enable <= '1';
            d_out_m_enable <= '1';

            -- Control Internal
            index_i_d_out_loop <= std_logic_vector(unsigned(index_i_d_out_loop) + unsigned(ONE_CONTROL));
            index_m_d_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_d_out_fsm_int <= STATE_CLEAN_D_OUT_I;
          end if;

        when STATE_OUTPUT_D_OUT_M => -- STEP 4

          if (unsigned(index_m_d_out_loop) < unsigned(size_m_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            d_out <= tensor_d_out_int(to_integer(unsigned(index_l_d_out_loop)), to_integer(unsigned(index_i_d_out_loop)), to_integer(unsigned(index_m_d_out_loop)));

            -- Control Outputs
            d_out_m_enable <= '1';

            -- Control Internal
            index_m_d_out_loop <= std_logic_vector(unsigned(index_m_d_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_d_out_fsm_int <= STATE_CLEAN_D_OUT_M;
          end if;

        when others =>

          -- FSM Control
          controller_d_out_fsm_int <= STATE_STARTER_D_OUT;

      end case;

    end if;

  end process p_d_out_fsm;

  -- dU(l;m) = summation(do(t+1;l) · h(t;m))[t in 0 to T-1]
  p_u_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      u_out <= ZERO_DATA;

      -- Control Outputs
      ready_u_out_driver <= '0';

      u_out_l_enable <= '0';
      u_out_p_enable <= '0';

      -- Control Internal
      index_l_u_out_loop <= ZERO_CONTROL;
      index_p_u_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_u_out_fsm_int is

        when STATE_STARTER_U_OUT => -- STEP 0

          u_out_l_enable <= '0';
          u_out_p_enable <= '0';
          if (start = '1') then
            ready_u_out_driver <= '0';
          elsif (ready_u_out_driver = '0' and data_h_in_enable_int = '1' and data_a_in_enable_int = '1' and data_i_in_enable_int = '1' and data_s_in_enable_int = '1') then
            -- Data Internal
            matrix_u_out_int <= function_model_lstm_activation_u_trainer (
                                                                          size_t_in      => size_t_in,
                                                                          size_l_in      => size_l_in,

                                                                          vector_h_input => matrix_h_in_int,

                                                                          vector_a_input => matrix_a_in_int,
                                                                          vector_i_input => matrix_i_in_int,
                                                                          vector_s_input => matrix_s_in_int
                                                                        );

            -- Control Internal
            index_l_u_out_loop <= ZERO_CONTROL;
            index_p_u_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_u_out_fsm_int <= STATE_CLEAN_U_OUT_L;
          end if;

        when STATE_CLEAN_U_OUT_L => -- STEP 1

          -- Control Outputs
          u_out_l_enable <= '0';
          u_out_p_enable <= '0';

          -- FSM Control
          controller_u_out_fsm_int <= STATE_OUTPUT_U_OUT_P;

        when STATE_CLEAN_U_OUT_P => -- STEP 2

          -- Control Outputs
          u_out_p_enable <= '0';

          -- FSM Control
          if (unsigned(index_p_u_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            controller_u_out_fsm_int <= STATE_OUTPUT_U_OUT_L;
          else
            controller_u_out_fsm_int <= STATE_OUTPUT_U_OUT_P;
          end if;

        when STATE_OUTPUT_U_OUT_L => -- STEP 3

          if ((unsigned(index_l_u_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_p_u_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            u_out <= matrix_u_out_int(to_integer(unsigned(index_l_u_out_loop)), to_integer(unsigned(index_p_u_out_loop)));

            -- Control Outputs
            ready_u_out_driver <= '1';

            u_out_l_enable <= '1';
            u_out_p_enable <= '1';

            -- Control Internal
            index_l_u_out_loop <= ZERO_CONTROL;
            index_p_u_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_u_out_fsm_int <= STATE_STARTER_U_OUT;
          elsif ((unsigned(index_l_u_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_p_u_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            u_out <= matrix_u_out_int(to_integer(unsigned(index_l_u_out_loop)), to_integer(unsigned(index_p_u_out_loop)));

            -- Control Outputs
            u_out_l_enable <= '1';
            u_out_p_enable <= '1';

            -- Control Internal
            index_l_u_out_loop <= std_logic_vector(unsigned(index_l_u_out_loop) + unsigned(ONE_CONTROL));
            index_p_u_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_u_out_fsm_int <= STATE_CLEAN_U_OUT_L;
          end if;

        when STATE_OUTPUT_U_OUT_P => -- STEP 4

          if (unsigned(index_p_u_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            u_out <= matrix_u_out_int(to_integer(unsigned(index_l_u_out_loop)), to_integer(unsigned(index_p_u_out_loop)));

            -- Control Outputs
            u_out_p_enable <= '1';

            -- Control Internal
            index_p_u_out_loop <= std_logic_vector(unsigned(index_p_u_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_u_out_fsm_int <= STATE_CLEAN_U_OUT_P;
          end if;

        when others =>

          -- FSM Control
          controller_u_out_fsm_int <= STATE_STARTER_U_OUT;

      end case;

    end if;

  end process p_u_out_fsm;

  -- dV(l;s) = summation(do(t;l) · xi(t;s))[t in 0 to T]
  p_v_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      v_out <= ZERO_DATA;

      -- Control Outputs
      ready_v_out_driver <= '0';

      v_out_l_enable <= '0';
      v_out_s_enable <= '0';

      -- Control Internal
      index_l_v_out_loop <= ZERO_CONTROL;
      index_s_v_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_v_out_fsm_int is

        when STATE_STARTER_V_OUT => -- STEP 0

          v_out_l_enable <= '0';
          v_out_s_enable <= '0';
          if (start = '1') then
            ready_v_out_driver <= '0';
          elsif (ready_v_out_driver = '0' and data_xi_in_enable_int = '1' and data_h_in_enable_int = '1' and data_a_in_enable_int = '1' and data_i_in_enable_int = '1' and data_s_in_enable_int = '1') then
            -- Data Internal
            matrix_v_out_int <= function_model_lstm_activation_v_trainer (
                                                                          size_t_in       => size_t_in,
                                                                          size_l_in       => size_l_in,
                                                                          size_s_in       => size_s_in,

                                                                          vector_xi_input => matrix_xi_in_int,

                                                                          vector_a_input  => matrix_a_in_int,
                                                                          vector_i_input  => matrix_i_in_int,
                                                                          vector_s_input  => matrix_s_in_int
                                                                        );

            -- Control Internal
            index_l_v_out_loop <= ZERO_CONTROL;
            index_s_v_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_v_out_fsm_int <= STATE_CLEAN_V_OUT_L;
          end if;

        when STATE_CLEAN_V_OUT_L => -- STEP 1

          -- Control Outputs
          v_out_l_enable <= '0';
          v_out_s_enable <= '0';

          -- FSM Control
          controller_v_out_fsm_int <= STATE_OUTPUT_V_OUT_S;

        when STATE_CLEAN_V_OUT_S => -- STEP 2

          -- Control Outputs
          v_out_s_enable <= '0';

          -- FSM Control
          if (unsigned(index_s_v_out_loop) = unsigned(size_s_in) - unsigned(ONE_CONTROL)) then
            controller_v_out_fsm_int <= STATE_OUTPUT_V_OUT_L;
          else
            controller_v_out_fsm_int <= STATE_OUTPUT_V_OUT_S;
          end if;

        when STATE_OUTPUT_V_OUT_L => -- STEP 3

          if ((unsigned(index_l_v_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_s_v_out_loop) = unsigned(size_s_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            v_out <= matrix_v_out_int(to_integer(unsigned(index_l_v_out_loop)), to_integer(unsigned(index_s_v_out_loop)));

            -- Control Outputs
            ready_v_out_driver <= '1';

            v_out_l_enable <= '1';
            v_out_s_enable <= '1';

            -- Control Internal
            index_l_v_out_loop <= ZERO_CONTROL;
            index_s_v_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_v_out_fsm_int <= STATE_STARTER_V_OUT;
          elsif ((unsigned(index_l_v_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_s_v_out_loop) = unsigned(size_s_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            v_out <= matrix_v_out_int(to_integer(unsigned(index_l_v_out_loop)), to_integer(unsigned(index_s_v_out_loop)));

            -- Control Outputs
            v_out_l_enable <= '1';
            v_out_s_enable <= '1';

            -- Control Internal
            index_l_v_out_loop <= std_logic_vector(unsigned(index_l_v_out_loop) + unsigned(ONE_CONTROL));
            index_s_v_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_v_out_fsm_int <= STATE_CLEAN_V_OUT_L;
          end if;

        when STATE_OUTPUT_V_OUT_S => -- STEP 4

          if (unsigned(index_s_v_out_loop) < unsigned(size_s_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            v_out <= matrix_v_out_int(to_integer(unsigned(index_l_v_out_loop)), to_integer(unsigned(index_s_v_out_loop)));

            -- Control Outputs
            v_out_s_enable <= '1';

            -- Control Internal
            index_s_v_out_loop <= std_logic_vector(unsigned(index_s_v_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_v_out_fsm_int <= STATE_CLEAN_V_OUT_S;
          end if;

        when others =>

          -- FSM Control
          controller_v_out_fsm_int <= STATE_STARTER_V_OUT;

      end case;

    end if;

  end process p_v_out_fsm;

  -- db(l) = summation(do(t;l))[t in 0 to T]
  p_b_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      b_out <= ZERO_DATA;

      -- Control Outputs
      ready_b_out_driver <= '0';

      b_out_l_enable <= '0';

      -- Control Internal
      index_l_b_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_b_out_fsm_int is

        when STATE_STARTER_B_OUT => -- STEP 0

          b_out_l_enable <= '0';
          if (start = '1') then
            ready_b_out_driver <= '0';
          elsif (ready_b_out_driver = '0' and data_h_in_enable_int = '1' and data_a_in_enable_int = '1' and data_i_in_enable_int = '1' and data_s_in_enable_int = '1') then
            -- Control Internal
            vector_b_out_int <= function_model_lstm_activation_b_trainer (
                                                                          size_t_in      => size_t_in,
                                                                          size_l_in      => size_l_in,

                                                                          vector_a_input => matrix_a_in_int,
                                                                          vector_i_input => matrix_i_in_int,
                                                                          vector_s_input => matrix_s_in_int
                                                                        );

            -- Control Internal
            index_l_b_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_b_out_fsm_int <= STATE_CLEAN_B_OUT_L;
          end if;

        when STATE_CLEAN_B_OUT_L => -- STEP 1

          -- Control Outputs
          b_out_l_enable <= '0';

          -- FSM Control
          controller_b_out_fsm_int <= STATE_OUTPUT_B_OUT_L;

        when STATE_OUTPUT_B_OUT_L => -- STEP 2

          if (unsigned(index_l_b_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            b_out <= vector_b_out_int(to_integer(unsigned(index_l_b_out_loop)));

            -- Control Outputs
            ready_b_out_driver <= '1';

            b_out_l_enable <= '1';

            -- Control Internal
            index_l_b_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_b_out_fsm_int <= STATE_STARTER_B_OUT;
          elsif (unsigned(index_l_b_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            b_out <= vector_b_out_int(to_integer(unsigned(index_l_b_out_loop)));

            -- Control Outputs
            b_out_l_enable <= '1';

            -- Control Internal
            index_l_b_out_loop <= std_logic_vector(unsigned(index_l_b_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_b_out_fsm_int <= STATE_CLEAN_B_OUT_L;
          end if;

        when others =>

          -- FSM Control
          controller_b_out_fsm_int <= STATE_STARTER_B_OUT;

      end case;

    end if;

  end process p_b_out_fsm;

end architecture model_activation_trainer_architecture;
