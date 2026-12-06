module exp6_sys2458 (
    input             clk50m,     // 50MHz，Pin_F1
    input             rst_n,      // 复位按键，低有效，Pin_N2

    input      [11:0] k,          // 12位拨码开关
    input      [11:0] s,          // 12位按键，按下为0

    output     [11:0] led,        // 12位LED，高电平点亮

    output     [7:0]  seg,        // 八位动态数码管段码，高有效
    output     [2:0]  sel,        // 八位动态数码管位选

    output     [7:0]  ds1_seg,    // DS1静态数码管，低有效
    output     [7:0]  ds2_seg     // DS2静态数码管，低有效
);

    wire clk;
    assign clk = clk50m;

    // 按键按下为低电平，取反后变为高有效
    wire [11:0] key_press_high;
    wire [11:0] key_pulse;

    assign key_press_high = ~s;

    genvar i;
    generate
        for (i = 0; i < 12; i = i + 1) begin : GEN_KEY
            key_debounce_pulse2458 u_key_debounce (
                .clk       (clk),
                .rst_n     (rst_n),
                .key_in    (key_press_high[i]),
                .key_pulse (key_pulse[i])
            );
        end
    endgenerate

    // S10作为软件清零键
    reg soft_clr;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            soft_clr <= 1'b0;
        else
            soft_clr <= key_pulse[10];
    end

    wire sys_rst_n;
    assign sys_rst_n = rst_n & ~soft_clr;

    // 当前选择寄存器
    // 0:R0，1:R1，2:R2，3:R3，4:PC
    reg [2:0] cur_sel;

    always @(posedge clk or negedge sys_rst_n) begin
        if (!sys_rst_n) begin
            cur_sel <= 3'd0;
        end else begin
            if      (key_pulse[0]) cur_sel <= 3'd0;
            else if (key_pulse[1]) cur_sel <= 3'd1;
            else if (key_pulse[2]) cur_sel <= 3'd2;
            else if (key_pulse[3]) cur_sel <= 3'd3;
            else if (key_pulse[4]) cur_sel <= 3'd4;
        end
    end

    wire [7:0] reg_bus;
    wire [7:0] alu_f;
    wire       alu_cout;

    wire [7:0] alu_a;
    wire [7:0] alu_b;

    wire [7:0] r0;
    wire [7:0] r1;
    wire [7:0] r2;
    wire [7:0] r3;
    wire [7:0] pc;

    // S5：写入外部拨码数据 K[7:0]
    // S8：写入 ALU 输出结果
    wire reg_wr;
    wire reg_sin;

    assign reg_wr  = key_pulse[5] | key_pulse[8];
    assign reg_sin = key_pulse[8];     // 0:外部Data，1:ALU输出

    reg_group2458 u_reg_group (
        .clk      (clk),
        .rst_n    (sys_rst_n),

        .wr       (reg_wr),
        .addr     (cur_sel),
        .sin      (reg_sin),

        .data_in  (k[7:0]),
        .alu_in   (alu_f),

        .pc_inc   (key_pulse[9]),

        .qout     (reg_bus),

        .r0       (r0),
        .r1       (r1),
        .r2       (r2),
        .r3       (r3),
        .pc       (pc)
    );

    alu2458 u_alu (
        .clk   (clk),
        .rst_n (sys_rst_n),

        .din   (reg_bus),
        .wt_a  (key_pulse[6]),
        .wt_b  (key_pulse[7]),

        // 修改处：把 K8~K11 的操作码顺序反过来
        // 原来写法 .op(k[11:8])：K11是高位，K8是低位
        // 现在写法如下：K8是高位，K11是低位
        .op    ({k[8], k[9], k[10], k[11]}),

        .A     (alu_a),
        .B     (alu_b),
        .F     (alu_f),
        .Cout  (alu_cout)
    );

    // 八位动态数码管显示 R0、R1、R2、R3
    seg7_dyn2458 u_seg7_dyn (
        .clk   (clk),
        .rst_n (sys_rst_n),

        .r0    (r0),
        .r1    (r1),
        .r2    (r2),
        .r3    (r3),

        .seg   (seg),
        .sel   (sel)
    );

    // DS1、DS2 显示 PC
    seg7_static2458 u_ds1 (
        .hex (pc[7:4]),
        .seg (ds1_seg)
    );

    seg7_static2458 u_ds2 (
        .hex (pc[3:0]),
        .seg (ds2_seg)
    );

    // LED显示 ALU 输出与选择状态
    assign led[7:0]  = alu_f;
    assign led[8]    = alu_cout;
    assign led[11:9] = cur_sel;

endmodule
