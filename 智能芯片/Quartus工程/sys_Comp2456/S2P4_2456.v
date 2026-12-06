// 4位伪随机数据生成模块
// 思路：M序列产生1位串行数据，再串并转换成4位并行数据
module S2P4_2456 #(
    parameter SEED = 4'b0001       // 传给M序列发生器的初值，不能为0
)(
    input        clock,
    input        reset,            // 低电平复位
    input        datagen_en,       // 生成使能
    output       dataout_valid,    // 每拼满4位后拉高1拍
    output [3:0] dataout_n         // 4位伪随机并行数据
);

reg [3:0]  DatReg;
reg        delay_datagen_en;
reg [1:0]  cnt_out;
reg        dataout_valid_n;
wire       dataout;                // M序列串行输出

// 例化4位M序列发生器
MSeq2456 #(
    .SEED(SEED)
) m_sequence_generator (
    .clock (clock),
    .reset (reset),
    .m_bit (dataout)
);

// 串行转4位并行寄存器：datagen_en有效时，每拍移入1位
always @(posedge clock or negedge reset)
begin
    if(!reset)
    begin
        DatReg <= 4'd0;
    end
    else if(datagen_en)
    begin
        DatReg[3] <= DatReg[2];
        DatReg[2] <= DatReg[1];
        DatReg[1] <= DatReg[0];
        DatReg[0] <= dataout;
    end
end

assign dataout_n = DatReg;

// 使能信号延迟1拍，用来检测datagen_en上升沿
always @(posedge clock or negedge reset)
begin
    if(!reset)
        delay_datagen_en <= 1'b0;
    else
        delay_datagen_en <= datagen_en;
end

// 计数器：计满4位，即0、1、2、3循环
always @(posedge clock or negedge reset)
begin
    if(!reset)
    begin
        cnt_out <= 2'd0;
    end
    else if(datagen_en && !delay_datagen_en)
    begin
        cnt_out <= 2'd0;
    end
    else if(datagen_en)
    begin
        if(cnt_out == 2'd3)
            cnt_out <= 2'd0;
        else
            cnt_out <= cnt_out + 2'd1;
    end
    else
    begin
        cnt_out <= 2'd0;
    end
end

// 当cnt_out为3时，表示当前第4位正在装入，数据拼接完成
always @(posedge clock or negedge reset)
begin
    if(!reset)
        dataout_valid_n <= 1'b0;
    else if(datagen_en && (cnt_out == 2'd3))
        dataout_valid_n <= 1'b1;
    else
        dataout_valid_n <= 1'b0;
end

assign dataout_valid = dataout_valid_n;

endmodule
