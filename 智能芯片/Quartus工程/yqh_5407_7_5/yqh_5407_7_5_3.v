module yqh_5407_7_5_3 (
    input  clk,
    input  rst_n,

    input  nedge,       // 按下沿
    input  pedge,       // 松开沿
    input  cnt_full,    // 20ms 计数完成

    output reg en_counter,
    output reg [1:0] key_state,
    output reg key_flag
);

    // ========= 状态定义 =========
    localparam UP      = 2'b00,
               FILTER0 = 2'b01,
               DOWN    = 2'b10,
               FILTER1 = 2'b11;

    reg [1:0] state, next_state;

    // ==================================================
    // 第一段：状态寄存器（时序）
    // ==================================================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= UP;
        else
            state <= next_state;
    end

    // ==================================================
    // 第二段：状态转移 + 输出逻辑（组合）
    // ==================================================
    always @(*) begin
        // 默认值（非常重要）
        next_state  = state;
        en_counter  = 1'b0;  //默认不计数
        key_state   = 1'b1;
        key_flag    = 1'b0;

        case (state)
            // ---------- 状态 UP ----------
            UP: begin
                if (nedge) begin
                    next_state = FILTER0;
                    en_counter = 1'b1;   // 开始计数
                end
            end

            // ---------- 状态 FILTER0 ----------
            FILTER0: begin
                en_counter = 1'b1;
                if (cnt_full) begin
                    next_state = DOWN;
                    key_flag   = 1'b1;   // 输出一次有效按键
                end else if (pedge) begin
                    next_state = UP;     // 抖动，回退
                end
            end

            // ---------- 状态 DOWN ----------
            DOWN: begin
                if (pedge)
                    next_state = FILTER1;
            end

            // ---------- 状态 FILTER1 ----------
            FILTER1: begin
                en_counter = 1'b1;
                if (cnt_full) begin
                    next_state = UP;
                end else if (nedge) begin
                    next_state = DOWN;   // 抖动回按
                end
            end

            default: next_state = UP;
        endcase
    end

always @(*) begin
    key_state = state;
end


endmodule
