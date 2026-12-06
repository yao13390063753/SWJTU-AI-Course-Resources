`timescale 1ns/100ps

module test_PixDatGen5407;

reg clk;
reg rst_n;
reg datagen_en;
wire dataout_valid;
wire [7:0] dataout;

//实例化
PixDat_Gen5407 uut(
	.clk(clk),
	.rst_n(rst_n),
	.datagen_en(datagen_en),
	.dataout_valid(dataout_valid),
	.dataout(dataout)
);

initial begin
	clk = 1'b0;
	rst_n = 1'b0;
	datagen_en = 1'b0;
	#50;
	rst_n = 1'b1;
	#50;
	datagen_en = 1'b1;
	#10;
	datagen_en = 1'b0;
end

always begin
	clk = ~clk;
	#10;
end

endmodule