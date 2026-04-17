#include <stdio.h>
#include <immintrin.h>

#define WINDOW_L    600
#define WINDOW_H    400
#define MAX_RADIUS  4
#define FRAMES      20

void mandelbrot(void);

int a = 0;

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

    for (int y = 0; y < WINDOW_H; y++)
    {
        float c_y = (y - WINDOW_H / 2.0f) * dy;
        
        for (int x = 0; x < WINDOW_L; x = x + 8)
        {
            float cx_vect[8] = {};

            for (int i = 0; i < 8; i++)
                cx_vect[i] = (x + i - WINDOW_L / 2.0) * dx - 0.5f;

            float zx_vect[8] = {}, zy_vect[8] = {};
            float zxpw2_vect[8] = {}, zypw2_vect[8] = {};

            char iter_vect[8] = {};
            char incr_vect[8] = {1, 1, 1, 1, 1, 1, 1, 1};

            int iter = 0;

            while (*((long long*)incr_vect) != 0 && iter < 256)
            {
                for (int i = 0; i < 8; i++)
                    zy_vect[i] = 2*zx_vect[i]*zy_vect[i] + c_y;

                for (int i = 0; i < 8; i++)
                    zx_vect[i] = zxpw2_vect[i] - zypw2_vect[i] + cx_vect[i];
                    
                for (int i = 0; i < 8; i++)
                    zxpw2_vect[i] = zx_vect[i]*zx_vect[i];  
                 
                for (int i = 0; i < 8; i++)
                    zypw2_vect[i] = zy_vect[i]*zy_vect[i]; 

                for (int i = 0; i < 8; i++)
                    incr_vect[i] = zypw2_vect[i] + zxpw2_vect[i] < MAX_RADIUS;

                for (int i = 0; i < 8; i++)
                    iter_vect[i] = iter_vect[i] + incr_vect[i];

                iter++;
                a++;
            }
        }
    }
}