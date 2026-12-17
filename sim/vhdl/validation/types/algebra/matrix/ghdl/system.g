set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../model/vhdl/code/pkg/model_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../model/vhdl/code/pkg/model_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../model/vhdl/code/algebra/matrix/model_matrix_transpose.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../validation/procedures/vhdl/library/ntm_model_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../validation/procedures/vhdl/application/algebra/ntm_model_algebra_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../validation/types/application/algebra/ntm_model_algebra_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../validation/types/library/algebra/ntm_model_algebra_types_testbench.vhd
