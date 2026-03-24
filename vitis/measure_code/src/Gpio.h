/******************************************************************************
* Copyright (C) 2023 Advanced Micro Devices, Inc. All Rights Reserved.
* SPDX-License-Identifier: MIT
******************************************************************************/

#ifndef SPI_CONTROL_H
#define SPI_CONTROL_H
#include "xgpiops.h"   // <--- 新增这个：PS GPIO 驱动
#include <stdio.h>
#include "platform.h"
#include "xil_printf.h"
#include "xil_io.h"       // 提供内存映射I/O函数
#include <xil_printf.h>
#include "sleep.h"
#include "xgpio.h"
#include "xparameters.h"		//器件参数信息
#include "xscugic.h"
#include "xil_exception.h"

#include "xuartps.h"
///* * 1. SPI 设备 ID
// * 请在 xparameters.h 中确认您的 SPI 是 0 还是 1
// */
//#define SPI_DEVICE_ID       XPAR_XSPIPS_0_DEVICE_ID
//
///* * 2. GPIO 设备 ID
// */
//#define GPIO_DEVICE_ID      XPAR_XGPIOPS_0_DEVICE_ID
//
///* * 3. 方向控制引脚号 (关键！)
// * 如果您在 Zynq IP 核里开启了 EMIO GPIO (宽度为1)，且之前没用过 MIO GPIO，
// * 这个编号通常是 54 (Bank 2 的第一个脚)。
// * 请根据 xparameters.h 中的定义或 Vivado 设置确认。
// */
//#define SPI_DIR_PIN         54
//
///* * 4. IOBUF 方向定义 (对应 Xilinx IOBUF 原语的 T 端)
// * T=0: 输出 (Output Enable)
// * T=1: 输入 (High Impedance / Tri-state)
// */
//#define DIR_OUTPUT          0
//#define DIR_INPUT           1
//
///************************** AD9268 寄存器定义 **************************/
//#define REG_CH_INDEX        0x05
//#define REG_TEST_IO         0x0D // 用于测试读写是否正常的寄存器
//#define REG_OUT_MODE        0x14
//#define REG_TRANSFER        0xFF
//
///************************** 全局变量 **************************/
//extern XSpiPs SpiInstance;
//extern XGpioPs GpioInstance;

/************************** 函数声明 **************************/
extern XGpio axiGpio0;


void axi_gpio();
void gpio_init();

#endif
