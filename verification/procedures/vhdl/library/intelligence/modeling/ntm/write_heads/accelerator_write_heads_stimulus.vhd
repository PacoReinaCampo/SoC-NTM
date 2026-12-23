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
  use work.accelerator_math_vhdl_pkg.all;
  use work.accelerator_write_heads_pkg.all;

-- Supply clock, reset and input transactions to the accelerator write heads tests.

entity accelerator_write_heads_stimulus is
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
    -- Clock and reset for the write heads stimulus.
    clk : out   std_logic;
    rst : out   std_logic;

    -- CONTROL
    -- Interface values for accelerator write heads start.
    accelerator_write_heads_start : out   std_logic;
    accelerator_write_heads_ready : in    std_logic;

    -- Enable transfers on the accelerator write heads m input j path.
    accelerator_write_heads_m_in_j_enable : out   std_logic;
    accelerator_write_heads_m_in_k_enable : out   std_logic;

    -- Enable transfers on the accelerator write heads w input i path.
    accelerator_write_heads_w_in_i_enable : out   std_logic;
    accelerator_write_heads_w_in_j_enable : out   std_logic;

    -- Enable transfers on the accelerator write heads a in path.
    accelerator_write_heads_a_in_enable : out   std_logic;

    -- Enable transfers on the accelerator write heads w output i path.
    accelerator_write_heads_w_out_i_enable : in    std_logic;
    accelerator_write_heads_w_out_j_enable : in    std_logic;

    -- Enable transfers on the accelerator write heads a output path.
    accelerator_write_heads_a_out_enable : in    std_logic;

    -- Enable transfers on the accelerator write heads m output j path.
    accelerator_write_heads_m_out_j_enable : in    std_logic;
    accelerator_write_heads_m_out_k_enable : in    std_logic;

    -- DATA
    -- Interface values for accelerator write heads size r in.
    accelerator_write_heads_size_r_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    accelerator_write_heads_size_n_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    accelerator_write_heads_size_w_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for accelerator write heads m in.
    accelerator_write_heads_m_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    accelerator_write_heads_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    accelerator_write_heads_w_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for accelerator write heads m output.
    accelerator_write_heads_m_out : in    std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_write_heads_stimulus;

-- Simulation logic for the write heads stimulus.

architecture accelerator_write_heads_stimulus_architecture of accelerator_write_heads_stimulus is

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

  -- GLOBAL
  -- Clock and reset for the write heads stimulus.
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

  -- rst generation
  p_rst : process
  begin

    rst_int <= '0';
    wait for WAITING;

    rst_int <= '1';
    wait for WORKING;

  end process p_rst;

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

  ------------------------------------------------------------------------------
  -- STIMULUS
  ------------------------------------------------------------------------------

  -- Run the test sequence and check its completion.
  p_main_test : process
  begin

    if (STIMULUS_ACCELERATOR_WRITE_HEADS_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "ACCELERATOR_WRITE_HEADS_TEST                    ";
      -------------------------------------------------------------------

      -------------------------------------------------------------------
      MONITOR_CASE <= "ACCELERATOR_WRITE_HEADS_CASE_0                  ";
      -------------------------------------------------------------------

      -------------------------------------------------------------------
      MONITOR_CASE <= "ACCELERATOR_WRITE_HEADS_CASE_1                  ";
    -------------------------------------------------------------------
    end if;

    -- Signal completion of the test sequence.
    a_end_of_test : assert false
      report "END OF TEST"
      severity failure;

  end process p_main_test;

end architecture accelerator_write_heads_stimulus_architecture;
