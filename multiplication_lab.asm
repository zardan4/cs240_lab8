.globl main

.eqv N, 5
.eqv ARRAY_A_ADDR, 0
.eqv ARRAY_B_ADDR, 20
.eqv ARRAY_C_ADDR, 40

.data
array_a: .word -128, 0, 2147483647, -2147483648, 67
array_b: .word -2, 250, 2147483647, -2147483648, -10
array_c: .space 40

.text
main:
	addi s0, x0, ARRAY_A_ADDR
	addi s1, x0, ARRAY_B_ADDR
	addi s2, x0, ARRAY_C_ADDR
	addi s3, x0, N
	addi s4, x0, 1
	slli s4, s4, 31

main_loop:
	lw a0, 0(s0)
	lw a1, 0(s1)
	jal x0, multiply_signed

store_result:
	sw a0, 0(s2)
	sw a1, 4(s2)
	addi s0, s0, 4
	addi s1, s1, 4
	addi s2, s2, 8
	addi s3, s3, -1
	bne s3, x0, main_loop

done:
	jal x0, done

multiply_signed:
	srli t0, a0, 31
	srli t4, a1, 31
	sub t0, t0, t4
	blt a0, x0, negate_a
check_b:
	blt a1, x0, negate_b

init_product:
	addi t1, a0, 0
	addi t2, x0, 0
	addi t3, a1, 0
	addi a0, x0, 0
	addi a1, x0, 0

mul_loop:
	beq t3, x0, apply_sign
	andi t4, t3, 1
	beq t4, x0, shift_step

	add a0, a0, t1
	add t4, a0, s4
	add t5, t1, s4
	slt t5, t4, t5
	add a1, a1, t2
	add a1, a1, t5

shift_step:
	srli t5, t1, 31
	slli t1, t1, 1
	slli t2, t2, 1
	or t2, t2, t5
	srli t3, t3, 1
	jal x0, mul_loop

apply_sign:
	beq t0, x0, store_result
	sub a1, x0, a1
	beq a0, x0, store_result
	sub a0, x0, a0
	addi a1, a1, -1
	jal x0, store_result

negate_a:
	sub a0, x0, a0
	jal x0, check_b

negate_b:
	sub a1, x0, a1
	jal x0, init_product
