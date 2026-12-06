`timescale 1ns/1ps

module tb_yqh5407_7;

reg clk;
reg rst_n;
reg key_step;

wire [7:0] seg;
wire [2:0] sel;

yqh5407_7 dut (
    .clk(clk),
    .rst_n(rst_n),
    .key_step(key_step),
    .seg(seg),
    .sel(sel)
);

// 100MHz 仿真时钟，周期 10ns
// 只是仿真用，实际板子上你用的是数字时钟
initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
end

// 模拟按键：按下保持一段时间，再松开
task press_key;
begin
    key_step = 1'b0;   // 按下 BT0，低电平有效
    #500;
    key_step = 1'b1;   // 松开
    #500;
end
endtask

initial begin
    // 初始状态
    rst_n = 1'b0;
    key_step = 1'b1;

    // 复位一段时间
    #100;
    rst_n = 1'b1;

    // 等 ROM 输出稳定
    #1000;

    // 按三次按键，观察 PC 和 instruction
    press_key();
    #1000;

    press_key();
    #1000;

    press_key();
    #1000;

    press_key();
    #1000;

    $stop;
end

endmodule