library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Shared transactions for the procedures, types and OSVVM suites.
-- Share vectors declarations across the design units.
package ntm_accelerator_vectors_pkg is

  -- Bit representation of one data word.

  subtype word_t is std_logic_vector(63 downto 0);

  -- Operation selector and input words for one transaction.

  type request_t is record
    -- Operation selector and operand words.
    op : std_logic;
    a  : word_t;
    b  : word_t;
  end record;

  -- Observed result and status flag.

  type sample_t is record
    -- Output word and associated status.
    result : word_t;
    flag   : std_logic;
  end record;

  -- Pair each stimulus with its expected response.

  type vector_t is record
    -- Request and expected response for one vector.
    request  : request_t;
    expected : sample_t;
  end record;

  -- Ordered test vectors for a complete run.

  type vector_array_t is array(natural range <>) of vector_t;

  -- Reference value for idle.
  constant IDLE : request_t := ('0', (others => '0'), (others => '0'));

  -- Check that READY stays low between successive requests.

  procedure retire (
    -- Clock for the NTM accelerator vectors pkg.
    signal clk   : in std_logic;
    signal ready : in std_logic
  );
  -- Require the exact status flag and bound the unsigned result difference.

  procedure check_sample (
    -- Index of the current sample.
    index     : natural;
    expected  : sample_t;
    actual    : sample_t;
    tolerance : natural
  );
  -- Pulse START for one request and sample READY at falling clock edges.

  procedure transact (
    -- Timing and transfer signals for the NTM accelerator vectors pkg.
    signal clk     : in std_logic;
    signal start   : out std_logic;
    signal ready   : in std_logic;
    signal request : out request_t;
    -- Reference value for stimulus.
    constant STIMULUS : request_t
  );

end package ntm_accelerator_vectors_pkg;

package body ntm_accelerator_vectors_pkg is

  -- Finish the current transaction before issuing the next request.

  procedure retire (
    -- Clock for the NTM accelerator vectors pkg.
    signal clk   : in std_logic;
    signal ready : in std_logic
  ) is
  begin

    for cycle in 1 to 4 loop

      wait until falling_edge(clk);
      -- Check ready against its expected value.
      a_ready_pulse : assert ready = '0' report "Unexpected or extended READY" severity failure;

    end loop;

  end procedure retire;

  -- Compare the observed result and flag with the expected sample.

  procedure check_sample (
    -- Index of the current sample.
    index     : natural;
    expected  : sample_t;
    actual    : sample_t;
    tolerance : natural
  ) is

    -- Local storage for delta.
    variable delta : unsigned(63 downto 0);

  begin

    -- Check actual result during simulation.
    a_actual_result : assert not is_x(actual.result) report "Unknown data at vector " & integer'image(index) severity failure;

    if unsigned(actual.result) >= unsigned(expected.result) then
      delta := unsigned(actual.result) - unsigned(expected.result);
    else
      delta := unsigned(expected.result) - unsigned(actual.result);
    end if;

    -- Check response match during simulation.
    a_response_match : assert actual.flag = expected.flag and delta <= tolerance
      report "Vector " & integer'image(index) & " got " & to_hstring(actual.result) & "/" &
             std_logic'image(actual.flag) & ", expected " & to_hstring(expected.result) & "/" &
             std_logic'image(expected.flag) severity failure;

  end procedure check_sample;

  -- Drive a single request and sample the response.

  procedure transact (
    -- Timing and transfer signals for the NTM accelerator vectors pkg.
    signal clk     : in std_logic;
    signal start   : out std_logic;
    signal ready   : in std_logic;
    signal request : out request_t;
    -- Reference value for stimulus.
    constant STIMULUS : request_t
  ) is
  begin

    -- Check ready against its expected value.
    a_ready_before_start : assert ready = '0' report "Unexpected READY before START" severity failure;
    request <= STIMULUS;
    start   <= '1';
    wait until falling_edge(clk);
    start   <= '0';
    -- Bound the multi-step LSTM test, including content addressing and sharpening.
    for cycle in 0 to 131072 loop

      -- Check ready known during simulation.
      a_ready_known : assert not is_x(ready) report "Unknown READY" severity failure;

      if ready = '1' then
        return;
      end if;

      exit when cycle = 131072;
      wait until falling_edge(clk);

    end loop;

    -- Check transaction timeout during simulation.
    a_transaction_timeout : assert false report "Timeout for " & to_hstring(STIMULUS.a) & "/" & to_hstring(STIMULUS.b) severity failure;

  end procedure transact;

end package body ntm_accelerator_vectors_pkg;
