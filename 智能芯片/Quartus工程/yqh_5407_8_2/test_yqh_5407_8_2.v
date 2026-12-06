`timescale 1ns/1ns

module test_yqh_5407_8_2;

reg clk;
reg f0;
wire pedge;
wire f1;

//实例化 
yqh_5407_8_2 uut(
	.clk(clk),
	.f0(f0),
	.pedge(pedge),
	.f1(f1)
);
//时钟信号为6MHz,一个周期为166.66ns
//83.33ns翻转一次
always begin
	clk = ~clk;
	#83;
end
//测试f0的占空比不同时，f1始终稳定输出0.3ms高电平
//假设f0为1KHz=1000000ns
initial begin
	clk = 1'b0;
	f0 = 1'b0;
	#1000000;
	
	f0 = 1'b1;  //占空比80%
	#(1000000*0.8);
	f0 = 1'b0;
	#(1000000*0.2);
	
	f0 = 1'b1;
	#(1000000*0.6);
	f0 = 1'b0;
	#(1000000*0.4);
	
	f0 = 1'b1;
	#(1000000*0.2);
	f0 = 1'b0;
	#(1000000*0.8);
	
	$finish;
end

endmodule
