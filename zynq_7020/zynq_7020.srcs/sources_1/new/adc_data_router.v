`timescale 1ns / 1ps

module adc_data_router #(
    parameter BRAM_ADDR_WIDTH = 32,
    parameter BRAM_DATA_WIDTH = 32,
    parameter ADC_DATA_WIDTH  = 14,
    parameter DAC_DATA_WIDTH  = 14,
    parameter FRAME_LEN       = 32768
)(                       //bram0 32768存数据 bram1存指令  bram2存dac波形数据
    input  wire                       clk,
    input  wire                       rst_n,

    input  wire [ADC_DATA_WIDTH-1:0]  adc_data,
    input  wire                       adc_valid,
    input  wire                       DDS_Start,
    output wire        dac_dclkio, // 输出给 DA 的时钟
    output wire        dac_clkin,
    output reg  [DAC_DATA_WIDTH-1:0]  dac_data,

    output wire                       rstb,
    
    // BRAM0: 数据池 (双向读写，需在 IP 设置中打开读端口)
    output reg  [BRAM_ADDR_WIDTH-1:0] bram0_addr,
    output reg                        bram0_en,
    output reg  [3:0]                 bram0_we,
    output reg  [BRAM_DATA_WIDTH-1:0] bram0_din,
    input  wire [BRAM_DATA_WIDTH-1:0] bram0_dout, 

    // BRAM1: 读取指令 
    output reg  [BRAM_ADDR_WIDTH-1:0] bram1_addr,
    output reg                        bram1_en,
    output reg  [3:0]                 bram1_web,
    input  wire [BRAM_DATA_WIDTH-1:0] bram1_dout,

    // BRAM2: 读取DAC波形 
    output wire [BRAM_ADDR_WIDTH-1:0] bram2_addr,
    output wire                       bram2_en,
    input  wire [BRAM_DATA_WIDTH-1:0] bram2_dout,
    output wire                       bram2_web,

    // --- 新增：AXI-Stream 配置通道 (连到 FFT IP) ---
    output reg  [7:0]                 m_axis_config_tdata,
    output reg                        m_axis_config_tvalid,
    input  wire                       m_axis_config_tready,

    // --- AXI-Stream 发送通道 (连到 FFT IP) ---
    output wire [31:0]                m_axis_fft_tdata,
    output wire                       m_axis_fft_tvalid,
    input  wire                       m_axis_fft_tready,
    output wire                       m_axis_fft_tlast,

    // --- 新增：AXI-Stream 接收通道 (来自 FFT IP) ---
    input  wire [31:0]                s_axis_fft_tdata,
    input  wire                       s_axis_fft_tvalid,
    output wire                       s_axis_fft_tready,
    input  wire                       s_axis_fft_tlast
);

    assign rstb = ~rst_n;
    reg [1:0] dds_ready;
    // ==========================================
    // 模块 A：LFM 波形发送子系统 (直接地址 +4 方案)
    // ==========================================
    reg [31:0] bram2_addr_reg; // 直接维护物理地址寄存器

    assign bram2_web  = 4'b0000;
    assign bram2_addr = bram2_addr_reg; // 直接把寄存器的值给 BRAM
    assign bram2_en   = 1'b1;
    
    assign dac_dclkio = clk;
    assign dac_clkin  = clk;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            bram2_addr_reg <= 32'd0;
            dac_data       <= {DAC_DATA_WIDTH{1'b0}};
            dds_ready      <= 1'b0;
        end else begin
            if(DDS_Start) begin
            dds_ready <= 1'b1; 
            
            // 注意终止条件变成了 32767 * 4 = 131068
            if (bram2_addr_reg < (FRAME_LEN - 1) * 4) begin
                bram2_addr_reg <= bram2_addr_reg + 4;
            end else begin
                bram2_addr_reg <= 32'd0; // 播完归零
            end

            dac_data <= bram2_dout[DAC_DATA_WIDTH-1:0];
        end
        end
    end
    // ==========================================
    // 模块 B：ADC 数据路由主状态机
    // ==========================================
    localparam S_IDLE        = 4'd0;
    localparam S_FETCH_CMD   = 4'd1;
    localparam S_WAIT_CMD    = 4'd2;
    localparam S_DECODE      = 4'd3;
    localparam S_EXEC_BRAM   = 4'd4;
    localparam S_CONFIG_FFT  = 4'd5;
    localparam S_EXEC_FFT    = 4'd6;
    localparam S_CONFIG_IFFT = 4'd7;
    localparam S_EXEC_IFFT   = 4'd8;
    
    reg [3:0]  state;
    reg [15:0] tx_cnt; // 发送到 IP 核的计数器
    reg [15:0] rx_cnt; // 从 IP 核接收的计数器
    
    // ADC 符号扩展
    wire [15:0] adc_data_real = { {2{adc_data[13]}}, adc_data }; 
    
    // 解决 BRAM 读取的 1 周期延迟
    reg bram_read_valid_pipe;
    
    // --- 发送给 FFT/IFFT 的数据和有效信号多路选择 ---
    // FFT 时发 ADC 数据，IFFT 时发 BRAM0 读出的数据
    assign m_axis_fft_tdata  = (state == S_EXEC_FFT)  ? { 16'd0, adc_data_real } : 
                               (state == S_EXEC_IFFT) ? bram0_dout : 32'd0;
                               
    assign m_axis_fft_tvalid = (state == S_EXEC_FFT)  ? adc_valid : 
                               (state == S_EXEC_IFFT) ? bram_read_valid_pipe : 1'b0;
                               
    assign m_axis_fft_tlast  = (tx_cnt == FRAME_LEN - 1) ? m_axis_fft_tvalid : 1'b0;

    // 永远准备好接收 FFT/IFFT 的输出数据
    assign s_axis_fft_tready = 1'b1; 

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= S_IDLE;
            tx_cnt      <= 16'd0;
            rx_cnt      <= 16'd0;
            
            bram1_en    <= 1'b0;
            bram1_web   <= 4'b0;
            bram1_addr  <= 0;
            
            bram0_en    <= 1'b0;
            bram0_we    <= 4'b0;
            bram0_addr  <= 0;
            bram0_din   <= 0;
            
            m_axis_config_tvalid <= 1'b0;
            bram_read_valid_pipe <= 1'b0;
        end else begin
            // 默认值
            bram0_en  <= 1'b0;
            bram0_we  <= 4'b0;
            bram1_en  <= 1'b0;
            bram1_web <= 4'b0;
            m_axis_config_tvalid <= 1'b0;
            bram_read_valid_pipe <= 1'b0;
            
            case (state)
                S_IDLE: if (dds_ready) state <= S_FETCH_CMD;

                S_FETCH_CMD: begin
                    bram1_en <= 1'b1; 
                    state    <= S_WAIT_CMD;
                end
                
                S_WAIT_CMD: state <= S_DECODE;

                S_DECODE: begin                //存在逻辑错误  等修改
                    tx_cnt <= 16'd0;
                    rx_cnt <= 16'd0;
                    if (bram1_dout[15:0] == 16'hAA55)      state <= S_CONFIG_FFT;
                    else if (bram1_dout[15:0] == 16'h55AA) state <= S_EXEC_BRAM;
                    else if (bram1_dout[15:0] == 16'hAA66) state <= S_CONFIG_IFFT; // 新增 IFFT 指令
                    else begin
                        bram1_addr <= bram1_addr + 4;
                        state      <= S_FETCH_CMD;
                    end
                end
                // 流程 1: 配置并执行 FFT (ADC -> IP -> BRAM0)   
                S_CONFIG_FFT: begin
                    m_axis_config_tdata  <= 8'd1; // 1 = FFT
                    m_axis_config_tvalid <= 1'b1;
                    if (m_axis_config_tready) state <= S_EXEC_FFT;
                end
                
                S_EXEC_FFT: begin
                    // 1. 发送逻辑 (TX)
                    if (adc_valid && m_axis_fft_tready && tx_cnt < FRAME_LEN) begin
                        tx_cnt <= tx_cnt + 1;
                    end
                    
                    // 2. 接收逻辑 (RX) - 并行执行
                    if (s_axis_fft_tvalid) begin
                        bram0_en   <= 1'b1;
                        bram0_we   <= 4'b1111;
                        bram0_addr <= rx_cnt << 2;    // 存入 BRAM0 (0x0000 开始)
                        bram0_din  <= s_axis_fft_tdata;
                        rx_cnt     <= rx_cnt + 1;
                        
                        // 当接收完 32768 个点，整个 FFT 流程才算彻底结束
                        if (rx_cnt == FRAME_LEN - 1) begin
                            state      <= S_FETCH_CMD;
                            bram1_addr <= bram1_addr + 4;
                        end
                    end
                end

                // ----------------------------------------------------
                // 流程 2: 配置并执行 IFFT (BRAM0 -> IP -> BRAM0)
                // ----------------------------------------------------
                S_CONFIG_IFFT: begin
                    m_axis_config_tdata  <= 8'd0; // 0 = IFFT
                    m_axis_config_tvalid <= 1'b1;
                    if (m_axis_config_tready) state <= S_EXEC_IFFT;
                end

                S_EXEC_IFFT: begin
                    // 1. 发送逻辑：从 BRAM0 读取并送入 IFFT
                    if (m_axis_fft_tready && tx_cnt < FRAME_LEN) begin
                        bram0_en   <= 1'b1;
                        bram0_we   <= 4'b0000;      // 读模式
                        bram0_addr <= tx_cnt << 2;  // 从 BRAM0 读取 PS 算好的数据
                        tx_cnt     <= tx_cnt + 1;
                        bram_read_valid_pipe <= 1'b1; // 下一拍 BRAM 数据有效
                    end

                    // 2. 接收逻辑 (RX) - 将 IFFT 结果覆盖写回 BRAM0
                    // 由于 FFT 核内部有数百个周期的延迟，此时读指针 tx_cnt 远超写指针 rx_cnt，绝对不会冲突
                    if (s_axis_fft_tvalid) begin
                        bram0_en   <= 1'b1;
                        bram0_we   <= 4'b1111;
                        bram0_addr <= rx_cnt << 2;  // 写回 BRAM0 (0x0000 开始覆盖)
                        bram0_din  <= s_axis_fft_tdata;
                        rx_cnt     <= rx_cnt + 1;
                        
                        if (rx_cnt == FRAME_LEN - 1) begin
                            state      <= S_FETCH_CMD;
                            bram1_addr <= bram1_addr + 4;
                        end
                    end
                end

                // ----------------------------------------------------
                // 流程 3: 原始 ADC 数据直接存入 BRAM0
                // ----------------------------------------------------
                S_EXEC_BRAM: begin
                    if (adc_valid) begin
                        bram0_en   <= 1'b1;
                        bram0_we   <= 4'b1111; 
                        bram0_din  <= { {(BRAM_DATA_WIDTH-ADC_DATA_WIDTH){1'b0}}, adc_data };
                        bram0_addr <= tx_cnt << 2; 
                        
                        if (tx_cnt == FRAME_LEN - 1) begin
                            state      <= S_FETCH_CMD;
                            bram1_addr <= bram1_addr + 4;
                        end else begin
                            tx_cnt <= tx_cnt + 1;
                        end
                    end
                end

                default: state <= S_IDLE;
            endcase
        end
    end

ila_0 ila_router (
	.clk(clk), // input wire clk


	.probe0(dds_ready), // input wire [1:0]  probe0  
	.probe1(bram2_addr_reg), // input wire [31:0]  probe1 
	.probe2(state), // input wire [3:0]  probe2 
	.probe3(tx_cnt), // input wire [15:0]  probe3 
	.probe4(rx_cnt), // input wire [15:0]  probe4 
	.probe5(bram_read_valid_pipe) // input wire [0:0]  probe5
);





endmodule