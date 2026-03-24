`timescale 1ns / 1ps

module bram_data(
    input clk,
    input rst_n,
    input [13:0]Adc_Data,
    input Write_En,
    output [31:0] addrb,
    output reg [3:0]web,
    output enb, 
    output reg [31:0] dinb,     
    output rstb
    );
    
    localparam IDLE     = 1'b0;
    localparam WRITE    = 1'b1;
    
    reg [31:0]       addr;       
    reg             web;        // Ð´Ê¹ÄÜ (1=Ð´, 0=¶Á)    
    reg [0:0]       wrState;      // ×´Ì¬»ú×´Ì¬
    wire [31:0] Comb_Data;
    assign rstb = 1'b0;
    assign enb = 1'b1;
    assign addrb = addr;
    assign Comb_Data = {16'd0,Adc_Data};
    
    
    
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin 
            wrState <= IDLE;
            addr[31:0]    <= 32'd0;
            web[3:0]     <= 4'd0;      
            dinb[31:0]    <= 32'd0;        
        end
        case(wrState)
            IDLE: begin                  
                if(Write_En)    begin
                    wrState[0:0] <= WRITE;
                    dinb[31:0] <= Comb_Data[31:0];
                    web <= 4'b1111;
                    addr[31:0]    <= 32'd0;
                end else begin
                    wrState <= wrState;
                    web <= 4'd0;
                    addr[31:0] <= 32'd0;
                    dinb[31:0] <= 32'd0;
                end
            end
            WRITE: begin
                if(addr[31:0] >= 32'd131068) begin   
                    wrState[0:0] <= IDLE;                    
					web[3:0]          <= 4'd0;
					addr[31:0]  <= 32'd0;
					dinb[31:0]        <= 32'd0;              
                end 
                else begin
                    wrState[0:0] <= wrState[0:0];	
					web[3:0]     <= 4'b1111;	
                    dinb[31:0] <= Comb_Data[31:0];                      
                    addr[31:0]  <= addr[31:0] + 32'd4; 
                end                                               
            end
        endcase
    end
 
endmodule
