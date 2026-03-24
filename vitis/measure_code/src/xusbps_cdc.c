/******************************************************************************
*
* Copyright (C) 2010 - 2015 Xilinx, Inc.  All rights reserved.
*
* Permission is hereby granted, free of charge, to any person obtaining a copy
* of this software and associated documentation files (the "Software"), to deal
* in the Software without restriction, including without limitation the rights
* to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
* copies of the Software, and to permit persons to whom the Software is
* furnished to do so, subject to the following conditions:
*
* The above copyright notice and this permission notice shall be included in
* all copies or substantial portions of the Software.
*
* Use of the Software is limited solely to applications:
* (a) running on a Xilinx device, or
* (b) that interact with a Xilinx device through a bus or interconnect.
*
* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
* IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
* FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
* XILINX CONSORTIUM BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
* WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF
* OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
* SOFTWARE.
*
* Except as contained in this notice, the name of the Xilinx shall not be used
* in advertising or otherwise to promote the sale, use or other dealings in
* this Software without prior written authorization from Xilinx.
*
******************************************************************************/

#include "xusbps.h"
#include "xusbps_cdc.h"
#include "xusbps_cdc_ch9.h"
#include "xusbps_cdc_ch9_cdc.h"
#include "xusbps_cdc_irq.h"
#include "xusbps_cdc_buffer.h"
#include "xil_cache.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "xil_types.h"
#include "sleep.h" // 需要这个头文件使用 usleep

#ifndef XUSBPS_CDC_MEM_SIZE
#define XUSBPS_CDC_MEM_SIZE	(64 * 1024)
#endif

static u8 usb_dma_buffer[XUSBPS_CDC_MEM_SIZE] ALIGNMENT_CACHELINE;
volatile u32 xusb_cdc_driver_state = XUSB_CDC_DRIVER_UNCONNECTED;

RingBuffer xusb_cdc_rx_buffer;

XUsbPs_Local usb_local_data;

