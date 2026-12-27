# ISA Implementation Status

The architecture defines 3 user-visible state elements:
- **PC** — the 32-bit program counter;
- **RegFile** — the general-purpose register file with 32 registers (`x0`–`x31`), each 32 bits wide (`x0` is hardwired to `0`); and
- **Memory (`IMEM` / `DMEM`)** — the processor instruction and data memories. Addresses are 32 bits and [byte-addressable](https://en.wikipedia.org/wiki/Byte_addressing).

## Table of Contents
- [R-type Instructions](#r-type-instructions)
- [I-type Instructions](#i-type-instructions)
  - [Data Transfer (Loads)](#data-transfer-loads)
- [S-type Instructions](#s-type-instructions)
  - [Data Transfer (Stores)](#data-transfer-stores)
- [B-type Instructions](#b-type-instructions)
  - [Branch Instructions](#branch-instructions)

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

#### Data Transfer (Loads)

| opcode | funct3 | instruction | description | supported |
| :--- | :---: | :---: | :--- | :---: |
| `000 0011` | `010` | `lw` | Load 32-bit word from memory into `rd` | ✅ |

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

#### Data Transfer (Stores)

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

#### Branch Instructions

| opcode | funct3 | instruction | description | supported |
| :--- | :---: | :---: | :--- | :---: |
| `110 0011` | `000` | `beq` | Branch if `Reg[rs1] == Reg[rs2]` | ✅ |

If the branch condition is met, the next program counter is:

$$\text{PCTarget} = \text{PC} + \text{SignExt}(imm)$$