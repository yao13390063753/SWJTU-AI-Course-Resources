module yqh_5407_6_2_2(  //输出选择信号（SEL）
	input clk,
//	input scan_en,
	input clk_1KHz,
	output reg [1:0] SEL
);

initial begin
	SEL = 2'b00;
end

always@(posedge clk_1KHz) begin
	//if(scan_en) begin
		if(SEL == 2'd2) begin
			SEL<= 2'd0; 
		end else begin
			SEL <= SEL + 1'b1;
		end
	//end
end

endmodule