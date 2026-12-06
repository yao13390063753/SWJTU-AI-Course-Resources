module CaseDatSel5407(
	input [1:0] datain,
	output reg [3:0] dataout
);

always@(*) begin
	case(datain)
		2'b00:dataout = 4'b0001;
		2'b01:dataout = 4'b0010;
		2'b10:dataout = 4'b0100;
		2'b11:dataout = 4'b1000;
		default:dataout = 4'b0000;
	endcase
end

endmodule
