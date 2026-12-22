# Four-stage RV32I lab

Computer Architecture Lab, NTUA (2026-2027). Last updated: 2026-12-22.

- `2026-RISC-V-Impl-Prj-11-Jan.pdf`: lab specification
- `riscv-pipeline-presentation.pdf`: lecture slides
- `src/`: starter code (`rv32_pkg.sv` and `if_stage.sv` are complete; the other seven modules have `TODO` stubs)
- `tests/`: unit testbenches, integration testbench, and pre-assembled hex programs

Requires Verilator 5, Make, and a C++ compiler. No RISC-V toolchain is needed.
`make if_stage` passes out of the box.

## Make commands

| Command | What it does |
| --- | --- |
| `make test` | Run all seven module tests and six processor programs |
| `make unit` | Run module tests only |
| `make <module>` | Build and run one module test (e.g. `make hazard_unit`) |
| `make integration` | Run the processor on all six programs |
| `make integration PROGRAMS=load_use` | Run one program |
| `make wave` | Run `assignment.hex` and write `assignment.vcd` |
| `make clean` | Remove build artifacts and waveform |

## Modules

`src/rv32.sv` wires the stages and holds `PC` and the pipeline registers. `src/rv32_pkg.sv` defines `op_t` and the packed structs (`if_id_t`, `id_ex_t`, `ex_wb_t`).

| Module | Responsibility |
| --- | --- |
| `if_stage` | Read instruction memory at `PC` and compute `PC + 4` |
| `id_stage` | Decode opcode, registers, and signed immediate |
| `register_file` | Two combinational read ports (`x0` = 0), one clocked write port |
| `hazard_unit` | Detect RAW hazards against valid `EX`/`WB` destinations (ignoring `x0`) |
| `ex_stage` | Compute ALU results, addresses, branch decisions, targets, and links |
| `wb_stage` | Select load or EX result and gate register/memory writes |
| `data_mem` | 256-word memory using byte addresses (`addr[9:2]`) |

## Waveforms

Run `make wave` and open `assignment.vcd` in GTKWave. Under `tb_rv32.dut`, inspect `pc`, `stall`, `flush`, `if_id.valid`, `id_ex.valid`, and `ex_wb.valid`.
