# NOVA-8 CPU

## 1. Project Overview

Nova-8 is a custom 8-bit processor designed and implemented using Verilog HDL.

The project demonstrates the fundamental principles of processor architecture, including instruction fetching, decoding, execution, memory access, register operations, arithmetic and logical processing, and program control flow.

The processor uses a multicycle execution design and a Harvard architecture with separate instruction and data memories.

## 2. Processor Specifications

| Feature | Specification |
|---|---|
| Processor name | Nova-8 |
| Architecture | 8-bit |
| Instruction width | 16 bits |
| Data width | 8 bits |
| Program Counter | 8 bits |
| General-purpose registers | 8 |
| Register width | 8 bits |
| Instruction memory | 256 × 16 bits |
| Data memory | 256 × 8 bits |
| Architecture type | Harvard |
| Execution | Multicycle |
| HDL | Verilog-2001 |
| Simulation | Icarus Verilog |

## 3. Instruction Set Architecture

Nova-8 supports the following instructions:

| Opcode | Instruction | Description |
|---|---|---|
| 0x0 | NOP | No operation |
| 0x1 | ADD | Addition |
| 0x2 | SUB | Subtraction |
| 0x3 | AND | Bitwise AND |
| 0x4 | OR | Bitwise OR |
| 0x5 | XOR | Bitwise XOR |
| 0x6 | NOT | Bitwise NOT |
| 0x7 | LDI | Load immediate value |
| 0x8 | LOAD | Load from data memory |
| 0x9 | STORE | Store to data memory |
| 0xA | MOV | Copy register value |
| 0xB | JMP | Unconditional jump |
| 0xC | JZ | Jump if zero |
| 0xD | CMP | Compare registers |
| 0xF | HALT | Stop execution |

## 4. Processor Components

The RTL design contains 14 Verilog modules:

1. ALU
2. Register File
3. Control Unit
4. CPU Controller
5. Instruction Decoder
6. Instruction Memory
7. Data Memory
8. Program Counter
9. Address Multiplexer
10. ALU Multiplexer
11. Program Counter Multiplexer
12. Writeback Multiplexer
13. Status Register
14. Top-Level Nova-8 CPU

## 5. Project Structure

```text
nova8-cpu/
│
├── rtl/
│   ├── address_mux.v
│   ├── alu.v
│   ├── alu_mux.v
│   ├── control_unit.v
│   ├── cpu_controller.v
│   ├── data_memory.v
│   ├── instruction_decoder.v
│   ├── instruction_memory.v
│   ├── pc_mux.v
│   ├── program_counter.v
│   ├── register_file.v
│   ├── status_register.v
│   ├── writeback_mux.v
│   └── nova8_cpu.v
│
├── testbench/
│   ├── address_mux_tb.v
│   ├── alu_mux_tb.v
│   ├── alu_tb.v
│   ├── conditional_branch_tb.v
│   ├── control_unit_tb.v
│   ├── cpu_controller_tb.v
│   ├── data_memory_tb.v
│   ├── instruction_decoder_tb.v
│   ├── instruction_memory_tb.v
│   ├── multiply_tb.v
│   ├── nova8_alu_ops_tb.v
│   ├── nova8_branch_tb.v
│   ├── nova8_cpu_tb.v
│   ├── nova8_flags_tb.v
│   ├── nova8_hex_tb.v
│   ├── nova8_memory_tb.v
│   ├── nova8_pc_tb.v
│   ├── pc_mux_tb.v
│   ├── program_counter_tb.v
│   ├── register_file_tb.v
│   ├── status_register_tb.v
│   ├── sum_loop_tb.v
│   └── writeback_mux_tb.v
│
├── programs/
│   ├── nova8_program.hex
│   ├── first_program.asm
│   ├── first_program.hex
│   ├── sum_loop.asm
│   ├── sum_loop.hex
│   ├── multiply.asm
│   ├── multiply.hex
│   ├── conditional_branch.asm
│   └── conditional_branch.hex
│
├── scripts/
│   ├── nova8_assembler.py
│   └── run_regression.ps1
│
└── README.md
```

## 6. Sample Programs

The project includes four sample assembly programs:

1. `first_program.asm` – Demonstrates basic arithmetic and memory operations.
2. `sum_loop.asm` – Calculates the sum of numbers from 1 to 5, producing 15.
3. `multiply.asm` – Multiplies 4 by 3 using repeated addition, producing 12.
4. `conditional_branch.asm` – Demonstrates comparison and conditional branching.

Each sample program has a corresponding HEX machine-code file.

## 7. Python Assembler

Nova-8 includes a Python-based assembler that translates assembly instructions into 16-bit hexadecimal machine code.

Features include:

- Support for all 15 processor instructions.
- Register operands R0–R7.
- Decimal and hexadecimal numbers.
- Label definitions and references.
- Conditional and unconditional jumps.
- Assembly comments.
- Syntax and operand validation.

### Example assembly program

```asm
LDI R1, 5
LDI R2, 3
ADD R3, R1, R2
HALT
```

### Assemble a program

```powershell
python .\scripts\nova8_assembler.py .\programs\first_program.asm .\programs\first_program.hex
```

## 8. Running Simulations

Nova-8 uses Icarus Verilog for compilation and simulation.

### Compile a testbench

```powershell
$rtlFiles = Get-ChildItem .\rtl\*.v | ForEach-Object { $_.FullName }

iverilog -g2012 -o .\test.vvp $rtlFiles .\testbench\testbench_name.v
```

### Run the simulation

```powershell
vvp .\test.vvp
```

### Run the complete regression suite

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\run_regression.ps1
```

## 9. Verification and Testing

Nova-8 has been tested using individual module testbenches, CPU-level testbenches, and sample-program testbenches.

Verification covers:

- Arithmetic and logical operations.
- Register operations.
- Instruction decoding.
- Memory read and write operations.
- Program counter operations.
- Branching and jump instructions.
- Status flags.
- Complete CPU execution.
- HEX program loading.
- Sample assembly programs.

### Latest regression results

| Test result | Count |
|---|---:|
| Total tests | 23 |
| Passed | 23 |
| Failed | 0 |

**Overall result: ALL 23 TESTS PASSED.**

## 10. Development Tools

- Verilog HDL
- Icarus Verilog
- GTKWave
- Python
- Visual Studio Code
- PowerShell

## 11. Future Hardware Deployment

The current Nova-8 design has been verified through simulation.

Physical FPGA deployment is a separate future stage requiring:

- A compatible FPGA development board.
- FPGA synthesis.
- Pin assignments.
- Timing constraints.
- Hardware programming and testing.

## 12. Final Project Status

| Project component | Status |
|---|---|
| RTL processor design | Completed |
| Instruction set implementation | Completed |
| Python assembler | Completed |
| Sample programs | Completed |
| Testbench development | Completed |
| Regression testing | Completed |
| Documentation | Completed |
| Project cleanup | Completed |
| Physical FPGA deployment | Not yet performed |

---

**Project: NOVA-8**

A custom 8-bit processor designed, implemented, assembled, simulated, and verified using Verilog HDL.