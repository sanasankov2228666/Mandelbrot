mandelbrot(float, float, float):

        ; ========== save regs ============

        sub     rsp, 152
        vmovaps XMMWORD PTR [rsp], xmm6
        vmovaps XMMWORD PTR 16[rsp], xmm7
        vmovaps XMMWORD PTR 32[rsp], xmm8
        vmovaps XMMWORD PTR 48[rsp], xmm9
        vmovaps XMMWORD PTR 64[rsp], xmm10
        vmovaps XMMWORD PTR 80[rsp], xmm11
        vmovaps XMMWORD PTR 96[rsp], xmm12
        vmovaps XMMWORD PTR 112[rsp], xmm13
        vmovaps XMMWORD PTR 128[rsp], xmm14

        vmovss  xmm8, DWORD PTR .LC3[rip]           ; xmm8 = 2.0
        vxorps  xmm7, xmm7, xmm7                    ; xmm7 = 0.0
        xor     r9d, r9d                            ; r9d  = 0

        vbroadcastss    ymm10, DWORD PTR .LC6[rip]  ; ymm10_vect  = (-300 , -300  ... )
        vshufps xmm6, xmm1, xmm1, 0                 ; xmm6 = vect = (cntrx, cntrx ... ) 4

        vmovaps xmm9, xmm2                          ; xmm9 = xmm2
        vmovss  xmm2, DWORD PTR .LC1[rip]           ; xmm2 = 400.0f
        vinsertf128     ymm6, ymm6, xmm6, 1         ; ymm6 = vect = (cntrx, cntrx ... ) 8

        vmulss  xmm1, xmm0, DWORD PTR .LC0[rip]     ; xmm1 = scale * 600.0f
        vmulss  xmm0, xmm0, DWORD PTR .LC2[rip]     ; xmm0 = sclae * 400.0f

        vdivss  xmm2, xmm2, xmm1                    ; xmm2 = (xmm2 = 400.0f) * xmm1
        vbroadcastss    ymm1, DWORD PTR .LC8[rip]   ; ymm1_vect = (4, 4 ,4 ...)
        vdivss  xmm8, xmm8, xmm0                    ; ymm8 = xmm8 / xmm0
        vshufps xmm2, xmm2, xmm2, 0                 ; xmm2_vect   = (400.0f, 400.0f, ...) 4 
        vinsertf128     ymm2, ymm2, xmm2, 1         ; ymm2 = vect = (400.0f, 400.0f, ...) 8

.L7:                                                ; loop y 

        vcvtsi2ss       xmm5, xmm7, r9d             ; xmm5 = [(float)y, 0, 0, 0] 
        vsubss  xmm5, xmm5, DWORD PTR .LC4[rip]     ; xmm5 = xmm5 - 200 - > (y - wibdow_h/2)
        xor     ecx, ecx                            ; ecx = 0
        vmulss  xmm5, xmm5, xmm8                    ; xmm5 = xmm5 * dy
        vaddss  xmm5, xmm5, xmm9                    ; xmm5 = xmm5 + cntry
        vshufps xmm5, xmm5, xmm5, 0                 ; xmm5_vect   = (cy, cy, ...) 4 
        vinsertf128     ymm5, ymm5, xmm5, 1         ; xmm5_vect   = (cy, cy, ...) 8

