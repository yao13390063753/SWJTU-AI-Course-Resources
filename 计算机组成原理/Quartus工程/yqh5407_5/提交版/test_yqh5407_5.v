`timescale 1ns/1ps

module test_yqh5407_5;

    reg clk;
    reg rst_n;

    reg [7:0] data_in;

    reg RA1;
    reg RA0;
    reg Wt;
    reg Rd;

    reg [1:0] M;

    wire [7:0] reg_out;
    wire [7:0] pc_out;

    wire [7:0] seg_reg_low;
    wire [7:0] seg_reg_high;
    wire [7:0] seg_pc_low;
    wire [7:0] seg_pc_high;

    yqh5407_5 uut(
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .RA1(RA1),
        .RA0(RA0),
        .Wt(Wt),
        .Rd(Rd),
        .M(M),
        .reg_out(reg_out),
        .pc_out(pc_out),
        .seg_reg_low(seg_reg_low),
        .seg_reg_high(seg_reg_high),
        .seg_pc_low(seg_pc_low),
        .seg_pc_high(seg_pc_high)
    );

    always #10 clk = ~clk;

    task write_reg;
        input [1:0] addr;
        input [7:0] value;
        begin
            {RA1, RA0} = addr;
            data_in = value;
            Wt = 1'b0;
            Rd = 1'b1;
            #20;

            Wt = 1'b1;
            Rd = 1'b1;
            #20;
        end
    endtask

    task read_reg;
        input [1:0] addr;
        begin
            {RA1, RA0} = addr;
            Wt = 1'b1;
            Rd = 1'b0;
            #20;

            Wt = 1'b1;
            Rd = 1'b1;
            #20;
        end
    endtask

    task pc_load;
        input [7:0] value;
        begin
            data_in = value;
            M = 2'b01;
            #20;
            M = 2'b00;
            #20;
        end
    endtask

    task pc_inc;
        begin
            M = 2'b10;
            #20;
            M = 2'b00;
            #20;
        end
    endtask

    task pc_dec;
        begin
            M = 2'b11;
            #20;
            M = 2'b00;
            #20;
        end
    endtask

    initial begin
        clk = 1'b0;
        rst_n = 1'b1;

        data_in = 8'd0;
        RA1 = 1'b0;
        RA0 = 1'b0;
        Wt = 1'b1;
        Rd = 1'b1;
        M = 2'b00;

        #15;
        rst_n = 1'b0;
        #40;
        rst_n = 1'b1;
        #20;

        write_reg(2'b00, 8'h12);
        write_reg(2'b01, 8'h34);
        write_reg(2'b10, 8'h56);
        write_reg(2'b11, 8'h78);

        read_reg(2'b00);
        read_reg(2'b01);
        read_reg(2'b10);
        read_reg(2'b11);

        pc_load(8'h20);
        pc_inc;
        pc_inc;
        pc_dec;

        rst_n = 1'b0;
        #40;
        rst_n = 1'b1;
        #40;

        $stop;
    end

endmodule