mandelbrot():

        sub     rsp, 104        ; save regs memory

        movaps  XMMWORD PTR 16[rsp], xmm6       ; save regs
        movaps  XMMWORD PTR 32[rsp], xmm7
        movaps  XMMWORD PTR 48[rsp], xmm8
        movaps  XMMWORD PTR 64[rsp], xmm9
        movaps  XMMWORD PTR 80[rsp], xmm10

        movss   xmm7, DWORD PTR .LC4[rip]       ; xmm7 = 4.0
        xor     r8d, r8d                        ; r8d = 0
        movss   xmm10, DWORD PTR .LC1[rip]      ; xmm10 = 300.0
        movss   xmm8, DWORD PTR .LC2[rip]       ; xmm8 = 0.005
        movss   xmm9, DWORD PTR .LC3[rip]       ; xmm9 = 0.5
        mov     DWORD PTR 12[rsp], 0            ; 12[rsp] = 0
.L2:
        pxor    xmm6, xmm6                      ; xmm6 = 0
        xor     edx, edx                        ; edx = 0
        cvtsi2ss        xmm6, r8d               ; xmm6 = (float) r8d = yp
        subss   xmm6, DWORD PTR .LC5[rip]       ; xmm6 = (yp - WINDOW_H / 2.0f)
        mulss   xmm6, xmm8                      ; xmm6 = (yp - WINDOW_H / 2.0f) * dy = cy
.L6:
        pxor    xmm5, xmm5                      ; xmm5 = 0
        pxor    xmm3, xmm3                      ; xmm3 = 0
        xor     eax, eax                        ; eax  = 0
        cvtsi2ss        xmm5, edx               ; xmm5 = xp
        movaps  xmm2, xmm3                      ; xmm2 = 0
        movaps  xmm1, xmm3                      ; xmm1 = 0   
        movaps  xmm0, xmm3                      ; xmm0 = 0
        subss   xmm5, xmm10                     ; xmm5 = 
        mulss   xmm5, xmm8                      ; xmm5 = 0.005
        subss   xmm5, xmm9                      ; 
        jmp     .L5

.L12: 

        cmp     eax, 256                        ;
        je      .L3

.L5:                                            ; while (zxpw2 + zypw2 < 4 && iter < 256)

        addss   xmm0, xmm0                      ; reg calcs 
        subss   xmm2, xmm3
        add     eax, 1
        mulss   xmm1, xmm0
        addss   xmm2, xmm5
        movaps  xmm0, xmm2
        mulss   xmm2, xmm2
        addss   xmm1, xmm6
        movaps  xmm3, xmm1
        mulss   xmm3, xmm1
        movaps  xmm4, xmm2
        addss   xmm4, xmm3
        comiss  xmm7, xmm4
        ja      .L12                            ; 

.L3:                                            ; end func

        mov     ecx, DWORD PTR 12[rsp]
        add     edx, 1
        add     eax, ecx
        mov     DWORD PTR 12[rsp], eax
        cmp     edx, 600
        jne     .L6
        add     r8d, 1
        cmp     r8d, 400
        jne     .L2
        mov     eax, DWORD PTR 12[rsp]
        movaps  xmm6, XMMWORD PTR 16[rsp]
        movaps  xmm7, XMMWORD PTR 32[rsp]
        movaps  xmm8, XMMWORD PTR 48[rsp]
        movaps  xmm9, XMMWORD PTR 64[rsp]
        movaps  xmm10, XMMWORD PTR 80[rsp]
        mov     DWORD PTR 12[rsp], eax
        add     rsp, 104
        ret

main:

        sub     rsp, 40
        call    __main
        mov     r9d, 20

.L14:

        call    mandelbrot()
        call    mandelbrot()
        sub     r9d, 2
        jne     .L14
        xor     eax, eax
        add     rsp, 40
        ret

.LC1:
        .long   1133903872
.LC2:
        .long   1000593162
.LC3:
        .long   1056964608
.LC4:
        .long   1082130432
.LC5:
        .long   1128792064