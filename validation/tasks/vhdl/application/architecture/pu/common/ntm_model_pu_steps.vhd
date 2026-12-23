library ieee;
  use ieee.std_logic_1164.all;
  use work.ntm_model_vectors_pkg.all;

-- Provide ordered register transactions for the pu tests.
package ntm_model_pu_steps_pkg is

  -- Build the register transactions for the selected bus.

  function arch_steps (
    -- Select the BackBone register layout.
    bb : boolean
  ) return vector_array_t;

end package ntm_model_pu_steps_pkg;

package body ntm_model_pu_steps_pkg is

  -- Bits 63 and 62 enable an aggregate IRQ check and carry its expected value.

  function arch_steps (
    -- Select the BackBone register layout.
    bb : boolean
  ) return vector_array_t is

    -- Step 0. Upper address bits must not alias bank zero.
    -- Step 5. SISD has one operand bank and one instruction stream.
    variable steps : vector_array_t(0 to 12) := ((('1', x"0000000000000000", x"000000000000000B"), (x"0000000000000000", '0')), (('1', x"0000000000000004", x"0000000000000003"), (x"0000000000000000", '0')), (('1', x"0000000000000200", x"000000000000004D"), (x"0000000000000000", '1')), (('0', x"0000000000000200", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000000", x"0000000000000000"), (x"000000000000000B", '0')), (('1', x"0000000000000100", x"0000000000000016"), (x"0000000000000000", '1')), (('0', x"0000000000000100", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000000", x"0000000000000000"), (x"000000000000000B", '0')), (('1', x"0000000000000008", x"0000000000000003"), (x"0000000000000000", '0')), (('0', x"C00000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"0000000000000008", '0')), (('1', x"0000000000000008", x"0000000000000008"), (x"0000000000000000", '0')), (('0', x"800000000000000C", x"0000000000000000"), (x"0000000000000000", '0')));

  begin

    if bb then

      for i in steps'range loop

        steps(i).request.b(63 downto 16)       := (others => '0');
        steps(i).expected.result(63 downto 16) := (others => '0');
        steps(i).expected.flag                 := '0';

      end loop;

    end if;

    return steps;

  end function;

end package body ntm_model_pu_steps_pkg;
