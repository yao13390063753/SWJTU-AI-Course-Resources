module PnSeq_Gen5407(
	input clk,
	input rst_n,
	output seqout
);

reg [7:1] Shiftreg;

always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		Shiftreg[7] <= 1'b0;
		Shiftreg[6] <= 1'b1;
		Shiftreg[5] <= 1'b1;
		Shiftreg[4] <= 1'b0;
		Shiftreg[3] <= 1'b0;
		Shiftreg[2] <= 1'b0;
		Shiftreg[1] <= 1'b0;
	end else begin
		Shiftreg[7] <= Shiftreg[6];
		Shiftreg[6] <= Shiftreg[5];
		Shiftreg[5] <= Shiftreg[4];
		Shiftreg[4] <= Shiftreg[3];
		Shiftreg[3] <= Shiftreg[2];
		Shiftreg[2] <= Shiftreg[1];
		Shiftreg[1] <= Shiftreg[7]^Shiftreg[4]^Shiftreg[3]^Shiftreg[2];
	end
end

assign seqout = Shiftreg[7];

endmodule