`timescale 1ns/1ns

module test_yqh_5407_6_2;

reg clk;
//wire [15:0] cnt;
//wire scan_en;
wire clk_1KHz;
wire [1:0] SEL;
wire [7:0] DIG;
wire [6:0] SEG;
wire [3:0] digit;

//实例化
yqh_5407_6_2 uut(
	.clk(clk),
//	.cnt(cnt),
//	.scan_en(scan_en),
	.clk_1KHz(clk_1KHz),
	.SEL(SEL),
	.DIG(DIG),
	.SEG(SEG),
	.digit(digit)
);

always begin
	clk = ~clk;
	#10;
end

initial begin
	clk = 1'b0;
end

endmodule