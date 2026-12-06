module yqh5407_8 (
    input  wire        gclk,        // 系统时钟
    input  wire        rst_n,       // 复位按键 S11，低电平有效
    input  wire        key_step_n,  // 单步执行按键 S0，低电平按下
    input  wire        key_load_n,  // 手动写寄存器按键 S1，低电平按下
    input  wire [11:0] k,           // K0~K11，其中K11暂时不用

    output wire [7:0]  seg,
    output wire [2:0]  sel
);

    // =====================================================
    // 1. 按键单脉冲
    // =====================================================
    wire step_pulse;
    wire load_pulse;

    key_pulse u_key_step (
        .clk   (gclk),
        .rst_n (rst_n),
        .key_n (key_step_n),
        .pulse (step_pulse)
    );

    key_pulse u_key_load (
        .clk   (gclk),
        .rst_n (rst_n),
        .key_n (key_load_n),
        .pulse (load_pulse)
    );

    // =====================================================
    // 2. PC 和 ROM
    // =====================================================
    reg  [3:0]  pc;
    wire [15:0] ir;

    inst_rom u_inst_rom (
        .address (pc),
        .clock   (gclk),
        .q       (ir)
    );

    // =====================================================
    // 3. 指令字段
    // =====================================================
    wire [3:0] op;
    wire [1:0] rx;
    wire [1:0] ry;
    wire [1:0] rz;

    assign op = ir[15:12];
    assign rx = ir[11:10];
    assign ry = ir[9:8];
    assign rz = ir[7:6];

    // =====================================================
    // 4. 拨码开关映射
    //
    // K0~K7：写入数据，K0 是最高位，K7 是最低位
    // K8~K9：写入寄存器选择，K8 是高位，K9 是低位
    // K10：显示模式选择
    //      0 = 寄存器显示
    //      1 = 地址/指令显示
    // =====================================================
    wire [7:0] write_data;
    wire [1:0] write_sel;
    wire       show_mode;

    assign write_data = {k[0], k[1], k[2], k[3], k[4], k[5], k[6], k[7]};
    assign write_sel  = {k[8], k[9]};
    assign show_mode  = k[10];

    // =====================================================
    // 5. 寄存器组
    //
    // 00 = R1
    // 01 = R2
    // 10 = R3
    // 11 = R4
    // =====================================================
    wire [7:0] rx_data;
    wire [7:0] ry_data;

    wire [7:0] r1_data;
    wire [7:0] r2_data;
    wire [7:0] r3_data;
    wire [7:0] r4_data;

    wire       exec_wr_en;
    wire [1:0] exec_wr_addr;
    wire [7:0] exec_wr_data;

    wire       final_wr_en;
    wire [1:0] final_wr_addr;
    wire [7:0] final_wr_data;

    assign final_wr_en   = load_pulse | exec_wr_en;
    assign final_wr_addr = load_pulse ? write_sel  : exec_wr_addr;
    assign final_wr_data = load_pulse ? write_data : exec_wr_data;

    reg_file_4 u_reg_file_4 (
        .clk       (gclk),
        .rst_n     (rst_n),

        .rd_addr_a (rx),
        .rd_addr_b (ry),
        .rd_data_a (rx_data),
        .rd_data_b (ry_data),

        .wr_en     (final_wr_en),
        .wr_addr   (final_wr_addr),
        .wr_data   (final_wr_data),

        .r1_data   (r1_data),
        .r2_data   (r2_data),
        .r3_data   (r3_data),
        .r4_data   (r4_data)
    );

    // =====================================================
    // 6. 控制器 / 执行单元
    // =====================================================
    controller_exec u_controller_exec (
        .op         (op),
        .rx         (rx),
        .ry         (ry),
        .rz         (rz),

        .rx_data    (rx_data),
        .ry_data    (ry_data),

        .exec_en    (step_pulse),

        .wr_en      (exec_wr_en),
        .wr_addr    (exec_wr_addr),
        .wr_data    (exec_wr_data)
    );

    // =====================================================
    // 7. PC 更新
    // =====================================================
    always @(posedge gclk or negedge rst_n) begin
        if (!rst_n) begin
            pc <= 4'd0;
        end else if (step_pulse) begin
            pc <= pc + 4'd1;
        end
    end

    // =====================================================
    // 8. 显示内容
    //
    // show_mode = 0：
    // R1高 R1低 R2高 R2低 R3高 R3低 R4高 R4低
    //
    // show_mode = 1：
    // PC高 PC低 IR[15:12] IR[11:8] IR[7:4] IR[3:0] 灭 灭
    // =====================================================
    wire [3:0] h0;
    wire [3:0] h1;
    wire [3:0] h2;
    wire [3:0] h3;
    wire [3:0] h4;
    wire [3:0] h5;
    wire [3:0] h6;
    wire [3:0] h7;

    wire en0;
    wire en1;
    wire en2;
    wire en3;
    wire en4;
    wire en5;
    wire en6;
    wire en7;

    assign h0 = show_mode ? 4'h0          : r1_data[7:4];
    assign h1 = show_mode ? pc            : r1_data[3:0];
    assign h2 = show_mode ? ir[15:12]     : r2_data[7:4];
    assign h3 = show_mode ? ir[11:8]      : r2_data[3:0];
    assign h4 = show_mode ? ir[7:4]       : r3_data[7:4];
    assign h5 = show_mode ? ir[3:0]       : r3_data[3:0];
    assign h6 = show_mode ? 4'h0          : r4_data[7:4];
    assign h7 = show_mode ? 4'h0          : r4_data[3:0];

    assign en0 = 1'b1;
    assign en1 = 1'b1;
    assign en2 = 1'b1;
    assign en3 = 1'b1;
    assign en4 = 1'b1;
    assign en5 = 1'b1;
    assign en6 = ~show_mode;
    assign en7 = ~show_mode;

    seg8_scan u_seg8_scan (
        .clk   (gclk),
        .rst_n (rst_n),

        .hex0  (h0),
        .hex1  (h1),
        .hex2  (h2),
        .hex3  (h3),
        .hex4  (h4),
        .hex5  (h5),
        .hex6  (h6),
        .hex7  (h7),

        .en0   (en0),
        .en1   (en1),
        .en2   (en2),
        .en3   (en3),
        .en4   (en4),
        .en5   (en5),
        .en6   (en6),
        .en7   (en7),

        .seg   (seg),
        .sel   (sel)
    );

endmodule