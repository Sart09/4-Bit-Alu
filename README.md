# Accumulator ALU (Verilog)

Overview
-
This repository contains a parameterized, synthesizable Verilog implementation of a sequential accumulator-style ALU (migrated from a Logisim example and extended). The ALU supports signed arithmetic, unsigned carry detection, a combinational barrel shifter, and runs as a sequential accumulator that latches results on a clock edge.

Repository contents
- `accumulator_alu.v` — Top-level Verilog module. Parameterized `WIDTH` (default 8) and `OP_WIDTH`.
- `accumulator_alu_tb.v` — Testbench that exercises key operations and checks flags.
- `LICENSE` — MIT License for this repository.

Features
- Parameterized datapath width via `WIDTH`.
- Supports two's-complement signed operations and four hardware status flags: `Z`, `C`, `N`, `V`.
- Combinational shifter operations: `LSL`, `LSR`, `ASR`.
- Sequential accumulator register with `clk` and active-low async reset `rst_n`.

Opcodes
- `MOV` — load `in_data` into accumulator.
- `ADD`, `SUB` — arithmetic (produce `C` and `V`).
- `AND`, `OR`, `XOR` — bitwise operations.
- `LSL`, `LSR`, `ASR` — shifts by `shamt`.

Requirements
- Icarus Verilog (`iverilog`, `vvp`) for simulation. On Windows, Chocolatey is convenient:

```powershell
choco install iverilog -y
```

Build and run tests

```powershell
# From this repository folder
iverilog -g2012 -o tb.vvp accumulator_alu.v accumulator_alu_tb.v
vvp tb.vvp
```

The testbench prints concise progress and checks:
- Loads a value via `MOV`.
- Performs `ADD` that triggers signed overflow to validate `V`.
- Performs `SUB` and shows flags.
- Performs `ASR` to verify arithmetic right shift behavior.

Design notes
- Combinational logic is contained in `always @(*)` blocks using blocking assignments; sequential register uses non-blocking assignments in `always @(posedge clk or negedge rst_n)`.
- Signed overflow is detected using the top two bits of the extended adder result.

License
- This project is released under the MIT License. See `LICENSE` for details.

Contact / Next steps
- If you want: remove diagnostic prints entirely, create a CI job for simulation, add linting/synthesis constraints, or expand opcode set for more operations.

# 4-bit-alu
This is only just 4 bit alu implemented on logisim software and given the extension of adder and subtractor.
If wanted for multiplier and divisor mail me-   pranaypatil@mitaoe.ac.in   

 ps: no charges will be there. 


steps

open logisim first 
in it open all the .circ files
files in order as 
1) 4 BIT ALU.cir
2) 4BITADDER.circ
3) 4BIT SUBTRACTORmodified.circ
