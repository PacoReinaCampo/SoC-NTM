library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Shared transactions for the procedures, types and OSVVM suites.
package ntm_accelerator_vectors is
  subtype word_t is std_logic_vector(63 downto 0);
  type request_t is record
    op : std_logic;
    a, b : word_t;
  end record;
  type sample_t is record
    result : word_t;
    flag : std_logic;
  end record;
  type vector_t is record
    request : request_t;
    expected : sample_t;
  end record;
  type vector_array_t is array (natural range <>) of vector_t;
  constant idle : request_t := ('0', (others => '0'), (others => '0'));

  procedure retire(signal clk, ready : in std_logic);
  procedure check_sample(index : natural; expected, actual : sample_t; tolerance : natural);
  procedure transact(signal clk : in std_logic; signal start : out std_logic;
                     signal ready : in std_logic; signal request : out request_t;
                     constant stimulus : request_t);
end package;

package body ntm_accelerator_vectors is
  procedure retire(signal clk, ready : in std_logic) is
  begin
    for cycle in 1 to 4 loop
      wait until falling_edge(clk);
      assert ready = '0' report "Unexpected or extended READY" severity failure;
    end loop;
  end procedure;

  procedure check_sample(index : natural; expected, actual : sample_t; tolerance : natural) is
    variable delta : unsigned(63 downto 0);
  begin
    assert not is_x(actual.result) report "Unknown data at vector " & integer'image(index) severity failure;
    if unsigned(actual.result) >= unsigned(expected.result) then
      delta := unsigned(actual.result) - unsigned(expected.result);
    else
      delta := unsigned(expected.result) - unsigned(actual.result);
    end if;
    assert actual.flag = expected.flag and delta <= tolerance
      report "Vector " & integer'image(index) & " got " & to_hstring(actual.result) & "/" &
             std_logic'image(actual.flag) & ", expected " & to_hstring(expected.result) & "/" &
             std_logic'image(expected.flag) severity failure;
  end procedure;

  procedure transact(signal clk : in std_logic; signal start : out std_logic;
                     signal ready : in std_logic; signal request : out request_t;
                     constant stimulus : request_t) is
  begin
    assert ready = '0' report "Unexpected READY before START" severity failure;
    request <= stimulus;
    start <= '1';
    wait until falling_edge(clk);
    start <= '0';
    -- Bound the multi-step LSTM test, including content addressing and sharpening.
    for cycle in 0 to 131072 loop
      assert not is_x(ready) report "Unknown READY" severity failure;
      if ready = '1' then
        return;
      end if;
      exit when cycle = 131072;
      wait until falling_edge(clk);
    end loop;
    assert false report "Timeout for " & to_hstring(stimulus.a) & "/" & to_hstring(stimulus.b) severity failure;
  end procedure;
end package body;
