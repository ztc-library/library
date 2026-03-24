`timescale 1ns / 1ps

module Bram1_Read(
        input          	  rstb,
		input            clk_bram,		
		input           readEnFFT,     //启动读数据
		
//********************************//	

	    output     reg start,
		output         ram_clk,
		output         [31:0]addrb,	
		output         [3:0] web ,   //有哪些字节被输入进去 当web=0110,则输入数据的中间两个字节有效
		output         enb,          //ram 读写的使能信号
		output         ram_rst      //ram复位信号，高电平有效		
		
		); 
	
	localparam IDLE = 1'b0;
	localparam READ = 1'b1;
		
	//PL读RAM
	reg  [0:0] readEnReg1;	//对读信号延迟一个clk
	reg  [0:0] rdState;		//读数据状态：0代表IDLE.1代表正在读
	reg  [31:0]addrbRead;	//读数据地址
	
	//Other signals
    assign    ram_rst = 1'b0;
    assign    ram_clk =clk_bram;  
    assign    enb = 1'b1;
	assign    addrb = addrbRead;
	assign    web =  4'b0000;

/**************    PL 读出BRAM    **************/
	always@(posedge clk_bram)begin
		if(!rstb)begin
			readEnReg1 <= 1'b0;	
		end 
		else begin
			readEnReg1 <= readEnFFT;		
		end		
	end	

	
	always@(posedge clk_bram)begin
		if(!rstb)begin
			rdState    		<= 1'b0;
			addrbRead[31:0] <= 32'd0;
			start  <= 1'b0;
		end 
		else begin 
			case(rdState)
			IDLE:
				if(readEnFFT&~readEnReg1)begin							    
					rdState    <= 1'b1;		
					start  <= 1'b1;
					addrbRead[31:0]  <= 32'd0;				
				end else begin
					rdState    <= 1'b0;
					addrbRead[31:0]  <= 32'd0;
				end
			READ:
				if(addrbRead[31:0] >= 32'd132)begin  //地址超限   124正好对应第32位数
					rdState[0:0] <= 1'b0;					
					addrbRead[31:0]  <= 32'b0;
				end else begin                              //达到最高限度
					addrbRead[31:0]  <= addrbRead[31:0] + 32'd4; 				
					rdState[0:0]     <= rdState[0:0];
					
				end
			endcase
		end
	end	


endmodule
