`timescale 1ns/100ps

module test_yqh5407_0_2;

reg clk;
reg rst_n;

wire [7:0] Seg;
wire [2:0] SEL;

yqh5407_0_2 uut(
    .clk(clk),
    .rst_n(rst_n),
    .Seg(Seg),
    .SEL(SEL)
);

// 产生时钟，周期20ns，对应50MHz
always begin
    #10 clk = ~clk;
end

initial begin
    clk = 1'b0;
    rst_n = 1'b0;

    #50;
    rst_n = 1'b1;

    // 仿真一段时间，观察SEL循环和Seg变化
    #10000000;

    $stop;
end

initial begin
    $monitor("time=%0t | rst_n=%b | SEL=%d | Seg=%h",
             $time, rst_n, SEL, Seg);
end

endmodule