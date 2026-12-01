VCS ?= $(VCS_HOME)/bin/vcs
VERDI ?= $(VERDI_HOME)/bin/verdi
SEED ?= 1
TEST ?= part2_test
UVM_VERBOSITY ?= UVM_MEDIUM

PART1 = ../../PART1/sim
INCDIRS = +incdir+. +incdir+$(PART1) +incdir+$(PART1)/common +incdir+$(PART1)/master
SV_SRCS = \
	matmul_part2.sv \
	../../matmul_8x8.sv \
	../../matmul.v \
	../../apb_slave.sv \
	$(PART1)/common/apb_common_pkg.sv \
	$(PART1)/common/apb_if.sv \
	$(PART1)/master/apb_master_pkg.sv \
	mem_if.sv \
	mem_pkg.sv \
	testbench.sv

.PHONY: compile compile_verdi sim waves clean

compile:
	$(VCS) -full64 -sverilog -timescale=1ns/1ps -ntb_opts uvm \
		-top testbench $(INCDIRS) $(SV_SRCS) \
		-debug_access+all -lca -l compile.log

compile_verdi:
	$(VCS) -full64 -sverilog -timescale=1ns/1ps -ntb_opts uvm \
		-top testbench $(INCDIRS) $(SV_SRCS) \
		-debug_access+all -kdb -lca -l compile_verdi.log

sim:
	./simv +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(UVM_VERBOSITY) \
		+ntb_random_seed=$(SEED) -l sim_$(SEED).log

waves:
	$(VERDI) -dbdir ./simv.daidir -ssf novas.fsdb -nologo

clean:
	rm -rf csrc simv simv.daidir *.log *.fsdb *.vdb ucli.key DVEFiles verdiLog novas.*
