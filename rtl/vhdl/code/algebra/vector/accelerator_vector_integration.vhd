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

-- Control the vector integration operation through the START and READY handshake.

entity accelerator_vector_integration is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the vector integration.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the vector integration.
    start : in    std_logic;
    ready : out   std_logic;

    -- Transfer strobes for the data input.
    data_in_enable : in    std_logic;

    -- Enable transfers on the data path.
    data_enable : out   std_logic;

    -- Transfer strobes for the data output.
    data_out_enable : out   std_logic;

    -- DATA
    -- Number of elements in the input.
    size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_vector_integration;

-- Internal datapath and control for the vector integration.

architecture accelerator_vector_integration_architecture of accelerator_vector_integration is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type integration_ctrl_fsm_t is (
    STATE_STARTER,           -- STEP 0
    STATE_INPUT,             -- STEP 1
    STATE_ENDER,             -- STEP 2
    STATE_CLEAN,             -- STEP 3
    STATE_SCALAR_MULTIPLIER, -- STEP 4
    STATE_SCALAR_ADDER       -- STEP 5
  );

  -- Buffer

  -- Indexed storage for vector buffer.

  type vector_buffer_t is array(CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal integration_ctrl_fsm_int : integration_ctrl_fsm_t;

  -- Buffer
  -- Local storage for vector internal.
  signal vector_int : vector_buffer_t;

  -- Control Internal
  signal index_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- SCALAR ADDER
  -- CONTROL
  -- Request and completion handshake for the scalar float adder.
  signal start_scalar_float_adder : std_logic;
  signal ready_scalar_float_adder : std_logic;

  -- Operation selector for the scalar float adder.
  signal operation_scalar_float_adder : std_logic;

  -- DATA
  -- Input operands for the scalar float adder.
  signal data_a_in_scalar_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result and status from the scalar float adder.
  signal data_out_scalar_float_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_float_adder : std_logic;

  -- SCALAR MULTIPLIER
  -- CONTROL
  -- Request and completion handshake for the scalar float multiplier.
  signal start_scalar_float_multiplier : std_logic;
  signal ready_scalar_float_multiplier : std_logic;

  -- DATA
  -- Input operands for the scalar float multiplier.
  signal data_a_in_scalar_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Result and status from the scalar float multiplier.
  signal data_out_scalar_float_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_float_multiplier : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- DATA_OUT = integration(DATA_IN)

  -- CONTROL
  -- Sequence the vector integration operations.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      data_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      data_enable <= '0';

      data_out_enable <= '0';

      -- Control Internal
      start_scalar_float_adder      <= '0';
      start_scalar_float_multiplier <= '0';

      operation_scalar_float_adder <= '0';

      index_loop <= ZERO_CONTROL;

      -- Data Internal
      data_a_in_scalar_float_adder <= ZERO_DATA;
      data_b_in_scalar_float_adder <= ZERO_DATA;

      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case integration_ctrl_fsm_int is

        when STATE_STARTER => -- STEP 0

          -- Control Outputs
          ready <= '0';

          data_out_enable <= '0';

          if (start = '1') then
            -- Control Outputs
            data_enable <= '1';

            -- Control Internal
            index_loop <= ZERO_CONTROL;

            -- FSM Control
            integration_ctrl_fsm_int <= STATE_INPUT;
          else
            -- Control Outputs
            data_enable <= '0';
          end if;

        when STATE_INPUT => -- STEP 1

          if (data_in_enable = '1') then
            -- Data Inputs
            vector_int(to_integer(unsigned(index_loop))) <= data_in;

            -- FSM Control
            integration_ctrl_fsm_int <= STATE_ENDER;
          end if;

          -- Control Outputs
          data_enable <= '0';

        when STATE_ENDER => -- STEP 2

          if (unsigned(index_loop) = unsigned(size_in) - unsigned(ONE_CONTROL)) then
            -- Control Internal
            index_loop <= ZERO_CONTROL;

            -- FSM Control
            integration_ctrl_fsm_int <= STATE_CLEAN;
          else
            -- Control Internal
            index_loop <= std_logic_vector(unsigned(index_loop) + unsigned(ONE_CONTROL));

            -- Control Outputs
            data_enable <= '1';

            -- FSM Control
            integration_ctrl_fsm_int <= STATE_INPUT;
          end if;

          -- Data Outputs
          data_out <= vector_int(to_integer(unsigned(index_loop)));

        when STATE_CLEAN => -- STEP 3

          -- Data Inputs
          data_a_in_scalar_float_multiplier <= vector_int(to_integer(unsigned(index_loop)));
          data_b_in_scalar_float_multiplier <= length_in;

          -- Control Outputs
          data_enable <= '0';

          data_out_enable <= '0';

          -- Control Internal
          start_scalar_float_multiplier <= '1';

          -- FSM Control
          integration_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER;

        when STATE_SCALAR_MULTIPLIER => -- STEP 4

          if (ready_scalar_float_multiplier = '1') then
            -- Data Inputs
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (unsigned(index_loop) = unsigned(ZERO_CONTROL)) then
              data_b_in_scalar_float_adder <= ZERO_DATA;
            else
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end if;

            -- Control Internal
            start_scalar_float_adder <= '1';

            operation_scalar_float_adder <= '0';

            -- FSM Control
            integration_ctrl_fsm_int <= STATE_SCALAR_ADDER;
          else
            -- Control Internal
            start_scalar_float_multiplier <= '0';
          end if;

        when STATE_SCALAR_ADDER => -- STEP 5

          if (ready_scalar_float_adder = '1') then
            if (unsigned(index_loop) = unsigned(size_in) - unsigned(ONE_CONTROL)) then
              -- Control Outputs
              ready <= '1';

              -- Control Internal
              index_loop <= ZERO_CONTROL;

              -- FSM Control
              integration_ctrl_fsm_int <= STATE_STARTER;
            else
              -- Control Internal
              index_loop <= std_logic_vector(unsigned(index_loop) + unsigned(ONE_CONTROL));

              -- FSM Control
              integration_ctrl_fsm_int <= STATE_CLEAN;
            end if;

            -- Data Outputs
            data_out <= data_out_scalar_float_adder;

            -- Control Outputs
            data_out_enable <= '1';
          else
            -- Control Internal
            start_scalar_float_adder <= '0';
          end if;

        when others =>

          -- FSM Control
          integration_ctrl_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

  -- SCALAR ADDER
  scalar_float_adder : accelerator_scalar_float_adder
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_scalar_float_adder,
      ready => ready_scalar_float_adder,

      OPERATION => operation_scalar_float_adder,

      -- DATA
      DATA_A_IN => data_a_in_scalar_float_adder,
      DATA_B_IN => data_b_in_scalar_float_adder,

      data_out     => data_out_scalar_float_adder,
      OVERFLOW_OUT => overflow_out_scalar_float_adder
    );

  -- SCALAR MULTIPLIER
  scalar_float_multiplier : accelerator_scalar_float_multiplier
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_scalar_float_multiplier,
      ready => ready_scalar_float_multiplier,

      -- DATA
      DATA_A_IN => data_a_in_scalar_float_multiplier,
      DATA_B_IN => data_b_in_scalar_float_multiplier,

      data_out     => data_out_scalar_float_multiplier,
      OVERFLOW_OUT => overflow_out_scalar_float_multiplier
    );

end architecture accelerator_vector_integration_architecture;
