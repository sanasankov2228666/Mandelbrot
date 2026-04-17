main:
        push    rbp
        mov     rbp, rsp
        sub     rsp, 48

        call    __main

        mov     DWORD PTR -4[rbp], 0
        jmp     .L2 ; go loop

.L3:

        call    mandelbrot()
        add     DWORD PTR -4[rbp], 1

.L2:

        cmp     DWORD PTR -4[rbp], 19   ; i counter 
        jle     .L3
        mov     eax, 0      ; return val
        add     rsp, 48 
        pop     rbp
        ret

mandelbrot():

        push    rbp
        mov     rbp, rsp
        sub     rsp, 48

        movss   xmm0, DWORD PTR .LC0[rip]       ; xmm0 = 0,005
        movss   DWORD PTR -32[rbp], xmm0        ; stack param dx = [rbp - 32] = 0.005
        movss   xmm0, DWORD PTR .LC0[rip]       ; xmm0 = 0.005
        movss   DWORD PTR -36[rbp], xmm0        ; stack param dy = [rbp - 36] = 0.005

        mov     DWORD PTR -48[rbp], 0           ; -48[rbp] = 0 yp
        mov     DWORD PTR -4[rbp], 0            ; total_iters

        jmp     .L6

.L13:

        mov     DWORD PTR -8[rbp], 0            ; -8[rbp] = xp =0
        jmp     .L7

.L12:

        pxor    xmm0, xmm0                      ; xmm0 = 0

        cvtsi2ss  xmm0, DWORD PTR -8[rbp]       ; xmm0 = (float) xp
        movss   xmm1, DWORD PTR .LC1[rip]       ; xmm1 = 300.0
        subss   xmm0, xmm1                      ; xmm0 = xp - 300.0
        mulss   xmm0, DWORD PTR -32[rbp]        ; xmm0 = (xp - 300.0)*dx
        movss   xmm1, DWORD PTR .LC2[rip]       ; xmmm1 = 0,5
        subss   xmm0, xmm1                      ; xmm0 = (xp - 300.0)*dx - 0.5
        movss   DWORD PTR -40[rbp], xmm0        ; save cx = -40[rbp]

        pxor    xmm0, xmm0                      ; xmm0 = 0
        cvtsi2ss  xmm0, DWORD PTR -4[rbp]       ; xmm0 = (float) yp
        movss   xmm1, DWORD PTR .LC3[rip]       ; xmm1 = 200.0
        subss   xmm0, xmm1                      ; xmm0 = yp - 200.0
        movss   xmm1, DWORD PTR -36[rbp]        ; xmm1 = dy
        mulss   xmm0, xmm1                      ; xmm0 = (yp - 200.0) * dy
        movss   DWORD PTR -44[rbp], xmm0        ; save cy = -44[rbp]

        pxor    xmm0, xmm0                      ; xmm0 = 0
        movss   DWORD PTR -12[rbp], xmm0        ; zx = -12[rbp] = 0
        pxor    xmm0, xmm0                      ; xmm0 = 0
        movss   DWORD PTR -16[rbp], xmm0        ; zy -12[rbp] = 0
        pxor    xmm0, xmm0                       
        movss   DWORD PTR -20[rbp], xmm0        ; zxpw2 = -20[rbp] = 0
        pxor    xmm0, xmm0
        movss   DWORD PTR -24[rbp], xmm0        ; zypw2 = -24[rbp] = 0
        mov     DWORD PTR -28[rbp], 0           ; iter = 0 = -28[rbp]
        jmp     .L8

.L11:   ; while (zxpw2 + zypw2 < 4 && iter < 256)

        movss   xmm0, DWORD PTR -12[rbp]
        addss   xmm0, xmm0
        mulss   xmm0, DWORD PTR -16[rbp]
        movss   xmm1, DWORD PTR -44[rbp]
        addss   xmm0, xmm1
        movss   DWORD PTR -16[rbp], xmm0
        movss   xmm0, DWORD PTR -20[rbp]
        subss   xmm0, DWORD PTR -24[rbp]
        movss   xmm1, DWORD PTR -40[rbp]
        addss   xmm0, xmm1
        movss   DWORD PTR -12[rbp], xmm0
        movss   xmm0, DWORD PTR -12[rbp]
        mulss   xmm0, xmm0
        movss   DWORD PTR -20[rbp], xmm0
        movss   xmm0, DWORD PTR -16[rbp]
        mulss   xmm0, xmm0
        movss   DWORD PTR -24[rbp], xmm0
        add     DWORD PTR -28[rbp], 1

.L8:

        movss   xmm0, DWORD PTR -20[rbp]        ; xmm0 = zxpw2
        movaps  xmm1, xmm0                      ; xmm1 = zypw2
        addss   xmm1, DWORD PTR -24[rbp]        ; xmm1 = zypw2 + zxpw2
        movss   xmm0, DWORD PTR .LC5[rip]       ; xmm0 = 4

        comiss  xmm0, xmm1              
        jbe     .L9                             ; 

        cmp     DWORD PTR -28[rbp], 255         ; if iter < 256
        jle     .L11

.L9:

        mov     edx, DWORD PTR -48[rbp]
        mov     eax, DWORD PTR -28[rbp]
        add     eax, edx
        mov     DWORD PTR -48[rbp], eax
        add     DWORD PTR -8[rbp], 1

.L7:            

        cmp     DWORD PTR -8[rbp], 599              ; for (int xp = 0; xp < WINDOW_L; xp++)
        jle     .L12
        add     DWORD PTR -4[rbp], 1

.L6:

        cmp     DWORD PTR -4[rbp], 399              ; for (int yp = 0; yp < WINDOW_H; yp++)
        jle     .L13
        mov     eax, DWORD PTR -48[rbp]
        mov     DWORD PTR -48[rbp], eax
        nop
        add     rsp, 48
        pop     rbp
        ret
.LC0:
        .long   1000593162
.LC1:
        .long   1133903872
.LC2:
        .long   1056964608
.LC3:
        .long   1128792064
.LC5:
        .long   1082130432