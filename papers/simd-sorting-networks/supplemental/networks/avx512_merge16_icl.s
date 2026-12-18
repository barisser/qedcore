	.section	__TEXT,__text,regular,pure_instructions
	.build_version macos, 13, 3	sdk_version 13, 3
	.section	__TEXT,__const
	.p2align	6                               ## -- Begin function _Z29merge16_avx512_bitonic_4stageDv8_x
LCPI0_0:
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
	.globl	__Z29merge16_avx512_bitonic_4stageDv8_x
	.p2align	4, 0x90
__Z29merge16_avx512_bitonic_4stageDv8_x: ## @_Z29merge16_avx512_bitonic_4stageDv8_x
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	vmovdqa64	LCPI0_0(%rip), %zmm1    ## zmm1 = [15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,0]
	vpermd	%zmm0, %zmm1, %zmm1
	vpminsd	%zmm1, %zmm0, %zmm2
	vpmaxsd	%zmm1, %zmm0, %zmm0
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
	.section	__TEXT,__const
	.p2align	6                               ## -- Begin function _Z29merge16_avx512_oddeven_4stageDv8_x
LCPI1_0:
	.quad	0                               ## 0x0
	.quad	2                               ## 0x2
	.quad	1                               ## 0x1
	.quad	4                               ## 0x4
	.quad	3                               ## 0x3
	.quad	6                               ## 0x6
	.quad	5                               ## 0x5
	.quad	7                               ## 0x7
LCPI1_1:
	.long	0                               ## 0x0
	.long	2                               ## 0x2
	.long	1                               ## 0x1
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
	.long	14                              ## 0xe
	.long	13                              ## 0xd
	.long	15                              ## 0xf
	.section	__TEXT,__text,regular,pure_instructions
	.globl	__Z29merge16_avx512_oddeven_4stageDv8_x
	.p2align	4, 0x90
__Z29merge16_avx512_oddeven_4stageDv8_x: ## @_Z29merge16_avx512_oddeven_4stageDv8_x
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	vshufi64x2	$78, %zmm0, %zmm0, %zmm1 ## zmm1 = zmm0[4,5,6,7,0,1,2,3]
	vpminsd	%zmm1, %zmm0, %zmm2
	vpmaxsd	%zmm1, %zmm0, %zmm0
	vshufi64x2	$228, %zmm0, %zmm2, %zmm0 ## zmm0 = zmm2[0,1,2,3],zmm0[4,5,6,7]
	vshufi64x2	$216, %zmm0, %zmm0, %zmm1 ## zmm1 = zmm0[0,1,4,5,2,3,6,7]
	vpminsd	%zmm1, %zmm0, %zmm2
	vpmaxsd	%zmm1, %zmm0, %zmm0
	movb	$48, %al
	kmovd	%eax, %k1
	vmovdqa64	LCPI1_0(%rip), %zmm1    ## zmm1 = [0,2,1,4,3,6,5,7]
	vmovdqa64	%zmm0, %zmm2 {%k1}
	vpermq	%zmm2, %zmm1, %zmm0
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	movb	$84, %al
	kmovd	%eax, %k1
	vmovdqa64	%zmm0, %zmm1 {%k1}
	vmovdqa64	LCPI1_1(%rip), %zmm0    ## zmm0 = [0,2,1,4,3,6,5,8,7,10,9,12,11,14,13,15]
	vpermd	%zmm1, %zmm0, %zmm2
	vpminsd	%zmm2, %zmm1, %zmm0
	movw	$21844, %ax                     ## imm = 0x5554
	kmovd	%eax, %k1
	vpmaxsd	%zmm2, %zmm1, %zmm0 {%k1}
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
	.section	__TEXT,__const
	.p2align	6                               ## -- Begin function _Z33merge4x4_16_avx512_bitonic_7stageDv8_x
LCPI2_0:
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
LCPI2_1:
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
	.globl	__Z33merge4x4_16_avx512_bitonic_7stageDv8_x
	.p2align	4, 0x90
__Z33merge4x4_16_avx512_bitonic_7stageDv8_x: ## @_Z33merge4x4_16_avx512_bitonic_7stageDv8_x
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	vmovdqa64	LCPI2_0(%rip), %zmm1    ## zmm1 = [7,6,5,4,3,2,1,0,15,14,13,12,11,10,9,8]
	vpermd	%zmm0, %zmm1, %zmm1
	vpminsd	%zmm1, %zmm0, %zmm2
	vpmaxsd	%zmm1, %zmm0, %zmm0
	movb	$-52, %al
	kmovd	%eax, %k1
	vmovdqa64	%zmm0, %zmm2 {%k1}
	vpshufd	$78, %zmm2, %zmm0               ## zmm0 = zmm2[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	movb	$-86, %al
	kmovd	%eax, %k2
	vmovdqa64	%zmm0, %zmm1 {%k2}
	vpshufd	$177, %zmm1, %zmm0              ## zmm0 = zmm1[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm0, %zmm1, %zmm2
	movw	$-21846, %ax                    ## imm = 0xAAAA
	kmovd	%eax, %k3
	vpmaxsd	%zmm0, %zmm1, %zmm2 {%k3}
	vmovdqa64	LCPI2_1(%rip), %zmm0    ## zmm0 = [15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,0]
	vpermd	%zmm2, %zmm0, %zmm0
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	vshufi64x2	$228, %zmm0, %zmm1, %zmm2 ## zmm2 = zmm1[0,1,2,3],zmm0[4,5,6,7]
	vshufi64x2	$177, %zmm0, %zmm1, %zmm0 ## zmm0 = zmm1[2,3,0,1],zmm0[6,7,4,5]
	vpminsd	%zmm0, %zmm2, %zmm1
	vpmaxsd	%zmm0, %zmm2, %zmm0
	vmovdqa64	%zmm0, %zmm1 {%k1}
	vpshufd	$78, %zmm1, %zmm0               ## zmm0 = zmm1[2,3,0,1,6,7,4,5,10,11,8,9,14,15,12,13]
	vpminsd	%zmm0, %zmm1, %zmm2
	vpmaxsd	%zmm0, %zmm1, %zmm0
	vmovdqa64	%zmm0, %zmm2 {%k2}
	vpshufd	$177, %zmm2, %zmm1              ## zmm1 = zmm2[1,0,3,2,5,4,7,6,9,8,11,10,13,12,15,14]
	vpminsd	%zmm1, %zmm2, %zmm0
	vpmaxsd	%zmm1, %zmm2, %zmm0 {%k3}
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
.subsections_via_symbols
