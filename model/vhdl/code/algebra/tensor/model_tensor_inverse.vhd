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
  use ieee.math_real.all;
  use ieee.float_pkg.all;

-- Control the tensor inverse operation through the START and READY handshake.

entity model_tensor_inverse is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the tensor inverse.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the tensor inverse.
    start : in    std_logic;
    ready : out   std_logic;

    -- Transfer strobes for the data input.
    data_in_i_enable : in    std_logic;
    data_in_j_enable : in    std_logic;
    data_in_k_enable : in    std_logic;

    -- Enable transfers on the data i path.
    data_i_enable : out   std_logic;
    data_j_enable : out   std_logic;
    data_k_enable : out   std_logic;

    -- Transfer strobes for the data output.
    data_out_i_enable : out   std_logic;
    data_out_j_enable : out   std_logic;
    data_out_k_enable : out   std_logic;

    -- DATA
    -- Dimension limits for the tensor inverse.
    size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_tensor_inverse;

-- Internal datapath and control for the tensor inverse.

architecture model_tensor_inverse_architecture of model_tensor_inverse is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type inverse_ctrl_fsm_t is (
    STATE_STARTER,     -- STEP 0
    STATE_INPUT_I,     -- STEP 1
    STATE_INPUT_J,     -- STEP 2
    STATE_INPUT_K,     -- STEP 3
    STATE_ENDER_I,     -- STEP 4
    STATE_ENDER_J,     -- STEP 5
    STATE_ENDER_K,     -- STEP 6
    STATE_CLEAN_I,     -- STEP 7
    STATE_CLEAN_J,     -- STEP 8
    STATE_CLEAN_K,     -- STEP 9
    STATE_OPERATION_I, -- STEP 10
    STATE_OPERATION_J, -- STEP 11
    STATE_OPERATION_K  -- STEP 12
  );

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal inverse_ctrl_fsm_int : inverse_ctrl_fsm_t;

  -- Buffer
  -- Local storage for tensor input internal.
  signal tensor_in_int : tensor_buffer_t;

  -- Local storage for tensor output internal.
  signal tensor_out_int : tensor_buffer_t;

  -- Control Internal
  signal index_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- DATA_OUT = inverse(DATA_IN)

  -- CONTROL
  -- Sequence the tensor inverse operations.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      data_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      data_i_enable <= '0';
      data_j_enable <= '0';
      data_k_enable <= '0';

      data_out_i_enable <= '0';
      data_out_j_enable <= '0';
      data_out_k_enable <= '0';

      -- Control Internal
      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;
      index_k_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case inverse_ctrl_fsm_int is

        when STATE_STARTER => -- STEP 0

          -- Control Outputs
          ready <= '0';

          data_out_i_enable <= '0';
          data_out_j_enable <= '0';
          data_out_k_enable <= '0';

          if (start = '1') then
            -- Control Outputs
            data_i_enable <= '1';
            data_j_enable <= '1';
            data_k_enable <= '1';

            -- Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            -- FSM Control
            inverse_ctrl_fsm_int <= STATE_INPUT_I;
          else
            -- Control Outputs
            data_i_enable <= '0';
            data_j_enable <= '0';
            data_k_enable <= '0';
          end if;

        when STATE_INPUT_I => -- STEP 1

          if ((data_in_i_enable = '1') and (data_in_j_enable = '1') and (data_in_k_enable = '1')) then
            -- Data Inputs
            tensor_in_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= data_in;

            if (unsigned(index_i_loop) = unsigned(index_j_loop) and unsigned(index_j_loop) = unsigned(index_k_loop)) then
              tensor_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= ONE_DATA;
            else
              tensor_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= ZERO_DATA;
            end if;

            -- FSM Control
            inverse_ctrl_fsm_int <= STATE_ENDER_K;
          end if;

          -- Control Outputs
          data_i_enable <= '0';
          data_j_enable <= '0';
          data_k_enable <= '0';

        when STATE_INPUT_J => -- STEP 2

          if ((data_in_j_enable = '1') and (data_in_k_enable = '1')) then
            -- Data Inputs
            tensor_in_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= data_in;

            if (unsigned(index_i_loop) = unsigned(index_j_loop) and unsigned(index_j_loop) = unsigned(index_k_loop)) then
              tensor_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= ONE_DATA;
            else
              tensor_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= ZERO_DATA;
            end if;

            -- FSM Control
            if (unsigned(index_k_loop) = unsigned(size_k_in) - unsigned(ONE_CONTROL)) then
              inverse_ctrl_fsm_int <= STATE_ENDER_J;
            else
              inverse_ctrl_fsm_int <= STATE_ENDER_K;
            end if;
          end if;

          -- Control Outputs
          data_i_enable <= '0';
          data_j_enable <= '0';
          data_k_enable <= '0';

        when STATE_INPUT_K => -- STEP 3

          if (data_in_k_enable = '1') then
            -- Data Inputs
            tensor_in_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= data_in;

            if (unsigned(index_i_loop) = unsigned(index_j_loop) and unsigned(index_j_loop) = unsigned(index_k_loop)) then
              tensor_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= ONE_DATA;
            else
              tensor_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop))) <= ZERO_DATA;
            end if;

            -- FSM Control
            if ((unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_k_in) - unsigned(ONE_CONTROL))) then
              inverse_ctrl_fsm_int <= STATE_ENDER_I;
            elsif (unsigned(index_k_loop) = unsigned(size_k_in) - unsigned(ONE_CONTROL)) then
              inverse_ctrl_fsm_int <= STATE_ENDER_J;
            else
              inverse_ctrl_fsm_int <= STATE_ENDER_K;
            end if;
          end if;

          -- Control Outputs
          data_i_enable <= '0';
          data_j_enable <= '0';
          data_k_enable <= '0';

        when STATE_ENDER_I => -- STEP 4

          if ((unsigned(index_i_loop) = unsigned(size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_k_in) - unsigned(ONE_CONTROL))) then
            -- Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            -- Data Internal
            tensor_out_int <= function_tensor_inverse (
                                                       size_i_in    => size_i_in,
                                                       size_j_in    => size_j_in,
                                                       size_k_in    => size_k_in,

                                                       tensor_input => tensor_in_int
                                                     );

            -- FSM Control
            inverse_ctrl_fsm_int <= STATE_CLEAN_I;
          elsif ((unsigned(index_i_loop) < unsigned(size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_k_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            data_i_enable <= '1';
            data_j_enable <= '1';
            data_k_enable <= '1';

            -- Control Internal
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            -- FSM Control
            inverse_ctrl_fsm_int <= STATE_INPUT_I;
          end if;

        when STATE_ENDER_J => -- STEP 5

          if ((unsigned(index_j_loop) < unsigned(size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_k_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            data_j_enable <= '1';
            data_k_enable <= '1';

            -- Control Internal
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;

            -- FSM Control
            inverse_ctrl_fsm_int <= STATE_INPUT_J;
          end if;

        when STATE_ENDER_K => -- STEP 6

          if (unsigned(index_k_loop) < unsigned(size_k_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            data_k_enable <= '1';

            -- Control Internal
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            inverse_ctrl_fsm_int <= STATE_INPUT_K;
          end if;

        when STATE_CLEAN_I => -- STEP 7

          -- Control Outputs
          data_i_enable <= '0';
          data_j_enable <= '0';
          data_k_enable <= '0';

          data_out_i_enable <= '0';
          data_out_j_enable <= '0';
          data_out_k_enable <= '0';

          -- FSM Control
          inverse_ctrl_fsm_int <= STATE_OPERATION_K;

        when STATE_CLEAN_J => -- STEP 8

          -- Control Outputs
          data_i_enable <= '0';
          data_j_enable <= '0';
          data_k_enable <= '0';

          data_out_i_enable <= '0';
          data_out_j_enable <= '0';
          data_out_k_enable <= '0';

          -- FSM Control
          if (unsigned(index_k_loop) = unsigned(size_k_in) - unsigned(ONE_CONTROL)) then
            inverse_ctrl_fsm_int <= STATE_OPERATION_J;
          else
            inverse_ctrl_fsm_int <= STATE_OPERATION_K;
          end if;

        when STATE_CLEAN_K => -- STEP 9

          -- Control Outputs
          data_i_enable <= '0';
          data_j_enable <= '0';
          data_k_enable <= '0';

          data_out_i_enable <= '0';
          data_out_j_enable <= '0';
          data_out_k_enable <= '0';

          -- FSM Control
          if ((unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_k_in) - unsigned(ONE_CONTROL))) then
            inverse_ctrl_fsm_int <= STATE_OPERATION_I;
          elsif (unsigned(index_k_loop) = unsigned(size_k_in) - unsigned(ONE_CONTROL)) then
            inverse_ctrl_fsm_int <= STATE_OPERATION_J;
          else
            inverse_ctrl_fsm_int <= STATE_OPERATION_K;
          end if;

        when STATE_OPERATION_I => -- STEP 10

          if ((unsigned(index_i_loop) = unsigned(size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_k_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            data_out <= tensor_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- Control Outputs
            ready <= '1';

            data_out_i_enable <= '1';
            data_out_j_enable <= '1';
            data_out_k_enable <= '1';

            -- Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            -- FSM Control
            inverse_ctrl_fsm_int <= STATE_STARTER;
          elsif ((unsigned(index_i_loop) < unsigned(size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_k_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            data_out <= tensor_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- Control Outputs
            data_out_i_enable <= '1';
            data_out_j_enable <= '1';
            data_out_k_enable <= '1';

            -- Control Internal
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            -- FSM Control
            inverse_ctrl_fsm_int <= STATE_CLEAN_I;
          end if;

        when STATE_OPERATION_J => -- STEP 11

          if ((unsigned(index_j_loop) < unsigned(size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(size_k_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            data_out <= tensor_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- Control Outputs
            data_out_j_enable <= '1';
            data_out_k_enable <= '1';

            -- Control Internal
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;

            -- FSM Control
            inverse_ctrl_fsm_int <= STATE_CLEAN_J;
          end if;

        when STATE_OPERATION_K => -- STEP 12

          if (unsigned(index_k_loop) < unsigned(size_k_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            data_out <= tensor_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- Control Outputs
            data_out_k_enable <= '1';

            -- Control Internal
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            inverse_ctrl_fsm_int <= STATE_CLEAN_K;
          end if;

        when others =>

          -- FSM Control
          inverse_ctrl_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture model_tensor_inverse_architecture;
