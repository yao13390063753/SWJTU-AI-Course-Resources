// 功能：生成时钟、复位、带抖动的按键输入，观察输出是否符合预期
`timescale 1ns/1ns  // 仿真时间单位：1ns，精度：1ns
module test_yqh_5407_7_2;
 
// 1. 声明测试信号（对应被测模块的输入/输出）
reg clk;          // 仿真50MHz时钟（输入被测模块）
reg rst_n;        // 仿真复位信号（输入被测模块）
reg key_in;       // 仿真带抖动的按键输入（输入被测模块）
wire key_flag;
reg upd;
wire key_state;
wire [6:0] SEG; // 被测模块输出：译码输出
wire [3:0] Q;     // 被测模块输出：计数输出
 
// 2. 实例化被测模块（将测试信号与模块端口连接）
yqh_5407_7_2 uut (
    .clk(clk),
    .rst_n(rst_n),
	.upd(upd),
    .key_in(key_in),
	.key_flag(key_flag),
	.key_state(key_state),
    .SEG(SEG),
    .Q(Q)
);

 
initial begin
    clk = 1'b0;
    rst_n = 1'b0;
	 key_in = 1'b0;
	 
	 #200
	 rst_n = 1'b1;
end
 
 
always begin //模仿抖动
	upd = 1'b1;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#(50*1000000);
	
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
   key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#(50*1000000);

	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#(50*1000000);
	
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
   key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#1000000;
	key_in = 1'b0;#1000000;
	key_in = 1'b1;#(50*1000000);
end
 
always begin
	#10 clk = ~clk;
end
endmodule