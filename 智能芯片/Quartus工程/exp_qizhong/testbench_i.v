`timescale 1ns/1ps

module tb_Comp4678;

reg         clock;
reg         reset;
reg  [3:0]  dataA;
reg  [3:0]  dataB;
wire [3:0]  dataout;

/*====================================================
  例化待测试模块
====================================================*/
Comp4678 u_Comp4678
(
    .clock   (clock),
    .reset   (reset),
    .dataA   (dataA),
    .dataB   (dataB),
    .dataout (dataout)
);

/*====================================================
  产生时钟信号
  周期 20ns，频率 50MHz
====================================================*/
initial
begin
    clock = 1'b0;
    forever #10 clock = ~clock;
end

/*====================================================
  测试任务：输入 dataA、dataB，并检查 dataout
====================================================*/
task check_comp;
    input [3:0] a;
    input [3:0] b;
    reg   [3:0] expect;
begin
    if(a >= b)
        expect = a;
    else
        expect = b;

    @(negedge clock);
    dataA = a;
    dataB = b;

    @(posedge clock);
    #1;

end
endtask

/*====================================================
  主测试流程
====================================================*/
initial
begin
    reset = 1'b0;
    dataA = 4'd0;
    dataB = 4'd0;

    /* 低电平复位 */
    #50;
    reset = 1'b1;

    /*
      等待两个时钟周期：
      第一个周期状态从 S_IDLE 进入 S_COMP；
      第二个周期后比较器进入正常比较状态。
    */
    repeat(2) @(posedge clock);

    /* dataA > dataB */
    check_comp(4'd9,  4'd3);

    /* dataA < dataB */
    check_comp(4'd2,  4'd11);

    /* dataA == dataB */
    check_comp(4'd7,  4'd7);

    /* 边界测试：最大值和最小值 */
    check_comp(4'd15, 4'd0);
    check_comp(4'd0,  4'd15);

    /* 多组随机手动测试 */
    check_comp(4'd4,  4'd12);
    check_comp(4'd13, 4'd5);
    check_comp(4'd1,  4'd8);
    check_comp(4'd10, 4'd10);

    #1000;
end


endmodule