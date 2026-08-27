TOPLEVEL_LANG := verilog
SIM ?= verilator
TEST ?= pass

FIXTURE_DIR := $(CURDIR)/fixtures
TEST_MODULE_DIR := $(CURDIR)/tests

ifeq ($(TEST),pass)
VERILOG_SOURCES := $(FIXTURE_DIR)/pass/counter.v
else ifeq ($(TEST),fail)
VERILOG_SOURCES := $(FIXTURE_DIR)/fail/counter.v
else
$(error TEST must be pass or fail)
endif

TOPLEVEL := counter
MODULE := test_counter
COMPILE_ARGS += --language 1364-2001
SIM_BUILD := $(CURDIR)/build/$(TEST)
COCOTB_RESULTS_FILE := $(CURDIR)/build/$(TEST)/results.xml
export PYTHONPATH := $(TEST_MODULE_DIR):$(PYTHONPATH)

include $(shell cocotb-config --makefiles)/Makefile.sim
