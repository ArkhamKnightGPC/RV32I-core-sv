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
├── spike/               # Spike submodule
└── sw/                  # RISC-V assembly programs used in the cocotb testbenches
```

## Verification

Verification is handled using [cocotb](https://www.cocotb.org/) testbenches located under `cocotb_verif/`, which require a simulator such as [Icarus Verilog](https://steveicarus.github.io/iverilog/) or [Verilator](https://verilator.org/).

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

To provide *.elf* files for Spike, each *.s* program under `sw/` needs to be compiled before running the testbench. To do this, we use the [xPack GNU RISC-V Embedded GCC](https://xpack-dev-tools.github.io/riscv-none-elf-gcc-xpack/) package, a prebuilt version of the RISC-V toolchain to cross-compile C programs. To install, run

```
xpm install @xpack-dev-tools/riscv-none-elf-gcc@15.2.0-1.1 --verbose --global
```

It is important to add the install directory to *PATH* in your system's *.bashrc* file as well.

```
cd sw/
./build.sh
```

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

## Links and resources

- [The RISC-V Instruction Set Manual](https://docs.riscv.org/reference/isa/_attachments/riscv-unprivileged.pdf)
- [SystemVerilog Guide by Zachary Yedidia](https://zyedidia.github.io/notes/sv_guide.pdf)