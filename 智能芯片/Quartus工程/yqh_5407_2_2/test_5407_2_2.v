`timescale 1ns/1ps  // 时间单位：1ns，精度：1ps
module test_yqh_5407_2_2();
reg A, B, SEL;  // 输入激励信号（reg类型）
wire L;         // 输出观测信号（wire类型）

// 例化被测试的2选1多路选择器
yqh_5407_2_1 UUT(
    .A(A),
    .B(B),
    .SEL(SEL),
    .L(L)
);

// 生成循环激励：8组输入反复执行，不手动停止则一直循环
initial begin
    forever begin  // forever循环：内部代码会无限重复执行
        // 第1组：0~20ns
        A = 1'b0; B = 1'b0; SEL = 1'b0;
        #20;
        
        // 第2组：20~40ns
        A = 1'b1; B = 1'b0; SEL = 1'b0;
        #20;
        
        // 第3组：40~60ns
        A = 1'b0; B = 1'b1; SEL = 1'b0;
        #20;
        
        // 第4组：60~80ns
        A = 1'b1; B = 1'b1; SEL = 1'b0;
        #20;
        
        // 第5组：80~100ns（SEL=1，切换选B）
        A = 1'b0; B = 1'b0; SEL = 1'b1;
        #20;
        
        // 第6组：100~120ns
        A = 1'b1; B = 1'b0; SEL = 1'b1;
        #20;
        
        // 第7组：120~140ns
        A = 1'b0; B = 1'b1; SEL = 1'b1;
        #20;
        
        // 第8组：140~160ns
        A = 1'b1; B = 1'b1; SEL = 1'b1;
        #20;  // 最后一组结束后，自动回到forever开始，重复循环
    end
    // 注意：forever循环会无限执行，$finish在此处无效（不会被执行）
end

endmodule