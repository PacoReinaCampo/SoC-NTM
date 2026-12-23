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

-- Control the scalar integer subtractor operation through the START and READY handshake.

entity accelerator_scalar_integer_subtractor is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the scalar integer subtractor.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the scalar integer subtractor.
    start : in    std_logic;
    ready : out   std_logic;

    -- Operation selector for the scalar integer subtractor.
    operation : in    std_logic;

    -- DATA
    -- Input operands for the scalar integer subtractor.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result and status from the scalar integer subtractor.
    data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    overflow_out : out   std_logic
  );
end entity accelerator_scalar_integer_subtractor;

-- Internal datapath and control for the scalar integer subtractor.

architecture accelerator_scalar_integer_subtractor_architecture of accelerator_scalar_integer_subtractor is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Legal phases of the adder control sequence.

  type adder_ctrl_fsm_t is (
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
  signal adder_ctrl_fsm_int : adder_ctrl_fsm_t;

  -- Data Internal
  signal adder_int : std_logic_vector(DATA_SIZE downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- DATA_OUT = DATA_A_IN ± DATA_B_IN

  -- CONTROL
  -- Sequence the scalar integer subtractor operations.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      data_out     <= ZERO_SDATA;
      overflow_out <= '0';

      -- Control Outputs
      ready <= '0';

      -- Assignations
      adder_int <= std_logic_vector(to_signed(0, DATA_SIZE + 1));
    elsif (rising_edge(clk)) then

      case adder_ctrl_fsm_int is

        when STATE_STARTER => -- STEP 0

          -- Control Outputs
          ready <= '0';

          if (start = '1') then
            -- Assignations
            if (operation = '1') then
              adder_int <= std_logic_vector('0' & signed(data_a_in) - ('0' & signed(data_b_in)));
            else
              adder_int <= std_logic_vector('0' & signed(data_a_in) + ('0' & signed(data_b_in)));
            end if;

            -- FSM Control
            adder_ctrl_fsm_int <= STATE_ENDER;
          end if;

        when STATE_ENDER => -- STEP 1

          -- Data Outputs
          data_out     <= adder_int(DATA_SIZE - 1 downto 0);
          overflow_out <= adder_int(DATA_SIZE);

          -- Control Outputs
          ready <= '1';

          -- FSM Control
          adder_ctrl_fsm_int <= STATE_STARTER;

        when others =>

          -- FSM Control
          adder_ctrl_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture accelerator_scalar_integer_subtractor_architecture;
