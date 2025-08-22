SHELL=/bin/bash -o pipefail
.SHELLFLAGS += -e

PKG_SRCS  := $(PWD)/../pkg/types.sv
HDL_SRCS  := $(shell find $(PWD)/../hdl -name '*.sv')
COMM_HVL  := $(shell find $(PWD)/../hvl/common                -name '*.sv' -o -name '*.v' -o -name '*.o' -o -name '*.so')
VCS_HVL   := $(COMM_HVL) $(shell find $(PWD)/../hvl/vcs       -name '*.sv' -o -name '*.v' -o -name '*.o' -o -name '*.so')
VER_HVL   := $(COMM_HVL) $(shell find $(PWD)/../hvl/verilator -name '*.sv' -o -name '*.v' -o -name '*.o' -o -name '*.so' -o -name '*.cpp')
SRAM_SRCS := $(shell find $(PWD)/../sram/output -name '*.v')
HDRS      := $(shell find $(PWD)/../hvl -name '*.svh') $(PWD)/../hvl/common/rvfi_reference.json
DW_IP     := $(shell python3 $(PWD)/../bin/get_options.py dw_ip)
VCS_SRCS  := $(PKG_SRCS) $(HDL_SRCS) $(VCS_HVL) $(SRAM_SRCS) $(DW_IP)
VER_SRCS  := $(PKG_SRCS) $(HDL_SRCS) $(VER_HVL) $(SRAM_SRCS) $(DW_IP)

TIMEOUT   ?= 10000000

ECE411_NO_FLOAT = $(shell python3 $(PWD)/../bin/get_options.py no_float)

export VCS_ARCH_OVERRIDE=linux
COMMON_FLAGS = +incdir+$(PWD)/../hvl/common  $(ECE411_NO_FLOAT) +define+DW_SUPPRESS_WARN +incdir+$(DW)/sim_ver
VCS_FLAGS    = $(COMMON_FLAGS) +incdir+$(PWD)/../hvl/vcs -licqueue -full64 -lca -sverilog -timescale=1ps/1ps -debug_acc+all -kdb -suppress=LCA_FEATURES_ENABLED -msg_config=../vcs_warn.config -xprop=../xprop.config -xprop=flowctrl -assert svaext
VER_FLAGS    = $(COMMON_FLAGS) +incdir+$(PWD)/../hvl/verilator -Wall --timescale 1ps/1ps -Mdir build -O3 -CFLAGS "-Ofast -march=native" --x-assign fast --x-initial fast --noassert --cc --exe ../verilator_warn.vlt --trace-fst --trace-structs --trace-max-array 1048576 --trace-max-width 1048576 +define+ECE411_VERILATOR

vcs/top_tb: $(VCS_SRCS) $(HDRS)
	mkdir -p vcs
	python3 check_sus.py
	python3 ../bin/rvfi_reference.py 8 $(ECE411_NO_FLOAT)
	cd vcs && vcs $(VCS_SRCS) $(VCS_FLAGS) -l compile.log -top top_tb -o top_tb
	bash check_compile_error.sh

.PHONY: run_vcs_top_tb
run_vcs_top_tb: vcs/top_tb $(PROG)
	mkdir -p spike
	python3 ../bin/generate_memory_file.py -32 ../testcode/coremark_im.elf
	rm -f vcs/dump.fsdb
	python3 $(PWD)/../bin/get_options.py clock
	python3 $(PWD)/../bin/get_options.py bmem_x
	cd vcs && ./top_tb -l simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock) \
		+BRAM_0_ON_X_ECE411=$(shell python3 $(PWD)/../bin/get_options.py bmem_x) \
		+MEMLST_ECE411="$(PWD)/bin/memory_32.lst" \
		+ELF_ECE411="$(PWD)/bin/spike_dpi.elf"

############# CUSTOM TESTBENCHES #############

vcs/fifo_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl -name 'fifo.sv')
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl -name 'fifo.sv') $(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top fifo_tb -o fifo_tb

.PHONY: run_vcs_fifo_tb
run_vcs_fifo_tb: vcs/fifo_tb
	rm -f vcs/fifo_dump.fsdb
	cd vcs && ./fifo_tb -l fifo_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock)

#############

vcs/mul_fu_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl/functional_units -name 'mul_fu.sv') $(shell find $(PWD)/../hvl/vcs -name 'mul_fu_tb.sv')
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl/functional_units -name 'mul_fu.sv') $(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top mul_fu_tb -o mul_fu_tb

.PHONY: run_vcs_mul_fu_tb
run_vcs_mul_fu_tb: vcs/mul_fu_tb
	rm -f vcs/mul_fu_dump.fsdb
	cd vcs && ./mul_fu_tb -l mul_fu_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock)

