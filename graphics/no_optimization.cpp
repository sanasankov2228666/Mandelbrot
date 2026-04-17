#include "TXLib.h"
#include <stdio.h>
#include <time.h>
#include <immintrin.h>

#define WINDOW_L 600
#define WINDOW_H 400

void mandelbrot (RGBQUAD* vram, double scale, double cntrx, double cntry);

int main (void)
{
    txCreateWindow (WINDOW_L, WINDOW_H);
    RGBQUAD* vram = txVideoMemory ();

    double scale = 1;
    double cntrx = -0.5;
    double cntry = 0;

    while (!txGetAsyncKeyState (VK_ESCAPE))
    {
        double time = clock ();

        txLock ();
        mandelbrot (vram, scale, cntrx, cntry);
        txUnlock ();
        
        time = clock () - time;
        if (time < 0.001) time = 0.001;

        char fps[16] = {};

        sprintf (fps, "FPS %.1f", 1000 / time);
        SetWindowText (txWindow(), fps);


        if (txGetAsyncKeyState ('Q')) scale = scale*1.1;
        else if (txGetAsyncKeyState ('E')) scale = scale*0.9;
        else if (txGetAsyncKeyState ('A')) cntrx -= 0.1/scale;
        else if (txGetAsyncKeyState ('D')) cntrx += 0.1/scale;
        else if (txGetAsyncKeyState ('W')) cntry -= 0.1/scale;
        else if (txGetAsyncKeyState ('S')) cntry += 0.1/scale;

        txSleep (0);
    }

    return 0;
}

void mandelbrot (RGBQUAD* vram, double scale, double cntrx, double cntry)
{
    double dx = 3.0 / (scale * WINDOW_L);
    double dy = 2.0 / (scale * WINDOW_H);

    for (int yp = 0; yp < WINDOW_H; yp++)
    {
        for (int xp = 0; xp < WINDOW_L; xp++)
        {
            double cx = (xp - WINDOW_L / 2.0) * dx + cntrx;
            double cy = (yp - WINDOW_H / 2.0) * dy + cntry;

            double zx = 0;
            double zy = 0;
            double zxpw2 = 0;
            double zypw2 = 0;

            int iter = 0;

            while (zxpw2 + zypw2 < 4 && iter < 256)
            {
                zy = 2*zx*zy + cy;
                zx = zxpw2 - zypw2 + cx;

                zxpw2 = zx * zx;
                zypw2 = zy * zy;

                iter++;
            }

            int index = xp + (WINDOW_H - 1 - yp)*WINDOW_L;

            vram[index].rgbBlue  = (BYTE) sqrt(iter);
            vram[index].rgbGreen = (BYTE) 2*iter;
            vram[index].rgbRed   = (BYTE) 8*iter;
        }
    }
}