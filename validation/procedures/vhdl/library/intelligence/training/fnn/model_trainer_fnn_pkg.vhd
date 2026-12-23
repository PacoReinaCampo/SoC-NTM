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

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.model_arithmetic_vhdl_pkg.all;
  use work.model_math_vhdl_pkg.all;

-- Share trainer fnn declarations across the design units.
package model_trainer_fnn_pkg is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- SYSTEM-SIZE

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- SYSTEM-SIZE
  constant X : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- x in 0 to X-1
  constant Y : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- y in 0 to Y-1
  constant N : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- j in 0 to N-1
  constant W : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- k in 0 to W-1
  constant L : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- l in 0 to L-1
  constant R : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- i in 0 to R-1

  -- FLOATS
  -- Encoded positive floating-point test values.
  constant FLOAT_P_ZERO  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"0000000000000000";
  constant FLOAT_P_ONE   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"3FF199999999999A";
  constant FLOAT_P_TWO   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"400199999999999A";
  constant FLOAT_P_THREE : std_logic_vector(DATA_SIZE - 1 downto 0) := X"400A666666666666";
  constant FLOAT_P_FOUR  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"401199999999999A";
  constant FLOAT_P_FIVE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"4016000000000000";
  constant FLOAT_P_SIX   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"401A666666666666";
  constant FLOAT_P_SEVEN : std_logic_vector(DATA_SIZE - 1 downto 0) := X"401ECCCCCCCCCCCD";
  constant FLOAT_P_EIGHT : std_logic_vector(DATA_SIZE - 1 downto 0) := X"402199999999999A";
  constant FLOAT_P_NINE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"4023CCCCCCCCCCCD";
  constant FLOAT_P_INF   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"7FF0000000000000";

  -- Encoded negative floating-point test values.
  constant FLOAT_N_ZERO  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"8000000000000000";
  constant FLOAT_N_ONE   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"BFF199999999999A";
  constant FLOAT_N_TWO   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C00199999999999A";
  constant FLOAT_N_THREE : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C00A666666666666";
  constant FLOAT_N_FOUR  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C01199999999999A";
  constant FLOAT_N_FIVE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C016000000000000";
  constant FLOAT_N_SIX   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C01A666666666666";
  constant FLOAT_N_SEVEN : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C01ECCCCCCCCCCCD";
  constant FLOAT_N_EIGHT : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C02199999999999A";
  constant FLOAT_N_NINE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C023CCCCCCCCCCCD";
  constant FLOAT_N_INF   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"FFF0000000000000";

  -- Buffer
  -- Reference data for tensor sample a.
  constant TENSOR_SAMPLE_A : tensor_buffer_t := (((FLOAT_P_TWO, FLOAT_P_ONE, FLOAT_P_THREE, FLOAT_P_FOUR), (FLOAT_P_TWO, FLOAT_P_ONE, FLOAT_P_ONE, FLOAT_P_TWO), (FLOAT_P_NINE, FLOAT_P_ONE, FLOAT_P_FOUR, FLOAT_P_TWO), (FLOAT_P_ONE, FLOAT_P_SIX, FLOAT_P_ONE, FLOAT_P_TWO)), ((FLOAT_P_FOUR, FLOAT_P_NINE, FLOAT_P_FOUR, FLOAT_P_EIGHT), (FLOAT_P_TWO, FLOAT_P_TWO, FLOAT_P_ONE, FLOAT_P_ONE), (FLOAT_P_THREE, FLOAT_P_ONE, FLOAT_P_SIX, FLOAT_P_FIVE), (FLOAT_P_FOUR, FLOAT_P_FOUR, FLOAT_P_FIVE, FLOAT_P_EIGHT)), ((FLOAT_P_EIGHT, FLOAT_P_ONE, FLOAT_P_SIX, FLOAT_P_TWO), (FLOAT_P_EIGHT, FLOAT_P_FIVE, FLOAT_P_SIX, FLOAT_P_TWO), (FLOAT_P_NINE, FLOAT_P_ONE, FLOAT_P_FIVE, FLOAT_P_NINE), (FLOAT_P_ONE, FLOAT_P_FOUR, FLOAT_P_ONE, FLOAT_P_FOUR)), ((FLOAT_P_ONE, FLOAT_P_THREE, FLOAT_P_ONE, FLOAT_P_TWO), (FLOAT_P_EIGHT, FLOAT_P_FOUR, FLOAT_P_ONE, FLOAT_P_EIGHT), (FLOAT_P_FIVE, FLOAT_P_EIGHT, FLOAT_P_THREE, FLOAT_P_FOUR), (FLOAT_P_ONE, FLOAT_P_FOUR, FLOAT_N_THREE, FLOAT_P_EIGHT)));
  constant TENSOR_SAMPLE_B : tensor_buffer_t := (((FLOAT_P_TWO, FLOAT_P_FIVE, FLOAT_P_THREE, FLOAT_P_ONE), (FLOAT_P_ONE, FLOAT_P_FOUR, FLOAT_P_ONE, FLOAT_P_FOUR), (FLOAT_P_TWO, FLOAT_P_FOUR, FLOAT_P_NINE, FLOAT_P_EIGHT), (FLOAT_P_FOUR, FLOAT_P_TWO, FLOAT_P_ONE, FLOAT_P_TWO)), ((FLOAT_P_THREE, FLOAT_P_ONE, FLOAT_P_FIVE, FLOAT_P_SIX), (FLOAT_P_FIVE, FLOAT_P_FOUR, FLOAT_P_EIGHT, FLOAT_P_FOUR), (FLOAT_P_FOUR, FLOAT_P_FIVE, FLOAT_P_FOUR, FLOAT_P_ONE), (FLOAT_P_FIVE, FLOAT_P_SIX, FLOAT_P_EIGHT, FLOAT_P_FIVE)), ((FLOAT_P_EIGHT, FLOAT_P_NINE, FLOAT_P_ONE, FLOAT_P_FIVE), (FLOAT_P_ONE, FLOAT_P_TWO, FLOAT_P_SIX, FLOAT_P_ONE), (FLOAT_P_NINE, FLOAT_P_FOUR, FLOAT_P_EIGHT, FLOAT_P_ONE), (FLOAT_P_FIVE, FLOAT_P_FOUR, FLOAT_P_EIGHT, FLOAT_P_FOUR)), ((FLOAT_P_FIVE, FLOAT_P_FOUR, FLOAT_N_NINE, FLOAT_P_ONE), (FLOAT_P_THREE, FLOAT_P_EIGHT, FLOAT_P_FOUR, FLOAT_P_FOUR), (FLOAT_P_THREE, FLOAT_P_SIX, FLOAT_P_FOUR, FLOAT_P_SIX), (FLOAT_P_ONE, FLOAT_P_EIGHT, FLOAT_N_ONE, FLOAT_P_EIGHT)));

  -- Reference data for matrix sample a.
  constant MATRIX_SAMPLE_A : matrix_buffer_t := ((FLOAT_P_ONE, FLOAT_N_ONE, FLOAT_P_FOUR, FLOAT_P_ONE), (FLOAT_P_THREE, FLOAT_P_SIX, FLOAT_N_ONE, FLOAT_N_NINE), (FLOAT_P_SEVEN, FLOAT_P_FOUR, FLOAT_P_EIGHT, FLOAT_P_FOUR), (FLOAT_P_FIVE, FLOAT_P_SIX, FLOAT_P_THREE, FLOAT_P_NINE));
  constant MATRIX_SAMPLE_B : matrix_buffer_t := ((FLOAT_P_ONE, FLOAT_P_TWO, FLOAT_P_SEVEN, FLOAT_P_SIX), (FLOAT_P_FOUR, FLOAT_P_NINE, FLOAT_P_TWO, FLOAT_P_ONE), (FLOAT_P_ONE, FLOAT_P_FIVE, FLOAT_P_THREE, FLOAT_P_SIX), (FLOAT_P_EIGHT, FLOAT_P_FOUR, FLOAT_N_ONE, FLOAT_P_FOUR));

  -- Reference data for vector sample a.
  constant VECTOR_SAMPLE_A : vector_buffer_t := (FLOAT_P_FOUR, FLOAT_N_ONE, FLOAT_P_SEVEN, FLOAT_N_THREE);
  constant VECTOR_SAMPLE_B : vector_buffer_t := (FLOAT_P_THREE, FLOAT_P_SIX, FLOAT_N_NINE, FLOAT_N_ONE);

  -- Reference data for scalar sample a.
  constant SCALAR_SAMPLE_A : std_logic_vector(DATA_SIZE - 1 downto 0) := FLOAT_P_NINE;
  constant SCALAR_SAMPLE_B : std_logic_vector(DATA_SIZE - 1 downto 0) := FLOAT_N_FOUR;

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Names of the active test and case for waveform inspection.
  signal monitor_test : string(70 downto 1) := "                                                                      ";
  signal monitor_case : string(70 downto 1) := "                                                                      ";

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component model_trainer_fnn_stimulus is
    generic (
      -- SYSTEM-SIZE
      DATA_SIZE    : integer := 128;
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
      -- Clock and reset for the trainer FNN stimulus.
      clk : out   std_logic;
      rst : out   std_logic;

      -- CONTROL
      -- Interface values for accelerator trainer FNN start.
      accelerator_trainer_fnn_start : out   std_logic;
      accelerator_trainer_fnn_ready : in    std_logic;

      accelerator_trainer_fnn_w_in_l_enable : out   std_logic; -- for l out 0 to L-1
      accelerator_trainer_fnn_w_in_x_enable : out   std_logic; -- for x out 0 to X-1

      accelerator_trainer_fnn_w_out_l_enable : in    std_logic; -- for l out 0 to L-1
      accelerator_trainer_fnn_w_out_x_enable : in    std_logic; -- for x out 0 to X-1

      accelerator_trainer_fnn_k_in_i_enable : out   std_logic; -- for i out 0 to R-1 (read heads flow)
      accelerator_trainer_fnn_k_in_l_enable : out   std_logic; -- for l out 0 to L-1
      accelerator_trainer_fnn_k_in_k_enable : out   std_logic; -- for k out 0 to W-1

      accelerator_trainer_fnn_k_out_i_enable : in    std_logic; -- for i out 0 to R-1 (read heads flow)
      accelerator_trainer_fnn_k_out_l_enable : in    std_logic; -- for l out 0 to L-1
      accelerator_trainer_fnn_k_out_k_enable : in    std_logic; -- for k out 0 to W-1

      accelerator_trainer_fnn_d_in_i_enable : out   std_logic; -- for i out 0 to R-1 (read heads flow)
      accelerator_trainer_fnn_d_in_l_enable : out   std_logic; -- for l out 0 to L-1
      accelerator_trainer_fnn_d_in_m_enable : out   std_logic; -- for m out 0 to M-1

      accelerator_trainer_fnn_d_out_i_enable : in    std_logic; -- for i out 0 to R-1 (read heads flow)
      accelerator_trainer_fnn_d_out_l_enable : in    std_logic; -- for l out 0 to L-1
      accelerator_trainer_fnn_d_out_m_enable : in    std_logic; -- for m out 0 to M-1

      accelerator_trainer_fnn_u_in_l_enable : out   std_logic; -- for l out 0 to L-1
      accelerator_trainer_fnn_u_in_p_enable : out   std_logic; -- for p out 0 to L-1

      accelerator_trainer_fnn_u_out_l_enable : in    std_logic; -- for l out 0 to L-1
      accelerator_trainer_fnn_u_out_p_enable : in    std_logic; -- for p out 0 to L-1

      accelerator_trainer_fnn_v_in_l_enable : out   std_logic; -- for l out 0 to L-1
      accelerator_trainer_fnn_v_in_s_enable : out   std_logic; -- for s out 0 to S-1

      accelerator_trainer_fnn_v_out_l_enable : in    std_logic; -- for l out 0 to L-1
      accelerator_trainer_fnn_v_out_s_enable : in    std_logic; -- for s out 0 to S-1

      accelerator_trainer_fnn_b_in_enable : out   std_logic; -- for l out 0 to L-1

      accelerator_trainer_fnn_b_out_enable : in    std_logic; -- for l out 0 to L-1

      accelerator_trainer_fnn_x_in_enable : out   std_logic; -- for x out 0 to X-1

      accelerator_trainer_fnn_x_out_enable : in    std_logic; -- for x out 0 to X-1

      accelerator_trainer_fnn_r_in_i_enable : out   std_logic; -- for i out 0 to R-1 (read heads flow)
      accelerator_trainer_fnn_r_in_k_enable : out   std_logic; -- for k out 0 to W-1

      accelerator_trainer_fnn_r_out_i_enable : in    std_logic; -- for i out 0 to R-1 (read heads flow)
      accelerator_trainer_fnn_r_out_k_enable : in    std_logic; -- for k out 0 to W-1

      accelerator_trainer_fnn_rho_in_i_enable : out   std_logic; -- for i out 0 to R-1 (read heads flow)
      accelerator_trainer_fnn_rho_in_m_enable : out   std_logic; -- for m out 0 to M-1

      accelerator_trainer_fnn_rho_out_i_enable : in    std_logic; -- for i out 0 to R-1 (read heads flow)
      accelerator_trainer_fnn_rho_out_m_enable : in    std_logic; -- for m out 0 to M-1

      accelerator_trainer_fnn_xi_in_enable : out   std_logic; -- for s out 0 to S-1

      accelerator_trainer_fnn_xi_out_enable : in    std_logic; -- for s out 0 to S-1

      accelerator_trainer_fnn_h_in_enable : out   std_logic; -- for l out 0 to L-1

      accelerator_trainer_fnn_h_out_enable : in    std_logic; -- for l out 0 to L-1

      -- DATA
      -- Interface values for accelerator trainer FNN size x in.
      accelerator_trainer_fnn_size_x_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      accelerator_trainer_fnn_size_w_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      accelerator_trainer_fnn_size_l_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      accelerator_trainer_fnn_size_r_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      accelerator_trainer_fnn_size_s_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      accelerator_trainer_fnn_size_m_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Interface values for accelerator trainer FNN w in.
      accelerator_trainer_fnn_w_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_d_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_k_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_u_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_v_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface values for accelerator trainer FNN x in.
      accelerator_trainer_fnn_x_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_r_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_rho_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_xi_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_h_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface values for accelerator trainer FNN w output.
      accelerator_trainer_fnn_w_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_d_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_k_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_u_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_v_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      accelerator_trainer_fnn_b_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Interface value for accelerator trainer FNN h output.
      accelerator_trainer_fnn_h_out : in    std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

end package model_trainer_fnn_pkg;
