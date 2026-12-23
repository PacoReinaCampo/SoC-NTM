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

-- Control the state gate vector operation through the START and READY handshake.

entity accelerator_state_gate_vector is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the state gate vector.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the state gate vector.
    start : in    std_logic;
    ready : out   std_logic;

    i_in_enable : in    std_logic; -- for l in 0 to L-1
    f_in_enable : in    std_logic; -- for l in 0 to L-1
    a_in_enable : in    std_logic; -- for l in 0 to L-1

    i_out_enable : out   std_logic; -- for l in 0 to L-1
    f_out_enable : out   std_logic; -- for l in 0 to L-1
    a_out_enable : out   std_logic; -- for l in 0 to L-1

    s_in_enable : in    std_logic; -- for l in 0 to L-1

    s_out_enable : out   std_logic; -- for l in 0 to L-1

    -- DATA
    -- Size of dimension L.
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the S channel.
    s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    f_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the S channel.
    s_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_state_gate_vector;

-- Internal datapath and control for the state gate vector.

architecture accelerator_state_gate_vector_architecture of accelerator_state_gate_vector is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Inputs:
  -- A_IN [L]
  -- I_IN [L]
  -- F_IN [L]
  -- S_IN [L]

  -- Outputs:
  -- S_OUT [L]

  -- States:
  -- INPUT_L_STATE, CLEAN_IN_L_STATE

  -- OUTPUT_L_STATE, CLEAN_OUT_L_STATE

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

  -- Legal phases of the controller first vector float multiplier sequence.

  type controller_first_vector_float_multiplier_fsm_t is (
    STATE_STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER, -- STEP 0
    STATE_INPUT_FIRST_VECTOR_FLOAT_MULTIPLIER,   -- STEP 2
    STATE_CLEAN_FIRST_VECTOR_FLOAT_MULTIPLIER    -- STEP 4
  );

  -- Legal phases of the controller second vector float multiplier sequence.

  type controller_second_vector_float_multiplier_fsm_t is (
    STATE_STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER, -- STEP 0
    STATE_INPUT_SECOND_VECTOR_FLOAT_MULTIPLIER,   -- STEP 2
    STATE_CLEAN_SECOND_VECTOR_FLOAT_MULTIPLIER    -- STEP 4
  );

  -- Legal phases of the controller vector float adder sequence.

  type controller_vector_float_adder_fsm_t is (
    STATE_STARTER_VECTOR_FLOAT_ADDER, -- STEP 0
    STATE_INPUT_VECTOR_FLOAT_ADDER,   -- STEP 2
    STATE_CLEAN_VECTOR_FLOAT_ADDER    -- STEP 4
  );

  -- Output

  -- Legal phases of the controller s output sequence.

  type controller_s_out_fsm_t is (
    STATE_STARTER_S_OUT, -- STEP 0
    STATE_CLEAN_S_OUT_L, -- STEP 1
    STATE_OUTPUT_S_OUT_L -- STEP 2
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  -- Input
  -- Current phase of the controller in.
  signal controller_in_fsm_int : controller_in_fsm_t;

  -- Ops
  -- Current phase of the controller first vector float multiplier.
  signal controller_first_vector_float_multiplier_fsm_int  : controller_first_vector_float_multiplier_fsm_t;
  signal controller_second_vector_float_multiplier_fsm_int : controller_second_vector_float_multiplier_fsm_t;
  signal controller_vector_float_adder_fsm_int             : controller_vector_float_adder_fsm_t;

  -- Output
  -- Current phase of the controller s output.
  signal controller_s_out_fsm_int : controller_s_out_fsm_t;

  -- Buffer
  -- Input
  -- Working values for vector s input internal.
  signal vector_s_in_int : vector_buffer_t;
  signal vector_i_in_int : vector_buffer_t;
  signal vector_f_in_int : vector_buffer_t;
  signal vector_a_in_int : vector_buffer_t;

  -- Ops
  -- Local storage for vector operation internal.
  signal vector_operation_int : vector_buffer_t;

  -- Output
  -- Local storage for vector s output internal.
  signal vector_s_out_int : vector_buffer_t;

  -- Control Internal - Index
  -- Input
  -- Position counters for l input loop.
  signal index_l_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Ops
  -- Position counters for vector float multiplier loop.
  signal index_vector_float_multiplier_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_vector_float_adder_loop      : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Output
  -- Position counters for l s output loop.
  signal index_l_s_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Control Internal - Enable
  -- Input
  -- Enable transfers on the data s in path.
  signal data_s_in_enable_int : std_logic;
  signal data_i_in_enable_int : std_logic;
  signal data_f_in_enable_int : std_logic;
  signal data_a_in_enable_int : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_enable_int : std_logic;

  -- Ops
  -- Enable transfers on the data first vector float multiplier path.
  signal data_first_vector_float_multiplier_enable_int  : std_logic;
  signal data_second_vector_float_multiplier_enable_int : std_logic;
  signal data_vector_float_adder_enable_int             : std_logic;

  -- VECTOR ADDER
  -- CONTROL
  -- Request and completion handshake for the vector float adder.
  signal start_vector_float_adder : std_logic;
  signal ready_vector_float_adder : std_logic;

  -- Operation selector for the vector float adder.
  signal operation_vector_float_adder : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_enable_vector_float_adder : std_logic;
  signal data_b_in_enable_vector_float_adder : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_float_adder : std_logic;

  -- DATA
  -- Dimension limits for the state gate vector.
  signal size_in_vector_float_adder   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_float_adder  : std_logic_vector(DATA_SIZE - 1 downto 0);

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
  -- Dimension limits for the state gate vector.
  signal size_in_vector_float_multiplier   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_float_multiplier  : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)

  -- s(t=0;l) = 0

  -- INPUT CONTROL
  p_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      s_out_enable <= '0';
      i_out_enable <= '0';
      f_out_enable <= '0';
      a_out_enable <= '0';

      -- Control Internal
      index_l_in_loop <= ZERO_CONTROL;

      data_s_in_enable_int <= '0';
      data_i_in_enable_int <= '0';
      data_f_in_enable_int <= '0';
      data_a_in_enable_int <= '0';

      data_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_in_fsm_int is

        when STATE_STARTER => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            s_out_enable <= '1';
            i_out_enable <= '1';
            f_out_enable <= '1';
            a_out_enable <= '1';

            -- Control Internal
            index_l_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= '0';
            data_i_in_enable_int <= '0';
            data_f_in_enable_int <= '0';
            data_a_in_enable_int <= '0';

            data_in_enable_int <= '0';

            -- FSM Control
            controller_in_fsm_int <= STATE_INPUT;
          else
            -- Control Outputs
            s_out_enable <= '0';
            i_out_enable <= '0';
            f_out_enable <= '0';
            a_out_enable <= '0';
          end if;

        when STATE_INPUT => -- STEP 1 i,f,a

          if (s_in_enable = '1') then
            -- Data Inputs
            vector_s_in_int(to_integer(unsigned(index_l_in_loop))) <= s_in;

            -- Control Internal
            data_s_in_enable_int <= '1';
          end if;

          if (i_in_enable = '1') then
            -- Data Inputs
            vector_i_in_int(to_integer(unsigned(index_l_in_loop))) <= i_in;

            -- Control Internal
            data_i_in_enable_int <= '1';
          end if;

          if (f_in_enable = '1') then
            -- Data Inputs
            vector_f_in_int(to_integer(unsigned(index_l_in_loop))) <= f_in;

            -- Control Internal
            data_f_in_enable_int <= '1';
          end if;

          if (a_in_enable = '1') then
            -- Data Inputs
            vector_a_in_int(to_integer(unsigned(index_l_in_loop))) <= a_in;

            -- Control Internal
            data_a_in_enable_int <= '1';
          end if;

          -- Control Outputs
          s_out_enable <= '0';
          i_out_enable <= '0';
          f_out_enable <= '0';
          a_out_enable <= '0';

          if (data_s_in_enable_int = '1' and data_i_in_enable_int = '1' and data_f_in_enable_int = '1' and data_a_in_enable_int = '1') then
            -- Control Internal
            data_s_in_enable_int <= '0';
            data_i_in_enable_int <= '0';
            data_f_in_enable_int <= '0';
            data_a_in_enable_int <= '0';

            -- FSM Control
            controller_in_fsm_int <= STATE_CLEAN;
          end if;

        when STATE_CLEAN => -- STEP 2

          if (unsigned(index_l_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            s_out_enable <= '1';
            i_out_enable <= '1';
            f_out_enable <= '1';
            a_out_enable <= '1';

            -- Control Internal
            index_l_in_loop <= ZERO_CONTROL;

            data_in_enable_int <= '1';

            -- FSM Control
            controller_in_fsm_int <= STATE_STARTER;
          elsif (unsigned(index_l_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            i_out_enable <= '1';
            s_out_enable <= '1';
            f_out_enable <= '1';
            a_out_enable <= '1';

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
  p_first_vector_float_multiplier_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      data_a_in_enable_vector_float_multiplier <= '0';
      data_b_in_enable_vector_float_multiplier <= '0';

      data_first_vector_float_multiplier_enable_int <= '0';

      index_vector_float_multiplier_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_first_vector_float_multiplier_fsm_int is

        when STATE_STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER => -- STEP 0

          -- Control Internal
          data_a_in_enable_vector_float_multiplier <= '0';
          data_b_in_enable_vector_float_multiplier <= '0';

          data_first_vector_float_multiplier_enable_int <= '0';

          if (data_f_in_enable_int = '1' and data_s_in_enable_int = '1') then
            -- Data Inputs
            size_in_vector_float_multiplier <= size_l_in;

            -- Control Internal
            index_vector_float_multiplier_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_first_vector_float_multiplier_fsm_int <= STATE_INPUT_FIRST_VECTOR_FLOAT_MULTIPLIER;
          end if;

        when STATE_INPUT_FIRST_VECTOR_FLOAT_MULTIPLIER => -- STEP 5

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
          controller_first_vector_float_multiplier_fsm_int <= STATE_CLEAN_FIRST_VECTOR_FLOAT_MULTIPLIER;

        when STATE_CLEAN_FIRST_VECTOR_FLOAT_MULTIPLIER => -- STEP 7

          if (data_out_enable_vector_float_multiplier = '1' and data_out_enable_vector_float_multiplier = '1') then
            if (unsigned(index_vector_float_multiplier_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_float_multiplier_loop))) <= data_out_vector_float_multiplier;

              -- Control Internal
              data_first_vector_float_multiplier_enable_int <= '1';

              index_vector_float_multiplier_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_first_vector_float_multiplier_fsm_int <= STATE_STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER;
            elsif (unsigned(index_vector_float_multiplier_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_float_multiplier_loop))) <= data_out_vector_float_multiplier;

              -- Control Internal
              index_vector_float_multiplier_loop <= std_logic_vector(unsigned(index_vector_float_multiplier_loop) + unsigned(ONE_CONTROL));

              -- FSM Control
              controller_first_vector_float_multiplier_fsm_int <= STATE_INPUT_FIRST_VECTOR_FLOAT_MULTIPLIER;
            end if;
          else
            -- Control Internal
            start_vector_float_multiplier <= '0';

            data_a_in_enable_vector_float_multiplier <= '0';
            data_b_in_enable_vector_float_multiplier <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_first_vector_float_multiplier_fsm_int <= STATE_STARTER_FIRST_VECTOR_FLOAT_MULTIPLIER;

      end case;

    end if;

  end process p_first_vector_float_multiplier_fsm;

  -- Sequence the second vector float multiplier state machine.
  p_second_vector_float_multiplier_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      data_a_in_enable_vector_float_multiplier <= '0';
      data_b_in_enable_vector_float_multiplier <= '0';

      data_second_vector_float_multiplier_enable_int <= '0';

      index_vector_float_multiplier_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_second_vector_float_multiplier_fsm_int is

        when STATE_STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER => -- STEP 0

          -- Control Internal
          data_a_in_enable_vector_float_multiplier <= '0';
          data_b_in_enable_vector_float_multiplier <= '0';

          data_second_vector_float_multiplier_enable_int <= '0';

          if (data_i_in_enable_int = '1' and data_a_in_enable_int = '1') then
            -- Data Inputs
            size_in_vector_float_multiplier <= size_l_in;

            -- Control Internal
            index_vector_float_multiplier_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_second_vector_float_multiplier_fsm_int <= STATE_INPUT_SECOND_VECTOR_FLOAT_MULTIPLIER;
          end if;

        when STATE_INPUT_SECOND_VECTOR_FLOAT_MULTIPLIER => -- STEP 5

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
          controller_second_vector_float_multiplier_fsm_int <= STATE_CLEAN_SECOND_VECTOR_FLOAT_MULTIPLIER;

        when STATE_CLEAN_SECOND_VECTOR_FLOAT_MULTIPLIER => -- STEP 7

          if (data_out_enable_vector_float_multiplier = '1' and data_out_enable_vector_float_multiplier = '1') then
            if (unsigned(index_vector_float_multiplier_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_float_multiplier_loop))) <= data_out_vector_float_multiplier;

              -- Control Internal
              data_second_vector_float_multiplier_enable_int <= '1';

              index_vector_float_multiplier_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_second_vector_float_multiplier_fsm_int <= STATE_STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER;
            elsif (unsigned(index_vector_float_multiplier_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_float_multiplier_loop))) <= data_out_vector_float_multiplier;

              -- Control Internal
              index_vector_float_multiplier_loop <= std_logic_vector(unsigned(index_vector_float_multiplier_loop) + unsigned(ONE_CONTROL));

              -- FSM Control
              controller_second_vector_float_multiplier_fsm_int <= STATE_INPUT_SECOND_VECTOR_FLOAT_MULTIPLIER;
            end if;
          else
            -- Control Internal
            start_vector_float_multiplier <= '0';

            data_a_in_enable_vector_float_multiplier <= '0';
            data_b_in_enable_vector_float_multiplier <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_second_vector_float_multiplier_fsm_int <= STATE_STARTER_SECOND_VECTOR_FLOAT_MULTIPLIER;

      end case;

    end if;

  end process p_second_vector_float_multiplier_fsm;

  -- Sequence the vector float adder state machine.
  p_vector_float_adder_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      data_a_in_enable_vector_float_adder <= '0';
      data_b_in_enable_vector_float_adder <= '0';

      data_vector_float_adder_enable_int <= '0';

      index_vector_float_adder_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_vector_float_adder_fsm_int is

        when STATE_STARTER_VECTOR_FLOAT_ADDER => -- STEP 0

          -- Control Internal
          data_a_in_enable_vector_float_adder <= '0';
          data_b_in_enable_vector_float_adder <= '0';

          data_vector_float_adder_enable_int <= '0';

          if (data_i_in_enable_int = '1' and data_a_in_enable_int = '1') then
            -- Data Inputs
            operation_vector_float_adder <= '0';

            size_in_vector_float_adder <= size_l_in;

            -- Control Internal
            index_vector_float_adder_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_vector_float_adder_fsm_int <= STATE_INPUT_VECTOR_FLOAT_ADDER;
          end if;

        when STATE_INPUT_VECTOR_FLOAT_ADDER => -- STEP 5

          -- Data Inputs
          data_a_in_vector_float_adder <= vector_operation_int(to_integer(unsigned(index_vector_float_adder_loop)));
          data_b_in_vector_float_adder <= vector_operation_int(to_integer(unsigned(index_vector_float_adder_loop)));

          -- Control Internal
          if (unsigned(index_vector_float_adder_loop) = unsigned(ZERO_CONTROL) and unsigned(index_vector_float_adder_loop) = unsigned(ZERO_CONTROL)) then
            start_vector_float_adder <= '1';
          end if;

          data_a_in_enable_vector_float_adder <= '1';
          data_b_in_enable_vector_float_adder <= '1';

          -- FSM Control
          controller_vector_float_adder_fsm_int <= STATE_CLEAN_VECTOR_FLOAT_ADDER;

        when STATE_CLEAN_VECTOR_FLOAT_ADDER => -- STEP 7

          if (data_out_enable_vector_float_adder = '1' and data_out_enable_vector_float_adder = '1') then
            if (unsigned(index_vector_float_adder_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_float_adder_loop))) <= data_out_vector_float_adder;

              -- Control Internal
              data_vector_float_adder_enable_int <= '1';

              index_vector_float_adder_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_vector_float_adder_fsm_int <= STATE_STARTER_VECTOR_FLOAT_ADDER;
            elsif (unsigned(index_vector_float_adder_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_float_adder_loop))) <= data_out_vector_float_adder;

              -- Control Internal
              index_vector_float_adder_loop <= std_logic_vector(unsigned(index_vector_float_adder_loop) + unsigned(ONE_CONTROL));

              -- FSM Control
              controller_vector_float_adder_fsm_int <= STATE_INPUT_VECTOR_FLOAT_ADDER;
            end if;
          else
            -- Control Internal
            start_vector_float_adder <= '0';

            data_a_in_enable_vector_float_adder <= '0';
            data_b_in_enable_vector_float_adder <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_vector_float_adder_fsm_int <= STATE_STARTER_VECTOR_FLOAT_ADDER;

      end case;

    end if;

  end process p_vector_float_adder_fsm;

  -- OUTPUT CONTROL
  p_s_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      s_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      s_out_enable <= '0';

      -- Control Internal
      index_l_s_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_s_out_fsm_int is

        when STATE_STARTER_S_OUT => -- STEP 0

          if (data_in_enable_int = '1') then
            -- Data Internal

            -- Control Internal
            index_l_s_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_s_out_fsm_int <= STATE_CLEAN_S_OUT_L;
          end if;

        when STATE_CLEAN_S_OUT_L => -- STEP 1

          -- Control Outputs
          s_out_enable <= '0';

          -- FSM Control
          controller_s_out_fsm_int <= STATE_OUTPUT_S_OUT_L;

        when STATE_OUTPUT_S_OUT_L => -- STEP 2

          if (unsigned(index_l_s_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            s_out <= vector_s_out_int(to_integer(unsigned(index_l_s_out_loop)));

            -- Control Outputs
            ready <= '1';

            s_out_enable <= '1';

            -- Control Internal
            index_l_s_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_s_out_fsm_int <= STATE_STARTER_S_OUT;
          elsif (unsigned(index_l_s_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            s_out <= vector_s_out_int(to_integer(unsigned(index_l_s_out_loop)));

            -- Control Outputs
            s_out_enable <= '1';

            -- Control Internal
            index_l_s_out_loop <= std_logic_vector(unsigned(index_l_s_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_s_out_fsm_int <= STATE_CLEAN_S_OUT_L;
          end if;

        when others =>

          -- FSM Control
          controller_s_out_fsm_int <= STATE_STARTER_S_OUT;

      end case;

    end if;

  end process p_s_out_fsm;

  -- VECTOR ADDER
  vector_float_adder : accelerator_vector_float_adder
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_vector_float_adder,
      ready => ready_vector_float_adder,

      OPERATION => operation_vector_float_adder,

      DATA_A_IN_ENABLE => data_a_in_enable_vector_float_adder,
      DATA_B_IN_ENABLE => data_b_in_enable_vector_float_adder,

      DATA_OUT_ENABLE => data_out_enable_vector_float_adder,

      -- DATA
      SIZE_IN   => size_in_vector_float_adder,
      DATA_A_IN => data_a_in_vector_float_adder,
      DATA_B_IN => data_b_in_vector_float_adder,
      DATA_OUT  => data_out_vector_float_adder
    );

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

end architecture accelerator_state_gate_vector_architecture;
