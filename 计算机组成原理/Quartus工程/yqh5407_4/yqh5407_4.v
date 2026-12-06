module yqh5407_4(
    input        clk,
    input        rst_n,
    input  [7:0] D,
    input        Sel,
    input        Wt_key,
    input  [2:0] S,
    input        cin,

    output [7:0] seg_high,
    output [7:0] seg_low,
    output       Overflow_led
);

wire [7:0] A;
wire [7:0] B;
wire [7:0] f;
wire       overflow;
wire       wt_pulse;
wire       wt_state;

// 如果 cin 接按键，按键低有效，所以要反相
wire cin_use;
assign cin_use = ~cin;

// 按键消抖
// Wt_key 按下为低电平，所以输入消抖模块前取反
debounce u_debounce(
    .clk(clk),
    .rst_n(rst_n),
    .key_in(~Wt_key),
    .key_state(wt_state),
    .key_pulse(wt_pulse)
);

// A/B 暂存器
reg_ab u_reg_ab(
    .clk(clk),
    .rst_n(rst_n),
    .wt_pulse(wt_pulse),
    .Sel(Sel),
    .D(D),
    .A(A),
    .B(B)
);

// ALU 核心
alu_8bit u_alu_8bit(
    .S(S),
    .cin(cin_use),
    .A(A),
    .B(B),
    .overflow(overflow),
    .f(f)
);

// 左边/高位数码管实际接到了 seg_low，所以这里交换显示内容
seg7_decoder u_seg_high(
    .din(f[3:0]),
    .seg(seg_high)
);

// 右边/低位数码管实际接到了 seg_high，所以这里交换显示内容
seg7_decoder u_seg_low(
    .din(f[7:4]),
    .seg(seg_low)
);

// 溢出指示灯
assign Overflow_led = overflow;

endmodule

