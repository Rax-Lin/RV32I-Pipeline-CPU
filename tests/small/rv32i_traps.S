.option norvc
.section .text.start
.globl _start
_start:
    addi x1, x0, 5
    sw x1, 0(x0)
    ecall
    addi x2, x0, 7
    ebreak
    fence rw, rw
    addi x3, x0, 9
    .word 0xffffffff
    addi x4, x0, 11
    .word 0x0020006f   # JAL x0, +2: instruction misalignment
    addi x5, x0, 13
    .word 0x00008163   # BEQ x1, x0, +2: not taken, no trap
    .word 0x00000163   # BEQ x0, x0, +2: taken and misaligned
    addi x6, x0, 15
    lw x7, 1(x0)
    addi x8, x0, 17
    sw x1, 1(x0)
    addi x9, x0, 19
    lui x10, 0x10
    lw x11, 0(x10)
    addi x12, x0, 21
    sw x1, 0(x10)
    addi x13, x0, 23
    jalr x0, 2(x0)     # Bit 0 is cleared; bit 1 still misaligns.
    addi x14, x0, 25
    lui x15, 0x1
    jalr x0, 0(x15)    # Fetch outside the 4 KiB instruction ROM.
