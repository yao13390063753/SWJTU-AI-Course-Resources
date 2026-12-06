module yqh_5407_0_3(
	input clk,
	output reg out
);

reg [2:0] cnt;
localparam N0 = 3'd7;
localparam TH0 = 3'd2;

initial begin
	cnt = 3'd0;
end

always@(posedge clk) begin
	if(cnt == N0 -1) begin
		cnt <= 3'd0;
	end else begin
		cnt <= cnt + 3'd1;
	end
	if(cnt < TH0) begin
		out <= 1'b1;
	end else begin
		out <= 1'b0;
	end
end

endmodule