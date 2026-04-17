# Оптимизации множества Мандельброта

## Рассмотрим варианты реализаций

- **Стандартный подход**

Вычисления выполняются по отдельности для кажой точки. Как только `|Z| > 2`, мы сразу прерываем внутренний цикл.

- **Векторизация через массивы**

Координаты хранятся не как отдельные переменные `x` и `y`, а как массивы по 8 значений. Обработка идёт не по одному пикселю за раз, а пачками по 8.

- **Реализация через интринсики**

Вместо обычных переменных используем вектора `__m256d` и работаем с ними через функции типа `_mm256_add_pd`, `_mm256_mul_pd`, `_mm256_cmp_pd`. Одна такая инструкция обрабатывает сразу 8 координат.

### Условия проведения тестов

Измерения производительности проводятся с помощью программы Hyperfine в двух режимах работы компилятора:

1. Без флагов оптимизации (`-O0`)
2. С максимальной оптимизацией (`-O3`)

Один тест включает в себя:

- 3 прогона программы для прогрева
- 20 основных прогонов для замера среднего времени

Для каждой реализации и каждого уровня оптимизации (`-O0`, `-O3`) будет проведено **по 5 таких тестов**.

**Контроль температуры:** во время всех измерений температура процессора не превышала 80°C (средняя 66–75°C), троттлинг отсутствовал.

## Результаты тестов

| no_opt O0 (c) | no_opt O3 (мс) | vect_opt O0 (c) | vect_opt O3 (мс) | intr_opt O0 (c) | intr_opt O3 (мс) |
|:-------------:|:--------------:|:---------------:|:----------------:|:---------------:|:----------------:|
| 1.464 ± 0.014 | 750.5 ± 4.5 | 2.675 ± 0.017 | 406.1 ± 4.9 | 518.8 ± 3.0 | 116.5 ± 2.5 |
| 1.462 ± 0.016 | 745.4 ± 4.2 | 2.677 ± 0.015 | 408.8 ± 4.2 | 519.7 ± 4.2 | 114.4 ± 1.5 |
| 1.449 ± 0.005 | 739.8 ± 3.6 | 2.673 ± 0.014 | 405.9 ± 2.5 | 518.4 ± 3.6 | 115.1 ± 2.4 |
| 1.448 ± 0.004 | 739.3 ± 2.6 | 2.684 ± 0.013 | 407.1 ± 3.5 | 517.2 ± 6.4 | 115.7 ± 1.7 |
| 1.446 ± 0.004 | 739.0 ± 2.0 | 2.699 ± 0.019 | 404.9 ± 2.6 | 520.3 ± 4.1 | 116.7 ± 3.1 |

### Результаты

| Сравнение | Эффект |
|:----------|:------:|
| intr `-O3` / std `-O0` | ускорение  **12.5x** |
| intr `-O3` / std `-O3` | ускорение  **6.5x**  |
| intr `-O0` / std `-O0` | ускорение  **2.8x**  |
| intr `-O0` / std `-O3` | ускорение  **1.4x**  |
| vect `-O3` / std `-O0` | ускорение  **2.6x**  |
| vect `-O3` / std `-O3` | ускорение  **1.8x**  |
| vect `-O0` / std `-O0` | замедление **1.8x**  |
| vect `-O0` / std `-O3` | замедление **3.6x**  |
| std `-O3`  / std `-O0` | ускорение  **2x**    |

<br>

<div align="center">

![Демонстрация работы](gist.png)
### Гистограмма показывающая ускорения относительно no_opt O0.

</div>

<br>

<div align="center">

![Демонстрация работы](gistO3.png)
### Гистограмма показывающая ускорения относительно no_opt O3.

</div>

<br>

## Анализ резултатов

Рассмотрим как O3 меняет код реализации с интринсиками.

```asm
ЦИКЛ ВЫЧИЛЕНИЙ БЕЗ O3:

        vmovaps ymm0, YMMWORD PTR 1088[rax]
        vmovaps YMMWORD PTR 288[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 1056[rax]
        vmovaps YMMWORD PTR 256[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 288[rax]
        vmulps  ymm0, ymm0, YMMWORD PTR 256[rax]

        ... 60 строк кода

        vmovaps ymm0, YMMWORD PTR 800[rax]
        vmovaps ymm1, YMMWORD PTR 960[rax]
        vcmpps  ymm0, ymm0, ymm1, 17
        vmovaps YMMWORD PTR 928[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 928[rax]
        vmovaps YMMWORD PTR 768[rax], ymm0
        vmovaps ymm0, YMMWORD PTR 768[rax]
        vmovmskps       edx, ymm0
```

``` asm
ЦИКЛ ВЫЧИЛЕНИЙ С O3:

    vmulps  ymm0, ymm14, ymm0
    vsubps  ymm3, ymm12, ymm3
    vaddps  ymm3, ymm3, ymm4
    vaddps  ymm0, ymm0, ymm0
    vmulps  ymm12, ymm3, ymm3
    vaddps  ymm0, ymm0, ymm5
    vmulps  ymm13, ymm0, ymm0
    vaddps  ymm11, ymm12, ymm13
    vcmpps  ymm11, ymm11, ymm1, 17
    vmovmskps edx, ymm11
    test    edx, edx
    jne     .L13
    mov     eax, 2
```
 - При компиляции с `-O3` все вычисления происходят с использованием регистров `ymm`. Это объясняет рост производительности.

- При компиляции с `-O0` цикл становится больше, так как каждая операция сопровождается сохранением результата в стек и последующей загрузкой обратно.


Рассмотрим как O3 меняет код стандартной реализации.

```asm
ЦИКЛ ВЫЧИЛЕНИЙ БЕЗ O3:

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
```

``` asm
ЦИКЛ ВЫЧИЛЕНИЙ С O3:

        addss   xmm0, xmm0 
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
        ja      .L12       
```
- При компиляции с `-O3` все вычисления происходят с использованием регистров `xmm`. Это объясняет рост производительности

- При компиляции с `-O0` цикл при вычислениях используется стек.

Рассмотрим векторную реализацию с `-O3`.

``` asm
ЦИКЛ ВЫЧИЛЕНИЙ С O3:

        add     ebx, 8
        add     esi, edx
        cmp     ebx, 600
        jne     .L4
        add     ecx, 1
        cmp     ecx, 400
        jne     .L5
        movaps  xmm6, XMMWORD PTR 112[rsp]
        mov     DWORD PTR a[rip], esi
        movaps  xmm7, XMMWORD PTR 128[rsp]
        movaps  xmm8, XMMWORD PTR 144[rsp]
        movaps  xmm9, XMMWORD PTR 160[rsp]
        movaps  xmm10, XMMWORD PTR 176[rsp]
        movaps  xmm11, XMMWORD PTR 192[rsp]
        movaps  xmm12, XMMWORD PTR 208[rsp]
        movaps  xmm13, XMMWORD PTR 224[rsp]
        movaps  xmm14, XMMWORD PTR 240[rsp]
        movaps  xmm15, XMMWORD PTR 256[rsp]
        add     rsp, 272
        pop     rbx
        pop     rsi
        pop     rdi
        ret
```
- При компиляции с `-O3` все вычисления с векторами проходят с использованием векторных операций. Это объясняет рост производительности относительно стандартной реализации.


## Вывод
Использование O3 и интрисиков при вычислениях значтельно повышает производительность.