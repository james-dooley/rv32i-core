# RV32I Core

A pipelined RISC-V (RV32I) processor written in SystemVerilog, verified with Verilator and targeted at a Xilinx 7-series FPGA.

## Status
In progress: building the single-cycle core.

## Repo layout
- `rtl/`: SystemVerilog design files
- `tb/`: testbenches
- `sw/`: RISC-V test programs
- `scripts/`: build and run scripts

## Datapath

![RV32I single-cycle datapath](docs/datapath.svg)

### Design process
I designed the datapath one instruction type at a time, adding only the muxes,
wires, and control signals each new type needed, and checking that earlier
types still worked. These are my hand-drawn sketches from each step.

| Step | What it added |
|---|---|
| [1. R-type](docs/sketches/1-r-type.png) | PC, instruction memory, register file, ALU, writeback |
| [2. I-type + loads](docs/sketches/2-i-type-loads.png) | `imm_gen`, `alu_b` mux, data memory, writeback mux |
| [3. B-type](docs/sketches/3-b-type.png) | Branch comparator, branch-target adder, `next_pc` mux |
| [4. J-type](docs/sketches/4-j-type.png) | `jal`/`jalr` targets, PC+4 writeback path |
| [5. U-type (complete)](docs/sketches/5-u-type-complete.png) | `alu_a` mux for `auipc`, immediate writeback for `lui` |

The final diagram above is a cleaned-up version of sketch 5.