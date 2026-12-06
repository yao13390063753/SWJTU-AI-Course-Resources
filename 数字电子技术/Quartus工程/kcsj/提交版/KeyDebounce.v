module KeyDebounce(
    input  wire clk,
    input  wire key_in,
    output reg  key_out
);
    // 两级同步 + 5ms 计时消抖
    reg key_sync0, key_sync1;
    reg [17:0] cnt;   // 250000 < 2^18

    always @(posedge clk) begin
        key_sync0 <= key_in;
        key_sync1 <= key_sync0;
    end

    always @(posedge clk) begin
        if (key_sync1 == key_out) begin
            cnt <= 18'd0;
        end else begin
            cnt <= cnt + 1'b1;
            // 50MHz * 0.005s = 250,000
            if (cnt >= 18'd250000) begin
                key_out <= key_sync1;
                cnt <= 18'd0;
            end
        end
    end
endmodule
