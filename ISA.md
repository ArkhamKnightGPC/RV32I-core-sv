# ISA Implementation Status

REFERENCE: [RISC-V Instruction Set Core Instruction Formats](https://www.cs.sfu.ca/~ashriram/Courses/CS295/assets/notebooks/RISCV/RISCV_CARD.pdf)

The architecture defines 3 user-visible state elements:
- the 32-bit program counter **PC**;
- the general-purpose register file **RegFile** with 32 registers (`x0`–`x31`), each 32 bits wide (`x0` is hardwired to `0`); and
- the processor instruction and data memories **`IMEM` / `DMEM`**. Addresses are 32 bits and [byte-addressable](https://en.wikipedia.org/wiki/Byte_addressing).

The control unit's decoder tables are shown below.

**Main Decoder Truth Table**

| Instruction | `opcode` | `RegFile_write_enable3` | `ImmSrc` | `ALUSrc` | `DMEM_write_enable` | `ResultSrc` | `PCSrc` | `ALUOp` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `lw` | `000 0011` | `1` | `00` | `1` | `0` | `01` | `0` | `00` |
| `addi` | `001 0011` | `1` | `00` | `1` | `0` | `00` | `0` | `00` |
| `sw` | `010 0011` | `0` | `01` | `1` | `1` | `xx` | `0` | `00` |
| `R-type` | `011 0011` | `1` | `xx` | `0` | `0` | `00` | `0` | `10` |
| `beq` | `110 0011` | `0` | `10` | `0` | `0` | `xx` | `1` | `01` |
| `jal` | `110 1111` | `1` | `11` | `1` | `0` | `10` | `1` | `00` |

**ALU Decoder Truth Table**

| `ALUOp` | `funct3` | `{opcode[5], funct7[5]}` | `ALUControl` | Instruction |
| :---: | :---: | :---: | :---: | :--- |
| `00` | `x` | `x` | `000` (add) | `lw`, `sw`, `addi` |
| `01` | `x` | `x` | `001` (subtract) | `beq` |
| `10` | `000` | `00`, `01`, `10` | `000` (add) | `add` |
| `10` | `000` | `11` | `001` (subtract) | `sub` |
| `10` | `010` | `x` | `101` (set less than) | `slt` |
| `10` | `110` | `x` | `011` (or) | `or` |
| `10` | `111` | `x` | `010` (and) | `and` |

## Table of Contents
- [R-type Instructions](#r-type-instructions)
- [I-type Instructions](#i-type-instructions)
- [S-type Instructions](#s-type-instructions)
- [B-type Instructions](#b-type-instructions)
- [J-type Instructions](#j-type-instructions)

---

### R-type Instructions

Syntax:
- **funct7** = `I[31:25]`
- **rs2** = `I[24:20]`
- **rs1** = `I[19:15]`
- **funct3** = `I[14:12]`
- **rd** = `I[11:7]`
- **opcode** = `I[6:0]`

| opcode | funct3 | funct7 | instruction | description | supported |
| :--- | :---: | :---: | :---: | :--- | :---: |
| `011 0011` | `000` | `000 0000` | `add` | `rd = rs1 + rs2` | ✅ |
| `011 0011` | `000` | `010 0000` | `sub` | `rd = rs1 - rs2` | ✅ |
| `011 0011` | `001` | `000 0000` | `sll` | `rd = rs1 << rs2[4:0]` | ⏳ |
| `011 0011` | `010` | `000 0000` | `slt` | `rd = (rs1 < rs2) ? 1 : 0` (signed) | ✅ |
| `011 0011` | `011` | `000 0000` | `sltu` | `rd = (rs1 < rs2) ? 1 : 0` (unsigned) | ⏳ |
| `011 0011` | `100` | `000 0000` | `xor` | `rd = rs1 ^ rs2` | ⏳ |
| `011 0011` | `101` | `000 0000` | `srl` | `rd = rs1 >> rs2[4:0]` (logical) | ⏳ |
| `011 0011` | `101` | `010 0000` | `sra` | `rd = rs1 >>> rs2[4:0]` (arithmetic) | ⏳ |
| `011 0011` | `110` | `000 0000` | `or` | `rd = rs1 \| rs2` | ✅ |
| `011 0011` | `111` | `000 0000` | `and` | `rd = rs1 & rs2` | ✅ |

---

### I-type Instructions

Syntax:
- **imm[11:0]** = `I[31:20]`
- **rs1** = `I[19:15]`
- **funct3** = `I[14:12]`
- **rd** = `I[11:7]`
- **opcode** = `I[6:0]`

| opcode | funct3 | instruction | description | supported |
| :--- | :---: | :---: | :--- | :---: |
| `000 0011` | `010` | `lw` | Load 32-bit word from memory into `rd` | ✅ |
| `001 0011` | `000` | `addi`| `rd = rs + imm` | ✅ |
| `001 0011` | `111` | `andi` | `rd = rs & imm` | ✅ |
| `001 0011` | `110` | `ori` | `rd = rs | imm` |
| `001 0011` | `010` | `slti` | `rd = (rs < imm) ? 1 : 0` (signed) | ✅ |

For load instructions, the processor calculates the *effective address* as:

$$\text{Effective Address} = \text{Reg}[rs1] + \text{SignExt}(imm)$$

Write-back occurs at destination register **rd**.

---

### S-type Instructions

Syntax:
- **imm[11:5]** = `I[31:25]`
- **rs2** = `I[24:20]`
- **rs1** = `I[19:15]`
- **funct3** = `I[14:12]`
- **imm[4:0]** = `I[11:7]`
- **opcode** = `I[6:0]`

| opcode | funct3 | instruction | description | supported |
| :--- | :---: | :---: | :--- | :---: |
| `010 0011` | `010` | `sw` | Store 32-bit word from `rs2` into memory | ✅ |

For store instructions, the effective address is calculated the same way:

$$\text{Effective Address} = \text{Reg}[rs1] + \text{SignExt}(imm)$$

---

### B-type Instructions

Syntax:
- **imm[12\|10:5]** = `I[31:25]`
- **rs2** = `I[24:20]`
- **rs1** = `I[19:15]`
- **funct3** = `I[14:12]`
- **imm[4:1\|11]** = `I[11:7]`
- **opcode** = `I[6:0]`

| opcode | funct3 | instruction | description | supported |
| :--- | :---: | :---: | :--- | :---: |
| `110 0011` | `000` | `beq` | Branch if `Reg[rs1] == Reg[rs2]` | ✅ |

If the branch condition is met, the next program counter is:

$$\text{PCTarget} = \text{PC} + \text{SignExt}(imm)$$

### J-type Instructions

Syntax:
- **imm[20\|10:1\|11\|19:12]** = `I[31:12]`
- **rd** = `I[11:7]`
- **opcode** = `I[6:0]`

| opcode | instruction | description | supported |
| :--- | :---: | :--- | :---: |
| `110 1111` | `jal` | `rd = PC + 4`; `PC = PC + imm` | ✅ |
