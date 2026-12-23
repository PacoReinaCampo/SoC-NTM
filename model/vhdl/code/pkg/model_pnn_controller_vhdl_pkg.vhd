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

-- Share pnn controller declarations across the design units.
package model_pnn_controller_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Data representation for trainer output.

  type trainer_output_t is record
    -- Working values for matrix w output.
    matrix_w_output : matrix_buffer_t;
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

      b_in_enable : in    std_logic; -- for l in 0 to L-1

      b_out_enable : out   std_logic; -- for l in 0 to L-1

      x_in_enable : in    std_logic; -- for x in 0 to X-1

      x_out_enable : out   std_logic; -- for x in 0 to X-1

      h_out_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the controller.
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the W channel.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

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

      x_out_t_enable : out   std_logic; -- for t in 0 to T-1
      x_out_x_enable : out   std_logic; -- for x in 0 to X-1

      h_in_t_enable : in    std_logic; -- for t in 0 to T-1
      h_in_l_enable : in    std_logic; -- for l in 0 to L-1

      h_out_t_enable : out   std_logic; -- for t in 0 to T-1
      h_out_l_enable : out   std_logic; -- for l in 0 to L-1

      w_out_l_enable : out   std_logic; -- for l in 0 to L-1
      w_out_x_enable : out   std_logic; -- for x in 0 to X-1

      b_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- DATA
      -- Dimension limits for the trainer.
      size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input data for the X channel.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Output data for the W channel.
      w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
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

  -- Compute the model pnn convolutional controller.

  function function_model_pnn_convolutional_controller (
    -- Dimension limits for pnn convolutional controller.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    vector_b_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t
  ) return vector_buffer_t;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Compute the model pnn standard controller.

  function function_model_pnn_standard_controller (
    -- Dimension limits for pnn standard controller.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    vector_b_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t
  ) return vector_buffer_t;

  ------------------------------------------------------------------------------
  -- Trainer
  ------------------------------------------------------------------------------

  -- Compute the model pnn w trainer.

  function function_model_pnn_w_trainer (
    -- Dimension limits for pnn w trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector x input.
    vector_x_input : matrix_buffer_t;
    vector_h_input : matrix_buffer_t
  ) return matrix_buffer_t;

  -- Compute the model pnn b trainer.

  function function_model_pnn_b_trainer (
    -- Dimension limits for pnn b trainer.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface value for vector h input.
    vector_h_input : matrix_buffer_t
  ) return vector_buffer_t;

  -- Compute the model pnn trainer.

  function function_model_pnn_trainer (
    -- Dimension limits for pnn trainer.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector w x input.
    vector_w_x_input : matrix_buffer_t;
    vector_w_h_input : matrix_buffer_t;

    -- Interface value for vector b h input.
    vector_b_h_input : matrix_buffer_t
  ) return trainer_output_t;

end package model_pnn_controller_vhdl_pkg;

