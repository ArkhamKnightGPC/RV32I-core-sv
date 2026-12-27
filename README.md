# RV32I Core in SystemVerilog

This repository contains a SystemVerilog implementation of a 32-bit RISC-V (**RV32I**) processor, based on *Digital Design and Computer Architecture: RISC-V Edition* by Harris & Harris.

Three different microarchitectures are supported: single-cycle, multi-cycle and 5-stage pipelined.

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
└── sw/                  # Test programs
```

## Verification

Verification is handled using [cocotb](https://www.cocotb.org/) testbenches located under `cocotb_verif/`, which require a simulator such as [Icarus Verilog](https://steveicarus.github.io/iverilog/) or [Verilator](https://verilator.org/).

To run the testbenches locally, create a Python virtual environment and install the required dependencies:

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
## Links and resources

- [The RISC-V Instruction Set Manual](https://docs.riscv.org/reference/isa/_attachments/riscv-unprivileged.pdf)
- [SystemVerilog Guide by Zachary Yedidia](https://zyedidia.github.io/notes/sv_guide.pdf)