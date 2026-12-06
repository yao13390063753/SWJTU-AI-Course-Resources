// 实验7 按键防抖动仿真测试模块（test_lbs_2460_7）
// 功能：生成带抖动的按键输入，验证lbs_2460_7模块的防抖逻辑和计数功能
// 说明：此文件仅用于ModelSim仿真，无需添加到Quartus工程
`timescale 1ns/1ns
module test_yqh_5407_7_3;

// 激励信号定义（仿真输入）
reg sys_clk;    // 50MHz仿真时钟
reg rst_n;      // 低电平复位信号
reg key_in;     // 带抖动的按键输入信号

// 观测信号定义（仿真输出）
wire key_out;   // 防抖后稳定输出
wire CO;        // 计数进位信号
wire [3:0] Q;   // 防抖计数结果
wire [1:0] current_state;  // 状态机当前状态
wire [4:0] cnt;            // 防抖计数器输出

// 实例化被测模块（lbs_2460_7）
yqh_5407_7_3 uut(
    .sys_clk(sys_clk),
    .rst_n(rst_n),
    .key_in(key_in),
    .key_out(key_out),
    .CO(CO),
    .Q(Q),
    .current_state(current_state),
    .cnt(cnt)
);

// 生成50MHz仿真时钟（周期20ns）
initial begin
    sys_clk = 1'b0;
    forever #10 sys_clk = ~sys_clk;  // 10ns翻转一次，周期20ns
end

// 生成复位信号（2ms低电平复位，后释放）
initial begin
    rst_n = 1'b0;
    #2000000 rst_n = 1'b1;  // 2000000ns=2ms
end

// 生成带抖动的按键输入（循环12个按键周期）
initial begin
    key_in = 1'b0;  // 初始按键未按下
    #5000000;       // 复位后等待5ms，开始第一个周期
    
    // 循环生成12个“按下→释放”按键周期
    repeat(12) begin
        // 阶段1：按下抖动（5ms，模拟机械弹跳）
        key_in = 1'b1; #500000; key_in = 1'b0; #500000;
        key_in = 1'b1; #600000; key_in = 1'b0; #400000;
        key_in = 1'b1; #700000; key_in = 1'b0; #300000;
        key_in = 1'b1; #500000; key_in = 1'b0; #500000;
        key_in = 1'b1;
        
        // 阶段2：稳定按下（40ms，触发防抖输出高）
        #40000000;
        
        // 阶段3：释放抖动（6ms，模拟机械弹跳）
        key_in = 1'b0; #600000; key_in = 1'b1; #400000;
        key_in = 1'b0; #700000; key_in = 1'b1; #300000;
        key_in = 1'b0; #500000; key_in = 1'b1; #500000;
        key_in = 1'b0; #800000; key_in = 1'b1; #700000;
        key_in = 1'b0;
        
        // 阶段4：稳定释放（30ms，防抖输出低）
        #30000000;
    end
    
    // 仿真结束，延长10ms便于观测最后一个周期
    #10000000;
    $stop;  // 终止仿真
end

endmodule