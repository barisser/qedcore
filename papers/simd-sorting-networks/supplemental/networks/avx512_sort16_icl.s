	.section	__TEXT,__text,regular,pure_instructions
	.build_version macos, 13, 3	sdk_version 13, 3
	.section	__TEXT,__const
	.p2align	6                               ## -- Begin function _Z27sort16_avx512_bitonic_intelDv8_x
LCPI0_0:
	.long	7                               ## 0x7
	.long	6                               ## 0x6
	.long	5                               ## 0x5
	.long	4                               ## 0x4
	.long	3                               ## 0x3
	.long	2                               ## 0x2
	.long	1                               ## 0x1
	.long	0                               ## 0x0
	.long	15                              ## 0xf
	.long	14                              ## 0xe
	.long	13                              ## 0xd
	.long	12                              ## 0xc
	.long	11                              ## 0xb
	.long	10                              ## 0xa
	.long	9                               ## 0x9
	.long	8                               ## 0x8
LCPI0_1:
	.long	15                              ## 0xf
	.long	14                              ## 0xe
	.long	13                              ## 0xd
	.long	12                              ## 0xc
	.long	11                              ## 0xb
	.long	10                              ## 0xa
	.long	9                               ## 0x9
	.long	8                               ## 0x8
	.long	7                               ## 0x7
	.long	6                               ## 0x6
	.long	5                               ## 0x5
	.long	4                               ## 0x4
	.long	3                               ## 0x3
	.long	2                               ## 0x2
	.long	1                               ## 0x1
	.long	0                               ## 0x0
	.section	__TEXT,__text,regular,pure_instructions
	.globl	__Z27sort16_avx512_bitonic_intelDv8_x
	.p2align	4, 0x90
__Z27sort16_avx512_bitonic_intelDv8_x:  ## @_Z27sort16_avx512_bitonic_intelDv8_x
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	vpshufd	$177, %zmm0, %zmm1              ## zmm1 = zmm0[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm1, %zmm0, %zmm2
	movw	$-21846, %ax                    ## imm = 0xAAAA
	kmovd	%eax, %k1
	vpmaxsd	%zmm1, %zmm0, %zmm2 {%k1}
	vpshufd	$27, %zmm2, %zmm0               ## zmm0 = zmm2[3,2,1,0,7,6,5,4,11,10,9,8,15,14,13,12]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	movb	$-86, %al
	kmovd	%eax, %k2
	vmovdqa64	%zmm0, %zmm1 {%k2}
	vpshufd	$177, %zmm1, %zmm0              ## zmm0 = zmm1[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm0, %zmm1, %zmm2
	vmovdqa64	LCPI0_0(%rip), %zmm3    ## zmm3 = [7,6,5,4,3,2,1,0,15,14,13,12,11,10,9,8]
	vpmaxsd	%zmm0, %zmm1, %zmm2 {%k1}
	vpermd	%zmm2, %zmm3, %zmm0
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	movb	$-52, %al
	kmovd	%eax, %k3
	vmovdqa64	%zmm0, %zmm1 {%k3}
	vpshufd	$78, %zmm1, %zmm0               ## zmm0 = zmm1[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm0, %zmm1, %zmm2
	vpmaxsd	%zmm0, %zmm1, %zmm0
	vmovdqa64	%zmm0, %zmm2 {%k2}
	vpshufd	$177, %zmm2, %zmm0              ## zmm0 = zmm2[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm1 {%k1}
	vmovdqa64	LCPI0_1(%rip), %zmm0    ## zmm0 = [15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,0]
	vpermd	%zmm1, %zmm0, %zmm0
	vpminsd	%zmm0, %zmm1, %zmm2
	vpmaxsd	%zmm0, %zmm1, %zmm0
	vshufi64x2	$228, %zmm0, %zmm2, %zmm1 ## zmm1 = zmm2[0,1,2,3],zmm0[4,5,6,7]
	vshufi64x2	$177, %zmm0, %zmm2, %zmm0 ## zmm0 = zmm2[2,3,0,1],zmm0[6,7,4,5]
	vpminsd	%zmm0, %zmm1, %zmm2
	vpmaxsd	%zmm0, %zmm1, %zmm0
	vmovdqa64	%zmm0, %zmm2 {%k3}
	vpshufd	$78, %zmm2, %zmm0               ## zmm0 = zmm2[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	vmovdqa64	%zmm0, %zmm1 {%k2}
	vpshufd	$177, %zmm1, %zmm2              ## zmm2 = zmm1[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm2, %zmm1, %zmm0
	vpmaxsd	%zmm2, %zmm1, %zmm0 {%k1}
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
	.section	__TEXT,__const
	.p2align	6                               ## -- Begin function _Z33sort16_avx512_bitonic_intel_batchPim
LCPI1_0:
	.long	7                               ## 0x7
	.long	6                               ## 0x6
	.long	5                               ## 0x5
	.long	4                               ## 0x4
	.long	3                               ## 0x3
	.long	2                               ## 0x2
	.long	1                               ## 0x1
	.long	0                               ## 0x0
	.long	15                              ## 0xf
	.long	14                              ## 0xe
	.long	13                              ## 0xd
	.long	12                              ## 0xc
	.long	11                              ## 0xb
	.long	10                              ## 0xa
	.long	9                               ## 0x9
	.long	8                               ## 0x8
