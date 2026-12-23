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

-- AXI4. Independent AW/W buffers, 32-bit FIXED and INCR bursts. Other types return SLVERR.
-- Connect the external bus to the processing lanes through the local register interface.

entity accelerator_mpsoc_axi4 is
  generic (
    -- Select the enabled datapath and its configuration.
    ENABLE_ACCELERATOR_TOP : boolean                       := true;
    BASE_ADDR              : std_logic_vector(31 downto 0) := x"00000000";
    SIZE_T                 : integer range 2 to 65535      := 3;
    USE_LSTM               : boolean                       := false
  );
  port (
    -- Clock, reset and transfer signals for the MPSoC AXI4.
    aclk     : in    std_logic;
    aresetn  : in    std_logic;
    awid     : in    std_logic_vector(3 downto 0);
    awaddr   : in    std_logic_vector(31 downto 0);
    awlen    : in    std_logic_vector(7 downto 0);
    awsize   : in    std_logic_vector(2 downto 0);
    awburst  : in    std_logic_vector(1 downto 0);
    awlock   : in    std_logic;
    awcache  : in    std_logic_vector(3 downto 0);
    awprot   : in    std_logic_vector(2 downto 0);
    awqos    : in    std_logic_vector(3 downto 0);
    awregion : in    std_logic_vector(3 downto 0);
    awvalid  : in    std_logic;
    awready  : out   std_logic;
    wdata    : in    std_logic_vector(31 downto 0);
    wstrb    : in    std_logic_vector(3 downto 0);
    wlast    : in    std_logic;
    wvalid   : in    std_logic;
    wready   : out   std_logic;
    bid      : out   std_logic_vector(3 downto 0);
    bresp    : out   std_logic_vector(1 downto 0);
    bvalid   : out   std_logic;
    bready   : in    std_logic;
    arid     : in    std_logic_vector(3 downto 0);
    araddr   : in    std_logic_vector(31 downto 0);
    arlen    : in    std_logic_vector(7 downto 0);
    arsize   : in    std_logic_vector(2 downto 0);
    arburst  : in    std_logic_vector(1 downto 0);
    arlock   : in    std_logic;
    arcache  : in    std_logic_vector(3 downto 0);
    arprot   : in    std_logic_vector(2 downto 0);
    arqos    : in    std_logic_vector(3 downto 0);
    arregion : in    std_logic_vector(3 downto 0);
    arvalid  : in    std_logic;
    arready  : out   std_logic;
    rid      : out   std_logic_vector(3 downto 0);
    rdata    : out   std_logic_vector(31 downto 0);
    rresp    : out   std_logic_vector(1 downto 0);
    rlast    : out   std_logic;
    rvalid   : out   std_logic;
    rready   : in    std_logic;
    irq      : out   std_logic
  );
end entity accelerator_mpsoc_axi4;

-- Internal datapath and control for the MPSoC AXI4.

architecture accelerator_mpsoc_axi4_architecture of accelerator_mpsoc_axi4 is

  -- Register access and protocol state.
  signal addr      : std_logic_vector(31 downto 0);
  signal reg_wdata : std_logic_vector(31 downto 0);
  signal reg_rdata : std_logic_vector(31 downto 0);
  signal strb      : std_logic_vector(3 downto 0);
  signal access_en : std_logic;
  signal wr        : std_logic;
  signal error     : std_logic;
  signal rst_n     : std_logic;
  signal aw_full   : std_logic;
  signal w_full    : std_logic;
  signal ar_full   : std_logic;
  signal commit    : std_logic;
  signal fetch     : std_logic;
  signal malformed : std_logic;
  signal wa        : unsigned(31 downto 0);
  signal ra        : unsigned(31 downto 0);
  signal wl        : unsigned(7 downto 0);
  signal rl        : unsigned(7 downto 0);
  signal last_q    : std_logic;
  signal wi        : std_logic;
  signal ri        : std_logic;
  signal bad_w     : std_logic;
  signal bad_r     : std_logic;
  signal fault     : std_logic;