#############

vcs/div_fu_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl/functional_units -name 'div_fu.sv') $(shell find $(PWD)/../hvl/vcs -name 'div_fu_tb.sv')
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl/functional_units -name 'div_fu.sv') $(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top div_fu_tb -o div_fu_tb

.PHONY: run_vcs_div_fu_tb
run_vcs_div_fu_tb: vcs/div_fu_tb
	rm -f vcs/div_fu_dump.fsdb
	cd vcs && ./div_fu_tb -l div_fu_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock)

#############

vcs/alu_res_station_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl/ooo_structures -name 'alu_res_station.sv') $(shell find $(PWD)/../hvl/vcs -name 'alu_res_station_tb.sv')
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl/ooo_structures -name 'alu_res_station.sv') $(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top alu_res_station_tb -o alu_res_station_tb

.PHONY: run_vcs_alu_res_station_tb
run_vcs_alu_res_station_tb: vcs/alu_res_station_tb
	rm -f vcs/alu_res_station_dump.fsdb
	cd vcs && ./alu_res_station_tb -l alu_res_station_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock)

#############

vcs/writeback_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl/pipeline_stages -name 'writeback.sv') $(shell find $(PWD)/../hvl/vcs -name 'writeback_tb.sv')
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl/pipeline_stages -name 'writeback.sv') $(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top writeback_tb -o writeback_tb

.PHONY: run_vcs_writeback_tb
run_vcs_writeback_tb: vcs/writeback_tb
	rm -f vcs/writeback_dump.fsdb
	cd vcs && ./writeback_tb -l writeback_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock)

#############

vcs/commit_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl/pipeline_stages -name 'commit.sv') $(shell find $(PWD)/../hvl/vcs -name 'commit_tb.sv')
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl/pipeline_stages -name 'commit.sv') $(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top commit_tb -o commit_tb

.PHONY: run_vcs_commit_tb
run_vcs_commit_tb: vcs/commit_tb
	rm -f vcs/commit_dump.fsdb
	cd vcs && ./commit_tb -l commit_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock)

#############

vcs/prf_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl/ooo_structures -name 'prf.sv') $(shell find $(PWD)/../hvl/vcs -name 'prf_tb.sv')
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl/ooo_structures -name 'prf.sv') $(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top prf_tb -o prf_tb

.PHONY: run_vcs_prf_tb
run_vcs_prf_tb: vcs/prf_tb
	rm -f vcs/prf_dump.fsdb
	cd vcs && ./prf_tb -l prf_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock)

#############

vcs/free_list_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl/ooo_structures -name 'free_list.sv') $(shell find $(PWD)/../hdl/ooo_structures -name 'rats.sv') $(shell find $(PWD)/../hvl/vcs -name 'free_list_tb.sv')
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl/ooo_structures -name 'free_list.sv') $(shell find $(PWD)/../hdl/ooo_structures -name 'rats.sv') $(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top free_list_tb -o free_list_tb

.PHONY: run_vcs_free_list_tb
run_vcs_free_list_tb: vcs/free_list_tb
	rm -f vcs/free_list_dump.fsdb
	cd vcs && ./free_list_tb -l free_list_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock)

#############

vcs/rob_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl/ooo_structures -name 'rob.sv') $(shell find $(PWD)/../hvl/vcs -name 'rob_tb.sv')
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl/ooo_structures -name 'rob.sv') $(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top rob_tb -o rob_tb

.PHONY: run_vcs_rob_tb
run_vcs_rob_tb: vcs/rob_tb
	rm -f vcs/rob_dump.fsdb
	cd vcs && ./rob_tb -l free_list_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock)

#############

vcs/lb_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl -name 'cache.sv') $(shell find $(PWD)/../hdl -name 'sp_ff_array.sv') $(shell find $(PWD)/../hvl/vcs -name 'lb_tb.sv')
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl -name 'cache.sv') $(shell find $(PWD)/../hdl -name 'sp_ff_array.sv') $(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top lb_tb -o lb_tb

.PHONY: run_vcs_lb_tb
run_vcs_lb_tb: vcs/lb_tb
	rm -f vcs/lb_dump.fsdb
	cd vcs && ./lb_tb -l lb_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock)

###########

vcs/cacheline_adapter_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl -name 'cacheline_adapter.sv') $(shell find $(PWD)/../hvl/vcs -name 'cacheline_adapter_tb.sv')
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl -name 'cacheline_adapter.sv') $(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top cacheline_adapter_tb -o cacheline_adapter_tb

.PHONY: run_vcs_cacheline_adapter_tb
run_vcs_cacheline_adapter_tb: vcs/cacheline_adapter_tb
	rm -f vcs/cacheline_adapter_dump.fsdb
	cd vcs && ./cacheline_adapter_tb -l cacheline_adapter_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock)