LCPI1_1:
	.long	15                              ## 0xf
	.long	14                              ## 0xe
	.long	13                              ## 0xd
	.long	12                              ## 0xc
	.long	11                              ## 0xb
	.long	10                              ## 0xa
	.long	9                               ## 0x9
	.long	8                               ## 0x8
	.long	7                               ## 0x7
	.long	6                               ## 0x6
	.long	5                               ## 0x5
	.long	4                               ## 0x4
	.long	3                               ## 0x3
	.long	2                               ## 0x2
	.long	1                               ## 0x1
	.long	0                               ## 0x0
	.section	__TEXT,__text,regular,pure_instructions
	.globl	__Z33sort16_avx512_bitonic_intel_batchPim
	.p2align	4, 0x90
__Z33sort16_avx512_bitonic_intel_batchPim: ## @_Z33sort16_avx512_bitonic_intel_batchPim
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	testq	%rsi, %rsi
	je	LBB1_3
## %bb.1:
	movw	$-21846, %ax                    ## imm = 0xAAAA
	movb	$-86, %cl
	vmovdqa64	LCPI1_0(%rip), %zmm0    ## zmm0 = [7,6,5,4,3,2,1,0,15,14,13,12,11,10,9,8]
	movb	$-52, %dl
	vmovdqa64	LCPI1_1(%rip), %zmm1    ## zmm1 = [15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,0]
	.p2align	4, 0x90
LBB1_2:                                 ## =>This Inner Loop Header: Depth=1
	vmovdqu64	(%rdi), %zmm2
	vpshufd	$177, %zmm2, %zmm3              ## zmm3 = zmm2[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm3, %zmm2, %zmm4
	kmovd	%eax, %k1
	vpmaxsd	%zmm3, %zmm2, %zmm4 {%k1}
	vpshufd	$27, %zmm4, %zmm2               ## zmm2 = zmm4[3,2,1,0,7,6,5,4,11,10,9,8,15,14,13,12]
	vpminsd	%zmm2, %zmm4, %zmm3
	vpmaxsd	%zmm2, %zmm4, %zmm2
	kmovd	%ecx, %k2
	vmovdqa64	%zmm2, %zmm3 {%k2}
	vpshufd	$177, %zmm3, %zmm2              ## zmm2 = zmm3[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm2, %zmm3, %zmm4
	vpmaxsd	%zmm2, %zmm3, %zmm4 {%k1}
	vpermd	%zmm4, %zmm0, %zmm2
	vpminsd	%zmm2, %zmm4, %zmm3
	vpmaxsd	%zmm2, %zmm4, %zmm2
	kmovd	%edx, %k3
	vmovdqa64	%zmm2, %zmm3 {%k3}
	vpshufd	$78, %zmm3, %zmm2               ## zmm2 = zmm3[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm2, %zmm3, %zmm4
	vpmaxsd	%zmm2, %zmm3, %zmm2
	vmovdqa64	%zmm2, %zmm4 {%k2}
	vpshufd	$177, %zmm4, %zmm2              ## zmm2 = zmm4[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm2, %zmm4, %zmm3
	vpmaxsd	%zmm2, %zmm4, %zmm3 {%k1}
	vpermd	%zmm3, %zmm1, %zmm2
	vpminsd	%zmm2, %zmm3, %zmm4
	vpmaxsd	%zmm2, %zmm3, %zmm2
	vshufi64x2	$228, %zmm2, %zmm4, %zmm3 ## zmm3 = zmm4[0,1,2,3],zmm2[4,5,6,7]
	vshufi64x2	$177, %zmm2, %zmm4, %zmm2 ## zmm2 = zmm4[2,3,0,1],zmm2[6,7,4,5]
	vpminsd	%zmm2, %zmm3, %zmm4
	vpmaxsd	%zmm2, %zmm3, %zmm2
	vmovdqa64	%zmm2, %zmm4 {%k3}
	vpshufd	$78, %zmm4, %zmm2               ## zmm2 = zmm4[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm2, %zmm4, %zmm3
	vpmaxsd	%zmm2, %zmm4, %zmm2
	vmovdqa64	%zmm2, %zmm3 {%k2}
	vpshufd	$177, %zmm3, %zmm2              ## zmm2 = zmm3[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm2, %zmm3, %zmm4
	vpmaxsd	%zmm2, %zmm3, %zmm4 {%k1}
	vmovdqu64	%zmm4, (%rdi)
	addq	$64, %rdi
	decq	%rsi
	jne	LBB1_2
LBB1_3:
	popq	%rbp
	vzeroupper
	retq
	.cfi_endproc
                                        ## -- End function
	.globl	__Z28sort16_avx512_bitonic_0constDv8_x ## -- Begin function _Z28sort16_avx512_bitonic_0constDv8_x
	.p2align	4, 0x90
