`timescale 1ns/1ns

module test_yqh_5407_0;

reg clk;
wire out;

//实例化被测模块
yqh_5407_0 uut (
    .clk(clk),
    .out(out)
);

//时钟生成
always begin
    #10 clk = ~clk;
end

initial begin
    clk = 1'b0;

    #10000;
end

endmodule