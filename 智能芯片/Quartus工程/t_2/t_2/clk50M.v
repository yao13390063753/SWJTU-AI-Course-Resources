 module clk50M(
    input clk,
	 output reg [2:0]SEL
);
   always@(posedge clk)
	begin
	    if(SEL<=3'd5)  SEL<=SEL+1'b1;
		 else        SEL<=1'b0;
	end
endmodule