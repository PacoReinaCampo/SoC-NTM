library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ntm_accelerator_vectors.all;

package ntm_accelerator_algebra_data is
  -- Row-major 2 x 2 matrices, most significant 16-bit element first.
  constant tolerance : natural := 0;
  constant vectors : vector_array_t := (
    (('0', x"0001000200030004", x"0000000000000000"), (x"0001000300020004", '0')),
    (('0', x"DEADBEEF12345678", x"0000000000000000"), (x"DEAD1234BEEF5678", '0')),
    (('0', x"FFFF0000AAAA5555", x"0000000000000000"), (x"FFFFAAAA00005555", '0')),
    (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000000", '0')),
    (('0', x"0001000000000001", x"0000000000000000"), (x"0001000000000001", '0')),
    (('0', x"0000000080000000", x"0000000000000000"), (x"0000800000000000", '0')),
    (('0', x"0000800000000000", x"0000000000000000"), (x"0000000080000000", '0')),
    (('0', x"7FFF8000FFFF0000", x"0000000000000000"), (x"7FFFFFFF80000000", '0'))
  );
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ntm_accelerator_algebra_design is
  port (
    clk, rst_n, start, op : in std_logic;
    a, b : in std_logic_vector(63 downto 0);
    ready : out std_logic;
    result : out std_logic_vector(63 downto 0);
    flag : out std_logic
  );
end entity;

architecture sim of ntm_accelerator_algebra_design is
  signal request_i, request_j, valid_i, valid_j, complete : std_logic;
  signal data_in, data_out : std_logic_vector(63 downto 0);
  signal sent, received : natural range 0 to 4 := 0;
begin
  dut : entity work.accelerator_matrix_transpose
    port map (CLK => clk, RST => rst_n, START => start, READY => complete,
              DATA_IN_I_ENABLE => request_i, DATA_IN_J_ENABLE => request_j,
              DATA_I_ENABLE => request_i, DATA_J_ENABLE => request_j,
              DATA_OUT_I_ENABLE => valid_i, DATA_OUT_J_ENABLE => valid_j,
              SIZE_I_IN => x"2", SIZE_J_IN => x"2", DATA_IN => data_in, DATA_OUT => data_out);

  flag <= '0';
  data_in <= x"000000000000" & a(63 - 16*(sent mod 4) downto 48 - 16*(sent mod 4));

  collect : process (clk)
  begin
    if rising_edge(clk) then
      ready <= '0';
      if rst_n = '0' or start = '1' then
        sent <= 0;
        received <= 0;
        result <= (others => '0');
      else
        if request_j = '1' then
          sent <= sent + 1;
        end if;
        if valid_j = '1' then
          assert unsigned(data_out(63 downto 16)) = 0 and valid_i = to_unsigned(received, 3)(0)
            report "Invalid transpose element or row boundary" severity failure;
          result <= result(47 downto 0) & data_out(15 downto 0);
          received <= received + 1;
        end if;
        if complete = '1' then
          assert valid_j = '1' and received = 3 and sent = 4 report "Invalid transpose length" severity failure;
          ready <= '1';
        end if;
      end if;
    end if;
  end process;
end architecture;
