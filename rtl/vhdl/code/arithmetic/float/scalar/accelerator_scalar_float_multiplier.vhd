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

entity accelerator_scalar_float_multiplier is
  generic (
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
    );
  port(
    -- GLOBAL
    CLK : in std_logic;
    RST : in std_logic;

    -- CONTROL
    START : in  std_logic;
    READY : out std_logic;

    -- DATA
    DATA_A_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    DATA_B_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    DATA_OUT     : out std_logic_vector(DATA_SIZE-1 downto 0);
    OVERFLOW_OUT : out std_logic
    );
end accelerator_scalar_float_multiplier;

architecture accelerator_scalar_float_multiplier_architecture of accelerator_scalar_float_multiplier is


  subtype field_t is unsigned(10 downto 0);
  function effective(e : field_t) return natural is
  begin
    if e = 0 then return 1; end if;
    return to_integer(e);
  end function;

  function implicit_bit(e : field_t) return std_logic is
  begin
    if e = 0 then return '0'; end if;
    return '1';
  end function;

  -- Seven radix-256 partial products, rounded once after normalization.
  type state_t is (idle, classify, normalize, digit, accumulate, scale, subnormal, pack, write_result, finish);
  signal state : state_t;
  signal result_q : unsigned(62 downto 0);
  signal a, b : unsigned(62 downto 0);
  signal negative : std_logic;
  signal exponent : integer range -8192 to 8191;
  signal mantissa : unsigned(52 downto 0);
  signal digits : unsigned(55 downto 0);
  signal partial : unsigned(60 downto 0);
  signal product : unsigned(108 downto 0);
  signal count : natural range 0 to 7;
begin
  process(CLK, RST)
    variable ea, eb, field : field_t;
    variable rounded : unsigned(62 downto 0);
  begin
    if RST = '0' then
      state <= idle;
      READY <= '0';
      DATA_OUT <= (others => '0');
      OVERFLOW_OUT <= '0';
    elsif rising_edge(CLK) then
      READY <= '0';
      case state is
        when idle =>
          if START = '1' then
            a <= unsigned(DATA_A_IN(62 downto 0));
            b <= unsigned(DATA_B_IN(62 downto 0));
            negative <= DATA_A_IN(63) xor DATA_B_IN(63);
            OVERFLOW_OUT <= '0';
            state <= classify;
          end if;
        when classify =>
          ea := a(62 downto 52);
          eb := b(62 downto 52);
          if (ea = 2047 and (a(51 downto 0) /= 0 or b = 0)) or
             (eb = 2047 and (b(51 downto 0) /= 0 or a = 0)) then
            DATA_OUT <= x"7FF8000000000000";
            state <= finish;
          elsif ea = 2047 or eb = 2047 then
            DATA_OUT <= negative & "11111111111" & x"0000000000000";
            state <= finish;
          elsif a = 0 or b = 0 then
            DATA_OUT <= (63 => negative, others => '0');
            state <= finish;
          else
            exponent <= effective(ea) + effective(eb) - 1023;
            mantissa <= implicit_bit(ea) & a(51 downto 0);
            digits <= "000" & implicit_bit(eb) & b(51 downto 0);
            count <= 0;
            product <= (others => '0');
            state <= normalize;
          end if;
        when normalize =>
          if mantissa(52) = '0' then
            mantissa <= shift_left(mantissa, 1);
            exponent <= exponent - 1;
          elsif digits(52) = '0' then
            digits <= shift_left(digits, 1);
            exponent <= exponent - 1;
          else
            state <= digit;
          end if;
        when digit =>
          partial <= mantissa * digits(7 downto 0);
          digits <= shift_right(digits, 8);
          state <= accumulate;
        when accumulate =>
          product <= (partial + product(108 downto 56)) & product(55 downto 8);
          count <= count + 1;
          if count = 6 then state <= scale; else state <= digit; end if;
        when scale =>
          if product(105) = '1' then
            product <= '0' & product(108 downto 2) & (or product(1 downto 0));
            exponent <= exponent + 1;
          end if;
          state <= subnormal;
        when subnormal =>
          if exponent < -52 then
            DATA_OUT <= (63 => negative, others => '0');
            state <= finish;
          elsif exponent < 1 then
            product <= '0' & product(108 downto 2) & (or product(1 downto 0));
            exponent <= exponent + 1;
          else
            state <= pack;
          end if;
        when pack =>
          field := to_unsigned(exponent mod 2048, 11);
          if product(104) = '0' then field := (others => '0'); end if;
          rounded := field & product(103 downto 52);
          if product(51) = '1' and (product(52) = '1' or product(50 downto 0) /= 0) then
            rounded := rounded + 1;
          end if;
          result_q <= rounded;
          state <= write_result;
        when write_result =>
          if exponent >= 2047 or result_q(62 downto 52) = 2047 then
            DATA_OUT <= negative & "11111111111" & x"0000000000000";
            OVERFLOW_OUT <= '1';
          else
            DATA_OUT <= negative & std_logic_vector(result_q);
          end if;
          state <= finish;

        when finish =>
          READY <= '1';
          state <= idle;
      end case;
    end if;
  end process;
end architecture;
