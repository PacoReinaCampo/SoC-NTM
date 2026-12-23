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

-- SISD. One command stream controls one processing unit.
-- PU register interface. Byte addresses, little-endian lanes, 32-bit words.
-- 00/04  Scalar operands A/B. 10 returns the low 16 bits of A +/- B.
-- 08     Command strobes: bit 0 start, 1 subtract, 2 select NTM, 3 acknowledge, 4 abort.
-- 0C     Status: bit 0 done (IRQ), 1 busy, 2 Y valid. Acknowledge clears done and Y valid.
-- 14     X,Y,N,W,L,R dimensions in consecutive nibbles, least significant first.
-- 18     Push one sample per selected input. 1C holds pending requests until pushed.
-- 28/2C  Last valid Y, low word first.
-- 30..74 W,K,U,V,D,B,X,P,Q samples, two words each. Push and request bits use this order.
-- The bus adapter checks alignment. Invalid addresses and writes to read-only words fail.

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Expose accelerator control, input and result registers through the local bus.

entity accelerator_pu is
  generic (
    -- Select the enabled datapath and its configuration.
    ENABLE_ACCELERATOR_TOP : boolean                  := true;
    SIZE_T                 : integer range 2 to 65535 := 3;
    USE_LSTM               : boolean                  := false
  );
  port (
    -- Clock, reset and transfer signals for the PU.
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
end entity accelerator_pu;

-- Internal datapath and control for the PU.

architecture accelerator_pu_architecture of accelerator_pu is

  -- Bit representation of one data word.

  subtype word_t is std_logic_vector(31 downto 0);

  -- Indexed storage for sample array.

  type sample_array_t is array(0 to 8) of std_logic_vector(63 downto 0);

  -- Working values for lhs.
  signal lhs         : word_t;
  signal rhs         : word_t;
  signal sizes       : word_t;
  signal mask        : word_t;
  signal data        : word_t;
  signal samples     : sample_array_t;
  signal operand_a   : std_logic_vector(63 downto 0);
  signal operand_b   : std_logic_vector(63 downto 0);
  signal sum         : std_logic_vector(63 downto 0);
  signal y_sample    : std_logic_vector(63 downto 0);
  signal y_out       : std_logic_vector(63 downto 0);
  signal value       : std_logic_vector(15 downto 0);
  signal enables     : std_logic_vector(18 downto 0);
  signal push        : std_logic_vector(8 downto 0);
  signal req         : std_logic_vector(8 downto 0);
  signal start_alu   : std_logic;
  signal start_ntm   : std_logic;
  signal running_ntm : std_logic;
  signal abort_op    : std_logic;
  signal subtract    : std_logic;
  signal busy        : std_logic;
  signal done        : std_logic;
  signal valid       : std_logic;
  signal core_rst_n  : std_logic;
  signal ntm_rst_n   : std_logic;
  signal ready_ntm   : std_logic;
  signal ready_alu   : std_logic;
  signal y_valid     : std_logic;
  signal slot        : integer range 0 to 8;
  signal sample_sel  : boolean;
  signal valid_sizes : boolean;
  signal next_valid  : boolean;
  signal next_sizes  : word_t;

begin

  -- Validate at START so BackBone can update dimensions in two transfers.
  next_sizes <= (sizes and not mask) or data;
  next_valid <= (unsigned(next_sizes(3 downto 0)) >= 1 and unsigned(next_sizes(3 downto 0)) <= 4) and
                (unsigned(next_sizes(7 downto 4)) >= 1 and unsigned(next_sizes(7 downto 4)) <= 4) and
                (unsigned(next_sizes(11 downto 8)) >= 1 and unsigned(next_sizes(11 downto 8)) <= 4) and
                (unsigned(next_sizes(15 downto 12)) >= 1 and unsigned(next_sizes(15 downto 12)) <= 4) and
                (unsigned(next_sizes(19 downto 16)) >= 1 and unsigned(next_sizes(19 downto 16)) <= 4) and
                (unsigned(next_sizes(23 downto 20)) >= 1 and unsigned(next_sizes(23 downto 20)) <= 4);

  irq        <= done;
  req(0)     <= enables(0) or enables(1);
  req(1)     <= enables(2) or enables(3) or enables(4);
  req(2)     <= enables(5) or enables(6);
  req(3)     <= enables(7) or enables(8);
  req(4)     <= enables(9) or enables(10) or enables(11);
  req(5)     <= enables(12);
  req(6)     <= enables(13);
  req(7)     <= enables(14) or enables(15) or enables(16);
  req(8)     <= enables(17) or enables(18);
  core_rst_n <= rst_n and not abort_op;
  ntm_rst_n  <= core_rst_n and busy and running_ntm;

  -- Replicate the lane logic for each configured index.

  gen_lanes : for i in 0 to 3 generate
    mask(8 * i + 7 downto 8 * i) <= (others => strb(i));
  end generate gen_lanes;

  data       <= wdata and mask;
  sample_sel <= addr(31 downto 7) = (31 downto 7 => '0') and
                unsigned(addr(6 downto 3)) >= 6 and unsigned(addr(6 downto 3)) <= 14;
  slot       <= to_integer(unsigned(addr(6 downto 3))) - 6 when
                  unsigned(addr(6 downto 3)) >= 6 and unsigned(addr(6 downto 3)) <= 14 else 0;

  -- Decode the selected operation and drive the corresponding outputs.
  p_decode : process (all)
  begin

    error <= addr(1) or addr(0);
    rdata <= (others => '0');

    case addr is

      when x"00000000" => rdata <= lhs;

      when x"00000004" => rdata <= rhs;

      when x"00000008" =>

        error <= not wr or (data(0) and busy);

        if (not ENABLE_ACCELERATOR_TOP or not valid_sizes) and data(0) = '1' and data(2) = '1' then
          error <= '1';
        end if;

      when x"0000000C" => rdata(2 downto 0) <= valid & busy & done; error <= wr;

      when x"00000010" => rdata(15 downto 0) <= value; error <= wr;

      when x"00000014" => rdata <= sizes; error <= wr and busy;

      when x"00000018" => error <= not wr or not running_ntm or not busy;

      when x"0000001C" => rdata(8 downto 0) <= req; error <= wr;

      when x"00000028" => rdata <= y_sample(31 downto 0); error <= wr;

      when x"0000002C" => rdata <= y_sample(63 downto 32); error <= wr;

      when others =>

        if sample_sel then
          if addr(2) = '1' then
            rdata <= samples(slot)(63 downto 32);
          else
            rdata <= samples(slot)(31 downto 0);
          end if;
        else
          error <= '1';
        end if;

    end case;

  end process p_decode;

  -- Handle the registers.
  p_registers : process (clk, rst_n)
  begin

    if rst_n = '0' then
      lhs         <= (others => '0');
      rhs         <= (others => '0');
      sizes       <= x"00222222";
      valid_sizes <= true;
      value       <= (others => '0');
      y_sample    <= (others => '0');
      samples     <= (others => (others => '0'));
      push        <= (others => '0');
      start_alu   <= '0';
      start_ntm   <= '0';
      running_ntm <= '0';
      abort_op    <= '0';
      subtract    <= '0';
      busy        <= '0';
      done        <= '0';
      valid       <= '0';
    elsif rising_edge(clk) then
      start_alu <= '0';
      start_ntm <= '0';
      abort_op  <= '0';
      push      <= (others => '0');

      if busy = '1' and running_ntm = '1' then
        if y_valid = '1' then
          y_sample <= y_out;
          valid    <= '1';
        end if;
      end if;
      if busy = '1' and ((running_ntm = '1' and ready_ntm = '1') or
                         (running_ntm = '0' and ready_alu = '1')) then
        if running_ntm = '0' then
          value <= sum(15 downto 0);
        end if;
        busy <= '0';
        done <= '1';
      end if;

      if access_en = '1' and wr = '1' and error = '0' then

        case addr is

          when x"00000000" => lhs <= (lhs and not mask) or data;

          when x"00000004" => rhs <= (rhs and not mask) or data;

          when x"00000008" =>

            if data(3) = '1' or data(4) = '1' or data(0) = '1' then
              done  <= '0';
              valid <= '0';
            end if;
            if data(4) = '1' then
              abort_op <= '1';
              busy     <= '0';
            elsif data(0) = '1' then
              running_ntm <= data(2);
              start_ntm   <= data(2);
              start_alu   <= not data(2);
              subtract    <= data(1);
              busy        <= '1';
            end if;

          when x"00000014" =>

            sizes       <= next_sizes;
            valid_sizes <= next_valid;

          when x"00000018" =>

            push <= data(8 downto 0) and req;

          when others =>

            if sample_sel then
              if addr(2) = '1' then
                samples(slot)(63 downto 32) <= (samples(slot)(63 downto 32) and not mask) or data;
              else
                samples(slot)(31 downto 0) <= (samples(slot)(31 downto 0) and not mask) or data;
              end if;
            end if;

        end case;

      end if;
    end if;

  end process p_registers;

  operand_a <= x"00000000" & lhs;
  operand_b <= x"00000000" & rhs;

  -- Connect the arithmetic to its local interface.
  arithmetic : entity work.accelerator_scalar_integer_adder
    port map (
      clk          => clk,
      rst          => core_rst_n,
      start        => start_alu,
      ready        => ready_alu,
      operation    => subtract,
      data_a_in    => operand_a,
      data_b_in    => operand_b,
      data_out     => sum,
      overflow_out => open
    );

  -- Select the NTM datapath when the accelerator is enabled.

  gen_ntm : if gen_enabled : ENABLE_ACCELERATOR_TOP generate

    -- Connect the core to its local interface.
    u_core : entity work.accelerator_top
      generic map (
        SIZE_T   => SIZE_T,
        USE_LSTM => USE_LSTM
      )
      port map (
        CLK            => clk,
        RST            => ntm_rst_n,
        START          => start_ntm,
        READY          => ready_ntm,
        W_IN_L_ENABLE  => push(0),
        W_IN_X_ENABLE  => push(0),
        W_OUT_L_ENABLE => enables(0),
        W_OUT_X_ENABLE => enables(1),
        K_IN_I_ENABLE  => push(1),
        K_IN_L_ENABLE  => push(1),
        K_IN_K_ENABLE  => push(1),
        K_OUT_I_ENABLE => enables(2),
        K_OUT_L_ENABLE => enables(3),
        K_OUT_K_ENABLE => enables(4),
        U_IN_L_ENABLE  => push(2),
        U_IN_P_ENABLE  => push(2),
        U_OUT_L_ENABLE => enables(5),
        U_OUT_P_ENABLE => enables(6),
        V_IN_L_ENABLE  => push(3),
        V_IN_S_ENABLE  => push(3),
        V_OUT_L_ENABLE => enables(7),
        V_OUT_S_ENABLE => enables(8),
        D_IN_I_ENABLE  => push(4),
        D_IN_L_ENABLE  => push(4),
        D_IN_M_ENABLE  => push(4),
        D_OUT_I_ENABLE => enables(9),
        D_OUT_L_ENABLE => enables(10),
        D_OUT_M_ENABLE => enables(11),
        B_IN_ENABLE    => push(5),
        B_OUT_ENABLE   => enables(12),
        X_IN_ENABLE    => push(6),
        X_OUT_ENABLE   => enables(13),
        P_IN_I_ENABLE  => push(7),
        P_IN_Y_ENABLE  => push(7),
        P_IN_K_ENABLE  => push(7),
        P_OUT_I_ENABLE => enables(14),
        P_OUT_Y_ENABLE => enables(15),
        P_OUT_K_ENABLE => enables(16),
        Q_IN_Y_ENABLE  => push(8),
        Q_IN_L_ENABLE  => push(8),
        Q_OUT_Y_ENABLE => enables(17),
        Q_OUT_L_ENABLE => enables(18),
        Y_OUT_ENABLE   => y_valid,
        SIZE_X_IN      => sizes(3 downto 0),
        SIZE_Y_IN      => sizes(7 downto 4),
        SIZE_N_IN      => sizes(11 downto 8),
        SIZE_W_IN      => sizes(15 downto 12),
        SIZE_L_IN      => sizes(19 downto 16),
        SIZE_R_IN      => sizes(23 downto 20),
        W_IN           => samples(0),
        K_IN           => samples(1),
        U_IN           => samples(2),
        V_IN           => samples(3),
        D_IN           => samples(4),
        B_IN           => samples(5),
        X_IN           => samples(6),
        P_IN           => samples(7),
        Q_IN           => samples(8),
        Y_OUT          => y_out
      );

  else gen_disabled : generate
    ready_ntm <= '0';
    y_valid   <= '0';
    enables   <= (others => '0');
    y_out     <= (others => '0');
  end generate gen_ntm;

end architecture accelerator_pu_architecture;
