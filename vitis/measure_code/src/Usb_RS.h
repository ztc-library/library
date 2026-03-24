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



void wait_and_process_usb_command();
void generate_and_store_lfm(uint8_t start_freq_mhz, uint8_t stop_freq_mhz);
void write_cmd_to_bram(uint32_t offset_bytes, uint32_t cmd_data);
