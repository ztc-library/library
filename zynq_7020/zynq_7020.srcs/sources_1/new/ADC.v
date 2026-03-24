    `timescale 1ns / 1ps
    
    
    module ADC(
        input              AD_CLK,        //
        //A通道数字输出
        input              DCOA  ,        //AD9268输出时钟
        input  [13:0]      DATA_ADC_A  ,     //AD输出数字信号
        input              ORA,           //A通道溢出
        input              PDWN,        
        input              SYNC,       
        output                AD_CLK_p,           //输出给AD的差分信号
        output                AD_CLK_n,            //输出给AD的差分信号  
        output              Data_valid,
        output [13:0]      ADC_OUT_A
    
        );
    
    reg[13:0]   DOUT_A;           //寄存DAT_ADC数字信号
    reg[0:0]    Value;
    assign ADC_OUT_A = DOUT_A;
    assign Data_valid = Value;
    
    assign PDWN = 1'b0;
    assign SYNC = 1'b0;
    always @ (posedge DCOA) begin  
        DOUT_A    <= DATA_ADC_A; 
        Value    <= 1'b1;
    end 
    
    
    
    
    OBUFDS #(
       .IOSTANDARD("DEFAULT"), // Specify the output I/O standard
       .SLEW("SLOW")           // Specify the output slew rate
    ) OBUFDS_inst (
       .O(AD_CLK_p),     // Diff_p output (connect directly to top-level port)
       .OB(AD_CLK_n),   // Diff_n output (connect directly to top-level port)
       .I(AD_CLK)      // Buffer input
    );
    
    endmodule
