module digit_driver(
    input [2:0]SEL,
	 output reg [7:0]SEG
);
   always@(*)
	begin
	   if(SEL==3'd5)        SEG=8'b00100000;
	   else if(SEL==3'd4)   SEG=8'b00010000;
	   else if(SEL==3'd3)   SEG=8'b00001000;
	   else if(SEL==3'd2)   SEG=8'b00000100;
		else if(SEL==3'd1)   SEG=8'b00000010;
		else if(SEL==3'd0)   SEG=8'b00000001;
	end
endmodule