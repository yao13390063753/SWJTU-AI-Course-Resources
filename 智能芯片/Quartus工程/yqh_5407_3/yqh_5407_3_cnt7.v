//输入clk、en，输出Q[2:0]
module yqh_5407_3_cnt7(
    input clk,    // 时钟信号（接CLK0）
    input en,     // 使能信号（接SW1）
    output reg [2:0] Q   // 3位输出，0-6（接LED20-18）
);

// 时钟上升沿触发（clk变高时执行）
always @(posedge clk) begin
    if (en == 1'b1) begin  // 若使能为高
        if (Q < 3'd6) begin // 没数到6，就加1
            Q <= Q + 1'b1;
        end else begin      // 数到6了，回到0
            Q <= 3'd0;
        end
    end else begin          // 使能为低，保持当前值
        Q <= Q;
    end
end

endmodule