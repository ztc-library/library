`timescale 1ns / 1ps

module ADDA(
    input  wire        clk,        // 主时钟 50MHz
    input  wire        rst_n,      // 复位信号，低电平有效 
    
    output wire        dac_dclkio, // 输出给 DA 的时钟
    output wire        dac_clkin,
    output reg  [13:0] rd_data,    // 输出给 DA 的波形数据
    
    // --- 增加 BRAM Port B (PL端读取) 接口 ---
    // 请在 Block Design 中将这些信号连接到 AXI BRAM Controller 生成的 BRAM IP 的 Port B
    output wire [31:0] bram2_addr,  // BRAM 读地址 (字节地址)
    output wire        bram2_en,    // BRAM 使能
    output wire        bram2_web,    // BRAM 使能
    input  wire [31:0] bram2_rddata // BRAM 读出的数据
);

// BRAM 接口及 DAC 时钟赋值
assign bram2_en    = 1'b1;
assign bram2_web   =4'b0000;
assign dac_dclkio = clk;
assign dac_clkin  = clk;

// DDS (直接数字频率合成) 寄存器
reg [31:0] phase_acc;        // 32位相位累加器
reg [31:0] freq_step;        // 频率控制字 (Phase Increment)
reg [31:0] bram_addr_r;      // BRAM 地址寄存器

assign bram_addr = bram_addr_r;

// 状态机控制：先读频率，再持续读波形
localparam STATE_INIT = 2'd0;
localparam STATE_RUN  = 2'd1;
reg [1:0] state;
reg [3:0] init_cnt;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state       <= STATE_INIT;
        init_cnt    <= 4'd0;
        phase_acc   <= 32'd0;
        freq_step   <= 32'd0;
        bram_addr_r <= 32'd0;    // 复位时指向地址 0（存储频率信息）
        rd_data     <= 14'd0;
    end else begin
        case (state)
            STATE_INIT: begin
                // 保持地址0，等待 BRAM 数据读出 (考虑 BRAM 1~2个周期的固有延迟)
                bram_addr_r <= 32'd0; 
                if (init_cnt < 4'd5) begin
                    init_cnt <= init_cnt + 1'b1;
                end else begin
                    // 读出第0位数据作为频率步进字
                    freq_step <= bram2_rddata; 
                    state     <= STATE_RUN;
                end
            end
            
            STATE_RUN: begin
                // 1. 相位累加器累加 (DDS核心)
                phase_acc <= phase_acc + freq_step;                
                // 2. 提取相位的高10位作为波形索引 (0 ~ 1023)               
                // 物理字节地址 = (波形索引 + 1) * 4  第0位是频率，波形数据从第1个字开始
                bram_addr_r <= (phase_acc[31:22] + 32'd1) << 2;              
                // 3. 将BRAM读出的数据直接给DA                
                rd_data <= bram2_rddata[13:0];
            end
            
            default: state <= STATE_INIT;
        endcase
    end
end

endmodule