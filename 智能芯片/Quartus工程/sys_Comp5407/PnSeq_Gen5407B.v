module PnSeq_Gen5407B(
	input clk,
	input rst_n,
	input en,
	output seqout
);

reg [1:4] Shiftreg;

always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		Shiftreg[4] <= 1'b0;
		Shiftreg[3] <= 1'b0;
		Shiftreg[2] <= 1'b1;
		Shiftreg[1] <= 1'b1;
	end else if(en) begin
		Shiftreg[4] <= Shiftreg[3];
		Shiftreg[3] <= Shiftreg[2];
		Shiftreg[2] <= Shiftreg[1];
		Shiftreg[1] <= Shiftreg[3]^Shiftreg[2];
	end
end

assign seqout = Shiftreg[4];

endmodule