# Makefile
# See https://docs.cocotb.org/en/stable/quickstart.html for more info

# defaults
SIM ?= icarus
FST ?= -fst # Use more efficient FST format
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(CURDIR)/../src
DESIGN ?= integer
export DESIGN

ifeq ($(DESIGN),integer)
ARRAY_SOURCE = $(SRC_DIR)/array.sv
OPERATOR_TB = $(CURDIR)/multiplier_tb.sv
else ifeq ($(DESIGN),fp8)
ARRAY_SOURCE = $(CURDIR)/../variants/fp8/array.sv
OPERATOR_TB = $(CURDIR)/../variants/fp8/operators_tb.sv
else
$(error DESIGN must be integer or fp8)
endif

ifneq ($(GATES),yes)

# RTL simulation:
SIM_BUILD = sim_build/$(DESIGN)/rtl
VERILOG_SOURCES += $(SRC_DIR)/project.v $(ARRAY_SOURCE)

else

# Gate level simulation:
SIM_BUILD = sim_build/$(DESIGN)/gl
COMPILE_ARGS    += -DGL_TEST
COMPILE_ARGS    += -DFUNCTIONAL
COMPILE_ARGS    += -DUSE_POWER_PINS
COMPILE_ARGS    += -DSIM
COMPILE_ARGS    += -DUNIT_DELAY=\#1
VERILOG_SOURCES += $(PDK_ROOT)/sky130A/libs.ref/sky130_fd_sc_hd/verilog/primitives.v
VERILOG_SOURCES += $(PDK_ROOT)/sky130A/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v

# this gets copied in by the GDS action workflow
ifeq ($(DESIGN),fp8)
ifndef GATE_LEVEL_NETLIST
$(error FP8 gate tests require GATE_LEVEL_NETLIST pointing to the archived FP8 netlist)
endif
endif
GATE_LEVEL_NETLIST ?= $(CURDIR)/gate_level_netlist.v
VERILOG_SOURCES += $(GATE_LEVEL_NETLIST)

endif

# Allow sharing configuration between design and testbench via `include`:
COMPILE_ARGS 		+= -I$(SRC_DIR)

# Include the testbench sources:
VERILOG_SOURCES += $(CURDIR)/tb.v
TOPLEVEL = tb

# List test modules to run, separated by commas and without the .py suffix:
COCOTB_TEST_MODULES = test

# include cocotb's make rules to take care of the simulator setup
include $(shell cocotb-config --makefiles)/Makefile.sim

.PHONY: operators multiplier
multiplier: operators
operators:
	mkdir -p sim_build/$(DESIGN)
	python3 $(DESIGN).py sim_build/$(DESIGN)/expected.hex
	iverilog -g2012 -s multiplier_tb -o sim_build/$(DESIGN)/operators $(ARRAY_SOURCE) $(OPERATOR_TB)
	vvp sim_build/$(DESIGN)/operators +expected=sim_build/$(DESIGN)/expected.hex
