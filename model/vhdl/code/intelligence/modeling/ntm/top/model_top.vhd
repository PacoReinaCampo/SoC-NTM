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
use work.model_ntm_core_vhdl_pkg.all;

entity model_top is
  generic (
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4;
    SIZE_T : integer range 2 to 65535 := 3;
    USE_LSTM : boolean := false
    );
  port (
    -- GLOBAL
    CLK : in std_logic;
    RST : in std_logic;

    -- CONTROL
    START : in  std_logic;
    READY : out std_logic;

    W_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    W_IN_X_ENABLE : in std_logic;       -- for x in 0 to X-1

    W_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    W_OUT_X_ENABLE : out std_logic;     -- for x in 0 to X-1

    K_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1 (read heads flow)
    K_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    K_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    K_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    K_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    K_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    U_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    U_IN_P_ENABLE : in std_logic;       -- for p in 0 to L-1

    U_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    U_OUT_P_ENABLE : out std_logic;     -- for p in 0 to L-1

    V_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    V_IN_S_ENABLE : in std_logic;       -- for s in 0 to S-1

    V_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    V_OUT_S_ENABLE : out std_logic;     -- for s in 0 to S-1

    D_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1 (read heads flow)
    D_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    D_IN_M_ENABLE : in std_logic;       -- for m in 0 to M-1

    D_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    D_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    D_OUT_M_ENABLE : out std_logic;     -- for m in 0 to M-1

    B_IN_ENABLE : in std_logic;         -- for l in 0 to L-1

    B_OUT_ENABLE : out std_logic;       -- for l in 0 to L-1

    X_IN_ENABLE : in std_logic;         -- for x in 0 to X-1

    X_OUT_ENABLE : out std_logic;       -- for x in 0 to X-1

    P_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1
    P_IN_Y_ENABLE : in std_logic;       -- for y in 0 to Y-1
    P_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    P_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1
    P_OUT_Y_ENABLE : out std_logic;     -- for y in 0 to Y-1
    P_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    Q_IN_Y_ENABLE : in std_logic;       -- for y in 0 to Y-1
    Q_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1

    Q_OUT_Y_ENABLE : out std_logic;     -- for y in 0 to Y-1
    Q_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1

    Y_OUT_ENABLE : out std_logic;       -- for y in 0 to Y-1

    -- DATA
    SIZE_X_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_Y_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_N_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_W_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_L_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_R_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);

    W_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    K_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    U_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    V_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    D_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    B_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    X_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    P_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    Q_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    Y_OUT : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture model_top_architecture of model_top is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Inputs:
  -- W_IN [L,X],  X_IN [X]
  -- K_IN [R,L,W]
  -- D_IN [R,L,M]
  -- V_IN [L,S]
  -- U_IN [L,L]
  -- B_IN [L]

  -- P_IN [R,Y,W]
  -- Q_IN [Y,L]

  -- Outputs:
  -- Y_OUT [Y]

  -- Each input channel requests a sample, waits for its enables and advances independently.

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine
  type input_fsm is (IDLE_STATE, INPUT_STATE, REQUEST_STATE);

  type controller_y_out_fsm is (
    STARTER_Y_OUT_STATE,                -- STEP 0
    CLEAN_Y_OUT_Y_STATE,                -- STEP 1
    OUTPUT_Y_OUT_Y_STATE                -- STEP 2
    );

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Size
  signal SIZE_M_IN : std_logic_vector(CONTROL_SIZE-1 downto 0);
  signal SIZE_S_IN : std_logic_vector(CONTROL_SIZE-1 downto 0);

  -- Finite State Machine
  signal controller_w_in_fsm_int : input_fsm;
  signal controller_k_in_fsm_int : input_fsm;
  signal controller_u_in_fsm_int : input_fsm;
  signal controller_v_in_fsm_int : input_fsm;
  signal controller_d_in_fsm_int : input_fsm;
  signal controller_b_in_fsm_int : input_fsm;

  signal controller_x_in_fsm_int : input_fsm;

  signal controller_p_in_fsm_int : input_fsm;
  signal controller_q_in_fsm_int : input_fsm;

  signal controller_y_out_fsm_int : controller_y_out_fsm;

  signal computing : std_logic;

  -- Buffer
  signal matrix_w_in_int : matrix_buffer;
  signal tensor_k_in_int : tensor_buffer;
  signal matrix_u_in_int : matrix_buffer;
  signal matrix_v_in_int : ntm_v_buffer;
  signal tensor_d_in_int : ntm_d_buffer;
  signal vector_b_in_int : vector_buffer;

  signal vector_x_in_int : vector_buffer;

  signal tensor_p_in_int : tensor_buffer;
  signal matrix_q_in_int : matrix_buffer;

  signal vector_y_out_int : vector_buffer;

  -- Control Internal
  signal index_l_w_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);
  signal index_x_w_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);

  signal index_i_k_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);
  signal index_l_k_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);
  signal index_k_k_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);

  signal index_l_u_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);
  signal index_p_u_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);

  signal index_l_v_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);
  signal index_s_v_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);

  signal index_i_d_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);
  signal index_l_d_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);
  signal index_m_d_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);

  signal index_l_b_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);

  signal index_x_x_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);

  signal index_i_p_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);
  signal index_y_p_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);
  signal index_k_p_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);

  signal index_y_q_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);
  signal index_l_q_in_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);

  signal index_y_y_out_loop : std_logic_vector(CONTROL_SIZE-1 downto 0);

  signal data_w_in_enable_int : std_logic;
  signal data_k_in_enable_int : std_logic;
  signal data_u_in_enable_int : std_logic;
  signal data_v_in_enable_int : std_logic;
  signal data_d_in_enable_int : std_logic;
  signal data_b_in_enable_int : std_logic;

  signal data_x_in_enable_int : std_logic;

  signal data_p_in_enable_int : std_logic;
  signal data_q_in_enable_int : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- SIZE
  -- ARITHMETIC M: [RHO] = N + W + 3
  SIZE_M_IN <= std_logic_vector(unsigned(SIZE_N_IN) + unsigned(SIZE_W_IN) + to_unsigned(3, CONTROL_SIZE));

  -- ARITHMETIC S: [XI] = 2·W
  SIZE_S_IN <= std_logic_vector(unsigned(SIZE_W_IN) + unsigned(SIZE_W_IN));

  -- W_IN [L,X], X varies fastest
  w_in_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      controller_w_in_fsm_int <= IDLE_STATE;
      W_OUT_X_ENABLE <= '0';
      W_OUT_L_ENABLE <= '0';
      data_w_in_enable_int <= '0';
      index_x_w_in_loop <= ZERO_CONTROL;
      index_l_w_in_loop <= ZERO_CONTROL;
    elsif rising_edge(CLK) then
      W_OUT_X_ENABLE <= '0';
      W_OUT_L_ENABLE <= '0';

      case controller_w_in_fsm_int is
        when IDLE_STATE =>
          if (START = '1') then
            index_x_w_in_loop <= ZERO_CONTROL;
            index_l_w_in_loop <= ZERO_CONTROL;
            W_OUT_X_ENABLE <= '1';
            W_OUT_L_ENABLE <= '1';
            data_w_in_enable_int <= '0';
            controller_w_in_fsm_int <= INPUT_STATE;
          end if;

        when INPUT_STATE =>
          if ((W_IN_L_ENABLE = '1' or index_x_w_in_loop /= ZERO_CONTROL) and (W_IN_X_ENABLE = '1')) then
            matrix_w_in_int(to_integer(unsigned(index_l_w_in_loop)), to_integer(unsigned(index_x_w_in_loop))) <= W_IN;
            controller_w_in_fsm_int <= REQUEST_STATE;
          end if;

        when REQUEST_STATE =>
          if (unsigned(index_x_w_in_loop) < unsigned(SIZE_X_IN)-unsigned(ONE_CONTROL)) then
            index_x_w_in_loop <= std_logic_vector(unsigned(index_x_w_in_loop) + unsigned(ONE_CONTROL));
            W_OUT_X_ENABLE <= '1';
            controller_w_in_fsm_int <= INPUT_STATE;
          elsif (unsigned(index_l_w_in_loop) < unsigned(SIZE_L_IN)-unsigned(ONE_CONTROL)) then
            index_l_w_in_loop <= std_logic_vector(unsigned(index_l_w_in_loop) + unsigned(ONE_CONTROL));
            index_x_w_in_loop <= ZERO_CONTROL;
            W_OUT_L_ENABLE <= '1';
            W_OUT_X_ENABLE <= '1';
            controller_w_in_fsm_int <= INPUT_STATE;
          else
            data_w_in_enable_int <= '1';
            controller_w_in_fsm_int <= IDLE_STATE;
          end if;
      end case;
    end if;
  end process;

  -- K_IN [I,L,K]
  k_in_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      controller_k_in_fsm_int <= IDLE_STATE;
      K_OUT_I_ENABLE <= '0';
      K_OUT_L_ENABLE <= '0';
      K_OUT_K_ENABLE <= '0';
      data_k_in_enable_int <= '0';
      index_i_k_in_loop <= ZERO_CONTROL;
      index_l_k_in_loop <= ZERO_CONTROL;
      index_k_k_in_loop <= ZERO_CONTROL;
    elsif rising_edge(CLK) then
      K_OUT_I_ENABLE <= '0';
      K_OUT_L_ENABLE <= '0';
      K_OUT_K_ENABLE <= '0';

      case controller_k_in_fsm_int is
        when IDLE_STATE =>
          if (START = '1') then
            index_i_k_in_loop <= ZERO_CONTROL;
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;
            K_OUT_I_ENABLE <= '1';
            K_OUT_L_ENABLE <= '1';
            K_OUT_K_ENABLE <= '1';
            data_k_in_enable_int <= '0';
            controller_k_in_fsm_int <= INPUT_STATE;
          end if;

        when INPUT_STATE =>
          if ((K_IN_I_ENABLE = '1' or index_l_k_in_loop /= ZERO_CONTROL or index_k_k_in_loop /= ZERO_CONTROL) and (K_IN_L_ENABLE = '1' or index_k_k_in_loop /= ZERO_CONTROL) and (K_IN_K_ENABLE = '1')) then
            tensor_k_in_int(to_integer(unsigned(index_i_k_in_loop)), to_integer(unsigned(index_l_k_in_loop)), to_integer(unsigned(index_k_k_in_loop))) <= K_IN;
            controller_k_in_fsm_int <= REQUEST_STATE;
          end if;

        when REQUEST_STATE =>
          if (unsigned(index_k_k_in_loop) < unsigned(SIZE_W_IN)-unsigned(ONE_CONTROL)) then
            index_k_k_in_loop <= std_logic_vector(unsigned(index_k_k_in_loop) + unsigned(ONE_CONTROL));
            K_OUT_K_ENABLE <= '1';
            controller_k_in_fsm_int <= INPUT_STATE;
          elsif (unsigned(index_l_k_in_loop) < unsigned(SIZE_L_IN)-unsigned(ONE_CONTROL)) then
            index_l_k_in_loop <= std_logic_vector(unsigned(index_l_k_in_loop) + unsigned(ONE_CONTROL));
            index_k_k_in_loop <= ZERO_CONTROL;
            K_OUT_L_ENABLE <= '1';
            K_OUT_K_ENABLE <= '1';
            controller_k_in_fsm_int <= INPUT_STATE;
          elsif (unsigned(index_i_k_in_loop) < unsigned(SIZE_R_IN)-unsigned(ONE_CONTROL)) then
            index_i_k_in_loop <= std_logic_vector(unsigned(index_i_k_in_loop) + unsigned(ONE_CONTROL));
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;
            K_OUT_I_ENABLE <= '1';
            K_OUT_L_ENABLE <= '1';
            K_OUT_K_ENABLE <= '1';
            controller_k_in_fsm_int <= INPUT_STATE;
          else
            data_k_in_enable_int <= '1';
            controller_k_in_fsm_int <= IDLE_STATE;
          end if;
      end case;
    end if;
  end process;

  -- U_IN [L,P]
  u_in_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      controller_u_in_fsm_int <= IDLE_STATE;
      U_OUT_L_ENABLE <= '0';
      U_OUT_P_ENABLE <= '0';
      data_u_in_enable_int <= '0';
      index_l_u_in_loop <= ZERO_CONTROL;
      index_p_u_in_loop <= ZERO_CONTROL;
    elsif rising_edge(CLK) then
      U_OUT_L_ENABLE <= '0';
      U_OUT_P_ENABLE <= '0';

      case controller_u_in_fsm_int is
        when IDLE_STATE =>
          if (START = '1') then
            index_l_u_in_loop <= ZERO_CONTROL;
            index_p_u_in_loop <= ZERO_CONTROL;
            U_OUT_L_ENABLE <= '1';
            U_OUT_P_ENABLE <= '1';
            data_u_in_enable_int <= '0';
            controller_u_in_fsm_int <= INPUT_STATE;
          end if;

        when INPUT_STATE =>
          if ((U_IN_L_ENABLE = '1' or index_p_u_in_loop /= ZERO_CONTROL) and (U_IN_P_ENABLE = '1')) then
            matrix_u_in_int(to_integer(unsigned(index_l_u_in_loop)), to_integer(unsigned(index_p_u_in_loop))) <= U_IN;
            controller_u_in_fsm_int <= REQUEST_STATE;
          end if;

        when REQUEST_STATE =>
          if (unsigned(index_p_u_in_loop) < unsigned(SIZE_L_IN)-unsigned(ONE_CONTROL)) then
            index_p_u_in_loop <= std_logic_vector(unsigned(index_p_u_in_loop) + unsigned(ONE_CONTROL));
            U_OUT_P_ENABLE <= '1';
            controller_u_in_fsm_int <= INPUT_STATE;
          elsif (unsigned(index_l_u_in_loop) < unsigned(SIZE_L_IN)-unsigned(ONE_CONTROL)) then
            index_l_u_in_loop <= std_logic_vector(unsigned(index_l_u_in_loop) + unsigned(ONE_CONTROL));
            index_p_u_in_loop <= ZERO_CONTROL;
            U_OUT_L_ENABLE <= '1';
            U_OUT_P_ENABLE <= '1';
            controller_u_in_fsm_int <= INPUT_STATE;
          else
            data_u_in_enable_int <= '1';
            controller_u_in_fsm_int <= IDLE_STATE;
          end if;
      end case;
    end if;
  end process;

  -- V_IN [L,S]
  v_in_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      controller_v_in_fsm_int <= IDLE_STATE;
      V_OUT_L_ENABLE <= '0';
      V_OUT_S_ENABLE <= '0';
      data_v_in_enable_int <= '0';
      index_l_v_in_loop <= ZERO_CONTROL;
      index_s_v_in_loop <= ZERO_CONTROL;
    elsif rising_edge(CLK) then
      V_OUT_L_ENABLE <= '0';
      V_OUT_S_ENABLE <= '0';

      case controller_v_in_fsm_int is
        when IDLE_STATE =>
          if (START = '1') then
            index_l_v_in_loop <= ZERO_CONTROL;
            index_s_v_in_loop <= ZERO_CONTROL;
            V_OUT_L_ENABLE <= '1';
            V_OUT_S_ENABLE <= '1';
            data_v_in_enable_int <= '0';
            controller_v_in_fsm_int <= INPUT_STATE;
          end if;

        when INPUT_STATE =>
          if ((V_IN_L_ENABLE = '1' or index_s_v_in_loop /= ZERO_CONTROL) and (V_IN_S_ENABLE = '1')) then
            matrix_v_in_int(to_integer(unsigned(index_l_v_in_loop)), to_integer(unsigned(index_s_v_in_loop))) <= V_IN;
            controller_v_in_fsm_int <= REQUEST_STATE;
          end if;

        when REQUEST_STATE =>
          if (unsigned(index_s_v_in_loop) < unsigned(SIZE_S_IN)-unsigned(ONE_CONTROL)) then
            index_s_v_in_loop <= std_logic_vector(unsigned(index_s_v_in_loop) + unsigned(ONE_CONTROL));
            V_OUT_S_ENABLE <= '1';
            controller_v_in_fsm_int <= INPUT_STATE;
          elsif (unsigned(index_l_v_in_loop) < unsigned(SIZE_L_IN)-unsigned(ONE_CONTROL)) then
            index_l_v_in_loop <= std_logic_vector(unsigned(index_l_v_in_loop) + unsigned(ONE_CONTROL));
            index_s_v_in_loop <= ZERO_CONTROL;
            V_OUT_L_ENABLE <= '1';
            V_OUT_S_ENABLE <= '1';
            controller_v_in_fsm_int <= INPUT_STATE;
          else
            data_v_in_enable_int <= '1';
            controller_v_in_fsm_int <= IDLE_STATE;
          end if;
      end case;
    end if;
  end process;

  -- D_IN [I,L,M]
  d_in_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      controller_d_in_fsm_int <= IDLE_STATE;
      D_OUT_I_ENABLE <= '0';
      D_OUT_L_ENABLE <= '0';
      D_OUT_M_ENABLE <= '0';
      data_d_in_enable_int <= '0';
      index_i_d_in_loop <= ZERO_CONTROL;
      index_l_d_in_loop <= ZERO_CONTROL;
      index_m_d_in_loop <= ZERO_CONTROL;
    elsif rising_edge(CLK) then
      D_OUT_I_ENABLE <= '0';
      D_OUT_L_ENABLE <= '0';
      D_OUT_M_ENABLE <= '0';

      case controller_d_in_fsm_int is
        when IDLE_STATE =>
          if (START = '1') then
            index_i_d_in_loop <= ZERO_CONTROL;
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;
            D_OUT_I_ENABLE <= '1';
            D_OUT_L_ENABLE <= '1';
            D_OUT_M_ENABLE <= '1';
            data_d_in_enable_int <= '0';
            controller_d_in_fsm_int <= INPUT_STATE;
          end if;

        when INPUT_STATE =>
          if ((D_IN_I_ENABLE = '1' or index_l_d_in_loop /= ZERO_CONTROL or index_m_d_in_loop /= ZERO_CONTROL) and (D_IN_L_ENABLE = '1' or index_m_d_in_loop /= ZERO_CONTROL) and (D_IN_M_ENABLE = '1')) then
            tensor_d_in_int(to_integer(unsigned(index_i_d_in_loop)), to_integer(unsigned(index_l_d_in_loop)), to_integer(unsigned(index_m_d_in_loop))) <= D_IN;
            controller_d_in_fsm_int <= REQUEST_STATE;
          end if;

        when REQUEST_STATE =>
          if (unsigned(index_m_d_in_loop) < unsigned(SIZE_M_IN)-unsigned(ONE_CONTROL)) then
            index_m_d_in_loop <= std_logic_vector(unsigned(index_m_d_in_loop) + unsigned(ONE_CONTROL));
            D_OUT_M_ENABLE <= '1';
            controller_d_in_fsm_int <= INPUT_STATE;
          elsif (unsigned(index_l_d_in_loop) < unsigned(SIZE_L_IN)-unsigned(ONE_CONTROL)) then
            index_l_d_in_loop <= std_logic_vector(unsigned(index_l_d_in_loop) + unsigned(ONE_CONTROL));
            index_m_d_in_loop <= ZERO_CONTROL;
            D_OUT_L_ENABLE <= '1';
            D_OUT_M_ENABLE <= '1';
            controller_d_in_fsm_int <= INPUT_STATE;
          elsif (unsigned(index_i_d_in_loop) < unsigned(SIZE_R_IN)-unsigned(ONE_CONTROL)) then
            index_i_d_in_loop <= std_logic_vector(unsigned(index_i_d_in_loop) + unsigned(ONE_CONTROL));
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;
            D_OUT_I_ENABLE <= '1';
            D_OUT_L_ENABLE <= '1';
            D_OUT_M_ENABLE <= '1';
            controller_d_in_fsm_int <= INPUT_STATE;
          else
            data_d_in_enable_int <= '1';
            controller_d_in_fsm_int <= IDLE_STATE;
          end if;
      end case;
    end if;
  end process;

  -- B_IN [L]
  b_in_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      controller_b_in_fsm_int <= IDLE_STATE;
      B_OUT_ENABLE <= '0';
      data_b_in_enable_int <= '0';
      index_l_b_in_loop <= ZERO_CONTROL;
    elsif rising_edge(CLK) then
      B_OUT_ENABLE <= '0';

      case controller_b_in_fsm_int is
        when IDLE_STATE =>
          if (START = '1') then
            index_l_b_in_loop <= ZERO_CONTROL;
            B_OUT_ENABLE <= '1';
            data_b_in_enable_int <= '0';
            controller_b_in_fsm_int <= INPUT_STATE;
          end if;

        when INPUT_STATE =>
          if ((B_IN_ENABLE = '1')) then
            vector_b_in_int(to_integer(unsigned(index_l_b_in_loop))) <= B_IN;
            controller_b_in_fsm_int <= REQUEST_STATE;
          end if;

        when REQUEST_STATE =>
          if (unsigned(index_l_b_in_loop) < unsigned(SIZE_L_IN)-unsigned(ONE_CONTROL)) then
            index_l_b_in_loop <= std_logic_vector(unsigned(index_l_b_in_loop) + unsigned(ONE_CONTROL));
            B_OUT_ENABLE <= '1';
            controller_b_in_fsm_int <= INPUT_STATE;
          else
            data_b_in_enable_int <= '1';
            controller_b_in_fsm_int <= IDLE_STATE;
          end if;
      end case;
    end if;
  end process;

  -- X_IN [X]
  x_in_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      controller_x_in_fsm_int <= IDLE_STATE;
      X_OUT_ENABLE <= '0';
      data_x_in_enable_int <= '0';
      index_x_x_in_loop <= ZERO_CONTROL;
    elsif rising_edge(CLK) then
      X_OUT_ENABLE <= '0';

      case controller_x_in_fsm_int is
        when IDLE_STATE =>
          if (START = '1') then
            index_x_x_in_loop <= ZERO_CONTROL;
            X_OUT_ENABLE <= '1';
            data_x_in_enable_int <= '0';
            controller_x_in_fsm_int <= INPUT_STATE;
          end if;

        when INPUT_STATE =>
          if ((X_IN_ENABLE = '1')) then
            vector_x_in_int(to_integer(unsigned(index_x_x_in_loop))) <= X_IN;
            controller_x_in_fsm_int <= REQUEST_STATE;
          end if;

        when REQUEST_STATE =>
          if (unsigned(index_x_x_in_loop) < unsigned(SIZE_X_IN)-unsigned(ONE_CONTROL)) then
            index_x_x_in_loop <= std_logic_vector(unsigned(index_x_x_in_loop) + unsigned(ONE_CONTROL));
            X_OUT_ENABLE <= '1';
            controller_x_in_fsm_int <= INPUT_STATE;
          else
            data_x_in_enable_int <= '1';
            controller_x_in_fsm_int <= IDLE_STATE;
          end if;
      end case;
    end if;
  end process;

  -- P_IN [I,Y,K]
  p_in_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      controller_p_in_fsm_int <= IDLE_STATE;
      P_OUT_I_ENABLE <= '0';
      P_OUT_Y_ENABLE <= '0';
      P_OUT_K_ENABLE <= '0';
      data_p_in_enable_int <= '0';
      index_i_p_in_loop <= ZERO_CONTROL;
      index_y_p_in_loop <= ZERO_CONTROL;
      index_k_p_in_loop <= ZERO_CONTROL;
    elsif rising_edge(CLK) then
      P_OUT_I_ENABLE <= '0';
      P_OUT_Y_ENABLE <= '0';
      P_OUT_K_ENABLE <= '0';

      case controller_p_in_fsm_int is
        when IDLE_STATE =>
          if (START = '1') then
            index_i_p_in_loop <= ZERO_CONTROL;
            index_y_p_in_loop <= ZERO_CONTROL;
            index_k_p_in_loop <= ZERO_CONTROL;
            P_OUT_I_ENABLE <= '1';
            P_OUT_Y_ENABLE <= '1';
            P_OUT_K_ENABLE <= '1';
            data_p_in_enable_int <= '0';
            controller_p_in_fsm_int <= INPUT_STATE;
          end if;

        when INPUT_STATE =>
          if ((P_IN_I_ENABLE = '1' or index_y_p_in_loop /= ZERO_CONTROL or index_k_p_in_loop /= ZERO_CONTROL) and (P_IN_Y_ENABLE = '1' or index_k_p_in_loop /= ZERO_CONTROL) and (P_IN_K_ENABLE = '1')) then
            tensor_p_in_int(to_integer(unsigned(index_i_p_in_loop)), to_integer(unsigned(index_y_p_in_loop)), to_integer(unsigned(index_k_p_in_loop))) <= P_IN;
            controller_p_in_fsm_int <= REQUEST_STATE;
          end if;

        when REQUEST_STATE =>
          if (unsigned(index_k_p_in_loop) < unsigned(SIZE_W_IN)-unsigned(ONE_CONTROL)) then
            index_k_p_in_loop <= std_logic_vector(unsigned(index_k_p_in_loop) + unsigned(ONE_CONTROL));
            P_OUT_K_ENABLE <= '1';
            controller_p_in_fsm_int <= INPUT_STATE;
          elsif (unsigned(index_y_p_in_loop) < unsigned(SIZE_Y_IN)-unsigned(ONE_CONTROL)) then
            index_y_p_in_loop <= std_logic_vector(unsigned(index_y_p_in_loop) + unsigned(ONE_CONTROL));
            index_k_p_in_loop <= ZERO_CONTROL;
            P_OUT_Y_ENABLE <= '1';
            P_OUT_K_ENABLE <= '1';
            controller_p_in_fsm_int <= INPUT_STATE;
          elsif (unsigned(index_i_p_in_loop) < unsigned(SIZE_R_IN)-unsigned(ONE_CONTROL)) then
            index_i_p_in_loop <= std_logic_vector(unsigned(index_i_p_in_loop) + unsigned(ONE_CONTROL));
            index_y_p_in_loop <= ZERO_CONTROL;
            index_k_p_in_loop <= ZERO_CONTROL;
            P_OUT_I_ENABLE <= '1';
            P_OUT_Y_ENABLE <= '1';
            P_OUT_K_ENABLE <= '1';
            controller_p_in_fsm_int <= INPUT_STATE;
          else
            data_p_in_enable_int <= '1';
            controller_p_in_fsm_int <= IDLE_STATE;
          end if;
      end case;
    end if;
  end process;

  -- Q_IN [Y,L]
  q_in_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      controller_q_in_fsm_int <= IDLE_STATE;
      Q_OUT_Y_ENABLE <= '0';
      Q_OUT_L_ENABLE <= '0';
      data_q_in_enable_int <= '0';
      index_y_q_in_loop <= ZERO_CONTROL;
      index_l_q_in_loop <= ZERO_CONTROL;
    elsif rising_edge(CLK) then
      Q_OUT_Y_ENABLE <= '0';
      Q_OUT_L_ENABLE <= '0';

      case controller_q_in_fsm_int is
        when IDLE_STATE =>
          if (START = '1') then
            index_y_q_in_loop <= ZERO_CONTROL;
            index_l_q_in_loop <= ZERO_CONTROL;
            Q_OUT_Y_ENABLE <= '1';
            Q_OUT_L_ENABLE <= '1';
            data_q_in_enable_int <= '0';
            controller_q_in_fsm_int <= INPUT_STATE;
          end if;

        when INPUT_STATE =>
          if ((Q_IN_Y_ENABLE = '1' or index_l_q_in_loop /= ZERO_CONTROL) and (Q_IN_L_ENABLE = '1')) then
            matrix_q_in_int(to_integer(unsigned(index_y_q_in_loop)), to_integer(unsigned(index_l_q_in_loop))) <= Q_IN;
            controller_q_in_fsm_int <= REQUEST_STATE;
          end if;

        when REQUEST_STATE =>
          if (unsigned(index_l_q_in_loop) < unsigned(SIZE_L_IN)-unsigned(ONE_CONTROL)) then
            index_l_q_in_loop <= std_logic_vector(unsigned(index_l_q_in_loop) + unsigned(ONE_CONTROL));
            Q_OUT_L_ENABLE <= '1';
            controller_q_in_fsm_int <= INPUT_STATE;
          elsif (unsigned(index_y_q_in_loop) < unsigned(SIZE_Y_IN)-unsigned(ONE_CONTROL)) then
            index_y_q_in_loop <= std_logic_vector(unsigned(index_y_q_in_loop) + unsigned(ONE_CONTROL));
            index_l_q_in_loop <= ZERO_CONTROL;
            Q_OUT_Y_ENABLE <= '1';
            Q_OUT_L_ENABLE <= '1';
            controller_q_in_fsm_int <= INPUT_STATE;
          else
            data_q_in_enable_int <= '1';
            controller_q_in_fsm_int <= IDLE_STATE;
          end if;
      end case;
    end if;
  end process;

  y_out_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      controller_y_out_fsm_int <= STARTER_Y_OUT_STATE;
      computing <= '0';

      -- Data Outputs
      Y_OUT <= ZERO_DATA;

      -- Control Outputs
      READY <= '0';

      Y_OUT_ENABLE <= '0';

      -- Control Internal
      index_y_y_out_loop <= ZERO_CONTROL;

    elsif (rising_edge(CLK)) then

      READY <= '0';
      Y_OUT_ENABLE <= '0';

      case controller_y_out_fsm_int is
        when STARTER_Y_OUT_STATE =>     -- STEP 0
          if (START = '1') then
            computing <= '1';
          elsif (computing = '1' and data_w_in_enable_int = '1' and data_k_in_enable_int = '1' and data_u_in_enable_int = '1' and
                 data_v_in_enable_int = '1' and data_d_in_enable_int = '1' and data_b_in_enable_int = '1' and
                 data_x_in_enable_int = '1' and data_p_in_enable_int = '1' and data_q_in_enable_int = '1') then
            computing <= '0';
            -- Control Internal
            vector_y_out_int <= function_model_top (
              SIZE_T_IN => std_logic_vector(to_unsigned(SIZE_T, 16)),
              USE_LSTM => USE_LSTM,
              SIZE_X_IN => SIZE_X_IN,
              SIZE_Y_IN => SIZE_Y_IN,
              SIZE_N_IN => SIZE_N_IN,
              SIZE_W_IN => SIZE_W_IN,
              SIZE_L_IN => SIZE_L_IN,
              SIZE_R_IN => SIZE_R_IN,

              matrix_w_input => matrix_w_in_int,
              tensor_k_input => tensor_k_in_int,
              matrix_u_input => matrix_u_in_int,
              matrix_v_input => matrix_v_in_int,
              tensor_d_input => tensor_d_in_int,
              vector_b_input => vector_b_in_int,

              vector_x_input => vector_x_in_int,

              tensor_p_input => tensor_p_in_int,
              matrix_q_input => matrix_q_in_int
              );

            -- Control Internal
            index_y_y_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_y_out_fsm_int <= CLEAN_Y_OUT_Y_STATE;
          end if;

        when CLEAN_Y_OUT_Y_STATE =>     -- STEP 1
          -- Control Outputs
          Y_OUT_ENABLE <= '0';

          -- FSM Control
          controller_y_out_fsm_int <= OUTPUT_Y_OUT_Y_STATE;

        when OUTPUT_Y_OUT_Y_STATE =>    -- STEP 2

          if (unsigned(index_y_y_out_loop) = unsigned(SIZE_Y_IN)-unsigned(ONE_CONTROL)) then
            -- Data Outputs
            Y_OUT <= vector_y_out_int(to_integer(unsigned(index_y_y_out_loop)));

            -- Control Outputs
            READY <= '1';

            Y_OUT_ENABLE <= '1';

            -- Control Internal
            index_y_y_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_y_out_fsm_int <= STARTER_Y_OUT_STATE;
          elsif (unsigned(index_y_y_out_loop) < unsigned(SIZE_Y_IN)-unsigned(ONE_CONTROL)) then
            -- Data Outputs
            Y_OUT <= vector_y_out_int(to_integer(unsigned(index_y_y_out_loop)));

            -- Control Outputs
            Y_OUT_ENABLE <= '1';

            -- Control Internal
            index_y_y_out_loop <= std_logic_vector(unsigned(index_y_y_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_y_out_fsm_int <= CLEAN_Y_OUT_Y_STATE;
          end if;

        when others =>
          -- FSM Control
          controller_y_out_fsm_int <= STARTER_Y_OUT_STATE;
      end case;
    end if;
  end process;

end architecture;
