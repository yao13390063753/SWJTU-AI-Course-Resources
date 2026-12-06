module yqh5407_0_2(
    input        clk,        // FPGA系统时钟，通常为50MHz
    input        rst_n,      // 低电平复位
    output [7:0] Seg,        // 七段数码管段选信号：a,b,c,d,e,f,g,dp
    output [2:0] SEL         // 位选信号，送给外部3-8译码器
);

wire [2:0] scan_sel;
wire [3:0] disp_data;

// 动态扫描模块：负责产生当前扫描到第几位
seg_scan5407 u_scan(
    .clk(clk),
    .rst_n(rst_n),
    .sel(scan_sel)
);

// 根据当前扫描位，选择对应要显示的数字
disp_data_sel5407 u_data_sel(
    .sel(scan_sel),
    .data(disp_data)
);

// 七段译码模块：把4位数字译码成七段数码管段码
seg_decoder5407 u_decoder(
    .din(disp_data),
    .seg(Seg)
);

assign SEL = scan_sel;

endmodule