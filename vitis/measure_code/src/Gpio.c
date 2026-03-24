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






XGpio axiGpio0;        //PS端GPIO驱动实例


void axi_gpio()
{
    volatile u32 *gpio_data_ptr = (volatile u32 *)(XPAR_GPIO_0_BASEADDR);
    *gpio_data_ptr = 0x1;
    usleep(10000);
}

void gpio_init()
{
    int status = XGpio_Initialize(&axiGpio0 , XPAR_AXI_GPIO_0_DEVICE_ID);
    if (status != XST_SUCCESS)
    {
        printf("GPIO Initialization Failed\r\n");
    }
}
