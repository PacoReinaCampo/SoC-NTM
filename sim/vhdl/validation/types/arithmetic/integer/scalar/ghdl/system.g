set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../model/vhdl/code/pkg/model_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../model/vhdl/code/arithmetic/integer/scalar/model_scalar_integer_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/procedures/vhdl/library/ntm_model_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/procedures/vhdl/application/arithmetic/ntm_model_arithmetic_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/types/application/arithmetic/ntm_model_arithmetic_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/types/library/arithmetic/ntm_model_arithmetic_types_testbench.vhd
