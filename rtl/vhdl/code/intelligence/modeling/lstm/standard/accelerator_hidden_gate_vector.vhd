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
  use work.accelerator_arithmetic_vhdl_pkg.all;
  use work.accelerator_math_vhdl_pkg.all;

-- Control the hidden gate vector operation through the START and READY handshake.

entity accelerator_hidden_gate_vector is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the hidden gate vector.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the hidden gate vector.
    start : in    std_logic;
    ready : out   std_logic;

    s_in_enable : in    std_logic; -- for l in 0 to L-1
    o_in_enable : in    std_logic; -- for l in 0 to L-1

    s_out_enable : out   std_logic; -- for l in 0 to L-1
    o_out_enable : out   std_logic; -- for l in 0 to L-1

    h_out_enable : out   std_logic; -- for l in 0 to L-1

    -- DATA
    -- Size of dimension L.
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the S channel.
    s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    o_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the H channel.
    h_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_hidden_gate_vector;

-- Internal datapath and control for the hidden gate vector.

architecture accelerator_hidden_gate_vector_architecture of accelerator_hidden_gate_vector is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Inputs:
  -- S_IN [L]
  -- O_IN [L]

  -- Outputs:
  -- H_OUT [L]

  -- States:
  -- INPUT_S_STATE, CLEAN_IN_S_STATE
  -- INPUT_O_STATE, CLEAN_IN_O_STATE

  -- OUTPUT_L_STATE, CLEAN_OUT_L_STATE

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine
  -- Input

  -- Legal phases of the controller in sequence.

  type controller_in_fsm_t is (
    STATE_STARTER, -- STEP 0
    STATE_INPUT,   -- STEP 1
    STATE_CLEAN    -- STEP 2
  );

  -- Ops

  -- Legal phases of the controller vector tanh sequence.

  type controller_vector_tanh_fsm_t is (
    STATE_STARTER_VECTOR_TANH, -- STEP 0
    STATE_INPUT_VECTOR_TANH,   -- STEP 2
    STATE_CLEAN_VECTOR_TANH    -- STEP 4
  );

  -- Legal phases of the controller vector float multiplier sequence.

  type controller_vector_float_multiplier_fsm_t is (
    STATE_STARTER_VECTOR_FLOAT_MULTIPLIER, -- STEP 0
    STATE_INPUT_VECTOR_FLOAT_MULTIPLIER,   -- STEP 2
    STATE_CLEAN_VECTOR_FLOAT_MULTIPLIER    -- STEP 4
  );

  -- Output

  -- Legal phases of the controller h output sequence.

  type controller_h_out_fsm_t is (
    STATE_STARTER_H_OUT, -- STEP 0
    STATE_CLEAN_H_OUT_L, -- STEP 1
    STATE_OUTPUT_H_OUT_L -- STEP 2
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  -- Input
  -- Current phase of the controller in.
  signal controller_in_fsm_int : controller_in_fsm_t;

  -- Ops
  -- Current phase of the controller vector tanh.
  signal controller_vector_tanh_fsm_int             : controller_vector_tanh_fsm_t;
  signal controller_vector_float_multiplier_fsm_int : controller_vector_float_multiplier_fsm_t;

  -- Output
  -- Current phase of the controller h output.
  signal controller_h_out_fsm_int : controller_h_out_fsm_t;

  -- Buffer
  -- Input
  -- Working values for vector s input internal.
  signal vector_s_in_int : vector_buffer_t;
  signal vector_o_in_int : vector_buffer_t;

  -- Ops
  -- Local storage for vector operation internal.
  signal vector_operation_int : vector_buffer_t;

  -- Output
  -- Local storage for vector h output internal.
  signal vector_h_out_int : vector_buffer_t;

  -- Control Internal - Index
  -- Input
  -- Position counters for l input loop.
  signal index_l_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Ops
  -- Position counters for vector tanh loop.
  signal index_vector_tanh_loop             : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_vector_float_multiplier_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Output
  -- Position counters for l h output loop.
  signal index_l_h_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Control Internal - Enable
  -- Input
  -- Enable transfers on the data s in path.
  signal data_s_in_enable_int : std_logic;
  signal data_o_in_enable_int : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_enable_int : std_logic;

  -- Ops
  -- Enable transfers on the data vector float multiplier path.
  signal data_vector_float_multiplier_enable_int : std_logic;
  signal data_vector_tanh_enable_int             : std_logic;

  -- VECTOR MULTIPLIER
  -- CONTROL
  -- Request and completion handshake for the vector float multiplier.
  signal start_vector_float_multiplier : std_logic;
  signal ready_vector_float_multiplier : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_enable_vector_float_multiplier : std_logic;
  signal data_b_in_enable_vector_float_multiplier : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_float_multiplier : std_logic;

  -- DATA
  -- Dimension limits for the hidden gate vector.
  signal size_in_vector_float_multiplier   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_float_multiplier  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR TANH
  -- CONTROL
  -- Request and completion handshake for the vector tanh.
  signal start_vector_tanh : std_logic;
  signal ready_vector_tanh : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_enable_vector_tanh : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_tanh : std_logic;

  -- DATA
  -- Dimension limits for the hidden gate vector.
  signal size_in_vector_tanh  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_tanh  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_tanh : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- h(t;l) = o(t;l) o tanh(s(t;l))

  -- h(t=0;l) = 0; h(t;l=0) = 0

  -- INPUT CONTROL
  p_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      s_out_enable <= '0';
      o_out_enable <= '0';

      -- Control Internal
      index_l_in_loop <= ZERO_CONTROL;

      data_s_in_enable_int <= '0';
      data_o_in_enable_int <= '0';

      data_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_in_fsm_int is

        when STATE_STARTER => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            s_out_enable <= '1';
            o_out_enable <= '1';

            -- Control Internal
            index_l_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= '0';
            data_o_in_enable_int <= '0';

            data_in_enable_int <= '0';

            -- FSM Control
            controller_in_fsm_int <= STATE_INPUT;
          else
            -- Control Outputs
            s_out_enable <= '0';
            o_out_enable <= '0';
          end if;

        when STATE_INPUT => -- STEP 1 s,o

          if (s_in_enable = '1') then
            -- Data Inputs
            vector_s_in_int(to_integer(unsigned(index_l_in_loop))) <= s_in;

            -- Control Internal
            data_s_in_enable_int <= '1';
          end if;

          if (o_in_enable = '1') then
            -- Data Inputs
            vector_o_in_int(to_integer(unsigned(index_l_in_loop))) <= o_in;

            -- Control Internal
            data_o_in_enable_int <= '1';
          end if;

          -- Control Outputs
          s_out_enable <= '0';
          o_out_enable <= '0';

          if (data_s_in_enable_int = '1' and data_o_in_enable_int = '1') then
            -- Control Internal
            data_s_in_enable_int <= '0';
            data_o_in_enable_int <= '0';

            -- FSM Control
            controller_in_fsm_int <= STATE_CLEAN;
          end if;

        when STATE_CLEAN => -- STEP 2

          if (unsigned(index_l_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            s_out_enable <= '1';
            o_out_enable <= '1';

            -- Control Internal
            index_l_in_loop <= ZERO_CONTROL;

            data_in_enable_int <= '1';

            -- FSM Control
            controller_in_fsm_int <= STATE_STARTER;
          elsif (unsigned(index_l_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            s_out_enable <= '1';
            o_out_enable <= '1';

            -- Control Internal
            index_l_in_loop <= std_logic_vector(unsigned(index_l_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_in_fsm_int <= STATE_INPUT;
          end if;

        when others =>

          -- FSM Control
          controller_in_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_in_fsm;

  -- OPS CONTROL
  p_vector_tanh_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      data_in_enable_vector_tanh <= '0';

      data_vector_tanh_enable_int <= '0';

      index_vector_tanh_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_vector_tanh_fsm_int is

        when STATE_STARTER_VECTOR_TANH => -- STEP 0

          -- Control Internal
          data_in_enable_vector_tanh <= '0';

          data_vector_tanh_enable_int <= '0';

          if (data_s_in_enable_int = '1') then
            -- Data Inputs
            size_in_vector_tanh <= size_l_in;

            -- Control Internal
            index_vector_tanh_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_vector_tanh_fsm_int <= STATE_INPUT_VECTOR_TANH;
          end if;

        when STATE_INPUT_VECTOR_TANH => -- STEP 5

          -- Data Inputs
          data_in_vector_tanh <= vector_operation_int(to_integer(unsigned(index_vector_tanh_loop)));

          -- Control Internal
          if (unsigned(index_vector_tanh_loop) = unsigned(ZERO_CONTROL) and unsigned(index_vector_tanh_loop) = unsigned(ZERO_CONTROL)) then
            start_vector_tanh <= '1';
          end if;

          data_in_enable_vector_tanh <= '1';

          -- FSM Control
          controller_vector_tanh_fsm_int <= STATE_CLEAN_VECTOR_TANH;

        when STATE_CLEAN_VECTOR_TANH => -- STEP 7

          if (data_out_enable_vector_tanh = '1' and data_out_enable_vector_tanh = '1') then
            if (unsigned(index_vector_tanh_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_tanh_loop))) <= data_out_vector_tanh;

              -- Control Internal
              data_vector_tanh_enable_int <= '1';

              index_vector_tanh_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_vector_tanh_fsm_int <= STATE_STARTER_VECTOR_TANH;
            elsif (unsigned(index_vector_tanh_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_tanh_loop))) <= data_out_vector_tanh;

              -- Control Internal
              index_vector_tanh_loop <= std_logic_vector(unsigned(index_vector_tanh_loop) + unsigned(ONE_CONTROL));

              -- FSM Control
              controller_vector_tanh_fsm_int <= STATE_INPUT_VECTOR_TANH;
            end if;
          else
            -- Control Internal
            start_vector_tanh <= '0';

            data_in_enable_vector_tanh <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_vector_tanh_fsm_int <= STATE_STARTER_VECTOR_TANH;

      end case;

    end if;

  end process p_vector_tanh_fsm;

  -- Sequence the vector float multiplier state machine.
  p_vector_float_multiplier_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      data_a_in_enable_vector_float_multiplier <= '0';
      data_b_in_enable_vector_float_multiplier <= '0';

      data_vector_float_multiplier_enable_int <= '0';

      index_vector_float_multiplier_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_vector_float_multiplier_fsm_int is

        when STATE_STARTER_VECTOR_FLOAT_MULTIPLIER => -- STEP 0

          -- Control Internal
          data_a_in_enable_vector_float_multiplier <= '0';
          data_b_in_enable_vector_float_multiplier <= '0';

          data_vector_float_multiplier_enable_int <= '0';

          if (data_o_in_enable_int = '1' and data_vector_tanh_enable_int = '1') then
            -- Data Inputs
            size_in_vector_float_multiplier <= size_l_in;

            -- Control Internal
            index_vector_float_multiplier_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_vector_float_multiplier_fsm_int <= STATE_INPUT_VECTOR_FLOAT_MULTIPLIER;
          end if;

        when STATE_INPUT_VECTOR_FLOAT_MULTIPLIER => -- STEP 5

          -- Data Inputs
          data_a_in_vector_float_multiplier <= vector_operation_int(to_integer(unsigned(index_vector_float_multiplier_loop)));
          data_b_in_vector_float_multiplier <= vector_operation_int(to_integer(unsigned(index_vector_float_multiplier_loop)));

          -- Control Internal
          if (unsigned(index_vector_float_multiplier_loop) = unsigned(ZERO_CONTROL) and unsigned(index_vector_float_multiplier_loop) = unsigned(ZERO_CONTROL)) then
            start_vector_float_multiplier <= '1';
          end if;

          data_a_in_enable_vector_float_multiplier <= '1';
          data_b_in_enable_vector_float_multiplier <= '1';

          -- FSM Control
          controller_vector_float_multiplier_fsm_int <= STATE_CLEAN_VECTOR_FLOAT_MULTIPLIER;

        when STATE_CLEAN_VECTOR_FLOAT_MULTIPLIER => -- STEP 7

          if (data_out_enable_vector_float_multiplier = '1' and data_out_enable_vector_float_multiplier = '1') then
            if (unsigned(index_vector_float_multiplier_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_float_multiplier_loop))) <= data_out_vector_float_multiplier;

              -- Control Internal
              data_vector_float_multiplier_enable_int <= '1';

              index_vector_float_multiplier_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_vector_float_multiplier_fsm_int <= STATE_STARTER_VECTOR_FLOAT_MULTIPLIER;
            elsif (unsigned(index_vector_float_multiplier_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_float_multiplier_loop))) <= data_out_vector_float_multiplier;

              -- Control Internal
              index_vector_float_multiplier_loop <= std_logic_vector(unsigned(index_vector_float_multiplier_loop) + unsigned(ONE_CONTROL));

              -- FSM Control
              controller_vector_float_multiplier_fsm_int <= STATE_INPUT_VECTOR_FLOAT_MULTIPLIER;
            end if;
          else
            -- Control Internal
            start_vector_float_multiplier <= '0';

            data_a_in_enable_vector_float_multiplier <= '0';
            data_b_in_enable_vector_float_multiplier <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_vector_float_multiplier_fsm_int <= STATE_STARTER_VECTOR_FLOAT_MULTIPLIER;

      end case;

    end if;

  end process p_vector_float_multiplier_fsm;

  -- OUTPUT CONTROL
  p_h_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      h_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      h_out_enable <= '0';

      -- Control Internal
      index_l_h_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_h_out_fsm_int is

        when STATE_STARTER_H_OUT => -- STEP 0

          if (data_in_enable_int = '1') then
            -- Data Internal

            -- Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end if;

        when STATE_CLEAN_H_OUT_L => -- STEP 1

          -- Control Outputs
          h_out_enable <= '0';

          -- FSM Control
          controller_h_out_fsm_int <= STATE_OUTPUT_H_OUT_L;

        when STATE_OUTPUT_H_OUT_L => -- STEP 2

          if (unsigned(index_l_h_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            h_out <= vector_h_out_int(to_integer(unsigned(index_l_h_out_loop)));

            -- Control Outputs
            ready <= '1';

            h_out_enable <= '1';

            -- Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_h_out_fsm_int <= STATE_STARTER_H_OUT;
          elsif (unsigned(index_l_h_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            h_out <= vector_h_out_int(to_integer(unsigned(index_l_h_out_loop)));

            -- Control Outputs
            h_out_enable <= '1';

            -- Control Internal
            index_l_h_out_loop <= std_logic_vector(unsigned(index_l_h_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end if;

        when others =>

          -- FSM Control
          controller_h_out_fsm_int <= STATE_STARTER_H_OUT;

      end case;

    end if;

  end process p_h_out_fsm;

  -- VECTOR MULTIPLIER
  vector_float_multiplier : accelerator_vector_float_multiplier
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_vector_float_multiplier,
      ready => ready_vector_float_multiplier,

      DATA_A_IN_ENABLE => data_a_in_enable_vector_float_multiplier,
      DATA_B_IN_ENABLE => data_b_in_enable_vector_float_multiplier,

      DATA_OUT_ENABLE => data_out_enable_vector_float_multiplier,

      -- DATA
      SIZE_IN   => size_in_vector_float_multiplier,
      DATA_A_IN => data_a_in_vector_float_multiplier,
      DATA_B_IN => data_b_in_vector_float_multiplier,
      DATA_OUT  => data_out_vector_float_multiplier
    );

  -- VECTOR TANH
  vector_tanh_function : accelerator_vector_tanh_function
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_vector_tanh,
      ready => ready_vector_tanh,

      DATA_IN_ENABLE => data_in_enable_vector_tanh,

      DATA_OUT_ENABLE => data_out_enable_vector_tanh,

      -- DATA
      SIZE_IN  => size_in_vector_tanh,
      DATA_IN  => data_in_vector_tanh,
      DATA_OUT => data_out_vector_tanh
    );

end architecture accelerator_hidden_gate_vector_architecture;
