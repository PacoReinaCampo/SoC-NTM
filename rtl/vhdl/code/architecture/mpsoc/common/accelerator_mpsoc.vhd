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

-- MIMD: each processor has its own command, input stream, status and results.
-- IRQ remains asserted until all pending completions have been acknowledged.
-- Byte address bit 8 selects the bank (0x000 or 0x100). Keep upper bits for range checks.
-- Route independent requests to the processing lanes and collect their responses.

entity accelerator_mpsoc is
  generic (
    -- Select the enabled datapath and its configuration.
    ENABLE_ACCELERATOR_TOP : boolean                  := true;
    SIZE_T                 : integer range 2 to 65535 := 3;
    USE_LSTM               : boolean                  := false
  );
  port (
    -- Clock, reset and transfer signals for the MPSoC.
    clk       : in    std_logic;
    rst_n     : in    std_logic;
    access_en : in    std_logic;
    wr        : in    std_logic;
    addr      : in    std_logic_vector(31 downto 0);
    wdata     : in    std_logic_vector(31 downto 0);
    strb      : in    std_logic_vector(3 downto 0);
    rdata     : out   std_logic_vector(31 downto 0);
    error     : out   std_logic;
    irq       : out   std_logic
  );
end entity accelerator_mpsoc;

-- Internal datapath and control for the MPSoC.

architecture accelerator_mpsoc_architecture of accelerator_mpsoc is

  -- Indexed storage for words.

  type words_t is array(0 to 1) of std_logic_vector(31 downto 0);

  -- Working values for data.
  signal data   : words_t;
  signal offset : std_logic_vector(31 downto 0);
  signal fault  : std_logic_vector(1 downto 0);
  signal done   : std_logic_vector(1 downto 0);
  signal enable : std_logic_vector(1 downto 0);
  signal bank   : natural range 0 to 1;

begin

  offset <= addr and x"FFFFFEFF";
  bank   <= 1 when addr(8) = '1' else 0;
  rdata  <= data(bank);
  error  <= fault(bank);
  irq    <= done(0) or done(1);

  -- Replicate the lane logic for each configured index.

  gen_lanes : for i in 0 to 1 generate
    enable(i) <= access_en when bank = i else '0';

    -- Connect the register transactions to the bus adapter.
    u_registers : entity work.accelerator_pu
      generic map (
        ENABLE_ACCELERATOR_TOP => ENABLE_ACCELERATOR_TOP,
        SIZE_T                 => SIZE_T,
        USE_LSTM               => USE_LSTM
      )
      port map (
        clk       => clk,
        rst_n     => rst_n,
        access_en => enable(i),
        wr        => wr,
        addr      => offset,
        wdata     => wdata,
        strb      => strb,
        rdata     => data(i),
        error     => fault(i),
        irq       => done(i)
      );

  end generate gen_lanes;

end architecture accelerator_mpsoc_architecture;
