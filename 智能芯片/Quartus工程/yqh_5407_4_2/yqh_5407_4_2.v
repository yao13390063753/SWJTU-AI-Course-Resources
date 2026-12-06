//顶层模块
module yqh_5407_4_2 (
    input clk, //时钟信号
    input clr,
    input upd,
    input en,
    input load,
    input [3:0] data,
    output     CO,
    output    [3:0] Q,
    output     [3:0] LED
);


yqh_5407_4_2_1 U1 (
    .clk        (clk),
    .clr        (clr),
    .upd        (upd),
    .en         (en),
    .load       (load),
    .data       (data),
    .CO         (CO),
    .Q          (Q )
);

yqh_5407_4_2_2 U2 (
    .clr        (clr),
    .Q          (Q),
    .LED        (LED)
);

endmodule