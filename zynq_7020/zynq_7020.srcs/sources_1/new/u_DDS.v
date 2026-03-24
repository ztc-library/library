`timescale 1ns / 1ps
module DDS(
    input clk,
    input reset_n,
    output [11:0] wave_out // 修改为12位输出
);

//wire reset_n;
wire [31:0] Fword;
wire [14:0] Pword;//Fword和Pword相当于事先定义好的可以修改的常量，不会在程序里再做赋值，所以做成wire型变量；
assign Fword=32'd131072;
//Fword=Fout/0.011641532;  Fword = (参考时钟/输出信号频率 * 2^32)
//例 10k--858993；100k--8589933；5k--429497；

assign Pword=13'b0;


wire [11:0] wave_data;
reg  [11:0] wave_data_r;
reg  [31:0] Fcnt;        //Fcnt是相位累加器，频率控制数字对他起作用；
wire [14:0] rom_addr;    //reg和wire是两种变量类型，基于时序逻辑时一定要用reg，@语句中只能够对reg变量进行赋值；

assign wave_out=wave_data_r;

always @(posedge clk or negedge reset_n)
   begin
	if(!reset_n)
		Fcnt <= 32'd0;//Fcnt：相位累加器，Fcnt是一个32位数字；
	else
		Fcnt <= Fcnt + Fword;//每次时钟tik，Fcnt总是步进Fword次；
   end
   
assign rom_addr = Fcnt[31:17] + Pword;

assign dac_clk = clk;

blk_mem_gen_0 rom(
	.addra(rom_addr),
	.clka(dac_clk),
	.douta(wave_data)
	);
    
always @(posedge dac_clk)
begin
	wave_data_r <= wave_data;
end



endmodule
