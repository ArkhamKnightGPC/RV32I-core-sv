.section .text
.global _start

_start:
    # 1. Immediate & R-type ALU ops
    addi x1, x0, 5        # x1 = 5
    addi x2, x0, 12       # x2 = 12
    add  x3, x1, x2       # x3 = 17
    sub  x4, x2, x1       # x4 = 7
    slt  x5, x1, x2       # x5 = 1  (5 < 12)
    slt  x6, x2, x1       # x6 = 0  (12 < 5 is false)
    or   x7, x1, x2       # x7 = 13 (0101 | 1100 = 1101)
    and  x8, x1, x2       # x8 = 4  (0101 & 1100 = 0100)

    # 2. Store & Load (DMEM at address 0x100)
    addi x9,  x0, 0x100   # x9 = base address 0x100
    sw   x3,  0(x9)       # DMEM[0x100] = 17
    lw   x10, 0(x9)       # x10 = 17

    # 3. Branch (taken)
    beq  x3, x10, pass    # 17 == 17 -> jump to pass
    addi x11, x0, 0x100  # skipped if beq works

pass:
    addi x12, x0, 1       # x12 = 1 (success marker)

done:
    beq  x0, x0, done     # infinite loop so PC stays parked
