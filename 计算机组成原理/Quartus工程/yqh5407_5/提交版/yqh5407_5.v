module yqh5407_5(
    input clk,              // 系统时钟，接 Pin_F1，50MHz
    input rst_n,            // 复位，低电平有效，接 Pin_N2

    input [7:0] data_in,    // K0~K7 数据输入

    input RA1,              // K9
    input RA0,              // K8
    input Wt,               // K10
    input Rd,               // S0，按下为0，松开为1

    input [1:0] M,          // S1、S2，原始按键信号，按下为0，松开为1

    output [7:0] seg,       // 七段数码管段选，高电平点亮
    output [2:0] sel        // 三位位选选择线，选择8个数码管之一
);

    wire [1:0] addr;
    wire [7:0] reg_out;
    wire [7:0] pc_out;

    wire slow_en;

    // M_real 是取反后的 PC 控制信号
    // 因为 S1、S2 按下为0，松开为1
    // 取反后变成：按下=1，松开=0
    wire [1:0] M_real;

    assign addr = {RA1, RA0};

    assign M_real = ~M;

    //====================================================
    // 慢速操作使能
    // 大约1秒产生一次 slow_en
    //====================================================
    clk_div5407 u_clk_div(
        .clk(clk),
        .rst_n(rst_n),
        .slow_en(slow_en)
    );

    //====================================================
    // 4个8位通用寄存器 R0~R3
    //====================================================
    reg_group5407 u_reg_group(
        .clk(clk),
        .rst_n(rst_n),
        .slow_en(slow_en),
        .data_in(data_in),
        .addr(addr),
        .Wt(Wt),
        .Rd(Rd),
        .data_out(reg_out)
    );

    //====================================================
    // 8位 PC 寄存器
    //====================================================
    pc_reg5407 u_pc_reg(
        .clk(clk),
        .rst_n(rst_n),
        .slow_en(slow_en),
        .data_in(data_in),
        .M(M_real),
        .pc_out(pc_out)
    );

    //====================================================
    // 动态数码管显示
    // 显示格式：PC高 PC低 REG高 REG低
    //====================================================
    seg_scan5407 u_seg_scan(
        .clk(clk),
        .rst_n(rst_n),
        .reg_data(reg_out),
        .pc_data(pc_out),
        .seg(seg),
        .sel(sel)
    );

endmodule