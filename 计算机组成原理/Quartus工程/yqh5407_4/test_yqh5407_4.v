`timescale 1ns/1ps

module test_yqh5407_4;

reg clk;
reg rst_n;
reg [7:0] D;
reg Sel;
reg Wt_key;
reg [2:0] S;
reg cin;

wire [7:0] seg_high;
wire [7:0] seg_low;
wire Overflow_led;

yqh5407_4 uut(
    .clk(clk),
    .rst_n(rst_n),
    .D(D),
    .Sel(Sel),
    .Wt_key(Wt_key),
    .S(S),
    .cin(cin),
    .seg_high(seg_high),
    .seg_low(seg_low),
    .Overflow_led(Overflow_led)
);

// 50MHz 时钟
always #10 clk = ~clk;

// 写入 A 或 B
task write_reg;
    input [7:0] data;
    input       sel_value;
    begin
        D = data;
        Sel = sel_value;
        #200;

        // Wt_key 按键低有效：按下为0
        Wt_key = 1'b0;
        #2000;

        Wt_key = 1'b1;
        #2000;
    end
endtask

initial begin
    clk = 1'b0;
    rst_n = 1'b1;
    D = 8'b00000000;
    Sel = 1'b0;
    Wt_key = 1'b1;
    S = 3'b000;
    cin = 1'b1;     // cin按键低有效，不按为1，即Cin=0

    // 复位
    rst_n = 1'b0;
    #500;
    rst_n = 1'b1;
    #1000;

    // 写 A = 5
    write_reg(8'h05, 1'b0);

    // 写 B = 3
    write_reg(8'h03, 1'b1);

    // 清零：F = 00
    S = 3'b000;
    cin = 1'b1;
    #2000;

    // A & B = 05 & 03 = 01
    S = 3'b001;
    #2000;

    // A | B = 07
    S = 3'b010;
    #2000;

    // A ^ B = 06
    S = 3'b011;
    #2000;

    // A + B + Cin，Cin=0，结果 08
    S = 3'b100;
    cin = 1'b1;
    #2000;

    // A + B + Cin，Cin=1，结果 09
    cin = 1'b0;
    #2000;
    cin = 1'b1;
    #1000;

    // A 逻辑左移：05 << 1 = 0A
    S = 3'b101;
    #2000;

    // A 逻辑右移：05 >> 1 = 02
    S = 3'b110;
    #2000;

    // A 算术右移：05 >>> 1 = 02
    S = 3'b111;
    #2000;

    // 测试溢出：A=7F，B=01
    write_reg(8'h7F, 1'b0);
    write_reg(8'h01, 1'b1);

    S = 3'b100;
    cin = 1'b1;
    #3000;

    $stop;
end

endmodule