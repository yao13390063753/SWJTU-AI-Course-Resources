module sys_Comp5407(
    input clock,
    input reset,
    output [3:0] dataout
);

wire seqoutA;
wire seqoutB;

reg [3:0] dataA;
reg [3:0] dataB;

reg [2:0] cnt;
wire pn_en;

// 五拍计数器：0,1,2,3,4 循环
always @(posedge clock or negedge reset) begin
    if(!reset)
        cnt <= 3'd0;
    else if(cnt == 3'd4)
        cnt <= 3'd0;
    else
        cnt <= cnt + 3'd1;
end

// 第4拍更新一次伪随机序列，同时串并移入一位
assign pn_en = (cnt == 3'd4);

// A路伪随机序列发生器
PnSeq_Gen5407A u1(
    .clk(clock),
    .rst_n(reset),
    .en(pn_en),
    .seqout(seqoutA)
);

// B路伪随机序列发生器
PnSeq_Gen5407B u2(
    .clk(clock),
    .rst_n(reset),
    .en(pn_en),
    .seqout(seqoutB)
);

// 串并变换A：只有 pn_en 有效时才移入新的一位
always @(posedge clock or negedge reset) begin
    if(!reset) begin
        dataA <= 4'b0000;
    end
    else if(pn_en) begin
        dataA[3] <= dataA[2];
        dataA[2] <= dataA[1];
        dataA[1] <= dataA[0];
        dataA[0] <= seqoutA;
    end
    else begin
        dataA <= dataA;
    end
end

// 串并变换B：只有 pn_en 有效时才移入新的一位
always @(posedge clock or negedge reset) begin
    if(!reset) begin
        dataB <= 4'b0000;
    end
    else if(pn_en) begin
        dataB[3] <= dataB[2];
        dataB[2] <= dataB[1];
        dataB[1] <= dataB[0];
        dataB[0] <= seqoutB;
    end
    else begin
        dataB <= dataB;
    end
end

// 比较器模块
Comp5407 u3(
    .clock(clock),
    .reset(reset),
    .dataA(dataA),
    .dataB(dataB),
    .dataout(dataout)
);

endmodule