.L6:                                                ; loop x    

        lea     r10d, 6[rcx]                        ; r10d = x + 6
        lea     r11d, 4[rcx]                        ; r11d = x + 4

        vmovd   xmm4, r10d                          ; xmm4 [  0  ][  0  ][  0  ][  6 + x  ]
        vmovd   xmm0, r11d                          ; xmm0 [  0  ][  0  ][  0  ][  4 + x  ]

        lea     r8d, 5[rcx]                         ; r8d  = x + 5
        lea     r10d, 7[rcx]                        ; r10d = x + 7
        lea     edx, 2[rcx]                         ; edx  = x + 2

        vpinsrd xmm0, xmm0, r8d,  1                 ; xmm0 = [  0  ][  0  ][  5 + x  ][  4 + x  ]
        vpinsrd xmm4, xmm4, r10d, 1                 ; xmm4 = [  0  ][  0  ][  7 + x  ][  6 + x  ]

        lea     eax, 1[rcx]                         ; eax = x + 1
        vmovd   xmm3, edx                           ; xmm3 [  0  ][  0  ][  0  ][  x + 2 ]
        vpunpcklqdq     xmm0, xmm0, xmm4            ; xmm0 [  7 + x  ][  6 + x  ][  5 + x  ][  4 + x  ]

        lea     edx, 3[rcx]                         ; edx = x + 3
        vmovd   xmm4, ecx                           ; xmm4 [  0  ][  0  ][  7 + x  ][  x  ]
        vpinsrd xmm3, xmm3, edx, 1                  ; xmm3 [  0  ][  0  ][  x + 3  ][  x + 2  ]
        vpinsrd xmm4, xmm4, eax, 1                  ; xmm4 [  0  ][  0  ][  x + 1  ][  x  ]

        mov     eax, 256                            

        vpunpcklqdq     xmm4, xmm4, xmm3            ; xmm4 [  3 + x  ][  2 + x  ][  1 + x  ][  0 + x  ]
        vxorps  xmm3, xmm3, xmm3                    ; xmm3 = 0
        vinsertf128     ymm4, ymm4, xmm0, 0x1       ; ymm4 vect 8, 7 , ... 0 | + x

        vmovaps ymm12, ymm3                         ; ymm12 = vect 0 x 8
        vmovaps ymm0, ymm3                          ; ymm0  = vect 0 x 8

        vcvtdq2ps       ymm4, ymm4                  ; ymm4 vect (float) 8, 7 , ... 0 | + x
        vaddps  ymm4, ymm4, ymm10                   ; ymm4 = cx_vect[i] = (x + i - WINDOW_L / 2.0f)
        vmovaps ymm14, ymm3                         ; ymm14 = vect 0 x 8
        vmulps  ymm4, ymm4, ymm2                    
        vaddps  ymm4, ymm4, ymm6                    ; ymm4 = cx_vect[i] = (x + i - WINDOW_L / 2.0f) * dx + cntrx
        jmp     .L5

.L13:

        vandps  ymm14, ymm3, ymm11                  ; 
        vandps  ymm0, ymm0, ymm11
        vandps  ymm12, ymm12, ymm11
        vandps  ymm3, ymm13, ymm11
        sub     eax, 1
        je      .L12

.L5:

        vmulps  ymm0, ymm14, ymm0                   ; ymm0 = zx * zy
        vsubps  ymm3, ymm12, ymm3                   ; ymm3 = zx^2 - zy^2
        vaddps  ymm3, ymm3, ymm4                    ; ymm3 = zx^2 - zy^2 + cy = zy
        vaddps  ymm0, ymm0, ymm0                    ; ymm0 = 2 * zx * zy
        vmulps  ymm12, ymm3, ymm3                   ; ymm12 = zy^2
        vaddps  ymm0, ymm0, ymm5                    ; ymm0 = 2 * zx * zy + cy
        vmulps  ymm13, ymm0, ymm0                   ; ymm13 = zx^2
        vaddps  ymm11, ymm12, ymm13                 ; ymm11 = zx^2 + zy^2
        
        vcmpps  ymm11, ymm11, ymm1, 17              ; mask = _mm256_cmp_ps (r2, four, _CMP_LT_OQ);
        vmovmskps       edx, ymm11                  ; int mask_byte = _mm256_movemask_ps (mask);
        test    edx, edx                            ; if (mask_byte == 0) break; 
        jne     .L13
        mov     eax, 2

.L3:    ; end func

        vzeroupper
        vmovaps xmm6, XMMWORD PTR [rsp]
        vmovaps xmm7, XMMWORD PTR 16[rsp]
        vmovaps xmm8, XMMWORD PTR 32[rsp]
        vmovaps xmm9, XMMWORD PTR 48[rsp]
        vmovaps xmm10, XMMWORD PTR 64[rsp]
        vmovaps xmm11, XMMWORD PTR 80[rsp]
        vmovaps xmm12, XMMWORD PTR 96[rsp]
        vmovaps xmm13, XMMWORD PTR 112[rsp]
        vmovaps xmm14, XMMWORD PTR 128[rsp]
        add     rsp, 152
        ret

.L12:

        add     ecx, 8
        cmp     ecx, 600
        jne     .L6
        add     r9d, 1
        cmp     r9d, 400
        jne     .L7
        mov     eax, 1
        jmp     .L3

; =================================== const ====================================

.LC0:
        .long   1142292480
.LC1:
        .long   1077936128
.LC2:
        .long   1137180672
.LC3:
        .long   1073741824
.LC4:
        .long   1128792064
.LC6:
        .long   -1013579776
.LC8:
        .long   1082130432