__Z28sort16_avx512_bitonic_0constDv8_x: ## @_Z28sort16_avx512_bitonic_0constDv8_x
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	vpshufd	$177, %zmm0, %zmm1              ## zmm1 = zmm0[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm1, %zmm0, %zmm2
	movw	$26214, %ax                     ## imm = 0x6666
	kmovd	%eax, %k1
	vpmaxsd	%zmm1, %zmm0, %zmm2 {%k1}
	vpshufd	$78, %zmm2, %zmm0               ## zmm0 = zmm2[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	movb	$102, %al
	kmovd	%eax, %k1
	vmovdqa64	%zmm0, %zmm1 {%k1}
	vpshufd	$177, %zmm1, %zmm0              ## zmm0 = zmm1[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm0, %zmm1, %zmm2
	movw	$23130, %ax                     ## imm = 0x5A5A
	kmovd	%eax, %k1
	vpmaxsd	%zmm0, %zmm1, %zmm2 {%k1}
	vpermq	$78, %zmm2, %zmm0               ## zmm0 = zmm2[2,3,0,1,6,7,4,5]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	movb	$60, %al
	kmovd	%eax, %k1
	vmovdqa64	%zmm0, %zmm1 {%k1}
	vpshufd	$78, %zmm1, %zmm0               ## zmm0 = zmm1[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm0, %zmm1, %zmm2
	vpmaxsd	%zmm0, %zmm1, %zmm0
	movb	$90, %al
	kmovd	%eax, %k1
	vmovdqa64	%zmm0, %zmm2 {%k1}
	vpshufd	$177, %zmm2, %zmm0              ## zmm0 = zmm2[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm0, %zmm2, %zmm1
	movw	$21930, %ax                     ## imm = 0x55AA
	kmovd	%eax, %k1
	vpmaxsd	%zmm0, %zmm2, %zmm1 {%k1}
	vshufi64x2	$78, %zmm1, %zmm1, %zmm0 ## zmm0 = zmm1[4,5,6,7,0,1,2,3]
	vpminsd	%zmm0, %zmm1, %zmm2
	vpmaxsd	%zmm0, %zmm1, %zmm0
	vshufi64x2	$228, %zmm0, %zmm2, %zmm1 ## zmm1 = zmm2[0,1,2,3],zmm0[4,5,6,7]
	vshufi64x2	$177, %zmm0, %zmm2, %zmm0 ## zmm0 = zmm2[2,3,0,1],zmm0[6,7,4,5]
	vpminsd	%zmm0, %zmm1, %zmm2
	vpmaxsd	%zmm0, %zmm1, %zmm0
	movb	$-52, %al
	kmovd	%eax, %k1
	vmovdqa64	%zmm0, %zmm2 {%k1}
	vpshufd	$78, %zmm2, %zmm0               ## zmm0 = zmm2[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	movb	$-86, %al
	kmovd	%eax, %k1
	vmovdqa64	%zmm0, %zmm1 {%k1}
	vpshufd	$177, %zmm1, %zmm2              ## zmm2 = zmm1[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm2, %zmm1, %zmm0
	movw	$-21846, %ax                    ## imm = 0xAAAA
	kmovd	%eax, %k1
	vpmaxsd	%zmm2, %zmm1, %zmm0 {%k1}
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
	.globl	__Z34sort16_avx512_bitonic_0const_batchPim ## -- Begin function _Z34sort16_avx512_bitonic_0const_batchPim
	.p2align	4, 0x90
__Z34sort16_avx512_bitonic_0const_batchPim: ## @_Z34sort16_avx512_bitonic_0const_batchPim
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r14
	pushq	%rbx
	.cfi_offset %rbx, -32
	.cfi_offset %r14, -24
	testq	%rsi, %rsi
	je	LBB3_3
## %bb.1:
	movw	$26214, %r8w                    ## imm = 0x6666
	movb	$102, %r9b
	movw	$23130, %r10w                   ## imm = 0x5A5A
	movb	$60, %r11b
	movb	$90, %r14b
	movw	$21930, %dx                     ## imm = 0x55AA
	movb	$-52, %al
	movb	$-86, %bl
	movw	$-21846, %cx                    ## imm = 0xAAAA
	.p2align	4, 0x90
LBB3_2:                                 ## =>This Inner Loop Header: Depth=1
	vmovdqu64	(%rdi), %zmm0
	vpshufd	$177, %zmm0, %zmm1              ## zmm1 = zmm0[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm1, %zmm0, %zmm2
	kmovd	%r8d, %k1
	vpmaxsd	%zmm1, %zmm0, %zmm2 {%k1}
	vpshufd	$78, %zmm2, %zmm0               ## zmm0 = zmm2[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	kmovd	%r9d, %k1
	vmovdqa64	%zmm0, %zmm1 {%k1}
	vpshufd	$177, %zmm1, %zmm0              ## zmm0 = zmm1[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm0, %zmm1, %zmm2
	kmovd	%r10d, %k1
	vpmaxsd	%zmm0, %zmm1, %zmm2 {%k1}
	vpermq	$78, %zmm2, %zmm0               ## zmm0 = zmm2[2,3,0,1,6,7,4,5]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	kmovd	%r11d, %k1
	vmovdqa64	%zmm0, %zmm1 {%k1}
	vpshufd	$78, %zmm1, %zmm0               ## zmm0 = zmm1[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm0, %zmm1, %zmm2
	vpmaxsd	%zmm0, %zmm1, %zmm0
	kmovd	%r14d, %k1
	vmovdqa64	%zmm0, %zmm2 {%k1}
	vpshufd	$177, %zmm2, %zmm0              ## zmm0 = zmm2[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm0, %zmm2, %zmm1
	kmovd	%edx, %k1
	vpmaxsd	%zmm0, %zmm2, %zmm1 {%k1}
	vshufi64x2	$78, %zmm1, %zmm1, %zmm0 ## zmm0 = zmm1[4,5,6,7,0,1,2,3]
	vpminsd	%zmm0, %zmm1, %zmm2
	vpmaxsd	%zmm0, %zmm1, %zmm0
	vshufi64x2	$228, %zmm0, %zmm2, %zmm1 ## zmm1 = zmm2[0,1,2,3],zmm0[4,5,6,7]
	vshufi64x2	$177, %zmm0, %zmm2, %zmm0 ## zmm0 = zmm2[2,3,0,1],zmm0[6,7,4,5]
	vpminsd	%zmm0, %zmm1, %zmm2
	vpmaxsd	%zmm0, %zmm1, %zmm0
	kmovd	%eax, %k1
	vmovdqa64	%zmm0, %zmm2 {%k1}
	vpshufd	$78, %zmm2, %zmm0               ## zmm0 = zmm2[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	kmovd	%ebx, %k1
	vmovdqa64	%zmm0, %zmm1 {%k1}
	vpshufd	$177, %zmm1, %zmm0              ## zmm0 = zmm1[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm0, %zmm1, %zmm2
	kmovd	%ecx, %k1
	vpmaxsd	%zmm0, %zmm1, %zmm2 {%k1}
	vmovdqu64	%zmm2, (%rdi)
	addq	$64, %rdi
	decq	%rsi
	jne	LBB3_2
