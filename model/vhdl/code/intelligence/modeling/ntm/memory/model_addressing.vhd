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

-- Compute memory access weights for each head from its key and previous slot weights.

entity model_addressing is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the addressing.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the addressing.
    start : in    std_logic;
    ready : out   std_logic;

    k_in_i_enable : in    std_logic; -- for i in 0 to R-1
    k_in_k_enable : in    std_logic; -- for k in 0 to W-1

    beta_in_enable : in    std_logic; -- for i in 0 to R-1

    g_in_enable : in    std_logic; -- for i in 0 to R-1

    s_in_i_enable : in    std_logic; -- for i in 0 to R-1
    s_in_j_enable : in    std_logic; -- for j in 0 to N-1

    gamma_in_enable : in    std_logic; -- for i in 0 to R-1

    k_out_i_enable : out   std_logic; -- for i in 0 to R-1
    k_out_k_enable : out   std_logic; -- for k in 0 to W-1

    beta_out_enable : out   std_logic; -- for i in 0 to R-1

    g_out_enable : out   std_logic; -- for i in 0 to R-1

    s_out_i_enable : out   std_logic; -- for i in 0 to R-1
    s_out_j_enable : out   std_logic; -- for j in 0 to N-1

    gamma_out_enable : out   std_logic; -- for i in 0 to R-1

    m_in_j_enable : in    std_logic; -- for j in 0 to N-1
    m_in_k_enable : in    std_logic; -- for k in 0 to W-1

    m_out_j_enable : out   std_logic; -- for j in 0 to N-1
    m_out_k_enable : out   std_logic; -- for k in 0 to W-1

    w_in_i_enable : in    std_logic; -- for i in 0 to R-1
    w_in_j_enable : in    std_logic; -- for j in 0 to N-1

    w_out_i_enable : out   std_logic; -- for i in 0 to R-1
    w_out_j_enable : out   std_logic; -- for j in 0 to N-1

    -- DATA
    -- Dimension limits for the addressing.
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the K channel.
    k_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    beta_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    g_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    s_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    gamma_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Input data for the M channel.
    m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the W channel.
    w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_addressing;

-- Internal datapath and control for the addressing.

