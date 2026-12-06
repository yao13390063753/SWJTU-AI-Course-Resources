module PixDat_Gen5407(
	input clk,
	input rst_n,
	input datagen_en,   //随机数输出使能
	output reg dataout_valid,  //随机数输出有效
	output [7:0] dataout  //随机数据输出
);

reg [7:0] DatReg;   //数据输出寄存器
reg [2:0] cnt_dout;   //计数器
reg delay_datagen_en;   //延时一拍判断上升沿
wire seqout;

PnSeq_Gen5407 p1(
	.clk(clk),
	.rst_n(rst_n),
	.seqout(seqout)
);

//串并变换
always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		DatReg <= 8'b0;
	end else begin  //串行伪随机序列一次写入寄存器
//		DatReg <= {DatReg[6:0],seqout};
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
assign dataout = DatReg;  //输出8位并行随机数据


//使能信号延时
always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		delay_datagen_en <= 1'b0;
	end else begin
		delay_datagen_en <= datagen_en;
	end
end

//输出数据计数
always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		cnt_dout <= 3'd0;  //计数器初值置0
	end else begin
		if(!delay_datagen_en&&datagen_en) begin  //使能信号出现上升沿
			cnt_dout <= cnt_dout +3'b1;  //开始计数 
		end else if(cnt_dout > 3'd0 && cnt_dout <= 3'd6) begin
			cnt_dout <= cnt_dout +3'b1;
		end else begin
			cnt_dout <= 3'd0;
		end
	end
end

//产生数据输出有效信号
always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		dataout_valid <= 1'b0;
	end else begin
		if(cnt_dout > 3'd0 && cnt_dout <= 3'd6) begin
			dataout_valid <= 1'b1;
		end else dataout_valid <= 1'b0;
	end 
end

endmodule