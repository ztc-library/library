#include <stdio.h>
#include "platform.h"
#include "sleep.h"
#include "xparameters.h"     // 硬件参数头文件
#include "xstatus.h"         // 状态码定义
#include "xil_printf.h"
#include "xil_io.h"
#include "xil_cache.h"
#include <stdint.h>
#include <stdlib.h>



/****************************宏定义***************************/

#define data_length 32768





/*********************** 全局变量声明 ***********************/
int16_t low16[data_length/2]; //回波FFT实部
int16_t high16[data_length/2];//回波FFT虚部
int32_t data_rev;//回波FFT信号
int16_t data_rev_low;//回波FFT实部
int16_t data_rev_high;//回波FFT虚部




//共轭乘法计算
void complex_conj_mul(const int16_t *x_re, const int16_t *x_im,
                      const int16_t *y_re, const int16_t *y_im,
                      int32_t *out_conj, int len) {
    for (int i = 0; i < len; i++) {
        int32_t a = x_re[i+1750];
        int32_t b = x_im[i+1750];
        int32_t c = y_re[i];
        int32_t d = y_im[i];
//      (a+bi)(c-di) = (ac+bd) + (bc-ad)i
        // 计算32位乘法结果
        int32_t real_part = a * c + b * d;
        int32_t imag_part = b * c - a * d;
//        printf("%x\n",real_part);

        // 从最高位开始截取16位
        int16_t out_re = (int16_t)((real_part >> 8) & 0xFFFF);
        int16_t out_im = (int16_t)((imag_part >> 8) & 0xFFFF);
        // 打包
        out_conj[i+1750] = ((int32_t)out_im << 16) | (out_re & 0xFFFF);
//        printf("%X\n", out_im);
//        printf("%04X\n", out_re);
//        printf("%08x\n", out_conj[i]);
    }
}
