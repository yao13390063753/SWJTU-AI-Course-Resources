`timescale 1ns/100ps

module test_Dat_Rx5407;

reg clk;
reg rst_n;
reg datain_valid;
reg [7:0] datain;
wire waitdata;
wire datavalid;
wire [7:0] data;

Dat_Rx5407 uut(
	.clk(clk),
	.rst_n(rst_n),
	.datain_valid(datain_valid),
	.datain(datain),
	.waitdata(waitdata),
	.datavalid(datavalid),
	.data(data)
);


always begin
	clk = ~clk;
	#10;
end

initial begin
	clk = 1'b0;
	rst_n = 1'b0;
	datain_valid = 1'b0;
	datain = 8'h00;

	#50;
	rst_n = 1'b1;

	@(posedge clk);
	datain = 8'h4;
	@(posedge clk);
	datain = 8'h8;
	@(posedge clk);
	datain_valid = 1'b1;
	datain = 8'h11;
	@(posedge clk);
	datain = 8'h22;
	@(posedge clk);
	datain = 8'h33;
	@(posedge clk);
	datain = 8'h44;
	@(posedge clk);
	datain = 8'h55;
	@(posedge clk);
	datain = 8'h66;

	@(posedge clk);
	datain_valid = 1'b0;
	datain = 8'h00;

	#300;
	$stop;
end

endmodule