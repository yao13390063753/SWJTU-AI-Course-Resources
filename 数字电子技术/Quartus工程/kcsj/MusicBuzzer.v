module MusicBuzzer(
    input  wire        clk_50M,
    input  wire        en,          // 播放使能
    input  wire [1:0]  song,        // 01: 小星星, 10: 两只老虎
    output reg         buz
);

    // =============================
    // 音符半周期计数（50MHz）
    // =============================
    localparam C1 = 50_000_000 / (2*262);
    localparam D1 = 50_000_000 / (2*294);
    localparam E1 = 50_000_000 / (2*330);
    localparam F1 = 50_000_000 / (2*349);
    localparam G1 = 50_000_000 / (2*392);
    localparam A1 = 50_000_000 / (2*440);

    reg [2:0]  note;
    reg [4:0]  idx;

    // =============================
    // 节拍控制：0.8s 换一个音
    // =============================
    reg [25:0] beat_cnt;

    always @(posedge clk_50M) begin
        if (!en) begin
            beat_cnt <= 26'd0;
            idx      <= 5'd0;
        end
        else if (beat_cnt == 26'd20_000_000) begin
            beat_cnt <= 26'd0;
            idx      <= idx + 1'b1;
        end
        else begin
            beat_cnt <= beat_cnt + 1'b1;
        end
    end

    // =============================
    // 乐谱 ROM
    // =============================
    always @(*) begin
        case (song)
            2'b01: begin // P1 胜利：535353124325
						case (idx)
        0:  note = 5;
        1:  note = 3;
        2:  note = 5;
        3:  note = 3;
        4:  note = 5;
        5:  note = 3;
        6:  note = 1;
        7:  note = 2;
        8:  note = 4;
        9:  note = 3;
        10: note = 2;
        11: note = 5;
        default: note = 0;
    endcase
end


            2'b10: begin // 两只老虎 12311231345
                case (idx)
                    0:  note = 1;
                    1:  note = 2;
                    2:  note = 3;
                    3:  note = 1;
                    4:  note = 1;
                    5:  note = 2;
                    6:  note = 3;
                    7:  note = 1;
                    8:  note = 3;
                    9:  note = 4;
                    10: note = 5;
                    default: note = 0;
                endcase
            end

            default: note = 0;
        endcase
    end

    // =============================
    // 频率发生器（音符变化重起振）
    // =============================
    reg [31:0] freq_div;
    reg [31:0] freq_cnt;
    reg [2:0]  note_d;

    always @(posedge clk_50M) begin
        if (!en) begin
            buz      <= 1'b0;
            freq_cnt <= 32'd0;
            note_d   <= 3'd0;
        end
        else begin
            // 音符变化 → 重置振荡
            if (note != note_d) begin
                freq_cnt <= 32'd0;
                buz      <= 1'b0;
                note_d   <= note;
            end

            case (note)
                1: freq_div <= C1;
                2: freq_div <= D1;
                3: freq_div <= E1;
                4: freq_div <= F1;
                5: freq_div <= G1;
                6: freq_div <= A1;
                default: freq_div <= 32'd0;
            endcase

            if (freq_div != 0) begin
                if (freq_cnt >= freq_div) begin
                    freq_cnt <= 32'd0;
                    buz      <= ~buz;
                end
                else begin
                    freq_cnt <= freq_cnt + 1'b1;
                end
            end
            else begin
                buz      <= 1'b0;
                freq_cnt <= 32'd0;
            end
        end
    end

endmodule