architecture model_addressing_architecture of model_addressing is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Inputs:
  -- K_IN [R,W]
  -- BETA_IN [R]
  -- G_IN [R]
  -- S_IN [R,N]
  -- GAMMA_IN [R]

  -- Outputs:
  -- W_OUT [R,N]

  -- States:
  -- INPUT_R_STATE, CLEAN_IN_R_STATE
  -- INPUT_N_STATE, CLEAN_IN_N_STATE
  -- INPUT_W_STATE, CLEAN_IN_W_STATE

  -- OUTPUT_R_STATE, CLEAN_OUT_R_STATE
  -- OUTPUT_N_STATE, CLEAN_OUT_N_STATE

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type controller_k_in_fsm_t is (
    STATE_STARTER_K_IN, -- STEP 0
    STATE_INPUT_K_IN_I, -- STEP 1
    STATE_INPUT_K_IN_K, -- STEP 2
    STATE_CLEAN_K_IN_I, -- STEP 3
    STATE_CLEAN_K_IN_K  -- STEP 4
  );

  -- Legal phases of the controller beta in sequence.

  type controller_beta_in_fsm_t is (
    STATE_STARTER_BETA_IN, -- STEP 0
    STATE_INPUT_BETA_IN_I, -- STEP 1
    STATE_CLEAN_BETA_IN_I  -- STEP 3
  );

  -- Legal phases of the controller g in sequence.

  type controller_g_in_fsm_t is (
    STATE_STARTER_G_IN, -- STEP 0
    STATE_INPUT_G_IN_I, -- STEP 1
    STATE_CLEAN_G_IN_I  -- STEP 3
  );

  -- Legal phases of the controller s in sequence.

  type controller_s_in_fsm_t is (
    STATE_STARTER_S_IN, -- STEP 0
    STATE_INPUT_S_IN_I, -- STEP 1
    STATE_INPUT_S_IN_J, -- STEP 2
    STATE_CLEAN_S_IN_I, -- STEP 3
    STATE_CLEAN_S_IN_J  -- STEP 4
  );

  -- Legal phases of the controller gamma in sequence.

  type controller_gamma_in_fsm_t is (
    STATE_STARTER_GAMMA_IN, -- STEP 0
    STATE_INPUT_GAMMA_IN_I, -- STEP 1
    STATE_CLEAN_GAMMA_IN_I  -- STEP 3
  );

  -- Legal phases of the controller m in sequence.

  type controller_m_in_fsm_t is (
    STATE_STARTER_M_IN, -- STEP 0
    STATE_INPUT_M_IN_J, -- STEP 1
    STATE_INPUT_M_IN_K, -- STEP 2
    STATE_CLEAN_M_IN_J, -- STEP 3
    STATE_CLEAN_M_IN_K  -- STEP 4
  );

  -- Legal phases of the controller w in sequence.

  type controller_w_in_fsm_t is (
    STATE_STARTER_W_IN, -- STEP 0
    STATE_INPUT_W_IN_I, -- STEP 1
    STATE_INPUT_W_IN_J, -- STEP 2
    STATE_CLEAN_W_IN_I, -- STEP 3
    STATE_CLEAN_W_IN_J  -- STEP 4
  );

  -- Legal phases of the controller w output sequence.

  type controller_w_out_fsm_t is (
    STATE_STARTER_W_OUT,  -- STEP 0
    STATE_CLEAN_W_OUT_I,  -- STEP 1
    STATE_CLEAN_W_OUT_K,  -- STEP 2
    STATE_OUTPUT_W_OUT_I, -- STEP 3
    STATE_OUTPUT_W_OUT_K  -- STEP 4
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal controller_k_in_fsm_int     : controller_k_in_fsm_t;
  signal controller_beta_in_fsm_int  : controller_beta_in_fsm_t;
  signal controller_g_in_fsm_int     : controller_g_in_fsm_t;
  signal controller_s_in_fsm_int     : controller_s_in_fsm_t;
  signal controller_gamma_in_fsm_int : controller_gamma_in_fsm_t;

  -- Current phase of the controller m in.
  signal controller_m_in_fsm_int : controller_m_in_fsm_t;
  signal controller_w_in_fsm_int : controller_w_in_fsm_t;

  -- Current phase of the controller w output.
  signal controller_w_out_fsm_int : controller_w_out_fsm_t;

  -- Buffer
  -- Working values for matrix k input internal.
  signal matrix_k_in_int     : matrix_buffer_t;
  signal vector_beta_in_int  : vector_buffer_t;
  signal vector_g_in_int     : vector_buffer_t;
  signal matrix_s_in_int     : matrix_buffer_t;
  signal vector_gamma_in_int : vector_buffer_t;

  -- Working values for matrix m input internal.
  signal matrix_m_in_int : matrix_buffer_t;
  signal matrix_w_in_int : matrix_buffer_t;

  -- Local storage for matrix w output internal.
  signal matrix_w_out_int : matrix_buffer_t;

  -- Control Internal
  signal index_i_k_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_k_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i beta input loop.
  signal index_i_beta_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i g input loop.
  signal index_i_g_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i s input loop.
  signal index_i_s_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_s_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i gamma input loop.
  signal index_i_gamma_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for j m input loop.
  signal index_j_m_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_m_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i w input loop.
  signal index_i_w_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_w_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i w output loop.
  signal index_i_w_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_w_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Enable transfers on the data k in path.
  signal data_k_in_enable_int     : std_logic;
  signal data_beta_in_enable_int  : std_logic;
  signal data_g_in_enable_int     : std_logic;
  signal data_s_in_enable_int     : std_logic;
  signal data_gamma_in_enable_int : std_logic;

  -- Enable transfers on the data m in path.
  signal data_m_in_enable_int : std_logic;
  signal data_w_in_enable_int : std_logic;

  -- Transfer strobes for the W output.
  signal w_out_i_enable_w_in_driver  : std_logic;
  signal w_out_i_enable_w_out_driver : std_logic;
  signal w_out_j_enable_w_in_driver  : std_logic;
  signal w_out_j_enable_w_out_driver : std_logic;

begin

  w_out_i_enable <= w_out_i_enable_w_in_driver or w_out_i_enable_w_out_driver;
  w_out_j_enable <= w_out_j_enable_w_in_driver or w_out_j_enable_w_out_driver;

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- wc(t;i;j) = C(M(t;j;k),k(t;i;k),beta(t;i))

  -- wg(t;i;j) = g(t;i)·wc(t;i;j) + (1 - g(t;i))·w(t-1;i;j)

  -- w(t;i;j) = wg(t;i;j)*s(t;i;j)

  -- w(t;i;j) = exponentiation(w(t;i;j),gamma(t;i)) / summation(exponentiation(w(t;i;j),gamma(t;i)))[j in 0 to N-1]

  -- CONTROL
  -- Sequence the k input state machine.
  p_k_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      k_out_i_enable <= '0';
      k_out_k_enable <= '0';

      -- Control Internal
      index_i_k_in_loop <= ZERO_CONTROL;
      index_k_k_in_loop <= ZERO_CONTROL;

      data_k_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_k_in_fsm_int is

        when STATE_STARTER_K_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            k_out_i_enable <= '1';
            k_out_k_enable <= '1';

            -- Control Internal
            index_i_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= '0';

            -- FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_I;
          else
            -- Control Outputs
            k_out_i_enable <= '0';
            k_out_k_enable <= '0';
          end if;

        when STATE_INPUT_K_IN_I => -- STEP 1

          if ((k_in_i_enable = '1') and (k_in_k_enable = '1')) then
            -- Data Inputs
            matrix_k_in_int(to_integer(unsigned(index_i_k_in_loop)), to_integer(unsigned(index_k_k_in_loop))) <= k_in;

            -- FSM Control
            controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
          end if;

          -- Control Outputs
          k_out_i_enable <= '0';
          k_out_k_enable <= '0';

        when STATE_INPUT_K_IN_K => -- STEP 2

          if (k_in_k_enable = '1') then
            -- Data Inputs
            matrix_k_in_int(to_integer(unsigned(index_i_k_in_loop)), to_integer(unsigned(index_k_k_in_loop))) <= k_in;

            -- FSM Control
            if (unsigned(index_k_k_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_I;
            else
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
            end if;
          end if;

          -- Control Outputs
          k_out_k_enable <= '0';

        when STATE_CLEAN_K_IN_I => -- STEP 3

          if ((unsigned(index_i_k_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            k_out_i_enable <= '1';
            k_out_k_enable <= '1';

            -- Control Internal
            index_i_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= '1';

            -- FSM Control
            controller_k_in_fsm_int <= STATE_STARTER_K_IN;
          elsif ((unsigned(index_i_k_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            k_out_i_enable <= '1';
            k_out_k_enable <= '1';

            -- Control Internal
            index_i_k_in_loop <= std_logic_vector(unsigned(index_i_k_in_loop) + unsigned(ONE_CONTROL));
            index_k_k_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_I;
          end if;

        when STATE_CLEAN_K_IN_K => -- STEP 4

          if (unsigned(index_k_k_in_loop) < unsigned(size_n_in) - unsigned(ONE_CONTROL)) then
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

  -- Sequence the beta input state machine.
  p_beta_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      beta_out_enable <= '0';

      -- Control Internal
      index_i_beta_in_loop <= ZERO_CONTROL;

      data_beta_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_beta_in_fsm_int is

        when STATE_STARTER_BETA_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            beta_out_enable <= '1';

            -- Control Internal
            index_i_beta_in_loop <= ZERO_CONTROL;

            data_beta_in_enable_int <= '0';

            -- FSM Control
            controller_beta_in_fsm_int <= STATE_INPUT_BETA_IN_I;
          else
            -- Control Outputs
            beta_out_enable <= '0';
          end if;

        when STATE_INPUT_BETA_IN_I => -- STEP 1

          if (beta_in_enable = '1') then
            -- Data Inputs
            vector_beta_in_int(to_integer(unsigned(index_i_beta_in_loop))) <= beta_in;

            -- FSM Control
            controller_beta_in_fsm_int <= STATE_CLEAN_BETA_IN_I;
          end if;

          -- Control Outputs
          beta_out_enable <= '0';

        when STATE_CLEAN_BETA_IN_I => -- STEP 2

          if (unsigned(index_i_beta_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            beta_out_enable <= '1';

            -- Control Internal
            index_i_beta_in_loop <= ZERO_CONTROL;

            data_beta_in_enable_int <= '1';

            -- FSM Control
            controller_beta_in_fsm_int <= STATE_STARTER_BETA_IN;
          elsif (unsigned(index_i_beta_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            beta_out_enable <= '1';

            -- Control Internal
            index_i_beta_in_loop <= std_logic_vector(unsigned(index_i_beta_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_beta_in_fsm_int <= STATE_INPUT_BETA_IN_I;
          end if;

        when others =>

          -- FSM Control
          controller_beta_in_fsm_int <= STATE_STARTER_BETA_IN;

      end case;

    end if;

  end process p_beta_in_fsm;

  -- Sequence the g input state machine.
  p_g_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      g_out_enable <= '0';

      -- Control Internal
      index_i_g_in_loop <= ZERO_CONTROL;

      data_g_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_g_in_fsm_int is

        when STATE_STARTER_G_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            g_out_enable <= '1';

            -- Control Internal
            index_i_g_in_loop <= ZERO_CONTROL;

            data_g_in_enable_int <= '0';

            -- FSM Control
            controller_g_in_fsm_int <= STATE_INPUT_G_IN_I;
          else
            -- Control Outputs
            g_out_enable <= '0';
          end if;

        when STATE_INPUT_G_IN_I => -- STEP 1

          if (g_in_enable = '1') then
            -- Data Inputs
            vector_g_in_int(to_integer(unsigned(index_i_g_in_loop))) <= g_in;

            -- FSM Control
            controller_g_in_fsm_int <= STATE_CLEAN_G_IN_I;
          end if;

          -- Control Outputs
          g_out_enable <= '0';

        when STATE_CLEAN_G_IN_I => -- STEP 2

          if (unsigned(index_i_g_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            g_out_enable <= '1';

            -- Control Internal
            index_i_g_in_loop <= ZERO_CONTROL;

            data_g_in_enable_int <= '1';

            -- FSM Control
            controller_g_in_fsm_int <= STATE_STARTER_G_IN;
          elsif (unsigned(index_i_g_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            g_out_enable <= '1';

            -- Control Internal
            index_i_g_in_loop <= std_logic_vector(unsigned(index_i_g_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_g_in_fsm_int <= STATE_INPUT_G_IN_I;
          end if;

        when others =>

          -- FSM Control
          controller_g_in_fsm_int <= STATE_STARTER_G_IN;

      end case;

    end if;

  end process p_g_in_fsm;

  -- Sequence the s input state machine.
  p_s_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      s_out_i_enable <= '0';
      s_out_j_enable <= '0';

      -- Control Internal
      index_i_s_in_loop <= ZERO_CONTROL;
      index_j_s_in_loop <= ZERO_CONTROL;

      data_s_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_s_in_fsm_int is

        when STATE_STARTER_S_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            s_out_i_enable <= '1';
            s_out_j_enable <= '1';

            -- Control Internal
            index_i_s_in_loop <= ZERO_CONTROL;
            index_j_s_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= '0';

            -- FSM Control
            controller_s_in_fsm_int <= STATE_INPUT_S_IN_I;
          else
            -- Control Outputs
            s_out_i_enable <= '0';
            s_out_j_enable <= '0';
          end if;

        when STATE_INPUT_S_IN_I => -- STEP 1

          if ((s_in_i_enable = '1') and (s_in_j_enable = '1')) then
            -- Data Inputs
            matrix_s_in_int(to_integer(unsigned(index_i_s_in_loop)), to_integer(unsigned(index_j_s_in_loop))) <= s_in;

            -- FSM Control
            controller_s_in_fsm_int <= STATE_CLEAN_S_IN_J;
          end if;

          -- Control Outputs
          s_out_i_enable <= '0';
          s_out_j_enable <= '0';

        when STATE_INPUT_S_IN_J => -- STEP 2

          if (s_in_j_enable = '1') then
            -- Data Inputs
            matrix_s_in_int(to_integer(unsigned(index_i_s_in_loop)), to_integer(unsigned(index_j_s_in_loop))) <= s_in;

            -- FSM Control
            if (unsigned(index_j_s_in_loop) = unsigned(size_n_in) - unsigned(ONE_CONTROL)) then
              controller_s_in_fsm_int <= STATE_CLEAN_S_IN_I;
            else
              controller_s_in_fsm_int <= STATE_CLEAN_S_IN_J;
            end if;
          end if;

          -- Control Outputs
          s_out_j_enable <= '0';

        when STATE_CLEAN_S_IN_I => -- STEP 3

          if ((unsigned(index_i_s_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_s_in_loop) = unsigned(size_n_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            s_out_i_enable <= '1';
            s_out_j_enable <= '1';

            -- Control Internal
            index_i_s_in_loop <= ZERO_CONTROL;
            index_j_s_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= '1';

            -- FSM Control
            controller_s_in_fsm_int <= STATE_STARTER_S_IN;
          elsif ((unsigned(index_i_s_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_s_in_loop) = unsigned(size_n_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            s_out_i_enable <= '1';
            s_out_j_enable <= '1';

            -- Control Internal
            index_i_s_in_loop <= std_logic_vector(unsigned(index_i_s_in_loop) + unsigned(ONE_CONTROL));
            index_j_s_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_s_in_fsm_int <= STATE_INPUT_S_IN_I;
          end if;

        when STATE_CLEAN_S_IN_J => -- STEP 4

          if (unsigned(index_j_s_in_loop) < unsigned(size_n_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            s_out_j_enable <= '1';

            -- Control Internal
            index_j_s_in_loop <= std_logic_vector(unsigned(index_j_s_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_s_in_fsm_int <= STATE_INPUT_S_IN_J;
          end if;

        when others =>

          -- FSM Control
          controller_s_in_fsm_int <= STATE_STARTER_S_IN;

      end case;

    end if;

  end process p_s_in_fsm;

  -- Sequence the gamma input state machine.
  p_gamma_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      gamma_out_enable <= '0';

      -- Control Internal
      index_i_gamma_in_loop <= ZERO_CONTROL;

      data_gamma_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_gamma_in_fsm_int is

        when STATE_STARTER_GAMMA_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            gamma_out_enable <= '1';

            -- Control Internal
            index_i_gamma_in_loop <= ZERO_CONTROL;

            data_gamma_in_enable_int <= '0';

            -- FSM Control
            controller_gamma_in_fsm_int <= STATE_INPUT_GAMMA_IN_I;
          else
            -- Control Outputs
            gamma_out_enable <= '0';
          end if;

        when STATE_INPUT_GAMMA_IN_I => -- STEP 1

          if (gamma_in_enable = '1') then
            -- Data Inputs
            vector_gamma_in_int(to_integer(unsigned(index_i_gamma_in_loop))) <= gamma_in;

            -- FSM Control
            controller_gamma_in_fsm_int <= STATE_CLEAN_GAMMA_IN_I;
          end if;

          -- Control Outputs
          gamma_out_enable <= '0';

        when STATE_CLEAN_GAMMA_IN_I => -- STEP 2

          if (unsigned(index_i_gamma_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            gamma_out_enable <= '1';

            -- Control Internal
            index_i_gamma_in_loop <= ZERO_CONTROL;

            data_gamma_in_enable_int <= '1';

            -- FSM Control
            controller_gamma_in_fsm_int <= STATE_STARTER_GAMMA_IN;
          elsif (unsigned(index_i_gamma_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            gamma_out_enable <= '1';

            -- Control Internal
            index_i_gamma_in_loop <= std_logic_vector(unsigned(index_i_gamma_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_gamma_in_fsm_int <= STATE_INPUT_GAMMA_IN_I;
          end if;

        when others =>

          -- FSM Control
          controller_gamma_in_fsm_int <= STATE_STARTER_GAMMA_IN;

      end case;

    end if;

  end process p_gamma_in_fsm;

  -- Sequence the m input state machine.
  p_m_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      m_out_j_enable <= '0';
      m_out_k_enable <= '0';

      -- Control Internal
      index_j_m_in_loop <= ZERO_CONTROL;
      index_k_m_in_loop <= ZERO_CONTROL;

      data_m_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_m_in_fsm_int is

        when STATE_STARTER_M_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            m_out_j_enable <= '1';
            m_out_k_enable <= '1';

            -- Control Internal
            index_j_m_in_loop <= ZERO_CONTROL;
            index_k_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= '0';

            -- FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_J;
          else
            -- Control Outputs
            m_out_j_enable <= '0';
            m_out_k_enable <= '0';
          end if;

        when STATE_INPUT_M_IN_J => -- STEP 1

          if ((m_in_j_enable = '1') and (m_in_k_enable = '1')) then
            -- Data Inputs
            matrix_m_in_int(to_integer(unsigned(index_j_m_in_loop)), to_integer(unsigned(index_k_m_in_loop))) <= m_in;

            -- FSM Control
            controller_m_in_fsm_int <= STATE_CLEAN_M_IN_K;
          end if;

          -- Control Outputs
          m_out_j_enable <= '0';
          m_out_k_enable <= '0';

        when STATE_INPUT_M_IN_K => -- STEP 2

          if (m_in_k_enable = '1') then
            -- Data Inputs
            matrix_m_in_int(to_integer(unsigned(index_j_m_in_loop)), to_integer(unsigned(index_k_m_in_loop))) <= m_in;

            -- FSM Control
            if (unsigned(index_k_m_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_J;
            else
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_K;
            end if;
          end if;

          -- Control Outputs
          m_out_k_enable <= '0';

        when STATE_CLEAN_M_IN_J => -- STEP 3

          if ((unsigned(index_j_m_in_loop) = unsigned(size_n_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_m_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            m_out_j_enable <= '1';
            m_out_k_enable <= '1';

            -- Control Internal
            index_j_m_in_loop <= ZERO_CONTROL;
            index_k_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= '1';

            -- FSM Control
            controller_m_in_fsm_int <= STATE_STARTER_M_IN;
          elsif ((unsigned(index_j_m_in_loop) < unsigned(size_n_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_m_in_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            m_out_j_enable <= '1';
            m_out_k_enable <= '1';

            -- Control Internal
            index_j_m_in_loop <= std_logic_vector(unsigned(index_j_m_in_loop) + unsigned(ONE_CONTROL));
            index_k_m_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_J;
          end if;

        when STATE_CLEAN_M_IN_K => -- STEP 4

          if (unsigned(index_k_m_in_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            m_out_k_enable <= '1';

            -- Control Internal
            index_k_m_in_loop <= std_logic_vector(unsigned(index_k_m_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_K;
          end if;

        when others =>

          -- FSM Control
          controller_m_in_fsm_int <= STATE_STARTER_M_IN;

      end case;

    end if;

  end process p_m_in_fsm;

  -- Sequence the w input state machine.
  p_w_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      w_out_i_enable_w_in_driver <= '0';
      w_out_j_enable_w_in_driver <= '0';

      -- Control Internal
      index_i_w_in_loop <= ZERO_CONTROL;
      index_j_w_in_loop <= ZERO_CONTROL;

      data_w_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_w_in_fsm_int is

        when STATE_STARTER_W_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            w_out_i_enable_w_in_driver <= '1';
            w_out_j_enable_w_in_driver <= '1';

            -- Control Internal
            index_i_w_in_loop <= ZERO_CONTROL;
            index_j_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= '0';

            -- FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_I;
          else
            -- Control Outputs
            w_out_i_enable_w_in_driver <= '0';
            w_out_j_enable_w_in_driver <= '0';
          end if;

        when STATE_INPUT_W_IN_I => -- STEP 1

          if ((w_in_i_enable = '1') and (w_in_j_enable = '1')) then
            -- Data Inputs
            matrix_w_in_int(to_integer(unsigned(index_i_w_in_loop)), to_integer(unsigned(index_j_w_in_loop))) <= w_in;

            -- FSM Control
            controller_w_in_fsm_int <= STATE_CLEAN_W_IN_J;
          end if;

          -- Control Outputs
          w_out_i_enable_w_in_driver <= '0';
          w_out_j_enable_w_in_driver <= '0';

        when STATE_INPUT_W_IN_J => -- STEP 2

          if (w_in_j_enable = '1') then
            -- Data Inputs
            matrix_w_in_int(to_integer(unsigned(index_i_w_in_loop)), to_integer(unsigned(index_j_w_in_loop))) <= w_in;

            -- FSM Control
            if (unsigned(index_j_w_in_loop) = unsigned(size_n_in) - unsigned(ONE_CONTROL)) then
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_I;
            else
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_J;
            end if;
          end if;

          -- Control Outputs
          w_out_j_enable_w_in_driver <= '0';

        when STATE_CLEAN_W_IN_I => -- STEP 3

          if ((unsigned(index_i_w_in_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_w_in_loop) = unsigned(size_n_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            w_out_i_enable_w_in_driver <= '1';
            w_out_j_enable_w_in_driver <= '1';

            -- Control Internal
            index_i_w_in_loop <= ZERO_CONTROL;
            index_j_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= '1';

            -- FSM Control
            controller_w_in_fsm_int <= STATE_STARTER_W_IN;
          elsif ((unsigned(index_i_w_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_w_in_loop) = unsigned(size_n_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            w_out_i_enable_w_in_driver <= '1';
            w_out_j_enable_w_in_driver <= '1';

            -- Control Internal
            index_i_w_in_loop <= std_logic_vector(unsigned(index_i_w_in_loop) + unsigned(ONE_CONTROL));
            index_j_w_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_I;
          end if;

        when STATE_CLEAN_W_IN_J => -- STEP 4

          if (unsigned(index_j_w_in_loop) < unsigned(size_n_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            w_out_j_enable_w_in_driver <= '1';

            -- Control Internal
            index_j_w_in_loop <= std_logic_vector(unsigned(index_j_w_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_J;
          end if;

        when others =>

          -- FSM Control
          controller_w_in_fsm_int <= STATE_STARTER_W_IN;

      end case;

    end if;

  end process p_w_in_fsm;

  -- Sequence the w output state machine.
  p_w_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      w_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      w_out_i_enable_w_out_driver <= '0';
      w_out_j_enable_w_out_driver <= '0';

      -- Control Internal
      index_i_w_out_loop <= ZERO_CONTROL;
      index_k_w_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_w_out_fsm_int is

        when STATE_STARTER_W_OUT => -- STEP 0

          if (data_k_in_enable_int = '1' and data_beta_in_enable_int = '1' and data_g_in_enable_int = '1' and data_s_in_enable_int = '1' and data_gamma_in_enable_int = '1' and data_m_in_enable_int = '1' and data_w_in_enable_int = '1') then
            -- Data Internal
            matrix_w_out_int <= function_model_addressing (
                                                           size_r_in          => size_r_in,
                                                           size_n_in          => size_n_in,
                                                           size_w_in          => size_w_in,

                                                           matrix_k_input     => matrix_k_in_int,
                                                           vector_beta_input  => vector_beta_in_int,
                                                           vector_g_input     => vector_g_in_int,
                                                           matrix_s_input     => matrix_s_in_int,
                                                           vector_gamma_input => vector_gamma_in_int,

                                                           matrix_m_input     => matrix_m_in_int,

                                                           matrix_w_input     => matrix_w_in_int
                                                         );

            -- Control Internal
            index_i_w_out_loop <= ZERO_CONTROL;
            index_k_w_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_I;
          end if;

        when STATE_CLEAN_W_OUT_I => -- STEP 1

          -- Control Outputs
          w_out_i_enable_w_out_driver <= '0';
          w_out_j_enable_w_out_driver <= '0';

          -- FSM Control
          controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_K;

        when STATE_CLEAN_W_OUT_K => -- STEP 2

          -- Control Outputs
          w_out_j_enable_w_out_driver <= '0';

          -- FSM Control
          if (unsigned(index_k_w_out_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_I;
          else
            controller_w_out_fsm_int <= STATE_OUTPUT_W_OUT_K;
          end if;

        when STATE_OUTPUT_W_OUT_I => -- STEP 3

          if ((unsigned(index_i_w_out_loop) = unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_w_out_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            w_out <= matrix_w_out_int(to_integer(unsigned(index_i_w_out_loop)), to_integer(unsigned(index_k_w_out_loop)));

            -- Control Outputs
            ready <= '1';

            w_out_i_enable_w_out_driver <= '1';
            w_out_j_enable_w_out_driver <= '1';

            -- Control Internal
            index_i_w_out_loop <= ZERO_CONTROL;
            index_k_w_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_out_fsm_int <= STATE_STARTER_W_OUT;
          elsif ((unsigned(index_i_w_out_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_w_out_loop) = unsigned(size_w_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            w_out <= matrix_w_out_int(to_integer(unsigned(index_i_w_out_loop)), to_integer(unsigned(index_k_w_out_loop)));

            -- Control Outputs
            w_out_i_enable_w_out_driver <= '1';
            w_out_j_enable_w_out_driver <= '1';

            -- Control Internal
            index_i_w_out_loop <= std_logic_vector(unsigned(index_i_w_out_loop) + unsigned(ONE_CONTROL));
            index_k_w_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_I;
          end if;

        when STATE_OUTPUT_W_OUT_K => -- STEP 4

          if (unsigned(index_k_w_out_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            w_out <= matrix_w_out_int(to_integer(unsigned(index_i_w_out_loop)), to_integer(unsigned(index_k_w_out_loop)));

            -- Control Outputs
            w_out_j_enable_w_out_driver <= '1';

            -- Control Internal
            index_k_w_out_loop <= std_logic_vector(unsigned(index_k_w_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_w_out_fsm_int <= STATE_CLEAN_W_OUT_K;
          end if;

        when others =>

          -- FSM Control
          controller_w_out_fsm_int <= STATE_STARTER_W_OUT;

      end case;

    end if;

  end process p_w_out_fsm;

end architecture model_addressing_architecture;
