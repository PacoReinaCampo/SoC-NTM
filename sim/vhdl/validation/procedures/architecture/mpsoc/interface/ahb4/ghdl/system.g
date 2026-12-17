set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_fnn_controller_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_ntm_core_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/arithmetic/integer/scalar/model_scalar_integer_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/intelligence/modeling/ntm/top/model_top.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/pu/common/model_pu.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/mpsoc/common/model_mpsoc.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/mpsoc/interface/ahb4/model_mpsoc_ahb4.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/library/ntm_model_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/application/architecture/pu/common/ntm_model_registers.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/application/architecture/mpsoc/common/ntm_model_mpsoc_steps.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/application/architecture/mpsoc/interface/ahb4/ntm_model_mpsoc_ahb4_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/library/architecture/mpsoc/common/ntm_model_mpsoc_procedures_clock.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/library/architecture/mpsoc/interface/ahb4/ntm_model_mpsoc_ahb4_procedures_testbench.vhd
