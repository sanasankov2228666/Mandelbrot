#include <stdio.h>
#include <immintrin.h>

#define WINDOW_L 600
#define WINDOW_H 400
#define FRAMES   20

int a = 0;

void mandelbrot (void);

int main (void)
{

    for (int i = 0; i < FRAMES; i++)
        mandelbrot ();

    return 0;
}

void mandelbrot (void)
{
    float dx = 3.0f / (WINDOW_L);
    float dy = 2.0f / (WINDOW_H);

    for (int yp = 0; yp < WINDOW_H; yp++)
    {
        for (int xp = 0; xp < WINDOW_L; xp++)
        {
            float cx = (xp - WINDOW_L / 2.0f) * dx - 0.5f;
            float cy = (yp - WINDOW_H / 2.0f) * dy;

            float zx = 0;
            float zy = 0;
            float zxpw2 = 0;
            float zypw2 = 0;

            int iter = 0;

            while (zxpw2 + zypw2 < 4 && iter < 256)
            {
                zy = 2*zx*zy + cy;
                zx = zxpw2 - zypw2 + cx;

                zxpw2 = zx * zx;
                zypw2 = zy * zy;

                iter++;
                a++;
            }
        }
    }
}