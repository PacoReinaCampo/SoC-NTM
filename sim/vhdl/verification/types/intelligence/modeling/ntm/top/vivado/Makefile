TOP := ntm_accelerator_intelligence_types_testbench
SETTINGS := ../../../../../../../../../settings64_vivado.sh
ifdef XILINX_VIVADO
export PATH := $(XILINX_VIVADO)/bin:$(PATH)
else
export PATH := $(shell . "$(SETTINGS)" && printf '%s' "$$PATH")
endif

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
	@echo "OK verification -> rtl $(TOP) (vivado)"

build: check
	xvhdl -prj system.prj
	xelab --timescale 1ns/1ps -s system work.accelerator_matrix_vector_product work.accelerator_scalar_float_adder work.accelerator_scalar_float_multiplier work.$(TOP)

simulate: build
	xsim system -runall -log system.log
	@grep -q 'PASS ' system.log && ! grep -Eq 'Fatal:|Failure:|FATAL_ERROR|ERROR:|assertion failure|UVM_(FATAL|ERROR) +: +[1-9]' system.log

clean:
	rm -rf xsim.dir .Xil
	rm -f system.wdb xsim*.jou system.log xsim*.log xvlog*.log xvhdl*.log xelab*.log xvlog.pb xvhdl.pb xelab.pb tr_db.log
