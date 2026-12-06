//计时器模块
module yqh_5407_4_2_1 (
    input               clk         , //时钟信号
    input               clr       , //复位信号，低电平有效
    input upd,
    input     en,
    input load,
    input [3:0] data,
    output reg CO,
    output reg [3:0] Q
);
//加计数循环
always@(posedge clk or negedge clr) begin
    if(!clr) begin
        Q <= 4'd1;  // 复位时计数器为1
        CO <= 1'b0;
    end else if (!load) begin
        Q <= data;
        CO <= 1'b0;
    end else if(en) begin
            if(upd) begin //加计数1-10
                if(Q < 4'd10) begin  // 1~10循环：计数到10之前，每时钟加1
                    Q <= Q + 1'b1;
                    CO <= 1'b0;
                end else begin      // 计数到10后，归1循环
                    Q <= 4'd1;
                    CO <= 1'b1;
                end
            end else begin  //减计数
                if(Q > 4'd1) begin  // 1~10循环：计数到1之前，每时钟减1
                    Q <= Q - 1'b1;
                    CO <= 1'b0;
                end else begin      // 计数到1后，归10循环
                    Q <= 4'd10;
                    CO <= 1'b1;
                end
            end
        end else begin
            Q <= Q; // 不使能时保持不变
            CO <= 1'b0;
        end
    end
endmodule