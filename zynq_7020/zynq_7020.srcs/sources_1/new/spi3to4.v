

module spi3to4(
    input  wire spi_mosi_i, // 来自 Zynq 的 MOSI
    output wire spi_miso_o, // 发送给 Zynq 的 MISO
    input  wire spi_tri_i,  // 方向控制 (0=输出, 1=输入/高阻)
    inout  wire spi_sdio    // 连接到物理引脚 (AD9268 SDIO)
    );
    
   // 调用 Xilinx 原语 IOBUF
    // T: 1=输入模式(高阻), 0=输出模式
    IOBUF #(
        .DRIVE(12),
        .IBUF_LOW_PWR("TRUE"),  // Low Power - "TRUE", High Performance = "FALSE" 
        .IOSTANDARD("DEFAULT"),
        .SLEW("SLOW")
    ) IOBUF_inst (
        .O (spi_miso_o), // Buffer Output -> 到 FPGA 内部 (MISO)
        .IO(spi_sdio),   // Buffer I/O    -> 到 物理管脚 (SDIO)
        .I (spi_mosi_i), // Buffer Input  -> 来自 FPGA 内部 (MOSI)
        .T (spi_tri_i)   // 3-state enable -> 方向控制
    ); 
  
endmodule