LBB3_3:
	popq	%rbx
	popq	%r14
	popq	%rbp
	vzeroupper
	retq
	.cfi_endproc
                                        ## -- End function
	.section	__TEXT,__const
	.p2align	6                               ## -- Begin function _Z28sort16_avx512_discovered_latDv8_x
LCPI4_0:
	.long	1                               ## 0x1
	.long	0                               ## 0x0
	.long	5                               ## 0x5
	.long	8                               ## 0x8
	.long	9                               ## 0x9
	.long	2                               ## 0x2
	.long	11                              ## 0xb
	.long	12                              ## 0xc
	.long	3                               ## 0x3
	.long	4                               ## 0x4
	.long	13                              ## 0xd
	.long	6                               ## 0x6
	.long	7                               ## 0x7
	.long	10                              ## 0xa
	.long	15                              ## 0xf
	.long	14                              ## 0xe
LCPI4_1:
	.long	0                               ## 0x0
	.long	3                               ## 0x3
	.long	4                               ## 0x4
	.long	1                               ## 0x1
	.long	2                               ## 0x2
	.long	10                              ## 0xa
	.long	7                               ## 0x7
	.long	6                               ## 0x6
	.long	9                               ## 0x9
	.long	8                               ## 0x8
	.long	5                               ## 0x5
	.long	13                              ## 0xd
	.long	14                              ## 0xe
	.long	11                              ## 0xb
	.long	12                              ## 0xc
	.long	15                              ## 0xf
LCPI4_2:
	.long	0                               ## 0x0
	.long	1                               ## 0x1
	.long	2                               ## 0x2
	.long	4                               ## 0x4
	.long	3                               ## 0x3
	.long	9                               ## 0x9
	.long	10                              ## 0xa
	.long	8                               ## 0x8
	.long	7                               ## 0x7
	.long	5                               ## 0x5
	.long	6                               ## 0x6
	.long	12                              ## 0xc
	.long	11                              ## 0xb
	.long	13                              ## 0xd
	.long	14                              ## 0xe
	.long	15                              ## 0xf
LCPI4_3:
	.long	0                               ## 0x0
	.long	1                               ## 0x1
	.long	2                               ## 0x2
	.long	4                               ## 0x4
	.long	3                               ## 0x3
	.long	6                               ## 0x6
	.long	5                               ## 0x5
	.long	8                               ## 0x8
	.long	7                               ## 0x7
	.long	10                              ## 0xa
	.long	9                               ## 0x9
	.long	12                              ## 0xc
	.long	11                              ## 0xb
	.long	13                              ## 0xd
	.long	14                              ## 0xe
	.long	15                              ## 0xf
	.section	__TEXT,__text,regular,pure_instructions
	.globl	__Z28sort16_avx512_discovered_latDv8_x
	.p2align	4, 0x90
__Z28sort16_avx512_discovered_latDv8_x: ## @_Z28sort16_avx512_discovered_latDv8_x
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	vpermq	$78, %zmm0, %zmm1               ## zmm1 = zmm0[2,3,0,1,6,7,4,5]
	vpminsd	%zmm1, %zmm0, %zmm2
	vpmaxsd	%zmm1, %zmm0, %zmm0
	movb	$-52, %al
	kmovd	%eax, %k1
	vmovdqa64	%zmm0, %zmm2 {%k1}
	vshufi64x2	$78, %zmm2, %zmm2, %zmm0 ## zmm0 = zmm2[4,5,6,7,0,1,2,3]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	vshufi64x2	$228, %zmm0, %zmm1, %zmm0 ## zmm0 = zmm1[0,1,2,3],zmm0[4,5,6,7]
	vpshufd	$78, %zmm0, %zmm1               ## zmm1 = zmm0[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm1, %zmm0, %zmm2
	vpmaxsd	%zmm1, %zmm0, %zmm0
	movb	$-86, %al
	kmovd	%eax, %k1
	vmovdqa64	%zmm0, %zmm2 {%k1}
	vmovdqa64	LCPI4_0(%rip), %zmm0    ## zmm0 = [1,0,5,8,9,2,11,12,3,4,13,6,7,10,15,14]
	vpermd	%zmm2, %zmm0, %zmm0
	vpminsd	%zmm0, %zmm2, %zmm1
	movw	$-17630, %ax                    ## imm = 0xBB22
	kmovd	%eax, %k2
	vpmaxsd	%zmm0, %zmm2, %zmm1 {%k2}
	vmovdqa64	LCPI4_1(%rip), %zmm0    ## zmm0 = [0,3,4,1,2,10,7,6,9,8,5,13,14,11,12,15]
	vpermd	%zmm1, %zmm0, %zmm0
	vpminsd	%zmm0, %zmm1, %zmm2
	movw	$26264, %ax                     ## imm = 0x6698
	kmovd	%eax, %k2
	vpmaxsd	%zmm0, %zmm1, %zmm2 {%k2}
	vmovdqa64	LCPI4_2(%rip), %zmm0    ## zmm0 = [0,1,2,4,3,9,10,8,7,5,6,12,11,13,14,15]
	vpermd	%zmm2, %zmm0, %zmm0
	vpminsd	%zmm0, %zmm2, %zmm1
	movw	$5904, %ax                      ## imm = 0x1710
	kmovd	%eax, %k2
	vpmaxsd	%zmm0, %zmm2, %zmm1 {%k2}
	vpshufd	$27, %zmm1, %zmm0               ## zmm0 = zmm1[3,2,1,0,7,6,5,4,11,10,9,8,15,14,13,12]
	vpminsd	%zmm0, %zmm1, %zmm2
	vpmaxsd	%zmm0, %zmm1, %zmm0
	vmovdqa64	%zmm0, %zmm2 {%k1}
	vpshufd	$177, %zmm2, %zmm0              ## zmm0 = zmm2[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm0, %zmm2, %zmm1
	movw	$-21846, %ax                    ## imm = 0xAAAA
	kmovd	%eax, %k1
	vpmaxsd	%zmm0, %zmm2, %zmm1 {%k1}
	vmovdqa64	LCPI4_3(%rip), %zmm0    ## zmm0 = [0,1,2,4,3,6,5,8,7,10,9,12,11,13,14,15]
	vpermd	%zmm1, %zmm0, %zmm2
	vpminsd	%zmm2, %zmm1, %zmm0
	movw	$5456, %ax                      ## imm = 0x1550
	kmovd	%eax, %k1
	vpmaxsd	%zmm2, %zmm1, %zmm0 {%k1}
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
	.section	__TEXT,__const
	.p2align	6                               ## -- Begin function _Z34sort16_avx512_discovered_lat_batchPim
