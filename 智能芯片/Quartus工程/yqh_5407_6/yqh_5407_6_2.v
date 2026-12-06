module yqh_5407_6_2(clk_1kHz, SEL, cnt); // 正确：英文逗号分隔
	input clk_1kHz;
	output reg [1:0]SEL;
	output reg [1:0] cnt;
	
	initial begin
		cnt = 2'b00;
		SEL = 2'b00;
	end
	
	always @(posedge clk_1kHz) 
	begin
		if(cnt == 2'b10) begin
			cnt <= 2'b00;
			SEL <= 2'b00;
		end else begin
			cnt <= cnt + 1'b1;
		end
		SEL <= cnt;
	end
endmodule