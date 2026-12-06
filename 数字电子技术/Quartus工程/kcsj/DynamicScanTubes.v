module DynamicScanTubes(
    input  wire       clk_50M,
    input  wire [13:0] data_in,
    input  wire       ErrorFlag,

    input  wire       duel_mode,
    input  wire [2:0] duel_state,
    input  wire [3:0] p1_score,
    input  wire [3:0] p2_score,

    output reg  [7:0] seg,
    output reg  [7:0] dig
);

    // ================== 1kHz 扫描 ==================
    reg [15:0] div_cnt;
    reg scan_clk;
    always @(posedge clk_50M) begin
        if (div_cnt == 16'd49999) begin
            div_cnt  <= 16'd0;
            scan_clk <= ~scan_clk;
        end else
            div_cnt <= div_cnt + 1'b1;
    end

    reg [2:0] scan_cnt;
    always @(posedge scan_clk)
        scan_cnt <= scan_cnt + 1'b1;

    // ================== 状态定义 ==================
    localparam DM_P1_READY = 3'd1,
               DM_P2_READY = 3'd4,
               DM_SCORE    = 3'd7,
               DM_RESULT   = 3'd6;

    // ================== 显示选择 ==================
    reg [3:0] digit;
    reg dp;

    always @(*) begin
        digit = 4'd15; // blank
        dp    = 1'b0;

        // -------- 左四位：双人信息 --------
        if (duel_mode && scan_cnt >= 3'd4) begin

            // ===== 结算态：只显示胜者 =====
            if (duel_state == DM_RESULT) begin
                case (scan_cnt)
                    3'd7: digit = 4'd10; // P
                    3'd6: digit = (p1_score >= p2_score) ? 4'd1 : 4'd2;
                    default: digit = 4'd15;
                endcase
            end

            // ===== 比分态：P1 P2 分数 =====
            else if (duel_state == DM_SCORE) begin
                case (scan_cnt)
                    // P1 十位
                    3'd7: digit = (p1_score < 10) ? 4'd15 : (p1_score / 10);
                    // P1 个位
                    3'd6: digit = p1_score % 10;

                    // P2 十位
                    3'd5: digit = (p2_score < 10) ? 4'd15 : (p2_score / 10);
                    // P2 个位
                    3'd4: digit = p2_score % 10;

                    default: digit = 4'd15;
                endcase
            end

            // ===== 准备态：P1 / P2 提示 =====
            else begin
                case (scan_cnt)
                    3'd7: digit = 4'd10; // P
                    3'd6: digit = (duel_state == DM_P1_READY) ? 4'd1 : 4'd2;
                    default: digit = 4'd15;
                endcase
            end
        end

        // -------- 右四位：时间 / 错误 --------
        if (scan_cnt <= 3'd3) begin
            if (ErrorFlag) begin
                digit = (scan_cnt == 3'd3) ? 4'd14 : 4'd15; // E---
            end else begin
                case (scan_cnt)
                    3'd3: digit = data_in / 1000;
                    3'd2: digit = (data_in % 1000) / 100;
                    3'd1: begin digit = (data_in % 100) / 10; dp = 1'b1; end
                    3'd0: digit = data_in % 10;
                endcase
            end
        end
    end

    // ================== 段码 ==================
    reg [7:0] seg_code;
    always @(*) begin
        case (digit)
            4'd0:  seg_code = 8'b11111100;
            4'd1:  seg_code = 8'b01100000;
            4'd2:  seg_code = 8'b11011010;
            4'd3:  seg_code = 8'b11110010;
            4'd4:  seg_code = 8'b01100110;
            4'd5:  seg_code = 8'b10110110;
            4'd6:  seg_code = 8'b10111110;
            4'd7:  seg_code = 8'b11100000;
            4'd8:  seg_code = 8'b11111110;
            4'd9:  seg_code = 8'b11110110;
            4'd10: seg_code = 8'b11001110; // P
            4'd14: seg_code = 8'b10011110; // E
            default: seg_code = 8'b00000000; // blank
        endcase
        seg_code[0] = dp;
    end

    always @(*) begin
        seg = seg_code;
        dig = (8'b1 << scan_cnt);
    end
endmodule
