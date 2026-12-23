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
  use work.ntm_accelerator_vectors_pkg.all;

-- One head and one row, W=3. Check both memory readout and controller output.
-- op=0: V[0]=a, P[0]=b, Y=a*b/2. op=1: B=b, Q=a, Y=a*sigmoid(b).
-- Define the expected responses and stimulus for the intelligence tests.
package ntm_accelerator_intelligence_data_pkg is

  constant TOLERANCE : natural := 2048;  -- Binary64 ulps after repeated squaring.

  -- Each entry pairs a request with the expected result and status flag.
  -- a=0 selects four LSTM updates. N=2, W=1, V=D=P=Q=1, B=b, Y=R+H.
  -- Gamma is the previous hidden value. Both shift entries are equal, so
  -- causal convolution produces distinct slot weights after reset.
  -- op=1, a=0 selects W[2,3] with X=[1,0,0], Q=[0,1] or a two-slot read.
  constant VECTORS : vector_array_t := ((('0', x"3FF0000000000000", x"3FF0000000000000"), (x"3FE0000000000000", '0')), (('0', x"BFE0000000000000", x"4000000000000000"), (x"BFE0000000000000", '0')), (('0', x"3FD0000000000000", x"BFF8000000000000"), (x"BFC8000000000000", '0')), (('0', x"BFF0000000000000", x"BFD0000000000000"), (x"3FC0000000000000", '0')), (('0', x"4000000000000000", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"3FF0000000000000", x"3FF0000000000000"), (x"3FE764D4F5D5A2BD", '0')), (('1', x"BFE0000000000000", x"4000000000000000"), (x"BFDC2F7D5A8A79C9", '0')), (('1', x"3FD0000000000000", x"BFF8000000000000"), (x"3FA759B8355A1BB0", '0')), (('1', x"BFF0000000000000", x"BFD0000000000000"), (x"BFDC054CDA8768FA", '0')), (('1', x"4000000000000000", x"0000000000000000"), (x"3FF0000000000000", '0')), (('0', x"0000000000000000", x"3FE0000000000000"), (x"3FFB410E1A3558B2", '0')), (('0', x"0000000000000000", x"3FD0000000000000"), (x"3FF8D656B31E5026", '0')), (('1', x"0000000000000000", x"0000000000000000"), (x"3FEC2F7D5A8A79C9", '0')), (('1', x"0000000000000000", x"3FF0000000000000"), (x"3FD0000000000000", '0')));

end package ntm_accelerator_intelligence_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;

-- Bind the intelligence stimulus and response signals to the design under test.

