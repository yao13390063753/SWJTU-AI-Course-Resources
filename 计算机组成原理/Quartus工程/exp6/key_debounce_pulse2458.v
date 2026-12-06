module key_debounce_pulse2458 #(
    parameter CNT_MAX = 20'd999_999
)(
    input  clk,
    input  rst_n,
    input  key_in,
    output reg key_pulse
);

    reg key_sync0;
    reg key_sync1;

    reg key_stable;
    reg key_stable_d;

    reg [19:0] cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            key_sync0 <= 1'b0;
            key_sync1 <= 1'b0;
        end else begin
            key_sync0 <= key_in;
            key_sync1 <= key_sync0;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt        <= 20'd0;
            key_stable <= 1'b0;
        end else begin
            if (key_sync1 == key_stable) begin
                cnt <= 20'd0;
            end else begin
                if (cnt >= CNT_MAX) begin
                    key_stable <= key_sync1;
                    cnt        <= 20'd0;
                end else begin
                    cnt <= cnt + 20'd1;
                end
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            key_stable_d <= 1'b0;
            key_pulse    <= 1'b0;
        end else begin
            key_stable_d <= key_stable;
            key_pulse    <= key_stable & ~key_stable_d;
        end
    end

endmodule