LCPI5_0:
	.long	1                               ## 0x1
	.long	0                               ## 0x0
	.long	5                               ## 0x5
	.long	8                               ## 0x8
	.long	9                               ## 0x9
	.long	2                               ## 0x2
	.long	11                              ## 0xb
	.long	12                              ## 0xc
	.long	3                               ## 0x3
	.long	4                               ## 0x4
	.long	13                              ## 0xd
	.long	6                               ## 0x6
	.long	7                               ## 0x7
	.long	10                              ## 0xa
	.long	15                              ## 0xf
	.long	14                              ## 0xe
LCPI5_1:
	.long	0                               ## 0x0
	.long	3                               ## 0x3
	.long	4                               ## 0x4
	.long	1                               ## 0x1
	.long	2                               ## 0x2
	.long	10                              ## 0xa
	.long	7                               ## 0x7
	.long	6                               ## 0x6
	.long	9                               ## 0x9
	.long	8                               ## 0x8
	.long	5                               ## 0x5
	.long	13                              ## 0xd
	.long	14                              ## 0xe
	.long	11                              ## 0xb
	.long	12                              ## 0xc
	.long	15                              ## 0xf
LCPI5_2:
	.long	0                               ## 0x0
	.long	1                               ## 0x1
	.long	2                               ## 0x2
	.long	4                               ## 0x4
	.long	3                               ## 0x3
	.long	9                               ## 0x9
	.long	10                              ## 0xa
	.long	8                               ## 0x8
	.long	7                               ## 0x7
	.long	5                               ## 0x5
	.long	6                               ## 0x6
	.long	12                              ## 0xc
	.long	11                              ## 0xb
	.long	13                              ## 0xd
	.long	14                              ## 0xe
	.long	15                              ## 0xf
LCPI5_3:
	.long	0                               ## 0x0
	.long	1                               ## 0x1
	.long	2                               ## 0x2
	.long	4                               ## 0x4
	.long	3                               ## 0x3
	.long	6                               ## 0x6
	.long	5                               ## 0x5
	.long	8                               ## 0x8
	.long	7                               ## 0x7
	.long	10                              ## 0xa
	.long	9                               ## 0x9
	.long	12                              ## 0xc
	.long	11                              ## 0xb
	.long	13                              ## 0xd
	.long	14                              ## 0xe
	.long	15                              ## 0xf
	.section	__TEXT,__text,regular,pure_instructions
	.globl	__Z34sort16_avx512_discovered_lat_batchPim
	.p2align	4, 0x90
__Z34sort16_avx512_discovered_lat_batchPim: ## @_Z34sort16_avx512_discovered_lat_batchPim
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	testq	%rsi, %rsi
	je	LBB5_3
## %bb.1:
	movb	$-52, %r8b
	vmovdqa64	LCPI5_0(%rip), %zmm0    ## zmm0 = [1,0,5,8,9,2,11,12,3,4,13,6,7,10,15,14]
	movb	$-86, %r9b
	movw	$-17630, %r10w                  ## imm = 0xBB22
	vmovdqa64	LCPI5_1(%rip), %zmm1    ## zmm1 = [0,3,4,1,2,10,7,6,9,8,5,13,14,11,12,15]
	vmovdqa64	LCPI5_2(%rip), %zmm2    ## zmm2 = [0,1,2,4,3,9,10,8,7,5,6,12,11,13,14,15]
	movw	$26264, %r11w                   ## imm = 0x6698
	movw	$5904, %cx                      ## imm = 0x1710
	movw	$-21846, %dx                    ## imm = 0xAAAA
	vmovdqa64	LCPI5_3(%rip), %zmm3    ## zmm3 = [0,1,2,4,3,6,5,8,7,10,9,12,11,13,14,15]
	movw	$5456, %ax                      ## imm = 0x1550
	.p2align	4, 0x90
