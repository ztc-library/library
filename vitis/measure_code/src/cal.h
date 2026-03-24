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

void complex_conj_mul(const int16_t *x_re, const int16_t *x_im,
                      const int16_t *y_re, const int16_t *y_im,
                      int32_t *out_conj, int len);
