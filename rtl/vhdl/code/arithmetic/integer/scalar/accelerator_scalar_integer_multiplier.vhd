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

-- Control the scalar integer multiplier operation through the START and READY handshake.

entity accelerator_scalar_integer_multiplier is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the scalar integer multiplier.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the scalar integer multiplier.
    start : in    std_logic;
    ready : out   std_logic;

    -- DATA
    -- Input operands for the scalar integer multiplier.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result and status from the scalar integer multiplier.
    data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    overflow_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_scalar_integer_multiplier;

-- Internal datapath and control for the scalar integer multiplier.

architecture accelerator_scalar_integer_multiplier_architecture of accelerator_scalar_integer_multiplier is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Legal phases of the multiplier control sequence.

  type multiplier_ctrl_fsm_t is (
    STATE_STARTER, -- STEP 0
    STATE_ENDER    -- STEP 1
  );

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal multiplier_ctrl_fsm_int : multiplier_ctrl_fsm_t;

  -- Data Internal
  signal multiplier_int : std_logic_vector(2 * DATA_SIZE - 1 downto 0);

  -- Control Internal
  signal index_loop : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- DATA_OUT = DATA_A_IN · DATA_B_IN

  -- CONTROL
  -- Sequence the scalar integer multiplier operations.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      data_out     <= ZERO_SDATA;
      overflow_out <= ZERO_SDATA;

      -- Control Outputs
      ready <= '0';

      -- Data Internal
      multiplier_int <= std_logic_vector(to_signed(0, 2 * DATA_SIZE));

      -- Control Internal
      index_loop <= ZERO_SDATA;
    elsif (rising_edge(clk)) then

      case multiplier_ctrl_fsm_int is

        when STATE_STARTER => -- STEP 0

          -- Control Outputs
          ready <= '0';

          if (start = '1') then
            -- Data Internal
            multiplier_int <= std_logic_vector(to_signed(0, 2 * DATA_SIZE));

            -- Control Internal
            index_loop <= ZERO_SDATA;

            -- FSM Control
            multiplier_ctrl_fsm_int <= STATE_ENDER;
          end if;

        when STATE_ENDER => -- STEP 1

          if (data_b_in(DATA_SIZE - 1) = '1') then
            if (signed(index_loop) = signed(data_b_in)) then
              -- Data Outputs
              data_out     <= multiplier_int(DATA_SIZE - 1 downto 0);
              overflow_out <= multiplier_int(2 * DATA_SIZE - 1 downto DATA_SIZE);

              -- Control Outputs
              ready <= '1';

              -- FSM Control
              multiplier_ctrl_fsm_int <= STATE_STARTER;
            else
              -- Data Internal
              multiplier_int <= std_logic_vector(signed(multiplier_int) - (signed(ZERO_SDATA) & signed(data_a_in)));

              -- Control Internal
              index_loop <= std_logic_vector(signed(index_loop) - signed(ONE_SDATA));
            end if;
          elsif (data_b_in(DATA_SIZE - 1) = '0') then
            if (signed(index_loop) = signed(data_b_in)) then
              -- Data Outputs
              data_out     <= multiplier_int(DATA_SIZE - 1 downto 0);
              overflow_out <= multiplier_int(2 * DATA_SIZE - 1 downto DATA_SIZE);

              -- Control Outputs
              ready <= '1';

              -- FSM Control
              multiplier_ctrl_fsm_int <= STATE_STARTER;
            else
              -- Data Internal
              multiplier_int <= std_logic_vector(signed(multiplier_int) + (signed(ZERO_SDATA) & signed(data_a_in)));

              -- Control Internal
              index_loop <= std_logic_vector(signed(index_loop) + signed(ONE_SDATA));
            end if;
          end if;

        when others =>

          -- FSM Control
          multiplier_ctrl_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture accelerator_scalar_integer_multiplier_architecture;
