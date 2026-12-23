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

-- Control the scalar float multiplier operation through the START and READY handshake.

entity accelerator_scalar_float_multiplier is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the scalar float multiplier.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the scalar float multiplier.
    start : in    std_logic;
    ready : out   std_logic;

    -- DATA
    -- Input operands for the scalar float multiplier.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result and status from the scalar float multiplier.
    data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    overflow_out : out   std_logic
  );
end entity accelerator_scalar_float_multiplier;

-- Internal datapath and control for the scalar float multiplier.

architecture accelerator_scalar_float_multiplier_architecture of accelerator_scalar_float_multiplier is

  -- Unsigned exponent field of a binary64 operand.

  subtype field_t is unsigned(10 downto 0);

  -- Seven radix-256 partial products, rounded once after normalization.

  type state_t is (STATE_IDLE, STATE_CLASSIFY, STATE_NORMALIZE, STATE_DIGIT, STATE_ACCUMULATE, STATE_SCALE, STATE_SUBNORMAL, STATE_PACK, STATE_WRITE_RESULT, STATE_FINISH);

  -- Current control phase and working data.
  signal state    : state_t;
  signal result_q : unsigned(62 downto 0);
  signal a        : unsigned(62 downto 0);
  signal b        : unsigned(62 downto 0);
  signal negative : std_logic;
  signal exponent : integer range -8192 to 8191;
  signal mantissa : unsigned(52 downto 0);
  signal digits   : unsigned(55 downto 0);
  signal partial  : unsigned(60 downto 0);
  signal product  : unsigned(108 downto 0);
  signal count    : natural range 0 to 7;

  -- Decode the exponent, mapping zero to the first exponent bin.

  function effective (
    -- Encoded exponent field.
    e : field_t
  ) return natural is
  begin

    if e = 0 then return 1; end if;

    return to_integer(e);

  end function;

  -- Return the implicit leading bit for the encoded exponent.

  function implicit_bit (
    -- Encoded exponent field.
    e : field_t
  ) return std_logic is
  begin

    if e = 0 then return '0'; end if;

    return '1';

  end function;

begin

  -- Sequence the scalar float multiplier operations.
  p_control : process (clk, rst)

    -- Working values for ea.
    variable ea      : field_t;
    variable eb      : field_t;
    variable field   : field_t;
    variable rounded : unsigned(62 downto 0);

  begin

    if rst = '0' then
      state        <= STATE_IDLE;
      ready        <= '0';
      data_out     <= (others => '0');
      overflow_out <= '0';
    elsif rising_edge(clk) then
      ready <= '0';

      case state is

        when STATE_IDLE =>

          if start = '1' then
            a            <= unsigned(data_a_in(62 downto 0));
            b            <= unsigned(data_b_in(62 downto 0));
            negative     <= data_a_in(63) xor data_b_in(63);
            overflow_out <= '0';
            state        <= STATE_CLASSIFY;
          end if;

        when STATE_CLASSIFY =>

          ea := a(62 downto 52);
          eb := b(62 downto 52);
          if (ea = 2047 and (a(51 downto 0) /= 0 or b = 0)) or
             (eb = 2047 and (b(51 downto 0) /= 0 or a = 0)) then
            data_out <= x"7FF8000000000000";
            state    <= STATE_FINISH;
          elsif ea = 2047 or eb = 2047 then
            data_out <= negative & "11111111111" & x"0000000000000";
            state    <= STATE_FINISH;
          elsif a = 0 or b = 0 then
            data_out <= (63 => negative, others => '0');
            state    <= STATE_FINISH;
          else
            exponent <= effective(ea) + effective(eb) - 1023;
            mantissa <= implicit_bit(ea) & a(51 downto 0);
            digits   <= "000" & implicit_bit(eb) & b(51 downto 0);
            count    <= 0;
            product  <= (others => '0');
            state    <= STATE_NORMALIZE;
          end if;

        when STATE_NORMALIZE =>

          if mantissa(52) = '0' then
            mantissa <= shift_left(mantissa, 1);
            exponent <= exponent - 1;
          elsif digits(52) = '0' then
            digits   <= shift_left(digits, 1);
            exponent <= exponent - 1;
          else
            state <= STATE_DIGIT;
          end if;

        when STATE_DIGIT =>

          partial <= mantissa * digits(7 downto 0);
          digits  <= shift_right(digits, 8);
          state   <= STATE_ACCUMULATE;

        when STATE_ACCUMULATE =>

          product <= (partial + product(108 downto 56)) & product(55 downto 8);
          count   <= count + 1;
          if count = 6 then state <= STATE_SCALE; else state <= STATE_DIGIT; end if;

        when STATE_SCALE =>

          if product(105) = '1' then
            product  <= '0' & product(108 downto 2) & (or product(1 downto 0));
            exponent <= exponent + 1;
          end if;
          state <= STATE_SUBNORMAL;

        when STATE_SUBNORMAL =>

          if exponent < -52 then
            data_out <= (63 => negative, others => '0');
            state    <= STATE_FINISH;
          elsif exponent < 1 then
            product  <= '0' & product(108 downto 2) & (or product(1 downto 0));
            exponent <= exponent + 1;
          else
            state <= STATE_PACK;
          end if;

        when STATE_PACK =>

          field := to_unsigned(exponent mod 2048, 11);
          if product(104) = '0' then field := (others => '0'); end if;
          rounded                          := field & product(103 downto 52);
          if product(51) = '1' and (product(52) = '1' or product(50 downto 0) /= 0) then
            rounded := rounded + 1;
          end if;
          result_q <= rounded;
          state    <= STATE_WRITE_RESULT;

        when STATE_WRITE_RESULT =>

          if exponent >= 2047 or result_q(62 downto 52) = 2047 then
            data_out     <= negative & "11111111111" & x"0000000000000";
            overflow_out <= '1';
          else
            data_out <= negative & std_logic_vector(result_q);
          end if;
          state <= STATE_FINISH;

        when STATE_FINISH =>

          ready <= '1';
          state <= STATE_IDLE;

      end case;

    end if;

  end process p_control;

end architecture accelerator_scalar_float_multiplier_architecture;