int xusb_cdc_init(XUsbPs *usb, u16 usb_device_id, u16 usb_irq, u32 rx_buf_size)
{
	int status;
	XUsbPs_Config *usb_cfg;
	XUsbPs_DeviceConfig device_config;
	u8 *buffer_ptr;

	/* For this example we're configuring four endpoints:
	 *   Endpoint 0 (control)
	 *   Endpoint 1 (Interrupt IN)
	 *   Endpoint 2,3 (BULK data IN/OUT endpoints)
	 */
	const u8 num_endpoints = 4;

	usb_cfg = XUsbPs_LookupConfig(usb_device_id);
	if (NULL == usb_cfg) {
		goto out;
	}

	status = XUsbPs_CfgInitialize(usb,
				       	   	   	  usb_cfg,
				       	   	   	  usb_cfg->BaseAddress);
	if (XST_SUCCESS != status) {
		goto out;
	}

	/* Configuration of the DEVICE side of the controller happens in
	 * multiple stages.
	 *
	 * 1) The user configures the desired endpoint configuration using the
	 * XUsbPs_DeviceConfig data structure. This includes the number of
	 * endpoints, the number of Transfer Descriptors for each endpoint
	 * (each endpoint can have a different number of Transfer Descriptors)
	 * and the buffer size for the OUT (receive) endpoints.  Each endpoint
	 * can have different buffer sizes.
	 *
	 * 2) Request the required size of DMAable memory from the driver using
	 * the XUsbPs_DeviceMemRequired() call.
	 *
	 * 3) Allocate the DMAable memory and set up the DMAMemVirt and
	 * DMAMemPhys members in the XUsbPs_DeviceConfig data structure.
	 *
	 * 4) Configure the DEVICE side of the controller by calling the
	 * XUsbPs_ConfigureDevice() function.
	 */

	/*
	 * For this example we only configure Endpoint 0 and Endpoint 1.
	 *
	 * Bufsize = 0 indicates that there is no buffer allocated for OUT
	 * (receive) endpoint 0. Endpoint 0 is a control endpoint and we only
	 * receive control packets on that endpoint. Control packets are 8
	 * bytes in size and are received into the Queue Head's Setup Buffer.
	 * Therefore, no additional buffer space is needed.
	 */
	device_config.EpCfg[0].Out.Type		= XUSBPS_EP_TYPE_CONTROL;
	device_config.EpCfg[0].Out.NumBufs	= 2;
	device_config.EpCfg[0].Out.BufSize	= 64;
	device_config.EpCfg[0].Out.MaxPacketSize	= 64;
	device_config.EpCfg[0].In.Type		= XUSBPS_EP_TYPE_CONTROL;
	device_config.EpCfg[0].In.NumBufs	= 2;
	device_config.EpCfg[0].In.MaxPacketSize	= 64;

	device_config.EpCfg[1].Out.Type		= XUSBPS_EP_TYPE_INTERRUPT;
	device_config.EpCfg[1].Out.NumBufs	= 2;
	device_config.EpCfg[1].Out.BufSize	= 64;
	device_config.EpCfg[1].Out.MaxPacketSize	= 64;
	device_config.EpCfg[1].In.Type		= XUSBPS_EP_TYPE_INTERRUPT;
	device_config.EpCfg[1].In.NumBufs	= 2;
	device_config.EpCfg[1].In.MaxPacketSize	= 64;

	device_config.EpCfg[2].Out.Type		= XUSBPS_EP_TYPE_BULK;
	device_config.EpCfg[2].Out.NumBufs	= 16;
	device_config.EpCfg[2].Out.BufSize	= 512;
	device_config.EpCfg[2].Out.MaxPacketSize	= 512;
	device_config.EpCfg[2].In.Type		= XUSBPS_EP_TYPE_BULK;
	device_config.EpCfg[2].In.NumBufs	= 16;
	device_config.EpCfg[2].In.MaxPacketSize	= 512;

	device_config.EpCfg[3].Out.Type		= XUSBPS_EP_TYPE_BULK;
	device_config.EpCfg[3].Out.NumBufs	= 16;
	device_config.EpCfg[3].Out.BufSize	= 512;
	device_config.EpCfg[3].Out.MaxPacketSize	= 512;
	device_config.EpCfg[3].In.Type		= XUSBPS_EP_TYPE_BULK;
	device_config.EpCfg[3].In.NumBufs	= 16;
	device_config.EpCfg[3].In.MaxPacketSize	= 512;

	device_config.NumEndpoints = num_endpoints;

	buffer_ptr = (u8 *)&usb_dma_buffer[0];
	memset(buffer_ptr, 0, XUSBPS_CDC_MEM_SIZE);
	Xil_DCacheFlushRange((unsigned int)buffer_ptr, XUSBPS_CDC_MEM_SIZE);

	/* Finish the configuration of the DeviceConfig structure and configure
	 * the DEVICE side of the controller.
	 */
	device_config.DMAMemPhys = (u32)buffer_ptr;

	status = XUsbPs_ConfigureDevice(usb, &device_config);
	if (XST_SUCCESS != status) {
		goto out;
	}

	/* Set the handler for receiving frames. */
	status = XUsbPs_IntrSetHandler(usb,
								   xusb_cdc_irq_handler,
								   NULL,
								   XUSBPS_IXR_UE_MASK);
	if (XST_SUCCESS != status) {
		goto out;
	}

	/* Set the handler for handling endpoint 0 events. This is where we
	 * will receive and handle the Setup packet from the host.
	 */
	status = XUsbPs_EpSetHandler(usb,
								 0,
								 XUSBPS_EP_DIRECTION_OUT,
								 xusb_cdc_ep0_irq_handler,
								 usb);

	/* Set the handler for handling endpoint 1 events.
	 *
	 * Note that for this example we do not need to register a handler for
	 * TX complete events as we only send data using static data buffers
	 * that do not need to be free()d or returned to the OS after they have
	 * been sent.
	 */
	status = XUsbPs_EpSetHandler(usb, 1,
								 XUSBPS_EP_DIRECTION_OUT,
								 xusb_cdc_ep1_irq_handler, usb);

	status = XUsbPs_EpSetHandler(usb, 2,
								 XUSBPS_EP_DIRECTION_OUT,
								 xusb_cdc_ep2_irq_handler, usb);
	status = XUsbPs_EpSetHandler(usb, 3,
								 XUSBPS_EP_DIRECTION_IN,
								 xusb_cdc_ep3_irq_handler, usb);
	status = XUsbPs_EpSetHandler(usb, 3,
									 XUSBPS_EP_DIRECTION_OUT,
									 xusb_cdc_ep3_irq_handler, usb);


	/* Enable the interrupts. */
	XUsbPs_IntrEnable(usb, XUSBPS_IXR_UR_MASK |
					   XUSBPS_IXR_UI_MASK);

	usb->UserDataPtr = (void *)&usb_local_data;

	/* Initialize the RX circular buffer */
	status = xusb_cdc_buffer_init(&xusb_cdc_rx_buffer, rx_buf_size);
	if (status != XST_SUCCESS) {
		goto out;
	}

	/* Start the USB engine */
	XUsbPs_Start(usb);

	/* Set return code to indicate success and fall through to clean-up
	 * code.
	 */
	return XST_SUCCESS;

out:
	/* Clean up. It's always safe to disable interrupts and clear the
	 * handlers, even if they have not been enabled/set. The same is true
	 * for disabling the interrupt subsystem.
	 */
	XUsbPs_Stop(usb);
	XUsbPs_IntrDisable(usb, XUSBPS_IXR_ALL);
	(int) XUsbPs_IntrSetHandler(usb, NULL, NULL, 0);

	/* Free allocated memory.
	 */
	if (NULL != usb->UserDataPtr) {
		free(usb->UserDataPtr);
	}
	return status;
}

void dump_buffer(u8 *buffer, u32 length) {
	int loop;

	for (loop = 0; loop < length; loop++) {
	//	xil_printf("%02X", buffer[loop]);
		if (loop < (length - 1)) {
			xil_printf("-");
		}
		else {
			xil_printf("\n");
		}
	}
}

