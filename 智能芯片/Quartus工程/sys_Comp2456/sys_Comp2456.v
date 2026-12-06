// 顶层系统：两个M序列串并转换模块 + 一个4位比较器
// 工程名建议：sys_Comp2456
// 复位方式：低电平复位，reset=0复位，reset=1工作
module sys_Comp2456(
    input        clock,
    input        reset,
    output [3:0] dataout
);

wire [3:0] randA;
wire [3:0] randB;
wire       validA;
wire       validB;
wire       gen_enable;

// 送入比较器前再锁存一次，保证dataA和dataB是同一时刻拼好的4位数据
reg [3:0] dataA_to_comp;
reg [3:0] dataB_to_comp;

assign gen_enable = 1'b1;

// A路：M序列 + 串并转换
S2P4_2456 #(
    .SEED(4'b0001)
) u_s2p_A (
    .clock         (clock),
    .reset         (reset),
    .datagen_en    (gen_enable),
    .dataout_valid (validA),
    .dataout_n     (randA)
);

// B路：M序列 + 串并转换，初值不同，避免和A路完全相同
S2P4_2456 #(
    .SEED(4'b1001)
) u_s2p_B (
    .clock         (clock),
    .reset         (reset),
    .datagen_en    (gen_enable),
    .dataout_valid (validB),
    .dataout_n     (randB)
);

// 当两路都拼满4位时，同时更新比较器输入
always @(posedge clock or negedge reset)
begin
    if(!reset)
    begin
        dataA_to_comp <= 4'd0;
        dataB_to_comp <= 4'd0;
    end
    else if(validA && validB)
    begin
        dataA_to_comp <= randA;
        dataB_to_comp <= randB;
    end
end

// 题目要求的比较器模块，外部端口名称和位宽保持不变
Comp2456 u_comp (
    .clock   (clock),
    .reset   (reset),
    .dataA   (dataA_to_comp),
    .dataB   (dataB_to_comp),
    .dataout (dataout)
);

endmodule
