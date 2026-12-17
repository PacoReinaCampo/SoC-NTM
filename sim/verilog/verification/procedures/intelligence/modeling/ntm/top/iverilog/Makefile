TOP := ntm_accelerator_intelligence_procedures_testbench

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
	  END {if (!roots["rtl"] || !roots["verification"] || !found) exit 1}' system.s); \
	for path in $$paths; do test -e "$$path" || { echo "Missing source: $$path"; exit 1; }; done
	@echo "OK verification -> rtl $(TOP) (iverilog)"

test: DUMP_FLAGS := -DNTM_DUMP
build: check
	iverilog -g2012 -s $(TOP) $(DUMP_FLAGS) -o system.vvp -c system.s

simulate: build
	vvp system.vvp > system.log || { cat system.log; exit 1; }
	@cat system.log
	@grep -q 'PASS ' system.log && ! grep -Eq 'Fatal:|Failure:|FATAL_ERROR|ERROR:|assertion failure|UVM_(FATAL|ERROR) +: +[1-9]' system.log

clean:
	rm -f system.vvp system.log system.vcd
