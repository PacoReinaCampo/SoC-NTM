TOP := ntm_accelerator_mpsoc_apb4_osvvm_testbench
SETTINGS := ../../../../../../../../../settings64_msim.sh
export PATH := $(shell . "$(SETTINGS)" && printf '%s' "$$PATH")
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
	  END {if (!roots["rtl"] || !roots["verification"] || !found) exit 1}' system.f); \
	for path in $$paths; do test -e "$$path" || { echo "Missing source: $$path"; exit 1; }; done
	@for unit in $(OSVVM_FILES); do test -f "$(OSVVM)/$$unit" || { echo "Missing OSVVM source: $$unit"; exit 1; }; done
	@echo "OK verification -> rtl $(TOP) (msim)"

build: check
	@if [ ! -d work ]; then vlib work; fi
	@if [ ! -d osvvm ]; then vlib osvvm; fi
	vcom -2008 -work osvvm $(addprefix $(OSVVM)/,$(OSVVM_FILES))
	vcom -2008 -f system.f

simulate: build
	vsim -c -onfinish stop -l system.log work.$(TOP) -do "onerror {quit -code 1}; run -all; quit -code 0"
	@grep -q 'PASS ' system.log && ! grep -Eq 'Fatal:|Failure:|FATAL_ERROR|ERROR:|assertion failure|UVM_(FATAL|ERROR) +: +[1-9]' system.log

clean:
	rm -rf work osvvm
	rm -f system.log vsim.wlf transcript
