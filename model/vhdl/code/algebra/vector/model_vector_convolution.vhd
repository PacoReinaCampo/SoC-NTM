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

-- Control the vector convolution operation through the START and READY handshake.

entity model_vector_convolution is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the vector convolution.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the vector convolution.
    start : in    std_logic;
    ready : out   std_logic;

    -- Transfer strobes for the operand A input.
    data_a_in_enable : in    std_logic;
    data_b_in_enable : in    std_logic;

    -- Enable transfers on the data path.
    data_enable : out   std_logic;

    -- Transfer strobes for the data output.
    data_out_enable : out   std_logic;

    -- DATA
    -- Length of the input sequence.
    length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_vector_convolution;

-- Internal datapath and control for the vector convolution.

architecture model_vector_convolution_architecture of model_vector_convolution is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type convolution_ctrl_fsm_t is (
    STATE_STARTER,  -- STEP 0
    STATE_INPUT,    -- STEP 1
    STATE_ENDER,    -- STEP 2
    STATE_CLEAN,    -- STEP 3
    STATE_OPERATION -- STEP 4
  );

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal convolution_ctrl_fsm_int : convolution_ctrl_fsm_t;

  -- Buffer
  -- Working values for vector a internal.
  signal vector_a_int : vector_buffer_t;
  signal vector_b_int : vector_buffer_t;

  -- Local storage for vector output internal.
  signal vector_out_int : vector_buffer_t;

  -- Data Internal
  signal index_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Input operands for the convolution internal.
  signal data_a_in_convolution_int : std_logic;
  signal data_b_in_convolution_int : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- DATA_OUT = DATA_A_IN * DATA_B_IN

  -- CONTROL
  -- Sequence the vector convolution operations.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      data_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      data_out_enable <= '0';

      -- Control Internal
      data_a_in_convolution_int <= '0';
      data_b_in_convolution_int <= '0';

      index_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case convolution_ctrl_fsm_int is

        when STATE_STARTER => -- STEP 0

          -- Control Outputs
          ready <= '0';

          data_enable <= '0';

          data_out_enable <= '0';

          if (start = '1') then
            -- Control Outputs
            data_enable <= '1';

            -- Control Internal
            index_loop <= ZERO_CONTROL;

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT;
          else
            -- Control Outputs
            data_enable <= '0';
          end if;

        when STATE_INPUT => -- STEP 1

          if (data_a_in_enable = '1') then
            -- Data Inputs
            vector_a_int(to_integer(unsigned(index_loop))) <= data_a_in;

            -- Control Internal
            data_a_in_convolution_int <= '1';
          end if;

          if (data_b_in_enable = '1') then
            -- Data Inputs
            vector_b_int(to_integer(unsigned(index_loop))) <= data_b_in;

            -- Control Internal
            data_b_in_convolution_int <= '1';
          end if;

          if (data_a_in_convolution_int = '1' and data_b_in_convolution_int = '1') then
            -- Control Internal
            data_a_in_convolution_int <= '0';
            data_b_in_convolution_int <= '0';

            -- Data Internal
            vector_out_int <= function_vector_convolution (
                                                           length_in      => length_in,

                                                           vector_a_input => vector_a_int,
                                                           vector_b_input => vector_b_int
                                                         );

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_ENDER;
          end if;

          -- Control Outputs
          data_enable <= '0';

        when STATE_ENDER => -- STEP 2

          if (unsigned(index_loop) = unsigned(length_in) - unsigned(ONE_CONTROL)) then
            -- Control Internal
            index_loop <= ZERO_CONTROL;

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN;
          else
            -- Control Internal
            index_loop <= std_logic_vector(unsigned(index_loop) + unsigned(ONE_CONTROL));

            -- Control Outputs
            data_enable <= '1';

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT;
          end if;

        when STATE_CLEAN => -- STEP 3

          -- Control Outputs
          data_enable <= '0';

          data_out_enable <= '0';

          -- FSM Control
          convolution_ctrl_fsm_int <= STATE_OPERATION;

        when STATE_OPERATION => -- STEP 4

          if (unsigned(index_loop) = unsigned(length_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            ready <= '1';

            -- Control Internal
            index_loop <= ZERO_CONTROL;

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_STARTER;
          else
            -- Control Internal
            index_loop <= std_logic_vector(unsigned(index_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN;
          end if;

          -- Data Outputs
          data_out <= vector_out_int(to_integer(unsigned(index_loop)));

          -- Control Outputs
          data_out_enable <= '1';

        when others =>

          -- FSM Control
          convolution_ctrl_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture model_vector_convolution_architecture;
