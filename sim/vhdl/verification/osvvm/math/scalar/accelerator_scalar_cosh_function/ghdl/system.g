set -eu
GHDL=${GHDL:-${GHDL_OSVVM:-$(command -v ghdl-llvm || echo ghdl)}}
OSVVM=${OSVVM:-../../../../../../../../../../../Peripheral/MPSoC-NoC/verification/osvvm/src}
for unit in OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default; do
  "$GHDL" -a --std=08 -frelaxed --work=osvvm "$OSVVM/$unit.vhd"
done
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../rtl/vhdl/code/pkg/accelerator_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../rtl/vhdl/code/pkg/accelerator_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_divider.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_multiplier.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../rtl/vhdl/code/math/scalar/accelerator_scalar_cosh_function.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/procedures/vhdl/library/ntm_accelerator_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/procedures/vhdl/application/math/ntm_accelerator_math_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/osvvm/library/ntm_accelerator_coverage_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/osvvm/application/math/ntm_accelerator_math_osvvm_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/osvvm/library/math/ntm_accelerator_math_osvvm_testbench.vhd
