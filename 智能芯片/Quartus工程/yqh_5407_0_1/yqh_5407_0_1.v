module yqh_5407_0_1 (
    input clk,
	 input rst,
    output reg [3:0] Q
);

always@(posedge clk or negedge rst) begin 
	if(rst) begin
		Q[0] <= ~Q[3];
		Q[1] <= Q[0];
		Q[2] <= Q[1];
		Q[3] <= Q[2];
	end else Q = 4'b0000;
end

endmodule