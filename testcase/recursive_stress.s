	.file	"recursive_stress.c"
	.option nopic
	.attribute arch, "rv32i2p1_m2p0"
	.attribute unaligned_access, 0
	.attribute stack_align, 16
	.text
	.align	2
	.type	merge_sort_recursive, @function
merge_sort_recursive:
	addi	sp,sp,-48
	sw	s4,24(sp)
	mv	s4,a3
	lw	a3,0(a5)
	sw	s1,36(sp)
	sw	s2,32(sp)
	sw	s3,28(sp)
	sw	ra,44(sp)
	sw	s0,40(sp)
	mv	s2,a0
	mv	s3,a1
	mv	s1,a2
	bgeu	a3,a4,.L2
	sw	a4,0(a5)
.L2:
	sub	s0,s4,s1
	li	a3,1
	bleu	s0,a3,.L1
	srli	s0,s0,1
	add	s0,s0,s1
	add	a4,a4,a3
	mv	a2,s1
	mv	a3,s0
	mv	a1,s3
	mv	a0,s2
	sw	a5,12(sp)
	sw	a4,8(sp)
	call	merge_sort_recursive
	lw	a4,8(sp)
	lw	a5,12(sp)
	mv	a3,s4
	mv	a2,s0
	mv	a1,s3
	mv	a0,s2
	call	merge_sort_recursive
	mv	a2,s1
	mv	a4,s0
	mv	a3,s1
.L4:
	slli	a5,a2,2
	bleu	s0,a3,.L7
	bgtu	s4,a4,.L8
.L7:
	add	a5,s3,a5
	mv	a1,a3
	j	.L9
.L8:
	slli	a1,a3,2
	add	a1,s2,a1
	lw	a0,0(a1)
	slli	a1,a4,2
	add	a1,s2,a1
	lw	a1,0(a1)
	bgtu	a0,a1,.L5
	addi	a3,a3,1
	mv	a1,a0
.L6:
	add	a5,s3,a5
	sw	a1,0(a5)
	addi	a2,a2,1
	j	.L4
.L5:
	addi	a4,a4,1
	j	.L6
.L10:
	slli	a0,a1,2
	add	a0,s2,a0
	lw	a0,0(a0)
	addi	a1,a1,1
	addi	a5,a5,4
	sw	a0,-4(a5)
.L9:
	bgtu	s0,a1,.L10
	li	a5,0
	bltu	s0,a3,.L12
	sub	a5,s0,a3
.L12:
	add	a5,a5,a2
	slli	a5,a5,2
	add	a5,s3,a5
.L13:
	bgtu	s4,a4,.L14
.L15:
	bgtu	s4,s1,.L16
.L1:
	lw	ra,44(sp)
	lw	s0,40(sp)
	lw	s1,36(sp)
	lw	s2,32(sp)
	lw	s3,28(sp)
	lw	s4,24(sp)
	addi	sp,sp,48
	jr	ra
.L14:
	slli	a3,a4,2
	add	a3,s2,a3
	lw	a3,0(a3)
	addi	a4,a4,1
	addi	a5,a5,4
	sw	a3,-4(a5)
	j	.L13
.L16:
	slli	a5,s1,2
	add	a4,s3,a5
	lw	a4,0(a4)
	add	a5,s2,a5
	addi	s1,s1,1
	sw	a4,0(a5)
	j	.L15
	.size	merge_sort_recursive, .-merge_sort_recursive
	.align	2
	.type	binary_search_recursive, @function
binary_search_recursive:
	bge	a2,a3,.L23
	sub	a5,a3,a2
	srai	a5,a5,1
	add	a5,a5,a2
	slli	a6,a5,2
	add	a4,a0,a6
	lw	a4,0(a4)
	beq	a4,a1,.L25
	addi	sp,sp,-16
	sw	ra,12(sp)
	bleu	a4,a1,.L22
	mv	a3,a5
.L28:
	call	binary_search_recursive
	lw	ra,12(sp)
	addi	sp,sp,16
	jr	ra
