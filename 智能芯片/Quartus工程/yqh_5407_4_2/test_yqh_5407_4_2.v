`timescale 1ns/1ns  // 仿真时间单位：1ns，精度：1ns
module test_yqh_5407_4_2;
 
reg clk;        // 时钟信号
reg clr;          // 异步清零信号
reg upd;          // 加减控制信号（1=加，0=减）
reg en;           // 同步使能信号（1=允许计数）
reg load;         // 同步置数控制信号（0=置数生效）
reg [3:0] data;   // 置数数据
wire CO;          // 进位输出
wire [3:0] Q;     // 计数器输出
wire [3:0] LED;   // LED显示输出

// 实例化被测模块（无rst_n，匹配顶层）
yqh_5407_4_2 uut (
    .clk(clk),
    .clr(clr),
    .upd(upd),      
    .en(en),
    .load(load),
    .data(data),
    .CO(CO),
    .Q(Q),         
    .LED(LED)
);

// 时钟生成（周期20ns，上升沿触发）
always begin
    #10 clk = ~clk;
end

initial begin
    clk = 1'b0;
    clr = 1'b1;
    upd = 1'b1;    // 初始设为加计数
    en = 1'b0;     // 初始使能无效
    load = 1'b1;   // 初始置数无效
    data = 4'd0;   
end
  
always begin 
	// 先测试加计数
    load = 1'b0;
    data = 4'd5;   // 置数为5
    en = 1'b0;   
    #40;
    load = 1'b1;   // 结束置数
    #40;
    en = 1'b1;     // 使能计数
    #200;          // 10个时钟周期，覆盖加计数循环
    #15;
    // 测试复位
    clr = 1'b0; 
    #40;
    clr = 1'b1;
    #40;
    
    // 再测试减计数
    load = 1'b0;
    data = 4'd10;  // 置数为10，方便观察减计数
    #40;
    load = 1'b1;
    #40;
    upd = 1'b0;    // 核心修正2：切换为减计数（之前是1，还是加计数）
    en = 1'b1;
    #300;          // 10个时钟周期，覆盖减计数循环
    $stop;
end
 
endmodule