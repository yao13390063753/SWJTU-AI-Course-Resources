module t_2(
    input clk,
    input rst_n,
    input key0_raw, key1_raw, key2_raw, key3_raw, key4_raw, key10_raw, key11_raw,
    output [7:0]Dout,SEG,
    output led0,        // 倒计时指示灯
    output beep         // 新增：蜂鸣器输出（连接到pin128）
);

wire [3:0]Y;
wire [2:0]SEL;
wire [2:0]mode;
wire [1:0]IDindex;
wire clk_1hz, clk_100hz, clk_1khz, clk_2khz;
wire key0_out, key1_out, key2_out, key3_out, key4_out, key10_out, key11_out;

// 时钟分频
clk_div clk_div(
    .clk(clk),
    .rst_n(rst_n),
    .clk_1hz(clk_1hz),
    .clk_100hz(clk_100hz),
    .clk_1khz(clk_1khz),
    .clk_2khz(clk_2khz)
);

// 数码管扫描
clk_SEL counter(clk_2khz, SEL);
digit_driver digitdriver(SEL, SEG);
bcd_Decoder decoder(Y, Dout);

// 按键消抖
key_debounce k0(clk_100hz, rst_n, key0_raw, key0_out);
key_debounce k1(clk_100hz, rst_n, key1_raw, key1_out);
key_debounce k2(clk_100hz, rst_n, key2_raw, key2_out);
key_debounce k3(clk_100hz, rst_n, key3_raw, key3_out);
key_debounce k4(clk_100hz, rst_n, key4_raw, key4_out);  // 新增key4消抖
key_debounce k10(clk_100hz, rst_n, key10_raw, key10_out);
key_debounce k11(clk_100hz, rst_n, key11_raw, key11_out);

// 模式计数器
mode_counter mode_counter(
    .clk(clk_100hz),
    .rst_n(rst_n),
    .key_pulse(key0_out),
    .mode(mode)
);

// ID索引计数器
IDindex_counter IDindex_counter(
    .clk(clk_100hz),
    .rst_n(rst_n),
    .key_pulse(key1_out),
    .IDindex(IDindex)
);

// 显示模块 - 添加led0和beep连接
Displayer displayer(
    .rst_n(rst_n),
    .SEL(SEL),
    .mode(mode),
    .Y(Y),
    .clk_1hz(clk_1hz),
    .clk_100hz(clk_100hz),
    .clk_1khz(clk_1khz),
    .clk_2khz(clk_2khz),
    .IDindex(IDindex),
    .key2_out(key2_out),
    .key3_out(key3_out),
    .key4_out(key4_out),  // 新增key4_out连接
    .key10_out(key10_out),
    .key11_out(key11_out),
    .led0(led0),        // 连接LED0
    .beep(beep)         // 连接蜂鸣器
);

endmodule