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

-- AMBA AHB. One pipelined address stage, byte/halfword/word transfers and two-cycle ERROR.
-- Connect the external bus to the processing lanes through the local register interface.

entity accelerator_mpsoc_ahb4 is
  generic (
    -- Select the enabled datapath and its configuration.
    ENABLE_ACCELERATOR_TOP : boolean                       := true;
    BASE_ADDR              : std_logic_vector(31 downto 0) := x"00000000";
    SIZE_T                 : integer range 2 to 65535      := 3;
    USE_LSTM               : boolean                       := false
  );
  port (
    -- Clock, reset and transfer signals for the MPSoC AHB4.
    hclk      : in    std_logic;
    hresetn   : in    std_logic;
    hsel      : in    std_logic;
    haddr     : in    std_logic_vector(31 downto 0);
    htrans    : in    std_logic_vector(1 downto 0);
    hwrite    : in    std_logic;
    hsize     : in    std_logic_vector(2 downto 0);
    hburst    : in    std_logic_vector(2 downto 0);
    hprot     : in    std_logic_vector(3 downto 0);
    hmastlock : in    std_logic;
    hready    : in    std_logic;
    hwdata    : in    std_logic_vector(31 downto 0);
    hrdata    : out   std_logic_vector(31 downto 0);
    hreadyout : out   std_logic;
    hresp     : out   std_logic;
    irq       : out   std_logic
  );
end entity accelerator_mpsoc_ahb4;

-- Internal datapath and control for the MPSoC AHB4.

architecture accelerator_mpsoc_ahb4_architecture of accelerator_mpsoc_ahb4 is

  -- Register access and protocol state.
  signal addr      : std_logic_vector(31 downto 0);
  signal wdata     : std_logic_vector(31 downto 0);
  signal rdata     : std_logic_vector(31 downto 0);
  signal strb      : std_logic_vector(3 downto 0);
  signal access_en : std_logic;
  signal wr        : std_logic;
  signal error     : std_logic;
  signal rst_n     : std_logic;
  signal active    : std_logic;
  signal second    : std_logic;
  signal address_q : std_logic_vector(31 downto 0);

begin

  rst_n <= hresetn;

  addr      <= address_q(31 downto 2) & "00";
  wdata     <= hwdata;
  hresp     <= active when second = '1' or error = '1' or strb = "0000" else '0';
  hreadyout <= not hresp or second;
  access_en <= active and hready and not hresp;
  hrdata    <= rdata when active = '1' and wr = '0' and hresp = '0' else (others => '0');

  -- Handle the address phase.
  p_address_phase : process (hclk, rst_n)
  begin

    if rst_n = '0' then
      active    <= '0';
      second    <= '0';
      wr        <= '0';
      address_q <= (others => '0');
      strb      <= (others => '0');
    elsif rising_edge(hclk) then
      if hresp = '1' and second = '0' then
        second <= '1';
      elsif hready = '1' then
        active    <= hsel and htrans(1);
        second    <= '0';
        address_q <= std_logic_vector(unsigned(haddr) - unsigned(BASE_ADDR));
        wr        <= hwrite;

        case hsize is

          when "000" => strb <= std_logic_vector(shift_left(to_unsigned(1, 4), to_integer(unsigned(haddr(1 downto 0)))));

          when "001" =>

            if haddr(0) = '1' then
              strb <= "0000";
            elsif haddr(1) = '1' then
              strb <= "1100";
            else
              strb <= "0011";
            end if;

          when "010" =>

            if haddr(1 downto 0) = "00" then
              strb <= "1111";
            else
              strb <= "0000";
            end if;

          when others => strb <= "0000";

        end case;

      end if;
    end if;

  end process p_address_phase;

  -- Connect the register transactions to the bus adapter.
  u_registers : entity work.accelerator_mpsoc
    generic map (
      ENABLE_ACCELERATOR_TOP => ENABLE_ACCELERATOR_TOP,
      SIZE_T                 => SIZE_T,
      USE_LSTM               => USE_LSTM
    )
    port map (
      clk       => hclk,
      rst_n     => rst_n,
      access_en => access_en,
      wr        => wr,
      addr      => addr,
      wdata     => wdata,
      strb      => strb,
      rdata     => rdata,
      error     => error,
      irq       => irq
    );

end architecture accelerator_mpsoc_ahb4_architecture;
