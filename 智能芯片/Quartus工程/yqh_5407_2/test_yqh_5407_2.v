`timescale 1ns/1ns  // 时间单位/时间精度
module test_yqh_5407_2;
// 输入信号定义（寄存器类型）
reg [3:0] din;
// 输出信号定义（线网类型）
wire [7:0] dout;
wire seg;
yqh_5407_1 uut (
    .din(din),
    .dout(dout),
    .seg(seg)
);
// 测试过程
initial begin
    // 初始化输入信号
    din = 4'b0000;
    // 等待仿真稳定
    #10;
    // 遍历所有可能的输入（0~15），每个输入保持10ns
    repeat (16) begin
        #10;  // 保持当前输入，观察输出
        $display("Time = %0t, din = %4b (%d), dout = %8b, seg = %b", 
                 $time, din, din, dout, seg);  // 打印测试信息
        din = din + 1'b1;  // 输入递增
    end
    // 测试默认情况（超出4位范围的输入）
    #10;
    din = 4'bxxxx;  // 输入无效值
    #10;
    $display("Time = %0t, din = %4b (invalid), dout = %8b, seg = %b", 
             $time, din, dout, seg);
    #10;
    $finish;
end
	endmodule