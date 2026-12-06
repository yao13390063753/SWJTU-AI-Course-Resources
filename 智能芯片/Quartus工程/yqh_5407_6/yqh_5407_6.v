module yqh_5407_6(
    clk_in,      // 系统输入时钟（50MHz）
    clk_1kHz,    // 分频后的1kHz时钟
	// clk_1Hz_ext,
    DIG,         // 数码管位选信号
    SEL,         // 扫描控制信号
    data,        // 要显示的数字（5、4、0）
    SEG,         // 数码管段选信号
    cnt          // 计数器内部计数信号（供仿真观测）
);
	input clk_in;   
	//input clk_1Hz_ext;
	output clk_1kHz;   
	output [1:0] SEL;
	output [3:0] data;    
	output [7:0] DIG;     
	output [6:0] SEG;     
	output [1:0] cnt;     // 增加 cnt 输出端口（传递计数器的 cnt 信号）

	// 子模块调用：补充 cnt 端口连接
	yqh_5407_6_1 a(clk_in, clk_1kHz);       // 分频器（50MHz→1kHz，需确保该模块存在）
	yqh_5407_6_2 b(clk_1kHz, SEL, cnt);                // 计数器：连接 cnt 输出
	yqh_5407_6_3 e(SEL, data);                         // 数据选择：SEL→data（5/4/0）
	yqh_5407_6_4 c(data, SEG);                         // 段选：data→SEG（数码管段码）
	yqh_5407_6_5 d(SEL, DIG);                          // 位选：SEL→DIG（控制哪个数码管亮）
endmodule