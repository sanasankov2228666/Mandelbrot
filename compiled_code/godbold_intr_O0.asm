mandelbrot(float, float, float):
        push    rbp
        sub     rsp, 1312                               ; big stack params in stack not in regs
        lea     rbp, 128[rsp]                           
        vmovss  DWORD PTR 1200[rbp], xmm0
        vmovss  DWORD PTR 1208[rbp], xmm1
        vmovss  DWORD PTR 1216[rbp], xmm2
        lea     rax, 1184[rbp]
        sub     rax, 1312
        add     rax, 63
        shr     rax, 6
        sal     rax, 6
        vmovss  xmm1, DWORD PTR 1200[rbp]               ; mem
        vmovss  xmm0, DWORD PTR .LC3[rip]
        vmulss  xmm1, xmm1, xmm0
        vmovss  xmm0, DWORD PTR .LC4[rip]
        vdivss  xmm0, xmm0, xmm1
        vmovss  DWORD PTR 1160[rbp], xmm0
        vmovss  xmm1, DWORD PTR 1200[rbp]
        vmovss  xmm0, DWORD PTR .LC5[rip]
        vmulss  xmm1, xmm1, xmm0
        vmovss  xmm0, DWORD PTR .LC6[rip]
        vdivss  xmm0, xmm0, xmm1
        vmovss  DWORD PTR 1156[rbp], xmm0
        vmovss  xmm0, DWORD PTR .LC7[rip]
        vmovss  DWORD PTR 1144[rbp], xmm0
        vbroadcastss    ymm0, DWORD PTR 1144[rbp]
        vmovaps YMMWORD PTR 960[rax], ymm0
        vxorps  xmm0, xmm0, xmm0
        vmovaps YMMWORD PTR 928[rax], ymm0
        mov     DWORD PTR 1180[rbp], 0
        jmp     .L6
.L40:
        vcvtsi2ss       xmm0, xmm0, DWORD PTR 1180[rbp]
        vmovss  xmm1, DWORD PTR .LC8[rip]
        vsubss  xmm0, xmm0, xmm1
        vmulss  xmm0, xmm0, DWORD PTR 1156[rbp]
        vmovss  xmm1, DWORD PTR 1216[rbp]
        vaddss  xmm0, xmm1, xmm0
        vmovss  DWORD PTR 1152[rbp], xmm0
        vmovss  xmm0, DWORD PTR 1152[rbp]
        vmovss  DWORD PTR 1140[rbp], xmm0
        vbroadcastss    ymm0, DWORD PTR 1140[rbp]
        vmovaps YMMWORD PTR 896[rax], ymm0
        mov     DWORD PTR 1176[rbp], 0
        jmp     .L8
.L39:
        vpxor   xmm0, xmm0, xmm0
        vmovdqa YMMWORD PTR 1152[rax], ymm0
        mov     DWORD PTR 1172[rbp], 0
        jmp     .L9
.L10:                                               ; in o3 is vpunpcklqdq
        mov     ecx, DWORD PTR 1176[rbp]
        mov     edx, DWORD PTR 1172[rbp]
        add     edx, ecx
        vcvtsi2ss       xmm0, xmm0, edx
        vmovss  xmm1, DWORD PTR .LC9[rip]
        vsubss  xmm0, xmm0, xmm1
        vmulss  xmm0, xmm0, DWORD PTR 1160[rbp]
        vaddss  xmm0, xmm0, DWORD PTR 1208[rbp]
        mov     edx, DWORD PTR 1172[rbp]
        movsx   rdx, edx
        vmovss  DWORD PTR 1152[rax+rdx*4], xmm0
        add     DWORD PTR 1172[rbp], 1
.L9:
        cmp     DWORD PTR 1172[rbp], 7
        jle     .L10
        lea     rdx, 1152[rax]
        mov     QWORD PTR 1128[rbp], rdx
        mov     rdx, QWORD PTR 1128[rbp]
        vmovups ymm0, YMMWORD PTR [rdx]
        vmovaps YMMWORD PTR 864[rax], ymm0
        vxorps  xmm0, xmm0, xmm0
        vmovaps YMMWORD PTR 1088[rax], ymm0
        vxorps  xmm0, xmm0, xmm0
        vmovaps YMMWORD PTR 1056[rax], ymm0
        vxorps  xmm0, xmm0, xmm0
        vmovaps YMMWORD PTR 1024[rax], ymm0
        vxorps  xmm0, xmm0, xmm0
        vmovaps YMMWORD PTR 992[rax], ymm0
        vxorps  xmm0, xmm0, xmm0
        vmovaps YMMWORD PTR 832[rax], ymm0
        mov     QWORD PTR 1120[rbp], 0
        movabs  rcx, 72340172838076673
        mov     QWORD PTR 1112[rbp], rcx
        mov     DWORD PTR 1168[rbp], 0
        jmp     .L17

