module debounce(
    input        clk,
    input        rst_n,
    input        key_in,
    output reg   key_state,
    output reg   key_pulse
);

parameter CNT_MAX = 20'd999_999;   // 20ms @ 50MHz

reg [19:0] cnt;
reg key_sync0;
reg key_sync1;
reg key_last;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        key_sync0 <= 1'b0;
        key_sync1 <= 1'b0;
    end
    else begin
        key_sync0 <= key_in;
        key_sync1 <= key_sync0;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        cnt       <= 20'd0;
        key_state <= 1'b0;
    end
    else if(key_sync1 != key_state) begin
        if(cnt < CNT_MAX)
            cnt <= cnt + 1'b1;
        else begin
            cnt       <= 20'd0;
            key_state <= key_sync1;
        end
    end
    else begin
        cnt <= 20'd0;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        key_last  <= 1'b0;
        key_pulse <= 1'b0;
    end
    else begin
        key_last  <= key_state;
        key_pulse <= (~key_last) & key_state;
    end
end

endmodule
