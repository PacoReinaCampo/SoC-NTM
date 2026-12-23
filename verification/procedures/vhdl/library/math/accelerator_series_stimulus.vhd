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
  use work.accelerator_series_pkg.all;

-- Supply clock, reset and input transactions to the accelerator series tests.

entity accelerator_series_stimulus is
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
    -- Clock and reset for the series stimulus.
    clk : out   std_logic;
    rst : out   std_logic;

    ------------------------------------------------------------------------------
    -- STIMULUS SCALAR
    ------------------------------------------------------------------------------

    -- SCALAR COSH
    -- CONTROL
    -- Interface values for scalar cosh start.
    scalar_cosh_start : out   std_logic;
    scalar_cosh_ready : in    std_logic;

    -- DATA
    -- Interface values for scalar cosh data in.
    scalar_cosh_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_cosh_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- SCALAR EXPONENTIATOR
    -- CONTROL
    -- Interface values for scalar exponentiator start.
    scalar_exponentiator_start : out   std_logic;
    scalar_exponentiator_ready : in    std_logic;

    -- DATA
    -- Interface values for scalar exponentiator data in.
    scalar_exponentiator_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_exponentiator_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- SCALAR LOGARITHM
    -- CONTROL
    -- Interface values for scalar logarithm start.
    scalar_logarithm_start : out   std_logic;
    scalar_logarithm_ready : in    std_logic;

    -- DATA
    -- Interface values for scalar logarithm data in.
    scalar_logarithm_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_logarithm_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- SCALAR SINH
    -- CONTROL
    -- Interface values for scalar sinh start.
    scalar_sinh_start : out   std_logic;
    scalar_sinh_ready : in    std_logic;

    -- DATA
    -- Interface values for scalar sinh data in.
    scalar_sinh_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_sinh_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- SCALAR TANH
    -- CONTROL
    -- Interface values for scalar tanh start.
    scalar_tanh_start : out   std_logic;
    scalar_tanh_ready : in    std_logic;

    -- DATA
    -- Interface values for scalar tanh data in.
    scalar_tanh_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_tanh_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    ------------------------------------------------------------------------------
    -- STIMULUS VECTOR
    ------------------------------------------------------------------------------

    -- VECTOR COSH
    -- CONTROL
    -- Interface values for vector cosh start.
    vector_cosh_start : out   std_logic;
    vector_cosh_ready : in    std_logic;

    -- Enable transfers on the vector cosh data in path.
    vector_cosh_data_in_enable : out   std_logic;

    -- Enable transfers on the vector cosh data output path.
    vector_cosh_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector cosh size in.
    vector_cosh_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_cosh_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_cosh_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- VECTOR EXPONENTIATOR
    -- CONTROL
    -- Interface values for vector exponentiator start.
    vector_exponentiator_start : out   std_logic;
    vector_exponentiator_ready : in    std_logic;

    -- Enable transfers on the vector exponentiator data in path.
    vector_exponentiator_data_in_enable : out   std_logic;

    -- Enable transfers on the vector exponentiator data output path.
    vector_exponentiator_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector exponentiator size in.
    vector_exponentiator_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_exponentiator_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_exponentiator_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- VECTOR LOGARITHM
    -- CONTROL
    -- Interface values for vector logarithm start.
    vector_logarithm_start : out   std_logic;
    vector_logarithm_ready : in    std_logic;

    -- Enable transfers on the vector logarithm data in path.
    vector_logarithm_data_in_enable : out   std_logic;

    -- Enable transfers on the vector logarithm data output path.
    vector_logarithm_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector logarithm size in.
    vector_logarithm_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_logarithm_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_logarithm_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- VECTOR SINH
    -- CONTROL
    -- Interface values for vector sinh start.
    vector_sinh_start : out   std_logic;
    vector_sinh_ready : in    std_logic;

    -- Enable transfers on the vector sinh data in path.
    vector_sinh_data_in_enable : out   std_logic;

    -- Enable transfers on the vector sinh data output path.
    vector_sinh_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector sinh size in.
    vector_sinh_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_sinh_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_sinh_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- VECTOR TANH
    -- CONTROL
    -- Interface values for vector tanh start.
    vector_tanh_start : out   std_logic;
    vector_tanh_ready : in    std_logic;

    -- Enable transfers on the vector tanh data in path.
    vector_tanh_data_in_enable : out   std_logic;

    -- Enable transfers on the vector tanh data output path.
    vector_tanh_data_out_enable : in    std_logic;

    -- DATA
    -- Interface values for vector tanh size in.
    vector_tanh_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_tanh_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_tanh_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    ------------------------------------------------------------------------------
    -- STIMULUS MATRIX
    ------------------------------------------------------------------------------

    -- MATRIX COSH
    -- CONTROL
    -- Interface values for matrix cosh start.
    matrix_cosh_start : out   std_logic;
    matrix_cosh_ready : in    std_logic;

    -- Enable transfers on the matrix cosh data input i path.
    matrix_cosh_data_in_i_enable : out   std_logic;
    matrix_cosh_data_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix cosh data output i path.
    matrix_cosh_data_out_i_enable : in    std_logic;
    matrix_cosh_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix cosh size i in.
    matrix_cosh_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_cosh_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_cosh_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_cosh_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- MATRIX EXPONENTIATOR
    -- CONTROL
    -- Interface values for matrix exponentiator start.
    matrix_exponentiator_start : out   std_logic;
    matrix_exponentiator_ready : in    std_logic;

    -- Enable transfers on the matrix exponentiator data input i path.
    matrix_exponentiator_data_in_i_enable : out   std_logic;
    matrix_exponentiator_data_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix exponentiator data output i path.
    matrix_exponentiator_data_out_i_enable : in    std_logic;
    matrix_exponentiator_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix exponentiator size i in.
    matrix_exponentiator_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_exponentiator_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_exponentiator_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_exponentiator_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- MATRIX LOGARITHM
    -- CONTROL
    -- Interface values for matrix logarithm start.
    matrix_logarithm_start : out   std_logic;
    matrix_logarithm_ready : in    std_logic;

    -- Enable transfers on the matrix logarithm data input i path.
    matrix_logarithm_data_in_i_enable : out   std_logic;
    matrix_logarithm_data_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix logarithm data output i path.
    matrix_logarithm_data_out_i_enable : in    std_logic;
    matrix_logarithm_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix logarithm size i in.
    matrix_logarithm_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_logarithm_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_logarithm_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_logarithm_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- MATRIX SINH
    -- CONTROL
    -- Interface values for matrix sinh start.
    matrix_sinh_start : out   std_logic;
    matrix_sinh_ready : in    std_logic;

    -- Enable transfers on the matrix sinh data input i path.
    matrix_sinh_data_in_i_enable : out   std_logic;
    matrix_sinh_data_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix sinh data output i path.
    matrix_sinh_data_out_i_enable : in    std_logic;
    matrix_sinh_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix sinh size i in.
    matrix_sinh_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_sinh_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_sinh_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_sinh_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- MATRIX TANH
    -- CONTROL
    -- Interface values for matrix tanh start.
    matrix_tanh_start : out   std_logic;
    matrix_tanh_ready : in    std_logic;

    -- Enable transfers on the matrix tanh data input i path.
    matrix_tanh_data_in_i_enable : out   std_logic;
    matrix_tanh_data_in_j_enable : out   std_logic;

    -- Enable transfers on the matrix tanh data output i path.
    matrix_tanh_data_out_i_enable : in    std_logic;
    matrix_tanh_data_out_j_enable : in    std_logic;

    -- DATA
    -- Interface values for matrix tanh size i in.
    matrix_tanh_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_tanh_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_tanh_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_tanh_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_series_stimulus;

