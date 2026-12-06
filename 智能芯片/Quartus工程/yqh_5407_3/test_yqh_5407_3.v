`timescale 1ns/1ns
module test_yqh_5407_3;
reg clk;
reg en;
wire [2:0] Q;
wire [6:0] codeout;

yqh_5407_3 uut(
    .clk(clk),
    .en(en),
    .Q(Q),
    .codeout(codeout)
);

initial begin 
    en = 1'b0;
    clk = 1'b0;
    #100;
    en = 1'b1;
    #400;
    en = 1'b0;
    #100;
    
    $finish;
end

always begin
    clk = ~clk;
    #10;
end

endmodule