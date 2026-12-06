//计数器
module yqh_5407_7_4_3(
	input clk,
	//input rst,
	input [1:0] state,
	output reg cnt_done
);

//20ms
localparam N0 = 20'd1000000;
reg [19:0] cnt;

localparam 
    S1 = 2'd1,
    S3 = 2'd3;
	 
always@(posedge clk) begin
//	if(!rst) begin
//		cnt <= 20'd0;
//		cnt_done <= 1'b0;
//	end else begin
		if(state == S1 || state == S3)begin
			if(cnt == N0-1)begin
				cnt_done <= 1'b1;
				cnt <= 20'd0;
			end else begin
				cnt_done <= 1'b0;
				cnt <= cnt + 20'd1;
			end
		end else begin
			cnt <= 20'd0;
			cnt_done <= 1'b0;
		end
//	end
end

endmodule