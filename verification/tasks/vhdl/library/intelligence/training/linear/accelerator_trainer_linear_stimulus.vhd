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
  use work.accelerator_trainer_linear_pkg.all;

-- Supply clock, reset and input transactions to the accelerator trainer linear tests.

entity accelerator_trainer_linear_stimulus is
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
    -- Clock and reset for the trainer linear stimulus.
    clk : out   std_logic;
    rst : out   std_logic;

    -- VECTOR TRAINER DIFFERENTIATION
    -- CONTROL
    -- Interface values for trainer vector differentiation start.
    trainer_vector_differentiation_start : out   std_logic;
    trainer_vector_differentiation_ready : in    std_logic;

    trainer_vector_differentiation_x_in_t_enable : out   std_logic; -- for t out 0 to T-1
    trainer_vector_differentiation_x_in_l_enable : out   std_logic; -- for x out 0 to L-1

    trainer_vector_differentiation_x_out_t_enable : in    std_logic; -- for t out 0 to T-1
    trainer_vector_differentiation_x_out_l_enable : in    std_logic; -- for x out 0 to L-1

    trainer_vector_differentiation_y_out_t_enable : in    std_logic; -- for t out 0 to T-1
    trainer_vector_differentiation_y_out_l_enable : in    std_logic; -- for l out 0 to L-1

    -- DATA
    -- Interface values for trainer vector differentiation size t in.
    trainer_vector_differentiation_size_t_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    trainer_vector_differentiation_size_l_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for trainer vector differentiation length in.
    trainer_vector_differentiation_length_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for trainer vector differentiation x in.
    trainer_vector_differentiation_x_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for trainer vector differentiation y output.
    trainer_vector_differentiation_y_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- MATRIX TRAINER DIFFERENTIATION
    -- CONTROL
    -- Interface values for trainer matrix differentiation start.
    trainer_matrix_differentiation_start : out   std_logic;
    trainer_matrix_differentiation_ready : in    std_logic;

    trainer_matrix_differentiation_x_in_t_enable : out   std_logic; -- for t out 0 to T-1
    trainer_matrix_differentiation_x_in_i_enable : out   std_logic; -- for i out 0 to R-1
    trainer_matrix_differentiation_x_in_l_enable : out   std_logic; -- for l out 0 to L-1

    trainer_matrix_differentiation_x_out_t_enable : in    std_logic; -- for t out 0 to T-1
    trainer_matrix_differentiation_x_out_i_enable : in    std_logic; -- for i out 0 to R-1
    trainer_matrix_differentiation_x_out_l_enable : in    std_logic; -- for l out 0 to L-1

    trainer_matrix_differentiation_y_out_t_enable : in    std_logic; -- for t out 0 to T-1
    trainer_matrix_differentiation_y_out_i_enable : in    std_logic; -- for i out 0 to R-1
    trainer_matrix_differentiation_y_out_l_enable : in    std_logic; -- for l out 0 to L-1

    -- DATA
    -- Interface values for trainer matrix differentiation size t in.
    trainer_matrix_differentiation_size_t_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    trainer_matrix_differentiation_size_r_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    trainer_matrix_differentiation_size_l_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for trainer matrix differentiation length in.
    trainer_matrix_differentiation_length_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for trainer matrix differentiation x in.
    trainer_matrix_differentiation_x_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for trainer matrix differentiation y output.
    trainer_matrix_differentiation_y_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- TRAINER LINEAR
    -- CONTROL
    -- Interface values for trainer linear start.
    trainer_linear_start : out   std_logic;
    trainer_linear_ready : in    std_logic;

    trainer_linear_x_in_t_enable : out   std_logic; -- for t out 0 to T-1
    trainer_linear_x_in_x_enable : out   std_logic; -- for x out 0 to X-1

    trainer_linear_x_out_t_enable : in    std_logic; -- for t out 0 to T-1
    trainer_linear_x_out_x_enable : in    std_logic; -- for x out 0 to X-1

    trainer_linear_h_in_t_enable : out   std_logic; -- for t out 0 to T-1
    trainer_linear_h_in_l_enable : out   std_logic; -- for l out 0 to L-1

    trainer_linear_h_out_t_enable : in    std_logic; -- for t out 0 to T-1
    trainer_linear_h_out_l_enable : in    std_logic; -- for l out 0 to L-1

    trainer_linear_w_out_l_enable : in    std_logic; -- for l out 0 to L-1
    trainer_linear_w_out_x_enable : in    std_logic; -- for x out 0 to X-1

    trainer_linear_b_out_enable : in    std_logic; -- for l out 0 to L-1

    -- DATA
    -- Interface values for trainer linear size t in.
    trainer_linear_size_t_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    trainer_linear_size_x_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    trainer_linear_size_l_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for trainer linear x in.
    trainer_linear_x_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    trainer_linear_h_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface values for trainer linear w output.
    trainer_linear_w_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    trainer_linear_b_out : in    std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_trainer_linear_stimulus;

