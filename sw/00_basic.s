.section .text
.global _start

_start:
    addi x2, x0, 5      # x2 = x0 + 5 = 5 (Initialize register x2)
    addi x3, x0, 12     # x3 = x0 + 12 = 12 (Initialize register x3)
    addi x7, x0, 3      # x7 = x0 + 3 = 3 (Initialize register x7)
    and  x5, x2, x3     # x5 = x2 & x3 = 5 & 12 = 4 (Bitwise AND)
    or   x6, x2, x3     # x6 = x2 | x3 = 5 | 12 = 13 (Bitwise OR)
    slt  x4, x6, x7     # x4 = (x6 < x7) ? 1 : 0 = (13 < 3) ? 1 : 0 = 0 (Set Less Than)
    beq  x4, x0, around # If x4 == x0 (0 == 0), branch to 'around' (Offset = +8 bytes)
    addi x5, x0, 0      # x5 = 0 (Bypassed by branch)

around:
    slt  x4, x7, x6     # x4 = (x7 < x6) ? 1 : 0 = (3 < 13) ? 1 : 0 = 1 (Set Less Than)
    add  x7, x4, x5     # x7 = x4 + x5 = 1 + 4 = 5 (Add registers)
    sub  x7, x7, x2     # x7 = x7 - x2 = 5 - 5 = 0 (Subtract registers)
    lui  x10, 0x80000   # x10 = 0x80000000 (RAM base address must be above Spike's boot ROM)
    sw   x7, 84(x10)    # mem[0x80000054] = x7 = 0 (Store Word)
    lw   x2, 84(x10)    # x2 = mem[0x80000054] = 0 (Load Word)
    beq  x2, x7, end    # If x2 == x7 (0 == 0), branch to 'end' (Offset = +8 bytes)
    addi x5, x0, 1      # x5 = 1 (Bypassed by branch)

end:
    addi x2, x0, 7      # x2 = 7
    sw   x2, 84(x10)    # mem[0x80000054] = x2 = 7 (Store Word indicating success)
