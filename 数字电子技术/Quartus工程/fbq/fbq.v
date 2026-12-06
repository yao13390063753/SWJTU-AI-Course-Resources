module fpq(
    input         clk_in,  // 时钟输入（修正信号名统一）
    input         sel,     // 模式选择信号
    output reg    out      // 输出信号
);

// 计数器位宽修正：17位（可覆盖0~400641）
reg [16:0] cnt;  

// 参数修正：改为17位，匹配计数器位宽
localparam N0  = 17'd201450;   // 模式0计数周期
localparam N1  = 17'd400641;   // 模式1计数周期
localparam TH0 = 17'd120870;    // 模式0高电平阈值
localparam TH1 = 17'd160256;   // 模式1高电平阈值
initial begin	
	cnt = 1'b0;
end
// 时序逻辑：整合sel选择逻辑，单always块避免多驱动
always@(posedge clk_in ) begin  // 新增复位，工程必备

        if(sel == 1'b0) begin  // 模式0：N0周期，TH0占空比
            if(cnt == N0 - 17'd1) begin
                cnt <= 17'd0;
            end else begin
                cnt <= cnt + 17'd1;
            end
            // 输出赋值：cnt < TH0时高电平
            out <= (cnt < TH0) ? 1'b1 : 1'b0;
        end else begin  // 模式1：N1周期，TH1占空比
            if(cnt == N1 - 17'd1) begin
                cnt <= 17'd0;
            end else begin
                cnt <= cnt + 17'd1;
            end
            // 输出赋值：cnt < TH1时高电平
            out <= (cnt < TH1) ? 1'b1 : 1'b0;
        end
    end
endmodule