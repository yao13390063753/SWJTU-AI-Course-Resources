module IDindex_counter(
    input clk,
    input rst_n,
    input key_pulse,        // 消抖后的按键脉冲
    output reg [1:0] IDindex   // 模式输出，0-2
);
always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            IDindex <= 2'd0;
        end
        else begin
            if (key_pulse) begin
                if (IDindex == 2'd3)
                    IDindex <= 2'd0;
                else
                    IDindex <= IDindex + 1'b1;
            end
        end
    end
endmodule