module yqh_5407_7_5(
	input clk,
	input rst_n,
	input key_in,
	output [3:0] Q,
	output [6:0] SEG
);
 
// 中间信号定义（模块间互联）
wire pedge;       // 按键上升沿
wire nedge;       // 按键下降沿
wire cnt_full;    // 20ms计时满
wire en_counter;  // 计数器使能
wire key_flag;    // 有效按下标志
wire key_state;   // 按键稳定状态
 
 
//20ms计数器模块
yqh_5407_7_5_1 yqh1(
	.clk(clk),
	.rst_n(rst_n),
	.en_counter(en_counter),
	.cnt_full(cnt_full)
);
 
//边沿检测模块
yqh_5407_7_5_2 yqh2(
	.clk(clk),
	.rst_n(rst_n),
	.key_in(key_in),
	.pedge(pedge),
	.nedge(nedge)
);
 
//有限状态机模块
yqh_5407_7_5_3 yqh3(
	.clk(clk),
	.rst_n(rst_n),
	.pedge(pedge),
	.nedge(nedge),
	.cnt_full(cnt_full),
	.en_counter(en_counter),
	.key_flag(key_flag),
	.key_state(key_state)
);
 
yqh_5407_7_5_4 yqh4(
	.clk(clk),
	.rst_n(rst_n),
	.key_flag(key_flag),
	.Q(Q),
	.SEG(SEG)
);
 
endmodule