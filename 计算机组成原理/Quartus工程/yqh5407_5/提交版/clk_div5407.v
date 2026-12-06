module clk_div5407(
    input clk,
    input rst_n,
    output reg slow_en
);

    reg [25:0] cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt <= 26'd0;
            slow_en <= 1'b0;
        end
        else begin
            if (cnt == 26'd49_999_999) begin
                cnt <= 26'd0;
                slow_en <= 1'b1;
            end
            else begin
                cnt <= cnt + 1'b1;
                slow_en <= 1'b0;
            end
        end
    end

endmodule