`timescale 1ns/1ns

module test_yqh_5407_0_3;

reg clk;
wire out;

yqh_5407_0_3 uut(
	.clk(clk),
	.out(out)
);

initial begin
	clk = 3'd0;
	#1000;
	$finish;
end

always begin
	clk = ~clk;
	#10;
end

endmodule