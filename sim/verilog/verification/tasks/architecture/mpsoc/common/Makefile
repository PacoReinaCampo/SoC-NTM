# Run the six MPSOC bus benches from this directory.
SIMULATOR ?= iverilog
BUSES := ahb4 apb4 axi4 bb tl wb
TOOLS := iverilog msim vivado
ifeq ($(filter $(SIMULATOR),$(TOOLS)),)
$(error Unsupported simulator $(SIMULATOR))
endif

.PHONY: all check build simulate test clean $(BUSES)
all check build simulate test clean: $(BUSES)
$(BUSES):
	+$(MAKE) -C ../interface/$@/$(SIMULATOR) $(or $(filter-out $(BUSES),$(MAKECMDGOALS)),all)
