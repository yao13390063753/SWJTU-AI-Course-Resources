module seg_scan5407(
    input        clk,
    input        rst_n,
    output reg [2:0] sel
);

reg [15:0] cnt;

// 50MHz时钟下，50000个周期约为1ms
parameter CNT_MAX = 16'd49999;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        cnt <= 16'd0;
        sel <= 3'd0;
    end
    else begin
        if(cnt == CNT_MAX) begin
            cnt <= 16'd0;
            sel <= sel + 3'd1;
        end
        else begin
            cnt <= cnt + 16'd1;
        end
    end
end

endmodule