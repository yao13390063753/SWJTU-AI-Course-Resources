module yqh_5407_7_2_1(
	input clk,
	input rst_n,
//	input key_in,
	input en_counter,
	output reg cnt_full
);

// 2. 20ms计数器相关信号（50MHz时钟→1000000次计数=20ms）
reg [19:0] cnt;       // 20位计数器（最大计数值1048575，足够存1000000）
 
always@(posedge clk or negedge rst_n) begin
    if(!rst_n) begin          // 复位时计数器归零
        cnt <= 20'd0;
    end else if(en_counter) begin  // 使能时，每时钟上升沿加1
        cnt <= cnt + 1'b1;
    end else begin            // 未使能时，计数器清零（下次计数从0开始）
        cnt <= 20'd0;
    end
end

always@(posedge clk or negedge rst_n) begin
    if(!rst_n) begin          // 复位时满标志无效
        cnt_full <= 1'b0;
    end else if(cnt == 20'd1000000) begin  // 计到1000000次（20ms），满标志置1
        cnt_full <= 1'b1;
    end else begin            // 其他时候满标志置0
        cnt_full <= 1'b0;
    end
end

endmodule
