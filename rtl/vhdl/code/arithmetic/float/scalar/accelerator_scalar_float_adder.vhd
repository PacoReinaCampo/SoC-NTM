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

-- Control the scalar float adder operation through the START and READY handshake.

entity accelerator_scalar_float_adder is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the scalar float adder.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the scalar float adder.
    start : in    std_logic;
    ready : out   std_logic;

    -- Operation selector for the scalar float adder.
    operation : in    std_logic;

    -- DATA
    -- Input operands for the scalar float adder.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result and status from the scalar float adder.
    data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    overflow_out : out   std_logic
  );
end entity accelerator_scalar_float_adder;

-- Internal datapath and control for the scalar float adder.

architecture accelerator_scalar_float_adder_architecture of accelerator_scalar_float_adder is

  -- Unsigned exponent field of a binary64 operand.

  subtype field_t is unsigned(10 downto 0);

  -- Binary64 add/subtract with guard, round and sticky bits.

  type state_t is (STATE_IDLE, STATE_ORDER_MAG, STATE_ALIGN_EXP, STATE_COMBINE, STATE_NORMALIZE, STATE_PACK, STATE_WRITE_RESULT, STATE_FINISH);

  -- Current control phase and working data.
  signal state      : state_t;
  signal result_q   : unsigned(62 downto 0);
  signal a          : unsigned(63 downto 0);
  signal b          : unsigned(63 downto 0);
  signal large_sig  : unsigned(56 downto 0);
  signal small_sig  : unsigned(56 downto 0);
  signal magnitude  : unsigned(56 downto 0);
  signal exponent   : natural range 0 to 4095;
  signal distance_q : natural range 0 to 4095;
  signal negative   : std_logic;
  signal subtract   : std_logic;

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

  -- Sequence the scalar float adder operations.
  p_control : process (clk, rst)

    -- Working values for ea.
    variable ea      : field_t;
    variable eb      : field_t;
    variable field   : field_t;
    variable ma      : unsigned(56 downto 0);
    variable mb      : unsigned(56 downto 0);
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
            a            <= unsigned(data_a_in);
            b            <= unsigned((data_b_in(63) xor operation) & data_b_in(62 downto 0));
            overflow_out <= '0';
            state        <= STATE_ORDER_MAG;
          end if;

        when STATE_ORDER_MAG =>

          ea       := a(62 downto 52);
          eb       := b(62 downto 52);
          ma       := '0' & implicit_bit(ea) & a(51 downto 0) & "000";
          mb       := '0' & implicit_bit(eb) & b(51 downto 0) & "000";
          subtract <= a(63) xor b(63);
          if ea = 2047 or eb = 2047 then
            if (ea = 2047 and a(51 downto 0) /= 0) or (eb = 2047 and b(51 downto 0) /= 0) or
               (ea = 2047 and eb = 2047 and a(63) /= b(63)) then
              data_out <= x"7FF8000000000000";
            elsif ea = 2047 then
              data_out <= std_logic_vector(a);
            else
              data_out <= std_logic_vector(b);
            end if;
            state <= STATE_FINISH;
          else
            if a(62 downto 0) >= b(62 downto 0) then
              large_sig  <= ma;
              small_sig  <= mb;
              negative   <= a(63);
              exponent   <= effective(ea);
              distance_q <= effective(ea) - effective(eb);
            else
              large_sig  <= mb;
              small_sig  <= ma;
              negative   <= b(63);
              exponent   <= effective(eb);
              distance_q <= effective(eb) - effective(ea);
            end if;
            state <= STATE_ALIGN_EXP;
          end if;

        when STATE_ALIGN_EXP =>

          if distance_q = 0 or small_sig = 0 then
            state <= STATE_COMBINE;
          elsif distance_q >= 56 then
            small_sig <= to_unsigned(1, 57);
            state     <= STATE_COMBINE;
          elsif distance_q >= 8 then
            small_sig  <= x"00" & small_sig(56 downto 9) & (or small_sig(8 downto 0));
            distance_q <= distance_q - 8;
          else
            small_sig  <= '0' & small_sig(56 downto 2) & (or small_sig(1 downto 0));
            distance_q <= distance_q - 1;
          end if;

        when STATE_COMBINE =>

          if subtract = '1' then
            magnitude <= large_sig - small_sig;
          else
            magnitude <= large_sig + small_sig;
          end if;
          state <= STATE_NORMALIZE;

        when STATE_NORMALIZE =>

          if magnitude = 0 then
            data_out <= (63 => negative and not subtract, others => '0');
            state    <= STATE_FINISH;
          elsif magnitude(56) = '1' then
            magnitude <= '0' & magnitude(56 downto 2) & (or magnitude(1 downto 0));
            exponent  <= exponent + 1;
            state     <= STATE_PACK;
          elsif magnitude(55) = '0' and exponent > 1 then
            magnitude <= shift_left(magnitude, 1);
            exponent  <= exponent - 1;
          else
            state <= STATE_PACK;
          end if;

        when STATE_PACK =>

          field := to_unsigned(exponent mod 2048, 11);
          if magnitude(55) = '0' then field := (others => '0'); end if;
          rounded                           := field & magnitude(54 downto 3);
          if magnitude(2) = '1' and (magnitude(3) = '1' or magnitude(1 downto 0) /= 0) then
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

end architecture accelerator_scalar_float_adder_architecture;