int xusb_cdc_handle_bulk_request(XUsbPs *usb, u8 endpoint, u8 *buffer, u32 buffer_length) {

//	xil_printf("EP%d received %d bytes: ", endpoint, buffer_length);

	dump_buffer(buffer, buffer_length);

	if (endpoint == 3) {
		xusb_cdc_buffer_write(&xusb_cdc_rx_buffer, buffer, buffer_length);
	}

	return XST_SUCCESS;
}

int xusb_cdc_send_data(XUsbPs *usb, u8 *buffer, u32 length) {
	int status;

	status = XUsbPs_EpBufferSend(usb, 2, buffer, length);
	if (status == XST_SUCCESS) {
		return length;
	}
	else {
		return 0;
	}
}


int setup_interrupts(XScuGic *intc) {
	int status;
	XScuGic_Config *intc_config;
	intc_config = XScuGic_LookupConfig(XPAR_SCUGIC_SINGLE_DEVICE_ID);
	if (NULL == intc_config) {
		return XST_FAILURE;
	}
	status = XScuGic_CfgInitialize(intc, intc_config, intc_config->CpuBaseAddress);
	if (status != XST_SUCCESS) {
		return status;
	}
	Xil_ExceptionInit();
	/* Connect the GIC interrupt handler to the exception vector in the processor */
	Xil_ExceptionRegisterHandler(XIL_EXCEPTION_ID_IRQ_INT,
								 (Xil_ExceptionHandler)XScuGic_InterruptHandler,
								 intc);
	return XST_SUCCESS;
}

//void reset_usb(void) {
//	// Ensure that the PHY is out of reset
//	volatile u32 *gpio_base;
//	volatile u32 *gpio_oen;
//	volatile u32 *gpio_dir;
//
//	/* Ensure that the USB PHY is not in reset */
//	gpio_base = (u32 *)0xE000A000;
//	gpio_oen = (u32 *)0xE000A208;
//	gpio_dir = (u32 *)0xE000A204;
//
////	*(gpio_oen) |= 0x00000080;
////	*(gpio_dir) |= 0x00000080;
////	*gpio_base = 0xff7f0080;
//
//	// MIO 46 属于 GPIO Bank 2，GPIO46 的位位置 = 46 - 32 = bit 14
//	const u32 gpio_bit = 1 << 14;
//	// 设置 GPIO46 为输出
//	*gpio_oen |= gpio_bit;     // Output enable
//	*gpio_dir |= gpio_bit;     // Direction set as output
//	// 拉高 GPIO46 → 释放 USB PHY 复位
//	*gpio_base |= gpio_bit;
//}


void reset_usb(void) {
    // --- 1. 修正地址 ---
    // Zynq-7000 手册规定：
    // Bank 0: MIO [0-31]
    // Bank 1: MIO [32-53] <--- MIO 46 在这里！

    // Bank 1 的寄存器地址如下：
    volatile u32 *gpio_data_1 = (u32 *)0xE000A044; // 数据寄存器 (DATA_1)
    volatile u32 *gpio_dir_1  = (u32 *)0xE000A244; // 方向寄存器 (DIRM_1)
    volatile u32 *gpio_oen_1  = (u32 *)0xE000A248; // 输出使能 (OEN_1)

    // 计算 MIO 46 在 Bank 1 中的位移
    // 46 - 32 = 14，所以是第 14 位
    u32 pin_mask = 1 << 14;

    // --- 2. 配置为输出 ---
    *gpio_dir_1 |= pin_mask;  // 设置方向为输出
    *gpio_oen_1 |= pin_mask;  // 开启输出使能

    // --- 3. 【关键步骤】拉低复位 (断开连接) ---
    // 这一步会让 USB PHY 关闭，D+ 线电平被拉低
    // Windows 会认为：“哦，用户把 USB 线拔掉了”
    u32 current_val = *gpio_data_1;
    *gpio_data_1 = current_val & (~pin_mask); // 清零该位，拉低

    // --- 4. 延时 (给 Windows 反应时间) ---
    // 这个时间非常重要！太短的话 Windows 还没反应过来你就又连上了
    // 建议至少 10ms，稳妥起见给 50ms
    usleep(50 * 1000);

    // --- 5. 拉高复位 (重新连接) ---
    // PHY 重新启动，拉高 D+
    // Windows 会认为：“哦，用户把 USB 线插上了”，开始重新枚举
    *gpio_data_1 |= pin_mask;

    // 再等一小会儿让 PHY 稳定
    usleep(10 * 1000);
}


int xusb_cdc_rx_bytes_available(void) {
	if (xusb_cdc_driver_state == XUSB_CDC_DRIVER_UNCONNECTED) {
		return 0;
	}

	return xusb_cdc_buffer_available_bytes(&xusb_cdc_rx_buffer);
}

int xusb_cdc_receive_data(u8 *buffer, u32 length) {
	if (xusb_cdc_driver_state == XUSB_CDC_DRIVER_UNCONNECTED) {
		return 0;
	}

	return xusb_cdc_buffer_read(&xusb_cdc_rx_buffer, buffer, length);
}
