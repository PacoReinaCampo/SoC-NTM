library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ntm_accelerator_vectors_pkg.all;

-- Define the expected responses and stimulus for the pu tl tests.
package ntm_accelerator_pu_tl_data_pkg is

  -- A, B, command (start / subtract), done, result at byte offsets 0, 4, 8, 12, 16.
  -- A[35:32] overrides the full mask for PutPartial or Get. A[36] injects corruption.
  constant TOLERANCE   : natural        := 0;
  constant BUS_VECTORS : vector_array_t := ((('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000000", x"0000000000000013"), (x"0000000000000000", '0')), (('1', x"0000000000000004", x"0000000000000017"), (x"0000000000000000", '0')), (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000013", '0')), (('0', x"0000000000000004", x"0000000000000000"), (x"0000000000000017", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000002A", '0')), (('1', x"0000000000000008", x"0000000000000003"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('0', x"0000000000000020", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('1', x"0000000000000030", x"0000000000001357"), (x"0000000000000000", '0')), (('1', x"0000000000000034", x"0000000000002468"), (x"0000000000000000", '0')), (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0')), (('0', x"0000000000000034", x"0000000000000000"), (x"0000000000002468", '0')), (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000001FF", '0')), (('1', x"0000000000000018", x"00000000000001FF"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000222222", '0')), (('1', x"0000000000000018", x"0000000000000001"), (x"0000000000000000", '1')), (('0', x"0000000000000008", x"0000000000000000"), (x"0000000000000000", '1')), (('1', x"0000000000000010", x"000000000000007B"), (x"0000000000000000", '1')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('1', x"0000000000000008", x"0000000000000008"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '1')), (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '1')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000222222", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000001FF", '0')), (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '0')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000001111", '0')), (('1', x"0000000000000070", x"0000000011223344"), (x"0000000000000000", '0')), (('1', x"0000000000000074", x"0000000055667788"), (x"0000000000000000", '0')), (('1', x"0000000500000070", x"00000000DEADBEEF"), (x"0000000000000000", '0')), (('1', x"0000000000000071", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000070", x"0000000000000000"), (x"0000000011AD33EF", '0')), (('0', x"0000000000000074", x"0000000000000000"), (x"0000000055667788", '0')), (('1', x"0000001000000070", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000070", x"0000000000000000"), (x"0000000011AD33EF", '0')), (('0', x"0000000300000070", x"0000000000000000"), (x"0000000000000000", '1')), (('1', x"0000000000000078", x"0000000000000001"), (x"0000000000000000", '1')), (('0', x"0000000000000078", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0')));

  -- Run protocol checks before inference and architecture-specific transactions.
  constant VECTORS : vector_array_t := BUS_VECTORS & work.ntm_accelerator_pu_steps_pkg.arch_steps(false);

end package ntm_accelerator_pu_tl_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Bind the pu tl stimulus and response signals to the design under test.

entity ntm_accelerator_pu_tl_design is
  port (
    -- Clock, reset and transfer signals for the NTM accelerator PU tl design.
    clk    : in    std_logic;
    rst_n  : in    std_logic;
    start  : in    std_logic;
    op     : in    std_logic;
    a      : in    std_logic_vector(63 downto 0);
    b      : in    std_logic_vector(63 downto 0);
    ready  : out   std_logic;
    result : out   std_logic_vector(63 downto 0);
    flag   : out   std_logic
  );
end entity ntm_accelerator_pu_tl_design;

-- Simulation logic for the NTM accelerator PU tl design.

architecture sim of ntm_accelerator_pu_tl_design is

  -- Register access and protocol state.
  signal a_ready       : std_logic;
  signal d_valid       : std_logic;
  signal d_opcode      : std_logic_vector(2 downto 0);
  signal d_param       : std_logic_vector(1 downto 0);
  signal d_size        : std_logic_vector(2 downto 0);
  signal d_source      : std_logic_vector(3 downto 0);
  signal d_sink        : std_logic;
  signal d_denied      : std_logic;
  signal d_data        : std_logic_vector(31 downto 0);
  signal d_corrupt     : std_logic;
  signal irq           : std_logic;
  signal wait_irq      : std_logic;
  signal defer_status  : std_logic;
  signal issue         : std_logic;
  signal phase         : natural range 0 to 4 := 0;
  signal request_valid : std_logic;
  signal accept        : std_logic;
  signal opcode        : std_logic_vector(2 downto 0);
  signal lanes         : std_logic_vector(3 downto 0);
  signal held          : std_logic_vector(46 downto 0);
  signal response      : std_logic_vector(46 downto 0);

begin

  response      <= d_opcode & d_param & d_size & d_source & d_sink & d_denied & d_data & d_corrupt;
  lanes         <= x"F" when a(35 downto 32) = x"0" else a(35 downto 32);
  request_valid <= '1' when phase = 1 else '0';
  accept        <= '1' when phase = 3 else '0';
  opcode        <= "100" when op = '0' else "000" when lanes = x"F" else "001";

  -- Connect the design under test to the verification signals.
  u_dut : entity work.accelerator_pu_tl
    port map (
      clk       => clk,
      rst       => not rst_n,
      a_valid   => request_valid,
      a_opcode  => opcode,
      a_param   => "000",
      a_size    => "010",
      a_source  => x"3",
      a_address => a(31 downto 0),
      a_mask    => lanes,
      a_data    => b(31 downto 0),
      a_corrupt => a(36),
      a_ready   => a_ready,
      d_valid   => d_valid,
      d_opcode  => d_opcode,
      d_param   => d_param,
      d_size    => d_size,
      d_source  => d_source,
      d_sink    => d_sink,
      d_denied  => d_denied,
      d_data    => d_data,
      d_corrupt => d_corrupt,
      irq       => irq,
      d_ready   => accept
    );

  -- Defer the marked STATUS transfer until completion. The driver enforces a timeout.
  defer_status <= '1' when a(63 downto 61) = "111" and a(31 downto 0) = x"0000000C" and op = '0' else '0';
  issue        <= (start and not defer_status) or ((start or wait_irq) and defer_status and irq);

  -- Handle the check response.
  p_check_response : process (clk)
  begin

    if rising_edge(clk) then
      if rst_n = '0' or irq = '1' then
        wait_irq <= '0';
      elsif start = '1' and defer_status = '1' then
        wait_irq <= '1';
      end if;
    end if;

  end process p_check_response;

  -- Sequence the bus transaction and its response.
  p_transfer : process (clk)
  begin

    if rising_edge(clk) then
      ready <= '0';
      if rst_n = '0' then
        phase  <= 0;
        result <= (others => '0');
        flag   <= '0';
      else
        if ready = '1' and a(63) = '1' then
          -- Check irq against its expected value.
          a_aggregate_irq : assert irq = a(62) report "Unexpected aggregate IRQ" severity failure;
        elsif ready = '1' and op = '0' and a(31 downto 0) = x"0000000C" then
          -- Check irq against its expected value.
          a_completion_irq : assert irq = result(0) report "IRQ disagrees with DONE" severity failure;
        end if;
        if issue = '1' then
          phase <= 1;
        elsif phase = 1 and a_ready = '1' then
          phase <= 2;
        elsif phase = 2 and d_valid = '1' then
          held  <= response;
          phase <= 3;
        elsif phase = 3 then
          -- Check d_valid against its expected value.
          a_held_response : assert d_valid = '1' and response = held and d_param = "00" and d_sink = '0'
            report "Invalid or unstable TileLink D channel" severity failure;
          -- Check d_source against its expected value.
          a_response_fields : assert d_source = x"3" and d_opcode = ("00" & not op) and d_size = "010" and d_corrupt = (d_denied and not op)
            report "Invalid TileLink response" severity failure;
          flag   <= d_denied;
          result <= x"00000000" & d_data;
          ready  <= '1';
          phase  <= 0;
        end if;
      end if;
    end if;

  end process p_transfer;

end architecture sim;
