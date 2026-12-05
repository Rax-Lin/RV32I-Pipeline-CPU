	.file	"random_250.c"
	.option nopic
	.attribute arch, "rv32i2p1_m2p0"
	.attribute unaligned_access, 0
	.attribute stack_align, 16
	.text
	.align	2
	.type	run_workload, @function
run_workload:
	addi	sp,sp,-400
	li	a5,1024
	sw	a5,12(sp)
	lw	a5,12(sp)
	addi	a4,sp,144
	li	a3,324509696
	addi	a1,sp,272
	mv	a0,a4
	addi	a3,a3,-1057
.L2:
	slli	a2,a3,13
	xor	a2,a2,a3
	srli	a3,a2,17
	xor	a2,a2,a3
	slli	a3,a2,5
	xor	a3,a2,a3
	sw	a3,0(a0)
	addi	a0,a0,4
	bne	a1,a0,.L2
	li	a3,0
	li	a2,128
.L3:
	add	a6,a4,a3
	lw	a6,0(a6)
	add	a0,a1,a3
	addi	a3,a3,4
	sw	a6,0(a0)
	bne	a3,a2,.L3
	addi	a0,sp,276
	li	a2,1
	li	t3,32
.L7:
	lw	a7,0(a0)
	mv	a6,a0
	mv	a3,a2
.L4:
	lw	t1,-4(a6)
	bgeu	a7,t1,.L5
	sw	t1,0(a6)
	addi	a3,a3,-1
	addi	a6,a6,-4
	bne	a3,zero,.L4
.L5:
	slli	a3,a3,2
	add	a3,a1,a3
	sw	a7,0(a3)
	addi	a2,a2,1
	addi	a0,a0,4
	bne	a2,t3,.L7
	li	a3,610840576
	addi	a3,a3,-800
	li	a0,0
	addi	a6,sp,48
	li	a7,48
.L8:
	slli	a2,a3,13
	xor	a2,a2,a3
	srli	a3,a2,17
	xor	a2,a2,a3
	slli	a3,a2,5
	xor	a3,a2,a3
	srli	t1,a3,16
	add	a2,a6,a0
	sb	t1,0(a2)
	addi	a0,a0,1
	bne	a0,a7,.L8
	addi	a7,sp,96
	li	a3,-559038464
	mv	a0,a7
	addi	a3,a3,-273
.L9:
	slli	a2,a3,13
	xor	a2,a2,a3
	srli	a3,a2,17
	xor	a2,a2,a3
	slli	a3,a2,5
	xor	a3,a2,a3
	srli	a2,a3,8
	sh	a2,0(a0)
	addi	a0,a0,2
	bne	a4,a0,.L9
	addi	a2,sp,16
	mv	a3,a2
.L10:
	sw	zero,0(a3)
	addi	a3,a3,4
	bne	a6,a3,.L10
	mv	a0,a4
.L11:
	lw	a3,0(a0)
	addi	a0,a0,4
	srli	a3,a3,29
	slli	a3,a3,2
	add	a3,a2,a3
	lw	t1,0(a3)
	addi	t1,t1,1
	sw	t1,0(a3)
	bne	a1,a0,.L11
	mv	a3,a4
	li	a0,0
.L12:
	lw	t1,0(a3)
	addi	a3,a3,4
	add	a0,a0,t1
	bne	a1,a3,.L12
	sw	a0,0(a5)
	mv	t4,a4
	li	t3,0
	li	a0,0
	li	t0,31
	li	t6,32
.L13:
	remu	a3,a0,t0
	lw	t1,0(t4)
	addi	a0,a0,1
	addi	t4,t4,4
	addi	a3,a3,1
	sll	t5,t1,a3
	neg	a3,a3
	srl	t1,t1,a3
	or	a3,t5,t1
	xor	t3,t3,a3
	bne	a0,t6,.L13
	sw	t3,4(a5)
	mv	t1,a4
	li	a3,3
	li	a0,0
	li	t4,35
.L14:
	lw	t3,0(t1)
	addi	t1,t1,4
	mul	t3,a3,t3
	addi	a3,a3,1
	add	a0,a0,t3
	bne	a3,t4,.L14
	lw	a3,272(sp)
	sw	a0,8(a5)
	lw	a0,396(sp)
	mv	t3,a1
	li	t1,1
	xor	a3,a3,a0
	li	t4,32
.L15:
	lw	a0,4(t3)
	lw	t5,0(t3)
	addi	t3,t3,4
	sub	a0,a0,t5
	xor	a0,a0,t1
	addi	t1,t1,1
	add	a3,a3,a0
	bne	t1,t4,.L15
	sw	a3,12(a5)
	li	a0,0
	mv	a3,a4
	li	t3,-2147483648
.L17:
	lw	t1,0(a3)
	addi	a3,a3,4
	sgtu	t1,t1,t3
	add	a0,a0,t1
	bne	a1,a3,.L17
	sw	a0,16(a5)
	li	a3,0
	li	a0,0
	li	t3,8
.L18:
	lw	t1,0(a2)
	addi	a3,a3,1
	addi	a2,a2,4
	mul	t1,a3,t1
	add	a0,a0,t1
	bne	a3,t3,.L18
	sw	a0,20(a5)
	li	a2,0
	li	a3,0
	li	t1,48
.L19:
	add	a0,a6,a3
	lb	a0,0(a0)
	addi	a3,a3,1
	mul	a0,a3,a0
	add	a2,a2,a0
	bne	a3,t1,.L19
	sw	a2,24(a5)
	li	a0,0
	li	a3,0
	li	t1,24
