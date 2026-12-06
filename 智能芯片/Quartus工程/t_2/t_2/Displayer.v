module Displayer(
    input rst_n,
    input [2:0]SEL,
    input [2:0]mode,
    input clk_1hz, clk_100hz, clk_1khz, clk_2khz,
    input key2_out, key3_out, key4_out, key10_out, key11_out,  // 新增key4_out
    input [1:0]IDindex,
    output reg [3:0]Y,
    output reg led0,        // 倒计时指示灯
    output reg beep         // 新增：蜂鸣器输出（pin128）
);

    parameter [23:0] ID0 = 24'h112390;  // 112390 -> 1 1 2 3 9 0
    parameter [23:0] ID1 = 24'h112423;  // 112423 -> 1 1 2 4 2 3
    parameter [23:0] ID2 = 24'h112425;  // 112425 -> 1 1 2 4 2 5
	 
	 reg timer_paused;        // 正计时暂停标志
	 reg countdown_paused;    // 倒计时暂停标志
	 reg [2:0] display_mode;  // 显示模式
	 
    reg [9:0]ms;
    reg [5:0]second,minute,hour;
    reg [5:0]set_minute, set_hour;  // 设定值
    reg [3:0]Data0,Data1,Data2,Data3,Data4,Data5;
    
    // 倒计时相关寄存器
    reg countdown_active;            // 倒计时激活标志
    reg [5:0]countdown_second;       // 倒计时秒
    reg [5:0]countdown_minute;       // 倒计时分钟
    reg [5:0]countdown_hour;         // 倒计时小时
    reg [9:0]cd_ms;                  // 倒计时的毫秒计数器
    reg [5:0]last_cd_minute;         // 上一次的倒计时分钟值
    reg [5:0]last_cd_second;         // 上一次的倒计时秒值
    
    // 蜂鸣器控制寄存器
    reg beep_enable;                 // 倒计时结束蜂鸣使能标志
    reg [14:0]beep_counter;          // 蜂鸣器计数器（100Hz时钟，30秒需要3000，用15位足够）
    reg [7:0]beep_pattern_counter;   // 蜂鸣模式计数器（每2秒循环）
    reg beep_phase;                  // 蜂鸣阶段：0=滴滴滴滴，1=长嘟
    
    // 整点报时相关寄存器
    reg hourly_beep_enable;          // 整点报时使能标志
    reg [9:0]hourly_beep_counter;    // 整点报时计数器
    reg [7:0]hourly_beep_pattern_counter; // 整点报时模式计数器
    reg hourly_beep_phase;           // 整点报时阶段
    reg hourly_beep_active;          // 整点报时激活标志
    reg [5:0]last_minute;            // 上一次的分钟值，用于检测整点
    reg [5:0]last_second;            // 上一次的秒值，用于检测整点
    reg hourly_beep_trigger;         // 整点报时触发标志
    
    // 按键脉冲检测
    reg key2_out_dly, key3_out_dly, key4_out_dly, key10_out_dly, key11_out_dly;
    wire key2_pulse, key3_pulse, key4_pulse, key10_pulse, key11_pulse;
    
    // 检测按键上升沿
	 assign key2_pulse = key2_out & ~key2_out_dly;
    assign key3_pulse = key3_out & ~key3_out_dly;
    assign key4_pulse = key4_out & ~key4_out_dly;  // key4脉冲检测
    assign key10_pulse = key10_out & ~key10_out_dly;
    assign key11_pulse = key11_out & ~key11_out_dly;

    // 主控制逻辑
    always@(posedge clk_100hz or negedge rst_n) begin
        if (!rst_n) begin
            ms <= 10'd0;
            second <= 6'd0;
            minute <= 6'd0;
            hour <= 6'd0;
            set_minute <= 6'd0;
            set_hour <= 6'd0;
            key2_out_dly <= 1'b0;
            key3_out_dly <= 1'b0;
            key4_out_dly <= 1'b0;
            key10_out_dly <= 1'b0;
            key11_out_dly <= 1'b0;
            timer_paused <= 1'b0;
            countdown_paused <= 1'b0;
            display_mode <= 3'd0;
            led0 <= 1'b0;
            beep <= 1'b0;            // 蜂鸣器初始关闭
            
            // 倒计时初始化
            countdown_active <= 1'b0;
            countdown_second <= 6'd0;
            countdown_minute <= 6'd0;
            countdown_hour <= 6'd0;
            cd_ms <= 10'd0;
            last_cd_minute <= 6'd0;
            last_cd_second <= 6'd0;
            
            // 蜂鸣器控制初始化
            beep_enable <= 1'b0;
            beep_counter <= 15'd0;
            beep_pattern_counter <= 8'd0;
            beep_phase <= 1'b0;
            
            // 整点报时初始化
            hourly_beep_enable <= 1'b0;
            hourly_beep_counter <= 10'd0;
            hourly_beep_pattern_counter <= 8'd0;
            hourly_beep_phase <= 1'b0;
            hourly_beep_active <= 1'b0;
            last_minute <= 6'd0;
            last_second <= 6'd0;
            hourly_beep_trigger <= 1'b0;
        end
        else begin
            // 存储按键的上一状态
            key2_out_dly <= key2_out;
            key3_out_dly <= key3_out;
            key4_out_dly <= key4_out;
            key10_out_dly <= key10_out;
            key11_out_dly <= key11_out;
            
            // 检测按键按下，停止所有蜂鸣
            if (key2_pulse || key3_pulse || key4_pulse || key10_pulse || key11_pulse) begin
                if (beep_enable) begin
                    beep_enable <= 1'b0;
                    beep <= 1'b0;
                    beep_counter <= 15'd0;
                    beep_pattern_counter <= 8'd0;
                    beep_phase <= 1'b0;
                end
                if (hourly_beep_active) begin
                    hourly_beep_active <= 1'b0;
                    hourly_beep_enable <= 1'b0;
                    hourly_beep_counter <= 10'd0;
                    hourly_beep_pattern_counter <= 8'd0;
                    hourly_beep_phase <= 1'b0;
                    hourly_beep_trigger <= 1'b0;
                end
            end
            
            // Key4处理：每按下一次切换暂停/运动状态
            if (key4_pulse) begin
                // 处理正计时（显示模式1：正计时模式）
                if (display_mode == 3'd1) begin
                    // 正计时模式下，按一次切换timer_paused状态
                    timer_paused <= ~timer_paused;
                end
                // 处理跑表模式（显示模式2）
                else if (display_mode == 3'd2) begin
                    if (countdown_active) begin
                        // 跑表模式下正在倒计时，按一次切换countdown_paused状态
                        countdown_paused <= ~countdown_paused;
                        // 根据暂停状态设置LED0
                        if (countdown_paused) begin
                            led0 <= 1'b0;  // 暂停时熄灭LED0
                        end else begin
                            led0 <= 1'b1;  // 运动时点亮LED0
                        end
                    end
                    else begin
                        // 跑表模式下正在读秒（正计时），按一次切换timer_paused状态
                        timer_paused <= ~timer_paused;
                    end
                end
                
                // 停止蜂鸣器（如果正在响）
                if (beep_enable) begin
                    beep_enable <= 1'b0;
                    beep <= 1'b0;
                    beep_counter <= 15'd0;
                    beep_pattern_counter <= 8'd0;
                    beep_phase <= 1'b0;
                end
                if (hourly_beep_active) begin
                    hourly_beep_active <= 1'b0;
                    hourly_beep_enable <= 1'b0;
                    hourly_beep_counter <= 10'd0;
                    hourly_beep_pattern_counter <= 8'd0;
                    hourly_beep_phase <= 1'b0;
                    hourly_beep_trigger <= 1'b0;
                end
            end
            
            // Key2处理：在设定模式下按Key2，切换到跑表模式并开始正计时
            if (key2_pulse && mode == 3'd3) begin
                // 将设定时间加载到正计时器
                hour <= set_hour;
                minute <= set_minute;
                second <= 6'd0;
                ms <= 10'd0;
                timer_paused <= 1'b0;   // 开始正计时（取消暂停）
                countdown_paused <= 1'b0; // 取消倒计时暂停
                
                // 切换到跑表模式
                display_mode <= 3'd2;
                
                // 如果倒计时正在运行，停止倒计时
                countdown_active <= 1'b0;
                led0 <= 1'b0;  // LED0熄灭
                
                // 如果蜂鸣器正在响，关闭蜂鸣器
                beep_enable <= 1'b0;
                beep <= 1'b0;
                beep_counter <= 15'd0;
                beep_pattern_counter <= 8'd0;
                beep_phase <= 1'b0;
                
                // 停止整点报时
                hourly_beep_active <= 1'b0;
                hourly_beep_enable <= 1'b0;
                hourly_beep_counter <= 10'd0;
                hourly_beep_pattern_counter <= 8'd0;
                hourly_beep_phase <= 1'b0;
                hourly_beep_trigger <= 1'b0;
            end
            
            // Key3处理：在设定模式下按Key3，启动/停止倒计时
            if (key3_pulse && mode == 3'd3) begin
                if (!countdown_active) begin
                    // 启动倒计时
                    countdown_active <= 1'b1;
                    countdown_paused <= 1'b0;  // 取消暂停
                    led0 <= 1'b1;  // LED0点亮
                    // 加载设定时间到倒计时器
                    countdown_hour <= set_hour;
                    countdown_minute <= set_minute;
                    countdown_second <= 6'd0;
                    cd_ms <= 10'd0;
                    last_cd_minute <= set_minute;
                    last_cd_second <= 6'd0;
                    
                    // 切换到跑表模式显示倒计时
                    display_mode <= 3'd2;
                    
                    // 关闭蜂鸣器（如果正在响）
                    beep_enable <= 1'b0;
                    beep <= 1'b0;
                    beep_counter <= 15'd0;
                    beep_pattern_counter <= 8'd0;
                    beep_phase <= 1'b0;
                    
                    // 停止整点报时
                    hourly_beep_active <= 1'b0;
                    hourly_beep_enable <= 1'b0;
                    hourly_beep_counter <= 10'd0;
                    hourly_beep_pattern_counter <= 8'd0;
                    hourly_beep_phase <= 1'b0;
                    hourly_beep_trigger <= 1'b0;
                end
                else begin
                    // 停止倒计时
                    countdown_active <= 1'b0;
                    countdown_paused <= 1'b0;  // 取消暂停
                    led0 <= 1'b0;  // LED0熄灭
                    // 保持在设定模式
                    display_mode <= 3'd3;
                    
                    // 关闭蜂鸣器（如果正在响）
                    beep_enable <= 1'b0;
                    beep <= 1'b0;
                    beep_counter <= 15'd0;
                    beep_pattern_counter <= 8'd0;
                    beep_phase <= 1'b0;
                    
                    // 停止整点报时
                    hourly_beep_active <= 1'b0;
                    hourly_beep_enable <= 1'b0;
                    hourly_beep_counter <= 10'd0;
                    hourly_beep_pattern_counter <= 8'd0;
                    hourly_beep_phase <= 1'b0;
                    hourly_beep_trigger <= 1'b0;
                end
            end
            
            // 模式控制：如果没有特殊按键处理，跟随外部模式
            if (!key2_pulse && !key3_pulse) begin
                // 如果没有倒计时激活，跟随外部模式
                if (!countdown_active) begin
                    display_mode <= mode;
                end
            end
            
            // 设定模式处理
            if (mode == 3'd3) begin
                timer_paused <= 1'b1;  // 暂停正计时
                
                // 设分钟增加
                if (key10_pulse) begin
                    if (set_minute == 6'd59)
                        set_minute <= 6'd0;
                    else
                        set_minute <= set_minute + 1'b1;
                end

                // 设定小时增加
                if (key11_pulse) begin
                    if (set_hour == 6'd23)
                        set_hour <= 6'd0;
                    else
                        set_hour <= set_hour + 1'b1;
                end
            end
            else if (mode != 3'd3 && timer_paused) begin
                // 如果离开设定模式且计时器暂停，则取消暂停
                if (display_mode == 3'd1) begin
                    timer_paused <= 1'b0;
                end
            end
            
            // 保存上一时刻的时间值，用于检测整点
            last_minute <= minute;
            last_second <= second;
            last_cd_minute <= countdown_minute;
            last_cd_second <= countdown_second;
            
            // 重置整点触发标志
            hourly_beep_trigger <= 1'b0;
            
            // 正计时逻辑 - 包括跑表模式下的读秒和正计时模式
            if (!timer_paused && !countdown_active) begin
                if (ms == 10'd99) begin  // 100Hz时钟，100个周期=1秒
                    ms <= 10'd0;
                    if (second == 6'd59) begin
                        second <= 6'd0;
                        if (minute == 6'd59) begin
                            minute <= 6'd0;
                            if (hour == 6'd23)
                                hour <= 6'd0;
                            else
                                hour <= hour + 1'b1;
                        end
                        else begin
                            minute <= minute + 1'b1;
                        end
                    end
                    else begin
                        second <= second + 1'b1;
                    end
                    
                    // 检测正计时整点：当分钟和秒都为0时
                    if (minute == 6'd0 && second == 6'd0) begin
                        // 触发整点报时（只在正计时模式且没有其他蜂鸣活动时）
                        if (display_mode == 3'd1 && !beep_enable && !hourly_beep_active) begin
                            hourly_beep_trigger <= 1'b1;
                        end
                    end
                end
                else begin
                    ms <= ms + 1'b1;
                end
            end
            
            // 倒计时逻辑 - 只有在未暂停且倒计时激活时才计时
            if (countdown_active && !countdown_paused) begin
                if (cd_ms == 10'd99) begin  // 100Hz时钟，100个周期=1秒
                    cd_ms <= 10'd0;
                    
                    // 如果倒计时已经为0，停止倒计时并触发倒计时结束蜂鸣器
                    if (countdown_hour == 6'd0 && countdown_minute == 6'd0 && countdown_second == 6'd0) begin
                        countdown_active <= 1'b0;
                        countdown_paused <= 1'b0;
                        led0 <= 1'b0;  // LED0熄灭
                        display_mode <= 3'd3;  // 回到设定模式
                        
                        // 触发倒计时结束蜂鸣器：改为"滴滴滴滴-嘟~~~"电报声模式，持续30秒
                        beep_enable <= 1'b1;
                        beep_counter <= 15'd0;
                        beep_pattern_counter <= 8'd0;
                        beep_phase <= 1'b0;
                        beep <= 1'b0;        // 初始关闭
                    end
                    else begin
                        // 秒减1
                        if (countdown_second > 6'd0) begin
                            countdown_second <= countdown_second - 1'b1;
                        end
                        else begin
                            // 秒为0，需要借位
                            countdown_second <= 6'd59;
                            
                            if (countdown_minute > 6'd0) begin
                                countdown_minute <= countdown_minute - 1'b1;
                            end
                            else begin
                                // 分钟为0，需要借位
                                countdown_minute <= 6'd59;
                                
                                if (countdown_hour > 6'd0) begin
                                    countdown_hour <= countdown_hour - 1'b1;
                                end
                                else begin
                                    // 小时为0，倒计时结束
                                    countdown_hour <= 6'd0;
                                    countdown_minute <= 6'd0;
                                    countdown_second <= 6'd0;
                                    countdown_active <= 1'b0;
                                    countdown_paused <= 1'b0;
                                    led0 <= 1'b0;  // LED0熄灭
                                    display_mode <= 3'd3;  // 回到设定模式
                                    
                                    // 触发倒计时结束蜂鸣器：改为"滴滴滴滴-嘟~~~"电报声模式，持续30秒
                                    beep_enable <= 1'b1;
                                    beep_counter <= 15'd0;
                                    beep_pattern_counter <= 8'd0;
                                    beep_phase <= 1'b0;
                                    beep <= 1'b0;        // 初始关闭
                                end
                            end
                        end
                        
                        // 检测倒计时整点：当分钟和秒都为0时（但小时不为0，否则是倒计时结束）
                        if (countdown_minute == 6'd0 && countdown_second == 6'd0 && countdown_hour > 6'd0) begin
                            // 触发整点报时（在倒计时模式且没有其他蜂鸣活动时）
                            if (!beep_enable && !hourly_beep_active) begin
                                hourly_beep_trigger <= 1'b1;
                            end
                        end
                    end
                end
                else begin
                    cd_ms <= cd_ms + 1'b1;
                end
            end
            
            // 处理整点报时触发
            if (hourly_beep_trigger && !beep_enable && !hourly_beep_active) begin
                hourly_beep_active <= 1'b1;
                hourly_beep_enable <= 1'b1;
                hourly_beep_counter <= 10'd0;
                hourly_beep_pattern_counter <= 8'd0;
                hourly_beep_phase <= 1'b0;
            end
            
            // =============================================
            // 蜂鸣器控制逻辑 - 实现"滴滴滴滴-嘟~~~"电报声模式
            // 模式说明：
            // 阶段1（0.4秒）：4次短促的"滴"（每个0.05秒开，0.05秒关）
            // 阶段2（1.6秒）：1次长的"嘟~~~"（持续1.6秒，电报声效果）
            // 整个周期：2秒
            // =============================================
            
            // 整点报时蜂鸣控制（持续10秒，5个周期）
            if (hourly_beep_active) begin
                if (hourly_beep_counter < 10'd1000) begin  // 100Hz时钟，1000个周期=10秒
                    hourly_beep_counter <= hourly_beep_counter + 1'b1;
                    hourly_beep_pattern_counter <= hourly_beep_pattern_counter + 1'b1;
                    
                    // 每2秒一个周期（200个计数）
                    if (hourly_beep_pattern_counter >= 8'd200) begin
                        hourly_beep_pattern_counter <= 8'd0;
                        hourly_beep_phase <= ~hourly_beep_phase;  // 切换阶段
                    end
                    
                    // 根据阶段和模式计数器确定蜂鸣器状态
                    if (hourly_beep_phase == 1'b0) begin
                        // 阶段1：滴滴滴滴（0.4秒）
                        if (hourly_beep_pattern_counter < 8'd5) begin
                            beep <= 1'b1;  // 滴1 - 开启0.05秒
                        end
                        else if (hourly_beep_pattern_counter < 8'd10) begin
                            beep <= 1'b0;  // 滴1 - 关闭0.05秒
                        end
                        else if (hourly_beep_pattern_counter < 8'd15) begin
                            beep <= 1'b1;  // 滴2 - 开启0.05秒
                        end
                        else if (hourly_beep_pattern_counter < 8'd20) begin
                            beep <= 1'b0;  // 滴2 - 关闭0.05秒
                        end
                        else if (hourly_beep_pattern_counter < 8'd25) begin
                            beep <= 1'b1;  // 滴3 - 开启0.05秒
                        end
                        else if (hourly_beep_pattern_counter < 8'd30) begin
                            beep <= 1'b0;  // 滴3 - 关闭0.05秒
                        end
                        else if (hourly_beep_pattern_counter < 8'd35) begin
                            beep <= 1'b1;  // 滴4 - 开启0.05秒
                        end
                        else if (hourly_beep_pattern_counter < 8'd40) begin
                            beep <= 1'b0;  // 滴4 - 关闭0.05秒
                        end
                        else begin
                            beep <= 1'b0;  // 滴滴滴滴阶段结束，等待阶段切换
                        end
                    end
                    else begin
                        // 阶段2：嘟~~~（1.6秒）
                        if (hourly_beep_pattern_counter < 8'd200) begin
                            beep <= 1'b1;  // 持续嘟声1.6秒
                        end
                        else begin
                            beep <= 1'b0;  // 安全默认值
                        end
                    end
                end
                else begin
                    // 10秒结束，停止整点报时
                    hourly_beep_active <= 1'b0;
                    hourly_beep_enable <= 1'b0;
                    hourly_beep_counter <= 10'd0;
                    hourly_beep_pattern_counter <= 8'd0;
                    hourly_beep_phase <= 1'b0;
                    beep <= 1'b0;  // 确保蜂鸣器关闭
                end
            end
            
            // 倒计时结束蜂鸣控制（持续30秒，15个周期）
            if (beep_enable) begin
                if (beep_counter < 15'd3000) begin  // 100Hz时钟，3000个周期=30秒
                    beep_counter <= beep_counter + 1'b1;
                    beep_pattern_counter <= beep_pattern_counter + 1'b1;
                    
                    // 每2秒一个周期（200个计数）
                    if (beep_pattern_counter >= 8'd200) begin
                        beep_pattern_counter <= 8'd0;
                        beep_phase <= ~beep_phase;  // 切换阶段
                    end
                    
                    // 根据阶段和模式计数器确定蜂鸣器状态
                    if (beep_phase == 1'b0) begin
                        // 阶段1：滴滴滴滴（0.4秒）
                        if (beep_pattern_counter < 8'd5) begin
                            beep <= 1'b1;  // 滴1 - 开启0.05秒
                        end
                        else if (beep_pattern_counter < 8'd10) begin
                            beep <= 1'b0;  // 滴1 - 关闭0.05秒
                        end
                        else if (beep_pattern_counter < 8'd15) begin
                            beep <= 1'b1;  // 滴2 - 开启0.05秒
                        end
                        else if (beep_pattern_counter < 8'd20) begin
                            beep <= 1'b0;  // 滴2 - 关闭0.05秒
                        end
                        else if (beep_pattern_counter < 8'd25) begin
                            beep <= 1'b1;  // 滴3 - 开启0.05秒
                        end
                        else if (beep_pattern_counter < 8'd30) begin
                            beep <= 1'b0;  // 滴3 - 关闭0.05秒
                        end
                        else if (beep_pattern_counter < 8'd35) begin
                            beep <= 1'b1;  // 滴4 - 开启0.05秒
                        end
                        else if (beep_pattern_counter < 8'd40) begin
                            beep <= 1'b0;  // 滴4 - 关闭0.05秒
                        end
                        else begin
                            beep <= 1'b0;  // 滴滴滴滴阶段结束，等待阶段切换
                        end
                    end
                    else begin
                        // 阶段2：嘟~~~（1.6秒）
                        if (beep_pattern_counter < 8'd200) begin
                            beep <= 1'b1;  // 持续嘟声1.6秒
                        end
                        else begin
                            beep <= 1'b0;  // 安全默认值
                        end
                    end
                end
                else begin
                    // 30秒结束，停止蜂鸣
                    beep_enable <= 1'b0;
                    beep <= 1'b0;
                    beep_counter <= 15'd0;
                    beep_pattern_counter <= 8'd0;
                    beep_phase <= 1'b0;
                end
            end
            
            // 蜂鸣器输出选择逻辑
            // 优先级：倒计时结束蜂鸣 > 整点报时蜂鸣
            // 注意：如果没有蜂鸣活动，beep已经在上面被设置为0
        end
    end

    // 显示逻辑（保持不变）
    always@(*) begin
        // 默认值
        Data5 = ID0[23:20];  // 第6位
                        Data4 = ID0[19:16];  // 第5位
                        Data3 = ID0[15:12];  // 第4位
                        Data2 = ID0[11:8];   // 第3位
                        Data1 = ID0[7:4];    // 第2位
                        Data0 = ID0[3:0];    // 第1位
        
        case(display_mode)
            3'd0: begin // ID显示
                case(IDindex)
                    2'b00: begin
                        Data5 = ID0[23:20];  // 第6位
                        Data4 = ID0[19:16];  // 第5位
                        Data3 = ID0[15:12];  // 第4位
                        Data2 = ID0[11:8];   // 第3位
                        Data1 = ID0[7:4];    // 第2位
                        Data0 = ID0[3:0];    // 第1位
                    end
                    2'b01: begin
                        Data5 = ID1[23:20];
                        Data4 = ID1[19:16];
                        Data3 = ID1[15:12];
                        Data2 = ID1[11:8];
                        Data1 = ID1[7:4];
                        Data0 = ID1[3:0];
                    end
                    2'b10: begin
                        Data5 = ID2[23:20];
                        Data4 = ID2[19:16];
                        Data3 = ID2[15:12];
                        Data2 = ID2[11:8];
                        Data1 = ID2[7:4];
                        Data0 = ID2[3:0];
                    end
                    default: begin
                        // 保持默认值
                    end
                endcase
            end
            
            3'd1: begin // 正计时 - 显示格式：HH:MM:SS
                // 小时十位（0,1,2）
                if (hour >= 20) begin
                    Data5 = 4'd2;          // 第6位：小时十位（20-23）
                    Data4 = hour - 20;     // 第5位：小时个位
                end
                else if (hour >= 10) begin
                    Data5 = 4'd1;          // 第6位：小时十位（10-19）
                    Data4 = hour - 10;     // 第5位：小时个位
                end
                else begin
                    Data5 = 4'd0;          // 第6位：小时十位（0-9）
                    Data4 = hour;          // 第5位：小时个位
                end
                
                // 分钟十位和个位
                Data3 = minute / 10;       // 第4位：分钟十位
                Data2 = minute % 10;       // 第3位：分钟个位
                
                // 秒十位和个位
                Data1 = second / 10;       // 第2位：秒十位
                Data0 = second % 10;       // 第1位：秒个位
            end
            
            3'd2: begin // 跑表模式
                if (countdown_active) begin
                    // 显示倒计时 - 格式：HH:MM:SS
                    // 小时显示
                    if (countdown_hour >= 20) begin
                        Data5 = 4'd2;
                        Data4 = countdown_hour - 20;
                    end
                    else if (countdown_hour >= 10) begin
                        Data5 = 4'd1;
                        Data4 = countdown_hour - 10;
                    end
                    else begin
                        Data5 = 4'd0;
                        Data4 = countdown_hour;
                    end
                    
                    // 分钟显示
                    Data3 = countdown_minute / 10;
                    Data2 = countdown_minute % 10;
                    
                    // 秒显示
                    Data1 = countdown_second / 10;
                    Data0 = countdown_second % 10;
                end
                else begin
                    // 显示正跑秒 - 格式：MM:SS:ms
                    Data5 = minute / 10;        // 第6位：分钟十位
                    Data4 = minute % 10;        // 第5位：分钟个位
                    Data3 = second / 10;        // 第4位：秒十位
                    Data2 = second % 10;        // 第3位：秒个位
                    Data1 = (ms / 10) % 10;     // 第2位：毫秒十位
                    Data0 = ms % 10;            // 第1位：毫秒个位
                end
            end
            
            3'd3: begin // 设定模式 - 格式：HH:MM
                // 小时显示
                if (set_hour >= 20) begin
                    Data5 = 4'd2;          // 第6位：小时十位
                    Data4 = set_hour - 20; // 第5位：小时个位
                end
                else if (set_hour >= 10) begin
                    Data5 = 4'd1;          // 第6位：小时十位
                    Data4 = set_hour - 10; // 第5位：小时个位
                end
                else begin
                    Data5 = 4'd0;          // 第6位：小时十位
                    Data4 = set_hour;      // 第5位：小时个位
                end
                
                // 分钟显示
                Data3 = set_minute / 10;   // 第4位：分钟十位
                Data2 = set_minute % 10;   // 第3位：分钟个位
                
                // 秒和毫秒位置显示0或熄灭
                Data1 = 4'd0;              // 第2位：熄灭
                Data0 = 4'd0;              // 第1位：熄灭
            end
            
            default: begin
                // 其他模式保持默认值
                Data5 = 4'd0;
                Data4 = 4'd0;
                Data3 = 4'd0;
                Data2 = 4'd0;
                Data1 = 4'd0;
                Data0 = 4'd0;
            end
        endcase

        // 根据SEL选择要显示的数据
        case (SEL)
            3'd0: Y = Data0;  // 第1位数码管（最右边）
            3'd1: Y = Data1;  // 第2位数码管
            3'd2: Y = Data2;  // 第3位数码管
            3'd3: Y = Data3;  // 第4位数码管
            3'd4: Y = Data4;  // 第5位数码管 - 显示小时个位
            default: Y = Data5; // 第6位数码管（最左边）- 显示小时十位
        endcase
    end

endmodule