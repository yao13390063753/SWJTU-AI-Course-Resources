
module yqh_5407_3(
    input clk,        // 外部时钟（接CLK0，PIN_88）
    input en,         // 外部使能（接SW1）
    output [2:0] Q,          // 中间信号（接LED20-18，观测计数）
    output [6:0] codeout     // 外部LED控制（接LED16-10）
);

//实例化计数器模块
yqh_5407_3_cnt7 u_cnt_7(
    .clk(clk),    // 计数器的clk接顶层的clk
    .en(en),      // 计数器的en接顶层的en
    .Q(Q)         // 计数器的Q接顶层的Q（引出去观测）
);

//实例化译码器模块
yqh_5407_3_decoderled u_decoder_led(
    .codein(Q),   // 译码器的codein接计数器的Q
    .codeout(codeout)  // 译码器的codeout接顶层的codeout（控制LED）
);

endmodule