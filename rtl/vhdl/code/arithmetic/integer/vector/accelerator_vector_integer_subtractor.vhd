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

-- Control the vector integer subtractor operation through the START and READY handshake.

entity accelerator_vector_integer_subtractor is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the vector integer subtractor.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the vector integer subtractor.
    start : in    std_logic;
    ready : out   std_logic;

    -- Operation selector for the vector integer subtractor.
    operation : in    std_logic;

    -- Transfer strobes for the operand A input.
    data_a_in_enable : in    std_logic;
    data_b_in_enable : in    std_logic;

    -- Transfer strobes for the data output.
    data_out_enable : out   std_logic;

    -- DATA
    -- Number of elements in the input.
    size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result and status from the vector integer subtractor.
    data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    overflow_out : out   std_logic
  );
end entity accelerator_vector_integer_subtractor;

-- Internal datapath and control for the vector integer subtractor.

architecture accelerator_vector_integer_subtractor_architecture of accelerator_vector_integer_subtractor is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Legal phases of the adder control sequence.

  type adder_ctrl_fsm_t is (
    STATE_STARTER, -- STEP 0
    STATE_INPUT,   -- STEP 1
    STATE_ENDER    -- STEP 2
  );

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal adder_ctrl_fsm_int : adder_ctrl_fsm_t;

  -- Data Internal
  signal index_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Input operands for the adder internal.
  signal data_a_in_adder_int : std_logic;
  signal data_b_in_adder_int : std_logic;

  -- SCALAR ADDER
  -- CONTROL
  -- Request and completion handshake for the scalar integer adder.
  signal start_scalar_integer_adder : std_logic;
  signal ready_scalar_integer_adder : std_logic;

  -- Operation selector for the scalar integer adder.
  signal operation_scalar_integer_adder : std_logic;

  -- DATA
  -- Input operands for the scalar integer adder.
  signal data_a_in_scalar_integer_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_integer_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result and status from the scalar integer adder.
  signal data_out_scalar_integer_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_integer_adder : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- DATA_OUT = DATA_A_IN ± DATA_B_IN

  -- CONTROL
  -- Sequence the vector integer subtractor operations.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      data_out     <= ZERO_DATA;
      overflow_out <= '0';

      -- Control Outputs
      ready <= '0';

      data_out_enable <= '0';

      -- Control Internal
      start_scalar_integer_adder <= '0';

      operation_scalar_integer_adder <= '0';

      index_loop <= ZERO_CONTROL;

      data_a_in_adder_int <= '0';
      data_b_in_adder_int <= '0';

      -- Data Internal
      data_a_in_scalar_integer_adder <= ZERO_DATA;
      data_b_in_scalar_integer_adder <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case adder_ctrl_fsm_int is

        when STATE_STARTER => -- STEP 0

          -- Control Outputs
          ready <= '0';

          if (start = '1') then
            -- Control Outputs
            data_out_enable <= '1';

            -- Control Internal
            index_loop <= ZERO_CONTROL;

            -- FSM Control
            adder_ctrl_fsm_int <= STATE_INPUT;
          else
            -- Control Outputs
            data_out_enable <= '0';
          end if;

        when STATE_INPUT => -- STEP 1

          if (data_a_in_enable = '1') then
            -- Data Inputs
            data_a_in_scalar_integer_adder <= data_a_in;

            -- Control Internal
            data_a_in_adder_int <= '1';
          end if;

          if (data_b_in_enable = '1') then
            -- Data Inputs
            data_b_in_scalar_integer_adder <= data_b_in;

            -- Control Internal
            data_b_in_adder_int <= '1';
          end if;

          if (data_a_in_adder_int = '1' and data_b_in_adder_int = '1') then
            -- Control Internal
            start_scalar_integer_adder <= '1';

            data_a_in_adder_int <= '0';
            data_b_in_adder_int <= '0';

            operation_scalar_integer_adder <= operation;

            -- FSM Control
            adder_ctrl_fsm_int <= STATE_ENDER;
          end if;

          -- Control Outputs
          data_out_enable <= '0';

        when STATE_ENDER => -- STEP 2

          if (ready_scalar_integer_adder = '1') then
            if (unsigned(index_loop) = unsigned(size_in) - unsigned(ONE_CONTROL)) then
              -- Control Outputs
              ready <= '1';

              -- Control Internal
              index_loop <= ZERO_CONTROL;

              -- FSM Control
              adder_ctrl_fsm_int <= STATE_STARTER;
            else
              -- Control Internal
              index_loop <= std_logic_vector(unsigned(index_loop) + unsigned(ONE_CONTROL));

              -- FSM Control
              adder_ctrl_fsm_int <= STATE_INPUT;
            end if;

            -- Data Outputs
            data_out     <= data_out_scalar_integer_adder;
            overflow_out <= overflow_out_scalar_integer_adder;

            -- Control Outputs
            data_out_enable <= '1';
          else
            -- Control Internal
            start_scalar_integer_adder <= '0';

            data_a_in_adder_int <= '0';
            data_b_in_adder_int <= '0';
          end if;

        when others =>

          -- FSM Control
          adder_ctrl_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

  -- SCALAR ADDER
  scalar_integer_adder : accelerator_scalar_integer_adder
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_scalar_integer_adder,
      ready => ready_scalar_integer_adder,

      operation => operation_scalar_integer_adder,

      -- DATA
      data_a_in => data_a_in_scalar_integer_adder,
      data_b_in => data_b_in_scalar_integer_adder,

      data_out     => data_out_scalar_integer_adder,
      overflow_out => overflow_out_scalar_integer_adder
    );

end architecture accelerator_vector_integer_subtractor_architecture;
