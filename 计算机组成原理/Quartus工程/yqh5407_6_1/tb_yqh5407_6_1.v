`timescale 1ns/1ps

module tb_yqh5407_6_1;

    reg        gclk;
    reg        rst_n;

    reg  [7:0] Data;

    // 这些对应 S 按键，硬件是按下=0，松开=1
    reg        Sin;          // S2
    reg        WrEn;         // S3
    reg  [1:0] WrReg;        // WrReg[0]=S7, WrReg[1]=S8
    reg        WrPC;         // S4
    reg        Sout;         // K11，此版本基本不用
    reg  [1:0] RS;           // RS[0]=S5, RS[1]=S6
    reg        Wt;           // S0
    reg        Sel;          // S1
    reg  [2:0] ALU_Sel;      // K8 K9 K10
    reg  [1:0] Disp_Reg_Sel; // S9 S10，当前版本基本不用

    wire [7:0] seg;
    wire [2:0] sel;
    wire [7:0] led;
    wire       Cout;

    // ============================================================
    // DUT
    // ============================================================

    yqh5407_6_1 dut (
        .gclk(gclk),
        .rst_n(rst_n),

        .Data(Data),

        .Sin(Sin),
        .WrEn(WrEn),
        .WrReg(WrReg),
        .WrPC(WrPC),

        .Sout(Sout),
        .RS(RS),

        .Wt(Wt),
        .Sel(Sel),

        .ALU_Sel(ALU_Sel),
        .Disp_Reg_Sel(Disp_Reg_Sel),

        .seg(seg),
        .sel(sel),
        .led(led),
        .Cout(Cout)
    );

    // ============================================================
    // 时钟：10ns 一个周期
    // ============================================================

    initial begin
        gclk = 1'b0;
        forever #5 gclk = ~gclk;
    end

    // ============================================================
    // 打印当前内部状态
    //
    // 注意：
    // 下面 dut.u_reg_group.R0 这种是层次化引用。
    // 如果你的 reg_group 例化名不是 u_reg_group，
    // 就把名字改成你的实际例化名。
    // ============================================================

    task show_state;
        input [127:0] msg;
        begin
            #1;
            $display("------------------------------------------------------------");
            $display("%s", msg);
            $display("time = %0t ns", $time);

            $display("R0 = %02h, R1 = %02h, R2 = %02h, R3 = %02h, PC = %02h",
                     dut.u_reg_group.R0,
                     dut.u_reg_group.R1,
                     dut.u_reg_group.R2,
                     dut.u_reg_group.R3,
                     dut.u_reg_group.PC);

            $display("A  = %02h, B  = %02h, F/led = %02h, Cout = %b",
                     dut.A,
                     dut.B,
                     led,
                     Cout);

            $display("selected_reg = %b", dut.selected_reg);
            $display("seg = %b, sel = %b", seg, sel);
            $display("------------------------------------------------------------");
        end
    endtask

    // ============================================================
    // 所有 S 按键松开
    // S按键硬件逻辑：松开=1，按下=0
    // ============================================================

    task release_all_buttons;
        begin
            Wt            = 1'b1;    // S0
            Sel           = 1'b1;    // S1
            Sin           = 1'b1;    // S2
            WrEn          = 1'b1;    // S3
            WrPC          = 1'b1;    // S4
            RS            = 2'b11;   // S5/S6 都松开
            WrReg         = 2'b11;   // S7/S8 都松开
            Disp_Reg_Sel  = 2'b11;   // S9/S10 都松开
        end
    endtask

    // ============================================================
    // 按一下 S0~S8
    //
    // 这里用 press_sx 做“按下一个时钟周期再松开”
    // ============================================================

    task press_s0;
        begin
            @(negedge gclk);
            Wt = 1'b0;
            @(negedge gclk);
            Wt = 1'b1;
            @(negedge gclk);
        end
    endtask

    task press_s1;
        begin
            @(negedge gclk);
            Sel = 1'b0;
            @(negedge gclk);
            Sel = 1'b1;
            @(negedge gclk);
        end
    endtask

    task press_s2;
        begin
            @(negedge gclk);
            Sin = 1'b0;
            @(negedge gclk);
            Sin = 1'b1;
            @(negedge gclk);
        end
    endtask

    task press_s3;
        begin
            @(negedge gclk);
            WrEn = 1'b0;
            @(negedge gclk);
            WrEn = 1'b1;
            @(negedge gclk);
        end
    endtask

    task press_s4;
        begin
            @(negedge gclk);
            WrPC = 1'b0;
            @(negedge gclk);
            WrPC = 1'b1;
            @(negedge gclk);
        end
    endtask

    task press_s5;
        begin
            @(negedge gclk);
            RS[0] = 1'b0;
            @(negedge gclk);
            RS[0] = 1'b1;
            @(negedge gclk);
        end
    endtask

    task press_s6;
        begin
            @(negedge gclk);
            RS[1] = 1'b0;
            @(negedge gclk);
            RS[1] = 1'b1;
            @(negedge gclk);
        end
    endtask

    task press_s7;
        begin
            @(negedge gclk);
            WrReg[0] = 1'b0;
            @(negedge gclk);
            WrReg[0] = 1'b1;
            @(negedge gclk);
        end
    endtask

    task press_s8;
        begin
            @(negedge gclk);
            WrReg[1] = 1'b0;
            @(negedge gclk);
            WrReg[1] = 1'b1;
            @(negedge gclk);
        end
    endtask

    // ============================================================
    // 主测试流程
    // ============================================================

    initial begin
        $display("========================================");
        $display(" ALU + Register Group Functional Test");
        $display("========================================");

        // 初始状态
        release_all_buttons();

        Data = 8'h00;
        ALU_Sel = 3'b000;
        Sout = 1'b0;

        // 复位
        rst_n = 1'b0;
        repeat (3) @(negedge gclk);
        rst_n = 1'b1;
        repeat (2) @(negedge gclk);

        show_state("After reset");

        // ========================================================
        // 1. 写 R0 = 12H
        // 操作：按 S0 选 R0，按 S5 写 Data
        // ========================================================

        Data = 8'h12;
        press_s0();     // 选中 R0
        press_s5();     // Data -> R0
        show_state("Write Data 12H to R0");

        // ========================================================
        // 2. 写 R1 = 34H
        // 操作：按 S1 选 R1，按 S5 写 Data
        // ========================================================

        Data = 8'h34;
        press_s1();     // 选中 R1
        press_s5();     // Data -> R1
        show_state("Write Data 34H to R1");

        // ========================================================
        // 3. 写 PC = 56H
        // 操作：按 S4 选 PC，按 S5 写 Data
        // ========================================================

        Data = 8'h56;
        press_s4();     // 选中 PC
        press_s5();     // Data -> PC
        show_state("Write Data 56H to PC");

        // ========================================================
        // 4. R0 -> A
        // 操作：按 S0 选 R0，按 S6 读入 A
        // ========================================================

        press_s0();     // 选中 R0
        press_s6();     // R0 -> A
        show_state("Load R0 to A");

        // ========================================================
        // 5. R1 -> B
        // 操作：按 S1 选 R1，按 S7 读入 B
        // ========================================================

        press_s1();     // 选中 R1
        press_s7();     // R1 -> B
        show_state("Load R1 to B");

        // ========================================================
        // 6. ALU 加法
        // ALU_Sel = 000
        // 期望 F = 12H + 34H = 46H
        // ========================================================

        ALU_Sel = 3'b000;
        repeat (2) @(negedge gclk);
        show_state("ALU add: A + B, expect F = 46H");

        if (led == 8'h46)
            $display("PASS: ALU add result is 46H.");
        else
            $display("ERROR: ALU add result should be 46H, but led/F = %02h.", led);

        // ========================================================
        // 7. F -> R3
        // 操作：按 S3 选 R3，按 S8 写 F
        // ========================================================

        press_s3();     // 选中 R3
        press_s8();     // F -> R3
        show_state("Write F 46H to R3");

        if (dut.u_reg_group.R3 == 8'h46)
            $display("PASS: R3 write back is correct.");
        else
            $display("ERROR: R3 should be 46H, but R3 = %02h.", dut.u_reg_group.R3);

        // ========================================================
        // 8. PC -> A，R1 -> B，验证 PC 参与运算
        // F = 56H + 34H = 8AH
        // ========================================================

        press_s4();     // 选中 PC
        press_s6();     // PC -> A
        show_state("Load PC to A");

        press_s1();     // 选中 R1
        press_s7();     // R1 -> B
        show_state("Load R1 to B again");

        ALU_Sel = 3'b000;
        repeat (2) @(negedge gclk);
        show_state("ALU add: PC + R1, expect F = 8AH");

        if (led == 8'h8A)
            $display("PASS: PC + R1 result is 8AH.");
        else
            $display("ERROR: PC + R1 should be 8AH, but led/F = %02h.", led);

        // 写 F -> R2
        press_s2();     // 选中 R2
        press_s8();     // F -> R2
        show_state("Write F 8AH to R2");

        if (dut.u_reg_group.R2 == 8'h8A)
            $display("PASS: R2 write back is correct.");
        else
            $display("ERROR: R2 should be 8AH, but R2 = %02h.", dut.u_reg_group.R2);

        // ========================================================
        // 9. 顺手测一下几个 ALU 功能
        // 当前 A=56H, B=34H
        // ========================================================

        ALU_Sel = 3'b001;
        repeat (2) @(negedge gclk);
        show_state("ALU sub: A - B, expect 22H");

        ALU_Sel = 3'b010;
        repeat (2) @(negedge gclk);
        show_state("ALU and: A & B, expect 14H");

        ALU_Sel = 3'b011;
        repeat (2) @(negedge gclk);
        show_state("ALU or: A | B, expect 76H");

        ALU_Sel = 3'b100;
        repeat (2) @(negedge gclk);
        show_state("ALU xor: A ^ B, expect 62H");

        ALU_Sel = 3'b101;
        repeat (2) @(negedge gclk);
        show_state("ALU not: ~A, expect A9H");

        ALU_Sel = 3'b110;
        repeat (2) @(negedge gclk);
        show_state("ALU shift left: A << 1, expect ACH");

        ALU_Sel = 3'b111;
        repeat (2) @(negedge gclk);
        show_state("ALU shift right: A >> 1, expect 2BH");

        $display("========================================");
        $display(" Simulation finished.");
        $display("========================================");

        #50;
        $stop;
    end

endmodule