`timescale 1ns/100ps

module test_Dat_Rx5407;

reg clk;
reg rst_n;
reg dataout_valid;
reg [7:0] dataout;
wire waitdata;
wire datavalid;
wire [7:0] data;

//实例化
Dat_Rx5407 uut(
	.clk(clk),
	.rst_n(rst_n),
	.dataout_valid(dataout_valid),
	.dataout(dataout),
	.waitdata(waitdata),
	.datavalid(datavalid),
	.data(data)
);

initial begin
	clk = 1'b0;
	rst_n = 1'b0;
	dataout_valid = 1'b0;
	dataout = 8'b00000000;
	#50;
	rst_n = 1'b1;
	
	@(posedge waitdata);
	@(posedge clk);
	dataout_valid = 1'b1;
	dataout = 8'b00000001;
	@(posedge clk);
	dataout = 8'b00000010;
	@(posedge clk);
	dataout = 8'b00000100;
	@(posedge clk);
	dataout = 8'b00001000;
	@(posedge clk);
	dataout = 8'b00010000;
	@(posedge clk);
	dataout = 8'b00100000;
	@(posedge clk);
	dataout_valid = 1'b0;
	@(posedge clk);
	dataout = 8'b00000000;
end

always begin
	clk = ~clk;
	#10;
end
endmodule