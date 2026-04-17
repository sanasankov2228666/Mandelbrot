#include <stdio.h>
#include <immintrin.h>
#include <math.h>

#define WINDOW_L    600
#define WINDOW_H    400
#define MAX_RADIUS  4
#define FRAMES      20

int a = 5;

void mandelbrot(void);

int main(void)
{
    for (int i = 0; i < FRAMES; i++)
        mandelbrot();

    return 0;
}

void mandelbrot(void)
{
    float dx = 3.0f / (WINDOW_L);
    float dy = 2.0f / (WINDOW_H);

    __m256 four = _mm256_set1_ps(4.0f);
    __m256 one  = _mm256_set1_ps(1.0f);

    float v_offsets[8] = {0.0f, 1.0f, 2.0f, 3.0f, 4.0f, 5.0f, 6.0f, 7.0f};
    __m256 offsets = _mm256_loadu_ps(v_offsets);
    offsets = _mm256_mul_ps(offsets, _mm256_set1_ps(dx));

    for (int y = 0; y < WINDOW_H; y++)
    {
        float c_y = (y - WINDOW_H / 2.0f) * dy;
        __m256 cy = _mm256_set1_ps(c_y);

        for (int x = 0; x < WINDOW_L; x = x + 8)
        {
            float base_x = (x - WINDOW_L / 2.0f) * dx;
            __m256 cx = _mm256_add_ps(_mm256_set1_ps(base_x), offsets);

            __m256 zx   = _mm256_setzero_ps();
            __m256 zy   = _mm256_setzero_ps();
            __m256 zx2  = _mm256_setzero_ps();
            __m256 zy2  = _mm256_setzero_ps();
            __m256 zxzy = _mm256_setzero_ps();

            __m256 iters = _mm256_setzero_ps();

            for (int iter = 0; iter < 256; iter++)
            {
                zxzy = _mm256_mul_ps(zx, zy);
                zy   = _mm256_add_ps(_mm256_add_ps(zxzy, zxzy), cy);
                zx   = _mm256_add_ps(_mm256_sub_ps(zx2, zy2), cx);

                zx2  = _mm256_mul_ps(zx, zx);
                zy2  = _mm256_mul_ps(zy, zy);

                __m256 r2 = _mm256_add_ps(zx2, zy2);

                __m256 mask = _mm256_cmp_ps(r2, four, _CMP_LT_OQ);
                int mask_byte = _mm256_movemask_ps(mask);
                if (mask_byte == 0) break;

                mask = _mm256_cmp_ps(r2, four, _CMP_LT_OQ);

                __m256 to_add = _mm256_and_ps(mask, one);
                iters = _mm256_add_ps(iters, to_add);
                a++;
            }
        }
    }
}