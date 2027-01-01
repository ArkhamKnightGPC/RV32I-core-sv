# RV32I Core in SystemVerilog

This repository contains a SystemVerilog implementation of a 32-bit RISC-V (**RV32I**) processor, based on *Digital Design and Computer Architecture: RISC-V Edition* by Harris & Harris.

Three different microarchitectures are implemented: single-cycle, multi-cycle and 5-stage pipelined.

Platform-independent models for the memory modules are provided for simulation purposes. The single-cycle microarchitecture implements separate data and instruction memory modules (DMEM and IMEM). The multi-cycle and pipelined microarchitectures implement only one RAM module (DMEM) that stores both instructions and data.

**References**

- [The RISC-V Instruction Set Manual](https://docs.riscv.org/reference/isa/_attachments/riscv-unprivileged.pdf)
- [RISC-V Instruction Set Core Instruction Formats](https://www.cs.sfu.ca/~ashriram/Courses/CS295/assets/notebooks/RISCV/RISCV_CARD.pdf)

## Table of contents
- [Repo structure](#repo-structure)
- [Implementation status](#implementation-status)
    - [Computational instructions](#computational-instructions)
    - [Memory access instructions](#memory-access-instructions)
    - [Control transfer instructions](#control-transfer-instructions)
- [Verification](#verification)
    - [Spike setup](#spike-setup)
    - [RISC-V compilation setup](#risc-v-compilation-setup)
    - [Cocotb testbench setup](#cocotb-testbench-setup)

## Repo structure

```text
├── rtl/
│   ├── single_cycle/    # Single-cycle RV32I core
│   ├── multi_cycle/     # Multi-cycle RV32I core
│   ├── pipelined/       # 5-stage pipelined RV32I core
│   └── common/          # Shared modules (ALU, RegFile, memories, etc.)
├── cocotb_verif/        # cocotb testbenches for constrained-random verification
│   ├── single_cycle/
│   ├── multi_cycle/
│   └── pipelined/
├── spike/               # Spike submodule
└── sw/                  # RISC-V assembly programs used in the cocotb testbenches
```

## Implementation status

The tables below (adapted from [Andrew Waterman's thesis](https://escholarship.org/content/qt7zj0b3m7/qt7zj0b3m7.pdf)) show the instructions currently supported in each of the implemented microarchitectures (single-cycle, multi-cycle, pipelined). The goal of this project is to support the 39 instructions in the unprivileged RV32I base ISA in all three microarchitectures.

### Computational instructions

| Instruction | Format | Description | Single-Cycle | Multi-Cycle | Pipelined |
| :--- | :---: | :---: | :---: | :--- | :---: |
| `add rd, rs1, rs2` | R | Add registers | ✅ | ⏳ | ⏳ |
| `sub rd, rs1, rs2` | R | Subtract registers | ✅ | ⏳ | ⏳ |
| `sll rd, rs1, rs2` | R | Shift left logical by register | ⏳ | ⏳ | ⏳ |
| `srl rd, rs1, rs2` | R | Shift right logical by register | ⏳ | ⏳ | ⏳ |
| `sra rd, rs1, rs2` | R | Shift right arithmetic by register | ⏳ | ⏳ | ⏳ |
| `and rd, rs1, rs2` | R | Bitwise AND with register | ✅ | ⏳ | ⏳ |
| `or rd, rs1, rs2` | R | Bitwise OR with register | ✅ | ⏳ | ⏳ |
| `xor rd, rs1, rs2` | R | Bitwise XOR with register | ⏳ | ⏳ | ⏳ |
| `slt rd, rs1, rs2` | R | Set if less than register (signed) | ✅ | ⏳ | ⏳ |
| `sltu rd, rs1, rs2` | R | Set if less than register (unsigned) | ✅ | ⏳ | ⏳ |
| `addi rd, rs1, imm[11:0]` | I | Add immediate | ✅ | ⏳ | ⏳ |
| `slli rd, rs1, shamt[4:0]` | I | Shift left logical by immediate | ⏳ | ⏳ | ⏳ |
| `srli rd, rs1, shamt[4:0]` | I | Shift right logical by immediate | ⏳ | ⏳ | ⏳ |
| `srai rd, rs1, shamt[4:0]` | I | Shift right arithmetic by immediate | ⏳ | ⏳ | ⏳ |
| `andi rd, rs1, imm[11:0]` | I | Bitwise AND with immediate | ✅ | ⏳ | ⏳ |
| `ori rd, rs1, imm[11:0]` | I | Bitwise OR with immediate | ✅ | ⏳ | ⏳ |
| `xori rd, rs1, imm[11:0]` | I | Bitwise XOR with immediate | ✅ | ⏳ | ⏳ |
| `slti rd, rs1, imm[11:0]` | I | Set if less than immediate (signed) | ✅ | ⏳ | ⏳ |
| `sltiu rd, rs1, imm[11:0]` | I | Set if less than immediate (unsigned) | ⏳ | ⏳ | ⏳ |
| `lui rd, imm[31:12]` | U | Load upper immediate | ✅ | ⏳ | ⏳ |
| `auipc rd, imm[31:12]` | U | Add upper immediate to `pc` | ⏳ | ⏳ | ⏳ |

### Memory access instructions

| Instruction | Format | Description | Single-Cycle | Multi-Cycle | Pipelined |
| :--- | :---: | :---: | :---: | :--- | :---: |
| `lb rd, imm[11:0](rs1)` | I | Load byte (signed)| ⏳ | ⏳ | ⏳ |
| `lbu rd, imm[11:0](rs1)` | I | Load byte (unsigned)| ⏳ | ⏳ | ⏳ |
| `lh rd, imm[11:0](rs1)` | I | Load half-word (signed)| ⏳ | ⏳ | ⏳ |
| `lhu rd, imm[11:0](rs1)` | I | Load half-word (unsigned)| ⏳ | ⏳ | ⏳ |
| `lw rd, imm[11:0](rs1)` | I | Load word | ✅ | ⏳ | ⏳ |
| `sb rs2, imm[11:0](rs1)` | S | Store byte | ⏳ | ⏳ | ⏳ |
| `sh rs2, imm[11:0](rs1)` | S | Store half-word | ⏳ | ⏳ | ⏳ |
| `sw rs2, imm[11:0](rs1)` | S | Store word | ✅ | ⏳ | ⏳ |
| `fence pred, succ` | I | Memory ordering fence | ⏳ | ⏳ | ⏳ |
| `fence.i` | I | Instruction Memory ordering fence | ⏳ | ⏳ | ⏳ |

### Control transfer instructions

| Instruction | Format | Description | Single-Cycle | Multi-Cycle | Pipelined |
| :--- | :---: | :---: | :---: | :--- | :---: |
| `beq rs1, rs2, imm[12:1]` | B | Branch if equal | ✅ | ⏳ | ⏳ |
| `bne rs1, rs2, imm[12:1]` | B | Branch if not equal | ⏳ | ⏳ | ⏳ |
| `blt rs1, rs2, imm[12:1]` | B | Branch if less than (signed) | ⏳ | ⏳ | ⏳ |
| `bltu rs1, rs2, imm[12:1]` | B | Branch if less than (unsigned) | ⏳ | ⏳ | ⏳ |
| `bge rs1, rs2, imm[12:1]` | B | Branch if greater or equal (signed) | ⏳ | ⏳ | ⏳ |
| `bgeu rs1, rs2, imm[12:1]` | B | Branch if greater or equal (unsigned) | ⏳ | ⏳ | ⏳ |
| `jal rd, imm[20:1]` | J | Jump and link | ✅ | ⏳ | ⏳ |
| `jalr rd, rs1, imm[11:0]` | I | Jump and link register | ⏳ | ⏳ | ⏳ |

## Verification

To verify each microarchitecture, [cocotb](https://www.cocotb.org/) testbenches are provided under `cocotb_verif/` using [Verilator](https://verilator.org/).

### Spike setup

The [Spike](https://github.com/riscv-software-src/riscv-isa-sim) RISC-V ISA simulator is used as a golden model for functional verification. To do this, Spike is added as a [Git Submodule](https://git-scm.com/book/en/v2/Git-Tools-Submodules), to fetch the necessary code run

```
cd spike/
git submodule init
git submodule update
```

Then to build Spike locally, run

```
cd spike
mkdir build && cd build
../configure --prefix=$(pwd)/install
make -j$(nproc)
make install
```

Add the local install directory to `~/.bashrc`

```bash
export PATH="$(pwd)/install/bin:$PATH"
```

### RISC-V compilation setup

Because support for instructions is added gradually, *.s* programs are used for testing to control exactly which instructions are issued to the CPU in each test.

To provide *.elf* files for Spike, each *.s* program under `sw/` needs to be compiled before running the testbench. To do this, we use the [xPack GNU RISC-V Embedded GCC](https://xpack-dev-tools.github.io/riscv-none-elf-gcc-xpack/) package, a prebuilt version of the RISC-V toolchain to cross-compile C programs. To install, run

```
xpm install @xpack-dev-tools/riscv-none-elf-gcc@15.2.0-1.1 --verbose --global
```

It is important to add the install directory to *PATH* in your system's *.bashrc* file as well.

```
cd sw/
./build.sh
```

### Cocotb testbench setup

Finally, to run the testbenches locally, create a Python virtual environment and install the required dependencies:

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

Then navigate to the directory for the microarchitecture you want to test and run `make`:

```bash
cd cocotb_verif/single_cycle
make
```
