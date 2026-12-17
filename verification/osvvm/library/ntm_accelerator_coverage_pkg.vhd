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
