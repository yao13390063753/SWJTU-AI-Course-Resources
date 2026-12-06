//顶层模块

module yqh_5407_8 (
    input clk,
    input f0,
    output f1
);

wire pedge; // 在 Verilog 中，用于连接两个模块端口的信号通常应该声明为 wire

//边沿检测模块
yqh_5407_8_1 yqh1(
    .clk(clk),
    .f0(f0),
    .pedge(pedge)
);

//脉冲信号产生模块
yqh_5407_8_2 yqh2(
    .clk(clk),
    .pedge(pedge),
    .f1(f1)
);

endmodule