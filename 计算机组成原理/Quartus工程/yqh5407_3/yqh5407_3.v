module yqh5407_3(
    input        clk,
    input        rst_n,
    input  [7:0] Din,     // 输入原码：Din[7]符号位，Din[6:0]数值位
    input        f1,
    input        f2,
    output [7:0] out,     // 七段数码管段选
    output [2:0] sel      // 3-8译码器输入
);

wire [7:0] D;
wire [7:0] E;
wire [15:0] s;

wire [8:0] A;
wire [7:0] B;
wire [7:0] C;
wire [2:0] CR;

// 原码一位乘法模块
mul_core u_mul(
    .clk(clk),
    .rst_n(rst_n),
    .Din(Din),
    .f1(f1),
    .f2(f2),

    .D(D),
    .E(E),
    .s(s),

    .A(A),
    .B(B),
    .C(C),
    .CR(CR)
);

// 数码管动态扫描模块
seg_scan u_scan(
    .clk(clk),
    .rst_n(rst_n),
    .D(D),
    .E(E),
    .s(s),
    .out(out),
    .sel(sel)
);

endmodule