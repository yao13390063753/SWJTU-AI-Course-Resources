`timescale 1ns/1ns
module test_yqh_5407_4;
reg clkin;
reg upd;
reg clr;
reg load;
reg [3:0] data;
reg en;
wire CO;
wire [3:0] Q;
//实例化
yqh_5407_4 uut(
    .clkin(clkin),
    .upd(upd),
    .clr(clr),
    .load(load),
    .data(data),
    .en(en),
    .CO(CO),
    .Q(Q)
);

always begin
    clkin = ~clkin;
    #10;
end

initial begin
    clkin = 1'b0;
    clr = 1'b0;
    load = 1'b1;
    en = 1'b0;
    upd = 1'b1;
    #50;
    clr = 1'b1;
    en = 1'b1;
    #200;
    //测试置数
    data = 4'd5;
    load = 1'b0;
    #20;
    load = 1'b1;
    #200;
    upd = 1'b0;
    #100;
    clr = 1'b0;
    #20;
    clr = 1'b1;
    #200;
    
    $finish;
end
endmodule