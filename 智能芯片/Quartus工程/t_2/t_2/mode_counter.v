module mode_counter(
    input clk,
    input rst_n,
    input key_pulse,        // 消抖后的按键脉冲
    output reg [2:0] mode   // 模式输出，0-3
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mode <= 3'd0;
        end
        else begin
            if (key_pulse) begin
                if (mode == 3'd4)  // 模式循环0-3
                    mode <= 3'd0;
                else
                    mode <= mode + 1'b1;
            end
        end
    end
endmodule