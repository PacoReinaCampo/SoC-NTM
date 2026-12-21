TOP := ntm_accelerator_intelligence_tasks_testbench
GHDL ?= ghdl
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
	@echo "OK verification -> rtl $(TOP) (ghdl)"

test: DUMP_FLAGS := --wave=system.ghw
build: check
	sh system.g
	$(GHDL) -e --std=08 -frelaxed $(TOP)

simulate: build
	$(GHDL) -r --std=08 -frelaxed $(TOP) --assert-level=error --ieee-asserts=disable-at-0 $(DUMP_FLAGS) > system.log || { cat system.log; exit 1; }
	@cat system.log
	@grep -q 'PASS ' system.log && ! grep -Eq 'Fatal:|Failure:|FATAL_ERROR|ERROR:|assertion failure|UVM_(FATAL|ERROR) +: +[1-9]' system.log

clean:
	rm -f work-obj08.cf osvvm-obj08.cf *.o system.log system.ghw $(TOP)

# Compare the ordered binary64 outputs independently of clock latency.
SIM_ROOT := $(abspath ../../../../../../../..)
NTM_TOP := tasks/intelligence/modeling/ntm/top
PARITY_DIRS := $(foreach flow,validation verification,$(SIM_ROOT)/vhdl/$(flow)/$(NTM_TOP)/ghdl $(SIM_ROOT)/verilog/$(flow)/$(NTM_TOP)/iverilog)
define CHECK_PARITY
import math, pathlib, re, struct, sys
reference = None
worst = 0.0
for directory in sys.argv[1:]:
    log = (pathlib.Path(directory) / "system.log").read_text()
    words = re.findall(r"NTM_Y\s+(\S+)", log)
    results = [struct.unpack(">d", bytes.fromhex(word))[0] for word in words]
    if len(results) != 14:
        sys.exit(f"{directory} returned {len(results)} samples, expected 14")
    if reference is None:
        reference = results
    for index, (expected, actual) in enumerate(zip(reference, results)):
        error = abs(expected - actual)
        if not math.isfinite(error) or error > 1e-10:
            sys.exit(f"{directory} vector {index} expected {expected}, got {actual}")
        worst = max(worst, error)
print(f"PASS NTM parity across four implementations, maximum absolute error {worst:.3g}")
endef

.PHONY: parity
parity: export NTM_CHECK = $(CHECK_PARITY)
parity:
	@set -e; for dir in $(PARITY_DIRS); do $(MAKE) -C "$$dir" simulate; done
	@python3 -c "$$NTM_CHECK" $(PARITY_DIRS)
