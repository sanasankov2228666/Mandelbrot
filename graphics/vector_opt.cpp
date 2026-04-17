#include "TXLib.h"
#include <stdio.h>
#include <time.h>

#define WINDOW_L    600
#define WINDOW_H    400
#define MAX_RADIUS  4
#define FPS_SAMPLES 10
#define NDEBUG

void mandelbrot (RGBQUAD* vram, float scale, float cntrx, float cntry);

int main (void)
{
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
        double frame_ms = (double)(frame_end - frame_start) * 1000.0 / CLOCKS_PER_SEC;
        if (frame_ms < 1) frame_ms = 1;
        
        if (samples_collected < FPS_SAMPLES) 
        {
            samples_collected++;
            frame_times[samples_collected] = frame_ms;
        }

        else
        {
            double avg_frame_ms = 0;
            for (int i = 0; i < samples_collected; i++)
            {
                avg_frame_ms += frame_times[i];
            }
            avg_frame_ms /= samples_collected;
            
            double avg_fps = 1000.0 / avg_frame_ms;
            
            samples_collected = 0;

            char title[64];
            snprintf(title, sizeof(title), "FPS: %.1f", avg_fps);
            SetWindowText(txWindow(), title);
        }

        if (txGetAsyncKeyState ('Q')) scale = scale*1.1;
        if (txGetAsyncKeyState ('E')) scale = scale*0.9;
        if (txGetAsyncKeyState ('A')) cntrx -= 0.1/scale;
        if (txGetAsyncKeyState ('D')) cntrx += 0.1/scale;
        if (txGetAsyncKeyState ('W')) cntry -= 0.1/scale;
        if (txGetAsyncKeyState ('S')) cntry += 0.1/scale;

        txSleep (0);
    }

    return 0;
}

void mandelbrot (RGBQUAD* vram, float scale, float cntrx, float cntry)
{
    float dx = 3.0 / (scale * WINDOW_L);
    float dy = 2.0 / (scale * WINDOW_H);

    for (int y = 0; y < WINDOW_H; y++)
    {
        float c_y = (y - WINDOW_H / 2.0) * dy + cntry;
        
        for (int x = 0; x < WINDOW_L; x = x + 8 )
        {
            alignas (64) float cx_vect[8] = {};

            for (int i = 0; i < 8; i++)
                cx_vect[i] = (x + i - WINDOW_L / 2.0) * dx + cntrx;

            alignas (64) float zx_vect    [8] = {}, zy_vect    [8] = {};
            alignas (64) float zxpw2_vect [8] = {}, zypw2_vect [8] = {};

            alignas (8) BYTE iter_vect [8] = {};
            alignas (8) BYTE incr_vect [8] = {1, 1, 1, 1, 1, 1, 1, 1};

            int iter = 0;

            while ( *((long long*)incr_vect) != 0 && iter < 256)
            {
                for (int i = 0; i < 8; i++)
                    if (incr_vect[i] != 0) zy_vect[i] = 2*zx_vect[i]*zy_vect[i] + c_y;

                for (int i = 0; i < 8; i++)
                    if (incr_vect[i] != 0) zx_vect[i] = zxpw2_vect[i] - zypw2_vect[i] + cx_vect[i];
                    
                for (int i = 0; i < 8; i++)
                    if (incr_vect[i] != 0) zxpw2_vect[i] = zx_vect[i]*zx_vect[i];  
                 
                for (int i = 0; i < 8; i++)
                    if (incr_vect[i] != 0) zypw2_vect[i] = zy_vect[i]*zy_vect[i]; 

                for (int i = 0; i < 8; i++)
                    if (incr_vect[i] != 0) incr_vect[i] = zypw2_vect[i] + zxpw2_vect[i] < MAX_RADIUS;

                for (int i = 0; i < 8; i++)
                    if (incr_vect[i] != 0) iter_vect[i] = iter_vect[i] + incr_vect[i];

                iter++;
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