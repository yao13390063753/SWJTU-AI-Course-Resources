module IfDatSel5407(
	input [1:0] datain,
	output reg [3:0] dataout
);

always@(*) begin
	if(datain == 2'b00) dataout = 4'b0001;
	else if(datain == 2'b01) dataout = 4'b0010;
	else if(datain == 2'b10) dataout = 4'b0100;
	else if(datain == 2'b11) dataout = 4'b1000;
	else dataout = 4'b0000;
end

endmodule
