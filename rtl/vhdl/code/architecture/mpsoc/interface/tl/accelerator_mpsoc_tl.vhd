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

-- TileLink-UL. One outstanding Get, PutFullData or PutPartialData.
-- Connect the external bus to the processing lanes through the local register interface.

entity accelerator_mpsoc_tl is
  generic (
    -- Select the enabled datapath and its configuration.
    ENABLE_ACCELERATOR_TOP : boolean                       := true;
    BASE_ADDR              : std_logic_vector(31 downto 0) := x"00000000";
    SIZE_T                 : integer range 2 to 65535      := 3;
    USE_LSTM               : boolean                       := false
  );
  port (
    -- Clock, reset and transfer signals for the MPSoC tl.
    clk       : in    std_logic;
    rst       : in    std_logic;
    a_valid   : in    std_logic;
    a_opcode  : in    std_logic_vector(2 downto 0);
    a_param   : in    std_logic_vector(2 downto 0);
    a_size    : in    std_logic_vector(2 downto 0);
    a_source  : in    std_logic_vector(3 downto 0);
    a_address : in    std_logic_vector(31 downto 0);
    a_mask    : in    std_logic_vector(3 downto 0);
    a_data    : in    std_logic_vector(31 downto 0);
    a_corrupt : in    std_logic;
    a_ready   : out   std_logic;
    d_valid   : out   std_logic;
    d_opcode  : out   std_logic_vector(2 downto 0);
    d_param   : out   std_logic_vector(1 downto 0);
    d_size    : out   std_logic_vector(2 downto 0);
    d_source  : out   std_logic_vector(3 downto 0);
    d_sink    : out   std_logic;
    d_denied  : out   std_logic;
    d_data    : out   std_logic_vector(31 downto 0);
    d_corrupt : out   std_logic;
    irq       : out   std_logic;
    d_ready   : in    std_logic
  );
end entity accelerator_mpsoc_tl;

-- Internal datapath and control for the MPSoC tl.

architecture accelerator_mpsoc_tl_architecture of accelerator_mpsoc_tl is

  -- Register access and protocol state.
  signal addr      : std_logic_vector(31 downto 0);
  signal wdata     : std_logic_vector(31 downto 0);
  signal rdata     : std_logic_vector(31 downto 0);
  signal strb      : std_logic_vector(3 downto 0);
  signal access_en : std_logic;
  signal wr        : std_logic;
  signal error     : std_logic;
  signal rst_n     : std_logic;
  signal bad       : std_logic;
  signal lanes     : std_logic_vector(3 downto 0);

begin

  rst_n <= not rst;

  -- Decode the selected operation and drive the corresponding outputs.
  p_decode : process (all)
  begin

    lanes <= "0000";

    case a_size is

      when "000" => lanes <= std_logic_vector(shift_left(to_unsigned(1, 4), to_integer(unsigned(a_address(1 downto 0)))));

      when "001" =>

        if a_address(0) = '0' then
          if a_address(1) = '1' then
            lanes <= "1100";
          else
            lanes <= "0011";
          end if;
        end if;

      when "010" =>

        if a_address(1 downto 0) = "00" then
          lanes <= "1111";
        end if;

      when others => null;

    end case;

  end process p_decode;

  bad       <= '1' when a_corrupt = '1' or a_param /= "000" or lanes = "0000" or
                 (a_opcode /= "000" and a_opcode /= "001" and a_opcode /= "100") or
                 (a_opcode = "001" and (a_mask and not lanes) /= "0000") or
                 (a_opcode /= "001" and a_mask /= lanes) else '0';
  a_ready   <= rst_n and not d_valid;
  access_en <= a_valid and a_ready and not bad;
  addr      <= std_logic_vector(unsigned(a_address(31 downto 2) & "00") - unsigned(BASE_ADDR));
  wdata     <= a_data;
  wr        <= '0' when a_opcode = "100" else '1';
  strb      <= a_mask;
  d_param   <= "00";
  d_sink    <= '0';
  d_corrupt <= d_denied and d_opcode(0);

  -- Handle the response.
  p_response : process (clk, rst_n)
  begin

    if rst_n = '0' then
      d_valid  <= '0';
      d_denied <= '0';
      d_opcode <= "000";
      d_data   <= (others => '0');
      d_size   <= (others => '0');
      d_source <= (others => '0');
    elsif rising_edge(clk) then
      if a_valid = '1' and a_ready = '1' then
        d_valid  <= '1';
        d_opcode <= "00" & not wr;
        d_denied <= error or bad;
        d_data   <= (others => '0');
        if wr = '0' and error = '0' and bad = '0' then
          d_data <= rdata;
        end if;
        d_size   <= a_size;
        d_source <= a_source;
      elsif d_ready = '1' then
        d_valid <= '0';
      end if;
    end if;

  end process p_response;

  -- Connect the register transactions to the bus adapter.
  u_registers : entity work.accelerator_mpsoc
    generic map (
      ENABLE_ACCELERATOR_TOP => ENABLE_ACCELERATOR_TOP,
      SIZE_T                 => SIZE_T,
      USE_LSTM               => USE_LSTM
    )
    port map (
      clk       => clk,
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

end architecture accelerator_mpsoc_tl_architecture;
