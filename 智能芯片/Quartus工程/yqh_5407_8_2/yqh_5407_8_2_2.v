//产生0.3ms高电平
module yqh_5407_8_2_2(
	input clk,
	input pedge,
	output reg f1
);

reg [10:0] cnt;
reg flag;

initial begin
    cnt  = 11'd0;
    flag = 1'b0;
    f1   = 1'b0;
end

localparam N0 = 11'd1808;
//300000ns/166ns =1808

always@(posedge clk) begin
	if(!flag) begin
		f1 <= 1'b0;
		if(pedge) begin
			flag <= 1'b1;
			cnt <= 11'b0;
			f1 <= 1'b1;
		end
	end else begin
		if(cnt == N0-1) begin
			flag <= 1'b0;
			f1 <= 1'b0;
			cnt <= 11'b0;
		end else begin
			cnt <= cnt + 1'b1;
			f1 <= 1'b1;
		end
	end
end

endmodule