-- Simulation logic for the trainer linear stimulus.

architecture accelerator_trainer_linear_stimulus_architecture of accelerator_trainer_linear_stimulus is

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
  -- Position counters for h t loop.
  signal index_h_t_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_h_l_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for x t loop.
  signal index_x_t_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_x_x_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for x i loop.
  signal index_x_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_x_l_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- GLOBAL
  -- Clock and reset for the trainer linear stimulus.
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
  trainer_vector_differentiation_start <= start_int;

  trainer_linear_start <= start_int;

  -- MATRIX-FUNCTIONALITY
  trainer_matrix_differentiation_start <= start_int;

  ------------------------------------------------------------------------------
  -- STIMULUS
  ------------------------------------------------------------------------------

  -- Run the test sequence and check its completion.
  p_main_test : process
  begin

    if (STIMULUS_ACCELERATOR_TRAINER_VECTOR_DIFFERENTIATION_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_TRAINER_VECTOR_DIFFERENTIATION_TEST              ";
      -------------------------------------------------------------------

      -- DATA
      trainer_vector_differentiation_size_t_in <= FOUR_CONTROL;
      trainer_vector_differentiation_size_l_in <= FOUR_CONTROL;

      trainer_vector_differentiation_length_in <= FOUR_UDATA;

      if (STIMULUS_ACCELERATOR_TRAINER_VECTOR_DIFFERENTIATION_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TRAINER_VECTOR_DIFFERENTIATION_CASE 0            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        trainer_vector_differentiation_x_in <= ZERO_DATA;

        -- LOOP
        index_x_t_loop <= ZERO_CONTROL;
        index_x_l_loop <= ZERO_CONTROL;

        TRAINER_VECTOR_DIFFERENTIATION_FIRST_RUN : loop

          if (trainer_vector_differentiation_x_out_t_enable = '1' and trainer_vector_differentiation_x_out_l_enable = '1' and unsigned(index_x_t_loop) = unsigned(ZERO_CONTROL) and unsigned(index_x_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_vector_differentiation_x_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_vector_differentiation_x_in_t_enable <= '1';
            trainer_vector_differentiation_x_in_l_enable <= '1';
          elsif (trainer_vector_differentiation_x_out_t_enable = '1' and trainer_vector_differentiation_x_out_l_enable = '1' and unsigned(index_x_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_vector_differentiation_x_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_vector_differentiation_x_in_t_enable <= '1';
            trainer_vector_differentiation_x_in_l_enable <= '1';
          elsif (trainer_vector_differentiation_x_out_l_enable = '1' and unsigned(index_x_l_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_vector_differentiation_x_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_vector_differentiation_x_in_l_enable <= '1';
          else
            -- CONTROL
            trainer_vector_differentiation_x_in_t_enable <= '0';
            trainer_vector_differentiation_x_in_l_enable <= '0';
          end if;

          -- LOOP
          if (trainer_vector_differentiation_x_out_l_enable = '1' and (unsigned(index_x_t_loop) = unsigned(trainer_vector_differentiation_size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_l_loop) = unsigned(trainer_vector_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_t_loop <= ZERO_CONTROL;
            index_x_l_loop <= ZERO_CONTROL;
          elsif (trainer_vector_differentiation_x_out_l_enable = '1' and (unsigned(index_x_t_loop) < unsigned(trainer_vector_differentiation_size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_l_loop) = unsigned(trainer_vector_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_t_loop <= std_logic_vector(unsigned(index_x_t_loop) + unsigned(ONE_CONTROL));
            index_x_l_loop <= ZERO_CONTROL;
          elsif ((trainer_vector_differentiation_x_out_l_enable = '1' or trainer_vector_differentiation_start = '1') and (unsigned(index_x_l_loop) < unsigned(trainer_vector_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_l_loop <= std_logic_vector(unsigned(index_x_l_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TRAINER_VECTOR_DIFFERENTIATION_FIRST_RUN when trainer_vector_differentiation_ready = '1';

        end loop TRAINER_VECTOR_DIFFERENTIATION_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_TRAINER_VECTOR_DIFFERENTIATION_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TRAINER_VECTOR_DIFFERENTIATION_CASE 1            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        trainer_vector_differentiation_x_in <= ZERO_DATA;

        -- LOOP
        index_x_t_loop <= ZERO_CONTROL;
        index_x_l_loop <= ZERO_CONTROL;

        TRAINER_VECTOR_DIFFERENTIATION_SECOND_RUN : loop

          if (trainer_vector_differentiation_x_out_t_enable = '1' and trainer_vector_differentiation_x_out_l_enable = '1' and unsigned(index_x_t_loop) = unsigned(ZERO_CONTROL) and unsigned(index_x_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_vector_differentiation_x_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_vector_differentiation_x_in_t_enable <= '1';
            trainer_vector_differentiation_x_in_l_enable <= '1';
          elsif (trainer_vector_differentiation_x_out_t_enable = '1' and trainer_vector_differentiation_x_out_l_enable = '1' and unsigned(index_x_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_vector_differentiation_x_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_vector_differentiation_x_in_t_enable <= '1';
            trainer_vector_differentiation_x_in_l_enable <= '1';
          elsif (trainer_vector_differentiation_x_out_l_enable = '1' and unsigned(index_x_l_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_vector_differentiation_x_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_vector_differentiation_x_in_l_enable <= '1';
          else
            -- CONTROL
            trainer_vector_differentiation_x_in_t_enable <= '0';
            trainer_vector_differentiation_x_in_l_enable <= '0';
          end if;

          -- LOOP
          if (trainer_vector_differentiation_x_out_l_enable = '1' and (unsigned(index_x_t_loop) = unsigned(trainer_vector_differentiation_size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_l_loop) = unsigned(trainer_vector_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_t_loop <= ZERO_CONTROL;
            index_x_l_loop <= ZERO_CONTROL;
          elsif (trainer_vector_differentiation_x_out_l_enable = '1' and (unsigned(index_x_t_loop) < unsigned(trainer_vector_differentiation_size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_l_loop) = unsigned(trainer_vector_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_t_loop <= std_logic_vector(unsigned(index_x_t_loop) + unsigned(ONE_CONTROL));
            index_x_l_loop <= ZERO_CONTROL;
          elsif ((trainer_vector_differentiation_x_out_l_enable = '1' or trainer_vector_differentiation_start = '1') and (unsigned(index_x_l_loop) < unsigned(trainer_vector_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_l_loop <= std_logic_vector(unsigned(index_x_l_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TRAINER_VECTOR_DIFFERENTIATION_SECOND_RUN when trainer_vector_differentiation_ready = '1';

        end loop TRAINER_VECTOR_DIFFERENTIATION_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_TRAINER_MATRIX_DIFFERENTIATION_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_TRAINER_MATRIX_DIFFERENTIATION_TEST              ";
      -------------------------------------------------------------------

      -- DATA
      trainer_matrix_differentiation_size_t_in <= FOUR_CONTROL;
      trainer_matrix_differentiation_size_r_in <= FOUR_CONTROL;
      trainer_matrix_differentiation_size_l_in <= FOUR_CONTROL;

      trainer_matrix_differentiation_length_in <= FOUR_UDATA;

      if (STIMULUS_ACCELERATOR_TRAINER_MATRIX_DIFFERENTIATION_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TRAINER_MATRIX_DIFFERENTIATION_CASE 0            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        trainer_matrix_differentiation_x_in <= ZERO_DATA;

        -- LOOP
        index_x_t_loop <= ZERO_CONTROL;
        index_x_i_loop <= ZERO_CONTROL;
        index_x_l_loop <= ZERO_CONTROL;

        TRAINER_MATRIX_DIFFERENTIATION_FIRST_RUN : loop

          if (trainer_matrix_differentiation_x_out_t_enable = '1' and trainer_matrix_differentiation_x_out_i_enable = '1' and trainer_matrix_differentiation_x_out_l_enable = '1' and unsigned(index_x_t_loop) = unsigned(ZERO_CONTROL) and unsigned(index_x_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_x_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_matrix_differentiation_x_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_i_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_matrix_differentiation_x_in_t_enable <= '1';
            trainer_matrix_differentiation_x_in_i_enable <= '1';
            trainer_matrix_differentiation_x_in_l_enable <= '1';
          elsif (trainer_matrix_differentiation_x_out_t_enable = '1' and trainer_matrix_differentiation_x_out_i_enable = '1' and trainer_matrix_differentiation_x_out_l_enable = '1' and unsigned(index_x_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_x_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_matrix_differentiation_x_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_i_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_matrix_differentiation_x_in_t_enable <= '1';
            trainer_matrix_differentiation_x_in_i_enable <= '1';
            trainer_matrix_differentiation_x_in_l_enable <= '1';
          elsif (trainer_matrix_differentiation_x_out_i_enable = '1' and trainer_matrix_differentiation_x_out_l_enable = '1' and unsigned(index_x_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_matrix_differentiation_x_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_i_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_matrix_differentiation_x_in_i_enable <= '1';
            trainer_matrix_differentiation_x_in_l_enable <= '1';
          elsif (trainer_matrix_differentiation_x_out_l_enable = '1' and unsigned(index_x_l_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_matrix_differentiation_x_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_i_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_matrix_differentiation_x_in_l_enable <= '1';
          else
            -- CONTROL
            trainer_matrix_differentiation_x_in_t_enable <= '0';
            trainer_matrix_differentiation_x_in_i_enable <= '0';
            trainer_matrix_differentiation_x_in_l_enable <= '0';
          end if;

          -- LOOP
          if (trainer_matrix_differentiation_x_out_l_enable = '1' and (unsigned(index_x_t_loop) = unsigned(trainer_matrix_differentiation_size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_i_loop) = unsigned(trainer_matrix_differentiation_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_l_loop) = unsigned(trainer_matrix_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_t_loop <= ZERO_CONTROL;
            index_x_i_loop <= ZERO_CONTROL;
            index_x_l_loop <= ZERO_CONTROL;
          elsif (trainer_matrix_differentiation_x_out_l_enable = '1' and (unsigned(index_x_t_loop) < unsigned(trainer_matrix_differentiation_size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_i_loop) = unsigned(trainer_matrix_differentiation_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_l_loop) = unsigned(trainer_matrix_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_t_loop <= std_logic_vector(unsigned(index_x_t_loop) + unsigned(ONE_CONTROL));
            index_x_i_loop <= ZERO_CONTROL;
            index_x_l_loop <= ZERO_CONTROL;
          elsif (trainer_matrix_differentiation_x_out_l_enable = '1' and (unsigned(index_x_i_loop) < unsigned(trainer_matrix_differentiation_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_l_loop) = unsigned(trainer_matrix_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_i_loop <= std_logic_vector(unsigned(index_x_i_loop) + unsigned(ONE_CONTROL));
            index_x_l_loop <= ZERO_CONTROL;
          elsif ((trainer_matrix_differentiation_x_out_l_enable = '1' or trainer_matrix_differentiation_start = '1') and (unsigned(index_x_l_loop) < unsigned(trainer_matrix_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_l_loop <= std_logic_vector(unsigned(index_x_l_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TRAINER_MATRIX_DIFFERENTIATION_FIRST_RUN when trainer_matrix_differentiation_ready = '1';

        end loop TRAINER_MATRIX_DIFFERENTIATION_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_TRAINER_MATRIX_DIFFERENTIATION_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TRAINER_MATRIX_DIFFERENTIATION_CASE 1            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        trainer_matrix_differentiation_x_in <= ZERO_DATA;

        -- LOOP
        index_x_t_loop <= ZERO_CONTROL;
        index_x_i_loop <= ZERO_CONTROL;
        index_x_l_loop <= ZERO_CONTROL;

        TRAINER_MATRIX_DIFFERENTIATION_SECOND_RUN : loop

          if (trainer_matrix_differentiation_x_out_t_enable = '1' and trainer_matrix_differentiation_x_out_i_enable = '1' and trainer_matrix_differentiation_x_out_l_enable = '1' and unsigned(index_x_t_loop) = unsigned(ZERO_CONTROL) and unsigned(index_x_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_x_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_matrix_differentiation_x_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_i_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_matrix_differentiation_x_in_t_enable <= '1';
            trainer_matrix_differentiation_x_in_i_enable <= '1';
            trainer_matrix_differentiation_x_in_l_enable <= '1';
          elsif (trainer_matrix_differentiation_x_out_t_enable = '1' and trainer_matrix_differentiation_x_out_i_enable = '1' and trainer_matrix_differentiation_x_out_l_enable = '1' and unsigned(index_x_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_x_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_matrix_differentiation_x_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_i_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_matrix_differentiation_x_in_t_enable <= '1';
            trainer_matrix_differentiation_x_in_i_enable <= '1';
            trainer_matrix_differentiation_x_in_l_enable <= '1';
          elsif (trainer_matrix_differentiation_x_out_i_enable = '1' and trainer_matrix_differentiation_x_out_l_enable = '1' and unsigned(index_x_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_matrix_differentiation_x_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_i_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_matrix_differentiation_x_in_i_enable <= '1';
            trainer_matrix_differentiation_x_in_l_enable <= '1';
          elsif (trainer_matrix_differentiation_x_out_l_enable = '1' and unsigned(index_x_l_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_matrix_differentiation_x_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_i_loop)), to_integer(unsigned(index_x_l_loop)));

            -- CONTROL
            trainer_matrix_differentiation_x_in_l_enable <= '1';
          else
            -- CONTROL
            trainer_matrix_differentiation_x_in_t_enable <= '0';
            trainer_matrix_differentiation_x_in_i_enable <= '0';
            trainer_matrix_differentiation_x_in_l_enable <= '0';
          end if;

          -- LOOP
          if (trainer_matrix_differentiation_x_out_l_enable = '1' and (unsigned(index_x_t_loop) = unsigned(trainer_matrix_differentiation_size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_i_loop) = unsigned(trainer_matrix_differentiation_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_l_loop) = unsigned(trainer_matrix_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_t_loop <= ZERO_CONTROL;
            index_x_i_loop <= ZERO_CONTROL;
            index_x_l_loop <= ZERO_CONTROL;
          elsif (trainer_matrix_differentiation_x_out_l_enable = '1' and (unsigned(index_x_t_loop) < unsigned(trainer_matrix_differentiation_size_t_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_i_loop) = unsigned(trainer_matrix_differentiation_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_l_loop) = unsigned(trainer_matrix_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_t_loop <= std_logic_vector(unsigned(index_x_t_loop) + unsigned(ONE_CONTROL));
            index_x_i_loop <= ZERO_CONTROL;
            index_x_l_loop <= ZERO_CONTROL;
          elsif (trainer_matrix_differentiation_x_out_l_enable = '1' and (unsigned(index_x_i_loop) < unsigned(trainer_matrix_differentiation_size_r_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_l_loop) = unsigned(trainer_matrix_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_i_loop <= std_logic_vector(unsigned(index_x_i_loop) + unsigned(ONE_CONTROL));
            index_x_l_loop <= ZERO_CONTROL;
          elsif ((trainer_matrix_differentiation_x_out_l_enable = '1' or trainer_matrix_differentiation_start = '1') and (unsigned(index_x_l_loop) < unsigned(trainer_matrix_differentiation_size_l_in) - unsigned(ONE_CONTROL))) then
            index_x_l_loop <= std_logic_vector(unsigned(index_x_l_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TRAINER_MATRIX_DIFFERENTIATION_SECOND_RUN when trainer_matrix_differentiation_ready = '1';

        end loop TRAINER_MATRIX_DIFFERENTIATION_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_TRAINER_LINEAR_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_TRAINER_LINEAR_TEST                              ";
      -------------------------------------------------------------------

      -- DATA
      trainer_linear_size_t_in <= FOUR_CONTROL;
      trainer_linear_size_x_in <= FOUR_CONTROL;
      trainer_linear_size_l_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_TRAINER_LINEAR_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TRAINER_LINEAR_CASE 0                            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        trainer_linear_h_in <= ZERO_DATA;
        trainer_linear_x_in <= ZERO_DATA;

        -- LOOP
        index_h_t_loop <= ZERO_CONTROL;
        index_h_l_loop <= ZERO_CONTROL;

        index_x_t_loop <= ZERO_CONTROL;
        index_x_x_loop <= ZERO_CONTROL;

        TRAINER_LINEAR_FIRST_RUN : loop

          if (trainer_linear_h_out_t_enable = '1' and trainer_linear_h_out_l_enable = '1' and unsigned(index_h_t_loop) = unsigned(ZERO_CONTROL) and unsigned(index_h_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_linear_h_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_h_t_loop)), to_integer(unsigned(index_h_l_loop)));

            -- CONTROL
            trainer_linear_h_in_t_enable <= '1';
            trainer_linear_h_in_l_enable <= '1';
          elsif (trainer_linear_h_out_t_enable = '1' and trainer_linear_h_out_l_enable = '1' and unsigned(index_h_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_linear_h_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_h_t_loop)), to_integer(unsigned(index_h_l_loop)));

            -- CONTROL
            trainer_linear_h_in_t_enable <= '1';
            trainer_linear_h_in_l_enable <= '1';
          elsif (trainer_linear_h_out_l_enable = '1' and unsigned(index_h_l_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_linear_h_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_h_t_loop)), to_integer(unsigned(index_h_l_loop)));

            -- CONTROL
            trainer_linear_h_in_l_enable <= '1';
          else
            -- CONTROL
            trainer_linear_h_in_t_enable <= '0';
            trainer_linear_h_in_l_enable <= '0';
          end if;

          if (trainer_linear_x_out_t_enable = '1' and trainer_linear_x_out_x_enable = '1' and unsigned(index_x_t_loop) = unsigned(ZERO_CONTROL) and unsigned(index_x_x_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_linear_x_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_x_loop)));

            -- CONTROL
            trainer_linear_x_in_t_enable <= '1';
            trainer_linear_x_in_x_enable <= '1';
          elsif (trainer_linear_x_out_t_enable = '1' and trainer_linear_x_out_x_enable = '1' and unsigned(index_x_x_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_linear_x_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_x_loop)));

            -- CONTROL
            trainer_linear_x_in_t_enable <= '1';
            trainer_linear_x_in_x_enable <= '1';
          elsif (trainer_linear_x_out_x_enable = '1' and unsigned(index_x_x_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_linear_x_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_x_loop)));

            -- CONTROL
            trainer_linear_x_in_x_enable <= '1';
          else
            -- CONTROL
            trainer_linear_x_in_t_enable <= '0';
            trainer_linear_x_in_x_enable <= '0';
          end if;

          -- LOOP
          if (trainer_linear_h_out_l_enable = '1' and (unsigned(index_h_t_loop) = unsigned(trainer_linear_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_h_l_loop) = unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL))) then
            index_h_t_loop <= ZERO_CONTROL;
            index_h_l_loop <= ZERO_CONTROL;
          elsif (trainer_linear_h_out_l_enable = '1' and (unsigned(index_h_t_loop) < unsigned(trainer_linear_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_h_l_loop) = unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL))) then
            index_h_t_loop <= std_logic_vector(unsigned(index_h_t_loop) + unsigned(ONE_CONTROL));
            index_h_l_loop <= ZERO_CONTROL;
          elsif ((trainer_linear_h_out_l_enable = '1' or trainer_linear_start = '1') and (unsigned(index_h_l_loop) < unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL))) then
            index_h_l_loop <= std_logic_vector(unsigned(index_h_l_loop) + unsigned(ONE_CONTROL));
          end if;

          if (trainer_linear_x_out_x_enable = '1' and (unsigned(index_x_t_loop) = unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_x_loop) = unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL))) then
            index_x_t_loop <= ZERO_CONTROL;
            index_x_x_loop <= ZERO_CONTROL;
          elsif (trainer_linear_x_out_x_enable = '1' and (unsigned(index_x_t_loop) < unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_x_loop) = unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL))) then
            index_x_t_loop <= std_logic_vector(unsigned(index_x_t_loop) + unsigned(ONE_CONTROL));
            index_x_x_loop <= ZERO_CONTROL;
          elsif ((trainer_linear_x_out_x_enable = '1' or trainer_linear_start = '1') and (unsigned(index_x_x_loop) < unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL))) then
            index_x_x_loop <= std_logic_vector(unsigned(index_x_x_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TRAINER_LINEAR_FIRST_RUN when trainer_linear_ready = '1';

        end loop TRAINER_LINEAR_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_TRAINER_LINEAR_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TRAINER_LINEAR_CASE 1                            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        trainer_linear_h_in <= ZERO_DATA;
        trainer_linear_x_in <= ZERO_DATA;

        -- LOOP
        index_h_t_loop <= ZERO_CONTROL;
        index_h_l_loop <= ZERO_CONTROL;

        index_x_t_loop <= ZERO_CONTROL;
        index_x_x_loop <= ZERO_CONTROL;

        TRAINER_LINEAR_SECOND_RUN : loop

          if (trainer_linear_h_out_t_enable = '1' and trainer_linear_h_out_l_enable = '1' and unsigned(index_h_t_loop) = unsigned(ZERO_CONTROL) and unsigned(index_h_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_linear_h_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_h_t_loop)), to_integer(unsigned(index_h_l_loop)));

            -- CONTROL
            trainer_linear_h_in_t_enable <= '1';
            trainer_linear_h_in_l_enable <= '1';
          elsif (trainer_linear_h_out_t_enable = '1' and trainer_linear_h_out_l_enable = '1' and unsigned(index_h_l_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_linear_h_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_h_t_loop)), to_integer(unsigned(index_h_l_loop)));

            -- CONTROL
            trainer_linear_h_in_t_enable <= '1';
            trainer_linear_h_in_l_enable <= '1';
          elsif (trainer_linear_h_out_l_enable = '1' and unsigned(index_h_l_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_linear_h_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_h_t_loop)), to_integer(unsigned(index_h_l_loop)));

            -- CONTROL
            trainer_linear_h_in_l_enable <= '1';
          else
            -- CONTROL
            trainer_linear_h_in_t_enable <= '0';
            trainer_linear_h_in_l_enable <= '0';
          end if;

          if (trainer_linear_x_out_t_enable = '1' and trainer_linear_x_out_x_enable = '1' and unsigned(index_x_t_loop) = unsigned(ZERO_CONTROL) and unsigned(index_x_x_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_linear_x_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_x_loop)));

            -- CONTROL
            trainer_linear_x_in_t_enable <= '1';
            trainer_linear_x_in_x_enable <= '1';
          elsif (trainer_linear_x_out_t_enable = '1' and trainer_linear_x_out_x_enable = '1' and unsigned(index_x_x_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_linear_x_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_x_loop)));

            -- CONTROL
            trainer_linear_x_in_t_enable <= '1';
            trainer_linear_x_in_x_enable <= '1';
          elsif (trainer_linear_x_out_x_enable = '1' and unsigned(index_x_x_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            trainer_linear_x_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_x_t_loop)), to_integer(unsigned(index_x_x_loop)));

            -- CONTROL
            trainer_linear_x_in_x_enable <= '1';
          else
            -- CONTROL
            trainer_linear_x_in_t_enable <= '0';
            trainer_linear_x_in_x_enable <= '0';
          end if;

          -- LOOP
          if (trainer_linear_h_out_l_enable = '1' and (unsigned(index_h_t_loop) = unsigned(trainer_linear_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_h_l_loop) = unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL))) then
            index_h_t_loop <= ZERO_CONTROL;
            index_h_l_loop <= ZERO_CONTROL;
          elsif (trainer_linear_h_out_l_enable = '1' and (unsigned(index_h_t_loop) < unsigned(trainer_linear_size_l_in) - unsigned(ONE_CONTROL)) and (unsigned(index_h_l_loop) = unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL))) then
            index_h_t_loop <= std_logic_vector(unsigned(index_h_t_loop) + unsigned(ONE_CONTROL));
            index_h_l_loop <= ZERO_CONTROL;
          elsif ((trainer_linear_h_out_l_enable = '1' or trainer_linear_start = '1') and (unsigned(index_h_l_loop) < unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL))) then
            index_h_l_loop <= std_logic_vector(unsigned(index_h_l_loop) + unsigned(ONE_CONTROL));
          end if;

          if (trainer_linear_x_out_x_enable = '1' and (unsigned(index_x_t_loop) = unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_x_loop) = unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL))) then
            index_x_t_loop <= ZERO_CONTROL;
            index_x_x_loop <= ZERO_CONTROL;
          elsif (trainer_linear_x_out_x_enable = '1' and (unsigned(index_x_t_loop) < unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL)) and (unsigned(index_x_x_loop) = unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL))) then
            index_x_t_loop <= std_logic_vector(unsigned(index_x_t_loop) + unsigned(ONE_CONTROL));
            index_x_x_loop <= ZERO_CONTROL;
          elsif ((trainer_linear_x_out_x_enable = '1' or trainer_linear_start = '1') and (unsigned(index_x_x_loop) < unsigned(trainer_linear_size_x_in) - unsigned(ONE_CONTROL))) then
            index_x_x_loop <= std_logic_vector(unsigned(index_x_x_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TRAINER_LINEAR_SECOND_RUN when trainer_linear_ready = '1';

        end loop TRAINER_LINEAR_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -- Signal completion of the test sequence.
    a_end_of_test : assert false
      report "END OF TEST"
      severity failure;

  end process p_main_test;

end architecture accelerator_trainer_linear_stimulus_architecture;
