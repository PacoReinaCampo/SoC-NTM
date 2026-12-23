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

-- AMBA APB4. Zero wait states. Writes commit only in the access phase.
-- Connect the external bus to the processing lanes through the local register interface.

entity accelerator_mpsoc_apb4 is
  generic (
    -- Select the enabled datapath and its configuration.
    ENABLE_ACCELERATOR_TOP : boolean                       := true;
    BASE_ADDR              : std_logic_vector(31 downto 0) := x"00000000";
    SIZE_T                 : integer range 2 to 65535      := 3;
    USE_LSTM               : boolean                       := false
  );
  port (
    -- Clock, reset and transfer signals for the MPSoC APB4.
    pclk    : in    std_logic;
    presetn : in    std_logic;
    psel    : in    std_logic;
    penable : in    std_logic;
    paddr   : in    std_logic_vector(31 downto 0);
    pwrite  : in    std_logic;
    pprot   : in    std_logic_vector(2 downto 0);
    pwdata  : in    std_logic_vector(31 downto 0);
    pstrb   : in    std_logic_vector(3 downto 0);
    prdata  : out   std_logic_vector(31 downto 0);
    pready  : out   std_logic;
    pslverr : out   std_logic;
    irq     : out   std_logic
  );
end entity accelerator_mpsoc_apb4;

-- Internal datapath and control for the MPSoC APB4.

architecture accelerator_mpsoc_apb4_architecture of accelerator_mpsoc_apb4 is

  -- Register access and protocol state.
  signal addr      : std_logic_vector(31 downto 0);
  signal wdata     : std_logic_vector(31 downto 0);
  signal rdata     : std_logic_vector(31 downto 0);
  signal strb      : std_logic_vector(3 downto 0);
  signal access_en : std_logic;
  signal wr        : std_logic;
  signal error     : std_logic;
  signal rst_n     : std_logic;

begin

  rst_n <= presetn;

  addr      <= std_logic_vector(unsigned(paddr) - unsigned(BASE_ADDR));
  wdata     <= pwdata;
  wr        <= pwrite;
  strb      <= pstrb;
  pready    <= rst_n;
  access_en <= psel and penable and pready;
  pslverr   <= access_en and error;
  prdata    <= rdata when psel = '1' and pwrite = '0' and error = '0' else (others => '0');

  -- Connect the register transactions to the bus adapter.
  u_registers : entity work.accelerator_mpsoc
    generic map (
      ENABLE_ACCELERATOR_TOP => ENABLE_ACCELERATOR_TOP,
      SIZE_T                 => SIZE_T,
      USE_LSTM               => USE_LSTM
    )
    port map (
      clk       => pclk,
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

end architecture accelerator_mpsoc_apb4_architecture;
