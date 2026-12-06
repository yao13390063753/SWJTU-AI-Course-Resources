`timescale 1ns/1ns

module test_yqh_5407_5;
reg clkin;
reg sel;
reg rst;
wire clk_out;

yqh_5407_5 uut(
	.clkin(clkin),
	.sel(sel),
	.rst(rst),
	.clk_out(clk_out)
);

always begin
	clkin = ~ clkin;
	#10;
end

initial begin
	clkin = 1'b0;
	rst = 1'b0;
	sel = 1'b0;
	#50;
	
	rst = 1'b1;
	#5000000;
	sel = 1'b1;
	#5000000;
	$finish;
end
endmodule
