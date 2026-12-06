module yqh_5407_6_2(
	input clk,
//	output scan_en,
//	output [15:0] cnt,
	output clk_1KHz,
	output [1:0] SEL,
	output [7:0] DIG,
	output [6:0] SEG,
	output [3:0] digit
	
);

wire [15:0] cnt;

//实例化
yqh_5407_6_2_1 yqh1(
	.clk(clk),
	.cnt(cnt),
//	.scan_en(scan_en)
	.clk_1KHz(clk_1KHz)
);

yqh_5407_6_2_2 yqh2(
	.clk(clk),
//	.scan_en(scan_en),
	.clk_1KHz(clk_1KHz),
	.SEL(SEL)
);

yqh_5407_6_2_3 yqh3(
	.SEL(SEL),
	.digit(digit)
);

yqh_5407_6_2_4 yqh4(
	.digit(digit),
	.SEG(SEG)
);

yqh_5407_6_2_5 yqh5(
	.SEL(SEL),
	.DIG(DIG)
);

endmodule