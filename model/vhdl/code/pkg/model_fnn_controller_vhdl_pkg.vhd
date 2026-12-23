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

-- Share fnn controller declarations across the design units.
package model_fnn_controller_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Data representation for trainer output.

  type trainer_output_t is record
    -- Working values for matrix w output.
    matrix_w_output : matrix_buffer_t;
    tensor_k_output : tensor_buffer_t;
    matrix_v_output : matrix_buffer_t;
    tensor_d_output : tensor_buffer_t;
    matrix_u_output : matrix_buffer_t;
    vector_b_output : vector_buffer_t;
  end record trainer_output_t;

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component model_controller is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the controller.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the controller.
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

      d_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      d_in_l_enable : in    std_logic; -- for l in 0 to L-1
      d_in_m_enable : in    std_logic; -- for m in 0 to M-1

      d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      d_out_l_enable : out   std_logic; -- for l in 0 to L-1
      d_out_m_enable : out   std_logic; -- for m in 0 to M-1

      u_in_l_enable : in    std_logic; -- for l in 0 to L-1
      u_in_p_enable : in    std_logic; -- for p in 0 to L-1

      u_out_l_enable : out   std_logic; -- for l in 0 to L-1
      u_out_p_enable : out   std_logic; -- for p in 0 to L-1

      v_in_l_enable : in    std_logic; -- for l in 0 to L-1
      v_in_s_enable : in    std_logic; -- for s in 0 to S-1

      v_out_l_enable : out   std_logic; -- for l in 0 to L-1
      v_out_s_enable : out   std_logic; -- for s in 0 to S-1

      b_in_enable : in    std_logic; -- for l in 0 to L-1

      b_out_enable : out   std_logic; -- for l in 0 to L-1

      x_in_enable : in    std_logic; -- for x in 0 to X-1

      x_out_enable : out   std_logic; -- for x in 0 to X-1

      r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      r_in_k_enable : in    std_logic; -- for k in 0 to W-1

      r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      xi_in_enable : in    std_logic; -- for s in 0 to S-1

      xi_out_enable : out   std_logic; -- for s in 0 to S-1

      h_in_enable : in    std_logic; -- for l in 0 to L-1

      h_out_enable : out   std_logic; -- for l in 0 to L-1

      h_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the controller.
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the W channel.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the H channel.
      h_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_trainer is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the trainer.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the trainer.
      start : in    std_logic;
      ready : out   std_logic;

      x_in_t_enable : in    std_logic; -- for x in 0 to X-1
      x_in_x_enable : in    std_logic; -- for x in 0 to X-1

      x_out_t_enable : out   std_logic; -- for x in 0 to X-1
      x_out_x_enable : out   std_logic; -- for x in 0 to X-1

      r_in_t_enable : in    std_logic; -- for i in 0 to T-1
      r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      r_in_k_enable : in    std_logic; -- for k in 0 to W-1

      r_out_t_enable : out   std_logic; -- for i in 0 to T-1
      r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      rho_in_t_enable : in    std_logic; -- for i in 0 to T-1
      rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

      rho_out_t_enable : out   std_logic; -- for i in 0 to T-1
      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      xi_in_t_enable : in    std_logic; -- for s in 0 to S-1
      xi_in_s_enable : in    std_logic; -- for s in 0 to S-1

      xi_out_t_enable : out   std_logic; -- for s in 0 to S-1
      xi_out_s_enable : out   std_logic; -- for s in 0 to S-1

      h_in_t_enable : in    std_logic; -- for l in 0 to L-1
      h_in_l_enable : in    std_logic; -- for l in 0 to L-1

      h_out_t_enable : out   std_logic; -- for l in 0 to L-1
      h_out_l_enable : out   std_logic; -- for l in 0 to L-1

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
      -- Dimension limits for the trainer.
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

      -- Output data for the W channel.
      w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      v_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_trainer_vector_differentiation is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the trainer vector differentiation.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the trainer vector differentiation.
      start : in    std_logic;
      ready : out   std_logic;

      x_in_t_enable : in    std_logic; -- for t in 0 to T-1
      x_in_l_enable : in    std_logic; -- for l in 0 to L-1

      x_out_t_enable : out   std_logic; -- for t in 0 to T-1
      x_out_l_enable : out   std_logic; -- for l in 0 to L-1

      y_out_t_enable : out   std_logic; -- for l in 0 to T-1
      y_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the trainer vector differentiation.
      size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Length of the input sequence.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Y channel.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_trainer_matrix_differentiation is
    generic (
      -- Data and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- GLOBAL
      -- Clock and reset for the trainer matrix differentiation.
      clk : in    std_logic;
      rst : in    std_logic;

      -- CONTROL
      -- Request and completion handshake for the trainer matrix differentiation.
      start : in    std_logic;
      ready : out   std_logic;

      x_in_t_enable : in    std_logic; -- for t in 0 to T-1
      x_in_i_enable : in    std_logic; -- for i in 0 to R-1
      x_in_l_enable : in    std_logic; -- for l in 0 to L-1

      x_out_t_enable : out   std_logic; -- for t in 0 to T-1
      x_out_i_enable : out   std_logic; -- for i in 0 to R-1
      x_out_l_enable : out   std_logic; -- for l in 0 to L-1

      y_out_t_enable : out   std_logic; -- for l in 0 to T-1
      y_out_i_enable : out   std_logic; -- for i in 0 to R-1
      y_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the trainer matrix differentiation.
      size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Length of the input sequence.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the Y channel.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  -- Compute the trainer vector differentiation.

  function function_trainer_vector_differentiation (
    -- Dimension limits for trainer vector differentiation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the trainer matrix differentiation.

  function function_trainer_matrix_differentiation (
    -- Dimension limits for trainer matrix differentiation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : tensor_buffer_t
  ) return tensor_buffer_t;

  ------------------------------------------------------------------------------
  -- Controller
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- CONVOLUTIONAL
  ------------------------------------------------------------------------------

  -- Compute the model FNN convolutional controller.

  function function_model_fnn_convolutional_controller (
    -- Dimension limits for FNN convolutional controller.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    tensor_k_input : tensor_buffer_t;
    matrix_u_input : matrix_buffer_t;
    matrix_v_input : matrix_buffer_t;
    tensor_d_input : tensor_buffer_t;
    vector_b_input : vector_buffer_t;

    -- Interface values for vector x input.
    vector_x_input   : vector_buffer_t;
    matrix_r_input   : matrix_buffer_t;
    vector_xi_input  : vector_buffer_t;
    matrix_rho_input : matrix_buffer_t;
    vector_h_input   : vector_buffer_t
  ) return vector_buffer_t;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Compute the model FNN standard controller.

  function function_model_fnn_standard_controller (
    -- Dimension limits for FNN standard controller.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    tensor_k_input : tensor_buffer_t;
    matrix_u_input : matrix_buffer_t;
    matrix_v_input : matrix_buffer_t;
    tensor_d_input : tensor_buffer_t;
    vector_b_input : vector_buffer_t;

    -- Interface values for vector x input.
    vector_x_input   : vector_buffer_t;
    matrix_r_input   : matrix_buffer_t;
    vector_xi_input  : vector_buffer_t;
    matrix_rho_input : matrix_buffer_t;
    vector_h_input   : vector_buffer_t
  ) return vector_buffer_t;

  ------------------------------------------------------------------------------
  -- Trainer
  ------------------------------------------------------------------------------

  -- Compute the model FNN w trainer.

  function function_model_fnn_w_trainer (
    -- Dimension limits for FNN w trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector x input.
    vector_x_input : matrix_buffer_t;
    vector_h_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model FNN k trainer.

  function function_model_fnn_k_trainer (
    -- Dimension limits for FNN k trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix r input.
    matrix_r_input : tensor_buffer_t;
    vector_h_input : matrix_buffer_t
  ) return tensor_buffer_t;

  -- Compute the model FNN u trainer.

  function function_model_fnn_u_trainer (
    -- Dimension limits for FNN u trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector h input.
    vector_h_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model FNN v trainer.

  function function_model_fnn_v_trainer (
    -- Dimension limits for FNN v trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector xi input.
    vector_xi_input : matrix_buffer_t;
    vector_h_input  : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model FNN d trainer.

  function function_model_fnn_d_trainer (
    -- Dimension limits for FNN d trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix rho input.
    matrix_rho_input : tensor_buffer_t;
    vector_h_input   : matrix_buffer_t
  ) return tensor_buffer_t;

  -- Compute the model FNN b trainer.

  function function_model_fnn_b_trainer (
    -- Dimension limits for FNN b trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector h input.
    vector_h_input : matrix_buffer_t
  ) return vector_buffer_t;

  -- Compute the model FNN trainer.

  function function_model_fnn_trainer (
    -- Dimension limits for FNN trainer.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector w x input.
    vector_w_x_input   : matrix_buffer_t;
    matrix_w_r_input   : tensor_buffer_t;
    vector_w_xi_input  : matrix_buffer_t;
    matrix_w_rho_input : tensor_buffer_t;
    vector_w_h_input   : matrix_buffer_t;

    -- Interface values for vector k x input.
    vector_k_x_input   : matrix_buffer_t;
    matrix_k_r_input   : tensor_buffer_t;
    vector_k_xi_input  : matrix_buffer_t;
    matrix_k_rho_input : tensor_buffer_t;
    vector_k_h_input   : matrix_buffer_t;

    -- Interface values for vector v x input.
    vector_v_x_input   : matrix_buffer_t;
    matrix_v_r_input   : tensor_buffer_t;
    vector_v_xi_input  : matrix_buffer_t;
    matrix_v_rho_input : tensor_buffer_t;
    vector_v_h_input   : matrix_buffer_t;

    -- Interface values for vector d x input.
    vector_d_x_input   : matrix_buffer_t;
    matrix_d_r_input   : tensor_buffer_t;
    vector_d_xi_input  : matrix_buffer_t;
    matrix_d_rho_input : tensor_buffer_t;
    vector_d_h_input   : matrix_buffer_t;

    -- Interface values for vector u x input.
    vector_u_x_input   : matrix_buffer_t;
    matrix_u_r_input   : tensor_buffer_t;
    vector_u_xi_input  : matrix_buffer_t;
    matrix_u_rho_input : tensor_buffer_t;
    vector_u_h_input   : matrix_buffer_t;

    -- Interface values for vector b x input.
    vector_b_x_input   : matrix_buffer_t;
    matrix_b_r_input   : tensor_buffer_t;
    vector_b_xi_input  : matrix_buffer_t;
    matrix_b_rho_input : tensor_buffer_t;
    vector_b_h_input   : matrix_buffer_t
  ) return trainer_output_t;

end package model_fnn_controller_vhdl_pkg;

package body model_fnn_controller_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  -- Compute the trainer vector differentiation.

  function function_trainer_vector_differentiation (
    -- Dimension limits for trainer vector differentiation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for vector input.
    vector_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector output.
    variable vector_output : matrix_buffer_t;

  begin

    -- Data Inputs
    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        if (t = 0) then
          vector_output(t, l) := ZERO_DATA;
        else
          scalar_operation_int := function_scalar_float_adder (
                                                               OPERATION => '1',

                                                               scalar_a_input => vector_input(t, l),
                                                               scalar_b_input => vector_input(t - 1, l)
                                                             );

          vector_output(t, l) := function_scalar_float_multiplier (
                                                                   scalar_a_input => scalar_operation_int,
                                                                   scalar_b_input => length_in
                                                                 );
        end if;

      end loop;

    end loop;

    return vector_output;

  end function function_trainer_vector_differentiation;

  -- Compute the trainer matrix differentiation.

  function function_trainer_matrix_differentiation (
    -- Dimension limits for trainer matrix differentiation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length of the input sequence.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Interface value for matrix input.
    matrix_input : tensor_buffer_t
  ) return tensor_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for matrix output.
    variable matrix_output : tensor_buffer_t;

  begin

    -- Data Inputs
    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

        for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

          if (t = 0) then
            matrix_output(t, i, l) := ZERO_DATA;
          else
            scalar_operation_int := function_scalar_float_adder (
                                                                 OPERATION => '1',

                                                                 scalar_a_input => matrix_input(t, i, l),
                                                                 scalar_b_input => matrix_input(t - 1, i, l)
                                                               );

            matrix_output(t, i, l) := function_scalar_float_multiplier (
                                                                        scalar_a_input => scalar_operation_int,
                                                                        scalar_b_input => length_in
                                                                      );
          end if;

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_trainer_matrix_differentiation;

  ------------------------------------------------------------------------------
  -- Controller
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- CONVOLUTIONAL
  ------------------------------------------------------------------------------

  -- Compute the model FNN convolutional controller.

  function function_model_fnn_convolutional_controller (
    -- Dimension limits for FNN convolutional controller.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    tensor_k_input : tensor_buffer_t;
    matrix_u_input : matrix_buffer_t;
    matrix_v_input : matrix_buffer_t;
    tensor_d_input : tensor_buffer_t;
    vector_b_input : vector_buffer_t;

    -- Interface values for vector x input.
    vector_x_input   : vector_buffer_t;
    matrix_r_input   : matrix_buffer_t;
    vector_xi_input  : vector_buffer_t;
    matrix_rho_input : matrix_buffer_t;
    vector_h_input   : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for matrix operation internal.
    variable matrix_operation_int : matrix_buffer_t;

    -- Working values for vector one operation internal.
    variable vector_one_operation_int : vector_buffer_t;
    variable vector_two_operation_int : vector_buffer_t;

    -- Local storage for vector h output.
    variable vector_h_output : vector_buffer_t;

  begin

    -- h(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

    -- K(i;l;k)*r(t;i;k)
    matrix_operation_int := function_tensor_matrix_convolution (
                                                                SIZE_A_I_IN => size_r_in,
                                                                SIZE_A_J_IN => size_l_in,
                                                                SIZE_A_K_IN => size_w_in,
                                                                SIZE_B_I_IN => size_r_in,
                                                                SIZE_B_J_IN => size_w_in,

                                                                tensor_a_input => tensor_k_input,
                                                                matrix_b_input => matrix_r_input
                                                              );

    vector_one_operation_int := function_vector_summation (
                                                           SIZE_IN   => size_l_in,
                                                           length_in => size_r_in,

                                                           vector_input => matrix_operation_int
                                                         );

    -- W(l;x)*x(t;x)
    vector_two_operation_int := function_matrix_vector_convolution (
                                                                    SIZE_A_I_IN => size_l_in,
                                                                    SIZE_A_J_IN => size_x_in,
                                                                    SIZE_B_IN   => size_x_in,

                                                                    matrix_a_input => matrix_w_input,
                                                                    vector_b_input => vector_x_input
                                                                  );

    vector_one_operation_int := function_vector_float_adder (
                                                             OPERATION => '0',

                                                             SIZE_IN => size_l_in,

                                                             vector_a_input => vector_one_operation_int,
                                                             vector_b_input => vector_two_operation_int
                                                           );

    -- V(l;s)*xi(t;s)
    vector_two_operation_int := function_matrix_vector_convolution (
                                                                    SIZE_A_I_IN => size_l_in,
                                                                    SIZE_A_J_IN => size_s_in,
                                                                    SIZE_B_IN   => size_s_in,

                                                                    matrix_a_input => matrix_v_input,
                                                                    vector_b_input => vector_xi_input
                                                                  );

    vector_one_operation_int := function_vector_float_adder (
                                                             OPERATION => '0',

                                                             SIZE_IN => size_l_in,

                                                             vector_a_input => vector_one_operation_int,
                                                             vector_b_input => vector_two_operation_int
                                                           );

    -- D(i;l;m)*rho(t;i;m)
    matrix_operation_int := function_tensor_matrix_convolution (
                                                                SIZE_A_I_IN => size_r_in,
                                                                SIZE_A_J_IN => size_l_in,
                                                                SIZE_A_K_IN => size_m_in,
                                                                SIZE_B_I_IN => size_r_in,
                                                                SIZE_B_J_IN => size_m_in,

                                                                tensor_a_input => tensor_d_input,
                                                                matrix_b_input => matrix_rho_input
                                                              );

    vector_two_operation_int := function_vector_summation (
                                                           SIZE_IN   => size_l_in,
                                                           length_in => size_r_in,

                                                           vector_input => matrix_operation_int
                                                         );

    -- b(l)
    vector_one_operation_int := function_vector_float_adder (
                                                             OPERATION => '0',

                                                             SIZE_IN => size_l_in,

                                                             vector_a_input => vector_b_input,
                                                             vector_b_input => vector_two_operation_int
                                                           );

    -- U(l;l)*h(t-1;l)
    vector_two_operation_int := function_matrix_vector_convolution (
                                                                    SIZE_A_I_IN => size_l_in,
                                                                    SIZE_A_J_IN => size_l_in,
                                                                    SIZE_B_IN   => size_l_in,

                                                                    matrix_a_input => matrix_u_input,
                                                                    vector_b_input => vector_h_input
                                                                  );

    vector_one_operation_int := function_vector_float_adder (
                                                             OPERATION => '0',

                                                             SIZE_IN => size_l_in,

                                                             vector_a_input => vector_one_operation_int,
                                                             vector_b_input => vector_two_operation_int
                                                           );

    -- logistic(h(t;l))
    vector_h_output := function_vector_logistic (
                                                 SIZE_IN => size_l_in,

                                                 vector_input => vector_one_operation_int
                                               );

    return vector_h_output;

  end function function_model_fnn_convolutional_controller;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Compute the model FNN standard controller.

  function function_model_fnn_standard_controller (
    -- Dimension limits for FNN standard controller.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    tensor_k_input : tensor_buffer_t;
    matrix_u_input : matrix_buffer_t;
    matrix_v_input : matrix_buffer_t;
    tensor_d_input : tensor_buffer_t;
    vector_b_input : vector_buffer_t;

    -- Interface values for vector x input.
    vector_x_input   : vector_buffer_t;
    matrix_r_input   : matrix_buffer_t;
    vector_xi_input  : vector_buffer_t;
    matrix_rho_input : matrix_buffer_t;
    vector_h_input   : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for matrix operation internal.
    variable matrix_operation_int : matrix_buffer_t;

    -- Working values for vector one operation internal.
    variable vector_one_operation_int : vector_buffer_t;
    variable vector_two_operation_int : vector_buffer_t;

    -- Local storage for vector h output.
    variable vector_h_output : vector_buffer_t;

  begin

    -- h(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))

    -- K(i;l;k)·r(t;i;k)
    matrix_operation_int := function_tensor_matrix_product (
                                                            SIZE_A_I_IN => size_r_in,
                                                            SIZE_A_J_IN => size_l_in,
                                                            SIZE_A_K_IN => size_w_in,
                                                            SIZE_B_I_IN => size_r_in,
                                                            SIZE_B_J_IN => size_w_in,

                                                            tensor_a_input => tensor_k_input,
                                                            matrix_b_input => matrix_r_input
                                                          );

    vector_one_operation_int := function_vector_summation (
                                                           SIZE_IN   => size_l_in,
                                                           length_in => size_r_in,

                                                           vector_input => matrix_operation_int
                                                         );

    -- W(l;x)·x(t;x)
    vector_two_operation_int := function_matrix_vector_product (
                                                                SIZE_A_I_IN => size_l_in,
                                                                SIZE_A_J_IN => size_x_in,
                                                                SIZE_B_IN   => size_x_in,

                                                                matrix_a_input => matrix_w_input,
                                                                vector_b_input => vector_x_input
                                                              );

    vector_one_operation_int := function_vector_float_adder (
                                                             OPERATION => '0',

                                                             SIZE_IN => size_l_in,

                                                             vector_a_input => vector_one_operation_int,
                                                             vector_b_input => vector_two_operation_int
                                                           );

    -- V(l;s)·xi(t;s)
    vector_two_operation_int := function_matrix_vector_product (
                                                                SIZE_A_I_IN => size_l_in,
                                                                SIZE_A_J_IN => size_s_in,
                                                                SIZE_B_IN   => size_s_in,

                                                                matrix_a_input => matrix_v_input,
                                                                vector_b_input => vector_xi_input
                                                              );

    vector_one_operation_int := function_vector_float_adder (
                                                             OPERATION => '0',

                                                             SIZE_IN => size_l_in,

                                                             vector_a_input => vector_one_operation_int,
                                                             vector_b_input => vector_two_operation_int
                                                           );

    -- D(i;l;m)·rho(t;i;m)
    matrix_operation_int := function_tensor_matrix_product (
                                                            SIZE_A_I_IN => size_r_in,
                                                            SIZE_A_J_IN => size_l_in,
                                                            SIZE_A_K_IN => size_m_in,
                                                            SIZE_B_I_IN => size_r_in,
                                                            SIZE_B_J_IN => size_m_in,

                                                            tensor_a_input => tensor_d_input,
                                                            matrix_b_input => matrix_rho_input
                                                          );

    vector_two_operation_int := function_vector_summation (
                                                           SIZE_IN   => size_l_in,
                                                           length_in => size_r_in,

                                                           vector_input => matrix_operation_int
                                                         );

    -- b(l)
    vector_one_operation_int := function_vector_float_adder (
                                                             OPERATION => '0',

                                                             SIZE_IN => size_l_in,

                                                             vector_a_input => vector_b_input,
                                                             vector_b_input => vector_two_operation_int
                                                           );

    -- U(l;l)·h(t-1;l)
    vector_two_operation_int := function_matrix_vector_product (
                                                                SIZE_A_I_IN => size_l_in,
                                                                SIZE_A_J_IN => size_l_in,
                                                                SIZE_B_IN   => size_l_in,

                                                                matrix_a_input => matrix_u_input,
                                                                vector_b_input => vector_h_input
                                                              );

    vector_one_operation_int := function_vector_float_adder (
                                                             OPERATION => '0',

                                                             SIZE_IN => size_l_in,

                                                             vector_a_input => vector_one_operation_int,
                                                             vector_b_input => vector_two_operation_int
                                                           );

    -- logistic(h(t;l))
    vector_h_output := function_vector_logistic (
                                                 SIZE_IN => size_l_in,

                                                 vector_input => vector_one_operation_int
                                               );

    return vector_h_output;

  end function function_model_fnn_standard_controller;

  ------------------------------------------------------------------------------
  -- Trainer
  ------------------------------------------------------------------------------

  -- Compute the model FNN w trainer.

  function function_model_fnn_w_trainer (
    -- Dimension limits for FNN w trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector x input.
    vector_x_input : matrix_buffer_t;
    vector_h_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector dh internal.
    variable vector_dh_int : matrix_buffer_t;

    -- Local storage for matrix w output.
    variable matrix_w_output : matrix_buffer_t;

  begin

    -- dW(l;x) = summation(d*(t;l) · x(t;x))[t in 0 to T]

    matrix_w_output := (others => (others => ZERO_DATA));

    vector_dh_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_h_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for x in 0 to to_integer(unsigned(size_x_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_dh_int(t, l),
                                                                    scalar_b_input => vector_x_input(t, x)
                                                                  );

          matrix_w_output(l, x) := function_scalar_float_adder (
                                                                OPERATION => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_w_output(l, x)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_w_output;

  end function function_model_fnn_w_trainer;

  -- Compute the model FNN k trainer.

  function function_model_fnn_k_trainer (
    -- Dimension limits for FNN k trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix r input.
    matrix_r_input : tensor_buffer_t;
    vector_h_input : matrix_buffer_t
  ) return tensor_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector dh internal.
    variable vector_dh_int : matrix_buffer_t;

    -- Local storage for tensor k output.
    variable tensor_k_output : tensor_buffer_t;

  begin

    -- dK(l;i;k) = summation(d*(t;l) · r(t;i;k))[t in 0 to T-1]

    tensor_k_output := (others => (others => (others => ZERO_DATA)));

    vector_dh_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_h_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => vector_dh_int(t, l),
                                                                      scalar_b_input => matrix_r_input(t, i, k)
                                                                    );

            tensor_k_output(l, i, k) := function_scalar_float_adder (
                                                                     OPERATION => '0',

                                                                     scalar_a_input => scalar_operation_int,
                                                                     scalar_b_input => tensor_k_output(l, i, k)
                                                                   );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_k_output;

  end function function_model_fnn_k_trainer;

  -- Compute the model FNN u trainer.

  function function_model_fnn_u_trainer (
    -- Dimension limits for FNN u trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector h input.
    vector_h_input : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector dh internal.
    variable vector_dh_int : matrix_buffer_t;

    -- Local storage for matrix u output.
    variable matrix_u_output : matrix_buffer_t;

  begin

    -- dU(l;m) = summation(d*(t+1;l) · h(t;l))[t in 0 to T-1]

    matrix_u_output := (others => (others => ZERO_DATA));

    vector_dh_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_h_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for m in 0 to to_integer(unsigned(size_l_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_dh_int(t, l),
                                                                    scalar_b_input => vector_h_input(t, m)
                                                                  );

          matrix_u_output(l, m) := function_scalar_float_adder (
                                                                OPERATION => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_u_output(l, m)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_u_output;

  end function function_model_fnn_u_trainer;

  -- Compute the model FNN v trainer.

  function function_model_fnn_v_trainer (
    -- Dimension limits for FNN v trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector xi input.
    vector_xi_input : matrix_buffer_t;
    vector_h_input  : matrix_buffer_t
  ) return matrix_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector dh internal.
    variable vector_dh_int : matrix_buffer_t;

    -- Local storage for matrix v output.
    variable matrix_v_output : matrix_buffer_t;

  begin

    -- dV(l;s) = summation(d*(t;l) · xi(t;s))[t in 0 to T-1]

    matrix_v_output := (others => (others => ZERO_DATA));

    vector_dh_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_h_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for s in 0 to to_integer(unsigned(size_s_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_dh_int(t, l),
                                                                    scalar_b_input => vector_xi_input(t, s)
                                                                  );

          matrix_v_output(l, s) := function_scalar_float_adder (
                                                                OPERATION => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_v_output(l, s)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_v_output;

  end function function_model_fnn_v_trainer;

  -- Compute the model FNN d trainer.

  function function_model_fnn_d_trainer (
    -- Dimension limits for FNN d trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix rho input.
    matrix_rho_input : tensor_buffer_t;
    vector_h_input   : matrix_buffer_t
  ) return tensor_buffer_t is

    -- Operation selector for the scalar calculation.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Local storage for vector dh internal.
    variable vector_dh_int : matrix_buffer_t;

    -- Local storage for tensor d output.
    variable tensor_d_output : tensor_buffer_t;

  begin

    -- dD(l;i;m) = summation(d*(t;l) · rho(t;i;m))[t in 0 to T-1]

    tensor_d_output := (others => (others => (others => ZERO_DATA)));

    vector_dh_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_h_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for m in 0 to to_integer(unsigned(size_m_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => vector_dh_int(t, l),
                                                                      scalar_b_input => matrix_rho_input(t, i, m)
                                                                    );

            tensor_d_output(l, i, m) := function_scalar_float_adder (
                                                                     OPERATION => '0',

                                                                     scalar_a_input => scalar_operation_int,
                                                                     scalar_b_input => tensor_d_output(l, i, m)
                                                                   );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_d_output;

  end function function_model_fnn_d_trainer;

  -- Compute the model FNN b trainer.

  function function_model_fnn_b_trainer (
    -- Dimension limits for FNN b trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector h input.
    vector_h_input : matrix_buffer_t
  ) return vector_buffer_t is

    -- Local storage for vector dh internal.
    variable vector_dh_int : matrix_buffer_t;

    -- Local storage for vector b output.
    variable vector_b_output : vector_buffer_t;

  begin

    -- db(l) = summation(d*(t+1;l))[t in 0 to T]

    vector_b_output := (others => ZERO_DATA);

    vector_dh_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_h_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        vector_b_output(l) := function_scalar_float_adder (
                                                           OPERATION => '0',

                                                           scalar_a_input => vector_dh_int(t, l),
                                                           scalar_b_input => vector_b_output(l)
                                                         );

      end loop;

    end loop;

    return vector_b_output;

  end function function_model_fnn_b_trainer;

  -- Compute the model FNN trainer.

  function function_model_fnn_trainer (
    -- Dimension limits for FNN trainer.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector w x input.
    vector_w_x_input   : matrix_buffer_t;
    matrix_w_r_input   : tensor_buffer_t;
    vector_w_xi_input  : matrix_buffer_t;
    matrix_w_rho_input : tensor_buffer_t;
    vector_w_h_input   : matrix_buffer_t;

    -- Interface values for vector k x input.
    vector_k_x_input   : matrix_buffer_t;
    matrix_k_r_input   : tensor_buffer_t;
    vector_k_xi_input  : matrix_buffer_t;
    matrix_k_rho_input : tensor_buffer_t;
    vector_k_h_input   : matrix_buffer_t;

    -- Interface values for vector v x input.
    vector_v_x_input   : matrix_buffer_t;
    matrix_v_r_input   : tensor_buffer_t;
    vector_v_xi_input  : matrix_buffer_t;
    matrix_v_rho_input : tensor_buffer_t;
    vector_v_h_input   : matrix_buffer_t;

    -- Interface values for vector d x input.
    vector_d_x_input   : matrix_buffer_t;
    matrix_d_r_input   : tensor_buffer_t;
    vector_d_xi_input  : matrix_buffer_t;
    matrix_d_rho_input : tensor_buffer_t;
    vector_d_h_input   : matrix_buffer_t;

    -- Interface values for vector u x input.
    vector_u_x_input   : matrix_buffer_t;
    matrix_u_r_input   : tensor_buffer_t;
    vector_u_xi_input  : matrix_buffer_t;
    matrix_u_rho_input : tensor_buffer_t;
    vector_u_h_input   : matrix_buffer_t;

    -- Interface values for vector b x input.
    vector_b_x_input   : matrix_buffer_t;
    matrix_b_r_input   : tensor_buffer_t;
    vector_b_xi_input  : matrix_buffer_t;
    matrix_b_rho_input : tensor_buffer_t;
    vector_b_h_input   : matrix_buffer_t
  ) return trainer_output_t is

    -- Trainer Variable
    variable matrix_w_output : matrix_buffer_t;
    variable tensor_k_output : tensor_buffer_t;
    variable matrix_v_output : matrix_buffer_t;
    variable tensor_d_output : tensor_buffer_t;
    variable matrix_u_output : matrix_buffer_t;
    variable vector_b_output : vector_buffer_t;

    -- Local storage for trainer FNN output.
    variable trainer_fnn_output : trainer_output_t;

  begin

    -- TRAINER_STATE

    matrix_w_output := function_model_fnn_w_trainer (
                                                     size_t_in => size_t_in,
                                                     size_x_in => size_x_in,
                                                     size_l_in => size_l_in,

                                                     vector_x_input => vector_w_x_input,
                                                     vector_h_input => vector_w_h_input
                                                   );

    tensor_k_output := function_model_fnn_k_trainer (
                                                     size_t_in => size_t_in,
                                                     size_w_in => size_w_in,
                                                     size_l_in => size_l_in,
                                                     size_r_in => size_r_in,

                                                     matrix_r_input => matrix_k_r_input,
                                                     vector_h_input => vector_k_h_input
                                                   );

    matrix_u_output := function_model_fnn_u_trainer (
                                                     size_t_in => size_t_in,
                                                     size_l_in => size_l_in,

                                                     vector_h_input => vector_u_h_input
                                                   );

    tensor_d_output := function_model_fnn_d_trainer (
                                                     size_t_in => size_t_in,
                                                     size_l_in => size_l_in,
                                                     size_r_in => size_r_in,
                                                     size_m_in => size_m_in,

                                                     matrix_rho_input => matrix_d_rho_input,
                                                     vector_h_input   => vector_d_h_input
                                                   );

    matrix_v_output := function_model_fnn_v_trainer (
                                                     size_t_in => size_t_in,
                                                     size_l_in => size_l_in,
                                                     size_s_in => size_s_in,

                                                     vector_xi_input => vector_v_xi_input,
                                                     vector_h_input  => vector_v_h_input
                                                   );

    vector_b_output := function_model_fnn_b_trainer (
                                                     size_t_in => size_t_in,
                                                     size_l_in => size_l_in,

                                                     vector_h_input => vector_b_h_input
                                                   );

    trainer_fnn_output.matrix_w_output := matrix_w_output;
    trainer_fnn_output.tensor_k_output := tensor_k_output;
    trainer_fnn_output.matrix_v_output := matrix_v_output;
    trainer_fnn_output.tensor_d_output := tensor_d_output;
    trainer_fnn_output.matrix_u_output := matrix_u_output;
    trainer_fnn_output.vector_b_output := vector_b_output;

    return trainer_fnn_output;

  end function function_model_fnn_trainer;

end package body model_fnn_controller_vhdl_pkg;