begin

  rst_n <= aresetn;

  commit    <= aw_full and w_full;
  fetch     <= ar_full and not rvalid and not commit;
  malformed <= '0' when commit /= '1' else not last_q when wl = 0 else last_q;
  awready   <= rst_n and not aw_full and not bvalid;
  wready    <= rst_n and not w_full and not bvalid;
  arready   <= rst_n and not ar_full and not rvalid;
  wr        <= commit;
  addr      <= std_logic_vector(wa - unsigned(BASE_ADDR)) when commit = '1' else
               std_logic_vector(ra - unsigned(BASE_ADDR));
  access_en <= (commit and not bad_w and not malformed) or (fetch and not bad_r);

  -- Handle the channels.
  p_channels : process (aclk, rst_n)
  begin

    if rst_n = '0' then
      aw_full   <= '0';
      w_full    <= '0';
      ar_full   <= '0';
      bvalid    <= '0';
      rvalid    <= '0';
      rlast     <= '0';
      bresp     <= "00";
      rresp     <= "00";
      bid       <= (others => '0');
      rid       <= (others => '0');
      rdata     <= (others => '0');
      wa        <= (others => '0');
      ra        <= (others => '0');
      wl        <= (others => '0');
      rl        <= (others => '0');
      reg_wdata <= (others => '0');
      strb      <= (others => '0');
      last_q    <= '0';
      wi        <= '0';
      ri        <= '0';
      bad_w     <= '0';
      bad_r     <= '0';
      fault     <= '0';
    elsif rising_edge(aclk) then
      if bready = '1' then
        bvalid <= '0';
      end if;
      if rready = '1' then
        rvalid <= '0';
      end if;

      if awready = '1' and awvalid = '1' then
        aw_full <= '1';
        wa      <= unsigned(awaddr);
        bid     <= awid;
        wl      <= unsigned(awlen);
        wi      <= awburst(0);
        bad_w   <= awlock or awburst(1);
        if awsize /= "010" or awaddr(1 downto 0) /= "00" then
          bad_w <= '1';
        end if;
        fault <= '0';
      end if;
      if wready = '1' and wvalid = '1' then
        w_full    <= '1';
        reg_wdata <= wdata;
        strb      <= wstrb;
        last_q    <= wlast;
      end if;
      if arready = '1' and arvalid = '1' then
        ar_full <= '1';
        ra      <= unsigned(araddr);
        rid     <= arid;
        rl      <= unsigned(arlen);
        ri      <= arburst(0);
        bad_r   <= arlock or arburst(1);
        if arsize /= "010" or araddr(1 downto 0) /= "00" then
          bad_r <= '1';
        end if;
      end if;

      if commit = '1' then
        w_full <= '0';
        fault  <= fault or error;
        if wl = 0 or last_q = '1' then
          bvalid  <= '1';
          bresp   <= (bad_w or malformed or error or fault) & '0';
          aw_full <= '0';
        else
          wl <= wl - 1;
          if wi = '1' then
            wa <= wa + 4;
          end if;
        end if;
      end if;
      if fetch = '1' then
        rvalid <= '1';
        rdata  <= (others => '0');
        if bad_r = '0' and error = '0' then
          rdata <= reg_rdata;
        end if;
        rresp <= (bad_r or error) & '0';
        if rl = 0 then
          rlast   <= '1';
          ar_full <= '0';
        else
          rlast <= '0';
          rl    <= rl - 1;
          if ri = '1' then
            ra <= ra + 4;
          end if;
        end if;
      end if;
    end if;

  end process p_channels;

  -- Connect the register transactions to the bus adapter.
  u_registers : entity work.accelerator_mpsoc
    generic map (
      ENABLE_ACCELERATOR_TOP => ENABLE_ACCELERATOR_TOP,
      SIZE_T                 => SIZE_T,
      USE_LSTM               => USE_LSTM
    )
    port map (
      clk       => aclk,
      rst_n     => rst_n,
      access_en => access_en,
      wr        => wr,
      addr      => addr,
      wdata     => reg_wdata,
      strb      => strb,
      rdata     => reg_rdata,
      error     => error,
      irq       => irq
    );

end architecture accelerator_mpsoc_axi4_architecture;
