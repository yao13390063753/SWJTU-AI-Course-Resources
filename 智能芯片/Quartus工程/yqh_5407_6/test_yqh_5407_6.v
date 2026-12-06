`timescale 10 ns/ 1 ns  // 时间单位：10ns，精度：1ns（时钟周期=20ns，对应50MHz）
module test_yqh_5407_6();
	reg clk_in;                // 测试用系统时钟（50MHz）
	wire [7:0] DIG;            // 观测数码管位选
	wire [6:0] SEG;            // 观测数码管段选
	wire [1:0] SEL;            // 观测扫描控制信号
	wire clk_1kHz;             // 观测分频后的1kHz时钟
	wire [3:0] data;           // 观测要显示的数字
	wire [1:0] cnt;            // 观测计数器内部计数信号（核心新增）

	// 实例化顶层模块：连接所有观测信号
	yqh_5407_6 uut(
		.clk_in(clk_in),
		.clk_1kHz(clk_1kHz),
		.DIG(DIG),
		.SEL(SEL),
		.data(data),
		.SEG(SEG),
		.cnt(cnt)  // 连接 cnt 观测端口
	);

	// 生成50MHz系统时钟（周期=20ns：#1 翻转一次，10ns×2=20ns）
	initial begin
		clk_in = 1'b0;
	end
	always begin
		#1 clk_in = ~clk_in;
	end

endmodule