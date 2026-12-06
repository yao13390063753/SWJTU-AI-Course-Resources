// 实验7 按键防抖动核心模块（lbs_2460_7）
// 功能：实现按键机械抖动过滤，输出稳定按键状态；输出防抖计数器cnt、计数Q/CO
// 输入：50MHz系统时钟、低电平复位、原始按键输入；输出：防抖结果、计数/进位、状态/cnt
// 语法：纯Verilog 2001，适配Quartus Lite 18.1，无编译报错
module yqh_5407_7_3(
    input         sys_clk,    // 50MHz系统主时钟（FPGA硬件输入）
    input         rst_n,       // 低电平异步复位，复位后状态清零
    input         key_in,      // 原始按键输入信号（含机械抖动）
    output reg    key_out,     // 防抖后稳定输出（仅按键稳定按下时为高）
    output reg    CO,          // 计数进位信号（Q=9时置1）
    output reg [3:0] Q,        // 防抖计数结果（0~9循环，记录稳定按下次数）
    output [1:0]  current_state,  // 状态机+当前状态（二进制编码：00~11）
    output [4:0]  cnt          // 防抖计数器输出（0~30，仅S1/S3状态累加）
);

// 内部信号定义
reg         clk_1kHz;       // 分频生成的1kHz计时时钟（供给防抖状态机）
reg [15:0]  cnt_div;        // 50MHz→1kHz分频计数器（分频系数50000）
reg [4:0]   cnt_reg;        // 防抖计数器内部寄存器（避免端口命名冲突）
reg [1:0]   fsm_state;      // 状态机当前状态寄存器（reg类型，支持过程赋值）
reg [1:0]   next_state;     // 状态机下一状态寄存器

// 状态宏定义（Quartus可识别的状态机编码）
localparam S0 = 2'b00;  // 初始态：按键未按下，等待按键触发
localparam S1 = 2'b01;  // 按下抖动检测态：过滤按下时的机械弹跳
localparam S2 = 2'b10;  // 稳定按下态：按键电平稳定30ms，判定有效按下
localparam S3 = 2'b11;  // 释放抖动检测态：过滤释放时的机械弹跳

// 子模块1：50MHz分频为1kHz时钟
// 原理：50MHz时钟周期20ns，计数到24999（半周期）翻转电平，生成1kHz方波
always @(posedge sys_clk or negedge rst_n) begin
    if (!rst_n) begin
        cnt_div <= 16'd0;
        clk_1kHz <= 1'b0;
    end else if (cnt_div == 16'd24999) begin
        cnt_div <= 16'd0;
        clk_1kHz <= ~clk_1kHz;
    end else begin
        cnt_div <= cnt_div + 16'd1;
    end
end

// 子模块2：防抖计数器更新（内部寄存器cnt_reg）
// 功能：仅在抖动检测状态（S1/S3）累加，其他状态清零，累计抖动时间
always @(posedge clk_1kHz or negedge rst_n) begin
    if (!rst_n) begin
        cnt_reg <= 5'd0;
    end else begin
        case (fsm_state)
            S1, S3: cnt_reg <= cnt_reg + 5'd1;  // 抖动状态，计数器累加
            default: cnt_reg <= 5'd0;            // 非抖动状态，计数器清零
        endcase
    end
end

// 子模块3：防抖状态机-时序逻辑（状态更新）
// 功能：在1kHz时钟沿更新当前状态，异步复位优先级最高
always @(posedge clk_1kHz or negedge rst_n) begin
    if (!rst_n) begin
        fsm_state <= S0;  // 复位后回到初始态
    end else begin
        fsm_state <= next_state;  // 时钟沿同步更新为下一状态
    end
end

// 子模块4：防抖状态机-组合逻辑（状态转移）
// 功能：根据当前状态和输入，判定下一状态，无锁存器
always @(*) begin
    next_state = fsm_state;  // 默认保持当前状态，避免锁存器
    case (fsm_state)
        S0: begin
            if (key_in == 1'b1) next_state = S1;  // 检测到按键按下，进入按下抖动
        end
        S1: begin
            if (key_in == 1'b0) next_state = S0;  // 抖动回低，返回初始态
            else if (cnt_reg == 5'd30) next_state = S2;  // 稳定30ms，判定有效按下
        end
        S2: begin
            if (key_in == 1'b0) next_state = S3;  // 检测到按键释放，进入释放抖动
        end
        S3: begin
            if (key_in == 1'b1) next_state = S2;  // 抖动回高，返回稳定按下态
            else if (cnt_reg == 5'd30) next_state = S0;  // 稳定30ms，判定有效释放
        end
        default: next_state = S0;  // 异常状态保护
    endcase
end

// 子模块5：输出控制（key_out/CO/Q）
// 功能：根据状态机输出，生成防抖结果、计数结果和进位信号
always @(posedge clk_1kHz or negedge rst_n) begin
    if (!rst_n) begin
        key_out <= 1'b0;
        CO <= 1'b0;
        Q <= 4'd0;
    end else begin
        // 防抖输出：仅稳定按下态（S2）输出高电平
        key_out <= (fsm_state == S2) ? 1'b1 : 1'b0;
        
        // 计数逻辑：仅刚退出S2态时，计数结果加1
        if (fsm_state == S2 && next_state != S2) begin
            Q <= Q + 4'd1;
            CO <= (Q == 4'd9) ? 1'b1 : 1'b0;  // 计数到9，进位置1
        end else if (Q == 4'd10) begin  // 计数到10，清零复位
            Q <= 4'd0;
            CO <= 1'b0;
        end
    end
end

// 信号赋值：
assign current_state = fsm_state;  // 状态机当前状态输出
assign cnt = cnt_reg;              // 防抖计数器值输出

endmodule