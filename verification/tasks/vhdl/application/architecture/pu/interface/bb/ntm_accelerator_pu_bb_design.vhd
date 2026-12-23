library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ntm_accelerator_vectors_pkg.all;

-- Define the expected responses and stimulus for the pu bb tests.
package ntm_accelerator_pu_bb_data_pkg is

  -- A, B, command (start / subtract), done, result at byte offsets 0, 4, 8, 12, 16. BB has no error channel.
  -- A[33:32] selects the write lanes. Zero selects both bytes.
  constant TOLERANCE   : natural        := 0;
  constant BUS_VECTORS : vector_array_t := ((('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000000", x"0000000000000013"), (x"0000000000000000", '0')), (('1', x"0000000000000004", x"0000000000000017"), (x"0000000000000000", '0')), (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000013", '0')), (('0', x"0000000000000004", x"0000000000000000"), (x"0000000000000017", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000002A", '0')), (('1', x"0000000000000008", x"0000000000000003"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('0', x"0000000000000020", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('1', x"0000000000000030", x"0000000000001357"), (x"0000000000000000", '0')), (('1', x"0000000000000034", x"0000000000002468"), (x"0000000000000000", '0')), (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0')), (('0', x"0000000000000034", x"0000000000000000"), (x"0000000000002468", '0')), (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000001FF", '0')), (('1', x"0000000000000018", x"00000000000001FF"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000002222", '0')), (('1', x"0000000000000018", x"0000000000000001"), (x"0000000000000000", '0')), (('0', x"0000000000000008", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000010", x"000000000000007B"), (x"0000000000000000", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('1', x"0000000000000008", x"0000000000000008"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')), (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '0')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000002222", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000001FF", '0')), (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '0')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000001111", '0')), (('0', x"0000000000000016", x"0000000000000000"), (x"0000000000000022", '0')), (('1', x"0000000000000070", x"0000000000003344"), (x"0000000000000000", '0')), (('1', x"0000000000000072", x"0000000000001122"), (x"0000000000000000", '0')), (('1', x"0000000000000074", x"0000000000007788"), (x"0000000000000000", '0')), (('1', x"0000000000000076", x"0000000000005566"), (x"0000000000000000", '0')), (('1', x"0000000100000070", x"000000000000AABB"), (x"0000000000000000", '0')), (('1', x"0000000200000072", x"000000000000CCDD"), (x"0000000000000000", '0')), (('0', x"0000000000000070", x"0000000000000000"), (x"00000000000033BB", '0')), (('0', x"0000000000000072", x"0000000000000000"), (x"000000000000CC22", '0')), (('0', x"0000000000000074", x"0000000000000000"), (x"0000000000007788", '0')), (('0', x"0000000000000076", x"0000000000000000"), (x"0000000000005566", '0')), (('1', x"0000000000000078", x"0000000000000001"), (x"0000000000000000", '0')), (('0', x"0000000000000078", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0')));

  -- Run protocol checks before inference and architecture-specific transactions.
  constant VECTORS : vector_array_t := BUS_VECTORS & work.ntm_accelerator_pu_steps_pkg.arch_steps(true);

end package ntm_accelerator_pu_bb_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Bind the pu bb stimulus and response signals to the design under test.

entity ntm_accelerator_pu_bb_design is
  port (
    -- Clock, reset and transfer signals for the NTM accelerator PU bb design.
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
end entity ntm_accelerator_pu_bb_design;

-- Simulation logic for the NTM accelerator PU bb design.

architecture sim of ntm_accelerator_pu_bb_design is

  -- Register access and protocol state.
  signal per_dout     : std_logic_vector(15 downto 0);
  signal irq          : std_logic;
  signal wait_irq     : std_logic;
  signal defer_status : std_logic;
  signal issue        : std_logic;
  signal phase        : natural range 0 to 4 := 0;
  signal active       : std_logic;
  signal strobes      : std_logic_vector(1 downto 0);

begin

  strobes <= "00" when op = '0' else "11" when a(33 downto 32) = "00" else a(33 downto 32);
  active  <= '1' when phase = 1 else '0';

  -- Connect the design under test to the verification signals.
  u_dut : entity work.accelerator_pu_bb
    port map (
      mclk     => clk,
      puc_rst  => not rst_n,
      per_addr => a(14 downto 1),
      per_en   => active,
      per_we   => strobes,
      per_din  => b(15 downto 0),
      per_dout => per_dout,
      irq      => irq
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
        -- Check idle read data during simulation.
        a_idle_read_data : assert (active = '1' and op = '0') or per_dout = x"0000"
          report "BB drove data outside a read" severity failure;
        if issue = '1' then
          phase <= 1;
        elsif active = '1' then
          if op = '1' then
            result <= (others => '0');
          else
            result <= std_logic_vector(resize(unsigned(per_dout), 64));
          end if;
          flag  <= '0';
          ready <= '1';
          phase <= 0;
        end if;
      end if;
    end if;

  end process p_transfer;

end architecture sim;
