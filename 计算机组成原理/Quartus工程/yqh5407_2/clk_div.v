//分频模块
module clk_div(
	input clk,
	input rst_n,
	output reg scan_clk
);

reg [31:0] cnt;
//50M / 500= 100000,100000/2 = 50000
localparam TH0 = 50000; 
always @(posedge clk or negedge rst_n) begin	
	if(!rst_n) begin
		cnt <= 32'd0;
		scan_clk <= 1'b0;
	end else begin
		if(cnt == TH0-1) begin
			cnt <= 32'd0;
			scan_clk <= ~scan_clk;
		end else begin
			cnt <= cnt + 1'b1;
		end
	end
		// 假设开发板主时钟是 50MHz
        // 计数到 49999 翻转一次
        // 最终得到约 500Hz 的扫描时钟

end

endmodule