module yqh_5407_6_3(SEL,data);
	input [1:0] SEL;
	output reg[3:0] data;
	always @(SEL)
	begin
		case (SEL)
			2'b00:data <= 4'b0000;  //5
			2'b01:data <= 4'b0100;  //4
			2'b10:data <= 4'b0101;  //0
			default:data <= 4'bx;
		endcase
	end
endmodule
