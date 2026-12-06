`timescale 1ns/100ps
module test_yqh5407_2;

reg clk;
reg rst_n;
reg [3:0] key_col;

wire [3:0] key_row;
wire [7:0] seg;

//实例化
yqh5407_2 uut(
    .clk(clk),
    .rst_n(rst_n),
    .key_col(key_col),
    .key_row(key_row),
    .seg(seg)
);

//50MHz时钟
always #10 clk = ~clk;

//debug
initial begin
    $display("--------------------------------------------------------------------------");
    $display("time\t\trst_n\tkey_row\tkey_col\tseg\tscan_clk\tkey_valid\tkey_value\tdisp_data");
    $display("--------------------------------------------------------------------------");
end

always @(posedge uut.scan_clk or negedge rst_n) begin
    $display("%0t\t%b\t%b\t%b\t%h\t%b\t\t%b\t\t%h\t\t%h",
             $time, rst_n, key_row, key_col, seg,
             uut.scan_clk, uut.key_valid, uut.key_value, uut.disp_data);
end

initial begin
    clk = 1'b0;
    rst_n = 1'b0;
    key_col = 4'b1111;

    // 复位
    #100;
    rst_n = 1'b1;

    // 等待几拍扫描稳定
    #500;

    // 按键1 (1,1)
    wait(key_row == 4'b1110);
    $display("\n********** PRESS KEY 1 **********\n");
    key_col = 4'b1110;
    #300;
    key_col = 4'b1111;
    #1000;

    // 按键5 (2,2)
    wait(key_row == 4'b1101);
    $display("\n********** PRESS KEY 5 **********\n");
    key_col = 4'b1101;
    #300;
    key_col = 4'b1111;
    #1000;

    // 按键A (1,4)
    wait(key_row == 4'b1110);
    $display("\n********** PRESS KEY A **********\n");
    key_col = 4'b0111;
    #300;
    key_col = 4'b1111;
    #1000;

    // 按键* -> E (4,1)
    wait(key_row == 4'b0111);
    $display("\n********** PRESS KEY * -> E **********\n");
    key_col = 4'b1110;
    #300;
    key_col = 4'b1111;
    #1000;

    // 按键# -> F (4,3)
    wait(key_row == 4'b0111);
    $display("\n********** PRESS KEY # -> F **********\n");
    key_col = 4'b1011;
    #300;
    key_col = 4'b1111;
    #1000;

    $display("\n********** TEST FINISH **********\n");
    $stop;
end

endmodule