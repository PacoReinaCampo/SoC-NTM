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

-- Control the content based addressing operation through the START and READY handshake.

entity accelerator_content_based_addressing is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- GLOBAL
    -- Clock and reset for the content based addressing.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Request and completion handshake for the content based addressing.
    start : in    std_logic;
    ready : out   std_logic;

    k_in_enable : in    std_logic; -- for j in 0 to J-1

    k_out_enable : out   std_logic; -- for j in 0 to J-1

    m_in_i_enable : in    std_logic; -- for i in 0 to I-1
    m_in_j_enable : in    std_logic; -- for j in 0 to J-1

    m_out_i_enable : out   std_logic; -- for i in 0 to I-1
    m_out_j_enable : out   std_logic; -- for j in 0 to J-1

    c_out_enable : out   std_logic; -- for i in 0 to I-1

    -- DATA
    -- Dimension limits for the content based addressing.
    size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input data for the K channel.
    k_in    : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    beta_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    m_in    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Output data for the C channel.
    c_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_content_based_addressing;

-- Internal datapath and control for the content based addressing.

architecture accelerator_content_based_addressing_architecture of accelerator_content_based_addressing is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Inputs:
  -- K_IN [J]
  -- BETA_IN [1]
  -- M_IN [I,J]

  -- Outputs:
  -- C_OUT [I]

  -- States:
  -- INPUT_I_STATE, CLEAN_IN_I_STATE
  -- INPUT_J_STATE, CLEAN_IN_J_STATE

  -- OUTPUT_I_STATE, CLEAN_OUT_I_STATE

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine
  -- Input

  -- Legal phases of the controller k in sequence.

  type controller_k_in_fsm_t is (
    STATE_STARTER_K_IN, -- STEP 0
    STATE_INPUT_K_IN_J, -- STEP 1
    STATE_CLEAN_K_IN_J  -- STEP 2
  );

  -- Legal phases of the controller m in sequence.

  type controller_m_in_fsm_t is (
    STATE_STARTER_M_IN, -- STEP 0
    STATE_INPUT_M_IN_I, -- STEP 1
    STATE_INPUT_M_IN_J, -- STEP 2
    STATE_CLEAN_M_IN_I, -- STEP 3
    STATE_CLEAN_M_IN_J  -- STEP 4
  );

  -- Ops

  -- Legal phases of the controller vector float multiplier sequence.

  type controller_vector_float_multiplier_fsm_t is (
    STATE_STARTER_VECTOR_FLOAT_MULTIPLIER, -- STEP 0
    STATE_INPUT_VECTOR_FLOAT_MULTIPLIER,   -- STEP 1
    STATE_CLEAN_VECTOR_FLOAT_MULTIPLIER    -- STEP 2
  );

  -- Legal phases of the controller vector cosine similarity sequence.

  type controller_vector_cosine_similarity_fsm_t is (
    STATE_STARTER_VECTOR_COSINE_SIMILARITY, -- STEP 0
    STATE_INPUT_VECTOR_COSINE_SIMILARITY,   -- STEP 1
    STATE_CLEAN_VECTOR_COSINE_SIMILARITY    -- STEP 2
  );

  -- Legal phases of the controller vector exponentiator sequence.

  type controller_vector_exponentiator_fsm_t is (
    STATE_STARTER_VECTOR_EXPONENTIATOR, -- STEP 0
    STATE_INPUT_VECTOR_EXPONENTIATOR,   -- STEP 1
    STATE_CLEAN_VECTOR_EXPONENTIATOR    -- STEP 2
  );

  -- Legal phases of the controller vector softmax sequence.

  type controller_vector_softmax_fsm_t is (
    STATE_STARTER_VECTOR_SOFTMAX, -- STEP 0
    STATE_INPUT_VECTOR_SOFTMAX,   -- STEP 1
    STATE_CLEAN_VECTOR_SOFTMAX    -- STEP 2
  );

  -- Output

  -- Legal phases of the controller c output sequence.

  type controller_c_out_fsm_t is (
    STATE_STARTER_C_OUT, -- STEP 0
    STATE_CLEAN_C_OUT_I, -- STEP 1
    STATE_OUTPUT_C_OUT_I -- STEP 2
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  -- Input
  -- Current phase of the controller k in.
  signal controller_k_in_fsm_int : controller_k_in_fsm_t;
  signal controller_m_in_fsm_int : controller_m_in_fsm_t;

  -- Ops
  -- Current phase of the controller vector float multiplier.
  signal controller_vector_float_multiplier_fsm_int  : controller_vector_float_multiplier_fsm_t;
  signal controller_vector_cosine_similarity_fsm_int : controller_vector_cosine_similarity_fsm_t;
  signal controller_vector_exponentiator_fsm_int     : controller_vector_exponentiator_fsm_t;
  signal controller_vector_softmax_fsm_int           : controller_vector_softmax_fsm_t;

  -- Output
  -- Current phase of the controller c output.
  signal controller_c_out_fsm_int : controller_c_out_fsm_t;

  -- Buffer
  -- Input
  -- Working values for vector k input internal.
  signal vector_k_in_int : vector_buffer_t;
  signal matrix_m_in_int : matrix_buffer_t;

  -- Ops
  -- Working values for vector operation internal.
  signal vector_operation_int : vector_buffer_t;
  signal matrix_operation_int : matrix_buffer_t;

  -- Output
  -- Local storage for vector c output internal.
  signal vector_c_out_int : vector_buffer_t;

  -- Control Internal - Index
  -- Input
  -- Position counters for j k input loop.
  signal index_j_k_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Position counters for i m input loop.
  signal index_i_m_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_m_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Ops
  -- Position counters for vector float multiplier loop.
  signal index_vector_float_multiplier_loop  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_vector_cosine_similarity_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_vector_exponentiator_loop     : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_vector_softmax_loop           : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Output
  -- Position counters for i c output loop.
  signal index_i_c_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Control Internal - Enable
  -- Input
  -- Enable transfers on the data k in path.
  signal data_k_in_enable_int : std_logic;
  signal data_m_in_enable_int : std_logic;

  -- Ops
  -- Enable transfers on the data vector float multiplier path.
  signal data_vector_float_multiplier_enable_int  : std_logic;
  signal data_vector_cosine_similarity_enable_int : std_logic;
  signal data_vector_exponentiator_enable_int     : std_logic;
  signal data_vector_softmax_enable_int           : std_logic;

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
  -- Dimension limits for the content based addressing.
  signal size_in_vector_float_multiplier   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_float_multiplier  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR EXPONENTIATOR
  -- CONTROL
  -- Request and completion handshake for the vector exponentiator.
  signal start_vector_exponentiator : std_logic;
  signal ready_vector_exponentiator : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_enable_vector_exponentiator : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_exponentiator : std_logic;

  -- DATA
  -- Dimension limits for the content based addressing.
  signal size_in_vector_exponentiator  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_exponentiator  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_exponentiator : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR COSINE SIMILARITY
  -- CONTROL
  -- Request and completion handshake for the vector cosine similarity.
  signal start_vector_cosine_similarity : std_logic;
  signal ready_vector_cosine_similarity : std_logic;

  -- Transfer strobes for the operand A input.
  signal data_a_in_enable_vector_cosine_similarity : std_logic;
  signal data_b_in_enable_vector_cosine_similarity : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_cosine_similarity : std_logic;

  -- DATA
  -- Working values for length input vector cosine similarity.
  signal length_in_vector_cosine_similarity : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_cosine_similarity : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_cosine_similarity : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_cosine_similarity  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR SOFTMAX
  -- CONTROL
  -- Request and completion handshake for the vector softmax.
  signal start_vector_softmax : std_logic;
  signal ready_vector_softmax : std_logic;

  -- Transfer strobes for the data input.
  signal data_in_enable_vector_softmax : std_logic;

  -- Enable transfers on the data path.
  signal data_enable_vector_softmax : std_logic;

  -- Transfer strobes for the data output.
  signal data_out_enable_vector_softmax : std_logic;

  -- DATA
  -- Dimension limits for the content based addressing.
  signal size_in_vector_softmax  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_softmax  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_softmax : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- C(M[i,·],k,beta)[i] = softmax(exponentiation(cosine_similarity(k,M[i,·])·beta))[i]

  -- INPUT CONTROL
  p_k_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      k_out_enable <= '0';

      -- Control Internal
      index_j_k_in_loop <= ZERO_CONTROL;

      data_k_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_k_in_fsm_int is

        when STATE_STARTER_K_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            k_out_enable <= '1';

            -- Control Internal
            index_j_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= '0';

            -- FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_J;
          else
            -- Control Outputs
            k_out_enable <= '0';
          end if;

        when STATE_INPUT_K_IN_J => -- STEP 1

          if (k_in_enable = '1') then
            -- Data Inputs
            vector_k_in_int(to_integer(unsigned(index_j_k_in_loop))) <= k_in;

            -- FSM Control
            controller_k_in_fsm_int <= STATE_CLEAN_K_IN_J;
          end if;

          -- Control Outputs
          k_out_enable <= '0';

        when STATE_CLEAN_K_IN_J => -- STEP 2

          if (unsigned(index_j_k_in_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            k_out_enable <= '1';

            -- Control Internal
            index_j_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= '1';

            -- FSM Control
            controller_k_in_fsm_int <= STATE_STARTER_K_IN;
          elsif (unsigned(index_j_k_in_loop) < unsigned(size_j_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            k_out_enable <= '1';

            -- Control Internal
            index_j_k_in_loop <= std_logic_vector(unsigned(index_j_k_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_J;
          end if;

        when others =>

          -- FSM Control
          controller_k_in_fsm_int <= STATE_STARTER_K_IN;

      end case;

    end if;

  end process p_k_in_fsm;

  -- Sequence the m input state machine.
  p_m_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Outputs
      m_out_i_enable <= '0';
      m_out_j_enable <= '0';

      -- Control Internal
      index_i_m_in_loop <= ZERO_CONTROL;
      index_j_m_in_loop <= ZERO_CONTROL;

      data_m_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_m_in_fsm_int is

        when STATE_STARTER_M_IN => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            m_out_i_enable <= '1';
            m_out_j_enable <= '1';

            -- Control Internal
            index_i_m_in_loop <= ZERO_CONTROL;
            index_j_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= '0';

            -- FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_I;
          else
            -- Control Outputs
            m_out_i_enable <= '0';
            m_out_j_enable <= '0';
          end if;

        when STATE_INPUT_M_IN_I => -- STEP 1

          if ((m_in_i_enable = '1') and (m_in_j_enable = '1')) then
            -- Data Inputs
            matrix_m_in_int(to_integer(unsigned(index_i_m_in_loop)), to_integer(unsigned(index_j_m_in_loop))) <= m_in;

            -- FSM Control
            controller_m_in_fsm_int <= STATE_CLEAN_M_IN_J;
          end if;

          -- Control Outputs
          m_out_i_enable <= '0';
          m_out_j_enable <= '0';

        when STATE_INPUT_M_IN_J => -- STEP 2

          if (m_in_j_enable = '1') then
            -- Data Inputs
            matrix_m_in_int(to_integer(unsigned(index_i_m_in_loop)), to_integer(unsigned(index_j_m_in_loop))) <= m_in;

            -- FSM Control
            if (unsigned(index_j_m_in_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL)) then
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_I;
            else
              controller_m_in_fsm_int <= STATE_CLEAN_M_IN_J;
            end if;
          end if;

          -- Control Outputs
          m_out_j_enable <= '0';

        when STATE_CLEAN_M_IN_I => -- STEP 3

          if ((unsigned(index_i_m_in_loop) = unsigned(size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_m_in_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            m_out_i_enable <= '1';
            m_out_j_enable <= '1';

            -- Control Internal
            index_i_m_in_loop <= ZERO_CONTROL;
            index_j_m_in_loop <= ZERO_CONTROL;

            data_m_in_enable_int <= '1';

            -- FSM Control
            controller_m_in_fsm_int <= STATE_STARTER_M_IN;
          elsif ((unsigned(index_i_m_in_loop) < unsigned(size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_m_in_loop) = unsigned(size_j_in) - unsigned(ONE_CONTROL))) then
            -- Control Outputs
            m_out_i_enable <= '1';
            m_out_j_enable <= '1';

            -- Control Internal
            index_i_m_in_loop <= std_logic_vector(unsigned(index_i_m_in_loop) + unsigned(ONE_CONTROL));
            index_j_m_in_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_I;
          end if;

        when STATE_CLEAN_M_IN_J => -- STEP 4

          if (unsigned(index_j_m_in_loop) < unsigned(size_j_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            m_out_j_enable <= '1';

            -- Control Internal
            index_j_m_in_loop <= std_logic_vector(unsigned(index_j_m_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_m_in_fsm_int <= STATE_INPUT_M_IN_J;
          end if;

        when others =>

          -- FSM Control
          controller_m_in_fsm_int <= STATE_STARTER_M_IN;

      end case;

    end if;

  end process p_m_in_fsm;

  -- OPS CONTROL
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

          if (data_k_in_enable_int = '1' and data_k_in_enable_int = '1') then
            -- Data Inputs
            size_in_vector_float_multiplier <= size_i_in;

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
            if (unsigned(index_vector_float_multiplier_loop) = unsigned(size_i_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_float_multiplier_loop))) <= data_out_vector_float_multiplier;

              -- Control Internal
              data_vector_float_multiplier_enable_int <= '1';

              index_vector_float_multiplier_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_vector_float_multiplier_fsm_int <= STATE_STARTER_VECTOR_FLOAT_MULTIPLIER;
            elsif (unsigned(index_vector_float_multiplier_loop) < unsigned(size_i_in) - unsigned(ONE_CONTROL)) then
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

  -- Sequence the vector cosine similarity state machine.
  p_vector_cosine_similarity_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      data_a_in_enable_vector_cosine_similarity <= '0';
      data_b_in_enable_vector_cosine_similarity <= '0';

      data_vector_cosine_similarity_enable_int <= '0';

      index_vector_cosine_similarity_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_vector_cosine_similarity_fsm_int is

        when STATE_STARTER_VECTOR_COSINE_SIMILARITY => -- STEP 0

          -- Control Internal
          data_a_in_enable_vector_cosine_similarity <= '0';
          data_b_in_enable_vector_cosine_similarity <= '0';

          data_vector_cosine_similarity_enable_int <= '0';

          if (data_k_in_enable_int = '1' and data_k_in_enable_int = '1') then
            -- Data Inputs
            length_in_vector_cosine_similarity <= size_i_in;

            -- Control Internal
            index_vector_cosine_similarity_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_vector_cosine_similarity_fsm_int <= STATE_INPUT_VECTOR_COSINE_SIMILARITY;
          end if;

        when STATE_INPUT_VECTOR_COSINE_SIMILARITY => -- STEP 5

          -- Data Inputs
          data_a_in_vector_cosine_similarity <= vector_operation_int(to_integer(unsigned(index_vector_cosine_similarity_loop)));
          data_b_in_vector_cosine_similarity <= vector_operation_int(to_integer(unsigned(index_vector_cosine_similarity_loop)));

          -- Control Internal
          if (unsigned(index_vector_cosine_similarity_loop) = unsigned(ZERO_CONTROL) and unsigned(index_vector_cosine_similarity_loop) = unsigned(ZERO_CONTROL)) then
            start_vector_cosine_similarity <= '1';
          end if;

          data_a_in_enable_vector_cosine_similarity <= '1';
          data_b_in_enable_vector_cosine_similarity <= '1';

          -- FSM Control
          controller_vector_cosine_similarity_fsm_int <= STATE_CLEAN_VECTOR_COSINE_SIMILARITY;

        when STATE_CLEAN_VECTOR_COSINE_SIMILARITY => -- STEP 7

          if (data_out_enable_vector_cosine_similarity = '1' and data_out_enable_vector_cosine_similarity = '1') then
            if (unsigned(index_vector_cosine_similarity_loop) = unsigned(size_i_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_cosine_similarity_loop))) <= data_out_vector_cosine_similarity;

              -- Control Internal
              data_vector_cosine_similarity_enable_int <= '1';

              index_vector_cosine_similarity_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_vector_cosine_similarity_fsm_int <= STATE_STARTER_VECTOR_COSINE_SIMILARITY;
            elsif (unsigned(index_vector_cosine_similarity_loop) < unsigned(size_i_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_cosine_similarity_loop))) <= data_out_vector_cosine_similarity;

              -- Control Internal
              index_vector_cosine_similarity_loop <= std_logic_vector(unsigned(index_vector_cosine_similarity_loop) + unsigned(ONE_CONTROL));

              -- FSM Control
              controller_vector_cosine_similarity_fsm_int <= STATE_INPUT_VECTOR_COSINE_SIMILARITY;
            end if;
          else
            -- Control Internal
            start_vector_cosine_similarity <= '0';

            data_a_in_enable_vector_cosine_similarity <= '0';
            data_b_in_enable_vector_cosine_similarity <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_vector_cosine_similarity_fsm_int <= STATE_STARTER_VECTOR_COSINE_SIMILARITY;

      end case;

    end if;

  end process p_vector_cosine_similarity_fsm;

  -- Sequence the vector exponentiator state machine.
  p_vector_exponentiator_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      data_in_enable_vector_exponentiator <= '0';

      data_vector_exponentiator_enable_int <= '0';

      index_vector_exponentiator_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_vector_exponentiator_fsm_int is

        when STATE_STARTER_VECTOR_EXPONENTIATOR => -- STEP 0

          -- Control Internal
          data_in_enable_vector_exponentiator <= '0';

          data_vector_exponentiator_enable_int <= '0';

          if (data_k_in_enable_int = '1' and data_k_in_enable_int = '1') then
            -- Data Inputs
            size_in_vector_exponentiator <= size_i_in;

            -- Control Internal
            index_vector_exponentiator_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_vector_exponentiator_fsm_int <= STATE_INPUT_VECTOR_EXPONENTIATOR;
          end if;

        when STATE_INPUT_VECTOR_EXPONENTIATOR => -- STEP 5

          -- Data Inputs
          data_in_vector_exponentiator <= vector_operation_int(to_integer(unsigned(index_vector_exponentiator_loop)));

          -- Control Internal
          if (unsigned(index_vector_exponentiator_loop) = unsigned(ZERO_CONTROL) and unsigned(index_vector_exponentiator_loop) = unsigned(ZERO_CONTROL)) then
            start_vector_exponentiator <= '1';
          end if;

          data_in_enable_vector_exponentiator <= '1';

          -- FSM Control
          controller_vector_exponentiator_fsm_int <= STATE_CLEAN_VECTOR_EXPONENTIATOR;

        when STATE_CLEAN_VECTOR_EXPONENTIATOR => -- STEP 7

          if (data_out_enable_vector_exponentiator = '1' and data_out_enable_vector_exponentiator = '1') then
            if (unsigned(index_vector_exponentiator_loop) = unsigned(size_i_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_exponentiator_loop))) <= data_out_vector_exponentiator;

              -- Control Internal
              data_vector_exponentiator_enable_int <= '1';

              index_vector_exponentiator_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_vector_exponentiator_fsm_int <= STATE_STARTER_VECTOR_EXPONENTIATOR;
            elsif (unsigned(index_vector_exponentiator_loop) < unsigned(size_i_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_exponentiator_loop))) <= data_out_vector_exponentiator;

              -- Control Internal
              index_vector_exponentiator_loop <= std_logic_vector(unsigned(index_vector_exponentiator_loop) + unsigned(ONE_CONTROL));

              -- FSM Control
              controller_vector_exponentiator_fsm_int <= STATE_INPUT_VECTOR_EXPONENTIATOR;
            end if;
          else
            -- Control Internal
            start_vector_exponentiator <= '0';

            data_in_enable_vector_exponentiator <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_vector_exponentiator_fsm_int <= STATE_STARTER_VECTOR_EXPONENTIATOR;

      end case;

    end if;

  end process p_vector_exponentiator_fsm;

  -- Sequence the vector softmax state machine.
  p_vector_softmax_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Control Internal
      data_in_enable_vector_softmax <= '0';

      data_vector_softmax_enable_int <= '0';

      index_vector_softmax_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_vector_softmax_fsm_int is

        when STATE_STARTER_VECTOR_SOFTMAX => -- STEP 0

          -- Control Internal
          data_in_enable_vector_softmax <= '0';

          data_vector_softmax_enable_int <= '0';

          if (data_k_in_enable_int = '1' and data_k_in_enable_int = '1') then
            -- Data Inputs
            size_in_vector_softmax <= size_i_in;

            -- Control Internal
            index_vector_softmax_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_vector_softmax_fsm_int <= STATE_INPUT_VECTOR_SOFTMAX;
          end if;

        when STATE_INPUT_VECTOR_SOFTMAX => -- STEP 5

          -- Data Inputs
          data_in_vector_softmax <= vector_operation_int(to_integer(unsigned(index_vector_softmax_loop)));

          -- Control Internal
          if (unsigned(index_vector_softmax_loop) = unsigned(ZERO_CONTROL) and unsigned(index_vector_softmax_loop) = unsigned(ZERO_CONTROL)) then
            start_vector_softmax <= '1';
          end if;

          data_in_enable_vector_softmax <= '1';

          -- FSM Control
          controller_vector_softmax_fsm_int <= STATE_CLEAN_VECTOR_SOFTMAX;

        when STATE_CLEAN_VECTOR_SOFTMAX => -- STEP 7

          if (data_out_enable_vector_softmax = '1' and data_out_enable_vector_softmax = '1') then
            if (unsigned(index_vector_softmax_loop) = unsigned(size_i_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_softmax_loop))) <= data_out_vector_softmax;

              -- Control Internal
              data_vector_softmax_enable_int <= '1';

              index_vector_softmax_loop <= ZERO_CONTROL;

              -- FSM Control
              controller_vector_softmax_fsm_int <= STATE_STARTER_VECTOR_SOFTMAX;
            elsif (unsigned(index_vector_softmax_loop) < unsigned(size_i_in) - unsigned(ONE_CONTROL)) then
              -- Data Internal
              vector_operation_int(to_integer(unsigned(index_vector_softmax_loop))) <= data_out_vector_softmax;

              -- Control Internal
              index_vector_softmax_loop <= std_logic_vector(unsigned(index_vector_softmax_loop) + unsigned(ONE_CONTROL));

              -- FSM Control
              controller_vector_softmax_fsm_int <= STATE_INPUT_VECTOR_SOFTMAX;
            end if;
          else
            -- Control Internal
            start_vector_softmax <= '0';

            data_in_enable_vector_softmax <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_vector_softmax_fsm_int <= STATE_STARTER_VECTOR_SOFTMAX;

      end case;

    end if;

  end process p_vector_softmax_fsm;

  -- OUTPUT CONTROL
  p_c_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      c_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      c_out_enable <= '0';

      -- Control Internal
      index_i_c_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_c_out_fsm_int is

        when STATE_STARTER_C_OUT => -- STEP 0

          if (data_k_in_enable_int = '1' and data_m_in_enable_int = '1') then
            -- Control Internal
            index_i_c_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_c_out_fsm_int <= STATE_CLEAN_C_OUT_I;
          end if;

        when STATE_CLEAN_C_OUT_I => -- STEP 1

          -- Control Outputs
          c_out_enable <= '0';

          -- FSM Control
          controller_c_out_fsm_int <= STATE_OUTPUT_C_OUT_I;

        when STATE_OUTPUT_C_OUT_I => -- STEP 2

          if (unsigned(index_i_c_out_loop) = unsigned(size_i_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            c_out <= vector_c_out_int(to_integer(unsigned(index_i_c_out_loop)));

            -- Control Outputs
            ready <= '1';

            c_out_enable <= '1';

            -- Control Internal
            index_i_c_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_c_out_fsm_int <= STATE_STARTER_C_OUT;
          elsif (unsigned(index_i_c_out_loop) < unsigned(size_i_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            c_out <= vector_c_out_int(to_integer(unsigned(index_i_c_out_loop)));

            -- Control Outputs
            c_out_enable <= '1';

            -- Control Internal
            index_i_c_out_loop <= std_logic_vector(unsigned(index_i_c_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_c_out_fsm_int <= STATE_CLEAN_C_OUT_I;
          end if;

        when others =>

          -- FSM Control
          controller_c_out_fsm_int <= STATE_STARTER_C_OUT;

      end case;

    end if;

  end process p_c_out_fsm;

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

  -- VECTOR EXPONENTIATOR
  vector_exponentiator_function : accelerator_vector_exponentiator_function
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_vector_exponentiator,
      ready => ready_vector_exponentiator,

      DATA_IN_ENABLE => data_in_enable_vector_exponentiator,

      DATA_OUT_ENABLE => data_out_enable_vector_exponentiator,

      -- DATA
      SIZE_IN  => size_in_vector_exponentiator,
      DATA_IN  => data_in_vector_exponentiator,
      DATA_OUT => data_out_vector_exponentiator
    );

  -- VECTOR COSINE SIMILARITY
  vector_cosine_similarity : accelerator_vector_cosine_similarity
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_vector_cosine_similarity,
      ready => ready_vector_cosine_similarity,

      DATA_A_IN_ENABLE => data_a_in_enable_vector_cosine_similarity,
      DATA_B_IN_ENABLE => data_b_in_enable_vector_cosine_similarity,

      DATA_OUT_ENABLE => data_out_enable_vector_cosine_similarity,

      -- DATA
      LENGTH_IN => length_in_vector_cosine_similarity,
      DATA_A_IN => data_a_in_vector_cosine_similarity,
      DATA_B_IN => data_b_in_vector_cosine_similarity,
      DATA_OUT  => data_out_vector_cosine_similarity
    );

  -- VECTOR SOFTMAX
  vector_softmax : accelerator_vector_softmax
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_vector_softmax,
      ready => ready_vector_softmax,

      DATA_IN_ENABLE => data_in_enable_vector_softmax,

      DATA_ENABLE => data_enable_vector_softmax,

      DATA_OUT_ENABLE => data_out_enable_vector_softmax,

      -- DATA
      SIZE_IN => size_in_vector_softmax,

      DATA_IN  => data_in_vector_softmax,
      DATA_OUT => data_out_vector_softmax
    );

end architecture accelerator_content_based_addressing_architecture;
