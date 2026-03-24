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

#include "xusbps_cdc_buffer.h"
#include <stdlib.h>
#include <string.h>
#include "xstatus.h"

int xusb_cdc_buffer_init(RingBuffer *rbuf, u32 size) {
	if (rbuf == NULL) {
		return XST_FAILURE;
	}

	rbuf->length = size + 1;
	rbuf->start = 0;
	rbuf->end = 0;
	rbuf->buffer = malloc(rbuf->length);

	rbuf->initialized = XUSB_CDC_BUFFER_INITIALIZED;

	return XST_SUCCESS;
}



int xusb_cdc_buffer_read(RingBuffer *rbuf, u8 *buffer, u32 length) {
    if (rbuf == NULL || rbuf->initialized != XUSB_CDC_BUFFER_INITIALIZED) {
        return 0;
    }

    u32 available = xusb_cdc_buffer_available_bytes(rbuf);
    if (available == 0) {
        return 0;
    }

    // 1. 限制读取长度，不能超过现有数据
    u32 to_copy = (length > available) ? available : length;

    // 2. 处理环形缓冲区回绕 (Wrap around)
    if ((rbuf->start + to_copy) > rbuf->length) {
        u32 first_part = rbuf->length - rbuf->start;
        memcpy(buffer, rbuf->buffer + rbuf->start, first_part);
        memcpy(buffer + first_part, rbuf->buffer, to_copy - first_part);
    } else {
        memcpy(buffer, rbuf->buffer + rbuf->start, to_copy);
    }

    // 3. 【核心修改】使用模运算更新指针，严禁手动置零！
    rbuf->start = (rbuf->start + to_copy) % rbuf->length;

    return to_copy;
}


//int xusb_cdc_buffer_read(RingBuffer *rbuf, u8 *buffer, u32 length) {
//    if (rbuf == NULL || rbuf->initialized != XUSB_CDC_BUFFER_INITIALIZED) return 0;
//
//    u32 available = xusb_cdc_buffer_available_bytes(rbuf);
//    u32 to_copy = (length > available) ? available : length; // 关键：只能读现有的
//
//    if (to_copy == 0) return 0;
//
//    // 分段处理：是否跨越了数组末尾
//    if ((rbuf->start + to_copy) > rbuf->length) {
//        u32 first_part = rbuf->length - rbuf->start;
//        memcpy(buffer, rbuf->buffer + rbuf->start, first_part);
//        memcpy(buffer + first_part, rbuf->buffer, to_copy - first_part);
//    } else {
//        memcpy(buffer, rbuf->buffer + rbuf->start, to_copy); // 必须用 to_copy!
//    }
//
//    // 统一使用模运算更新指针，严禁手动置零
//    rbuf->start = (rbuf->start + to_copy) % rbuf->length;
//
//    return to_copy;
//}


int xusb_cdc_buffer_write(RingBuffer *rbuf, u8 *data, u32 length) {
	u32 bytes_written;
	u32 available_bytes;
	u32 remaining;

	if (rbuf == NULL) {
		return 0;
	}

	if (rbuf->initialized != XUSB_CDC_BUFFER_INITIALIZED) {
		return 0;
	}

	remaining = length;
	available_bytes = xusb_cdc_buffer_available_space(rbuf);
	if (length > available_bytes) {
		remaining = available_bytes;
	}

	if ((rbuf->end + remaining) > rbuf->length) {
		bytes_written = rbuf->length - rbuf->end;
		remaining -= bytes_written;
		memcpy(rbuf->buffer + rbuf->end,
			   data,
			   bytes_written);
		memcpy(rbuf->buffer,
			   data + bytes_written,
			   remaining);
		bytes_written += remaining;
	}
	else {
		memcpy(rbuf->buffer + rbuf->end,
			   data,
			   length);
		bytes_written = length;
	}

	/* Update the pointers in the buffer */
	if((rbuf->end + bytes_written) > rbuf->length) {
		rbuf->end = rbuf->length % (rbuf->end + bytes_written);
	}
	else {
		rbuf->end += bytes_written;
	}

	return bytes_written;
}

//int xusb_cdc_buffer_available_bytes(RingBuffer *rbuf) {
//	if (rbuf == NULL) {
//		return 0;
//	}
//
//	if (rbuf->initialized != XUSB_CDC_BUFFER_INITIALIZED) {
//		return 0;
//	}
//
//	if (rbuf->end < rbuf->start) {
//		return rbuf->length - rbuf->start + rbuf->end;
//	}
//	else {
//		return rbuf->end - rbuf->start;
//	}
//
//}

int xusb_cdc_buffer_available_bytes(RingBuffer *rbuf) {
    if (rbuf == NULL || rbuf->initialized != XUSB_CDC_BUFFER_INITIALIZED) {
        return 0;
    }

    if (rbuf->end >= rbuf->start) {
        return rbuf->end - rbuf->start;
    } else {
        return rbuf->length - rbuf->start + rbuf->end;
    }
}

int xusb_cdc_buffer_available_space(RingBuffer *rbuf) {
    if (rbuf == NULL || rbuf->initialized != XUSB_CDC_BUFFER_INITIALIZED) return 0;
    // 剩余空间 = 总长度 - 已用长度 - 1 (预留一个位区分空和满)
    return rbuf->length - xusb_cdc_buffer_available_bytes(rbuf) - 1;
}


//int xusb_cdc_buffer_available_space(RingBuffer *rbuf) {
//	if (rbuf == NULL) {
//		return 0;
//	}
//
//	if (rbuf->initialized != XUSB_CDC_BUFFER_INITIALIZED) {
//		return 0;
//	}
//
//	if (rbuf->end < rbuf->start) {
//		return rbuf->start - rbuf->end;
//	}
//	else {
//		return rbuf->length - rbuf->end + rbuf->start;
//	}
//
//}
