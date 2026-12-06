module Counter(
    input clk_50M,
    input [1:0] CounterFlag,   // 00 clear, 01 stop, 10 start
    output reg [13:0] CounterOut
);

reg [31:0] inner_cnt;

initial begin
    inner_cnt <= 32'd0;
    CounterOut <= 14'd0;
end

always @(posedge clk_50M) begin
    case (CounterFlag)
        2'b00: begin
            inner_cnt <= 32'd0;
            CounterOut <= 14'd0;
        end
        2'b01: begin
            // 停止，保持当前值
            inner_cnt <= inner_cnt;
            CounterOut <= CounterOut;
        end
        2'b10: begin
            if (inner_cnt < 32'd5000-1) begin
                inner_cnt <= inner_cnt + 1;
            end else begin
                inner_cnt <= 32'd0;
                if (CounterOut != 14'd9999) CounterOut <= CounterOut + 1;
            end
        end
        default: begin
            inner_cnt <= inner_cnt;
            CounterOut <= CounterOut;
        end
    endcase
end

endmodule

