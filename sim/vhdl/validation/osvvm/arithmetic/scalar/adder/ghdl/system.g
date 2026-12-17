set -eu
GHDL=${GHDL:-${GHDL_OSVVM:-$(command -v ghdl-llvm || echo ghdl)}}
OSVVM=${OSVVM:-../../../../../../../../../../../Peripheral/MPSoC-NoC/verification/osvvm/src}
for unit in OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default; do
  "$GHDL" -a --std=08 -frelaxed --work=osvvm "$OSVVM/$unit.vhd"
done
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../model/vhdl/code/pkg/model_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../model/vhdl/code/arithmetic/integer/scalar/model_scalar_integer_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/procedures/vhdl/library/ntm_model_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/procedures/vhdl/application/arithmetic/ntm_model_arithmetic_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/osvvm/library/ntm_model_coverage_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/osvvm/application/arithmetic/ntm_model_arithmetic_osvvm_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/osvvm/library/arithmetic/ntm_model_arithmetic_osvvm_testbench.vhd
