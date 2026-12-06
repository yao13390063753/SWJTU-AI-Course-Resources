module yqh_5407_0_2 (
    input clk_50M,
    input rst_n,
    input key,
    output reg [3:0] Q,
    output reg CO,
    output reg pedge
);

//边沿检测
reg key_reg1, key_reg2;

always @(posedge clk_50M or negedge rst_n) begin
    if (!rst_n) begin
        key_reg1 <= 1'b0;
        key_reg2 <= 1'b0;
        pedge <= 1'b0;
    end else begin
        key_reg1 <= key;   //当前时刻key
        key_reg2 <= key_reg1; //上一时刻key
       // 检测 key_reg1 上升沿
        pedge <= key_reg1 & ~key_reg2;
    end
end

//十进制计数器
always @(posedge clk_50M or negedge rst_n) begin
    if (!rst_n) begin
        Q <= 4'd0;
        CO <= 1'b0;
    end else begin
        if(pedge) begin
            if(Q == 4'd9) begin
                Q <= 4'd0;
                CO <= 1'b1;
            end else begin
                Q <= Q + 4'd1;
                CO <= 1'b0;
            end
        end else begin
            CO <= 1'b0;
        end
    end
end
endmodule