.L37:                                           ; mandelbrot, a lot of appeals to memory

        vmovaps ymm0, YMMWORD PTR 1088[rax]
        vmovaps YMMWORD PTR 288[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 1056[rax]
        vmovaps YMMWORD PTR 256[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 288[rax]
        vmulps  ymm0, ymm0, YMMWORD PTR 256[rax]
        vmovaps YMMWORD PTR 832[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 832[rax]
        vmovaps YMMWORD PTR 352[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 832[rax]
        vmovaps YMMWORD PTR 320[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 352[rax]
        vaddps  ymm0, ymm0, YMMWORD PTR 320[rax]
        vmovaps ymm1, ymm0
        vmovaps ymm0, ymm1
        vmovaps YMMWORD PTR 416[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 896[rax]
        vmovaps YMMWORD PTR 384[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 416[rax]
        vaddps  ymm0, ymm0, YMMWORD PTR 384[rax]
        vmovaps YMMWORD PTR 1056[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 1024[rax]
        vmovaps YMMWORD PTR 480[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 992[rax]
        vmovaps YMMWORD PTR 448[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 480[rax]
        vsubps  ymm0, ymm0, YMMWORD PTR 448[rax]
        vmovaps ymm1, ymm0
        vmovaps ymm0, ymm1
        vmovaps YMMWORD PTR 544[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 864[rax]
        vmovaps YMMWORD PTR 512[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 544[rax]
        vaddps  ymm0, ymm0, YMMWORD PTR 512[rax]
        vmovaps YMMWORD PTR 1088[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 1088[rax]
        vmovaps YMMWORD PTR 608[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 1088[rax]
        vmovaps YMMWORD PTR 576[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 608[rax]
        vmulps  ymm0, ymm0, YMMWORD PTR 576[rax]
        vmovaps YMMWORD PTR 1024[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 1056[rax]
        vmovaps YMMWORD PTR 672[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 1056[rax]
        vmovaps YMMWORD PTR 640[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 672[rax]
        vmulps  ymm0, ymm0, YMMWORD PTR 640[rax]
        vmovaps YMMWORD PTR 992[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 1024[rax]
        vmovaps YMMWORD PTR 736[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 992[rax]
        vmovaps YMMWORD PTR 704[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 736[rax]
        vaddps  ymm0, ymm0, YMMWORD PTR 704[rax]
        vmovaps YMMWORD PTR 800[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 800[rax]
        vmovaps ymm1, YMMWORD PTR 960[rax]
        vcmpps  ymm0, ymm0, ymm1, 17
        vmovaps YMMWORD PTR 928[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 928[rax]
        vmovaps YMMWORD PTR 768[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 768[rax]
        vmovmskps       edx, ymm0
        nop
        mov     DWORD PTR 1148[rbp], edx
        cmp     DWORD PTR 1148[rbp], 0
        jne     .L27
        mov     eax, 2
        jmp     .L38

.L27:

        mov     DWORD PTR 1164[rbp], 0
        jmp     .L29
.L32:
        mov     edx, DWORD PTR 1164[rbp]
        movsx   rdx, edx
        movzx   edx, BYTE PTR 1112[rbp+rdx]
        test    dl, dl
        je      .L30
        mov     edx, DWORD PTR 1164[rbp]
        mov     r8d, DWORD PTR 1148[rbp]
        mov     ecx, edx
        sar     r8d, cl
        mov     edx, r8d
        and     edx, 1
        test    edx, edx
        je      .L31
        mov     edx, DWORD PTR 1164[rbp]
        movsx   rdx, edx
        movzx   edx, BYTE PTR 1120[rbp+rdx]
        add     edx, 1
        mov     ecx, edx
        mov     edx, DWORD PTR 1164[rbp]
        movsx   rdx, edx
        mov     BYTE PTR 1120[rbp+rdx], cl
        jmp     .L30
.L31:
        mov     edx, DWORD PTR 1164[rbp]
        movsx   rdx, edx
        mov     BYTE PTR 1112[rbp+rdx], 0
.L30:
        add     DWORD PTR 1164[rbp], 1
.L29:
        cmp     DWORD PTR 1164[rbp], 7
        jle     .L32
        vmovaps ymm0, YMMWORD PTR 1088[rax]
        vmovaps YMMWORD PTR 32[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 928[rax]
        vmovaps YMMWORD PTR [rax], ymm0
        vmovaps ymm0, YMMWORD PTR 32[rax]
        vandps  ymm0, ymm0, YMMWORD PTR [rax]
        vmovaps YMMWORD PTR 1088[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 1056[rax]
        vmovaps YMMWORD PTR 96[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 928[rax]
        vmovaps YMMWORD PTR 64[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 96[rax]
        vandps  ymm0, ymm0, YMMWORD PTR 64[rax]
        vmovaps YMMWORD PTR 1056[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 1024[rax]
        vmovaps YMMWORD PTR 160[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 928[rax]
        vmovaps YMMWORD PTR 128[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 160[rax]
        vandps  ymm0, ymm0, YMMWORD PTR 128[rax]
        vmovaps YMMWORD PTR 1024[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 992[rax]
        vmovaps YMMWORD PTR 224[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 928[rax]
        vmovaps YMMWORD PTR 192[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 224[rax]
        vandps  ymm0, ymm0, YMMWORD PTR 192[rax]
        nop
        vmovaps YMMWORD PTR 992[rax], ymm0
        add     DWORD PTR 1168[rbp], 1
.L17:
        cmp     DWORD PTR 1168[rbp], 255
        jle     .L37
        add     DWORD PTR 1176[rbp], 8
.L8:
        cmp     DWORD PTR 1176[rbp], 599
        jle     .L39
        add     DWORD PTR 1180[rbp], 1
.L6:
        cmp     DWORD PTR 1180[rbp], 399
        jle     .L40
        mov     eax, 1
.L38:
        add     rsp, 1312
        pop     rbp
        ret
.LC1:
        .long   -1090519040
.LC2:
        .long   1065353216
.LC3:
        .long   1142292480
.LC4:
        .long   1077936128
.LC5:
        .long   1137180672
.LC6:
        .long   1073741824
.LC7:
        .long   1082130432
.LC8:
        .long   1128792064
.LC9:
        .long   1133903872