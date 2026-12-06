module cnt5407(
	input clk,
	input rst_n,
	output reg [3:0] cnt
);

always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		cnt <= 4'd0;
	end else begin
		if(cnt == 4'd10) begin
			cnt <= 4'd0;
		end else begin
			cnt <= cnt + 4'd1;
		end
	end
end

endmodule
