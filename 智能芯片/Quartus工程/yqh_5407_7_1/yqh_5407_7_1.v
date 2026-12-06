// 模块功能：按键防抖 + 防抖后计数（0~9循环） + 6位二进制译码 + 进位提示
// 输入：50MHz时钟、低有效复位、按键输入（高电平未按，低电平按下）
// 输出：按键状态、防抖确认信号、计数输出、译码输出、进位信号
module yqh_5407_7_1(
    input clk,          // 50MHz系统时钟
    input rst_n,        // 低电平有效复位（按复位键时为0）
    input key_in,       // 按键输入（硬件上默认拉高，按下时拉低）
    
    output reg key_state,  // 按键状态：1=未按下，0=按下（稳定状态）
    output reg key_flag,   // 防抖后有效按下确认（仅1个时钟周期高，触发计数）
    
    output CO,             // 进位信号：Q=9时为1（计满一轮提示）
    output reg [6:0] codeout,  // 修正：6位二进制译码输出（控制6个LED，bit0~bit5）
    output reg [3:0] Q     // 4位计数器输出（0~9循环，4位足够存储0~9）
);
 
// 1. 状态机参数定义（4个状态：待命、按下防抖、按下稳定、松开防抖）
parameter UP        = 2'b00,    // 状态1：按键未按，稳定待命
          FILTER0   = 2'b01,    // 状态2：刚按下去，过滤按下抖动
          DOWN      = 2'b10,    // 状态3：按键按稳，有效状态
          FILTER1   = 2'b11;    // 状态4：刚松开，过滤松开抖动
 
// 2. 20ms计数器相关信号（50MHz时钟→1000000次计数=20ms）
reg en_counter;       // 计数器使能（1=计数，0=清零）
reg [19:0] cnt;       // 20位计数器（最大计数值1048575，足够存1000000）
reg cnt_full;         // 计数器满标志（计到1000000时为1，仅1个时钟周期）
 
// 3. 20ms计数器计时逻辑
always@(posedge clk or negedge rst_n) begin
    if(!rst_n) begin          // 复位时计数器归零
        cnt <= 20'd0;
    end else if(en_counter) begin  // 使能时，每时钟上升沿加1
        cnt <= cnt + 1'b1;
    end else begin            // 未使能时，计数器清零（下次计数从0开始）
        cnt <= 20'd0;
    end
