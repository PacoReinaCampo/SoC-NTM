set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator_lstm_controller_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator_core_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/algebra/matrix/accelerator_matrix_vector_product.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_multiplier.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_interface_vector.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/procedures/vhdl/library/ntm_accelerator_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/procedures/vhdl/application/intelligence/ntm_accelerator_intelligence_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/types/application/intelligence/ntm_accelerator_intelligence_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/types/library/intelligence/ntm_accelerator_intelligence_types_testbench.vhd
