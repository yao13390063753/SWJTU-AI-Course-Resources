module yqh_5407_7_4_2(
    input  clk,
//    input  rst,
    input  key_sync,
    input  cnt_done,
    output reg [1:0] state,     // FSM 状态（用于状态图）
    output reg key_pulse        // 单拍脉冲
);

    reg [1:0] next_state;

    localparam 
        S0 = 2'd0,   // 空闲
        S1 = 2'd1,   // 按下抖动
        S2 = 2'd2,   // 按下稳定
        S3 = 2'd3;   // 松开抖动

    //================================================
    // ① 状态寄存器（只做状态更新）
    //================================================
    always @(posedge clk) begin
//        if(!rst)
//            state <= S0;
//        else
            state <= next_state;
    end

    //================================================
    // ② 状态转移逻辑（纯 FSM）
    //================================================
    always @(*) begin
        next_state = state;
        case(state)
            S0: if(key_sync)        next_state = S1;
            S1: if(!key_sync)       next_state = S0;
                else if(cnt_done)   next_state = S2;
            S2: if(!key_sync)       next_state = S3;
            S3: if(key_sync)        next_state = S2;
                else if(cnt_done)   next_state = S0;
            default: next_state = S0;
        endcase
    end

    //================================================
    // ③ 状态输出（Moore 型，关键！）
    //================================================
    always @(*) begin
        case(state)
            S2: key_pulse = 1'b1;   // 只在“按下稳定”状态输出 1
            default: key_pulse = 1'b0;
        endcase
    end

endmodule
