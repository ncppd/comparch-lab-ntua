VERILATOR ?= verilator
FLAGS = --binary --timing --assert
UNITS = if_stage id_stage ex_stage wb_stage register_file data_mem hazard_unit
PKG = src/rv32_pkg.sv
RTL = $(PKG) $(addprefix src/,$(addsuffix .sv,$(UNITS))) src/rv32.sv
SIM = obj_dir/Vtb_rv32
PROGRAMS = assignment alu memory branches load_use taken

.PHONY: test unit integration wave clean $(UNITS)

test: unit integration

unit: $(UNITS)

$(UNITS): %: obj_dir/unit_%/sim
	@$<

obj_dir/unit_%/sim: src/%.sv tests/tb_%.sv $(PKG) Makefile
	@mkdir -p obj_dir/unit_$*
	+$(VERILATOR) $(FLAGS) --Mdir obj_dir/unit_$* -o sim --top-module tb_$* $(PKG) src/$*.sv tests/tb_$*.sv

integration: $(SIM)
	@for name in $(PROGRAMS); do $(SIM) +test=$$name || exit 1; done

wave: $(SIM)
	$(SIM) +test=assignment +trace

$(SIM): $(RTL) tests/tb_rv32.sv Makefile
	+$(VERILATOR) $(FLAGS) --trace --trace-structs --top-module tb_rv32 $(RTL) tests/tb_rv32.sv

clean:
	rm -rf obj_dir assignment.vcd
