#include <stdio.h>
#include <math.h>         // 必须在编译选项中链接数学库 (-lm)
#include "xil_types.h"
#include "xparameters.h"
#include "xusbps.h"
#include "xusbps_cdc.h"
#include "xusbps_cdc_ch9.h"
#include "xusbps_cdc_ch9_cdc.h"
#include "xusbps_cdc_irq.h"
#include "xusbps_cdc_buffer.h"
#include "xil_cache.h"
#include "Gpio.h"

//#include "arm_math.h"
//#include "arm_const_structs.h"

// --- 系统参数定义 ---
#define BRAM2_BASE_ADDR      XPAR_BRAM_2_BASEADDR  // 替换为你的 AXI BRAM Controller 基地址
#define BRAM1_BASE_ADDR   	 XPAR_BRAM_1_BASEADDR
#define DAC_SAMPLE_RATE     80000000.0f // 假设 DAC 采样率为 50MHz
#define LFM_POINTS          32768

// --- 通信协议常量 ---
#define FRAME_HEADER        0xAA
#define FRAME_TAIL          0x55
#define TYPE_LFM            0x01
#define FRAME_LENGTH        6

// --- 全局接收缓冲区 ---
u8 usb_rx_buf[128];



// =========================================================  AA 01 04 06 0B 55
// 函数：生成无符号 LFM 信号并使用指针写入 32 位 BRAM
// 参数：start_freq_mhz (起始频率，单位 MHz)
//       stop_freq_mhz  (截止频率，单位 MHz)
// =========================================================
void generate_and_store_lfm(uint8_t start_freq_mhz, uint8_t stop_freq_mhz) {
    printf("\r\n--- 开始生成并写入无符号 LFM 波形 ---\r\n");
    printf("起始频率: %d MHz, 截止频率: %d MHz\r\n", start_freq_mhz, stop_freq_mhz);

    float f_start = (float)start_freq_mhz * 1000000.0f;
    float f_stop  = (float)stop_freq_mhz  * 1000000.0f;

    float T = (float)LFM_POINTS / DAC_SAMPLE_RATE;
    float K = (f_stop - f_start) / T;

    volatile uint32_t *bram_ptr = (volatile uint32_t *)BRAM2_BASE_ADDR;

    for (int i = 0; i < LFM_POINTS; i++) {
        float t = (float)i / DAC_SAMPLE_RATE;
        float phase = 2.0f * M_PI * (f_start * t + 0.5f * K * t * t);

        // (cosf(phase) + 1.0f) / 2.0f 的范围被平移和缩放到 [0.0, 1.0]
        float val_normalized = (cosf(phase) + 1.0f) / 2.0f;

        // 映射到 16 位无符号满量程 (0 到 65535)，并存入 32 位变量中
        // 如果你的 DAC 实际上是 12 位无符号，就把 65535.0f 改成 4095.0f
        uint32_t val_uint32 = (uint32_t)(val_normalized * 16383.0f);

        // 使用指针数组的方式直接写入 BRAM
        // 因为 bram_ptr 是 uint32_t 类型，bram_ptr[i] 在底层物理地址上会自动每次 +4 字节
        bram_ptr[i] = val_uint32;
    }
    	axi_gpio();
        usleep(1000000);
    printf("无符号 LFM 波形生成完毕，已成功存入 32-bit BRAM，共 %d 点。\r\n", LFM_POINTS);
}

// =========================================================
// 函数：USB 协议解析任务 (放在 main 函数的 while(1) 中轮询)
// =========================================================
// =========================================================
// 函数：阻塞等待并解析 USB 指令 (收到正确指令前不会退出)
// =========================================================
void wait_and_process_usb_command() {
    static u8 frame_buffer[FRAME_LENGTH];
    static int frame_idx = 0;

    printf("\r\n[等待] 正在等待上位机下发波形指令...\r\n");

    // 加入死循环，直接解析到正确数据
    while (1) {
        int bytes_read = xusb_cdc_receive_data(usb_rx_buf, sizeof(usb_rx_buf));

        if (bytes_read > 0) {
            for (int i = 0; i < bytes_read; i++) {
                u8 current_byte = usb_rx_buf[i];

                if (frame_idx == 0) {
                    if (current_byte == FRAME_HEADER) {
                        frame_buffer[frame_idx++] = current_byte;
                    }
                } else {
                    frame_buffer[frame_idx++] = current_byte;

                    if (frame_idx == FRAME_LENGTH) {
                        // 接收满 6 个字节，开始判断
                        if (frame_buffer[5] == FRAME_TAIL) {
                            u8 calc_checksum = (frame_buffer[1] + frame_buffer[2] + frame_buffer[3]) & 0xFF;

                            if (calc_checksum == frame_buffer[4]) {
                                if (frame_buffer[1] == TYPE_LFM) {
                                    u8 start_freq = frame_buffer[2];
                                    u8 stop_freq  = frame_buffer[3];

                                    // 1. 生成并存入 BRAM
                                    generate_and_store_lfm(start_freq, stop_freq);

                                    // 2. 指令执行成功，复位状态机
                                    frame_idx = 0;

                                    // 3. 【最关键的一步】：跳出这个函数，让程序继续往下执行！
                                    return;
                                } else {
                                    printf("不支持的波形类型: 0x%02X\r\n", frame_buffer[1]);
                                }
                            } else {
                                printf("校验和错误!\r\n");
                            }
                        } else {
                            printf("帧尾错误!\r\n");
                        }

                        // 如果包出错（校验错、帧尾错等），清空状态机，继续在 while(1) 里等下一包
                        frame_idx = 0;
                    }
                }
            }
        }
    }
}

void write_cmd_to_bram(uint32_t offset_bytes, uint32_t cmd_data) {
    // 定义 32 位 volatile 指针，指向指令 BRAM 的具体物理地址
    volatile uint32_t *cmd_ptr = (volatile uint32_t *)(BRAM1_BASE_ADDR);

    // 直接将数据写入物理内存
    cmd_ptr[offset_bytes]= cmd_data;

    //printf("指令已下发 -> 地址: 0x%08X, 数据: 0x%08X\r\n", (BRAM1_BASE_ADDR + offset_bytes), cmd_data);
}//write_cmd_to_bram(0, 0x0000AA55);

