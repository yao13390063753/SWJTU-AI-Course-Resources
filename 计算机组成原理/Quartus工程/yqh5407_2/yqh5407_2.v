module yqh5407_2(
    input clk,              // 50MHz系统时钟（Pin_F1）
    input rst_n,            // 低电平复位

    input [3:0] key_col,    // 矩阵键盘列输入
    output [3:0] key_row,   // 矩阵键盘行输出

    output [7:0] seg        // 七段数码管段码输出
);

wire scan_clk;             // 分频后的扫描时钟
wire [3:0] key_value;      // 按键值
wire key_valid;            // 按键有效标志

reg [3:0] disp_data;       // 最终送去显示的数据

//
// 1. 分频模块
//
clk_div u_clk_div(
    .clk(clk),
    .rst_n(rst_n),
    .scan_clk(scan_clk)
);

//
// 2. 矩阵键盘扫描模块
//
key_scan u_key_scan(
    .scan_clk(scan_clk),
    .rst_n(rst_n),
    .col(key_col),
    .row(key_row),
    .key_value(key_value),
    .key_valid(key_valid)
);

//
// 3. 按键值锁存
//    检测到有效按键时，更新显示内容
//
always @(posedge scan_clk or negedge rst_n)
begin
    if(!rst_n)
        disp_data <= 4'h0;
    else if(key_valid)
        disp_data <= key_value;
    else
        disp_data <= disp_data;
end

//
// 4. 七段数码管译码模块
//
seg7_decoder u_seg7_decoder(
    .data(disp_data),
    .seg(seg)
);

endmodule