//计数器模块
module yqh_5407_5_1(
    input clk_in,
    input sel,
    input clr,
    output reg [14:0] cnt,
    output reg clk_out
);

parameter N0 = 15'd9247;
parameter TH0 = 15'd5548;
parameter N1 = 15'd32468;
parameter TH1 = 15'd19481;

always @(posedge clk_in or negedge clr) begin
    if(!clr) begin 
        cnt <= 15'd0;
        clk_out <= 1'b1;
    end else begin
        if(!sel) begin 
            if(cnt < N0) begin
                cnt <= cnt + 15'b1;
                clk_out <= (cnt < TH0) ? 1'b1 : 1'b0;
            end else begin
                cnt <= 15'd0;
            end
        end else begin
            if(cnt < N1) begin
                cnt <= cnt + 15'b1;
                clk_out <= (cnt < TH1) ? 1'b1 : 1'b0;
            end else begin
                cnt <= 15'd0;
            end
        end
    end
end

endmodule