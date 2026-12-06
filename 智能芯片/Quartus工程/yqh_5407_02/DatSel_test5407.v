`timescale 1ns/100ps
module DatSel_test5407();
reg [1:0] datain;
wire [3:0] dataout;

//实例化
IfDatSel5407 uut(
	.datain(datain),
	.dataout(dataout)
);

initial begin
	datain = 2'b00;
	#20;
	datain = 2'b01;
	#20;
	datain = 2'b10;
	#20;
	datain = 2'b11;
	#20;
end

endmodule
