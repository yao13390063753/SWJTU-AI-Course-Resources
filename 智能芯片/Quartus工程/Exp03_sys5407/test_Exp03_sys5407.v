`timescale 1ns/100ps

module test_Exp03_sys5407;

reg clk;
reg rst_n;

wire datavalid;
wire [7:0] data;

// 实例化整个系统顶层
Exp03_sys5407 uut(
    .clk(clk),
    .rst_n(rst_n),
    .datavalid(datavalid),
    .data(data)
);

// 时钟：20ns周期
always begin
    clk = ~clk;
    #10;
end

// 激励
initial begin
    clk = 1'b0;
    rst_n = 1'b0;

    // 先复位
    #50;
    rst_n = 1'b1;

    // 跑足够长时间，观察多轮产生/接收
    #1000;

    $stop;
end

// 监视关键系统信号
initial begin
    $display("time\tclk\trst_n\twaitdata\tdatagen_en\tdataout_valid\tdataout\tdatavalid\tdata");
    $monitor("%0t\t%b\t%b\t%b\t%b\t%b\t\t%h\t%b\t\t%h",
             $time,
             clk,
             rst_n,
             uut.waitdata,
             uut.datagen_en,
             uut.dataout_valid,
             uut.dataout,
             datavalid,
             data);
end

endmodule