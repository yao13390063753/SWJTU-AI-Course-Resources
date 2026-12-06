//脉冲产生模块
module yqh_5407_8_2 (
  input clk,
  input pedge,  //上升沿检测输入
  output reg f1
);
//系统时钟频率6MHz，周期约167ns，目标脉冲宽度0.3ms=300us，约需要1800个时钟周期
reg [10:0] count; //计数器寄存器，11位可以表示0-2047
always@(posedge clk) begin
    if(pedge) begin
        count <= 11'd0;
        f1 <= 1'b1;
    end
    else if(f1 == 1'b1 && count < 11'd1799) begin
        count <= count + 11'd1;
    end else if(f1 == 1'b1 && count == 11'd1799) begin
        f1 <= 1'b0;
        count <= 11'd0;
    end
end


endmodule