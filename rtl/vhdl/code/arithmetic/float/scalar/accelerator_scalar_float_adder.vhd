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

entity accelerator_scalar_float_adder is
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

    OPERATION : in std_logic;

    -- DATA
    DATA_A_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    DATA_B_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    DATA_OUT     : out std_logic_vector(DATA_SIZE-1 downto 0);
    OVERFLOW_OUT : out std_logic
    );
end accelerator_scalar_float_adder;

architecture accelerator_scalar_float_adder_architecture of accelerator_scalar_float_adder is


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

  -- Binary64 add/subtract with guard, round and sticky bits.
  type state_t is (idle, order_mag, align_exp, combine, normalize, pack, write_result, finish);
  signal state : state_t;
  signal result_q : unsigned(62 downto 0);
  signal a, b : unsigned(63 downto 0);
  signal large_sig, small_sig, magnitude : unsigned(56 downto 0);
  signal exponent, distance_q : natural range 0 to 4095;
  signal negative, subtract : std_logic;
begin
  process(CLK, RST)
    variable ea, eb, field : field_t;
    variable ma, mb : unsigned(56 downto 0);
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
            a <= unsigned(DATA_A_IN);
            b <= unsigned((DATA_B_IN(63) xor OPERATION) & DATA_B_IN(62 downto 0));
            OVERFLOW_OUT <= '0';
            state <= order_mag;
          end if;
        when order_mag =>
          ea := a(62 downto 52);
          eb := b(62 downto 52);
          ma := '0' & implicit_bit(ea) & a(51 downto 0) & "000";
          mb := '0' & implicit_bit(eb) & b(51 downto 0) & "000";
          subtract <= a(63) xor b(63);
          if ea = 2047 or eb = 2047 then
            if (ea = 2047 and a(51 downto 0) /= 0) or (eb = 2047 and b(51 downto 0) /= 0) or
               (ea = 2047 and eb = 2047 and a(63) /= b(63)) then
              DATA_OUT <= x"7FF8000000000000";
            elsif ea = 2047 then
              DATA_OUT <= std_logic_vector(a);
            else
              DATA_OUT <= std_logic_vector(b);
            end if;
            state <= finish;
          else
            if a(62 downto 0) >= b(62 downto 0) then
              large_sig <= ma;
              small_sig <= mb;
              negative <= a(63);
              exponent <= effective(ea);
              distance_q <= effective(ea) - effective(eb);
            else
              large_sig <= mb;
              small_sig <= ma;
              negative <= b(63);
              exponent <= effective(eb);
              distance_q <= effective(eb) - effective(ea);
            end if;
            state <= align_exp;
          end if;
        when align_exp =>
          if distance_q = 0 or small_sig = 0 then
            state <= combine;
          elsif distance_q >= 56 then
            small_sig <= to_unsigned(1, 57);
            state <= combine;
          elsif distance_q >= 8 then
            small_sig <= x"00" & small_sig(56 downto 9) & (or small_sig(8 downto 0));
            distance_q <= distance_q - 8;
          else
            small_sig <= '0' & small_sig(56 downto 2) & (or small_sig(1 downto 0));
            distance_q <= distance_q - 1;
          end if;
        when combine =>
          if subtract = '1' then
            magnitude <= large_sig - small_sig;
          else
            magnitude <= large_sig + small_sig;
          end if;
          state <= normalize;
        when normalize =>
          if magnitude = 0 then
            DATA_OUT <= (63 => negative and not subtract, others => '0');
            state <= finish;
          elsif magnitude(56) = '1' then
            magnitude <= '0' & magnitude(56 downto 2) & (or magnitude(1 downto 0));
            exponent <= exponent + 1;
            state <= pack;
          elsif magnitude(55) = '0' and exponent > 1 then
            magnitude <= shift_left(magnitude, 1);
            exponent <= exponent - 1;
          else
            state <= pack;
          end if;
        when pack =>
          field := to_unsigned(exponent mod 2048, 11);
          if magnitude(55) = '0' then field := (others => '0'); end if;
          rounded := field & magnitude(54 downto 3);
          if magnitude(2) = '1' and (magnitude(3) = '1' or magnitude(1 downto 0) /= 0) then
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
