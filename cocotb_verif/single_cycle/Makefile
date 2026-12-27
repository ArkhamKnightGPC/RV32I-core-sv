.DEFAULT_GOAL := sim

ROOT_DIR = ../..
SRC = $(ROOT_DIR)/rtl

SIM ?= icarus
TOPLEVEL_LANG ?= verilog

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

# COCOTB_TOPLEVEL is the name of the toplevel module in your Verilog or VHDL file
COCOTB_TOPLEVEL = core

# COCOTB_TEST_MODULES is the basename of the Python test file(s)
COCOTB_TEST_MODULES = main

# default log level of all "cocotb" Python loggers
COCOTB_LOG_LEVEL = INFO

# Enable waveform generation
WAVES = 1

# include cocotb's make rules to take care of the simulator setup
include $(shell cocotb-config --makefiles)/Makefile.sim