entity ntm_accelerator_intelligence_design is
  port (
    -- Clock, reset and transfer signals for the NTM accelerator intelligence design.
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
end entity ntm_accelerator_intelligence_design;

-- Simulation logic for the NTM accelerator intelligence design.

architecture sim of ntm_accelerator_intelligence_design is

  -- Encoded unit value and associated constants.
  constant ONE  : std_logic_vector(63 downto 0) := x"3FF0000000000000";
  constant ZERO : std_logic_vector(63 downto 0) := (others => '0');

  -- Controller selection, completion and input data signals.
  signal recurrent  : std_logic;
  signal lstm_valid : std_logic;
  signal lstm_done  : std_logic;
  signal fnn_y      : std_logic_vector(63 downto 0);
  signal lstm_y     : std_logic_vector(63 downto 0);
  signal valid      : std_logic;
  signal complete   : std_logic;
  signal v_req      : std_logic;
  signal p_req      : std_logic;
  signal v_seen     : std_logic;
  signal p_seen     : std_logic;
  signal v_data     : std_logic_vector(63 downto 0);
  signal p_data     : std_logic_vector(63 downto 0);
  signal b_data     : std_logic_vector(63 downto 0);
  signal q_data     : std_logic_vector(63 downto 0);

  -- Select the matrix or read test and track the data requests.
  signal matrix_case : boolean;
  signal read_case   : boolean;
  signal w_req       : std_logic;
  signal row_req     : std_logic;
  signal x_req       : std_logic;
  signal q_req       : std_logic;
  signal x_seen      : std_logic;
  signal q_seen      : std_logic;
  signal w_index     : natural range 0 to 6;
  signal w_data      : std_logic_vector(63 downto 0);
  signal x_data      : std_logic_vector(63 downto 0);
  signal dim_x       : std_logic_vector(3 downto 0);
  signal dim_l       : std_logic_vector(3 downto 0);
  signal dim_n       : std_logic_vector(3 downto 0);
  signal dim_w       : std_logic_vector(3 downto 0);

begin

  matrix_case <= op = '1' and a = ZERO and b = ZERO;
  read_case   <= op = '1' and a = ZERO and b = ONE;
  dim_x       <= x"3" when matrix_case else x"1";
  dim_l       <= x"2" when matrix_case else x"1";
  dim_n       <= x"2" when read_case else x"1";
  dim_w       <= x"1" when read_case else x"3";
  -- W is streamed in row order as [0,1,0,2,0,0].
  w_data    <= ONE when matrix_case and w_index = 1 else
               x"4000000000000000" when matrix_case and w_index = 3 else ZERO;
  x_data    <= ONE when matrix_case and x_seen = '0' else ZERO;
  v_data    <= ONE when read_case and v_seen = '0' else a when op = '0' and v_seen = '0' else ZERO;
  p_data    <= ONE when read_case and p_seen = '0' else b when op = '0' and p_seen = '0' else ZERO;
  b_data    <= b when op = '1' and a /= ZERO else ZERO;
  q_data    <= ONE when matrix_case and q_seen = '1' else a when op = '1' else ZERO;
  recurrent <= '1' when op = '0' and a = x"0000000000000000" else '0';
  ready     <= lstm_done when recurrent = '1' else complete;
  result    <= lstm_y when recurrent = '1' else fnn_y;
  flag      <= '0';

  -- Handle the check frame.
  p_check_frame : process (clk)
  begin

    if rising_edge(clk) then
      if rst_n = '0' or start = '1' then
        w_index <= 0;
        x_seen  <= '0';
        q_seen  <= '0';
        v_seen  <= '0';
        p_seen  <= '0';
      else
        if w_req = '1' then
          if matrix_case then
            -- Check row request w index w index row request w index w index during simulation.
            a_row_req_w_index_w_index_row_req_w_index_w_index : assert (row_req = '1' and (w_index = 0 or w_index = 3)) or (row_req = '0' and w_index /= 0 and w_index /= 3) report "W row boundary" severity failure;
          end if;
          w_index <= w_index + 1;
        end if;
        if x_req = '1' then x_seen <= '1'; end if;
        if q_req = '1' then q_seen <= '1'; end if;
        if complete = '1' and matrix_case then
          -- Check w_index against its expected value.
          a_w_index : assert w_index = 6 report "W sample count" severity failure;
        end if;
        if ready = '1' then report "NTM_Y " & to_hstring(result); end if;
        if v_req = '1' then v_seen <= '1'; end if;
        if p_req = '1' then p_seen <= '1'; end if;
        -- Check complete against its expected value.
        a_complete_valid_lstm_done_lstm_valid : assert complete = valid and lstm_done = lstm_valid report "Expected one valid Y at completion" severity failure;
      end if;
    end if;

  end process p_check_frame;

  -- Connect the design under test to the verification signals.
  u_dut : entity work.accelerator_top port map (
      CLK            => clk,
      RST            => rst_n,
      START          => start and not recurrent,
      ready          => complete,
      W_IN_L_ENABLE  => '1',
      W_OUT_L_ENABLE => row_req,
      W_IN_X_ENABLE  => '1',
      W_OUT_X_ENABLE => w_req,
      K_IN_I_ENABLE  => '1',
      K_OUT_I_ENABLE => open,
      K_IN_L_ENABLE  => '1',
      K_OUT_L_ENABLE => open,
      K_IN_K_ENABLE  => '1',
      K_OUT_K_ENABLE => open,
      U_IN_L_ENABLE  => '1',
      U_OUT_L_ENABLE => open,
      U_IN_P_ENABLE  => '1',
      U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE  => '1',
      V_OUT_L_ENABLE => open,
      V_IN_S_ENABLE  => '1',
      V_OUT_S_ENABLE => v_req,
      D_IN_I_ENABLE  => '1',
      D_OUT_I_ENABLE => open,
      D_IN_L_ENABLE  => '1',
      D_OUT_L_ENABLE => open,
      D_IN_M_ENABLE  => '1',
      D_OUT_M_ENABLE => open,
      B_IN_ENABLE    => '1',
      B_OUT_ENABLE   => open,
      X_IN_ENABLE    => '1',
      X_OUT_ENABLE   => x_req,
      P_IN_I_ENABLE  => '1',
      P_OUT_I_ENABLE => open,
      P_IN_Y_ENABLE  => '1',
      P_OUT_Y_ENABLE => open,
      P_IN_K_ENABLE  => '1',
      P_OUT_K_ENABLE => p_req,
      Q_IN_Y_ENABLE  => '1',
      Q_OUT_Y_ENABLE => open,
      Q_IN_L_ENABLE  => '1',
      Q_OUT_L_ENABLE => q_req,
      SIZE_X_IN      => dim_x,
      SIZE_Y_IN      => x"1",
      SIZE_N_IN      => dim_n,
      SIZE_W_IN      => dim_w,
      SIZE_L_IN      => dim_l,
      SIZE_R_IN      => x"1",
      W_IN           => w_data,
      K_IN           => (others => '0'),
      U_IN           => (others => '0'),
      V_IN           => v_data,
      D_IN           => (others => '0'),
      B_IN           => b_data,
      X_IN           => x_data,
      P_IN           => p_data,
      Q_IN           => q_data,
      Y_OUT_ENABLE   => valid,
      Y_OUT          => fnn_y
    );

  -- Connect the LSTM design under test to its local interface.
  u_lstm_dut : entity work.accelerator_top
    generic map (
      SIZE_T   => 5,
      USE_LSTM => true
    )
    port map (
      CLK            => clk,
      RST            => rst_n,
      START          => start and recurrent,
      ready          => lstm_done,
      W_IN_L_ENABLE  => '1',
      W_OUT_L_ENABLE => open,
      W_IN_X_ENABLE  => '1',
      W_OUT_X_ENABLE => open,
      K_IN_I_ENABLE  => '1',
      K_OUT_I_ENABLE => open,
      K_IN_L_ENABLE  => '1',
      K_OUT_L_ENABLE => open,
      K_IN_K_ENABLE  => '1',
      K_OUT_K_ENABLE => open,
      U_IN_L_ENABLE  => '1',
      U_OUT_L_ENABLE => open,
      U_IN_P_ENABLE  => '1',
      U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE  => '1',
      V_OUT_L_ENABLE => open,
      V_IN_S_ENABLE  => '1',
      V_OUT_S_ENABLE => open,
      D_IN_I_ENABLE  => '1',
      D_OUT_I_ENABLE => open,
      D_IN_L_ENABLE  => '1',
      D_OUT_L_ENABLE => open,
      D_IN_M_ENABLE  => '1',
      D_OUT_M_ENABLE => open,
      B_IN_ENABLE    => '1',
      B_OUT_ENABLE   => open,
      X_IN_ENABLE    => '1',
      X_OUT_ENABLE   => open,
      P_IN_I_ENABLE  => '1',
      P_OUT_I_ENABLE => open,
      P_IN_Y_ENABLE  => '1',
      P_OUT_Y_ENABLE => open,
      P_IN_K_ENABLE  => '1',
      P_OUT_K_ENABLE => open,
      Q_IN_Y_ENABLE  => '1',
      Q_OUT_Y_ENABLE => open,
      Q_IN_L_ENABLE  => '1',
      Q_OUT_L_ENABLE => open,
      SIZE_X_IN      => x"1",
      SIZE_Y_IN      => x"1",
      SIZE_N_IN      => x"2",
      SIZE_W_IN      => x"1",
      SIZE_L_IN      => x"1",
      SIZE_R_IN      => x"1",
      W_IN           => (others => '0'),
      K_IN           => (others => '0'),
      U_IN           => (others => '0'),
      V_IN           => x"3FF0000000000000",
      D_IN           => x"3FF0000000000000",
      B_IN           => b,
      X_IN           => (others => '0'),
      P_IN           => x"3FF0000000000000",
      Q_IN           => x"3FF0000000000000",
      Y_OUT_ENABLE   => lstm_valid,
      Y_OUT          => lstm_y
    );

end architecture sim;
