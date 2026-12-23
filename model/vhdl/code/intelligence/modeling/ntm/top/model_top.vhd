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

-- Coordinate NTM frame loading, memory access, controller updates and the final Y stream.

entity model_top is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer                  := 64;
    CONTROL_SIZE : integer                  := 4;
    SIZE_T       : integer range 2 to 65535 := 3;
    USE_LSTM     : boolean                  := false
  );
  port (
    -- GLOBAL
    -- Clock and reset for the top.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the top.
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

    u_in_l_enable : in    std_logic; -- for l in 0 to L-1
    u_in_p_enable : in    std_logic; -- for p in 0 to L-1

    u_out_l_enable : out   std_logic; -- for l in 0 to L-1
    u_out_p_enable : out   std_logic; -- for p in 0 to L-1

    v_in_l_enable : in    std_logic; -- for l in 0 to L-1
    v_in_s_enable : in    std_logic; -- for s in 0 to S-1

    v_out_l_enable : out   std_logic; -- for l in 0 to L-1
    v_out_s_enable : out   std_logic; -- for s in 0 to S-1

    d_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    d_in_l_enable : in    std_logic; -- for l in 0 to L-1
    d_in_m_enable : in    std_logic; -- for m in 0 to M-1

    d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    d_out_l_enable : out   std_logic; -- for l in 0 to L-1
    d_out_m_enable : out   std_logic; -- for m in 0 to M-1

    b_in_enable : in    std_logic; -- for l in 0 to L-1

    b_out_enable : out   std_logic; -- for l in 0 to L-1

    x_in_enable : in    std_logic; -- for x in 0 to X-1

    x_out_enable : out   std_logic; -- for x in 0 to X-1

    p_in_i_enable : in    std_logic; -- for i in 0 to R-1
    p_in_y_enable : in    std_logic; -- for y in 0 to Y-1
    p_in_k_enable : in    std_logic; -- for k in 0 to W-1

    p_out_i_enable : out   std_logic; -- for i in 0 to R-1
    p_out_y_enable : out   std_logic; -- for y in 0 to Y-1
    p_out_k_enable : out   std_logic; -- for k in 0 to W-1

    q_in_y_enable : in    std_logic; -- for y in 0 to Y-1
    q_in_l_enable : in    std_logic; -- for l in 0 to L-1

    q_out_y_enable : out   std_logic; -- for y in 0 to Y-1
    q_out_l_enable : out   std_logic; -- for l in 0 to L-1

    y_out_enable : out   std_logic; -- for y in 0 to Y-1

    -- DATA
    -- Dimension limits for the top.
    size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the W channel.
    w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Input data for the X channel.
    x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Input data for the P channel.
    p_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the Y channel.
    y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_top;

-- Internal datapath and control for the top.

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

  type input_fsm_t is (STATE_IDLE, STATE_INPUT, STATE_REQUEST);

  -- Legal phases of the controller y output sequence.

  type controller_y_out_fsm_t is (
    STATE_STARTER_Y_OUT, -- STEP 0
    STATE_CLEAN_Y_OUT_Y, -- STEP 1
    STATE_OUTPUT_Y_OUT_Y -- STEP 2
  );

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Size
  -- Dimension limits for the top.
  signal size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Finite State Machine
  signal controller_w_in_fsm_int : input_fsm_t;
  signal controller_k_in_fsm_int : input_fsm_t;
  signal controller_u_in_fsm_int : input_fsm_t;
  signal controller_v_in_fsm_int : input_fsm_t;
  signal controller_d_in_fsm_int : input_fsm_t;
  signal controller_b_in_fsm_int : input_fsm_t;

  -- Current phase of the controller x in.
  signal controller_x_in_fsm_int : input_fsm_t;

  -- Current phase of the controller p in.
  signal controller_p_in_fsm_int : input_fsm_t;
  signal controller_q_in_fsm_int : input_fsm_t;

  -- Current phase of the controller y output.
  signal controller_y_out_fsm_int : controller_y_out_fsm_t;

  -- Local storage for computing.
  signal computing : std_logic;

  -- Buffer
  -- Working values for matrix w input internal.
  signal matrix_w_in_int : matrix_buffer_t;
  signal tensor_k_in_int : tensor_buffer_t;
  signal matrix_u_in_int : matrix_buffer_t;
  signal matrix_v_in_int : ntm_v_buffer_t;
  signal tensor_d_in_int : ntm_d_buffer_t;
  signal vector_b_in_int : vector_buffer_t;

  -- Local storage for vector x input internal.
  signal vector_x_in_int : vector_buffer_t;

  -- Working values for tensor p input internal.
  signal tensor_p_in_int : tensor_buffer_t;
  signal matrix_q_in_int : matrix_buffer_t;

  -- Local storage for vector y output internal.
  signal vector_y_out_int : vector_buffer_t;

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

  -- Position counters for i p input loop.
  signal index_i_p_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_y_p_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_p_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for y q input loop.
  signal index_y_q_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_l_q_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for y y output loop.
  signal index_y_y_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Enable transfers on the data w in path.
  signal data_w_in_enable_int : std_logic;
  signal data_k_in_enable_int : std_logic;
  signal data_u_in_enable_int : std_logic;
  signal data_v_in_enable_int : std_logic;
  signal data_d_in_enable_int : std_logic;
  signal data_b_in_enable_int : std_logic;

  -- Enable transfers on the data x in path.
  signal data_x_in_enable_int : std_logic;

  -- Enable transfers on the data p in path.
  signal data_p_in_enable_int : std_logic;
  signal data_q_in_enable_int : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- SIZE
  -- ARITHMETIC M: [RHO] = N + W + 3
  size_m_in <= std_logic_vector(unsigned(size_n_in) + unsigned(size_w_in) + to_unsigned(3, CONTROL_SIZE));

  -- ARITHMETIC S: [XI] = 2·W
  size_s_in <= std_logic_vector(unsigned(size_w_in) + unsigned(size_w_in));

  -- W_IN [L,X], X varies fastest
  p_w_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      controller_w_in_fsm_int <= STATE_IDLE;
      w_out_x_enable          <= '0';
      w_out_l_enable          <= '0';
      data_w_in_enable_int    <= '0';
      index_x_w_in_loop       <= ZERO_CONTROL;
      index_l_w_in_loop       <= ZERO_CONTROL;
    elsif rising_edge(clk) then
      w_out_x_enable <= '0';
      w_out_l_enable <= '0';

      case controller_w_in_fsm_int is

        when STATE_IDLE =>

          if (start = '1') then
            index_x_w_in_loop       <= ZERO_CONTROL;
            index_l_w_in_loop       <= ZERO_CONTROL;
            w_out_x_enable          <= '1';
            w_out_l_enable          <= '1';
            data_w_in_enable_int    <= '0';
            controller_w_in_fsm_int <= STATE_INPUT;
          end if;

        when STATE_INPUT =>

          if ((w_in_l_enable = '1' or index_x_w_in_loop /= ZERO_CONTROL) and (w_in_x_enable = '1')) then
            matrix_w_in_int(to_integer(unsigned(index_l_w_in_loop)), to_integer(unsigned(index_x_w_in_loop))) <= w_in;
            controller_w_in_fsm_int                                                                           <= STATE_REQUEST;
          end if;

        when STATE_REQUEST =>

          if (unsigned(index_x_w_in_loop) < unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            index_x_w_in_loop       <= std_logic_vector(unsigned(index_x_w_in_loop) + unsigned(ONE_CONTROL));
            w_out_x_enable          <= '1';
            controller_w_in_fsm_int <= STATE_INPUT;
          elsif (unsigned(index_l_w_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            index_l_w_in_loop       <= std_logic_vector(unsigned(index_l_w_in_loop) + unsigned(ONE_CONTROL));
            index_x_w_in_loop       <= ZERO_CONTROL;
            w_out_l_enable          <= '1';
            w_out_x_enable          <= '1';
            controller_w_in_fsm_int <= STATE_INPUT;
          else
            data_w_in_enable_int    <= '1';
            controller_w_in_fsm_int <= STATE_IDLE;
          end if;

      end case;

    end if;

  end process p_w_in_fsm;

  -- K_IN [I,L,K]
  -- Sequence the k input state machine.
  p_k_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      controller_k_in_fsm_int <= STATE_IDLE;
      k_out_i_enable          <= '0';
      k_out_l_enable          <= '0';
      k_out_k_enable          <= '0';
      data_k_in_enable_int    <= '0';
      index_i_k_in_loop       <= ZERO_CONTROL;
      index_l_k_in_loop       <= ZERO_CONTROL;
      index_k_k_in_loop       <= ZERO_CONTROL;
    elsif rising_edge(clk) then
      k_out_i_enable <= '0';
      k_out_l_enable <= '0';
      k_out_k_enable <= '0';

      case controller_k_in_fsm_int is

        when STATE_IDLE =>

          if (start = '1') then
            index_i_k_in_loop       <= ZERO_CONTROL;
            index_l_k_in_loop       <= ZERO_CONTROL;
            index_k_k_in_loop       <= ZERO_CONTROL;
            k_out_i_enable          <= '1';
            k_out_l_enable          <= '1';
            k_out_k_enable          <= '1';
            data_k_in_enable_int    <= '0';
            controller_k_in_fsm_int <= STATE_INPUT;
          end if;

        when STATE_INPUT =>

          if ((k_in_i_enable = '1' or index_l_k_in_loop /= ZERO_CONTROL or index_k_k_in_loop /= ZERO_CONTROL) and (k_in_l_enable = '1' or index_k_k_in_loop /= ZERO_CONTROL) and (k_in_k_enable = '1')) then
            tensor_k_in_int(to_integer(unsigned(index_i_k_in_loop)), to_integer(unsigned(index_l_k_in_loop)), to_integer(unsigned(index_k_k_in_loop))) <= k_in;
            controller_k_in_fsm_int                                                                                                                    <= STATE_REQUEST;
          end if;

        when STATE_REQUEST =>

          if (unsigned(index_k_k_in_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            index_k_k_in_loop       <= std_logic_vector(unsigned(index_k_k_in_loop) + unsigned(ONE_CONTROL));
            k_out_k_enable          <= '1';
            controller_k_in_fsm_int <= STATE_INPUT;
          elsif (unsigned(index_l_k_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            index_l_k_in_loop       <= std_logic_vector(unsigned(index_l_k_in_loop) + unsigned(ONE_CONTROL));
            index_k_k_in_loop       <= ZERO_CONTROL;
            k_out_l_enable          <= '1';
            k_out_k_enable          <= '1';
            controller_k_in_fsm_int <= STATE_INPUT;
          elsif (unsigned(index_i_k_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
            index_i_k_in_loop       <= std_logic_vector(unsigned(index_i_k_in_loop) + unsigned(ONE_CONTROL));
            index_l_k_in_loop       <= ZERO_CONTROL;
            index_k_k_in_loop       <= ZERO_CONTROL;
            k_out_i_enable          <= '1';
            k_out_l_enable          <= '1';
            k_out_k_enable          <= '1';
            controller_k_in_fsm_int <= STATE_INPUT;
          else
            data_k_in_enable_int    <= '1';
            controller_k_in_fsm_int <= STATE_IDLE;
          end if;

      end case;

    end if;

  end process p_k_in_fsm;

  -- U_IN [L,P]
  -- Sequence the u input state machine.
  p_u_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      controller_u_in_fsm_int <= STATE_IDLE;
      u_out_l_enable          <= '0';
      u_out_p_enable          <= '0';
      data_u_in_enable_int    <= '0';
      index_l_u_in_loop       <= ZERO_CONTROL;
      index_p_u_in_loop       <= ZERO_CONTROL;
    elsif rising_edge(clk) then
      u_out_l_enable <= '0';
      u_out_p_enable <= '0';

      case controller_u_in_fsm_int is

        when STATE_IDLE =>

          if (start = '1') then
            index_l_u_in_loop       <= ZERO_CONTROL;
            index_p_u_in_loop       <= ZERO_CONTROL;
            u_out_l_enable          <= '1';
            u_out_p_enable          <= '1';
            data_u_in_enable_int    <= '0';
            controller_u_in_fsm_int <= STATE_INPUT;
          end if;

        when STATE_INPUT =>

          if ((u_in_l_enable = '1' or index_p_u_in_loop /= ZERO_CONTROL) and (u_in_p_enable = '1')) then
            matrix_u_in_int(to_integer(unsigned(index_l_u_in_loop)), to_integer(unsigned(index_p_u_in_loop))) <= u_in;
            controller_u_in_fsm_int                                                                           <= STATE_REQUEST;
          end if;

        when STATE_REQUEST =>

          if (unsigned(index_p_u_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            index_p_u_in_loop       <= std_logic_vector(unsigned(index_p_u_in_loop) + unsigned(ONE_CONTROL));
            u_out_p_enable          <= '1';
            controller_u_in_fsm_int <= STATE_INPUT;
          elsif (unsigned(index_l_u_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            index_l_u_in_loop       <= std_logic_vector(unsigned(index_l_u_in_loop) + unsigned(ONE_CONTROL));
            index_p_u_in_loop       <= ZERO_CONTROL;
            u_out_l_enable          <= '1';
            u_out_p_enable          <= '1';
            controller_u_in_fsm_int <= STATE_INPUT;
          else
            data_u_in_enable_int    <= '1';
            controller_u_in_fsm_int <= STATE_IDLE;
          end if;

      end case;

    end if;

  end process p_u_in_fsm;

  -- V_IN [L,S]
  -- Sequence the v input state machine.
  p_v_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      controller_v_in_fsm_int <= STATE_IDLE;
      v_out_l_enable          <= '0';
      v_out_s_enable          <= '0';
      data_v_in_enable_int    <= '0';
      index_l_v_in_loop       <= ZERO_CONTROL;
      index_s_v_in_loop       <= ZERO_CONTROL;
    elsif rising_edge(clk) then
      v_out_l_enable <= '0';
      v_out_s_enable <= '0';

      case controller_v_in_fsm_int is

        when STATE_IDLE =>

          if (start = '1') then
            index_l_v_in_loop       <= ZERO_CONTROL;
            index_s_v_in_loop       <= ZERO_CONTROL;
            v_out_l_enable          <= '1';
            v_out_s_enable          <= '1';
            data_v_in_enable_int    <= '0';
            controller_v_in_fsm_int <= STATE_INPUT;
          end if;

        when STATE_INPUT =>

          if ((v_in_l_enable = '1' or index_s_v_in_loop /= ZERO_CONTROL) and (v_in_s_enable = '1')) then
            matrix_v_in_int(to_integer(unsigned(index_l_v_in_loop)), to_integer(unsigned(index_s_v_in_loop))) <= v_in;
            controller_v_in_fsm_int                                                                           <= STATE_REQUEST;
          end if;

        when STATE_REQUEST =>

          if (unsigned(index_s_v_in_loop) < unsigned(size_s_in) - unsigned(ONE_CONTROL)) then
            index_s_v_in_loop       <= std_logic_vector(unsigned(index_s_v_in_loop) + unsigned(ONE_CONTROL));
            v_out_s_enable          <= '1';
            controller_v_in_fsm_int <= STATE_INPUT;
          elsif (unsigned(index_l_v_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            index_l_v_in_loop       <= std_logic_vector(unsigned(index_l_v_in_loop) + unsigned(ONE_CONTROL));
            index_s_v_in_loop       <= ZERO_CONTROL;
            v_out_l_enable          <= '1';
            v_out_s_enable          <= '1';
            controller_v_in_fsm_int <= STATE_INPUT;
          else
            data_v_in_enable_int    <= '1';
            controller_v_in_fsm_int <= STATE_IDLE;
          end if;

      end case;

    end if;

  end process p_v_in_fsm;

  -- D_IN [I,L,M]
  -- Sequence the d input state machine.
  p_d_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      controller_d_in_fsm_int <= STATE_IDLE;
      d_out_i_enable          <= '0';
      d_out_l_enable          <= '0';
      d_out_m_enable          <= '0';
      data_d_in_enable_int    <= '0';
      index_i_d_in_loop       <= ZERO_CONTROL;
      index_l_d_in_loop       <= ZERO_CONTROL;
      index_m_d_in_loop       <= ZERO_CONTROL;
    elsif rising_edge(clk) then
      d_out_i_enable <= '0';
      d_out_l_enable <= '0';
      d_out_m_enable <= '0';

      case controller_d_in_fsm_int is

        when STATE_IDLE =>

          if (start = '1') then
            index_i_d_in_loop       <= ZERO_CONTROL;
            index_l_d_in_loop       <= ZERO_CONTROL;
            index_m_d_in_loop       <= ZERO_CONTROL;
            d_out_i_enable          <= '1';
            d_out_l_enable          <= '1';
            d_out_m_enable          <= '1';
            data_d_in_enable_int    <= '0';
            controller_d_in_fsm_int <= STATE_INPUT;
          end if;

        when STATE_INPUT =>

          if ((d_in_i_enable = '1' or index_l_d_in_loop /= ZERO_CONTROL or index_m_d_in_loop /= ZERO_CONTROL) and (d_in_l_enable = '1' or index_m_d_in_loop /= ZERO_CONTROL) and (d_in_m_enable = '1')) then
            tensor_d_in_int(to_integer(unsigned(index_i_d_in_loop)), to_integer(unsigned(index_l_d_in_loop)), to_integer(unsigned(index_m_d_in_loop))) <= d_in;
            controller_d_in_fsm_int                                                                                                                    <= STATE_REQUEST;
          end if;

        when STATE_REQUEST =>

          if (unsigned(index_m_d_in_loop) < unsigned(size_m_in) - unsigned(ONE_CONTROL)) then
            index_m_d_in_loop       <= std_logic_vector(unsigned(index_m_d_in_loop) + unsigned(ONE_CONTROL));
            d_out_m_enable          <= '1';
            controller_d_in_fsm_int <= STATE_INPUT;
          elsif (unsigned(index_l_d_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            index_l_d_in_loop       <= std_logic_vector(unsigned(index_l_d_in_loop) + unsigned(ONE_CONTROL));
            index_m_d_in_loop       <= ZERO_CONTROL;
            d_out_l_enable          <= '1';
            d_out_m_enable          <= '1';
            controller_d_in_fsm_int <= STATE_INPUT;
          elsif (unsigned(index_i_d_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
            index_i_d_in_loop       <= std_logic_vector(unsigned(index_i_d_in_loop) + unsigned(ONE_CONTROL));
            index_l_d_in_loop       <= ZERO_CONTROL;
            index_m_d_in_loop       <= ZERO_CONTROL;
            d_out_i_enable          <= '1';
            d_out_l_enable          <= '1';
            d_out_m_enable          <= '1';
            controller_d_in_fsm_int <= STATE_INPUT;
          else
            data_d_in_enable_int    <= '1';
            controller_d_in_fsm_int <= STATE_IDLE;
          end if;

      end case;

    end if;

  end process p_d_in_fsm;

  -- B_IN [L]
  -- Sequence the b input state machine.
  p_b_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      controller_b_in_fsm_int <= STATE_IDLE;
      b_out_enable            <= '0';
      data_b_in_enable_int    <= '0';
      index_l_b_in_loop       <= ZERO_CONTROL;
    elsif rising_edge(clk) then
      b_out_enable <= '0';

      case controller_b_in_fsm_int is

        when STATE_IDLE =>

          if (start = '1') then
            index_l_b_in_loop       <= ZERO_CONTROL;
            b_out_enable            <= '1';
            data_b_in_enable_int    <= '0';
            controller_b_in_fsm_int <= STATE_INPUT;
          end if;

        when STATE_INPUT =>

          if ((b_in_enable = '1')) then
            vector_b_in_int(to_integer(unsigned(index_l_b_in_loop))) <= b_in;
            controller_b_in_fsm_int                                  <= STATE_REQUEST;
          end if;

        when STATE_REQUEST =>

          if (unsigned(index_l_b_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            index_l_b_in_loop       <= std_logic_vector(unsigned(index_l_b_in_loop) + unsigned(ONE_CONTROL));
            b_out_enable            <= '1';
            controller_b_in_fsm_int <= STATE_INPUT;
          else
            data_b_in_enable_int    <= '1';
            controller_b_in_fsm_int <= STATE_IDLE;
          end if;

      end case;

    end if;

  end process p_b_in_fsm;

  -- X_IN [X]
  -- Sequence the x input state machine.
  p_x_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      controller_x_in_fsm_int <= STATE_IDLE;
      x_out_enable            <= '0';
      data_x_in_enable_int    <= '0';
      index_x_x_in_loop       <= ZERO_CONTROL;
    elsif rising_edge(clk) then
      x_out_enable <= '0';

      case controller_x_in_fsm_int is

        when STATE_IDLE =>

          if (start = '1') then
            index_x_x_in_loop       <= ZERO_CONTROL;
            x_out_enable            <= '1';
            data_x_in_enable_int    <= '0';
            controller_x_in_fsm_int <= STATE_INPUT;
          end if;

        when STATE_INPUT =>

          if ((x_in_enable = '1')) then
            vector_x_in_int(to_integer(unsigned(index_x_x_in_loop))) <= x_in;
            controller_x_in_fsm_int                                  <= STATE_REQUEST;
          end if;

        when STATE_REQUEST =>

          if (unsigned(index_x_x_in_loop) < unsigned(size_x_in) - unsigned(ONE_CONTROL)) then
            index_x_x_in_loop       <= std_logic_vector(unsigned(index_x_x_in_loop) + unsigned(ONE_CONTROL));
            x_out_enable            <= '1';
            controller_x_in_fsm_int <= STATE_INPUT;
          else
            data_x_in_enable_int    <= '1';
            controller_x_in_fsm_int <= STATE_IDLE;
          end if;

      end case;

    end if;

  end process p_x_in_fsm;

  -- P_IN [I,Y,K]
  -- Sequence the in state machine.
  p_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      controller_p_in_fsm_int <= STATE_IDLE;
      p_out_i_enable          <= '0';
      p_out_y_enable          <= '0';
      p_out_k_enable          <= '0';
      data_p_in_enable_int    <= '0';
      index_i_p_in_loop       <= ZERO_CONTROL;
      index_y_p_in_loop       <= ZERO_CONTROL;
      index_k_p_in_loop       <= ZERO_CONTROL;
    elsif rising_edge(clk) then
      p_out_i_enable <= '0';
      p_out_y_enable <= '0';
      p_out_k_enable <= '0';

      case controller_p_in_fsm_int is

        when STATE_IDLE =>

          if (start = '1') then
            index_i_p_in_loop       <= ZERO_CONTROL;
            index_y_p_in_loop       <= ZERO_CONTROL;
            index_k_p_in_loop       <= ZERO_CONTROL;
            p_out_i_enable          <= '1';
            p_out_y_enable          <= '1';
            p_out_k_enable          <= '1';
            data_p_in_enable_int    <= '0';
            controller_p_in_fsm_int <= STATE_INPUT;
          end if;

        when STATE_INPUT =>

          if ((p_in_i_enable = '1' or index_y_p_in_loop /= ZERO_CONTROL or index_k_p_in_loop /= ZERO_CONTROL) and (p_in_y_enable = '1' or index_k_p_in_loop /= ZERO_CONTROL) and (p_in_k_enable = '1')) then
            tensor_p_in_int(to_integer(unsigned(index_i_p_in_loop)), to_integer(unsigned(index_y_p_in_loop)), to_integer(unsigned(index_k_p_in_loop))) <= p_in;
            controller_p_in_fsm_int                                                                                                                    <= STATE_REQUEST;
          end if;

        when STATE_REQUEST =>

          if (unsigned(index_k_p_in_loop) < unsigned(size_w_in) - unsigned(ONE_CONTROL)) then
            index_k_p_in_loop       <= std_logic_vector(unsigned(index_k_p_in_loop) + unsigned(ONE_CONTROL));
            p_out_k_enable          <= '1';
            controller_p_in_fsm_int <= STATE_INPUT;
          elsif (unsigned(index_y_p_in_loop) < unsigned(size_y_in) - unsigned(ONE_CONTROL)) then
            index_y_p_in_loop       <= std_logic_vector(unsigned(index_y_p_in_loop) + unsigned(ONE_CONTROL));
            index_k_p_in_loop       <= ZERO_CONTROL;
            p_out_y_enable          <= '1';
            p_out_k_enable          <= '1';
            controller_p_in_fsm_int <= STATE_INPUT;
          elsif (unsigned(index_i_p_in_loop) < unsigned(size_r_in) - unsigned(ONE_CONTROL)) then
            index_i_p_in_loop       <= std_logic_vector(unsigned(index_i_p_in_loop) + unsigned(ONE_CONTROL));
            index_y_p_in_loop       <= ZERO_CONTROL;
            index_k_p_in_loop       <= ZERO_CONTROL;
            p_out_i_enable          <= '1';
            p_out_y_enable          <= '1';
            p_out_k_enable          <= '1';
            controller_p_in_fsm_int <= STATE_INPUT;
          else
            data_p_in_enable_int    <= '1';
            controller_p_in_fsm_int <= STATE_IDLE;
          end if;

      end case;

    end if;

  end process p_in_fsm;

  -- Q_IN [Y,L]
  -- Sequence the q input state machine.
  p_q_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      controller_q_in_fsm_int <= STATE_IDLE;
      q_out_y_enable          <= '0';
      q_out_l_enable          <= '0';
      data_q_in_enable_int    <= '0';
      index_y_q_in_loop       <= ZERO_CONTROL;
      index_l_q_in_loop       <= ZERO_CONTROL;
    elsif rising_edge(clk) then
      q_out_y_enable <= '0';
      q_out_l_enable <= '0';

      case controller_q_in_fsm_int is

        when STATE_IDLE =>

          if (start = '1') then
            index_y_q_in_loop       <= ZERO_CONTROL;
            index_l_q_in_loop       <= ZERO_CONTROL;
            q_out_y_enable          <= '1';
            q_out_l_enable          <= '1';
            data_q_in_enable_int    <= '0';
            controller_q_in_fsm_int <= STATE_INPUT;
          end if;

        when STATE_INPUT =>

          if ((q_in_y_enable = '1' or index_l_q_in_loop /= ZERO_CONTROL) and (q_in_l_enable = '1')) then
            matrix_q_in_int(to_integer(unsigned(index_y_q_in_loop)), to_integer(unsigned(index_l_q_in_loop))) <= q_in;
            controller_q_in_fsm_int                                                                           <= STATE_REQUEST;
          end if;

        when STATE_REQUEST =>

          if (unsigned(index_l_q_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            index_l_q_in_loop       <= std_logic_vector(unsigned(index_l_q_in_loop) + unsigned(ONE_CONTROL));
            q_out_l_enable          <= '1';
            controller_q_in_fsm_int <= STATE_INPUT;
          elsif (unsigned(index_y_q_in_loop) < unsigned(size_y_in) - unsigned(ONE_CONTROL)) then
            index_y_q_in_loop       <= std_logic_vector(unsigned(index_y_q_in_loop) + unsigned(ONE_CONTROL));
            index_l_q_in_loop       <= ZERO_CONTROL;
            q_out_y_enable          <= '1';
            q_out_l_enable          <= '1';
            controller_q_in_fsm_int <= STATE_INPUT;
          else
            data_q_in_enable_int    <= '1';
            controller_q_in_fsm_int <= STATE_IDLE;
          end if;

      end case;

    end if;

  end process p_q_in_fsm;

  -- Sequence the y output state machine.
  p_y_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;
      computing                <= '0';

      -- Data Outputs
      y_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      y_out_enable <= '0';

      -- Control Internal
      index_y_y_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then
      ready        <= '0';
      y_out_enable <= '0';

      case controller_y_out_fsm_int is

        when STATE_STARTER_Y_OUT => -- STEP 0

          if (start = '1') then
            computing <= '1';
          elsif (computing = '1' and data_w_in_enable_int = '1' and data_k_in_enable_int = '1' and data_u_in_enable_int = '1' and
                 data_v_in_enable_int = '1' and data_d_in_enable_int = '1' and data_b_in_enable_int = '1' and
                 data_x_in_enable_int = '1' and data_p_in_enable_int = '1' and data_q_in_enable_int = '1') then
            computing <= '0';
            -- Control Internal
            vector_y_out_int <= function_model_top (
                                                    size_t_in      => std_logic_vector(to_unsigned(SIZE_T, 16)),
                                                    use_lstm       => USE_LSTM,
                                                    size_x_in      => size_x_in,
                                                    size_y_in      => size_y_in,
                                                    size_n_in      => size_n_in,
                                                    size_w_in      => size_w_in,
                                                    size_l_in      => size_l_in,
                                                    size_r_in      => size_r_in,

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
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_Y;
          end if;

        when STATE_CLEAN_Y_OUT_Y => -- STEP 1

          -- Control Outputs
          y_out_enable <= '0';

          -- FSM Control
          controller_y_out_fsm_int <= STATE_OUTPUT_Y_OUT_Y;

        when STATE_OUTPUT_Y_OUT_Y => -- STEP 2

          if (unsigned(index_y_y_out_loop) = unsigned(size_y_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            y_out <= vector_y_out_int(to_integer(unsigned(index_y_y_out_loop)));

            -- Control Outputs
            ready <= '1';

            y_out_enable <= '1';

            -- Control Internal
            index_y_y_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;
          elsif (unsigned(index_y_y_out_loop) < unsigned(size_y_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            y_out <= vector_y_out_int(to_integer(unsigned(index_y_y_out_loop)));

            -- Control Outputs
            y_out_enable <= '1';

            -- Control Internal
            index_y_y_out_loop <= std_logic_vector(unsigned(index_y_y_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_y_out_fsm_int <= STATE_CLEAN_Y_OUT_Y;
          end if;

        when others =>

          -- FSM Control
          controller_y_out_fsm_int <= STATE_STARTER_Y_OUT;

      end case;

    end if;

  end process p_y_out_fsm;

end architecture model_top_architecture;
