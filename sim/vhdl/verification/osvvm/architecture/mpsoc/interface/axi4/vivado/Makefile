TOP := ntm_accelerator_mpsoc_axi4_osvvm_testbench
SETTINGS := ../../../../../../../../../settings64_vivado.sh
ifdef XILINX_VIVADO
export PATH := $(XILINX_VIVADO)/bin:$(PATH)
else
export PATH := $(shell . "$(SETTINGS)" && printf '%s' "$$PATH")
endif
OSVVM ?= ../../../../../../../../../../../../Peripheral/MPSoC-NoC/verification/osvvm/src
export OSVVM
OSVVM_FILES := $(addsuffix .vhd,OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default)

.PHONY: all build simulate test check clean
all: simulate
test: simulate

check:
	@set -eu; set -f; \
	paths=$$(awk '/^[[:space:]]*(#|\/\/|$$)/ {next} \
	  {p=$$NF; sub(/^\+incdir\+/, "", p); if (p !~ /^\.\.\//) {if (p ~ /[.](vhd|sv)$$/) exit 1; next} \
	   root=p; sub(/^(\.\.\/)+/, "", root); if (root ~ /\/\.\.\//) exit 1; sub(/\/.*/, "", root); \
	   if (root != "rtl" && root != "verification" || seen[FILENAME,p]++) exit 1; \
	   roots[root]++; if (p ~ "/$(TOP)[.](sv|vhd)$$") found=1; print p} \
	  END {if (!roots["rtl"] || !roots["verification"] || !found) exit 1}' system.prj); \
	for path in $$paths; do test -e "$$path" || { echo "Missing source: $$path"; exit 1; }; done
	@for unit in $(OSVVM_FILES); do test -f "$(OSVVM)/$$unit" || { echo "Missing OSVVM source: $$unit"; exit 1; }; done
	@echo "OK verification -> rtl $(TOP) (vivado)"

build: check
	xvhdl --2008 -work osvvm $(addprefix $(OSVVM)/,$(OSVVM_FILES))
	xvhdl -prj system.prj
	xelab --timescale 1ns/1ps -s system work.accelerator_scalar_float_adder work.accelerator_scalar_float_multiplier work.accelerator_matrix_vector_product work.accelerator_transpose_vector_product work.accelerator_tensor_matrix_product work.accelerator_vector_convolution work.accelerator_vector_cosine_similarity work.accelerator_vector_softmax work.accelerator_vector_summation work.accelerator_matrix_float_adder work.accelerator_scalar_float_divider work.accelerator_matrix_float_divider work.accelerator_matrix_float_multiplier work.accelerator_vector_float_adder work.accelerator_vector_float_multiplier work.accelerator_scalar_integer_adder work.accelerator_scalar_tanh_function work.accelerator_vector_tanh_function work.accelerator_activation_gate_vector work.accelerator_scalar_exponentiator_function work.accelerator_scalar_logistic_function work.accelerator_vector_logistic_function work.accelerator_input_gate_vector work.accelerator_output_gate_vector work.accelerator_forget_gate_vector work.accelerator_state_gate_vector work.accelerator_hidden_gate_vector work.accelerator_controller work.accelerator_vector_exponentiator_function work.accelerator_content_based_addressing work.accelerator_addressing work.accelerator_reading work.accelerator_interface_matrix work.accelerator_interface_vector work.accelerator_output_vector work.accelerator_erasing work.accelerator_writing work.accelerator_top work.$(TOP)

simulate: build
	xsim system -runall -log system.log
	@grep -q 'PASS ' system.log && ! grep -Eq 'Fatal:|Failure:|FATAL_ERROR|ERROR:|assertion failure|UVM_(FATAL|ERROR) +: +[1-9]' system.log

clean:
	rm -rf xsim.dir .Xil
	rm -f system.wdb xsim*.jou system.log xsim*.log xvlog*.log xvhdl*.log xelab*.log xvlog.pb xvhdl.pb xelab.pb tr_db.log
