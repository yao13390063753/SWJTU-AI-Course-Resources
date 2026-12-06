module PnSeq_Gen4678
(
		clk,
		rst_n,
		
		seqout
);

	input  clk;
	input  rst_n;
	
	output seqout;
	
	reg    ShiftReg [ 1 : 7 ];
	
	/* 在此处用always时序逻辑结构实现伪随机序列产生*/
	always @(posedge clk or negedge rst_n)
	begin
		if (!rst_n)
		begin
			ShiftReg[7] <=1;
			ShiftReg[6] <=0;
			ShiftReg[5] <=0;
			ShiftReg[4] <=1;
			ShiftReg[3] <=1;
			ShiftReg[2] <=0;
			ShiftReg[1] <=1;
		end
		else 
		begin
			ShiftReg[7] <= ShiftReg[6];
			ShiftReg[6] <= ShiftReg[5];
			ShiftReg[5] <= ShiftReg[4];
			ShiftReg[4] <= ShiftReg[3];
			ShiftReg[3] <= ShiftReg[2];
			ShiftReg[2] <= ShiftReg[1];
			ShiftReg[1] <= (ShiftReg[7] ^ ShiftReg[4]) ^ (ShiftReg[3] ^ ShiftReg[2]);
		end
	end
	
	assign seqout = ShiftReg[ 7 ];
	
endmodule