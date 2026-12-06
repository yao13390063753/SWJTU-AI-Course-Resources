module key_debounce(
    input clk,          // 100Hz
    input rst_n,
    input Key_raw,
    output reg Key_out
);

    // 状态定义
    localparam IDLE = 2'b00;
    localparam DEBOUNCE = 2'b01;
    localparam PRESS = 2'b10;
    localparam RELEASE = 2'b11;
    
    reg [1:0] state, next_state;
    reg [7:0] cnt;
    reg key_sync;
    
    // 同步输入信号
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            key_sync <= 1'b1;  // 假设按键未按下时为高电平
        end
        else begin
            key_sync <= Key_raw;
        end
    end
    
    // 状态寄存器
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
        end
        else begin
            state <= next_state;
        end
    end
    
    // 状态转移逻辑
    always @(*) begin
        next_state = state;  // 默认保持当前状态
        case (state)
            IDLE: begin
                if (!key_sync) begin  // 检测到按键按下
                    next_state = DEBOUNCE;
                end
            end
            
            DEBOUNCE: begin
                if (cnt == 8'd4) begin  // 消抖时间50ms
                    if (!key_sync) begin  // 按键确实按下了
                        next_state = PRESS;
                    end
                    else begin  // 抖动，回到空闲
                        next_state = IDLE;
                    end
                end
            end
            
            PRESS: begin
                next_state = RELEASE;  // 进入释放等待状态
            end
            
            RELEASE: begin
                if (key_sync) begin  // 按键已释放
                    next_state = IDLE;
                end
            end
        endcase
    end
    
    // 计数器和输出逻辑
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt <= 8'd0;
            Key_out <= 1'b0;
        end
        else begin
            case (state)
                IDLE: begin
                    cnt <= 8'd0;
                    Key_out <= 1'b0;
                end
                
                DEBOUNCE: begin
                    cnt <= cnt + 1'b1;
                    Key_out <= 1'b0;
                end
                
                PRESS: begin
                    cnt <= 8'd0;
                    Key_out <= 1'b1;  // 输出一个时钟周期的高电平
                end
                
                RELEASE: begin
                    cnt <= 8'd0;
                    Key_out <= 1'b0;
                    if (key_sync) begin  // 等待按键释放
                        // 什么都不做，等待状态转移
                    end
                end
            endcase
        end
    end

endmodule