set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/pkg/accelerator_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/pkg/accelerator_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/algebra/matrix/accelerator_matrix_transpose.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../verification/procedures/vhdl/library/ntm_accelerator_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../verification/procedures/vhdl/application/algebra/ntm_accelerator_algebra_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../verification/types/application/algebra/ntm_accelerator_algebra_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../verification/types/library/algebra/ntm_accelerator_algebra_types_testbench.vhd
