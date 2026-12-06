`timescale 1ns/100ps

module test5407;
reg clk;
reg rst_n;
reg [1:0] datain;
wire [5:0] dataout;
integer i;

M2 m2(
	.clk(clk),
	.rst_n(rst_n),
	.datain(datain),
	.dataout(dataout)
);

initial begin
	clk = 1'b0;
end

initial begin
	rst_n = 1'b0;
	#20;
	rst_n = 1'b1;
end

initial begin
	datain = 2'b00;
	@(posedge rst_n);
	for(i=0;i < 8;i = i+1) begin

		datain = 2'b11;
		#10;
		datain = 2'b11;
		#10;
		datain = 2'b00;
		#10;
		datain = 2'b01;
		#10;
		datain = 2'b00;
		#10;
		datain = 2'b11;
		#10;
		datain = 2'b01;
		#10;
		datain = 2'b00;
	end
end

always begin
	#5 clk = 1'b1;
	#5 clk = 1'b0;
end

endmodule