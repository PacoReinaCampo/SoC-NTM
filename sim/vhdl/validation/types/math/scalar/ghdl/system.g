set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../model/vhdl/code/pkg/model_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../model/vhdl/code/pkg/model_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../model/vhdl/code/math/scalar/model_scalar_cosh_function.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../validation/procedures/vhdl/library/ntm_model_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../validation/procedures/vhdl/application/math/ntm_model_math_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../validation/types/application/math/ntm_model_math_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../validation/types/library/math/ntm_model_math_types_testbench.vhd
