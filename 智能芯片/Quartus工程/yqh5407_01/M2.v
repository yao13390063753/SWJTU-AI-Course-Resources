`timescale 1ns/100ps

module test5407;
reg clk;
reg rst;
reg datain1;
reg [3:0] datain2;
integer i;

initial begin
	clk = 1'b0;
end

initial begin
	rst = 1'b1;
	@(posedge clk);
	rst = 1'b0;
	repeat(1) @(posedge clk);
	rst = 1'b1;
end

initial begin
	datain1 = 1'b0;
	for(i = 0;i < 8;i=i+1) begin
	 @(posedge clk);datain1 = ~datain1;
	end
end

initial begin
	datain2 = 4'b0000;
	forever begin 
		@(posedge clk);
		datain2 = $random % 16;
	end
end

always begin
	#7.5 clk = ~clk;
	#2.5 clk = ~clk;
end

	endmodule