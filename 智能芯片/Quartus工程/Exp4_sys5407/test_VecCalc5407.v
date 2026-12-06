`timescale 1ns/100ps

module test_VecCalc5407;

    reg         clk;
    reg         rst_n;
    reg         datain_valid;
    reg [7:0]   datain;

    wire        wait_datain;
    wire        dataout_valid;
    wire [15:0] dataout;

    // 例化被测模块
    VecCalc5407 uut (
        .clk(clk),
        .rst_n(rst_n),
        .datain_valid(datain_valid),
        .datain(datain),
        .wait_datain(wait_datain),
        .dataout_valid(dataout_valid),
        .dataout(dataout)
    );

    // 时钟：20ns周期
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    // 主测试流程
    initial begin
        rst_n = 0;
        datain_valid = 0;
        datain = 8'd0;

        // 复位一段时间
        #50;
        rst_n = 1;

        // 等待模块进入 READY，允许输入
        wait(wait_datain == 1'b1);
        @(posedge clk);

        // 连续输入 6 个数据：4,1,4,3,5,3

        datain_valid <= 1'b1; datain <= 8'd36; @(posedge clk);
        datain_valid <= 1'b1; datain <= 8'd129; @(posedge clk);
        datain_valid <= 1'b1; datain <= 8'd9; @(posedge clk);
        datain_valid <= 1'b1; datain <= 8'd99; @(posedge clk);
        datain_valid <= 1'b1; datain <= 8'd13; @(posedge clk);
        datain_valid <= 1'b1; datain <= 8'd141; @(posedge clk);

        // 输入结束
        datain_valid <= 1'b0;
        datain <= 8'd0;

        // 再等一会看输出
        #2000;
        $stop;
    end

    // 监视信号
    initial begin
        $monitor("time=%0t | rst_n=%b | wait_datain=%b | datain_valid=%b | datain=%d | dataout_valid=%b | dataout=%d",
                  $time, rst_n, wait_datain, datain_valid, datain, dataout_valid, dataout);
    end

endmodule