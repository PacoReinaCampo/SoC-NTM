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

-- Control the scalar fixed divider operation through the START and READY handshake.

entity accelerator_scalar_fixed_divider is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the scalar fixed divider.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the scalar fixed divider.
    start : in    std_logic;
    ready : out   std_logic;

    -- DATA
    -- Input operands for the scalar fixed divider.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result and status from the scalar fixed divider.
    data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    overflow_out : out   std_logic
  );
end entity accelerator_scalar_fixed_divider;

-- Internal datapath and control for the scalar fixed divider.

architecture accelerator_scalar_fixed_divider_architecture of accelerator_scalar_fixed_divider is

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- Reference values for mantissa size.
  constant MANTISSA_SIZE : integer := 52;
  constant EXPONENT_SIZE : integer := 11;

  -- Reference values for zero mantissa.
  constant ZERO_MANTISSA : std_logic_vector(MANTISSA_SIZE + 1 downto 0) := std_logic_vector(to_unsigned(0, MANTISSA_SIZE + 2));
  constant ONE_MANTISSA  : std_logic_vector(MANTISSA_SIZE + 1 downto 0) := std_logic_vector(to_unsigned(1, MANTISSA_SIZE + 2));

  -- Reference values for zero exponent.
  constant ZERO_EXPONENT : std_logic_vector(EXPONENT_SIZE + 1 downto 0) := std_logic_vector(to_unsigned(0, EXPONENT_SIZE + 2));
  constant ONE_EXPONENT  : std_logic_vector(EXPONENT_SIZE + 1 downto 0) := std_logic_vector(to_unsigned(1, EXPONENT_SIZE + 2));

  -- Reference values for mantissa full.
  constant MANTISSA_FULL  : std_logic_vector(MANTISSA_SIZE downto 0) := (others => '1');
  constant MANTISSA_EMPTY : std_logic_vector(MANTISSA_SIZE downto 0) := (others => '0');

  -- Reference values for exponent full.
  constant EXPONENT_FULL  : std_logic_vector(EXPONENT_SIZE - 1 downto 0) := (others => '1');
  constant EXPONENT_EMPTY : std_logic_vector(EXPONENT_SIZE - 1 downto 0) := (others => '0');

  -- Reference value for limit mantissa.
  constant LIMIT_MANTISSA : std_logic_vector(MANTISSA_SIZE downto 0) := "10000000000000000000000000000000000000000000000000000";

  -- Reference value for bias exponent.
  constant BIAS_EXPONENT : std_logic_vector(EXPONENT_SIZE + 1 downto 0) := "0001111111111";

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Legal phases of the divider control sequence.

  type divider_ctrl_fsm_t is (
    STATE_STARTER,
    STATE_OPERATION,
    STATE_NORMALIZATION,
    STATE_ROUND,
    STATE_ENDER
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal divider_ctrl_fsm_int : divider_ctrl_fsm_t;

  -- Data Internal
  signal data_a_in_mantissa_int : std_logic_vector(MANTISSA_SIZE downto 0);
  signal data_b_in_mantissa_int : std_logic_vector(MANTISSA_SIZE downto 0);

  -- Input operands for the exponent internal.
  signal data_a_in_exponent_int : std_logic_vector(EXPONENT_SIZE - 1 downto 0);
  signal data_b_in_exponent_int : std_logic_vector(EXPONENT_SIZE - 1 downto 0);

  -- Input operands for the sign internal.
  signal data_a_in_sign_int : std_logic;
  signal data_b_in_sign_int : std_logic;

  -- Result from the mantissa internal.
  signal data_out_mantissa_int : std_logic_vector(MANTISSA_SIZE downto 0);

  -- Result from the exponent internal.
  signal data_out_exponent_int : std_logic_vector(EXPONENT_SIZE - 1 downto 0);

  -- Result from the sign internal.
  signal data_out_sign_int : std_logic;

  -- Local storage for data mantissa internal.
  signal data_mantissa_int : std_logic_vector(MANTISSA_SIZE + 1 downto 0);

  -- Working values for data exponent internal.
  signal data_exponent_int : std_logic_vector(EXPONENT_SIZE + 1 downto 0);
  signal data_quotient_int : std_logic_vector(MANTISSA_SIZE + 1 downto 0);

  -- Local storage for data sign internal.
  signal data_sign_int : std_logic;

  -- Control Internal
  signal index_loop : integer;

begin

  -- Data Internal
  data_a_in_mantissa_int <= '1' & data_a_in(MANTISSA_SIZE - 1 downto 0);
  data_b_in_mantissa_int <= '1' & data_b_in(MANTISSA_SIZE - 1 downto 0);

  data_a_in_exponent_int <= data_a_in(DATA_SIZE - 2 downto MANTISSA_SIZE);
  data_b_in_exponent_int <= data_b_in(DATA_SIZE - 2 downto MANTISSA_SIZE);

  data_a_in_sign_int <= data_a_in(DATA_SIZE - 1);
  data_b_in_sign_int <= data_b_in(DATA_SIZE - 1);

  -- Sequence the scalar fixed divider operations.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      overflow_out <= '0';

      -- Control Outputs
      ready <= '0';

      -- Data Internal
      data_out_mantissa_int <= MANTISSA_EMPTY;

      data_out_exponent_int <= EXPONENT_EMPTY;

      data_out_sign_int <= '0';

      data_mantissa_int <= ZERO_MANTISSA;
      data_quotient_int <= ZERO_MANTISSA;

      data_exponent_int <= ZERO_EXPONENT;

      data_sign_int <= '0';
    elsif rising_edge(clk) then

      case divider_ctrl_fsm_int is

        when STATE_STARTER =>

          -- Control Outputs
          ready <= '0';

          if (start = '1') then
            -- Data Internal
            data_mantissa_int <= '0' & data_a_in_mantissa_int;
            data_quotient_int <= ZERO_MANTISSA;

            data_exponent_int <= std_logic_vector(("00" & unsigned(data_a_in_exponent_int)) - ("00" & unsigned(data_b_in_exponent_int)) + unsigned(BIAS_EXPONENT));

            data_sign_int <= data_a_in_sign_int xor data_b_in_sign_int;

            -- Control Internal
            index_loop <= MANTISSA_SIZE + 1;

            -- FSM Control
            divider_ctrl_fsm_int <= STATE_OPERATION;
          end if;

        when STATE_OPERATION =>

          if (unsigned(data_b_in_mantissa_int) = unsigned(LIMIT_MANTISSA) and unsigned(data_b_in_exponent_int) = unsigned(EXPONENT_EMPTY)) then
            -- Data Outputs
            overflow_out <= '1';

            -- Control Outputs
            ready <= '1';

            -- Data Internal
            data_out_mantissa_int <= MANTISSA_EMPTY;
            data_out_exponent_int <= EXPONENT_FULL;
            data_out_sign_int     <= data_sign_int;

            -- FSM Control
            divider_ctrl_fsm_int <= STATE_STARTER;
          elsif (
                 data_exponent_int(EXPONENT_SIZE + 1) = '1' or
                 unsigned(data_exponent_int(EXPONENT_SIZE - 1 downto 0)) = unsigned(EXPONENT_EMPTY) or
                 (unsigned(data_a_in_exponent_int) = unsigned(EXPONENT_EMPTY) and unsigned(data_a_in_mantissa_int) = unsigned(MANTISSA_EMPTY)) or
                 (unsigned(data_b_in_exponent_int) = unsigned(EXPONENT_FULL) and unsigned(data_b_in_mantissa_int) = unsigned(MANTISSA_EMPTY))) then
            -- Control Outputs
            ready <= '1';

            -- Data Internal
            data_out_mantissa_int <= MANTISSA_EMPTY;
            data_out_exponent_int <= EXPONENT_EMPTY;
            data_out_sign_int     <= data_sign_int;

            -- FSM Control
            divider_ctrl_fsm_int <= STATE_STARTER;
          else
            -- Data Internal
            data_mantissa_int <= std_logic_vector(unsigned(data_mantissa_int) - ('1' & unsigned(data_b_in_mantissa_int)));

            -- FSM Control
            divider_ctrl_fsm_int <= STATE_NORMALIZATION;
          end if;

        when STATE_NORMALIZATION =>

          -- Data Internal
          if (data_mantissa_int(MANTISSA_SIZE + 1) = '1') then
            data_quotient_int(0) <= '1';
          else
            data_mantissa_int    <= std_logic_vector(unsigned(data_mantissa_int) + ('0' & unsigned(data_b_in_mantissa_int)));
            data_quotient_int(0) <= '0';
          end if;

          -- FSM Control
          divider_ctrl_fsm_int <= STATE_ROUND;

        when STATE_ROUND =>

          if (index_loop = 0) then
            -- Data Internal
            if (data_quotient_int(MANTISSA_SIZE + 1) = '0') then
              data_exponent_int <= std_logic_vector(unsigned(data_exponent_int) - unsigned(ONE_EXPONENT));
              data_quotient_int <= data_quotient_int(MANTISSA_SIZE downto 0) & '0';
            end if;

            -- FSM Control
            divider_ctrl_fsm_int <= STATE_ENDER;
          else
            -- Data Internal
            data_mantissa_int <= data_mantissa_int(MANTISSA_SIZE downto 0) & data_quotient_int(MANTISSA_SIZE + 1);
            data_quotient_int <= data_quotient_int(MANTISSA_SIZE downto 0) & '0';

            -- Control Internal
            index_loop <= index_loop - 1;

            -- FSM Control
            divider_ctrl_fsm_int <= STATE_OPERATION;
          end if;

        when STATE_ENDER =>

          -- Data Internal
          if (unsigned(data_exponent_int) = unsigned(ZERO_EXPONENT)) then
            -- Underflow
            data_out_mantissa_int <= MANTISSA_EMPTY;
            data_out_exponent_int <= EXPONENT_EMPTY;
            data_out_sign_int     <= data_sign_int;
          elsif (data_exponent_int(EXPONENT_SIZE + 1 downto EXPONENT_SIZE) = "01") then
            -- Overflow
            data_out_mantissa_int <= MANTISSA_EMPTY;
            data_out_exponent_int <= EXPONENT_FULL;
            data_out_sign_int     <= data_sign_int;
          else
            -- Normal
            data_out_mantissa_int <= data_quotient_int(MANTISSA_SIZE + 1 downto 1);
            data_out_exponent_int <= data_exponent_int(EXPONENT_SIZE - 1 downto 0);
            data_out_sign_int     <= data_sign_int;
          end if;

          -- Control Outputs
          ready <= '1';

          -- FSM Control
          divider_ctrl_fsm_int <= STATE_STARTER;

        when others =>

          -- FSM Control
          divider_ctrl_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

  -- Data Outputs
  data_out <= data_out_sign_int & data_out_exponent_int & data_out_mantissa_int(MANTISSA_SIZE - 1 downto 0);

end architecture accelerator_scalar_fixed_divider_architecture;