-- Simulation logic for the series stimulus.

architecture accelerator_series_stimulus_architecture of accelerator_series_stimulus is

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
  -- Clock and reset for the series stimulus.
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
  scalar_cosh_start          <= start_int;
  scalar_exponentiator_start <= start_int;
  scalar_logarithm_start     <= start_int;
  scalar_sinh_start          <= start_int;
  scalar_tanh_start          <= start_int;

  -- VECTOR-FUNCTIONALITY
  vector_cosh_start          <= start_int;
  vector_exponentiator_start <= start_int;
  vector_logarithm_start     <= start_int;
  vector_sinh_start          <= start_int;
  vector_tanh_start          <= start_int;

  -- MATRIX-FUNCTIONALITY
  matrix_cosh_start          <= start_int;
  matrix_exponentiator_start <= start_int;
  matrix_logarithm_start     <= start_int;
  matrix_sinh_start          <= start_int;
  matrix_tanh_start          <= start_int;

  ------------------------------------------------------------------------------
  -- STIMULUS
  ------------------------------------------------------------------------------

  -- Run the test sequence and check its completion.
  p_main_test : process
  begin

    -------------------------------------------------------------------
    -- SCALAR-FUNCTION
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_SCALAR_COSH_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_COSH_TEST                                 ";
      -------------------------------------------------------------------

      if (STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_COSH_CASE 0                               ";
        -------------------------------------------------------------------

        scalar_cosh_data_in <= SCALAR_SAMPLE_A;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_COSH_CASE 1                               ";
        -------------------------------------------------------------------

        scalar_cosh_data_in <= SCALAR_SAMPLE_B;
      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_TEST                        ";
      -------------------------------------------------------------------

      if (STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE 0                      ";
        -------------------------------------------------------------------

        scalar_exponentiator_data_in <= SCALAR_SAMPLE_A;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE 1                      ";
        -------------------------------------------------------------------

        scalar_exponentiator_data_in <= SCALAR_SAMPLE_B;
      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_TEST                            ";
      -------------------------------------------------------------------

      if (STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE 0                          ";
        -------------------------------------------------------------------

        scalar_logarithm_data_in <= SCALAR_SAMPLE_A;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE 1                          ";
        -------------------------------------------------------------------

        scalar_logarithm_data_in <= SCALAR_SAMPLE_B;
      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_SCALAR_SINH_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_SINH_TEST                                 ";
      -------------------------------------------------------------------

      if (STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_SINH_CASE 0                               ";
        -------------------------------------------------------------------

        scalar_sinh_data_in <= SCALAR_SAMPLE_A;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_SINH_CASE 1                               ";
        -------------------------------------------------------------------

        scalar_sinh_data_in <= SCALAR_SAMPLE_B;
      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_SCALAR_TANH_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_SCALAR_TANH_TEST                                 ";
      -------------------------------------------------------------------

      if (STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_TANH_CASE 0                               ";
        -------------------------------------------------------------------

        scalar_tanh_data_in <= SCALAR_SAMPLE_A;
      end if;

      if (STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_SCALAR_TANH_CASE 1                               ";
        -------------------------------------------------------------------

        scalar_tanh_data_in <= SCALAR_SAMPLE_B;
      end if;

      wait for WORKING;
    end if;

    -------------------------------------------------------------------
    -- VECTOR-FUNCTION
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_VECTOR_COSH_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_COSH_TEST                                 ";
      -------------------------------------------------------------------

      -- DATA
      vector_cosh_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_COSH_CASE 0                               ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_cosh_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_COSH_FIRST_RUN : loop

          if (vector_cosh_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_cosh_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_cosh_data_in_enable <= '1';

            -- DATA
            vector_cosh_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_cosh_data_out_enable = '1' or vector_cosh_start = '1') and (unsigned(index_i_loop) < unsigned(vector_cosh_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_cosh_data_in_enable <= '1';

            -- DATA
            vector_cosh_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_cosh_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_COSH_FIRST_RUN when vector_cosh_ready = '1';

        end loop VECTOR_COSH_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_COSH_CASE 1                               ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_cosh_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_COSH_SECOND_RUN : loop

          if ((vector_cosh_data_out_enable = '1') and (unsigned(index_i_loop) = unsigned(vector_cosh_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_cosh_data_in_enable <= '1';

            -- DATA
            vector_cosh_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif (((vector_cosh_data_out_enable = '1') or (vector_cosh_start = '1')) and (unsigned(index_i_loop) < unsigned(vector_cosh_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_cosh_data_in_enable <= '1';

            -- DATA
            vector_cosh_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_cosh_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_COSH_SECOND_RUN when vector_cosh_ready = '1';

        end loop VECTOR_COSH_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_TEST                        ";
      -------------------------------------------------------------------

      -- DATA
      vector_exponentiator_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE 0                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_exponentiator_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_EXPONENTIATOR_FIRST_RUN : loop

          if (vector_exponentiator_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_exponentiator_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_exponentiator_data_in_enable <= '1';

            -- DATA
            vector_exponentiator_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_exponentiator_data_out_enable = '1' or vector_exponentiator_start = '1') and (unsigned(index_i_loop) < unsigned(vector_exponentiator_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_exponentiator_data_in_enable <= '1';

            -- DATA
            vector_exponentiator_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_exponentiator_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_EXPONENTIATOR_FIRST_RUN when vector_exponentiator_ready = '1';

        end loop VECTOR_EXPONENTIATOR_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE 1                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_exponentiator_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_EXPONENTIATOR_SECOND_RUN : loop

          if ((vector_exponentiator_data_out_enable = '1') and (unsigned(index_i_loop) = unsigned(vector_exponentiator_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_exponentiator_data_in_enable <= '1';

            -- DATA
            vector_exponentiator_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif (((vector_exponentiator_data_out_enable = '1') or (vector_exponentiator_start = '1')) and (unsigned(index_i_loop) < unsigned(vector_exponentiator_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_exponentiator_data_in_enable <= '1';

            -- DATA
            vector_exponentiator_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_exponentiator_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_EXPONENTIATOR_SECOND_RUN when vector_exponentiator_ready = '1';

        end loop VECTOR_EXPONENTIATOR_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_TEST                            ";
      -------------------------------------------------------------------

      -- DATA
      vector_logarithm_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE 0                          ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_logarithm_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_LOGARITHM_FIRST_RUN : loop

          if (vector_logarithm_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_logarithm_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_logarithm_data_in_enable <= '1';

            -- DATA
            vector_logarithm_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_logarithm_data_out_enable = '1' or vector_logarithm_start = '1') and (unsigned(index_i_loop) < unsigned(vector_logarithm_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_logarithm_data_in_enable <= '1';

            -- DATA
            vector_logarithm_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_logarithm_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_LOGARITHM_FIRST_RUN when vector_logarithm_ready = '1';

        end loop VECTOR_LOGARITHM_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE 1                          ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_logarithm_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_LOGARITHM_SECOND_RUN : loop

          if ((vector_logarithm_data_out_enable = '1') and (unsigned(index_i_loop) = unsigned(vector_logarithm_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_logarithm_data_in_enable <= '1';

            -- DATA
            vector_logarithm_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif (((vector_logarithm_data_out_enable = '1') or (vector_logarithm_start = '1')) and (unsigned(index_i_loop) < unsigned(vector_logarithm_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_logarithm_data_in_enable <= '1';

            -- DATA
            vector_logarithm_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_logarithm_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_LOGARITHM_SECOND_RUN when vector_logarithm_ready = '1';

        end loop VECTOR_LOGARITHM_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_VECTOR_SINH_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_SINH_TEST                                 ";
      -------------------------------------------------------------------

      -- DATA
      vector_sinh_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_SINH_CASE 0                               ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_sinh_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_SINH_FIRST_RUN : loop

          if (vector_sinh_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_sinh_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_sinh_data_in_enable <= '1';

            -- DATA
            vector_sinh_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_sinh_data_out_enable = '1' or vector_sinh_start = '1') and (unsigned(index_i_loop) < unsigned(vector_sinh_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_sinh_data_in_enable <= '1';

            -- DATA
            vector_sinh_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_sinh_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_SINH_FIRST_RUN when vector_sinh_ready = '1';

        end loop VECTOR_SINH_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_SINH_CASE 1                               ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_sinh_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_SINH_SECOND_RUN : loop

          if ((vector_sinh_data_out_enable = '1') and (unsigned(index_i_loop) = unsigned(vector_sinh_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_sinh_data_in_enable <= '1';

            -- DATA
            vector_sinh_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif (((vector_sinh_data_out_enable = '1') or (vector_sinh_start = '1')) and (unsigned(index_i_loop) < unsigned(vector_sinh_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_sinh_data_in_enable <= '1';

            -- DATA
            vector_sinh_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_sinh_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_SINH_SECOND_RUN when vector_sinh_ready = '1';

        end loop VECTOR_SINH_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_VECTOR_TANH_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_TANH_TEST                                 ";
      -------------------------------------------------------------------

      -- DATA
      vector_tanh_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_TANH_CASE 0                               ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_tanh_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_TANH_FIRST_RUN : loop

          if (vector_tanh_data_out_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_tanh_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_tanh_data_in_enable <= '1';

            -- DATA
            vector_tanh_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_tanh_data_out_enable = '1' or vector_tanh_start = '1') and (unsigned(index_i_loop) < unsigned(vector_tanh_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_tanh_data_in_enable <= '1';

            -- DATA
            vector_tanh_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_tanh_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_TANH_FIRST_RUN when vector_tanh_ready = '1';

        end loop VECTOR_TANH_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_TANH_CASE 1                               ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_tanh_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_TANH_SECOND_RUN : loop

          if ((vector_tanh_data_out_enable = '1') and (unsigned(index_i_loop) = unsigned(vector_tanh_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_tanh_data_in_enable <= '1';

            -- DATA
            vector_tanh_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif (((vector_tanh_data_out_enable = '1') or (vector_tanh_start = '1')) and (unsigned(index_i_loop) < unsigned(vector_tanh_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_tanh_data_in_enable <= '1';

            -- DATA
            vector_tanh_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_tanh_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_TANH_SECOND_RUN when vector_tanh_ready = '1';

        end loop VECTOR_TANH_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -------------------------------------------------------------------
    -- MATRIX-FUNCTION
    -------------------------------------------------------------------

    if (STIMULUS_ACCELERATOR_MATRIX_COSH_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_COSH_TEST                                 ";
      -------------------------------------------------------------------

      -- DATA
      matrix_cosh_size_i_in <= FOUR_CONTROL;
      matrix_cosh_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_COSH_CASE 0                               ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_cosh_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_COSH_FIRST_RUN : loop

          if (matrix_cosh_data_out_i_enable = '1' and matrix_cosh_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_cosh_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_cosh_data_in_i_enable <= '1';
            matrix_cosh_data_in_j_enable <= '1';
          elsif (matrix_cosh_data_out_i_enable = '1' and matrix_cosh_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_cosh_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_cosh_data_in_i_enable <= '1';
            matrix_cosh_data_in_j_enable <= '1';
          elsif (matrix_cosh_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_cosh_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_cosh_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_cosh_data_in_i_enable <= '0';
            matrix_cosh_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_cosh_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_cosh_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_cosh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_cosh_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_cosh_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_cosh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_cosh_data_out_j_enable = '1' or matrix_cosh_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_cosh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_COSH_FIRST_RUN when matrix_cosh_ready = '1';

        end loop MATRIX_COSH_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_COSH_CASE 1                               ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_cosh_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_COSH_SECOND_RUN : loop

          if (matrix_cosh_data_out_i_enable = '1' and matrix_cosh_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_cosh_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_cosh_data_in_i_enable <= '1';
            matrix_cosh_data_in_j_enable <= '1';
          elsif (matrix_cosh_data_out_i_enable = '1' and matrix_cosh_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_cosh_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_cosh_data_in_i_enable <= '1';
            matrix_cosh_data_in_j_enable <= '1';
          elsif (matrix_cosh_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_cosh_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_cosh_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_cosh_data_in_i_enable <= '0';
            matrix_cosh_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_cosh_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_cosh_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_cosh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_cosh_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_cosh_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_cosh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_cosh_data_out_j_enable = '1' or matrix_cosh_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_cosh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_COSH_SECOND_RUN when matrix_cosh_ready = '1';

        end loop MATRIX_COSH_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_TEST                        ";
      -------------------------------------------------------------------

      -- DATA
      matrix_exponentiator_size_i_in <= FOUR_CONTROL;
      matrix_exponentiator_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE 0                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_exponentiator_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_EXPONENTIATOR_FIRST_RUN : loop

          if (matrix_exponentiator_data_out_i_enable = '1' and matrix_exponentiator_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_exponentiator_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_exponentiator_data_in_i_enable <= '1';
            matrix_exponentiator_data_in_j_enable <= '1';
          elsif (matrix_exponentiator_data_out_i_enable = '1' and matrix_exponentiator_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_exponentiator_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_exponentiator_data_in_i_enable <= '1';
            matrix_exponentiator_data_in_j_enable <= '1';
          elsif (matrix_exponentiator_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_exponentiator_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_exponentiator_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_exponentiator_data_in_i_enable <= '0';
            matrix_exponentiator_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_exponentiator_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_exponentiator_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_exponentiator_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_exponentiator_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_exponentiator_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_exponentiator_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_exponentiator_data_out_j_enable = '1' or matrix_exponentiator_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_exponentiator_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_EXPONENTIATOR_FIRST_RUN when matrix_exponentiator_ready = '1';

        end loop MATRIX_EXPONENTIATOR_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE 1                      ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_exponentiator_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_EXPONENTIATOR_SECOND_RUN : loop

          if (matrix_exponentiator_data_out_i_enable = '1' and matrix_exponentiator_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_exponentiator_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_exponentiator_data_in_i_enable <= '1';
            matrix_exponentiator_data_in_j_enable <= '1';
          elsif (matrix_exponentiator_data_out_i_enable = '1' and matrix_exponentiator_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_exponentiator_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_exponentiator_data_in_i_enable <= '1';
            matrix_exponentiator_data_in_j_enable <= '1';
          elsif (matrix_exponentiator_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_exponentiator_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_exponentiator_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_exponentiator_data_in_i_enable <= '0';
            matrix_exponentiator_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_exponentiator_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_exponentiator_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_exponentiator_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_exponentiator_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_exponentiator_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_exponentiator_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_exponentiator_data_out_j_enable = '1' or matrix_exponentiator_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_exponentiator_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_EXPONENTIATOR_SECOND_RUN when matrix_exponentiator_ready = '1';

        end loop MATRIX_EXPONENTIATOR_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_TEST                            ";
      -------------------------------------------------------------------

      -- DATA
      matrix_logarithm_size_i_in <= FOUR_CONTROL;
      matrix_logarithm_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE 0                          ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_logarithm_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_LOGARITHM_FIRST_RUN : loop

          if (matrix_logarithm_data_out_i_enable = '1' and matrix_logarithm_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_logarithm_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_logarithm_data_in_i_enable <= '1';
            matrix_logarithm_data_in_j_enable <= '1';
          elsif (matrix_logarithm_data_out_i_enable = '1' and matrix_logarithm_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_logarithm_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_logarithm_data_in_i_enable <= '1';
            matrix_logarithm_data_in_j_enable <= '1';
          elsif (matrix_logarithm_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_logarithm_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_logarithm_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_logarithm_data_in_i_enable <= '0';
            matrix_logarithm_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_logarithm_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_logarithm_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_logarithm_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_logarithm_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_logarithm_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_logarithm_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_logarithm_data_out_j_enable = '1' or matrix_logarithm_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_logarithm_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_LOGARITHM_FIRST_RUN when matrix_logarithm_ready = '1';

        end loop MATRIX_LOGARITHM_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE 1                          ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_logarithm_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_LOGARITHM_SECOND_RUN : loop

          if (matrix_logarithm_data_out_i_enable = '1' and matrix_logarithm_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_logarithm_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_logarithm_data_in_i_enable <= '1';
            matrix_logarithm_data_in_j_enable <= '1';
          elsif (matrix_logarithm_data_out_i_enable = '1' and matrix_logarithm_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_logarithm_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_logarithm_data_in_i_enable <= '1';
            matrix_logarithm_data_in_j_enable <= '1';
          elsif (matrix_logarithm_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_logarithm_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_logarithm_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_logarithm_data_in_i_enable <= '0';
            matrix_logarithm_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_logarithm_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_logarithm_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_logarithm_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_logarithm_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_logarithm_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_logarithm_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_logarithm_data_out_j_enable = '1' or matrix_logarithm_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_logarithm_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_LOGARITHM_SECOND_RUN when matrix_logarithm_ready = '1';

        end loop MATRIX_LOGARITHM_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_MATRIX_SINH_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_SINH_TEST                                 ";
      -------------------------------------------------------------------

      -- DATA
      matrix_sinh_size_i_in <= FOUR_CONTROL;
      matrix_sinh_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_SINH_CASE 0                               ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_sinh_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_SINH_FIRST_RUN : loop

          if (matrix_sinh_data_out_i_enable = '1' and matrix_sinh_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_sinh_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_sinh_data_in_i_enable <= '1';
            matrix_sinh_data_in_j_enable <= '1';
          elsif (matrix_sinh_data_out_i_enable = '1' and matrix_sinh_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_sinh_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_sinh_data_in_i_enable <= '1';
            matrix_sinh_data_in_j_enable <= '1';
          elsif (matrix_sinh_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_sinh_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_sinh_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_sinh_data_in_i_enable <= '0';
            matrix_sinh_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_sinh_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_sinh_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_sinh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_sinh_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_sinh_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_sinh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_sinh_data_out_j_enable = '1' or matrix_sinh_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_sinh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_SINH_FIRST_RUN when matrix_sinh_ready = '1';

        end loop MATRIX_SINH_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_SINH_CASE 1                               ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_sinh_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_SINH_SECOND_RUN : loop

          if (matrix_sinh_data_out_i_enable = '1' and matrix_sinh_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_sinh_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_sinh_data_in_i_enable <= '1';
            matrix_sinh_data_in_j_enable <= '1';
          elsif (matrix_sinh_data_out_i_enable = '1' and matrix_sinh_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_sinh_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_sinh_data_in_i_enable <= '1';
            matrix_sinh_data_in_j_enable <= '1';
          elsif (matrix_sinh_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_sinh_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_sinh_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_sinh_data_in_i_enable <= '0';
            matrix_sinh_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_sinh_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_sinh_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_sinh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_sinh_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_sinh_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_sinh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_sinh_data_out_j_enable = '1' or matrix_sinh_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_sinh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_SINH_SECOND_RUN when matrix_sinh_ready = '1';

        end loop MATRIX_SINH_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_MATRIX_TANH_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_TANH_TEST                                 ";
      -------------------------------------------------------------------

      -- DATA
      matrix_tanh_size_i_in <= FOUR_CONTROL;
      matrix_tanh_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_TANH_CASE 0                               ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_tanh_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_TANH_FIRST_RUN : loop

          if (matrix_tanh_data_out_i_enable = '1' and matrix_tanh_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_tanh_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_tanh_data_in_i_enable <= '1';
            matrix_tanh_data_in_j_enable <= '1';
          elsif (matrix_tanh_data_out_i_enable = '1' and matrix_tanh_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_tanh_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_tanh_data_in_i_enable <= '1';
            matrix_tanh_data_in_j_enable <= '1';
          elsif (matrix_tanh_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_tanh_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_tanh_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_tanh_data_in_i_enable <= '0';
            matrix_tanh_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_tanh_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_tanh_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_tanh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_tanh_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_tanh_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_tanh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_tanh_data_out_j_enable = '1' or matrix_tanh_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_tanh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_TANH_FIRST_RUN when matrix_tanh_ready = '1';

        end loop MATRIX_TANH_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_TANH_CASE 1                               ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_tanh_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_TANH_SECOND_RUN : loop

          if (matrix_tanh_data_out_i_enable = '1' and matrix_tanh_data_out_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_tanh_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_tanh_data_in_i_enable <= '1';
            matrix_tanh_data_in_j_enable <= '1';
          elsif (matrix_tanh_data_out_i_enable = '1' and matrix_tanh_data_out_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_tanh_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_tanh_data_in_i_enable <= '1';
            matrix_tanh_data_in_j_enable <= '1';
          elsif (matrix_tanh_data_out_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_tanh_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_tanh_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_tanh_data_in_i_enable <= '0';
            matrix_tanh_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_tanh_data_out_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_tanh_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_tanh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_tanh_data_out_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_tanh_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_tanh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_tanh_data_out_j_enable = '1' or matrix_tanh_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_tanh_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_TANH_SECOND_RUN when matrix_tanh_ready = '1';

        end loop MATRIX_TANH_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -- Signal completion of the test sequence.
    a_end_of_test : assert false
      report "END OF TEST"
      severity failure;

  end process p_main_test;

end architecture accelerator_series_stimulus_architecture;
