module yqh_5407_6_1 (clk_in,clk_1kHz); //将50MHz转换为1kHz的分频器
	input clk_in;
	output reg clk_1kHz;
	reg[14:0] cnt;
	initial begin
		cnt = 15'b000000000000000;
		clk_1kHz = 1'b0;
	end
	always@(posedge clk_in) begin
		if(cnt == 15'b110000110100111)  //计数器记到24999
			begin
			cnt <= 15'b000000000000000;
			clk_1kHz <= ~clk_1kHz;
			end
		else
			cnt <= cnt+1;
		end
endmodule
