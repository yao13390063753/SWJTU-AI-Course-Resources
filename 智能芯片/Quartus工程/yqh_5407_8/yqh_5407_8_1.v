//脉冲边沿检测模块
module yqh_5407_8_1 (
  input clk,
  input f0,
  output reg pedge   //上升沿检测输出
);

reg reg_t1,reg_t2; //定义中间信号寄存器

always@(posedge clk) begin
    reg_t1 <= f0;   //所存当前时刻f0
    reg_t2 <= reg_t1;  //所存上一时刻f0
    if(reg_t2 == 1'b0 && reg_t1 == 1'b1) begin
        //检测到上升沿
        pedge <= 1'b1;
    end
    else begin
        pedge <= 1'b0;
    end
end
endmodule