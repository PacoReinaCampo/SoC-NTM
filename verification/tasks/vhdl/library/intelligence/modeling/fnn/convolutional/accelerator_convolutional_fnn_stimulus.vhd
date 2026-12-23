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
  use work.accelerator_convolutional_fnn_pkg.all;

-- Supply clock, reset and input transactions to the accelerator convolutional fnn tests.

entity accelerator_convolutional_fnn_stimulus is
  generic (
    -- SYSTEM-SIZE
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4;

    X : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- x in 0 to X-1
    Y : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- y in 0 to Y-1
    N : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- j in 0 to N-1
    W : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- k in 0 to W-1
    L : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- l in 0 to L-1
    R : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE))  -- i in 0 to R-1
  );
  port (
    -- GLOBAL
    -- Clock and reset for the convolutional FNN stimulus.
    clk : out   std_logic;
    rst : out   std_logic;

    -- CONTROL
    -- Interface values for convolutional FNN start.
    convolutional_fnn_start : out   std_logic;
    convolutional_fnn_ready : in    std_logic;

    convolutional_fnn_w_in_l_enable : out   std_logic; -- for l out 0 to L-1
    convolutional_fnn_w_in_x_enable : out   std_logic; -- for x out 0 to X-1

    convolutional_fnn_w_out_l_enable : in    std_logic; -- for l out 0 to L-1
    convolutional_fnn_w_out_x_enable : in    std_logic; -- for x out 0 to X-1

    convolutional_fnn_k_in_i_enable : out   std_logic; -- for i out 0 to R-1 (read heads flow)
    convolutional_fnn_k_in_l_enable : out   std_logic; -- for l out 0 to L-1
    convolutional_fnn_k_in_k_enable : out   std_logic; -- for k out 0 to W-1

    convolutional_fnn_k_out_i_enable : in    std_logic; -- for i out 0 to R-1 (read heads flow)
    convolutional_fnn_k_out_l_enable : in    std_logic; -- for l out 0 to L-1
    convolutional_fnn_k_out_k_enable : in    std_logic; -- for k out 0 to W-1

    convolutional_fnn_d_in_i_enable : out   std_logic; -- for i out 0 to R-1 (read heads flow)
    convolutional_fnn_d_in_l_enable : out   std_logic; -- for l out 0 to L-1
    convolutional_fnn_d_in_m_enable : out   std_logic; -- for m out 0 to M-1

    convolutional_fnn_d_out_i_enable : in    std_logic; -- for i out 0 to R-1 (read heads flow)
    convolutional_fnn_d_out_l_enable : in    std_logic; -- for l out 0 to L-1
    convolutional_fnn_d_out_m_enable : in    std_logic; -- for m out 0 to M-1

    convolutional_fnn_u_in_l_enable : out   std_logic; -- for l out 0 to L-1
    convolutional_fnn_u_in_p_enable : out   std_logic; -- for p out 0 to L-1

    convolutional_fnn_u_out_l_enable : in    std_logic; -- for l out 0 to L-1
    convolutional_fnn_u_out_p_enable : in    std_logic; -- for p out 0 to L-1

    convolutional_fnn_v_in_l_enable : out   std_logic; -- for l out 0 to L-1
    convolutional_fnn_v_in_s_enable : out   std_logic; -- for s out 0 to S-1

    convolutional_fnn_v_out_l_enable : in    std_logic; -- for l out 0 to L-1
    convolutional_fnn_v_out_s_enable : in    std_logic; -- for s out 0 to S-1

    convolutional_fnn_b_in_enable : out   std_logic; -- for l out 0 to L-1

    convolutional_fnn_b_out_enable : in    std_logic; -- for l out 0 to L-1

    convolutional_fnn_x_in_enable : out   std_logic; -- for x out 0 to X-1

    convolutional_fnn_x_out_enable : in    std_logic; -- for x out 0 to X-1

    convolutional_fnn_r_in_i_enable : out   std_logic; -- for i out 0 to R-1 (read heads flow)
    convolutional_fnn_r_in_k_enable : out   std_logic; -- for k out 0 to W-1

    convolutional_fnn_r_out_i_enable : in    std_logic; -- for i out 0 to R-1 (read heads flow)
    convolutional_fnn_r_out_k_enable : in    std_logic; -- for k out 0 to W-1

    convolutional_fnn_rho_in_i_enable : out   std_logic; -- for i out 0 to R-1 (read heads flow)
    convolutional_fnn_rho_in_m_enable : out   std_logic; -- for m out 0 to M-1

    convolutional_fnn_rho_out_i_enable : in    std_logic; -- for i out 0 to R-1 (read heads flow)
    convolutional_fnn_rho_out_m_enable : in    std_logic; -- for m out 0 to M-1

    convolutional_fnn_xi_in_enable : out   std_logic; -- for s out 0 to S-1

    convolutional_fnn_xi_out_enable : in    std_logic; -- for s out 0 to S-1

    convolutional_fnn_h_in_enable : out   std_logic; -- for l out 0 to L-1

    convolutional_fnn_h_out_enable : in    std_logic; -- for l out 0 to L-1

    convolutional_fnn_h_enable : in    std_logic; -- for l out 0 to L-1

    -- DATA
    -- Interface values for convolutional FNN size x in.
    convolutional_fnn_size_x_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    convolutional_fnn_size_w_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    convolutional_fnn_size_l_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    convolutional_fnn_size_r_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    convolutional_fnn_size_s_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    convolutional_fnn_size_m_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for convolutional FNN w in.
    convolutional_fnn_w_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    convolutional_fnn_d_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    convolutional_fnn_k_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    convolutional_fnn_u_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    convolutional_fnn_v_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    convolutional_fnn_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for convolutional FNN x in.
    convolutional_fnn_x_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    convolutional_fnn_r_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    convolutional_fnn_rho_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    convolutional_fnn_xi_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    convolutional_fnn_h_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for convolutional FNN h output.
    convolutional_fnn_h_out : in    std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_convolutional_fnn_stimulus;

-- Simulation logic for the convolutional FNN stimulus.

architecture accelerator_convolutional_fnn_stimulus_architecture of accelerator_convolutional_fnn_stimulus is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- Clock period used by the testbench.
  constant PERIOD : time := 10 ns;

  -- Encode the waiting and working phases.
  constant WAITING : time := 50 ns;
  constant WORKING : time := 1 ms;

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- LOOP
  -- Position counters for w l loop.
  signal index_w_l_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_w_x_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for k i loop.
  signal index_k_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_l_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_k_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for d i loop.
  signal index_d_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_d_l_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_d_m_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for u l loop.
  signal index_u_l_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_u_p_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for v l loop.
  signal index_v_l_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_v_s_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for r i loop.
  signal index_r_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_r_k_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for rho i loop.
  signal index_rho_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_rho_m_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for b l loop.
  signal index_b_l_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for x x loop.
  signal index_x_x_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for xi s loop.
  signal index_xi_s_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for h l loop.
  signal index_h_l_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- GLOBAL
  -- Clock and reset for the convolutional FNN stimulus.
  signal clk_int : std_logic;
  signal rst_int : std_logic;

  -- CONTROL
  -- Internal request to start a new operation.
  signal start_int : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- clk generation
  p_clk : process
  begin

    clk_int <= '1';
    wait for PERIOD / 2;

    clk_int <= '0';
    wait for PERIOD / 2;

  end process p_clk;

  clk <= clk_int;

  -- rst generation
  p_rst : process
  begin

    rst_int <= '0';
    wait for WAITING;

    rst_int <= '1';
    wait for WORKING;

  end process p_rst;

  rst <= rst_int;

  -- start generation
  p_start : process
  begin

    start_int <= '0';
    wait for WAITING;

    start_int <= '1';
    wait for PERIOD;

    start_int <= '0';
    wait for WORKING;

  end process p_start;

  -- VECTOR-FUNCTIONALITY
  convolutional_fnn_start <= start_int;

  ------------------------------------------------------------------------------
  -- STIMULUS
  ------------------------------------------------------------------------------

  -- Run the test sequence and check its completion.
  p_main_test : process
  begin

    if (STIMULUS_ACCELERATOR_CONVOLUTIONAL_FNN_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_CONVOLUTIONAL_FNN_TEST                           ";
      -------------------------------------------------------------------

      -- DATA
      convolutional_fnn_size_x_in <= FOUR_CONTROL;
      convolutional_fnn_size_w_in <= FOUR_CONTROL;
      convolutional_fnn_size_l_in <= FOUR_CONTROL;
      convolutional_fnn_size_r_in <= FOUR_CONTROL;
      convolutional_fnn_size_s_in <= FOUR_CONTROL;
      convolutional_fnn_size_m_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_CONVOLUTIONAL_FNN_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_CONVOLUTIONAL_FNN_CASE 0                         ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        convolutional_fnn_w_in <= ZERO_DATA;
        convolutional_fnn_d_in <= ZERO_DATA;
        convolutional_fnn_k_in <= ZERO_DATA;
        convolutional_fnn_u_in <= ZERO_DATA;
        convolutional_fnn_v_in <= ZERO_DATA;
        convolutional_fnn_b_in <= ZERO_DATA;

        convolutional_fnn_x_in   <= ZERO_DATA;
        convolutional_fnn_r_in   <= ZERO_DATA;
        convolutional_fnn_rho_in <= ZERO_DATA;
        convolutional_fnn_xi_in  <= ZERO_DATA;
        convolutional_fnn_h_in   <= ZERO_DATA;

        -- LOOP
        index_w_l_loop <= ZERO_CONTROL;
        index_w_x_loop <= ZERO_CONTROL;

        index_k_i_loop <= ZERO_CONTROL;
        index_k_l_loop <= ZERO_CONTROL;
        index_k_k_loop <= ZERO_CONTROL;

        index_d_i_loop <= ZERO_CONTROL;
        index_d_l_loop <= ZERO_CONTROL;
        index_d_m_loop <= ZERO_CONTROL;

        index_u_l_loop <= ZERO_CONTROL;
        index_u_p_loop <= ZERO_CONTROL;

        index_v_l_loop <= ZERO_CONTROL;
        index_v_s_loop <= ZERO_CONTROL;

        index_r_i_loop <= ZERO_CONTROL;
        index_r_k_loop <= ZERO_CONTROL;

        index_rho_i_loop <= ZERO_CONTROL;
        index_rho_m_loop <= ZERO_CONTROL;

        index_b_l_loop <= ZERO_CONTROL;

        index_x_x_loop <= ZERO_CONTROL;

        index_xi_s_loop <= ZERO_CONTROL;

        index_h_l_loop <= ZERO_CONTROL;

        CONVOLUTIONAL_FNN_FIRST_RUN : loop

          if (convolutional_fnn_w_out_l_enable = '1' and convolutional_fnn_w_out_x_enable = '1' and unsigned(index_w_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_w_x_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_w_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_w_l_loop)), to_integer(unsigned(index_w_x_loop)));

            -- CONTROL
            convolutional_fnn_w_in_l_enable <= '1';
            convolutional_fnn_w_in_x_enable <= '1';
          elsif (convolutional_fnn_w_out_l_enable = '1' and convolutional_fnn_w_out_x_enable = '1' and unsigned(index_w_x_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_w_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_w_l_loop)), to_integer(unsigned(index_w_x_loop)));

            -- CONTROL
            convolutional_fnn_w_in_l_enable <= '1';
            convolutional_fnn_w_in_x_enable <= '1';
          elsif (convolutional_fnn_w_out_x_enable = '1' and unsigned(index_w_x_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_w_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_w_l_loop)), to_integer(unsigned(index_w_x_loop)));

            -- CONTROL
            convolutional_fnn_w_in_x_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_w_in_l_enable <= '0';
            convolutional_fnn_w_in_x_enable <= '0';
          end if;

          if (convolutional_fnn_k_out_i_enable = '1' and convolutional_fnn_k_out_l_enable = '1' and convolutional_fnn_k_out_k_enable = '1' and unsigned(index_k_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_k_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_k_i_loop)), to_integer(unsigned(index_k_l_loop)), to_integer(unsigned(index_k_k_loop)));

            -- CONTROL
            convolutional_fnn_k_in_i_enable <= '1';
            convolutional_fnn_k_in_l_enable <= '1';
            convolutional_fnn_k_in_k_enable <= '1';
          elsif (convolutional_fnn_k_out_i_enable = '1' and convolutional_fnn_k_out_l_enable = '1' and convolutional_fnn_k_out_k_enable = '1' and unsigned(index_k_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_k_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_k_i_loop)), to_integer(unsigned(index_k_l_loop)), to_integer(unsigned(index_k_k_loop)));

            -- CONTROL
            convolutional_fnn_k_in_i_enable <= '1';
            convolutional_fnn_k_in_l_enable <= '1';
            convolutional_fnn_k_in_k_enable <= '1';
          elsif (convolutional_fnn_k_out_l_enable = '1' and convolutional_fnn_k_out_k_enable = '1' and unsigned(index_k_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_k_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_k_i_loop)), to_integer(unsigned(index_k_l_loop)), to_integer(unsigned(index_k_k_loop)));

            -- CONTROL
            convolutional_fnn_k_in_l_enable <= '1';
            convolutional_fnn_k_in_k_enable <= '1';
          elsif (convolutional_fnn_k_out_k_enable = '1' and unsigned(index_k_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_k_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_k_i_loop)), to_integer(unsigned(index_k_l_loop)), to_integer(unsigned(index_k_k_loop)));

            -- CONTROL
            convolutional_fnn_k_in_k_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_k_in_i_enable <= '0';
            convolutional_fnn_k_in_l_enable <= '0';
            convolutional_fnn_k_in_k_enable <= '0';
          end if;

          if (convolutional_fnn_d_out_i_enable = '1' and convolutional_fnn_d_out_l_enable = '1' and convolutional_fnn_d_out_m_enable = '1' and unsigned(index_d_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_d_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_d_m_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_d_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_d_i_loop)), to_integer(unsigned(index_d_l_loop)), to_integer(unsigned(index_d_m_loop)));

            -- CONTROL
            convolutional_fnn_d_in_i_enable <= '1';
            convolutional_fnn_d_in_l_enable <= '1';
            convolutional_fnn_d_in_m_enable <= '1';
          elsif (convolutional_fnn_d_out_i_enable = '1' and convolutional_fnn_d_out_l_enable = '1' and convolutional_fnn_d_out_m_enable = '1' and unsigned(index_d_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_d_m_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_d_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_d_i_loop)), to_integer(unsigned(index_d_l_loop)), to_integer(unsigned(index_d_m_loop)));

            -- CONTROL
            convolutional_fnn_d_in_i_enable <= '1';
            convolutional_fnn_d_in_l_enable <= '1';
            convolutional_fnn_d_in_m_enable <= '1';
          elsif (convolutional_fnn_d_out_l_enable = '1' and convolutional_fnn_d_out_m_enable = '1' and unsigned(index_d_m_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_d_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_d_i_loop)), to_integer(unsigned(index_d_l_loop)), to_integer(unsigned(index_d_m_loop)));

            -- CONTROL
            convolutional_fnn_d_in_l_enable <= '1';
            convolutional_fnn_d_in_m_enable <= '1';
          elsif (convolutional_fnn_d_out_m_enable = '1' and unsigned(index_d_m_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_d_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_d_i_loop)), to_integer(unsigned(index_d_l_loop)), to_integer(unsigned(index_d_m_loop)));

            -- CONTROL
            convolutional_fnn_d_in_m_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_d_in_i_enable <= '0';
            convolutional_fnn_d_in_l_enable <= '0';
            convolutional_fnn_d_in_m_enable <= '0';
          end if;

          if (convolutional_fnn_u_out_l_enable = '1' and convolutional_fnn_u_out_p_enable = '1' and unsigned(index_u_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_u_p_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_u_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_u_l_loop)), to_integer(unsigned(index_u_p_loop)));

            -- CONTROL
            convolutional_fnn_u_in_l_enable <= '1';
            convolutional_fnn_u_in_p_enable <= '1';
          elsif (convolutional_fnn_u_out_l_enable = '1' and convolutional_fnn_u_out_p_enable = '1' and unsigned(index_u_p_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_u_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_u_l_loop)), to_integer(unsigned(index_u_p_loop)));

            -- CONTROL
            convolutional_fnn_u_in_l_enable <= '1';
            convolutional_fnn_u_in_p_enable <= '1';
          elsif (convolutional_fnn_u_out_p_enable = '1' and unsigned(index_u_p_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_u_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_u_l_loop)), to_integer(unsigned(index_u_p_loop)));

            -- CONTROL
            convolutional_fnn_u_in_p_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_u_in_l_enable <= '0';
            convolutional_fnn_u_in_p_enable <= '0';
          end if;

          if (convolutional_fnn_v_out_l_enable = '1' and convolutional_fnn_v_out_s_enable = '1' and unsigned(index_v_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_v_s_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_v_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_v_l_loop)), to_integer(unsigned(index_v_s_loop)));

            -- CONTROL
            convolutional_fnn_v_in_l_enable <= '1';
            convolutional_fnn_v_in_s_enable <= '1';
          elsif (convolutional_fnn_v_out_l_enable = '1' and convolutional_fnn_v_out_s_enable = '1' and unsigned(index_v_s_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_v_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_v_l_loop)), to_integer(unsigned(index_v_s_loop)));

            -- CONTROL
            convolutional_fnn_v_in_l_enable <= '1';
            convolutional_fnn_v_in_s_enable <= '1';
          elsif (convolutional_fnn_v_out_s_enable = '1' and unsigned(index_v_s_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_v_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_v_l_loop)), to_integer(unsigned(index_v_s_loop)));

            -- CONTROL
            convolutional_fnn_v_in_s_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_v_in_l_enable <= '0';
            convolutional_fnn_v_in_s_enable <= '0';
          end if;

          if (convolutional_fnn_r_out_i_enable = '1' and convolutional_fnn_r_out_k_enable = '1' and unsigned(index_r_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_r_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_r_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_r_i_loop)), to_integer(unsigned(index_r_k_loop)));

            -- CONTROL
            convolutional_fnn_r_in_i_enable <= '1';
            convolutional_fnn_r_in_k_enable <= '1';
          elsif (convolutional_fnn_r_out_i_enable = '1' and convolutional_fnn_r_out_k_enable = '1' and unsigned(index_r_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_r_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_r_i_loop)), to_integer(unsigned(index_r_k_loop)));

            -- CONTROL
            convolutional_fnn_r_in_i_enable <= '1';
            convolutional_fnn_r_in_k_enable <= '1';
          elsif (convolutional_fnn_r_out_k_enable = '1' and unsigned(index_r_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_r_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_r_i_loop)), to_integer(unsigned(index_r_k_loop)));

            -- CONTROL
            convolutional_fnn_r_in_k_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_r_in_i_enable <= '0';
            convolutional_fnn_r_in_k_enable <= '0';
          end if;

          if (convolutional_fnn_rho_out_i_enable = '1' and convolutional_fnn_rho_out_m_enable = '1' and unsigned(index_rho_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_rho_m_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_rho_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_rho_i_loop)), to_integer(unsigned(index_rho_m_loop)));

            -- CONTROL
            convolutional_fnn_rho_in_i_enable <= '1';
            convolutional_fnn_rho_in_m_enable <= '1';
          elsif (convolutional_fnn_rho_out_i_enable = '1' and convolutional_fnn_rho_out_m_enable = '1' and unsigned(index_rho_m_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_rho_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_rho_i_loop)), to_integer(unsigned(index_rho_m_loop)));

            -- CONTROL
            convolutional_fnn_rho_in_i_enable <= '1';
            convolutional_fnn_rho_in_m_enable <= '1';
          elsif (convolutional_fnn_rho_out_m_enable = '1' and unsigned(index_rho_m_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_rho_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_rho_i_loop)), to_integer(unsigned(index_rho_m_loop)));

            -- CONTROL
            convolutional_fnn_rho_in_m_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_rho_in_i_enable <= '0';
            convolutional_fnn_rho_in_m_enable <= '0';
          end if;

          if (convolutional_fnn_b_out_enable = '1' and (unsigned(index_b_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_b_in_enable <= '1';

            -- DATA
            convolutional_fnn_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_b_l_loop)));
          elsif ((convolutional_fnn_b_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_b_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_b_in_enable <= '1';

            -- DATA
            convolutional_fnn_b_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_b_l_loop)));
          else
            -- CONTROL
            convolutional_fnn_b_in_enable <= '0';
          end if;

          if (convolutional_fnn_x_out_enable = '1' and (unsigned(index_x_x_loop) = unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_x_in_enable <= '1';

            -- DATA
            convolutional_fnn_x_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_x_x_loop)));
          elsif ((convolutional_fnn_x_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_x_x_loop) < unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_x_in_enable <= '1';

            -- DATA
            convolutional_fnn_x_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_x_x_loop)));
          else
            -- CONTROL
            convolutional_fnn_x_in_enable <= '0';
          end if;

          if (convolutional_fnn_xi_out_enable = '1' and (unsigned(index_xi_s_loop) = unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_xi_in_enable <= '1';

            -- DATA
            convolutional_fnn_xi_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_xi_s_loop)));
          elsif ((convolutional_fnn_xi_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_xi_s_loop) < unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_xi_in_enable <= '1';

            -- DATA
            convolutional_fnn_xi_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_xi_s_loop)));
          else
            -- CONTROL
            convolutional_fnn_xi_in_enable <= '0';
          end if;

          if (convolutional_fnn_h_out_enable = '1' and (unsigned(index_h_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_h_in_enable <= '1';

            -- DATA
            convolutional_fnn_h_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_h_l_loop)));
          elsif ((convolutional_fnn_h_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_h_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_h_in_enable <= '1';

            -- DATA
            convolutional_fnn_h_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_h_l_loop)));
          else
            -- CONTROL
            convolutional_fnn_h_in_enable <= '0';
          end if;

          -- LOOP
          if (convolutional_fnn_w_out_x_enable = '1' and (unsigned(index_w_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_w_x_loop) = unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            index_w_l_loop <= ZERO_CONTROL;
            index_w_x_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_w_out_x_enable = '1' and (unsigned(index_w_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_w_x_loop) = unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            index_w_l_loop <= std_logic_vector(unsigned(index_w_l_loop) + unsigned(ONE_CONTROL));
            index_w_x_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_w_out_x_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_w_x_loop) < unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            index_w_x_loop <= std_logic_vector(unsigned(index_w_x_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_k_out_k_enable = '1' and (unsigned(index_k_i_loop) = unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_k_i_loop <= ZERO_CONTROL;
            index_k_l_loop <= ZERO_CONTROL;
            index_k_k_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_k_out_k_enable = '1' and (unsigned(index_k_i_loop) < unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_k_i_loop <= std_logic_vector(unsigned(index_k_i_loop) + unsigned(ONE_CONTROL));
            index_k_l_loop <= ZERO_CONTROL;
            index_k_k_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_k_out_k_enable = '1' and (unsigned(index_k_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_k_l_loop <= std_logic_vector(unsigned(index_k_l_loop) + unsigned(ONE_CONTROL));
            index_k_k_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_k_out_k_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_k_k_loop) < unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_k_k_loop <= std_logic_vector(unsigned(index_k_k_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_d_out_m_enable = '1' and (unsigned(index_d_i_loop) = unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_d_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_d_m_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_d_i_loop <= ZERO_CONTROL;
            index_d_l_loop <= ZERO_CONTROL;
            index_d_m_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_d_out_m_enable = '1' and (unsigned(index_d_i_loop) < unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_d_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_d_m_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_d_i_loop <= std_logic_vector(unsigned(index_d_i_loop) + unsigned(ONE_CONTROL));
            index_d_l_loop <= ZERO_CONTROL;
            index_d_m_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_d_out_m_enable = '1' and (unsigned(index_d_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_d_m_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_d_l_loop <= std_logic_vector(unsigned(index_d_l_loop) + unsigned(ONE_CONTROL));
            index_d_m_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_d_out_m_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_d_m_loop) < unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_d_m_loop <= std_logic_vector(unsigned(index_d_m_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_u_out_p_enable = '1' and (unsigned(index_u_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_u_p_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_u_l_loop <= ZERO_CONTROL;
            index_u_p_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_u_out_p_enable = '1' and (unsigned(index_u_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_u_p_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_u_l_loop <= std_logic_vector(unsigned(index_u_l_loop) + unsigned(ONE_CONTROL));
            index_u_p_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_u_out_p_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_u_p_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_u_p_loop <= std_logic_vector(unsigned(index_u_p_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_v_out_s_enable = '1' and (unsigned(index_v_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_v_s_loop) = unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            index_v_l_loop <= ZERO_CONTROL;
            index_v_s_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_v_out_s_enable = '1' and (unsigned(index_v_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_v_s_loop) = unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            index_v_l_loop <= std_logic_vector(unsigned(index_v_l_loop) + unsigned(ONE_CONTROL));
            index_v_s_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_v_out_s_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_v_s_loop) < unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            index_v_s_loop <= std_logic_vector(unsigned(index_v_s_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_r_out_k_enable = '1' and (unsigned(index_r_i_loop) = unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_r_k_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_r_i_loop <= ZERO_CONTROL;
            index_r_k_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_r_out_k_enable = '1' and (unsigned(index_r_i_loop) < unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_r_k_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_r_i_loop <= std_logic_vector(unsigned(index_r_i_loop) + unsigned(ONE_CONTROL));
            index_r_k_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_r_out_k_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_r_k_loop) < unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_r_k_loop <= std_logic_vector(unsigned(index_r_k_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_rho_out_m_enable = '1' and (unsigned(index_rho_i_loop) = unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_rho_m_loop) = unsigned(convolutional_fnn_size_m_in) - unsigned(ONE_CONTROL))) then
            index_rho_i_loop <= ZERO_CONTROL;
            index_rho_m_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_rho_out_m_enable = '1' and (unsigned(index_rho_i_loop) < unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_rho_m_loop) = unsigned(convolutional_fnn_size_m_in) - unsigned(ONE_CONTROL))) then
            index_rho_i_loop <= std_logic_vector(unsigned(index_rho_i_loop) + unsigned(ONE_CONTROL));
            index_rho_m_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_rho_out_m_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_rho_m_loop) < unsigned(convolutional_fnn_size_m_in) - unsigned(ONE_CONTROL))) then
            index_rho_m_loop <= std_logic_vector(unsigned(index_rho_m_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_b_out_enable = '1' and (unsigned(index_b_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_b_l_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_b_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_b_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_b_l_loop <= std_logic_vector(unsigned(index_b_l_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_x_out_enable = '1' and (unsigned(index_x_x_loop) = unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            index_x_x_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_x_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_x_x_loop) < unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            index_x_x_loop <= std_logic_vector(unsigned(index_x_x_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_xi_out_enable = '1' and (unsigned(index_xi_s_loop) = unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            index_xi_s_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_xi_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_xi_s_loop) < unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            index_xi_s_loop <= std_logic_vector(unsigned(index_xi_s_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_h_out_enable = '1' and (unsigned(index_h_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_h_l_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_h_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_h_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_h_l_loop <= std_logic_vector(unsigned(index_h_l_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit CONVOLUTIONAL_FNN_FIRST_RUN when convolutional_fnn_ready = '1';

        end loop CONVOLUTIONAL_FNN_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_CONVOLUTIONAL_FNN_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_CONVOLUTIONAL_FNN_CASE 1                         ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        convolutional_fnn_w_in <= ZERO_DATA;
        convolutional_fnn_d_in <= ZERO_DATA;
        convolutional_fnn_k_in <= ZERO_DATA;
        convolutional_fnn_u_in <= ZERO_DATA;
        convolutional_fnn_v_in <= ZERO_DATA;
        convolutional_fnn_b_in <= ZERO_DATA;

        convolutional_fnn_x_in   <= ZERO_DATA;
        convolutional_fnn_r_in   <= ZERO_DATA;
        convolutional_fnn_rho_in <= ZERO_DATA;
        convolutional_fnn_xi_in  <= ZERO_DATA;
        convolutional_fnn_h_in   <= ZERO_DATA;

        -- LOOP
        index_w_l_loop <= ZERO_CONTROL;
        index_w_x_loop <= ZERO_CONTROL;

        index_k_i_loop <= ZERO_CONTROL;
        index_k_l_loop <= ZERO_CONTROL;
        index_k_k_loop <= ZERO_CONTROL;

        index_d_i_loop <= ZERO_CONTROL;
        index_d_l_loop <= ZERO_CONTROL;
        index_d_m_loop <= ZERO_CONTROL;

        index_u_l_loop <= ZERO_CONTROL;
        index_u_p_loop <= ZERO_CONTROL;

        index_v_l_loop <= ZERO_CONTROL;
        index_v_s_loop <= ZERO_CONTROL;

        index_r_i_loop <= ZERO_CONTROL;
        index_r_k_loop <= ZERO_CONTROL;

        index_rho_i_loop <= ZERO_CONTROL;
        index_rho_m_loop <= ZERO_CONTROL;

        index_b_l_loop <= ZERO_CONTROL;

        index_x_x_loop <= ZERO_CONTROL;

        index_xi_s_loop <= ZERO_CONTROL;

        index_h_l_loop <= ZERO_CONTROL;

        CONVOLUTIONAL_FNN_SECOND_RUN : loop

          if (convolutional_fnn_w_out_l_enable = '1' and convolutional_fnn_w_out_x_enable = '1' and unsigned(index_w_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_w_x_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_w_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_w_l_loop)), to_integer(unsigned(index_w_x_loop)));

            -- CONTROL
            convolutional_fnn_w_in_l_enable <= '1';
            convolutional_fnn_w_in_x_enable <= '1';
          elsif (convolutional_fnn_w_out_l_enable = '1' and convolutional_fnn_w_out_x_enable = '1' and unsigned(index_w_x_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_w_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_w_l_loop)), to_integer(unsigned(index_w_x_loop)));

            -- CONTROL
            convolutional_fnn_w_in_l_enable <= '1';
            convolutional_fnn_w_in_x_enable <= '1';
          elsif (convolutional_fnn_w_out_x_enable = '1' and unsigned(index_w_x_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_w_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_w_l_loop)), to_integer(unsigned(index_w_x_loop)));

            -- CONTROL
            convolutional_fnn_w_in_x_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_w_in_l_enable <= '0';
            convolutional_fnn_w_in_x_enable <= '0';
          end if;

          if (convolutional_fnn_k_out_i_enable = '1' and convolutional_fnn_k_out_l_enable = '1' and convolutional_fnn_k_out_k_enable = '1' and unsigned(index_k_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_k_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_k_i_loop)), to_integer(unsigned(index_k_l_loop)), to_integer(unsigned(index_k_k_loop)));

            -- CONTROL
            convolutional_fnn_k_in_i_enable <= '1';
            convolutional_fnn_k_in_l_enable <= '1';
            convolutional_fnn_k_in_k_enable <= '1';
          elsif (convolutional_fnn_k_out_i_enable = '1' and convolutional_fnn_k_out_l_enable = '1' and convolutional_fnn_k_out_k_enable = '1' and unsigned(index_k_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_k_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_k_i_loop)), to_integer(unsigned(index_k_l_loop)), to_integer(unsigned(index_k_k_loop)));

            -- CONTROL
            convolutional_fnn_k_in_i_enable <= '1';
            convolutional_fnn_k_in_l_enable <= '1';
            convolutional_fnn_k_in_k_enable <= '1';
          elsif (convolutional_fnn_k_out_l_enable = '1' and convolutional_fnn_k_out_k_enable = '1' and unsigned(index_k_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_k_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_k_i_loop)), to_integer(unsigned(index_k_l_loop)), to_integer(unsigned(index_k_k_loop)));

            -- CONTROL
            convolutional_fnn_k_in_l_enable <= '1';
            convolutional_fnn_k_in_k_enable <= '1';
          elsif (convolutional_fnn_k_out_k_enable = '1' and unsigned(index_k_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_k_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_k_i_loop)), to_integer(unsigned(index_k_l_loop)), to_integer(unsigned(index_k_k_loop)));

            -- CONTROL
            convolutional_fnn_k_in_k_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_k_in_i_enable <= '0';
            convolutional_fnn_k_in_l_enable <= '0';
            convolutional_fnn_k_in_k_enable <= '0';
          end if;

          if (convolutional_fnn_d_out_i_enable = '1' and convolutional_fnn_d_out_l_enable = '1' and convolutional_fnn_d_out_m_enable = '1' and unsigned(index_d_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_d_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_d_m_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_d_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_d_i_loop)), to_integer(unsigned(index_d_l_loop)), to_integer(unsigned(index_d_m_loop)));

            -- CONTROL
            convolutional_fnn_d_in_i_enable <= '1';
            convolutional_fnn_d_in_l_enable <= '1';
            convolutional_fnn_d_in_m_enable <= '1';
          elsif (convolutional_fnn_d_out_i_enable = '1' and convolutional_fnn_d_out_l_enable = '1' and convolutional_fnn_d_out_m_enable = '1' and unsigned(index_d_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_d_m_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_d_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_d_i_loop)), to_integer(unsigned(index_d_l_loop)), to_integer(unsigned(index_d_m_loop)));

            -- CONTROL
            convolutional_fnn_d_in_i_enable <= '1';
            convolutional_fnn_d_in_l_enable <= '1';
            convolutional_fnn_d_in_m_enable <= '1';
          elsif (convolutional_fnn_d_out_l_enable = '1' and convolutional_fnn_d_out_m_enable = '1' and unsigned(index_d_m_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_d_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_d_i_loop)), to_integer(unsigned(index_d_l_loop)), to_integer(unsigned(index_d_m_loop)));

            -- CONTROL
            convolutional_fnn_d_in_l_enable <= '1';
            convolutional_fnn_d_in_m_enable <= '1';
          elsif (convolutional_fnn_d_out_m_enable = '1' and unsigned(index_d_m_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_d_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_d_i_loop)), to_integer(unsigned(index_d_l_loop)), to_integer(unsigned(index_d_m_loop)));

            -- CONTROL
            convolutional_fnn_d_in_m_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_d_in_i_enable <= '0';
            convolutional_fnn_d_in_l_enable <= '0';
            convolutional_fnn_d_in_m_enable <= '0';
          end if;

          if (convolutional_fnn_u_out_l_enable = '1' and convolutional_fnn_u_out_p_enable = '1' and unsigned(index_u_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_u_p_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_u_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_u_l_loop)), to_integer(unsigned(index_u_p_loop)));

            -- CONTROL
            convolutional_fnn_u_in_l_enable <= '1';
            convolutional_fnn_u_in_p_enable <= '1';
          elsif (convolutional_fnn_u_out_l_enable = '1' and convolutional_fnn_u_out_p_enable = '1' and unsigned(index_u_p_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_u_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_u_l_loop)), to_integer(unsigned(index_u_p_loop)));

            -- CONTROL
            convolutional_fnn_u_in_l_enable <= '1';
            convolutional_fnn_u_in_p_enable <= '1';
          elsif (convolutional_fnn_u_out_p_enable = '1' and unsigned(index_u_p_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_u_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_u_l_loop)), to_integer(unsigned(index_u_p_loop)));

            -- CONTROL
            convolutional_fnn_u_in_p_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_u_in_l_enable <= '0';
            convolutional_fnn_u_in_p_enable <= '0';
          end if;

          if (convolutional_fnn_v_out_l_enable = '1' and convolutional_fnn_v_out_s_enable = '1' and unsigned(index_v_l_loop) = unsigned(ZERO_CONTROL) and unsigned(index_v_s_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_v_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_v_l_loop)), to_integer(unsigned(index_v_s_loop)));

            -- CONTROL
            convolutional_fnn_v_in_l_enable <= '1';
            convolutional_fnn_v_in_s_enable <= '1';
          elsif (convolutional_fnn_v_out_l_enable = '1' and convolutional_fnn_v_out_s_enable = '1' and unsigned(index_v_s_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_v_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_v_l_loop)), to_integer(unsigned(index_v_s_loop)));

            -- CONTROL
            convolutional_fnn_v_in_l_enable <= '1';
            convolutional_fnn_v_in_s_enable <= '1';
          elsif (convolutional_fnn_v_out_s_enable = '1' and unsigned(index_v_s_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_v_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_v_l_loop)), to_integer(unsigned(index_v_s_loop)));

            -- CONTROL
            convolutional_fnn_v_in_s_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_v_in_l_enable <= '0';
            convolutional_fnn_v_in_s_enable <= '0';
          end if;

          if (convolutional_fnn_r_out_i_enable = '1' and convolutional_fnn_r_out_k_enable = '1' and unsigned(index_r_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_r_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_r_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_r_i_loop)), to_integer(unsigned(index_r_k_loop)));

            -- CONTROL
            convolutional_fnn_r_in_i_enable <= '1';
            convolutional_fnn_r_in_k_enable <= '1';
          elsif (convolutional_fnn_r_out_i_enable = '1' and convolutional_fnn_r_out_k_enable = '1' and unsigned(index_r_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_r_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_r_i_loop)), to_integer(unsigned(index_r_k_loop)));

            -- CONTROL
            convolutional_fnn_r_in_i_enable <= '1';
            convolutional_fnn_r_in_k_enable <= '1';
          elsif (convolutional_fnn_r_out_k_enable = '1' and unsigned(index_r_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_r_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_r_i_loop)), to_integer(unsigned(index_r_k_loop)));

            -- CONTROL
            convolutional_fnn_r_in_k_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_r_in_i_enable <= '0';
            convolutional_fnn_r_in_k_enable <= '0';
          end if;

          if (convolutional_fnn_rho_out_i_enable = '1' and convolutional_fnn_rho_out_m_enable = '1' and unsigned(index_rho_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_rho_m_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_rho_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_rho_i_loop)), to_integer(unsigned(index_rho_m_loop)));

            -- CONTROL
            convolutional_fnn_rho_in_i_enable <= '1';
            convolutional_fnn_rho_in_m_enable <= '1';
          elsif (convolutional_fnn_rho_out_i_enable = '1' and convolutional_fnn_rho_out_m_enable = '1' and unsigned(index_rho_m_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_rho_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_rho_i_loop)), to_integer(unsigned(index_rho_m_loop)));

            -- CONTROL
            convolutional_fnn_rho_in_i_enable <= '1';
            convolutional_fnn_rho_in_m_enable <= '1';
          elsif (convolutional_fnn_rho_out_m_enable = '1' and unsigned(index_rho_m_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            convolutional_fnn_rho_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_rho_i_loop)), to_integer(unsigned(index_rho_m_loop)));

            -- CONTROL
            convolutional_fnn_rho_in_m_enable <= '1';
          else
            -- CONTROL
            convolutional_fnn_rho_in_i_enable <= '0';
            convolutional_fnn_rho_in_m_enable <= '0';
          end if;

          if (convolutional_fnn_b_out_enable = '1' and (unsigned(index_b_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_b_in_enable <= '1';

            -- DATA
            convolutional_fnn_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_b_l_loop)));
          elsif ((convolutional_fnn_b_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_b_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_b_in_enable <= '1';

            -- DATA
            convolutional_fnn_b_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_b_l_loop)));
          else
            -- CONTROL
            convolutional_fnn_b_in_enable <= '0';
          end if;

          if (convolutional_fnn_x_out_enable = '1' and (unsigned(index_x_x_loop) = unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_x_in_enable <= '1';

            -- DATA
            convolutional_fnn_x_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_x_x_loop)));
          elsif ((convolutional_fnn_x_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_x_x_loop) < unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_x_in_enable <= '1';

            -- DATA
            convolutional_fnn_x_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_x_x_loop)));
          else
            -- CONTROL
            convolutional_fnn_x_in_enable <= '0';
          end if;

          if (convolutional_fnn_xi_out_enable = '1' and (unsigned(index_xi_s_loop) = unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_xi_in_enable <= '1';

            -- DATA
            convolutional_fnn_xi_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_xi_s_loop)));
          elsif ((convolutional_fnn_xi_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_xi_s_loop) < unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_xi_in_enable <= '1';

            -- DATA
            convolutional_fnn_xi_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_xi_s_loop)));
          else
            -- CONTROL
            convolutional_fnn_xi_in_enable <= '0';
          end if;

          if (convolutional_fnn_h_out_enable = '1' and (unsigned(index_h_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_h_in_enable <= '1';

            -- DATA
            convolutional_fnn_h_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_h_l_loop)));
          elsif ((convolutional_fnn_h_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_h_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            convolutional_fnn_h_in_enable <= '1';

            -- DATA
            convolutional_fnn_h_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_h_l_loop)));
          else
            -- CONTROL
            convolutional_fnn_h_in_enable <= '0';
          end if;

          -- LOOP
          if (convolutional_fnn_w_out_x_enable = '1' and (unsigned(index_w_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_w_x_loop) = unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            index_w_l_loop <= ZERO_CONTROL;
            index_w_x_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_w_out_x_enable = '1' and (unsigned(index_w_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_w_x_loop) = unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            index_w_l_loop <= std_logic_vector(unsigned(index_w_l_loop) + unsigned(ONE_CONTROL));
            index_w_x_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_w_out_x_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_w_x_loop) < unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            index_w_x_loop <= std_logic_vector(unsigned(index_w_x_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_k_out_k_enable = '1' and (unsigned(index_k_i_loop) = unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_k_i_loop <= ZERO_CONTROL;
            index_k_l_loop <= ZERO_CONTROL;
            index_k_k_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_k_out_k_enable = '1' and (unsigned(index_k_i_loop) < unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_k_i_loop <= std_logic_vector(unsigned(index_k_i_loop) + unsigned(ONE_CONTROL));
            index_k_l_loop <= ZERO_CONTROL;
            index_k_k_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_k_out_k_enable = '1' and (unsigned(index_k_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_k_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_k_l_loop <= std_logic_vector(unsigned(index_k_l_loop) + unsigned(ONE_CONTROL));
            index_k_k_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_k_out_k_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_k_k_loop) < unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_k_k_loop <= std_logic_vector(unsigned(index_k_k_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_d_out_m_enable = '1' and (unsigned(index_d_i_loop) = unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_d_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_d_m_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_d_i_loop <= ZERO_CONTROL;
            index_d_l_loop <= ZERO_CONTROL;
            index_d_m_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_d_out_m_enable = '1' and (unsigned(index_d_i_loop) < unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_d_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_d_m_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_d_i_loop <= std_logic_vector(unsigned(index_d_i_loop) + unsigned(ONE_CONTROL));
            index_d_l_loop <= ZERO_CONTROL;
            index_d_m_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_d_out_m_enable = '1' and (unsigned(index_d_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_d_m_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_d_l_loop <= std_logic_vector(unsigned(index_d_l_loop) + unsigned(ONE_CONTROL));
            index_d_m_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_d_out_m_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_d_m_loop) < unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_d_m_loop <= std_logic_vector(unsigned(index_d_m_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_u_out_p_enable = '1' and (unsigned(index_u_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_u_p_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_u_l_loop <= ZERO_CONTROL;
            index_u_p_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_u_out_p_enable = '1' and (unsigned(index_u_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_u_p_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_u_l_loop <= std_logic_vector(unsigned(index_u_l_loop) + unsigned(ONE_CONTROL));
            index_u_p_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_u_out_p_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_u_p_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_u_p_loop <= std_logic_vector(unsigned(index_u_p_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_v_out_s_enable = '1' and (unsigned(index_v_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_v_s_loop) = unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            index_v_l_loop <= ZERO_CONTROL;
            index_v_s_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_v_out_s_enable = '1' and (unsigned(index_v_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_v_s_loop) = unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            index_v_l_loop <= std_logic_vector(unsigned(index_v_l_loop) + unsigned(ONE_CONTROL));
            index_v_s_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_v_out_s_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_v_s_loop) < unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            index_v_s_loop <= std_logic_vector(unsigned(index_v_s_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_r_out_k_enable = '1' and (unsigned(index_r_i_loop) = unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_r_k_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_r_i_loop <= ZERO_CONTROL;
            index_r_k_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_r_out_k_enable = '1' and (unsigned(index_r_i_loop) < unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_r_k_loop) = unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_r_i_loop <= std_logic_vector(unsigned(index_r_i_loop) + unsigned(ONE_CONTROL));
            index_r_k_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_r_out_k_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_r_k_loop) < unsigned(convolutional_fnn_size_w_in) - unsigned(ONE_CONTROL))) then
            index_r_k_loop <= std_logic_vector(unsigned(index_r_k_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_rho_out_m_enable = '1' and (unsigned(index_rho_i_loop) = unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_rho_m_loop) = unsigned(convolutional_fnn_size_m_in) - unsigned(ONE_CONTROL))) then
            index_rho_i_loop <= ZERO_CONTROL;
            index_rho_m_loop <= ZERO_CONTROL;
          elsif (convolutional_fnn_rho_out_m_enable = '1' and (unsigned(index_rho_i_loop) < unsigned(convolutional_fnn_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_rho_m_loop) = unsigned(convolutional_fnn_size_m_in) - unsigned(ONE_CONTROL))) then
            index_rho_i_loop <= std_logic_vector(unsigned(index_rho_i_loop) + unsigned(ONE_CONTROL));
            index_rho_m_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_rho_out_m_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_rho_m_loop) < unsigned(convolutional_fnn_size_m_in) - unsigned(ONE_CONTROL))) then
            index_rho_m_loop <= std_logic_vector(unsigned(index_rho_m_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_b_out_enable = '1' and (unsigned(index_b_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_b_l_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_b_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_b_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_b_l_loop <= std_logic_vector(unsigned(index_b_l_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_x_out_enable = '1' and (unsigned(index_x_x_loop) = unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            index_x_x_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_x_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_x_x_loop) < unsigned(convolutional_fnn_size_x_in) - unsigned(ONE_CONTROL))) then
            index_x_x_loop <= std_logic_vector(unsigned(index_x_x_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_xi_out_enable = '1' and (unsigned(index_xi_s_loop) = unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            index_xi_s_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_xi_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_xi_s_loop) < unsigned(convolutional_fnn_size_s_in) - unsigned(ONE_CONTROL))) then
            index_xi_s_loop <= std_logic_vector(unsigned(index_xi_s_loop) + unsigned(ONE_CONTROL));
          end if;

          if (convolutional_fnn_h_out_enable = '1' and (unsigned(index_h_l_loop) = unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_h_l_loop <= ZERO_CONTROL;
          elsif ((convolutional_fnn_h_out_enable = '1' or convolutional_fnn_start = '1') and (unsigned(index_h_l_loop) < unsigned(convolutional_fnn_size_l_in) - unsigned(ONE_CONTROL))) then
            index_h_l_loop <= std_logic_vector(unsigned(index_h_l_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit CONVOLUTIONAL_FNN_SECOND_RUN when convolutional_fnn_ready = '1';

        end loop CONVOLUTIONAL_FNN_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -- Signal completion of the test sequence.
    a_end_of_test : assert false
      report "END OF TEST"
      severity failure;

  end process p_main_test;

end architecture accelerator_convolutional_fnn_stimulus_architecture;
