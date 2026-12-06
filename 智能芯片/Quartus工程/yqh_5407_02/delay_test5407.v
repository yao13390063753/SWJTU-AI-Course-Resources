`timescale 1ns/100ps
module delay_test5407();
reg clk;
reg rst_n;
reg [1:0] datain;
wire [1:0] sig5407;

//实例化
delay5407 uut(
	.clk(clk),
	.rst_n(rst_n),
	.datain(datain),
	.sig5407(sig5407)
);

initial begin
	clk = 1'b0;
	rst_n = 1'b0;
	#20;
	rst_n = 1'b1;
	datain = 2'b11;
	#20;
	datain = 2'b10;
end

always begin
	#10;
	clk = ~clk;
end

endmodule
