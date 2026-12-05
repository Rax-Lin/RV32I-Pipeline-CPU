.option norvc
.section .text.start
.globl _start
_start:
    # U-type and PC-relative instructions
    lui t0, 0x12345
    li t1, 0x12345000
    bne t0, t1, fail
    auipc t0, 0
    auipc t1, 0
    addi t0, t0, 4
    bne t0, t1, fail

    # I-type arithmetic, logical and shifts
    li t0, -8
    addi t1, t0, 11
    li t2, 3
    bne t1, t2, fail
    slti t1, t0, -7
    li t2, 1
    bne t1, t2, fail
    sltiu t1, t0, -1
    bne t1, t2, fail
    xori t1, t0, -1
    li t2, 7
    bne t1, t2, fail
    ori t1, t0, 3
    li t2, -5
    bne t1, t2, fail
    andi t1, t0, 3
    beq t1, t2, fail
    bne t1, x0, fail
    slli t1, t2, 3
    li t3, -40
    bne t1, t3, fail
    srli t1, t0, 2
    li t3, 0x3ffffffe
    bne t1, t3, fail
    srai t1, t0, 2
    li t3, -2
    bne t1, t3, fail

    # R-type arithmetic, comparisons, logical operations and shifts
    li t0, -8
    li t1, 3
    add t2, t0, t1
    li t3, -5
    bne t2, t3, fail
    sub t2, t1, t0
    li t3, 11
    bne t2, t3, fail
    sll t2, t1, t1
    li t3, 24
    bne t2, t3, fail
    slt t2, t0, t1
    li t3, 1
    bne t2, t3, fail
    sltu t2, t1, t0
    bne t2, t3, fail
    xor t2, t0, t1
    li t3, -5
    bne t2, t3, fail
    srl t2, t0, t1
    li t3, 0x1fffffff
    bne t2, t3, fail
    sra t2, t0, t1
    li t3, -1
    bne t2, t3, fail
    or t2, t0, t1
    li t3, -5
    bne t2, t3, fail
    and t2, t0, t1
    li t3, 0
    bne t2, t3, fail

    # All six branch conditions
    beq t0, t1, fail
    bne t0, t1, 1f
    j fail
1:  blt t0, t1, 2f
    j fail
2:  bge t1, t0, 3f
    j fail
3:  bltu t1, t0, 4f
    j fail
4:  bgeu t0, t1, 5f
    j fail
5:  blt t1, t0, fail
    bge t0, t1, fail
    bltu t0, t1, fail
    bgeu t1, t0, fail

    # Loads and stores of every RV32I width
    li t0, 0x300
    li t1, 0x80ff7f81
    sw t1, 0(t0)
    lw t2, 0(t0)
    bne t1, t2, fail
    lb t2, 0(t0)
    li t3, -127
    bne t2, t3, fail
    lbu t2, 0(t0)
    li t3, 129
    bne t2, t3, fail
    lh t2, 2(t0)
    li t3, -32513
    bne t2, t3, fail
    lhu t2, 2(t0)
    li t3, 0x80ff
    bne t2, t3, fail
    li t1, 0x80
    sb t1, 4(t0)
    lb t2, 4(t0)
    li t3, -128
    bne t2, t3, fail
    li t1, 0x8123
    sh t1, 6(t0)
    lhu t2, 6(t0)
    bne t1, t2, fail

    # Jump targets and link addresses
    jal ra, jal_target
jal_return:
    j fail
jal_target:
    la t0, jal_return
    bne ra, t0, fail
    la t0, jalr_target
    addi t0, t0, 1
    jalr ra, 0(t0)
jalr_return:
    j fail
jalr_target:
    la t0, jalr_return
    bne ra, t0, fail

    fence rw, rw
    li a0, 0
    j done
fail:
    li a0, 1
done:
    li t0, 0x200
    sw a0, 0(t0)
hang:
    j hang
