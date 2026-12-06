module LedFlow9(
    input  wire       clk_50M,
    input  wire       en,          // 结算态使能
    output reg [8:0]  led
);
    reg [24:0] div_cnt;
    reg [3:0]  pos;   // 0..8

    always @(posedge clk_50M) begin
        if (!en) begin
            div_cnt <= 25'd0;
            pos     <= 4'd0;
            led     <= 9'd0;
        end else begin
            div_cnt <= div_cnt + 1'b1;
            // ~20ms 一步
            if (div_cnt == 25'd1_000_000) begin
                div_cnt <= 25'd0;
                pos     <= (pos == 4'd8) ? 4'd0 : pos + 1'b1;
                led     <= (9'b1 << pos);
            end
        end
    end
endmodule