.L22:
	addi	a2,a5,1
	j	.L28
.L23:
	li	a5,-1
.L25:
	mv	a0,a5
	ret
	.size	binary_search_recursive, .-binary_search_recursive
	.align	2
	.type	walk_tree_recursive, @function
walk_tree_recursive:
	addi	sp,sp,-48
	sw	s3,28(sp)
	sw	ra,44(sp)
	sw	s0,40(sp)
	sw	s1,36(sp)
	sw	s2,32(sp)
	sw	s4,24(sp)
	li	a5,126
	mv	s3,a2
	bleu	a1,a5,.L30
	li	a0,1779032064
	addi	a0,a0,1639
	xor	a0,a2,a0
.L29:
	lw	ra,44(sp)
	lw	s0,40(sp)
	lw	s1,36(sp)
	lw	s2,32(sp)
	lw	s3,28(sp)
	lw	s4,24(sp)
	addi	sp,sp,48
	jr	ra
.L30:
	slli	s4,a1,1
	addi	a2,a2,1
	mv	s1,a1
	addi	a1,s4,1
	mv	s2,a0
	sw	a2,12(sp)
	call	walk_tree_recursive
	lw	a2,12(sp)
	mv	s0,a0
	addi	a1,s4,2
	mv	a0,s2
	slli	s1,s1,2
	call	walk_tree_recursive
	add	s2,s2,s1
	lw	a5,0(s2)
	xor	a4,s0,a5
	srli	a5,a4,27
	slli	a4,a4,5
	or	a5,a5,a4
	srli	a4,a0,21
	slli	a0,a0,11
	or	a4,a4,a0
	add	a2,a4,s3
	add	a0,a5,a2
	j	.L29
	.size	walk_tree_recursive, .-walk_tree_recursive
	.align	2
	.type	fibonacci_recursive, @function
fibonacci_recursive:
	addi	sp,sp,-32
	sw	s1,20(sp)
	sw	ra,28(sp)
	sw	s0,24(sp)
	sw	s2,16(sp)
	sw	s3,12(sp)
	li	a5,1
	mv	s1,a0
	bleu	a0,a5,.L33
	slli	s2,a0,2
	add	s2,a1,s2
	lw	a0,0(s2)
	li	a5,-1
	mv	s3,a1
	bne	a0,a5,.L33
	add	a0,s1,a5
	call	fibonacci_recursive
	mv	s0,a0
	mv	a1,s3
	addi	a0,s1,-2
	call	fibonacci_recursive
	add	a0,s0,a0
	sw	a0,0(s2)
.L33:
	lw	ra,28(sp)
	lw	s0,24(sp)
	lw	s1,20(sp)
	lw	s2,16(sp)
	lw	s3,12(sp)
	addi	sp,sp,32
	jr	ra
	.size	fibonacci_recursive, .-fibonacci_recursive
	.align	2
	.type	gcd_recursive, @function
gcd_recursive:
	beq	a1,zero,.L43
	mv	a5,a1
	remu	a1,a0,a1
	addi	sp,sp,-16
	mv	a0,a5
	sw	ra,12(sp)
	call	gcd_recursive
	lw	ra,12(sp)
	addi	sp,sp,16
	jr	ra
.L43:
	ret
	.size	gcd_recursive, .-gcd_recursive
	.align	2
	.type	run_workload, @function
run_workload:
	addi	sp,sp,-2032
	sw	s0,2024(sp)
	sw	s2,2016(sp)
	sw	ra,2028(sp)
	sw	s1,2020(sp)
	sw	s3,2012(sp)
	sw	s4,2008(sp)
	li	a4,1536
	addi	sp,sp,-960
	sw	a4,16(sp)
	lw	s0,16(sp)
	li	a5,1923817472
	sw	zero,12(sp)
	li	a3,0
	addi	a5,a5,-1587
	addi	a2,sp,656
	addi	s2,sp,1424
	li	a1,768
