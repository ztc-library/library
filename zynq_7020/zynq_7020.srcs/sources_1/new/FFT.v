`timescale 1ns / 1ps

module FFT(
    input  wire        aclk,
    input  wire        aresetn,
    
    // --- 新增：配置通道 (由路由器控制正/逆变换) ---
    input  wire [7:0]  s_axis_config_tdata,
    input  wire        s_axis_config_tvalid,
    output wire        s_axis_config_tready,
    
    // --- 数据输入通道 ---
    input  wire [31:0] s_axis_data_tdata,
    input  wire        s_axis_data_tvalid,
    output wire        s_axis_data_tready,
    input  wire        s_axis_data_tlast,   
    
    // --- 数据输出通道 ---
    output wire [31:0] m_axis_data_tdata,
    output wire [23:0] m_axis_data_tuser,
    output wire        m_axis_data_tvalid,
    input  wire        m_axis_data_tready,
    output wire        m_axis_data_tlast
);

    // 例化官方 FFT IP 核
    xfft_0 u_xfft (
        .aclk                  (aclk),
        .aresetn               (aresetn),
        
        // 接入动态配置通道
        .s_axis_config_tdata   (s_axis_config_tdata),  // 8'd1 为 FFT，8'd0 为 IFFT
        .s_axis_config_tvalid  (s_axis_config_tvalid), 
        .s_axis_config_tready  (s_axis_config_tready), 
        
        // 数据输入通道 
        .s_axis_data_tdata     (s_axis_data_tdata),
        .s_axis_data_tvalid    (s_axis_data_tvalid),
        .s_axis_data_tready    (s_axis_data_tready),
        .s_axis_data_tlast     (s_axis_data_tlast),
        
        // 数据输出通道 
        .m_axis_data_tdata     (m_axis_data_tdata),
        .m_axis_data_tuser     (m_axis_data_tuser),
        .m_axis_data_tvalid    (m_axis_data_tvalid),
        .m_axis_data_tready    (m_axis_data_tready),
        .m_axis_data_tlast     (m_axis_data_tlast),
        
        // 状态与事件通道 (悬空即可)
        .m_axis_status_tdata   (),
        .m_axis_status_tvalid  (),
        .m_axis_status_tready  (1'b1),
        
        .event_frame_started          (),
        .event_tlast_unexpected       (),
        .event_tlast_missing          (),
        .event_status_channel_halt    (),
        .event_data_in_channel_halt   (),
        .event_data_out_channel_halt  ()
    );

endmodule