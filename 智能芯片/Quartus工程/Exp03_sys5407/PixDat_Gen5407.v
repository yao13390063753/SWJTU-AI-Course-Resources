module PixDat_Gen5407(
	input clk,
	input rst_n,
	input datagen_en,   
	output reg dataout_valid,  
	output [7:0] dataout  
);

reg [7:0] DatReg;
reg [2:0] cnt_dout;   
reg delay_datagen_en; 
wire seqout;

PnSeq_Gen5407 p1(
	.clk(clk),
	.rst_n(rst_n),
	.seqout(seqout)
);

always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		DatReg <= 8'b0;
	end else begin  
		DatReg[7] <= DatReg[6];
		DatReg[6] <= DatReg[5];
		DatReg[5] <= DatReg[4];
		DatReg[4] <= DatReg[3];
		DatReg[3] <= DatReg[2];
		DatReg[2] <= DatReg[1];
		DatReg[1] <= DatReg[0];
		DatReg[0] <= seqout;
	end
end
assign dataout = DatReg;  

always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		delay_datagen_en <= 1'b0;
	end else begin
		delay_datagen_en <= datagen_en;
	end
end


always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		cnt_dout <= 3'd0;  
	end else begin
		if(!delay_datagen_en&&datagen_en) begin  
			cnt_dout <= cnt_dout +3'b1;  
		end else if(cnt_dout > 3'd0 && cnt_dout < 3'd6) begin
			cnt_dout <= cnt_dout +3'b1;
		end else begin
			cnt_dout <= 3'd0;
		end
	end
end


always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		dataout_valid <= 1'b0;
	end else begin
		if(cnt_dout!=3'b0) begin
			dataout_valid <= 1'b1;
		end else dataout_valid <= 1'b0;
	end 
end

endmodule