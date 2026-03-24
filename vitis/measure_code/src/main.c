#include "xparameters.h"		/* XPAR parameters */
#include "xusbps.h"			/* USB controller driver */
#include "xscugic.h"
#include "xusbps_cdc_ch9.h"		/* Generic Chapter 9 handling code */
#include "xusbps_cdc_ch9_cdc.h"	/* Storage class handling code */
#include "xil_exception.h"
#include "xpseudo_asm.h"
#include "xreg_cortexa9.h"
#include "xil_cache.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "xusbps_cdc.h"
#include "xusbps_cdc_irq.h"		/* USB interrupt processing code */
#include "xusbps_cdc_buffer.h"
#include "Sleep.h"
#include "Usb_RS.h"
#include "xbram.h"
#include "cal.h"
#include "Gpio.h"


int main(void) {
		int status;
	    XUsbPs usb;
	    XScuGic intc;
	    gpio_init();
	    // --- 初始化流程  ---
	    reset_usb();
	    status = setup_interrupts(&intc);
	    status = xusbps_cdc_register_interrupt(&intc, &usb, XPAR_PS7_USB_0_INTR);
	    Xil_ExceptionEnableMask(XIL_EXCEPTION_IRQ);
	    status = xusb_cdc_init(&usb, XPAR_PS7_USB_0_DEVICE_ID, XPAR_PS7_USB_0_INTR, 64 * 1024);
	    printf("start");


	    wait_and_process_usb_command();


	return 0;

}
