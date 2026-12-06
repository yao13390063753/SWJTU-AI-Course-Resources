module yqh_5407_7_2_3(
	input nedge,
	input pedge,
	input clk,
	input rst_n,
	input cnt_full,
	output reg en_counter,
	output reg key_state,
	output reg key_flag
);
reg [1:0] state;

// 1. 状态机参数定义（4个状态：待命、按下防抖、按下稳定、松开防抖）
parameter UP        = 2'b00,    // 状态1：按键未按，稳定待命
          FILTER0   = 2'b01,    // 状态2：刚按下去，过滤按下抖动
          DOWN      = 2'b10,    // 状态3：按键按稳，有效状态
          FILTER1   = 2'b11;    // 状态4：刚松开，过滤松开抖动
 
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

endmodule