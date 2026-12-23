TOP := ntm_accelerator_pu_ahb4_osvvm_testbench
OSVVM ?= ../../../../../../../../../../../../Peripheral/MPSoC-NoC/verification/osvvm/src
export OSVVM
OSVVM_FILES := $(addsuffix .vhd,OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default)
GHDL ?= $(or $(GHDL_OSVVM),$(shell command -v ghdl-llvm || echo ghdl))
export GHDL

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
	  END {if (!roots["rtl"] || !roots["verification"] || !found) exit 1}' system.g); \
	for path in $$paths; do test -e "$$path" || { echo "Missing source: $$path"; exit 1; }; done
	@for unit in $(OSVVM_FILES); do test -f "$(OSVVM)/$$unit" || { echo "Missing OSVVM source: $$unit"; exit 1; }; done
	@echo "OK verification -> rtl $(TOP) (ghdl)"

test: DUMP_FLAGS := --wave=system.ghw
build: check
	sh system.g
	@version=$$($(GHDL) --version); \
	if echo "$$version" | grep -q '^GHDL 1[.]0[.]0 ' && echo "$$version" | grep -q 'mcode code generator'; then \
	  echo "GHDL 1.0 mcode: using portable VHDL coverage checks. Set GHDL=ghdl-llvm for native OSVVM."; \
	  sed -e '/^[[:blank:]]*use osvvm[.]CoveragePkg[.]all;/d' -e 's/work.ntm_accelerator_coverage_pkg/work.ntm_portable_coverage_pkg/' \
	    ../../../../../../../../../verification/osvvm/library/architecture/pu/interface/ahb4/ntm_accelerator_pu_ahb4_osvvm_testbench.vhd > system_coverage.vhd && \
	  $(GHDL) -a --std=08 -frelaxed system_coverage.vhd; \
	fi
	$(GHDL) -e --std=08 -frelaxed $(TOP)

simulate: build
	$(GHDL) -r --std=08 -frelaxed $(TOP) --assert-level=error --ieee-asserts=disable-at-0 $(DUMP_FLAGS) > system.log || { cat system.log; exit 1; }
	@cat system.log
	@grep -q 'PASS ' system.log && ! grep -Eq 'Fatal:|Failure:|FATAL_ERROR|ERROR:|assertion failure|UVM_(FATAL|ERROR) +: +[1-9]' system.log

clean:
	rm -f system_coverage.vhd work-obj08.cf osvvm-obj08.cf *.o system.log system.ghw $(TOP)
