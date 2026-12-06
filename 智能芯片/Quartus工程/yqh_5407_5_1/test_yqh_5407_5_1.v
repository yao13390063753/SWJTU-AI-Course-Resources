`timescale 1ns/1ns

module test_yqh_5407_5_1;

reg clk_in;
reg sel;
reg clr;
wire [14:0] cnt;
wire clk_out;
// 实例化被测模块
yqh_5407_5_1 uut (
    .clk_in(clk_in),
    .sel(sel),
    .clr(clr),
    .cnt(cnt),
    .clk_out(clk_out)
);  
// 时钟生成（周期20ns，上升沿触发）
always begin
    #10 clk_in = ~clk_in;
end

initial begin
    clk_in = 1'b0;
    sel = 1'b0;   // 初始选择N0
    clr = 1'b0;   // 初始不复位
    #200;
end 

always begin 
    // 测试选择N0
    clr = 1'b1;
    sel = 1'b0;   
    #400000000;      // 观察一段时间
    // 测试选择N1
    sel = 1'b1;   
    #400000000;      // 观察一段时间
    // 测试复位
    clr = 1'b0; 
    #400000;
    clr = 1'b1;
    #400000000;    // 观察一段时间
    $finish;
end

endmodule