end
// 4. 计数器满标志逻辑（判断20ms是否到）
always@(posedge clk or negedge rst_n) begin
    if(!rst_n) begin          // 复位时满标志无效
        cnt_full <= 1'b0;
    end else if(cnt == 20'd1000000) begin  // 计到1000000次（20ms），满标志置1
        cnt_full <= 1'b1;
    end else begin            // 其他时候满标志置0
        cnt_full <= 1'b0;
    end
end
// 5. 按键边沿检测（寄存2拍，捕捉按下去/松开瞬间）
reg key_tmp0, key_tmp1;  // 两个寄存器：存储当前拍和上一拍的按键信号
always@(posedge clk or negedge rst_n) begin
    if(!rst_n) begin          // 复位时默认按键未按（初始化寄存器为1）
        key_tmp0 <= 1'b1;
        key_tmp1 <= 1'b1;
    end else begin            // 每时钟上升沿更新：寄存2拍
        key_tmp0 <= key_in;   // 第一拍：存储当前按键信号
        key_tmp1 <= key_tmp0; // 第二拍：存储上一拍按键信号（比tmp0慢1拍）
    end
end
// 定义按键动作信号：下降沿=按下去，上升沿=松开
wire pedge, nedge;
assign nedge = (!key_tmp0) & key_tmp1;  // 按下去（key_in从1→0）：当前0，上一1
assign pedge = key_tmp0 & (!key_tmp1);  // 松开（key_in从0→1）：当前1，上一0
// 6. 有限状态机（核心：防抖逻辑+状态跳转）
reg [1:0] state;  // 状态寄存器：存储当前状态
always@(posedge clk or negedge rst_n) begin
    if(!rst_n) begin          // 复位时回到初始状态
        state <= UP;          // 初始状态：待命（未按）
        en_counter <= 1'b0;   // 计数器禁用
        key_state <= 1'b1;    // 初始按键状态：未按（1）
        key_flag <= 1'b0;     // 初始无有效按下动作
    end else begin
        case(state)
            // 状态1：UP（待命，按键未按稳定）
            UP: begin
                key_flag <= 1'b0;     // 无有效动作，不触发计数
                key_state <= 1'b1;    // 对外宣告：按键未按
                en_counter <= 1'b0;   // 禁用计数器（清零）
                if(nedge) begin       // 检测到按下去动作（nedge=1）
                    state <= FILTER0; // 进入按下防抖状态
                    en_counter <= 1'b1; // 启用计数器，开始20ms防抖计时
                end else begin
                    state <= state;   // 无动作，保持待命状态
                end
            end
            
            // 状态2：FILTER0（按下防抖，过滤抖动）
            FILTER0: begin
                if(cnt_full) begin    // 20ms计时到，按键稳定
                    state <= DOWN;    // 进入按下稳定状态
                    en_counter <= 1'b0; // 禁用计数器
                    key_flag <= 1'b1; // 输出有效按下信号（触发计数）
                    key_state <= 1'b0; // 对外宣告：按键已按
                end else if(pedge) begin // 20ms内检测到松开（抖动回弹）
                    en_counter <= 1'b0; // 禁用计数器
                    state <= UP;       // 回到待命状态（视为误触）
                end else begin
                    state <= state;   // 20ms未到且无回弹，保持防抖状态
                end
            end
            
            // 状态3：DOWN（按下稳定，按键有效）
            DOWN: begin
                key_flag <= 1'b0;     // 有效信号仅保持1拍，此处清零
                if(pedge) begin       // 检测到松开动作（pedge=1）
                    state <= FILTER1; // 进入松开防抖状态
                    en_counter <= 1'b1; // 启用计数器，开始20ms防抖计时
                end else begin
                    state <= state;   // 未松开，保持按下稳定状态
                end
            end
            
            // 状态4：FILTER1（松开防抖，过滤抖动）
            FILTER1: begin
                if(cnt_full) begin    // 20ms计时到，松开稳定
                    state <= UP;      // 回到待命状态
                    en_counter <= 1'b0; // 禁用计数器
                    key_state <= 1'b1; // 对外宣告：按键已松开
                end else if(nedge) begin // 20ms内检测到再按（抖动回弹）
                    en_counter <= 1'b0; // 禁用计数器
                    state <= DOWN;     // 回到按下稳定状态
                end else begin
                    state <= state;   // 20ms未到且无回弹，保持防抖状态
                end
            end
            
            // 兜底：未知状态回到待命
            default: state <= UP;
        endcase
    end
end
// 7. 计数器模块（防抖后按一次，计数+1，0~9循环）
always@(posedge key_flag or negedge rst_n) begin
    if(!rst_n) begin
        Q <= 4'd0;  // 复位时计数器归零
    end else begin
        if(Q < 4'd9) begin  // 0~9循环：计数到9之前，每按一次加1
            Q <= Q + 1'b1;
        end else begin      // 计数到9后，归零循环
            Q <= 4'd0;
        end
    end
end
// 8. 进位信号（Q=9时，CO=1，提示计满一轮）
assign CO = (rst_n && Q == 4'd9);
 
// 9. 译码模块（修正：6位输出，控制6个LED，前N个亮逻辑）
always@(Q) begin
    case(Q)
        4'd0: codeout <= 7'b1111110;  // Q=0→6个LED全灭
        4'd1: codeout <= 7'b0110000;  // Q=1→第1个LED亮（bit0=1）
        4'd2: codeout <= 7'b1101101;  // Q=2→前2个LED亮（bit0~bit1=1）
        4'd3: codeout <= 7'b1111001;  // Q=3→前3个LED亮（bit0~bit2=1）
        4'd4: codeout <= 7'b0110011;  // Q=4→前4个LED亮（bit0~bit3=1）
        4'd5: codeout <= 7'b1011011;  // Q=5→前5个LED亮（bit0~bit4=1）
        4'd6: codeout <= 7'b1011111;  // Q=6→6个LED全亮（bit0~bit5=1）
        4'd7: codeout <= 7'b1110000;  // Q=7→保持全亮
        4'd8: codeout <= 7'b1111111;  // Q=8→保持全亮
        4'd9: codeout <= 7'b1111011;  // Q=9→保持全亮
        default: codeout <= 7'bx; // 异常状态→全灭
    endcase
end
endmodule