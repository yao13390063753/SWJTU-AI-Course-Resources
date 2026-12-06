module yqh_5407_6_2_5(   //动态扫描
	input [1:0] SEL,
	output reg [7:0] DIG
);

always@(*) begin
	case(SEL)
		2'b00:DIG = 8'b00000100;
		2'b01:DIG = 8'b00000010;
		2'b10:DIG = 8'b00000001;
		default:DIG = 8'bx;
	endcase
end

endmodule