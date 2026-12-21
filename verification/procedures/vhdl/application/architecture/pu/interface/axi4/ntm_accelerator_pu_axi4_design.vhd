library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ntm_accelerator_vectors.all;

package ntm_accelerator_pu_axi4_data is
  -- A, B, command (start / subtract), done, result at byte offsets 0, 4, 8, 12, 16.
  -- A[35:32] overrides WSTRB. Bits 36, 37 and 38 select W before AW, two beats and WRAP.
  constant tolerance : natural := 0;
  constant bus_vectors : vector_array_t := (
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')),
    (('1', x"0000000000000000", x"0000000000000013"), (x"0000000000000000", '0')),
    (('1', x"0000000000000004", x"0000000000000017"), (x"0000000000000000", '0')),
    (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000013", '0')),
    (('0', x"0000000000000004", x"0000000000000000"), (x"0000000000000017", '0')),
    (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')),
    (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000002A", '0')),
    (('1', x"0000000000000008", x"0000000000000003"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')),
    (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')),
    (('0', x"0000000000000020", x"0000000000000000"), (x"0000000000000000", '1')),
    (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')),
    (('1', x"0000000000000030", x"0000000000001357"), (x"0000000000000000", '0')),
    (('1', x"0000000000000034", x"0000000000002468"), (x"0000000000000000", '0')),
    (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0')),
    (('0', x"0000000000000034", x"0000000000000000"), (x"0000000000002468", '0')),
    (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')),
    (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000001FF", '0')),
    (('1', x"0000000000000018", x"00000000000001FF"), (x"0000000000000000", '0')),
    (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')),
    (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')),
    (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000222222", '0')),
    (('1', x"0000000000000018", x"0000000000000001"), (x"0000000000000000", '1')),
    (('0', x"0000000000000008", x"0000000000000000"), (x"0000000000000000", '1')),
    (('1', x"0000000000000010", x"000000000000007B"), (x"0000000000000000", '1')),
    (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')),
    (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')),
    (('1', x"0000000000000008", x"0000000000000008"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')),
    (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')),
    (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '1')),
    (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '1')),
    (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000222222", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')),
    (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000001FF", '0')),
    (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')),
    (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')),
    (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '0')),
    (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000001111", '0')),
    (('1', x"0000000000000070", x"0000000011223344"), (x"0000000000000000", '0')),
    (('1', x"0000000000000074", x"0000000055667788"), (x"0000000000000000", '0')),
    (('1', x"0000000500000070", x"00000000DEADBEEF"), (x"0000000000000000", '0')),
    (('1', x"0000000000000071", x"0000000000000000"), (x"0000000000000000", '1')),
    (('0', x"0000000000000070", x"0000000000000000"), (x"0000000011AD33EF", '0')),
    (('0', x"0000000000000074", x"0000000000000000"), (x"0000000055667788", '0')),
    (('1', x"0000003000000070", x"8877665544332211"), (x"0000000000000000", '0')),
    (('0', x"0000002000000070", x"0000000000000000"), (x"8877665544332211", '0')),
    (('0', x"0000006000000070", x"0000000000000000"), (x"0000000000000000", '1')),
    (('1', x"0000004000000070", x"0000000000000000"), (x"0000000000000000", '1')),
    (('0', x"0000000000000070", x"0000000000000000"), (x"0000000044332211", '0')),
    (('0', x"0000000000000074", x"0000000000000000"), (x"0000000088776655", '0')),
    (('1', x"0000000000000078", x"0000000000000001"), (x"0000000000000000", '1')),
    (('0', x"0000000000000078", x"0000000000000000"), (x"0000000000000000", '1')),
    (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0'))
  );
  constant vectors : vector_array_t := bus_vectors &
    work.ntm_accelerator_pu_steps.arch_steps(false);
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ntm_accelerator_pu_axi4_design is
  port (
    clk, rst_n, start, op : in std_logic;
    a, b : in std_logic_vector(63 downto 0);
    ready : out std_logic;
    result : out std_logic_vector(63 downto 0);
    flag : out std_logic
  );
end entity;

architecture sim of ntm_accelerator_pu_axi4_design is
  signal awready : std_logic;
  signal wready : std_logic;
  signal bid : std_logic_vector(3 downto 0);
  signal bresp : std_logic_vector(1 downto 0);
  signal bvalid : std_logic;
  signal arready : std_logic;
  signal rid : std_logic_vector(3 downto 0);
  signal rdata : std_logic_vector(31 downto 0);
  signal rresp : std_logic_vector(1 downto 0);
  signal rlast : std_logic;
  signal rvalid : std_logic;
  signal irq, wait_irq, defer_status, issue : std_logic;
  type phase_t is (idle, send_aw, send_w, send_ar, stall_rsp, accept_rsp);
  signal phase : phase_t := idle;
  signal aw, ar, wd, accept_b, accept_r, second, last, data_first, two_beats : std_logic;
  signal burst : std_logic_vector(1 downto 0);
  signal lanes : std_logic_vector(3 downto 0);
  signal payload : std_logic_vector(31 downto 0);
  signal response, held : std_logic_vector(38 downto 0);
begin
  lanes <= x"F" when a(35 downto 32) = x"0" else a(35 downto 32);
  data_first <= a(36);
  two_beats <= a(37);
  burst <= "10" when a(38) = '1' else "01";
  last <= not two_beats or second;
  payload <= b(63 downto 32) when second = '1' else b(31 downto 0);
  response <= bid & bresp & '0' & x"00000000" when op = '1' else rid & rresp & rlast & rdata;
  aw <= '1' when phase = send_aw else '0';
  ar <= '1' when phase = send_ar else '0';
  wd <= '1' when phase = send_w else '0';
  accept_b <= op when phase = accept_rsp else '0';
  accept_r <= not op when phase = accept_rsp else '0';

  dut : entity work.accelerator_pu_axi4
    port map (
      aclk => clk,
      aresetn => rst_n,
      awid => x"5",
      awaddr => a(31 downto 0),
      awlen => "0000000" & two_beats,
      awsize => "010",
      awburst => burst,
      awlock => '0',
      awcache => "0000",
      awprot => "000",
      awqos => "0000",
      awregion => "0000",
      awvalid => aw,
      awready => awready,
      wdata => payload,
      wstrb => lanes,
      wlast => last,
      wvalid => wd,
      wready => wready,
      bid => bid,
      bresp => bresp,
      bvalid => bvalid,
      bready => accept_b,
      arid => x"7",
      araddr => a(31 downto 0),
      arlen => "0000000" & two_beats,
      arsize => "010",
      arburst => burst,
      arlock => '0',
      arcache => "0000",
      arprot => "000",
      arqos => "0000",
      arregion => "0000",
      arvalid => ar,
      arready => arready,
      rid => rid,
      rdata => rdata,
      rresp => rresp,
      rlast => rlast,
      rvalid => rvalid,
      rready => accept_r,
      irq => irq
      );

  -- Defer the marked STATUS transfer until completion. The driver enforces a timeout.
  defer_status <= '1' when a(63 downto 61) = "111" and a(31 downto 0) = x"0000000C" and op = '0' else '0';
  issue <= (start and not defer_status) or ((start or wait_irq) and defer_status and irq);

  process(clk)
  begin
    if rising_edge(clk) then
      if rst_n = '0' or irq = '1' then
        wait_irq <= '0';
      elsif start = '1' and defer_status = '1' then
        wait_irq <= '1';
      end if;
    end if;
  end process;

  transfer : process(clk)
  begin
    if rising_edge(clk) then
      ready <= '0';
      if rst_n = '0' then
        phase <= idle;
        second <= '0';
        result <= (others => '0');
        flag <= '0';
      else
        if ready = '1' and a(63) = '1' then
          assert irq = a(62) report "Unexpected aggregate IRQ" severity failure;
        elsif ready = '1' and op = '0' and a(31 downto 0) = x"0000000C" then
          assert irq = result(0) report "IRQ disagrees with DONE" severity failure;
        end if;
        case phase is
          when idle =>
            if issue = '1' then
              second <= '0';
              result <= (others => '0');
              flag <= '0';
              if op = '0' then
                phase <= send_ar;
              elsif data_first = '1' then
                phase <= send_w;
              else
                phase <= send_aw;
              end if;
            end if;
          when send_aw =>
            if awready = '1' then
              if data_first = '0' then
                phase <= send_w;
              elsif two_beats = '1' then
                second <= '1';
                phase <= send_w;
              else
                phase <= stall_rsp;
              end if;
            end if;
          when send_w =>
            if wready = '1' then
              if data_first = '1' and second = '0' then
                phase <= send_aw;
              elsif last = '0' then
                second <= '1';
              else
                phase <= stall_rsp;
              end if;
            end if;
          when send_ar =>
            if arready = '1' then
              phase <= stall_rsp;
            end if;
          when stall_rsp =>
            if (op = '1' and bvalid = '1') or (op = '0' and rvalid = '1') then
              held <= response;
              phase <= accept_rsp;
            end if;
          when accept_rsp =>
            assert response = held report "Unstable AXI response under backpressure" severity failure;
            if op = '1' then
              assert bvalid = '1' and bid = x"5" and bresp(0) = '0'
                report "Invalid AXI write response" severity failure;
              flag <= bresp(1);
            else
              assert rvalid = '1' and rid = x"7" and rresp(0) = '0' and rlast = last
                report "Invalid AXI read response" severity failure;
              assert second = '0' or flag = rresp(1) report "Unexpected AXI burst error" severity failure;
              flag <= rresp(1);
              if second = '1' then
                result(63 downto 32) <= rdata;
              else
                result(31 downto 0) <= rdata;
              end if;
            end if;
            if op = '1' or last = '1' then
              ready <= '1';
              phase <= idle;
            else
              second <= '1';
              phase <= stall_rsp;
            end if;
        end case;
      end if;
    end if;
  end process;
end architecture;
