`timescale 1ns / 1ps

module VecCalc4407_Tb;

reg clk;
reg rst_n;
reg datain_valid;
reg [7:0] datain;

wire wait_datain;
wire dataout_valid;
wire [15:0] dataout;

VecCalc5407 u_VecCalc4407 (
    .clk(clk),
    .rst_n(rst_n),
    .datain_valid(datain_valid),
    .datain(datain),
    .wait_datain(wait_datain),
    .dataout_valid(dataout_valid),
    .dataout(dataout)
);

// 10ns 时钟
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

// 复位 + 正确时序输入 01 02 05 0B 16 2C
initial begin
    rst_n = 0;
    datain_valid = 0;
    datain = 8'd0;
    #100;
    
    rst_n = 1;
    #20;
    
    wait(wait_datain);
    #10;
datain_valid = 1;
    // ========== 正确时序：数据先给，valid 再拉高 ==========
    datain = 8'h01;
    
    #10;
    
    datain = 8'h02;
    #10;
    
    datain = 8'h05;
    #10;
    
    datain = 8'h0b;
    #10;
    
    datain = 8'h16;
    #10;
    
    datain = 8'h2c;
    #10;
    // ======================================================
    
    datain_valid = 0;
    datain = 8'h00;
    
    #2000;
    $stop;
end

// 打印输出
always @(posedge clk) begin
    if(dataout_valid)
        $display("有效输出：%04h", dataout);
end

endmodule