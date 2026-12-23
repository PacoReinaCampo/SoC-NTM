library ieee;
  use ieee.std_logic_1164.all;

library osvvm;
  use osvvm.CoveragePkg.all;

-- Register a distinct coverage model for each testbench.
-- Share coverage declarations across the design units.
package ntm_accelerator_coverage_pkg is

  -- Allocate a coverage bin for each expected index.

  impure function create_coverage (
    -- Name used to register the object.
    name : string;
    count : positive
  ) return CoverageIDType;

  -- Create coverage bins for combinations of the observed flags.

  impure function create_cross (
    -- Name used to register the object.
    name : string;
    has_flag : boolean := true
  ) return CoverageIDType;

  -- Record the observed combination in the cross coverage model.

  procedure sample_cross (
    -- Coverage model handle.
    id : CoverageIDType;
    a  : std_logic;
    b  : std_logic
  );

end package ntm_accelerator_coverage_pkg;

package body ntm_accelerator_coverage_pkg is

  -- Allocate a coverage bin for each expected index.

  impure function create_coverage (
    -- Name used to register the object.
    name : string;
    count : positive
  ) return CoverageIDType is

    -- Coverage model handle.
    variable id : CoverageIDType;

  begin

    id := NewID(name);
    AddBins(id, GenBin(0, count - 1));
    return id;

  end function;

  -- Create coverage bins for combinations of the observed flags.

  impure function create_cross (
    -- Name used to register the object.
    name : string;
    has_flag : boolean := true
  ) return CoverageIDType is

    -- Coverage model handle.
    variable id : CoverageIDType;

  begin

    id := NewID(name);

    if has_flag then
      AddCross(id, GenBin(0, 1), GenBin(0, 1));
    else
      -- BackBone has no error channel.
      AddCross(id, GenBin(0, 1), GenBin(0));
    end if;

    return id;

  end function;

  -- Record the observed combination in the cross coverage model.

  procedure sample_cross (
    -- Coverage model handle.
    id : CoverageIDType;
    a  : std_logic;
    b  : std_logic
  ) is
  begin

    -- Check known coverage inputs during simulation.
    a_known_coverage_inputs : assert not is_x(a) and not is_x(b) report "Unknown coverage sample" severity failure;
    ICover(id, (boolean'pos(a = '1'), boolean'pos(b = '1')));

  end procedure;

end package body ntm_accelerator_coverage_pkg;

-- XSim 2022.2 and GHDL 1.0 mcode fail to elaborate OSVVM CoveragePkg.
-- These benches visit each vector once in index order. Check that sequence
-- and all four binary cross bins with portable VHDL assertions on these versions.

library ieee;
  use ieee.std_logic_1164.all;

-- Share ntm portable coverage declarations across the design units.
package ntm_portable_coverage_pkg is

  -- Data representation for coverageidtype.

  type CoverageIDType is record
    -- Visited and required coverage bins.
    visited  : natural;
    required : natural;
    bins     : bit_vector(3 downto 0);
    mask     : bit_vector(3 downto 0);
  end record;

  -- Allocate a coverage bin for each expected index.

  function create_coverage (
    -- Name used to register the object.
    name : string;
    count : positive
  ) return CoverageIDType;

  -- Create coverage bins for combinations of the observed flags.

  function create_cross (
    -- Name used to register the object.
    name : string;
    has_flag : boolean := true
  ) return CoverageIDType;

  -- Record an observation in the local coverage model.

  procedure ICover (
    -- Coverage model handle.
    variable id : inout CoverageIDType;
    -- Index of the current sample.
    index : natural
  );

  -- Record the observed combination in the cross coverage model.

  procedure sample_cross (
    -- Coverage model handle.
    variable id : inout CoverageIDType;
    -- First operand and associated working values.
    a : std_logic;
    b : std_logic
  );

  -- Return whether all required coverage bins have been visited.

  function IsCovered (
    -- Coverage model handle.
    id : CoverageIDType
  ) return boolean;

end package ntm_portable_coverage_pkg;

package body ntm_portable_coverage_pkg is

  -- Allocate a coverage bin for each expected index.

  function create_coverage (
    -- Name used to register the object.
    name : string;
    count : positive
  ) return CoverageIDType is
  begin

    return (0, count, "0000", "0000");

  end function;

  -- Create coverage bins for combinations of the observed flags.

  function create_cross (
    -- Name used to register the object.
    name : string;
    has_flag : boolean := true
  ) return CoverageIDType is
  begin

    if has_flag then return (0, 0, "0000", "1111"); end if;

    return (0, 0, "0000", "0101");

  end function;

  -- Record an observation in the local coverage model.

  procedure ICover (
    -- Coverage model handle.
    variable id : inout CoverageIDType;
    -- Index of the current sample.
    index : natural
  ) is
  begin

    -- Check index against its expected value.
    a_index_id_visited : assert index = id.visited report "Missing or duplicate NTM vector" severity failure;

    if index = id.visited then id.visited := id.visited + 1; end if;

  end procedure;

  -- Record the observed combination in the cross coverage model.

  procedure sample_cross (
    -- Coverage model handle.
    variable id : inout CoverageIDType;
    -- First operand and associated working values.
    a : std_logic;
    b : std_logic
  ) is

    -- Local storage for bin index.
    variable bin_index : natural range 0 to 3;

  begin

    -- Check known coverage inputs sample 2 during simulation.
    a_known_coverage_inputs_sample_2 : assert not is_x(a) and not is_x(b) report "Unknown coverage sample" severity failure;
    bin_index          := 2 * boolean'pos(a = '1') + boolean'pos(b = '1');
    id.bins(bin_index) := '1';

  end procedure;

  -- Return whether all required coverage bins have been visited.

  function IsCovered (
    -- Coverage model handle.
    id : CoverageIDType
  ) return boolean is
  begin

    return id.visited = id.required and id.bins = id.mask;

  end function;

end package body ntm_portable_coverage_pkg;
