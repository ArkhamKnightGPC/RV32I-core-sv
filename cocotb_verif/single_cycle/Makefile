.DEFAULT_GOAL := sim

ROOT_DIR = ../..
SRC = $(ROOT_DIR)/rtl

SIM = verilator
EXTRA_ARGS += --trace --trace-structs

VERILOG_SOURCES += \
	$(SRC)/common/PC.sv \
	$(SRC)/common/RegFile.sv \
	$(SRC)/common/DMEM.sv \
	$(SRC)/common/SignExtend.sv \
	$(SRC)/common/ALU.sv \
	$(SRC)/common/IMEM.sv \
	$(SRC)/single_cycle/datapath.sv \
	$(SRC)/single_cycle/control_unit.sv \
	$(SRC)/single_cycle/core.sv

# TOPLEVEL is the name of the toplevel module in your Verilog or VHDL file
TOPLEVEL = core

# MODULE is the basename of the Python test file(s)
MODULE = main

# include cocotb's make rules to take care of the simulator setup
include $(shell cocotb-config --makefiles)/Makefile.sim