LBB5_2:                                 ## =>This Inner Loop Header: Depth=1
	vmovdqu64	(%rdi), %zmm4
	vpermq	$78, %zmm4, %zmm5               ## zmm5 = zmm4[2,3,0,1,6,7,4,5]
	vpminsd	%zmm5, %zmm4, %zmm6
	vpmaxsd	%zmm5, %zmm4, %zmm4
	kmovd	%r8d, %k1
	vmovdqa64	%zmm4, %zmm6 {%k1}
	vshufi64x2	$78, %zmm6, %zmm6, %zmm4 ## zmm4 = zmm6[4,5,6,7,0,1,2,3]
	vpminsd	%zmm4, %zmm6, %zmm5
	vpmaxsd	%zmm4, %zmm6, %zmm4
	vshufi64x2	$228, %zmm4, %zmm5, %zmm4 ## zmm4 = zmm5[0,1,2,3],zmm4[4,5,6,7]
	vpshufd	$78, %zmm4, %zmm5               ## zmm5 = zmm4[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm5, %zmm4, %zmm6
	vpmaxsd	%zmm5, %zmm4, %zmm4
	kmovd	%r9d, %k1
	vmovdqa64	%zmm4, %zmm6 {%k1}
	vpermd	%zmm6, %zmm0, %zmm4
	vpminsd	%zmm4, %zmm6, %zmm5
	kmovd	%r10d, %k2
	vpmaxsd	%zmm4, %zmm6, %zmm5 {%k2}
	vpermd	%zmm5, %zmm1, %zmm4
	vpminsd	%zmm4, %zmm5, %zmm6
	kmovd	%r11d, %k2
	vpmaxsd	%zmm4, %zmm5, %zmm6 {%k2}
	vpermd	%zmm6, %zmm2, %zmm4
	vpminsd	%zmm4, %zmm6, %zmm5
	kmovd	%ecx, %k2
	vpmaxsd	%zmm4, %zmm6, %zmm5 {%k2}
	vpshufd	$27, %zmm5, %zmm4               ## zmm4 = zmm5[3,2,1,0,7,6,5,4,11,10,9,8,15,14,13,12]
	vpminsd	%zmm4, %zmm5, %zmm6
	vpmaxsd	%zmm4, %zmm5, %zmm4
	vmovdqa64	%zmm4, %zmm6 {%k1}
	vpshufd	$177, %zmm6, %zmm4              ## zmm4 = zmm6[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm4, %zmm6, %zmm5
	kmovd	%edx, %k1
	vpmaxsd	%zmm4, %zmm6, %zmm5 {%k1}
	vpermd	%zmm5, %zmm3, %zmm4
	vpminsd	%zmm4, %zmm5, %zmm6
	kmovd	%eax, %k1
	vpmaxsd	%zmm4, %zmm5, %zmm6 {%k1}
	vmovdqu64	%zmm6, (%rdi)
	addq	$64, %rdi
	decq	%rsi
	jne	LBB5_2
LBB5_3:
	popq	%rbp
	vzeroupper
	retq
	.cfi_endproc
                                        ## -- End function
	.section	__TEXT,__const
	.p2align	6                               ## -- Begin function _Z33sort16_avx512_discovered_minconstDv8_x
LCPI6_0:
	.long	1                               ## 0x1
	.long	0                               ## 0x0
	.long	5                               ## 0x5
	.long	8                               ## 0x8
	.long	9                               ## 0x9
	.long	2                               ## 0x2
	.long	11                              ## 0xb
	.long	12                              ## 0xc
	.long	3                               ## 0x3
	.long	4                               ## 0x4
	.long	13                              ## 0xd
	.long	6                               ## 0x6
	.long	7                               ## 0x7
	.long	10                              ## 0xa
	.long	15                              ## 0xf
	.long	14                              ## 0xe
LCPI6_1:
	.long	0                               ## 0x0
	.long	3                               ## 0x3
	.long	4                               ## 0x4
	.long	1                               ## 0x1
	.long	2                               ## 0x2
	.long	10                              ## 0xa
	.long	7                               ## 0x7
	.long	6                               ## 0x6
	.long	9                               ## 0x9
	.long	8                               ## 0x8
	.long	5                               ## 0x5
	.long	13                              ## 0xd
	.long	14                              ## 0xe
	.long	11                              ## 0xb
	.long	12                              ## 0xc
	.long	15                              ## 0xf
LCPI6_2:
	.long	0                               ## 0x0
	.long	1                               ## 0x1
	.long	2                               ## 0x2
	.long	4                               ## 0x4
	.long	3                               ## 0x3
	.long	9                               ## 0x9
	.long	10                              ## 0xa
	.long	8                               ## 0x8
	.long	7                               ## 0x7
	.long	5                               ## 0x5
	.long	6                               ## 0x6
	.long	12                              ## 0xc
	.long	11                              ## 0xb
	.long	13                              ## 0xd
	.long	14                              ## 0xe
	.long	15                              ## 0xf
LCPI6_3:
	.long	0                               ## 0x0
	.long	1                               ## 0x1
	.long	2                               ## 0x2
	.long	4                               ## 0x4
	.long	3                               ## 0x3
	.long	6                               ## 0x6
	.long	5                               ## 0x5
	.long	8                               ## 0x8
	.long	7                               ## 0x7
	.long	10                              ## 0xa
	.long	9                               ## 0x9
	.long	12                              ## 0xc
	.long	11                              ## 0xb
	.long	13                              ## 0xd
	.long	14                              ## 0xe
	.long	15                              ## 0xf
	.section	__TEXT,__text,regular,pure_instructions
	.globl	__Z33sort16_avx512_discovered_minconstDv8_x
	.p2align	4, 0x90