package body model_pnn_controller_vhdl_pkg is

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

  -- Compute the model pnn convolutional controller.

  function function_model_pnn_convolutional_controller (
    -- Dimension limits for pnn convolutional controller.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    vector_b_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Local storage for matrix operation internal.
    variable matrix_operation_int : matrix_buffer_t;

    -- Working values for vector one operation internal.
    variable vector_one_operation_int : vector_buffer_t;
    variable vector_two_operation_int : vector_buffer_t;

    -- Local storage for vector h output.
    variable vector_h_output : vector_buffer_t;

  begin

    -- h(t;l) = sigmoid(W(l;x)*x(t;x) + b(l))

    -- W(l;x)*x(t;x)
    vector_one_operation_int := function_matrix_vector_convolution (
                                                                    SIZE_A_I_IN => size_l_in,
                                                                    SIZE_A_J_IN => size_x_in,
                                                                    SIZE_B_IN   => size_x_in,

                                                                    matrix_a_input => matrix_w_input,
                                                                    vector_b_input => vector_x_input
                                                                  );

    -- b(l)
    vector_two_operation_int := function_vector_float_adder (
                                                             OPERATION => '0',

                                                             SIZE_IN => size_l_in,

                                                             vector_a_input => vector_one_operation_int,
                                                             vector_b_input => vector_b_input
                                                           );

    -- logistic(h(t;l))
    vector_h_output := function_vector_logistic (
                                                 SIZE_IN => size_l_in,

                                                 vector_input => vector_two_operation_int
                                               );

    return vector_h_output;

  end function function_model_pnn_convolutional_controller;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Compute the model pnn standard controller.

  function function_model_pnn_standard_controller (
    -- Dimension limits for pnn standard controller.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for matrix w input.
    matrix_w_input : matrix_buffer_t;
    vector_b_input : vector_buffer_t;

    -- Interface value for vector x input.
    vector_x_input : vector_buffer_t
  ) return vector_buffer_t is

    -- Working values for vector one operation internal.
    variable vector_one_operation_int : vector_buffer_t;
    variable vector_two_operation_int : vector_buffer_t;

    -- Local storage for vector h output.
    variable vector_h_output : vector_buffer_t;

  begin

    -- h(t;l) = sigmoid(W(l;x)·x(t;x) + b(l))

    -- W(l;x)·x(t;x)
    vector_one_operation_int := function_matrix_vector_product (
                                                                SIZE_A_I_IN => size_l_in,
                                                                SIZE_A_J_IN => size_x_in,
                                                                SIZE_B_IN   => size_x_in,

                                                                matrix_a_input => matrix_w_input,
                                                                vector_b_input => vector_x_input
                                                              );

    -- b(l)
    vector_two_operation_int := function_vector_float_adder (
                                                             OPERATION => '0',

                                                             SIZE_IN => size_l_in,

                                                             vector_a_input => vector_one_operation_int,
                                                             vector_b_input => vector_b_input
                                                           );

    -- logistic(h(t;l))
    vector_h_output := function_vector_logistic (
                                                 SIZE_IN => size_l_in,

                                                 vector_input => vector_two_operation_int
                                               );

    return vector_h_output;

  end function function_model_pnn_standard_controller;

  ------------------------------------------------------------------------------
  -- Trainer
  ------------------------------------------------------------------------------

  -- Compute the model pnn w trainer.

  function function_model_pnn_w_trainer (
    -- Dimension limits for pnn w trainer.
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

  end function function_model_pnn_w_trainer;

  -- Compute the model pnn b trainer.

  function function_model_pnn_b_trainer (
    -- Dimension limits for pnn b trainer.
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

  end function function_model_pnn_b_trainer;

  -- Compute the model pnn trainer.

  function function_model_pnn_trainer (
    -- Dimension limits for pnn trainer.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Interface values for vector w x input.
    vector_w_x_input : matrix_buffer_t;
    vector_w_h_input : matrix_buffer_t;

    -- Interface value for vector b h input.
    vector_b_h_input : matrix_buffer_t
  ) return trainer_output_t is

    -- Trainer Variable
    variable matrix_w_output : matrix_buffer_t;
    variable vector_b_output : vector_buffer_t;

    -- Local storage for trainer pnn output.
    variable trainer_pnn_output : trainer_output_t;

  begin

    -- TRAINER_STATE

    matrix_w_output := function_model_pnn_w_trainer (
                                                     size_t_in => size_t_in,
                                                     size_x_in => size_x_in,
                                                     size_l_in => size_l_in,

                                                     vector_x_input => vector_w_x_input,
                                                     vector_h_input => vector_w_h_input
                                                   );

    vector_b_output := function_model_pnn_b_trainer (
                                                     size_t_in => size_t_in,
                                                     size_l_in => size_l_in,

                                                     vector_h_input => vector_b_h_input
                                                   );

    trainer_pnn_output.matrix_w_output := matrix_w_output;
    trainer_pnn_output.vector_b_output := vector_b_output;

    return trainer_pnn_output;

  end function function_model_pnn_trainer;

end package body model_pnn_controller_vhdl_pkg;