.L20:
	lh	a2,0(a7)
	addi	a3,a3,1
	neg	t3,a3
	sll	a6,a2,a3
	srl	a2,a2,t3
	or	a2,a6,a2
	xor	a0,a0,a2
	addi	a7,a7,2
	bne	a3,t1,.L20
	lw	a7,148(sp)
	sw	a0,28(a5)
	lw	a0,144(sp)
	ori	a3,a7,1
	ori	a6,a0,1
.L21:
	remu	a2,a6,a3
	mv	a6,a3
	bne	a2,zero,.L32
	li	t0,-2147483648
	sw	a3,32(a5)
	mv	t6,a4
	li	t5,0
	addi	t0,t0,-1
	addi	t1,sp,144
	li	t2,32
.L23:
	mv	t4,a2
	addi	a2,a2,1
	andi	a6,a2,31
	slli	a6,a6,2
	add	a6,a6,t1
	lbu	t3,0(a6)
	lw	a3,0(t6)
	andi	a6,t4,1
	addi	t3,t3,1
	and	a3,a3,t0
	beq	a6,zero,.L22
	neg	a3,a3
.L22:
	rem	t4,a3,t3
	addi	t6,t6,4
	div	a3,a3,t3
	srli	a6,t4,25
	slli	t4,t4,7
	or	a6,a6,t4
	xor	a3,a6,a3
	add	t5,t5,a3
	bne	a2,t2,.L23
	sw	t5,36(a5)
	mv	t4,a4
	li	t3,0
	li	a6,0
	li	t0,29
	li	t6,32
.L24:
	addi	a3,a6,3
	andi	a3,a3,31
	slli	a3,a3,2
	add	a3,t1,a3
	lw	a2,0(t4)
	lw	a3,0(a3)
	addi	t4,t4,4
	mul	a3,a3,a2
	remu	a2,a6,t0
	addi	a6,a6,1
	addi	a2,a2,1
	sll	t5,a3,a2
	neg	a2,a2
	srl	a3,a3,a2
	or	a3,t5,a3
	xor	t3,t3,a3
	bne	a6,t6,.L24
	lw	t5,164(sp)
	lw	t4,172(sp)
	lw	a2,152(sp)
	mul	a6,a0,t5
	lw	t1,156(sp)
	lw	t0,160(sp)
	lw	t6,168(sp)
	sw	t3,40(a5)
	mul	a3,a7,t4
	add	a6,a6,a3
	srli	a3,a6,29
	slli	a6,a6,3
	mul	t3,t1,t6
	or	a3,a3,a6
	mul	a6,a2,t0
	mul	a7,a7,t6
	add	a6,a6,t3
	srli	t3,a6,23
	slli	a6,a6,9
	or	a6,t3,a6
	xor	a3,a3,a6
	li	a6,0
	mul	a0,a0,t0
	mul	a2,a2,t5
	add	a0,a0,a7
	xor	a3,a3,a0
	li	a7,25
	mul	t1,t1,t4
	add	a2,a2,t1
	srli	a0,a2,15
	slli	a2,a2,17
	or	a2,a0,a2
	xor	a3,a3,a2
	sw	a3,44(a5)
	li	a0,0
	li	a3,0
	li	a2,1
.L25:
	mv	t1,a2
	add	a2,a2,a6
	add	a6,a2,a3
	addi	a3,a3,1
	xor	a0,a0,a6
	mv	a6,t1
	bne	a3,a7,.L25
	sw	a0,48(a5)
	mv	a7,a4
	li	a6,0
	li	a0,0
	li	t1,32
.L28:
	lw	a2,0(a7)
	li	a3,0
.L26:
	bne	a2,zero,.L27
	addi	a0,a0,1
	mul	a3,a0,a3
	addi	a7,a7,4
	add	a6,a6,a3
	bne	a0,t1,.L28
	sw	a6,52(a5)
	li	a6,-306675712
	li	a3,-1
	addi	a6,a6,800
.L30:
	lw	t1,0(a4)
	mv	a7,a0
.L29:
	xor	a2,a3,t1
	andi	a2,a2,1
	neg	a2,a2
	and	a2,a2,a6
	srli	a3,a3,1
	addi	a7,a7,-1
	xor	a3,a2,a3
	srli	t1,t1,1
	bne	a7,zero,.L29
	addi	a4,a4,4
	bne	a1,a4,.L30
	lw	a4,336(sp)
	not	a3,a3
	sw	a3,56(a5)
	sw	a4,60(a5)
	li	a4,73244672
	addi	a4,a4,-197
	li	a0,-1640529920
	li	a3,1245155328
	addi	a0,a0,-1607
	mv	a1,a4
	addi	a3,a3,747
.L31:
	srli	a2,a0,27
	slli	a0,a0,5
	or	a0,a0,a2
	lw	a2,0(a5)
	addi	a5,a5,4
	xor	a2,a2,a0
	add	a0,a2,a4
	add	a4,a4,a1
	bne	a4,a3,.L31
	addi	sp,sp,400
	jr	ra
.L32:
	mv	a3,a2
	j	.L21
.L27:
	addi	t3,a2,-1
	and	a2,a2,t3
	addi	a3,a3,1
	j	.L26
	.size	run_workload, .-run_workload
	.section	.text.startup,"ax",@progbits
	.align	2
	.globl	main
	.type	main, @function
main:
	tail	run_workload
	.size	main, .-main
	.ident	"GCC: () 14.2.0"
	.section	.note.GNU-stack,"",@progbits