__Z33sort16_avx512_discovered_minconstDv8_x: ## @_Z33sort16_avx512_discovered_minconstDv8_x
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	vpermq	$78, %zmm0, %zmm1               ## zmm1 = zmm0[2,3,0,1,6,7,4,5]
	vpminsd	%zmm1, %zmm0, %zmm2
	vpmaxsd	%zmm1, %zmm0, %zmm0
	movb	$-52, %al
	kmovd	%eax, %k1
	vmovdqa64	%zmm0, %zmm2 {%k1}
	vshufi64x2	$78, %zmm2, %zmm2, %zmm0 ## zmm0 = zmm2[4,5,6,7,0,1,2,3]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	vshufi64x2	$228, %zmm0, %zmm1, %zmm0 ## zmm0 = zmm1[0,1,2,3],zmm0[4,5,6,7]
	vpshufd	$78, %zmm0, %zmm1               ## zmm1 = zmm0[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm1, %zmm0, %zmm2
	vpmaxsd	%zmm1, %zmm0, %zmm0
	movb	$-86, %al
	kmovd	%eax, %k1
	vmovdqa64	%zmm0, %zmm2 {%k1}
	vmovdqa64	LCPI6_0(%rip), %zmm0    ## zmm0 = [1,0,5,8,9,2,11,12,3,4,13,6,7,10,15,14]
	vpermd	%zmm2, %zmm0, %zmm0
	vpminsd	%zmm0, %zmm2, %zmm1
	movw	$-17630, %ax                    ## imm = 0xBB22
	kmovd	%eax, %k2
	vpmaxsd	%zmm0, %zmm2, %zmm1 {%k2}
	vmovdqa64	LCPI6_1(%rip), %zmm0    ## zmm0 = [0,3,4,1,2,10,7,6,9,8,5,13,14,11,12,15]
	vpermd	%zmm1, %zmm0, %zmm0
	vpminsd	%zmm0, %zmm1, %zmm2
	movw	$26264, %ax                     ## imm = 0x6698
	kmovd	%eax, %k2
	vpmaxsd	%zmm0, %zmm1, %zmm2 {%k2}
	vmovdqa64	LCPI6_2(%rip), %zmm0    ## zmm0 = [0,1,2,4,3,9,10,8,7,5,6,12,11,13,14,15]
	vpermd	%zmm2, %zmm0, %zmm0
	vpminsd	%zmm0, %zmm2, %zmm1
	movw	$5904, %ax                      ## imm = 0x1710
	kmovd	%eax, %k2
	vpmaxsd	%zmm0, %zmm2, %zmm1 {%k2}
	vpshufd	$27, %zmm1, %zmm0               ## zmm0 = zmm1[3,2,1,0,7,6,5,4,11,10,9,8,15,14,13,12]
	vpminsd	%zmm0, %zmm1, %zmm2
	vpmaxsd	%zmm0, %zmm1, %zmm0
	vmovdqa64	%zmm0, %zmm2 {%k1}
	vpshufd	$177, %zmm2, %zmm0              ## zmm0 = zmm2[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm0, %zmm2, %zmm1
	movw	$-21846, %ax                    ## imm = 0xAAAA
	kmovd	%eax, %k1
	vpmaxsd	%zmm0, %zmm2, %zmm1 {%k1}
	vmovdqa64	LCPI6_3(%rip), %zmm0    ## zmm0 = [0,1,2,4,3,6,5,8,7,10,9,12,11,13,14,15]
	vpermd	%zmm1, %zmm0, %zmm2
	vpminsd	%zmm2, %zmm1, %zmm0
	movw	$5456, %ax                      ## imm = 0x1550
	kmovd	%eax, %k1
	vpmaxsd	%zmm2, %zmm1, %zmm0 {%k1}
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
	.section	__TEXT,__const
	.p2align	6                               ## -- Begin function _Z39sort16_avx512_discovered_minconst_batchPim
LCPI7_0:
	.long	1                               ## 0x1
	.long	0                               ## 0x0
	.long	5                               ## 0x5
	.long	8                               ## 0x8
	.long	9                               ## 0x9
	.long	2                               ## 0x2
	.long	11                              ## 0xb
	.long	12                              ## 0xc
	.long	3                               ## 0x3
	.long	4                               ## 0x4
	.long	13                              ## 0xd
	.long	6                               ## 0x6
	.long	7                               ## 0x7
	.long	10                              ## 0xa
	.long	15                              ## 0xf
	.long	14                              ## 0xe
LCPI7_1:
	.long	0                               ## 0x0
	.long	3                               ## 0x3
	.long	4                               ## 0x4
	.long	1                               ## 0x1
	.long	2                               ## 0x2
	.long	10                              ## 0xa
	.long	7                               ## 0x7
	.long	6                               ## 0x6
	.long	9                               ## 0x9
	.long	8                               ## 0x8
	.long	5                               ## 0x5
	.long	13                              ## 0xd
	.long	14                              ## 0xe
	.long	11                              ## 0xb
	.long	12                              ## 0xc
	.long	15                              ## 0xf