.L47:
	slli	a4,a5,13
	xor	a4,a4,a5
	srli	a5,a4,17
	xor	a4,a4,a5
	slli	a5,a4,5
	xor	a5,a4,a5
	add	a4,a2,a3
	sw	a5,0(a4)
	add	a4,s2,a3
	sw	a5,0(a4)
	addi	a3,a3,4
	bne	a3,a1,.L47
	addi	a4,sp,148
	addi	a2,sp,656
.L48:
	slli	a3,a5,13
	xor	a3,a3,a5
	srli	a5,a3,17
	xor	a3,a3,a5
	slli	a5,a3,5
	xor	a5,a3,a5
	sw	a5,0(a4)
	addi	a4,a4,4
	bne	a2,a4,.L48
	addi	a5,sp,20
	addi	a4,sp,148
	li	a3,-1
.L49:
	sw	a3,0(a5)
	addi	a5,a5,4
	bne	a4,a5,.L49
	addi	s1,sp,656
	mv	a5,s1
	li	a4,0
.L50:
	lw	a3,0(a5)
	addi	a5,a5,4
	add	a4,a4,a3
	bne	s2,a5,.L50
	sw	a4,0(s0)
	mv	a1,s1
	li	a2,0
	li	a3,0
	li	a7,192
	addi	a4,sp,656
.L54:
	addi	a3,a3,1
	mv	a5,a3
.L51:
	bne	a5,a7,.L53
	addi	a1,a1,4
	bne	a3,a5,.L54
	li	a5,4096
	addi	a5,a5,-1904
	add	s3,sp,a5
	sw	a2,4(s0)
	addi	a5,sp,12
	li	a4,1
	li	a2,0
	mv	a1,s3
	mv	a0,s2
	call	merge_sort_recursive
	mv	a2,s2
	mv	a5,s2
	li	a4,0
.L55:
	lw	a3,0(a5)
	addi	a5,a5,4
	add	a4,a4,a3
	bne	s3,a5,.L55
	li	a5,826368000
	li	a3,4096
	sw	a4,8(s0)
	addi	a5,a5,-1754
	li	a4,17
	addi	a3,a3,-815
.L56:
	srli	a1,a5,25
	slli	a5,a5,7
	or	a5,a5,a1
	lw	a1,0(a2)
	addi	a2,a2,4
	xor	a5,a5,a1
	add	a5,a5,a4
	addi	a4,a4,17
	bne	a4,a3,.L56
	lw	s3,1808(sp)
	sw	a5,12(s0)
	li	a3,192
	li	a2,0
	mv	a1,s3
	mv	a0,s2
	call	binary_search_recursive
	li	a3,192
	sw	a0,16(s0)
	li	a2,0
	li	a1,-1
	mv	a0,s2
	call	binary_search_recursive
	li	s4,4096
	addi	a5,s4,-1136
	add	a5,a5,sp
	sub	s4,a5,s4
	lw	a5,1148(s4)
	sw	a0,20(s0)
	li	a2,0
	sw	a5,24(s0)
	li	a1,0
	addi	a0,sp,148
	call	walk_tree_recursive
	sw	a0,28(s0)
	addi	a1,sp,20
	li	a0,30
	call	fibonacci_recursive
	lw	a1,1796(s4)
	lw	s2,1792(s4)
	sw	a0,32(s0)
	ori	a1,a1,1
	ori	a0,s2,1
	call	gcd_recursive
	lw	a4,1800(s4)
	li	a2,-1515872256
	sw	a0,36(s0)
	li	a5,0
	li	a7,0
	li	a0,72
	addi	a2,a2,1445
	li	a1,4096
.L65:
	slli	a3,a4,13
	xor	a3,a3,a4
	srli	a4,a3,17
	xor	a3,a3,a4
	slli	a4,a3,5
	xor	a4,a3,a4
	andi	a3,a3,1
	beq	a3,zero,.L57
	xor	a6,a4,a7
	add	a5,a5,a6
