`timescale 1ns/1ps

module test_Comp5407;

reg clock;
reg reset;
reg [3:0] dataA;
reg [3:0] dataB;
wire [3:0] dataout;

// 只例化比较器模块，不例化系统顶层
Comp5407 uut(
    .clock(clock),
    .reset(reset),
    .dataA(dataA),
    .dataB(dataB),
    .dataout(dataout)
);

// 产生时钟信号，周期20ns
always begin
    #10 clock = ~clock;
end

initial begin
    clock = 1'b0;
    reset = 1'b0;
    dataA = 4'd0;
    dataB = 4'd0;

    // 复位一段时间
    #40;
    reset = 1'b1;

    // 第1组：A > B，输出应为9
    dataA = 4'd9;
    dataB = 4'd7;
    #140;

    // 第2组：A < B，输出应为14
    dataA = 4'd2;
    dataB = 4'd14;
    #140;

    // 第3组：A < B，输出应为12
    dataA = 4'd5;
    dataB = 4'd12;
    #140;

    // 第4组：A > B，输出应为11
    dataA = 4'd11;
    dataB = 4'd9;
    #140;

    // 第5组：A = B，输出应为7
    dataA = 4'd7;
    dataB = 4'd7;
    #140;

    // 第6组：A > B，输出应为15
    dataA = 4'd15;
    dataB = 4'd3;
    #140;

    $stop;
end

endmodule