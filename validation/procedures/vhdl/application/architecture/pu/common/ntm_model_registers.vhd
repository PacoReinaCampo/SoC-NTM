library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ntm_model_vectors_pkg.all;

-- Shared register transactions for the six model_pu bus interfaces.
-- Share registers declarations across the design units.
package ntm_model_registers_pkg is

  -- Build the register transactions for an inference run.

  function inference_vectors (
    -- Select the BackBone register layout.
    bb : boolean
  ) return vector_array_t;

end package ntm_model_registers_pkg;

package body ntm_model_registers_pkg is

  -- Data representation for data.

  subtype data_t is std_logic_vector(31 downto 0);

  -- Test dimensions and the expected output word.

  type config_t is record
    -- Configured dimensions for the test data.
    x          : positive;
    y          : positive;
    n          : positive;
    w          : positive;
    l          : positive;
    r          : positive;
    expected_y : word_t;
  end record;

  -- Indexed storage for config array.

  type config_array_t is array(natural range <>) of config_t;

  -- Reference value for tests.
  constant TESTS : config_array_t := ((1, 1, 1, 1, 1, 1, x"3FE0000000000000"), (2, 2, 2, 2, 2, 2, x"3FF0000000000000"), (3, 1, 2, 1, 2, 1, x"4000000000000000"), (1, 1, 4, 4, 1, 1, x"3FE0000000000000"));

  -- Each test streams a constant sample per channel.

  function sample_data (
    -- Test index and associated input selection.
    test_id : natural;
    channel : natural
  ) return word_t is
  begin

    case test_id is

      when 0 =>

        if channel = 3 or channel = 7 then
          return x"3FF0000000000000"; -- V, P
        end if;

      when 2 =>

        case channel is

          when 0 => return x"3FE0000000000000"; -- W = 0.5

          when 5 => return x"BFF8000000000000"; -- B = -1.5

          when 6 => return x"3FF0000000000000"; -- X = 1

          when 8 => return x"4000000000000000"; -- Q = 2

          when others => null;

        end case;

      when others =>

        if channel = 8 then
          return x"3FF0000000000000";
        end if;

    end case;

    return (others => '0');

  end function;

  -- Independent channel lengths for W, K, U, V, D, B, X, P and Q.

  function pending_mask (
    -- Interface values for c.
    c : config_t;
    step : natural
  ) return data_t is

    -- Indexed storage for lengths.

    type lengths_t is array(0 to 8) of positive;

    -- Reference value for lengths.
    constant LENGTHS : lengths_t := (c.x * c.l, c.r * c.l * c.w, c.l * c.l, c.l * 2 * c.w, c.r * c.l * (c.n + c.w + 3), c.l, c.x, c.r * c.y * c.w, c.y * c.l);

    -- Local storage for mask.
    variable mask : data_t := (others => '0');

  begin

    for i in LENGTHS'range loop

      if step < LENGTHS(i) then
        mask(i) := '1';
      end if;

    end loop;

    return mask;

  end function;

  -- Build the register transactions for an inference run.

  function inference_vectors (
    -- Select the BackBone register layout.
    bb : boolean
  ) return vector_array_t is

    -- Reserve for two invalid starts and four runs on the 16-bit BackBone.
    variable items : vector_array_t(0 to 2 * 4 + TESTS'length * (21 * 2 + 5) + 2 * (5 + 28 + 12 + 11) - 1);
    variable count : natural := 0;
    variable step  : natural := 0;
    variable c     : config_t;
    variable data  : word_t;
    variable mask  : data_t;

    -- Perform one transfer on the test interface.

    procedure transfer (
      -- Interface values for wr.
      wr       : std_logic;
      addr     : natural;
      value    : data_t;
      rejected : boolean := false
    ) is

      -- Local storage for v.
      variable v : vector_t := (idle, ((others => '0'), '0'));

    begin

      v.request.op := wr;
      v.request.a  := std_logic_vector(to_unsigned(addr, 64));

      if wr = '1' then
        v.request.b(31 downto 0) := value;
      else
        v.expected.result(31 downto 0) := value;
      end if;

      if rejected and not bb then
        v.expected.flag := '1';
      end if;

      items(count) := v;
      count        := count + 1;

    end procedure;

    -- Perform the access word operation.

    procedure access_word (
      -- Interface values for wr.
      wr    : std_logic;
      addr  : natural;
      value : data_t
    ) is
    begin

      if bb then
        transfer(wr, addr, x"0000" & value(15 downto 0));
        transfer(wr, addr + 2, x"0000" & value(31 downto 16));
      else
        transfer(wr, addr, value);
      end if;

    end procedure;

  begin

    -- Reject zero and oversized dimensions before the four valid runs.
    for invalid in 0 to 1 loop

      if invalid = 0 then
        access_word('1', 20, x"00000000");
      else
        access_word('1', 20, x"00111115");
      end if;

      transfer('1', 8, x"00000005", true);
      transfer('0', 12, x"00000000");

    end loop;

    for t in TESTS'range loop

      c := TESTS(t);
      access_word('1', 20, std_logic_vector(to_unsigned(
                                                        c.x + 16 * (c.y + 16 * (c.n + 16 * (c.w + 16 * (c.l + 16 * c.r)))), 32)));

      for channel in 0 to 8 loop

        data := sample_data(t, channel);
        access_word('1', 48 + 8 * channel, data(31 downto 0));
        access_word('1', 52 + 8 * channel, data(63 downto 32));

      end loop;

      transfer('1', 8, x"00000005"); -- START NTM
      step := 0;

      loop

        mask := pending_mask(c, step);
        exit when unsigned(mask) = 0;
        transfer('0', 28, mask);
        transfer('1', 24, mask);
        step := step + 1;

      end loop;

      transfer('0', 28, x"00000000");
      transfer('0', 12, x"00000005"); -- DONE and Y valid
      access_word('0', 40, c.expected_y(31 downto 0));
      access_word('0', 44, c.expected_y(63 downto 32));
      transfer('1', 8, x"00000008"); -- Acknowledge interrupt
      transfer('0', 12, x"00000000");

    end loop;

    return items(0 to count - 1);

  end function;

end package body ntm_model_registers_pkg;