.L58:
	andi	a6,a4,255
	bgtu	a6,a0,.L61
	xor	a5,a5,a2
.L61:
	andi	a6,a7,31
	addi	a3,a7,1
	bne	a6,zero,.L62
	srli	a6,a4,13
	add	a5,a5,a6
	mv	a7,a3
	j	.L65
.L53:
	slli	a6,a5,2
	add	a6,a4,a6
	lw	a0,0(a1)
	lw	a6,0(a6)
	addi	a5,a5,1
	sgtu	a0,a0,a6
	add	a2,a2,a0
	j	.L51
.L57:
	andi	a6,a4,2
	beq	a6,zero,.L59
	srli	a3,a4,29
	slli	a6,a4,3
	or	a3,a3,a6
	xor	a5,a5,a3
	j	.L58
.L59:
	andi	a6,a4,4
	beq	a6,zero,.L60
	or	a6,a4,a7
	sub	a5,a5,a6
	j	.L58
.L60:
	srli	a6,a5,23
	slli	a5,a5,9
	or	a5,a5,a6
	add	a5,a5,a4
	j	.L58
.L62:
	mv	a7,a3
	bne	a3,a1,.L65
	li	a1,1073741824
	sw	a5,40(s0)
	li	a7,0
	li	a2,0
	li	a0,96
	li	a6,-4096
	addi	a1,a1,-1
.L67:
	addi	a4,a2,7
	remu	a4,a4,a0
	li	a3,4096
	addi	a3,a3,-1136
	lw	a5,0(s1)
	slli	a4,a4,2
	add	a3,a3,a4
	add	a4,a3,sp
	add	a4,a6,a4
	lw	a4,1792(a4)
	andi	a4,a4,1023
	addi	a4,a4,1
	divu	a3,a5,a4
	remu	t1,a5,a4
	ori	a4,a4,1
	and	a5,a5,a1
	div	a5,a5,a4
	andi	a4,a2,1
	beq	a4,zero,.L66
	neg	a5,a5
.L66:
	addi	a2,a2,1
	add	a4,a3,t1
	srli	a3,a4,29
	slli	a4,a4,3
	or	a4,a3,a4
	xor	a4,a4,a7
	addi	s1,s1,4
	mul	a5,a5,a2
	add	a7,a5,a4
	bne	a2,a0,.L67
	lw	a5,1420(sp)
	sw	a7,44(s0)
	li	a0,608137216
	mul	s2,s2,a5
	lw	a5,1424(sp)
	li	a4,-2119233536
	addi	a0,a0,-1400
	addi	a4,a4,1353
	sw	s2,48(s0)
	sw	a5,52(s0)
	li	a5,4096
	addi	a5,a5,-1908
	add	a5,a5,sp
	lw	a5,0(a5)
	sw	a5,56(s0)
	li	a5,-1640529920
	addi	a5,a5,-1607
	sw	s3,60(s0)
	mv	a3,a5
.L68:
	lw	a2,0(s0)
	addi	s0,s0,4
	xor	a0,a0,a2
	srli	a2,a0,27
	slli	a0,a0,5
	or	a0,a0,a2
	add	a0,a0,a5
	add	a5,a5,a3
	bne	a5,a4,.L68
	addi	sp,sp,960
	lw	ra,2028(sp)
	lw	s0,2024(sp)
	lw	s1,2020(sp)
	lw	s2,2016(sp)
	lw	s3,2012(sp)
	lw	s4,2008(sp)
	addi	sp,sp,2032
	jr	ra
	.size	run_workload, .-run_workload
	.section	.text.startup,"ax",@progbits
	.align	2
	.globl	main
	.type	main, @function
main:
	addi	sp,sp,-16
	sw	ra,12(sp)
	call	run_workload
	lw	ra,12(sp)
	addi	sp,sp,16
	jr	ra
	.size	main, .-main
	.ident	"GCC: () 14.2.0"
	.section	.note.GNU-stack,"",@progbits
