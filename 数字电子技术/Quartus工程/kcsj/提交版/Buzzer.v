module Buzzer(
    input clk_50M,          // 50MHz时钟
    input buzzer_en,        // 蜂鸣器使能（LED点亮时置1）
    input buzzer_err,       // 犯规提示使能
    output reg buzzer_out   // 蜂鸣器输出（接物理蜂鸣器引脚）
);

reg [25:0] err_cnt;

// 有源蜂鸣器：直接高低电平驱动；无源蜂鸣器可替换为 PWM
always @(posedge clk_50M) begin
    if (buzzer_en && !buzzer_err) begin
        buzzer_out <= 1'b0;   // 有源蜂鸣器低电平响（按硬件调整）
        err_cnt <= 26'd0;
    end
    else if (buzzer_err) begin
        err_cnt <= err_cnt + 1'b1;
        if (err_cnt <= 26'd10_000_000) begin
            buzzer_out <= 1'b0;
        end else if (err_cnt <= 26'd25_000_000) begin
            buzzer_out <= 1'b1;
        end else if (err_cnt <= 26'd35_000_000) begin
            buzzer_out <= 1'b0;
        end else if (err_cnt <= 26'd50_000_000) begin
            buzzer_out <= 1'b1;
        end else begin
            err_cnt <= 26'd0;
        end
    end
    else begin
        buzzer_out <= 1'b1; // 默认为关闭状态（按硬件调整）
        err_cnt <= 26'd0;
    end
end

endmodule