#############

vcs/cache_and_cacheline_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl -name 'cacheline_adapter.sv') \
	$(shell find $(PWD)/../hdl -name 'cache.sv') \
	$(shell find $(PWD)/../hdl -name 'cache_and_cacheline.sv') \
	$(shell find $(PWD)/../hdl -name 'sp_ff_array.sv') \
	$(shell find $(PWD)/../hvl/vcs -name 'cache_and_cacheline_tb.sv') $(COMM_HVL)
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl -name 'cacheline_adapter.sv') \
		$(shell find $(PWD)/../hdl -name 'cache.sv') \
		$(shell find $(PWD)/../hdl -name 'sp_ff_array.sv') \
		$(shell find $(PWD)/../hdl -name 'cache_and_cacheline.sv') \
		$(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top cache_and_cacheline_tb -o cache_and_cacheline_tb

.PHONY: run_vcs_cache_and_cacheline_tb
run_vcs_cache_and_cacheline: vcs/cache_and_cacheline_tb
	rm -f vcs/cache_and_cacheline_dump.fsdb
	cd vcs && ./cache_and_cacheline_tb -l cache_and_cacheline_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock) \
		+MEMLST_ECE411="$(PWD)/../bin/memory_32.lst"

#############

vcs/alu_fu_tb: $(PKG_SRCS) $(shell find $(PWD)/../hdl/functional_units -name 'alu_fu.sv') $(shell find $(PWD)/../hvl/vcs -name 'alu_fu_tb.sv')
	mkdir -p vcs
	cd vcs && vcs $(PKG_SRCS) $(shell find $(PWD)/../hdl/functional_units -name 'alu_fu.sv') $(VCS_HVL) $(SRAM_SRCS) $(DW_IP) $(VCS_FLAGS) -l compile.log -top alu_fu_tb -o alu_fu_tb

.PHONY: run_vcs_alu_fu_tb
run_vcs_alu_fu_tb: vcs/alu_fu_tb
	rm -f vcs/alu_fu_dump.fsdb
	cd vcs && ./alu_fu_tb -l alu_fu_simulation.log -exitstatus -suppress=ASLR_DETECTED_INFO \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock)

############# END CUSTOM TESTBENCHES #############

verilator/build/Vtop_tb: $(VER_SRCS) $(HDRS)
	mkdir -p verilator/build
	python3 check_sus.py
	python3 ../bin/rvfi_reference.py 8 $(ECE411_NO_FLOAT)
	cd verilator ;\
	verilator $(VER_FLAGS) $(VER_SRCS) --top-module top_tb |& tee build/compile.log
	cd verilator/build ;\
	$(MAKE) --jobs=$(shell echo $(shell nproc)-2 | bc) -f Vtop_tb.mk |& tee -a compile.log

.PHONY: run_verilator_top_tb
run_verilator_top_tb: verilator/build/Vtop_tb $(PROG)
	mkdir -p spike
	find ./verilator -maxdepth 1 -type f -delete
	python3 ../bin/generate_memory_file.py -32 $(PROG)
	python3 $(PWD)/../bin/get_options.py clock
	python3 $(PWD)/../bin/get_options.py bmem_x
	cd verilator && ./build/Vtop_tb \
		+TIMEOUT_ECE411=$(TIMEOUT) \
		+CLOCK_PERIOD_PS_ECE411=$(shell python3 $(PWD)/../bin/get_options.py clock) \
		+BRAM_0_ON_X_ECE411=$(shell python3 $(PWD)/../bin/get_options.py bmem_x) \
		+MEMLST_ECE411="$(PWD)/bin/memory_32.lst" \
		+ELF_ECE411="$(PWD)/bin/spike_dpi.elf" \
		|& tee simulation.log

.PHONY: covrep
covrep: vcs/top_tb.vdb
	cd vcs && urg -dir top_tb.vdb

.PHONY: verdi
verdi:
	mkdir -p verdi
	cd verdi && timeout $(ECE411_GUI_TIMEOUT) $(VERDI_HOME)/bin/verdi -ssf $(PWD)/vcs/dump.fsdb

.PHONY: spike
spike: $(ELF)
	mkdir -p spike
	spike --isa=$(shell python3 $(PWD)/../bin/get_options.py arch) -m0xaaaaa000:0x55556000 --log-commits $(ELF) |& tail -n +6 > spike/spike.log

.PHONY: interactive_spike
interactive_spike: $(ELF)
	spike --isa=$(shell python3 $(PWD)/../bin/get_options.py arch) -m0xaaaaa000:0x55556000 --log-commits -d $(ELF)

.PHONY: clean
clean:
	rm -rf bin vcs verdi verilator spike