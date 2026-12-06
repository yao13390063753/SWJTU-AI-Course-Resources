module PixDat_Gen4678(
    clk,
    rst_n,
    datagen_en,
    dataout_valid,
    dataout
);

input           clk;
input           rst_n;
input           datagen_en;
output          dataout_valid;
output  [3:0]   dataout;

reg     [3:0]   DatReg;
reg             delay_datagen_en;
reg     [2:0]   cnt_dout;
reg             dataout_valid;
reg             dly;

wire            serlDat_PnSeq;

/* 伪随机序列发生器，输出 1 位串行随机数 */
PnSeq_Gen4678 gen_pnseq4678 (
    .clk     (clk),
    .rst_n   (rst_n),
    .seqout  (serlDat_PnSeq)
);

/* 串并转换：连续 4 位串行随机数转成 4 位并行随机数 */
always @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    begin
        DatReg <= 4'b0000;
    end
    else
    begin
        DatReg[3] <= DatReg[2];
        DatReg[2] <= DatReg[1];
        DatReg[1] <= DatReg[0];
        DatReg[0] <= serlDat_PnSeq;
    end
end

assign dataout = DatReg;

/* 对 datagen_en 延迟两拍，用来检测上升沿 */
always @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    begin
        dly              <= 1'b0;
        delay_datagen_en <= 1'b0;
    end
    else
    begin
        dly              <= datagen_en;
        delay_datagen_en <= dly;
    end
end

/* 当 datagen_en 有效后，连续输出 6 个 4 位随机数 */
always @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    begin
        cnt_dout <= 3'b000;
    end
    else if(datagen_en && !delay_datagen_en)
    begin
        cnt_dout <= cnt_dout + 3'b001;
    end
    else if((cnt_dout > 3'b000) && (cnt_dout < 3'b110))
    begin
        cnt_dout <= cnt_dout + 3'b001;
    end
    else
    begin
        cnt_dout <= 3'b000;
    end
end

/* 输出有效标志 */
always @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    begin
        dataout_valid <= 1'b0;
    end
    else if(cnt_dout != 3'b000)
    begin
        dataout_valid <= 1'b1;
    end
    else
    begin
        dataout_valid <= 1'b0;
    end
end

endmodule