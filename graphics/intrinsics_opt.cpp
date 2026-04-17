#include "TXLib.h"
#include <stdio.h>
#include <math.h>
#include <time.h>
#include <float.h>

#define WINDOW_L    600
#define WINDOW_H    400
#define MAX_RADIUS  4
#define FPS_SAMPLES 10
#define NDEBUG

void mandelbrot (RGBQUAD* vram, float scale, float cntrx, float cntry);

int main (void)
{
    _fpreset ();
    txCreateWindow (WINDOW_L, WINDOW_H);
    RGBQUAD* vram = txVideoMemory ();


    float scale = 1;
    float cntrx = -0.5;
    float cntry = 0;

    double frame_times[FPS_SAMPLES] = {0};
    int samples_collected = 0;

    while (!txGetAsyncKeyState (VK_ESCAPE))
    {
        clock_t frame_start = clock();

        txLock ();
        mandelbrot (vram, scale, cntrx, cntry);
        txUnlock ();
        
        clock_t frame_end = clock();
        double frame_ms = (double)(frame_end - frame_start) * 1000.0f / CLOCKS_PER_SEC;

        if (frame_ms < 1) frame_ms = 1;
        
        if (samples_collected < FPS_SAMPLES) 
        {
            frame_times[samples_collected] = frame_ms;
            samples_collected++;
        }

        else
        {
            double avg_frame_ms = 0;
            for (int i = 0; i < FPS_SAMPLES; i++)
            {
                avg_frame_ms += frame_times[i];
            }
            avg_frame_ms /= samples_collected;
            
            double avg_fps = 1000.0f / avg_frame_ms;
            
            samples_collected = 0;

            char title[64];
            snprintf(title, sizeof(title), "FPS: %.1f", avg_fps);
            SetWindowText(txWindow(), title);
        }

        if (txGetAsyncKeyState ('Q')) scale = scale*1.1f;
        if (txGetAsyncKeyState ('E')) scale = scale*0.9f;
        if (txGetAsyncKeyState ('A')) cntrx -= 0.1f / scale;
        if (txGetAsyncKeyState ('D')) cntrx += 0.1f / scale;
        if (txGetAsyncKeyState ('W')) cntry -= 0.1f / scale;
        if (txGetAsyncKeyState ('S')) cntry += 0.1f / scale;

        txSleep (0);
    }

    return 0;
}

void mandelbrot (RGBQUAD* vram, float scale, float cntrx, float cntry)
{
    float dx = 3.0f / (scale * WINDOW_L);
    float dy = 2.0f / (scale * WINDOW_H);

    __m256 four = _mm256_set1_ps (4.0f);
    __m256 mask = _mm256_setzero_ps ();

    for (int y = 0; y < WINDOW_H; y++)
    {
        float c_y = (y - WINDOW_H / 2.0f) * dy + cntry;
        __m256 cy = _mm256_set1_ps  (c_y);
        
        for (int x = 0; x < WINDOW_L; x = x + 8 )
        {
            float cx_vect[8] = {};

            for (int i = 0; i < 8; i++)
                cx_vect[i] = (x + i - WINDOW_L / 2.0f) * dx + cntrx;

            __m256 cx = _mm256_loadu_ps (cx_vect);

            __m256 zx   = _mm256_setzero_ps ();
            __m256 zy   = _mm256_setzero_ps ();
            __m256 zx2  = _mm256_setzero_ps ();
            __m256 zy2  = _mm256_setzero_ps ();
            __m256 zxzy = _mm256_setzero_ps ();

            alignas (8) BYTE iter_vect [8] = {};
            alignas (8) BYTE act_vect  [8] = {1, 1, 1, 1, 1, 1, 1, 1};

            for (int iter = 0; iter < 256; iter++)
            {
                zxzy = _mm256_mul_ps (zx, zy);
                zy   = _mm256_add_ps (_mm256_add_ps (zxzy, zxzy), cy);
                zx   = _mm256_add_ps (_mm256_sub_ps (zx2, zy2), cx);

                zx2   = _mm256_mul_ps (zx, zx);
                zy2   = _mm256_mul_ps (zy, zy);

                __m256 r2   = _mm256_add_ps (zx2, zy2);

                mask = _mm256_cmp_ps (r2, four, _CMP_LT_OQ);
                int mask_byte = _mm256_movemask_ps (mask);
                if (mask_byte == 0) break; 
                
                for (int i = 0; i < 8; i++)
                {
                    if (act_vect[i]) 
                    {
                        if (mask_byte & (1 << i)) iter_vect[i]++;
                        else act_vect[i] = 0;
                    }
                }
            }

            int index = x + (WINDOW_H - 1 - y)* WINDOW_L;
            
            for (int i = 0; i < 8; i++)
            {
                vram[index + i].rgbBlue  = (BYTE) sqrt(iter_vect[i]);
                vram[index + i].rgbGreen = (BYTE) 2*iter_vect[i];
                vram[index + i].rgbRed   = (BYTE) 8*iter_vect[i];
            }  
        }  
    }
}