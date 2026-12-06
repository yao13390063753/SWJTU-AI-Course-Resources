`timescale 1ns/1ps

module tb_yqh5407_8;

    reg         gclk;
    reg         rst_n;
    reg         key_step_n;
    reg         key_load_n;
    reg  [11:0] k;

    wire [7:0] seg;
    wire [2:0] sel;

    yqh5407_8 uut (
        .gclk       (gclk),
        .rst_n      (rst_n),
        .key_step_n (key_step_n),
        .key_load_n (key_load_n),
        .k          (k),
        .seg        (seg),
        .sel        (sel)
    );

    initial begin
        gclk = 1'b0;
        forever #5 gclk = ~gclk;
    end

    task set_data;
        input [7:0] data;
        begin
            k[0] = data[7];
            k[1] = data[6];
            k[2] = data[5];
            k[3] = data[4];
            k[4] = data[3];
            k[5] = data[2];
            k[6] = data[1];
            k[7] = data[0];
        end
    endtask

    task set_write_reg;
        input [1:0] reg_sel;
        begin
            k[8] = reg_sel[1];
            k[9] = reg_sel[0];
        end
    endtask

    task press_load;
        begin
            key_load_n = 1'b0;
            repeat (8) @(posedge gclk);
            key_load_n = 1'b1;
            repeat (8) @(posedge gclk);
        end
    endtask

    task press_step;
        begin
            key_step_n = 1'b0;
            repeat (8) @(posedge gclk);
            key_step_n = 1'b1;
            repeat (8) @(posedge gclk);
        end
    endtask

    task show_state;
        input [160*8:1] msg;
        begin
            $display("--------------------------------------------------");
            $display("%s", msg);
            $display("time = %0t", $time);
            $display("PC=%h IR=%h OP=%h", uut.pc, uut.ir, uut.op);
            $display("R1=%h R2=%h R3=%h R4=%h",
                     uut.u_reg_file_4.R1,
                     uut.u_reg_file_4.R2,
                     uut.u_reg_file_4.R3,
                     uut.u_reg_file_4.R4);
            $display("K10 show_mode=%b", k[10]);
            $display("h0~h7 = %h %h %h %h %h %h %h %h",
                     uut.h0, uut.h1, uut.h2, uut.h3,
                     uut.h4, uut.h5, uut.h6, uut.h7);
            $display("seg=%b sel=%b", seg, sel);
        end
    endtask

    initial begin
        rst_n      = 1'b0;
        key_step_n = 1'b1;
        key_load_n = 1'b1;
        k          = 12'b0;

        repeat (20) @(posedge gclk);
        rst_n = 1'b1;
        repeat (20) @(posedge gclk);

        // K10=0，寄存器显示
        k[10] = 1'b0;
        show_state("After reset, register display mode");

        // 写 R2 = 0F
        set_write_reg(2'b01);
        set_data(8'h0F);
        press_load();
        show_state("After load R2 = 0F");

        // 写 R3 = F0
        set_write_reg(2'b10);
        set_data(8'hF0);
        press_load();
        show_state("After load R3 = F0");

        // 寄存器显示：R1 R2 R3 R4 = 00 0F F0 00
        k[10] = 1'b0;
        repeat (100) @(posedge gclk);
        show_state("K10=0, registers should be 00 0F F0 00");

        // 地址/指令显示：PC=00, IR=7600
        k[10] = 1'b1;
        repeat (100) @(posedge gclk);
        show_state("K10=1, PC+IR should be 00 7600");

        // 执行第1条：R1 = R2 XOR R3 = FF
        press_step();

        k[10] = 1'b0;
        repeat (100) @(posedge gclk);
        show_state("After step1, registers should be FF 0F F0 00");

        k[10] = 1'b1;
        repeat (100) @(posedge gclk);
        show_state("After step1, PC+IR should be 01 8300");

        // 执行第2条：R4 = R1 >> 1 = 7F
        press_step();

        k[10] = 1'b0;
        repeat (100) @(posedge gclk);
        show_state("After step2, registers should be FF 0F F0 7F");

        k[10] = 1'b1;
        repeat (100) @(posedge gclk);
        show_state("After step2, PC+IR should be 02 7340");

        // 执行第3条：R2 = R1 XOR R4 = 80
        press_step();

        k[10] = 1'b0;
        repeat (100) @(posedge gclk);
        show_state("After step3, registers should be FF 80 F0 7F");

        k[10] = 1'b1;
        repeat (100) @(posedge gclk);
        show_state("After step3, PC+IR should be 03 0000");

        // 多跑一会儿，看 seg/sel 扫描
        repeat (300000) @(posedge gclk);

        $stop;
    end

endmodule