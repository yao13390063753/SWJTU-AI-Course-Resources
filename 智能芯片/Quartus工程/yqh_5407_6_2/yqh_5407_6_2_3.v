module yqh_5407_6_2_3(    //
	input [1:0] SEL,
	output reg [3:0] digit
);

always@(*) begin
	case(SEL)
		2'd0:digit = 4'd5;//5
		2'd1:digit = 4'd4;//4
		2'd2:digit = 4'd0;//0
		default:digit = 4'dx;
	endcase
end

endmodule