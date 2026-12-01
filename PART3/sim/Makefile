VCS ?= $(VCS_HOME)/bin/vcs
VERDI ?= $(VERDI_HOME)/bin/verdi
VERILATOR ?= verilator
IVERILOG ?= iverilog
VVP ?= vvp
GTKWAVE ?= gtkwave
SURFER ?= surfer
IVERILOG_OUT = matmul_8x8_iverilog
WAVE_FILE = waves.vcd
UVM_HOME = ../../UVM
UVM_PKG ?= $(UVM_HOME)/uvm_pkg_all_v2020_3_1_nodpi.svh
TB_TOP ?= testbench
TEST ?= apb_test
SEED ?= 1
UVM_VERBOSITY ?= UVM_HIGH
ASSERT_OPTS = -assert summary 

# Enable UVM debug traces when verbosity is UVM_HIGH
ifeq ($(UVM_VERBOSITY),UVM_HIGH)
UVM_DEBUG = +UVM_CONFIG_DB_TRACE +UVM_OBJECTION_TRACE +UVM_PHASE_TRACE
endif

# Sources are listed relative to PART2/sim; top.sv comes first because it
# declares typedefs used by the other RTL modules.
SV_SRCS := \
	../../matmul_with_ram_8x8_apb.sv \
	../../matmul_8x8.sv \
	../../matmul.v \
	../../ram.sv \
	../../apb_slave.sv \
	pe_checker.sv \
	top_checker.sv \
	../../PART1/sim/common/apb_common_pkg.sv \
	../../PART1/sim/common/apb_if.sv \
	../../PART1/sim/master/apb_master_pkg.sv \
	../../PART1/sim/apb_env.svh \
	../../PART1/sim/apb_test.svh \
        ../../PART1/sim/testbench.sv

.PHONY: all compile_and_sim compile compile_verdi sim verilator verilator_bug surfer gtkwave verdi waves gui clean

all: verilator_bug verilator_cov

# Compile and run the UVM testbench
#compile_and_sim:
#	$(VCS) -R -full64 -sverilog -timescale=1ns/1ps -ntb_opts uvm \
#		-top testbench +incdir+. +incdir+../../PART1/sim/common +incdir+../../PART1/sim/master $(SV_SRCS) \
#		-debug_access+all -kdb -lca +UVM_VERBOSITY=$(UVM_VERBOSITY) $(UVM_DEBUG) $(ASSERT_OPTS) \
#		+ntb_random_seed=$(SEED) -l sim_$(SEED).log 2>&1 | tee compile_and_sim.log

# Compile without running
#compile:
#	$(VCS) -full64 -sverilog -timescale=1ns/1ps -ntb_opts uvm \
#		-top testbench +incdir+. +incdir+../../PART1/sim/common +incdir+../../PART1/sim/master $(SV_SRCS) \
#		-debug_access+all -lca -l comp.log 2>&1 | tee compile.log

# Compile with the database needed by Verdi
#compile_verdi:
#	$(VCS) -full64 -sverilog -timescale=1ns/1ps -ntb_opts uvm \
#		-top testbench +incdir+. +incdir+../../PART1/sim +incdir+../../PART1/sim/common +incdir+../../PART1/sim/master $(SV_SRCS) -assert enable_diag \
#		-debug_access+all -kdb -lca -l compile_verdi.log

# Compile and run the testbench with Verilator's binary backend.
verilator:
	${VERILATOR} -Wno-fatal -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC --assert --coverage --sv -j 4 \
	+incdir+${UVM_HOME} +define+UVM_NO_DPI +incdir+. +incdir+../../PART1/sim +incdir+../../PART1/sim/common +incdir+../../PART1/sim/master \
	${UVM_PKG} $(SV_SRCS) --top-module ${TB_TOP} --binary --trace
	./obj_dir/V${TB_TOP} +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(UVM_VERBOSITY) $(UVM_DEBUG) +verilator+error+limit+100 +verilator+seed+$(SEED) 2>&1 | tee verilator_sim_$(SEED).log

verilator_bug:
	${VERILATOR} -Wno-fatal -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC --assert --coverage --sv -j 4 \
	+incdir+${UVM_HOME} +define+UVM_NO_DPI +incdir+. +incdir+../../PART1/sim +incdir+../../PART1/sim/common +incdir+../../PART1/sim/master \
	${UVM_PKG} $(SV_SRCS) --top-module ${TB_TOP} --binary --trace
	./obj_dir/V${TB_TOP} +INJECT_BUG +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(UVM_VERBOSITY) $(UVM_DEBUG) +verilator+error+limit+100 +verilator+seed+$(SEED) 2>&1 | tee verilator_sim_bug_$(SEED).log

verilator_cov:
	verilator_coverage --report summary coverage.dat

# Run the compiled simulation
#sim:
#	./simv +UVM_VERBOSITY=$(UVM_VERBOSITY) $(UVM_DEBUG) $(ASSERT_OPTS) +ntb_random_seed=$(SEED) -l sim_$(SEED).log

#sim_bug:
#	./simv +INJECT_BUG +UVM_VERBOSITY=$(UVM_VERBOSITY) $(UVM_DEBUG) $(ASSERT_OPTS) +ntb_random_seed=$(SEED) -l sim_bug_$(SEED).log
# Launch Verdi, optionally loading the generated waveform database
#verdi:
#	$(VERDI) -dbdir ./simv.daidir -nologo

#waves:
#	$(VERDI) -dbdir ./simv.daidir -ssf novas.fsdb -nologo

# Run a standalone RTL smoke test; Icarus does not support UVM.
iverilog:
	$(IVERILOG) -g2012 -s testbench.sv -o $(IVERILOG_OUT) \
		../../matmul_with_ram_8x8_apb.sv testbench.v
	$(VVP) $(IVERILOG_OUT)

# Re-run the Icarus smoke test, then open its VCD waveform.
gtkwave: 
	$(GTKWAVE) $(WAVE_FILE)

surfer: 
	$(SURFER) $(WAVE_FILE)

#gui:
#	./simv +UVM_VERBOSITY=$(UVM_VERBOSITY) +ntb_random_seed=$(SEED) -gui=verdi

clean:
	rm -rf *.log *.h csrc simv simv.daidir *.vdb *.fsdb ucli.key DVEFiles \
		verdiLog novas.* memfile.dat dmemfile.dat obj_dir coverage.dat cov_annot waves.vcd


