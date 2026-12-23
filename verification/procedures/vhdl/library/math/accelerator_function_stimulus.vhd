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
-- out the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included out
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
  use work.accelerator_function_pkg.all;

-- Supply clock, reset and input transactions to the accelerator function tests.

entity accelerator_function_stimulus is
  generic (
    -- SYSTEM-SIZE
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4;

    X : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- x out 0 to X-1
    Y : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- y out 0 to Y-1
    N : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- j out 0 to N-1
    W : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- k out 0 to W-1
    L : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- l out 0 to L-1
    R : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE))  -- i out 0 to R-1
  );
  port (
    -- GLOBAL
    -- Clock and reset for the function stimulus.
    clk : out   std_logic;
    rst : out   std_logic;

    ------------------------------------------------------------------------------
    -- STIMULUS SCALAR
    ------------------------------------------------------------------------------

    -- SCALAR LOGISTIC
    -- CONTROL
    -- Interface values for scalar logistic start.
    scalar_logistic_start : out   std_logic;
    scalar_logistic_ready : in    std_logic;

    -- DATA
    -- Interface values for scalar logistic data in.
    scalar_logistic_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_logistic_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- SCALAR ONEPLUS
    -- CONTROL
    -- Interface values for scalar oneplus start.
    scalar_oneplus_start : out   std_logic;
    scalar_oneplus_ready : in    std_logic;

    -- DATA
    -- Interface values for scalar oneplus data in.
    scalar_oneplus_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_oneplus_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    ------------------------------------------------------------------------------
    -- STIMULUS VECTOR
    ------------------------------------------------------------------------------

    -- VECTOR LOGISTIC
    -- CONTROL
    -- Interface values for vector logistic start.
    vector_logistic_start : out   std_logic;
    vector_logistic_ready : in    std_logic;

    -- Enable transfers on the vector logistic data in path.
    vector_logistic_data_in_enable : out   std_logic;

    -- Enable transfers on the vector logistic data output path.
    vector_logistic_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector logistic size in.
    vector_logistic_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_logistic_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_logistic_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- VECTOR ONEPLUS
    -- CONTROL
    -- Interface values for vector oneplus start.
    vector_oneplus_start : out   std_logic;
    vector_oneplus_ready : in    std_logic;

    -- Enable transfers on the vector oneplus data in path.
    vector_oneplus_data_in_enable : out   std_logic;

    -- Enable transfers on the vector oneplus data output path.
    vector_oneplus_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector oneplus size in.
    vector_oneplus_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_oneplus_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_oneplus_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    ------------------------------------------------------------------------------
    -- STIMULUS MATRIX
    ------------------------------------------------------------------------------

    -- MATRIX LOGISTIC
    -- CONTROL
    -- Interface values for matrix logistic start.
    matrix_logistic_start : out   std_logic;
    matrix_logistic_ready : in    std_logic;

    -- Enable transfers on the matrix logistic data input i path.
    matrix_logistic_data_in_i_enable : out   std_logic;
    matrix_logistic_data_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix logistic data output i path.
    matrix_logistic_data_out_i_enable : in    std_logic;
    matrix_logistic_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix logistic size i in.
    matrix_logistic_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_logistic_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_logistic_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_logistic_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- MATRIX ONEPLUS
    -- CONTROL
    -- Interface values for matrix oneplus start.
    matrix_oneplus_start : out   std_logic;
    matrix_oneplus_ready : in    std_logic;

    -- Enable transfers on the matrix oneplus data input i path.
    matrix_oneplus_data_in_i_enable : out   std_logic;
    matrix_oneplus_data_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix oneplus data output i path.
    matrix_oneplus_data_out_i_enable : in    std_logic;
    matrix_oneplus_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix oneplus size i in.
    matrix_oneplus_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_oneplus_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_oneplus_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_oneplus_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_function_stimulus;

-- Simulation logic for the function stimulus.

architecture accelerator_function_stimulus_architecture of accelerator_function_stimulus is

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
  -- Position counters for i loop.
  signal index_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- GLOBAL
  -- Clock and reset for the function stimulus.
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

  -- SCALAR-FUNCTIONALITY
  scalar_logistic_start <= start_int;
  scalar_oneplus_start  <= start_int;

  -- VECTOR-FUNCTIONALITY
  vector_logistic_start <= start_int;
  vector_oneplus_start  <= start_int;

  -- MATRIX-FUNCTIONALITY
  matrix_logistic_start <= start_int;
  matrix_oneplus_start  <= start_int;

  ------------------------------------------------------------------------------
  -- STIMULUS
  ------------------------------------------------------------------------------

  -- Run the test sequence and check its completion.
  p_main_test : process
  begin

    -------------------------------------------------------------------
    -- SCALAR-FUNCTION
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_SCALAR_LOGISTIC_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_LOGISTIC_TEST                             ";
      -------------------------------------------------------------------

      if (STIMULUS_ACCELERATOR_SCALAR_LOGISTIC_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_LOGISTIC_CASE 0                           ";
        -------------------------------------------------------------------

        scalar_logistic_data_in <= SCALAR_SAMPLE_A;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_LOGISTIC_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_LOGISTIC_CASE 1                           ";
        -------------------------------------------------------------------

        scalar_logistic_data_in <= SCALAR_SAMPLE_B;
      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_SCALAR_ONEPLUS_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_ONEPLUS_TEST                              ";
      -------------------------------------------------------------------

      if (STIMULUS_ACCELERATOR_SCALAR_ONEPLUS_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_ONEPLUS_CASE 0                            ";
        -------------------------------------------------------------------

        scalar_oneplus_data_in <= SCALAR_SAMPLE_A;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_ONEPLUS_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_ONEPLUS_CASE 1                            ";
        -------------------------------------------------------------------

        scalar_oneplus_data_in <= SCALAR_SAMPLE_B;
      end if;

      wait for WORKING;
    end if;

    -------------------------------------------------------------------
    -- VECTOR-FUNCTION
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_VECTOR_LOGISTIC_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_LOGISTIC_TEST                             ";
      -------------------------------------------------------------------

      -- DATA
      vector_logistic_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_LOGISTIC_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_LOGISTIC_CASE 0                           ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_logistic_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_LOGISTIC_FIRST_RUN : loop

          if (vector_logistic_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_logistic_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_logistic_data_in_enable <= '1';

            -- DATA
            vector_logistic_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_logistic_data_out_enable = '1' or vector_logistic_start = '1') and (unsigned(index_i_loop) < unsigned(vector_logistic_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_logistic_data_in_enable <= '1';

            -- DATA
            vector_logistic_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_logistic_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_LOGISTIC_FIRST_RUN when vector_logistic_ready = '1';

        end loop VECTOR_LOGISTIC_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_LOGISTIC_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_LOGISTIC_CASE 1                           ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_logistic_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_LOGISTIC_SECOND_RUN : loop

          if ((vector_logistic_data_out_enable = '1') and (unsigned(index_i_loop) = unsigned(vector_logistic_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_logistic_data_in_enable <= '1';

            -- DATA
            vector_logistic_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif (((vector_logistic_data_out_enable = '1') or (vector_logistic_start = '1')) and (unsigned(index_i_loop) < unsigned(vector_logistic_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_logistic_data_in_enable <= '1';

            -- DATA
            vector_logistic_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_logistic_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_LOGISTIC_SECOND_RUN when vector_logistic_ready = '1';

        end loop VECTOR_LOGISTIC_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_VECTOR_ONEPLUS_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_ONEPLUS_TEST                              ";
      -------------------------------------------------------------------

      -- DATA
      vector_oneplus_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_ONEPLUS_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_ONEPLUS_CASE 0                            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_oneplus_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_ONEPLUS_FIRST_RUN : loop

          if (vector_oneplus_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_oneplus_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_oneplus_data_in_enable <= '1';

            -- DATA
            vector_oneplus_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_oneplus_data_out_enable = '1' or vector_oneplus_start = '1') and (unsigned(index_i_loop) < unsigned(vector_oneplus_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_oneplus_data_in_enable <= '1';

            -- DATA
            vector_oneplus_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_oneplus_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_ONEPLUS_FIRST_RUN when vector_oneplus_ready = '1';

        end loop VECTOR_ONEPLUS_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_ONEPLUS_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_ONEPLUS_CASE 1                            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_oneplus_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_ONEPLUS_SECOND_RUN : loop

          if ((vector_oneplus_data_out_enable = '1') and (unsigned(index_i_loop) = unsigned(vector_oneplus_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_oneplus_data_in_enable <= '1';

            -- DATA
            vector_oneplus_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif (((vector_oneplus_data_out_enable = '1') or (vector_oneplus_start = '1')) and (unsigned(index_i_loop) < unsigned(vector_oneplus_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_oneplus_data_in_enable <= '1';

            -- DATA
            vector_oneplus_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_oneplus_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_ONEPLUS_SECOND_RUN when vector_oneplus_ready = '1';

        end loop VECTOR_ONEPLUS_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -------------------------------------------------------------------
    -- MATRIX-FUNCTION
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_MATRIX_LOGISTIC_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_LOGISTIC_TEST                             ";
      -------------------------------------------------------------------

      -- DATA
      matrix_logistic_size_i_in <= FOUR_CONTROL;
      matrix_logistic_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_LOGISTIC_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_LOGISTIC_CASE 0                           ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_logistic_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_LOGISTIC_FIRST_RUN : loop

          if (matrix_logistic_data_out_i_enable = '1' and matrix_logistic_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_logistic_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_logistic_data_in_i_enable <= '1';
            matrix_logistic_data_in_j_enable <= '1';
          elsif (matrix_logistic_data_out_i_enable = '1' and matrix_logistic_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_logistic_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_logistic_data_in_i_enable <= '1';
            matrix_logistic_data_in_j_enable <= '1';
          elsif (matrix_logistic_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_logistic_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_logistic_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_logistic_data_in_i_enable <= '0';
            matrix_logistic_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_logistic_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_logistic_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_logistic_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_logistic_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_logistic_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_logistic_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_logistic_data_out_j_enable = '1' or matrix_logistic_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_logistic_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_LOGISTIC_FIRST_RUN when matrix_logistic_ready = '1';

        end loop MATRIX_LOGISTIC_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_LOGISTIC_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_LOGISTIC_CASE 1                           ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_logistic_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_LOGISTIC_SECOND_RUN : loop

          if (matrix_logistic_data_out_i_enable = '1' and matrix_logistic_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_logistic_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_logistic_data_in_i_enable <= '1';
            matrix_logistic_data_in_j_enable <= '1';
          elsif (matrix_logistic_data_out_i_enable = '1' and matrix_logistic_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_logistic_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_logistic_data_in_i_enable <= '1';
            matrix_logistic_data_in_j_enable <= '1';
          elsif (matrix_logistic_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_logistic_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_logistic_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_logistic_data_in_i_enable <= '0';
            matrix_logistic_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_logistic_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_logistic_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_logistic_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_logistic_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_logistic_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_logistic_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_logistic_data_out_j_enable = '1' or matrix_logistic_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_logistic_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_LOGISTIC_SECOND_RUN when matrix_logistic_ready = '1';

        end loop MATRIX_LOGISTIC_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_MATRIX_ONEPLUS_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_ONEPLUS_TEST                              ";
      -------------------------------------------------------------------

      -- DATA
      matrix_oneplus_size_i_in <= FOUR_CONTROL;
      matrix_oneplus_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_ONEPLUS_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_ONEPLUS_CASE 0                            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_oneplus_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_ONEPLUS_FIRST_RUN : loop

          if (matrix_oneplus_data_out_i_enable = '1' and matrix_oneplus_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_oneplus_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_oneplus_data_in_i_enable <= '1';
            matrix_oneplus_data_in_j_enable <= '1';
          elsif (matrix_oneplus_data_out_i_enable = '1' and matrix_oneplus_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_oneplus_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_oneplus_data_in_i_enable <= '1';
            matrix_oneplus_data_in_j_enable <= '1';
          elsif (matrix_oneplus_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_oneplus_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_oneplus_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_oneplus_data_in_i_enable <= '0';
            matrix_oneplus_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_oneplus_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_oneplus_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_oneplus_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_oneplus_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_oneplus_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_oneplus_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_oneplus_data_out_j_enable = '1' or matrix_oneplus_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_oneplus_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_ONEPLUS_FIRST_RUN when matrix_oneplus_ready = '1';

        end loop MATRIX_ONEPLUS_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_ONEPLUS_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_ONEPLUS_CASE 1                            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_oneplus_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_ONEPLUS_SECOND_RUN : loop

          if (matrix_oneplus_data_out_i_enable = '1' and matrix_oneplus_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_oneplus_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_oneplus_data_in_i_enable <= '1';
            matrix_oneplus_data_in_j_enable <= '1';
          elsif (matrix_oneplus_data_out_i_enable = '1' and matrix_oneplus_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_oneplus_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_oneplus_data_in_i_enable <= '1';
            matrix_oneplus_data_in_j_enable <= '1';
          elsif (matrix_oneplus_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_oneplus_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_oneplus_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_oneplus_data_in_i_enable <= '0';
            matrix_oneplus_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_oneplus_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_oneplus_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_oneplus_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_oneplus_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_oneplus_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_oneplus_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_oneplus_data_out_j_enable = '1' or matrix_oneplus_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_oneplus_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_ONEPLUS_SECOND_RUN when matrix_oneplus_ready = '1';

        end loop MATRIX_ONEPLUS_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -- Signal completion of the test sequence.
    a_end_of_test : assert false
      report "END OF TEST"
      severity failure;

  end process p_main_test;

end architecture accelerator_function_stimulus_architecture;
