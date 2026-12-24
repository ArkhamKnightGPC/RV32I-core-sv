# RV32I Core in SystemVerilog

This repository contains a SystemVerilog implementation of a 32-bit RISC-V (**RV32I**) processor, based on *Digital Design and Computer Architecture: RISC-V Edition* by Harris & Harris.

## Repo structure

```
├── rtl/
│   ├── single_cycle/    # Single-cycle RV32I core
│   ├── multi_cycle/     # Multi-cycle RV32I core
│   ├── pipelined/       # 5-stage pipelined RV32I core
│   └── common/          # Shared modules
├── verif/
└── sw/                  # Test programs
```

## Links and resources

- [The RISC-V Instruction Set Manual](https://docs.riscv.org/reference/isa/_attachments/riscv-unprivileged.pdf)
- [SystemVerilog Guide by Zachary Yedidia](https://zyedidia.github.io/notes/sv_guide.pdf)