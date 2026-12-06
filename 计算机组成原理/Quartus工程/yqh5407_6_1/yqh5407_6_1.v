module yqh5407_6_1 (
    input        gclk,
    input        rst_n,      // S11，按下复位，低电平有效

    input  [7:0] Data,       // K0~K7，按 qsf 分配：K0最高位，K7最低位

    // 以下端口名沿用原来的 qsf，不改引脚
    input        Sin,        // S2：选 R2
    input        WrEn,       // S3：选 R3
    input  [1:0] WrReg,      // WrReg[0]=S7, WrReg[1]=S8
    input        WrPC,       // S4：选 PC

    input        Sout,       // K11，此版本不使用
    input  [1:0] RS,         // RS[0]=S5, RS[1]=S6

    input        Wt,         // S0：选 R0
    input        Sel,        // S1：选 R1

    input  [2:0] ALU_Sel,    // K8~K10，K8最高位，K10最低位
    input  [1:0] Disp_Reg_Sel, // S9/S10，此版本暂时不用

    output [7:0] seg,
    output [2:0] sel,

    output [7:0] led,
    output       Cout
);

    // ============================================================
    // 按键取反：硬件按下=0，这里转成 btn=1 表示按下
    // ============================================================

    wire btn_s0  = ~Wt;              // 选 R0
    wire btn_s1  = ~Sel;             // 选 R1
    wire btn_s2  = ~Sin;             // 选 R2
    wire btn_s3  = ~WrEn;            // 选 R3
    wire btn_s4  = ~WrPC;            // 选 PC

    wire btn_s5  = ~RS[0];           // Data -> 当前选中
    wire btn_s6  = ~RS[1];           // 当前选中 -> A
    wire btn_s7  = ~WrReg[0];        // 当前选中 -> B
    wire btn_s8  = ~WrReg[1];        // F -> 当前选中

    wire btn_s9  = ~Disp_Reg_Sel[0]; // 暂时不用
    wire btn_s10 = ~Disp_Reg_Sel[1]; // 暂时不用

    wire rst_n_real = rst_n;

    // 避免未使用输入产生影响
    wire unused_sout = Sout;
    wire unused_s9   = btn_s9;
    wire unused_s10  = btn_s10;

    // ============================================================
    // 按键边沿检测：按一下只产生一个时钟周期脉冲
    // ============================================================

    reg d_s0, d_s1, d_s2, d_s3, d_s4;
    reg d_s5, d_s6, d_s7, d_s8;

    always @(posedge gclk or negedge rst_n_real) begin
        if (!rst_n_real) begin
            d_s0 <= 1'b0;
            d_s1 <= 1'b0;
            d_s2 <= 1'b0;
            d_s3 <= 1'b0;
            d_s4 <= 1'b0;
            d_s5 <= 1'b0;
            d_s6 <= 1'b0;
            d_s7 <= 1'b0;
            d_s8 <= 1'b0;
        end
        else begin
            d_s0 <= btn_s0;
            d_s1 <= btn_s1;
            d_s2 <= btn_s2;
            d_s3 <= btn_s3;
            d_s4 <= btn_s4;
            d_s5 <= btn_s5;
            d_s6 <= btn_s6;
            d_s7 <= btn_s7;
            d_s8 <= btn_s8;
        end
    end

    wire p_s0 = btn_s0 & ~d_s0;
    wire p_s1 = btn_s1 & ~d_s1;
    wire p_s2 = btn_s2 & ~d_s2;
    wire p_s3 = btn_s3 & ~d_s3;
    wire p_s4 = btn_s4 & ~d_s4;

    wire p_s5 = btn_s5 & ~d_s5;
    wire p_s6 = btn_s6 & ~d_s6;
    wire p_s7 = btn_s7 & ~d_s7;
    wire p_s8 = btn_s8 & ~d_s8;

    // ============================================================
    // 当前选中的对象
    //
    // 000: R0
    // 001: R1
    // 010: R2
    // 011: R3
    // 100: PC
    // ============================================================

    reg [2:0] selected_reg;

    always @(posedge gclk or negedge rst_n_real) begin
        if (!rst_n_real) begin
            selected_reg <= 3'b000;
        end
        else begin
            if (p_s0)
                selected_reg <= 3'b000;   // R0
            else if (p_s1)
                selected_reg <= 3'b001;   // R1
            else if (p_s2)
                selected_reg <= 3'b010;   // R2
            else if (p_s3)
                selected_reg <= 3'b011;   // R3
            else if (p_s4)
                selected_reg <= 3'b100;   // PC
        end
    end

    // ============================================================
    // 左边两位显示哪个 R 寄存器
    //
    // 注意：
    // S0~S3 会改变左边显示对象；
    // S4 只选中 PC，不改变左边显示对象。
    // 所以写 PC 时，右边 PC 更新，左边 R 显示保持不变。
    // ============================================================

    reg [1:0] display_reg_sel;

    always @(posedge gclk or negedge rst_n_real) begin
        if (!rst_n_real) begin
            display_reg_sel <= 2'b00;
        end
        else begin
            if (p_s0)
                display_reg_sel <= 2'b00;   // 显示 R0
            else if (p_s1)
                display_reg_sel <= 2'b01;   // 显示 R1
            else if (p_s2)
                display_reg_sel <= 2'b10;   // 显示 R2
            else if (p_s3)
                display_reg_sel <= 2'b11;   // 显示 R3
        end
    end

    // ============================================================
    // 内部连线
    // ============================================================

    wire [7:0] F;
    wire [7:0] bus_to_ab;
    wire [7:0] A;
    wire [7:0] B;

    wire [7:0] disp_reg_data_from_reg_group;
    wire [7:0] pc_data;

    assign led = F;

    // ============================================================
    // 写寄存器组控制
    //
    // S5: Data -> 当前选中
    // S8: F    -> 当前选中
    // ============================================================

    wire write_data_cmd = p_s5;
    wire write_f_cmd    = p_s8;

    wire WrEn_real = write_data_cmd | write_f_cmd;

    // Sin = 0：写外部 Data
    // Sin = 1：写 ALU 结果 F
    wire Sin_real = write_f_cmd;

    wire WrPC_real = (selected_reg == 3'b100);
    wire [1:0] WrReg_real = selected_reg[1:0];

    // ============================================================
    // 读寄存器到暂存器 A/B
    //
    // S6: 当前选中 -> A
    // S7: 当前选中 -> B
    // ============================================================

    wire read_to_a_cmd = p_s6;
    wire read_to_b_cmd = p_s7;

    wire Wt_real  = read_to_a_cmd | read_to_b_cmd;
    wire Sel_real = read_to_b_cmd;      // 0 写 A，1 写 B

    wire Sout_real = (selected_reg == 3'b100); // 选中 PC 时输出 PC
    wire [1:0] RS_real = selected_reg[1:0];    // 选中 R0~R3 时输出对应 R

    // ============================================================
    // 模块例化
    // ============================================================

    reg_group u_reg_group (
        .clk(gclk),
        .rst_n(rst_n_real),

        .Data(Data),
        .F(F),
        .Sin(Sin_real),

        .WrEn(WrEn_real),
        .WrReg(WrReg_real),
        .WrPC(WrPC_real),

        .Sout(Sout_real),
        .RS(RS_real),

        .Disp_Reg_Sel(display_reg_sel),

        .Bus_out(bus_to_ab),
        .Disp_Reg_Data(disp_reg_data_from_reg_group),
        .PC_Data(pc_data)
    );

    temp_ab u_temp_ab (
        .clk(gclk),
        .rst_n(rst_n_real),

        .Wt(Wt_real),
        .Sel(Sel_real),
        .Data_in(bus_to_ab),

        .A(A),
        .B(B)
    );

    alu8 u_alu8 (
        .A(A),
        .B(B),
        .ALU_Sel(ALU_Sel),
        .F(F),
        .Cout(Cout)
    );

    seg_scan u_seg_scan (
        .clk(gclk),
        .rst_n(rst_n_real),

        .reg_data(disp_reg_data_from_reg_group),
        .pc_data(pc_data),

        .seg(seg),
        .sel(sel)
    );

endmodule