TOP := ntm_accelerator_intelligence_procedures_testbench
SETTINGS := ../../../../../../../../../settings64_msim.sh
export PATH := $(shell . "$(SETTINGS)" && printf '%s' "$$PATH")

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
	@echo "OK verification -> rtl $(TOP) (msim)"

build: check
	@if [ ! -d work ]; then vlib work; fi
	vcom -2008 -f system.f

simulate: build
	vsim -c -onfinish stop -l system.log work.$(TOP) -do "onerror {quit -code 1}; run -all; quit -code 0"
	@grep -q 'PASS ' system.log && ! grep -Eq 'Fatal:|Failure:|FATAL_ERROR|ERROR:|assertion failure|UVM_(FATAL|ERROR) +: +[1-9]' system.log

clean:
	rm -rf work
	rm -f system.log vsim.wlf transcript