LCPI7_2:
	.long	0                               ## 0x0
	.long	1                               ## 0x1
	.long	2                               ## 0x2
	.long	4                               ## 0x4
	.long	3                               ## 0x3
	.long	9                               ## 0x9
	.long	10                              ## 0xa
	.long	8                               ## 0x8
	.long	7                               ## 0x7
	.long	5                               ## 0x5
	.long	6                               ## 0x6
	.long	12                              ## 0xc
	.long	11                              ## 0xb
	.long	13                              ## 0xd
	.long	14                              ## 0xe
	.long	15                              ## 0xf
LCPI7_3:
	.long	0                               ## 0x0
	.long	1                               ## 0x1
	.long	2                               ## 0x2
	.long	4                               ## 0x4
	.long	3                               ## 0x3
	.long	6                               ## 0x6
	.long	5                               ## 0x5
	.long	8                               ## 0x8
	.long	7                               ## 0x7
	.long	10                              ## 0xa
	.long	9                               ## 0x9
	.long	12                              ## 0xc
	.long	11                              ## 0xb
	.long	13                              ## 0xd
	.long	14                              ## 0xe
	.long	15                              ## 0xf
	.section	__TEXT,__text,regular,pure_instructions
	.globl	__Z39sort16_avx512_discovered_minconst_batchPim
	.p2align	4, 0x90
__Z39sort16_avx512_discovered_minconst_batchPim: ## @_Z39sort16_avx512_discovered_minconst_batchPim
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	testq	%rsi, %rsi
	je	LBB7_3
## %bb.1:
	movb	$-52, %r8b
	vmovdqa64	LCPI7_0(%rip), %zmm0    ## zmm0 = [1,0,5,8,9,2,11,12,3,4,13,6,7,10,15,14]
	movb	$-86, %r9b
	movw	$-17630, %r10w                  ## imm = 0xBB22
	vmovdqa64	LCPI7_1(%rip), %zmm1    ## zmm1 = [0,3,4,1,2,10,7,6,9,8,5,13,14,11,12,15]
	vmovdqa64	LCPI7_2(%rip), %zmm2    ## zmm2 = [0,1,2,4,3,9,10,8,7,5,6,12,11,13,14,15]
	movw	$26264, %r11w                   ## imm = 0x6698
	movw	$5904, %cx                      ## imm = 0x1710
	movw	$-21846, %dx                    ## imm = 0xAAAA
	vmovdqa64	LCPI7_3(%rip), %zmm3    ## zmm3 = [0,1,2,4,3,6,5,8,7,10,9,12,11,13,14,15]
	movw	$5456, %ax                      ## imm = 0x1550
	.p2align	4, 0x90
LBB7_2:                                 ## =>This Inner Loop Header: Depth=1
	vmovdqu64	(%rdi), %zmm4
	vpermq	$78, %zmm4, %zmm5               ## zmm5 = zmm4[2,3,0,1,6,7,4,5]
	vpminsd	%zmm5, %zmm4, %zmm6
	vpmaxsd	%zmm5, %zmm4, %zmm4
	kmovd	%r8d, %k1
	vmovdqa64	%zmm4, %zmm6 {%k1}
	vshufi64x2	$78, %zmm6, %zmm6, %zmm4 ## zmm4 = zmm6[4,5,6,7,0,1,2,3]
	vpminsd	%zmm4, %zmm6, %zmm5
	vpmaxsd	%zmm4, %zmm6, %zmm4
	vshufi64x2	$228, %zmm4, %zmm5, %zmm4 ## zmm4 = zmm5[0,1,2,3],zmm4[4,5,6,7]
	vpshufd	$78, %zmm4, %zmm5               ## zmm5 = zmm4[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm5, %zmm4, %zmm6
	vpmaxsd	%zmm5, %zmm4, %zmm4
	kmovd	%r9d, %k1
	vmovdqa64	%zmm4, %zmm6 {%k1}
	vpermd	%zmm6, %zmm0, %zmm4
	vpminsd	%zmm4, %zmm6, %zmm5
	kmovd	%r10d, %k2
	vpmaxsd	%zmm4, %zmm6, %zmm5 {%k2}
	vpermd	%zmm5, %zmm1, %zmm4
	vpminsd	%zmm4, %zmm5, %zmm6
	kmovd	%r11d, %k2
	vpmaxsd	%zmm4, %zmm5, %zmm6 {%k2}
	vpermd	%zmm6, %zmm2, %zmm4
	vpminsd	%zmm4, %zmm6, %zmm5
	kmovd	%ecx, %k2
	vpmaxsd	%zmm4, %zmm6, %zmm5 {%k2}
	vpshufd	$27, %zmm5, %zmm4               ## zmm4 = zmm5[3,2,1,0,7,6,5,4,11,10,9,8,15,14,13,12]
	vpminsd	%zmm4, %zmm5, %zmm6
	vpmaxsd	%zmm4, %zmm5, %zmm4
	vmovdqa64	%zmm4, %zmm6 {%k1}
	vpshufd	$177, %zmm6, %zmm4              ## zmm4 = zmm6[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm4, %zmm6, %zmm5
	kmovd	%edx, %k1
	vpmaxsd	%zmm4, %zmm6, %zmm5 {%k1}
	vpermd	%zmm5, %zmm3, %zmm4
	vpminsd	%zmm4, %zmm5, %zmm6
	kmovd	%eax, %k1
	vpmaxsd	%zmm4, %zmm5, %zmm6 {%k1}
	vmovdqu64	%zmm6, (%rdi)
	addq	$64, %rdi
	decq	%rsi
	jne	LBB7_2
LBB7_3:
	popq	%rbp
	vzeroupper
	retq
	.cfi_endproc
                                        ## -- End function
.subsections_via_symbols
