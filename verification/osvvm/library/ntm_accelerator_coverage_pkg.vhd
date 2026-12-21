library ieee;
use ieee.std_logic_1164.all;
library osvvm;
use osvvm.CoveragePkg.all;

-- Register a distinct coverage model for each testbench.
package ntm_accelerator_coverage_pkg is
  impure function create_coverage(name : string; count : positive) return CoverageIDType;
  impure function create_cross(name : string; has_flag : boolean := true) return CoverageIDType;
  procedure sample_cross(id : CoverageIDType; a, b : std_logic);
end package;

package body ntm_accelerator_coverage_pkg is
  impure function create_coverage(name : string; count : positive) return CoverageIDType is
    variable id : CoverageIDType;
  begin
    id := NewID(name);
    AddBins(id, GenBin(0, count - 1));
    return id;
  end function;

  impure function create_cross(name : string; has_flag : boolean := true) return CoverageIDType is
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

  procedure sample_cross(id : CoverageIDType; a, b : std_logic) is
  begin
    assert not is_x(a) and not is_x(b) report "Unknown coverage sample" severity failure;
    ICover(id, (boolean'pos(a = '1'), boolean'pos(b = '1')));
  end procedure;
end package body;

-- XSim 2022.2 and GHDL 1.0 mcode fail to elaborate OSVVM CoveragePkg.
-- These benches visit each vector once in index order. Check that sequence
-- and all four binary cross bins with portable VHDL assertions on these versions.
library ieee;
use ieee.std_logic_1164.all;

package ntm_portable_coverage_pkg is
  type CoverageIDType is record
    visited, required : natural;
    bins, mask : bit_vector(3 downto 0);
  end record;
  function create_coverage(name : string; count : positive) return CoverageIDType;
  function create_cross(name : string; has_flag : boolean := true) return CoverageIDType;
  procedure ICover(variable id : inout CoverageIDType; index : natural);
  procedure sample_cross(variable id : inout CoverageIDType; a, b : std_logic);
  function IsCovered(id : CoverageIDType) return boolean;
end package;

package body ntm_portable_coverage_pkg is
  function create_coverage(name : string; count : positive) return CoverageIDType is
  begin
    return (0, count, "0000", "0000");
  end function;

  function create_cross(name : string; has_flag : boolean := true) return CoverageIDType is
  begin
    if has_flag then return (0, 0, "0000", "1111"); end if;
    return (0, 0, "0000", "0101");
  end function;

  procedure ICover(variable id : inout CoverageIDType; index : natural) is
  begin
    assert index = id.visited report "Missing or duplicate NTM vector" severity failure;
    if index = id.visited then id.visited := id.visited + 1; end if;
  end procedure;

  procedure sample_cross(variable id : inout CoverageIDType; a, b : std_logic) is
    variable bin_index : natural range 0 to 3;
  begin
    assert not is_x(a) and not is_x(b) report "Unknown coverage sample" severity failure;
    bin_index := 2 * boolean'pos(a = '1') + boolean'pos(b = '1');
    id.bins(bin_index) := '1';
  end procedure;

  function IsCovered(id : CoverageIDType) return boolean is
  begin
    return id.visited = id.required and id.bins = id.mask;
  end function;
end package body;
