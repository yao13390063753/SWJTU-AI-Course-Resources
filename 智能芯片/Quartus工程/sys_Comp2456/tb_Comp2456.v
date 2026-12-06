`timescale 1ns/1ps

// 单独测试Comp2456：不依赖M序列，直接给dataA/dataB输入固定值
module tb_Comp2456;

reg        clock;
reg        reset;
reg  [3:0] dataA;
reg  [3:0] dataB;
wire [3:0] dataout;
integer    error_count;

Comp2456 dut (
    .clock  (clock),
    .reset  (reset),
    .dataA  (dataA),
    .dataB  (dataB),
    .dataout(dataout)
);

// 50MHz时钟，周期20ns
initial
begin
    clock = 1'b0;
    forever #10 clock = ~clock;
end

// 检查任务：给一组A/B，等待状态机完成，再判断输出
// 逐位比较最慢需要多个时钟，所以这里等待12个时钟，保证一轮比较完成
task check_case;
    input [3:0] a;
    input [3:0] b;
    input [3:0] expected;
    begin
        @(negedge clock);
        dataA = a;
        dataB = b;

        repeat(12) @(posedge clock);

        if(dataout !== expected)
        begin
            $display("ERROR: A=%b(%0d), B=%b(%0d), dataout=%b(%0d), expected=%b(%0d)",
                     a, a, b, b, dataout, dataout, expected, expected);
            error_count = error_count + 1;
        end
        else
        begin
            $display("PASS : A=%b(%0d), B=%b(%0d), dataout=%b(%0d)",
                     a, a, b, b, dataout, dataout);
        end
    end
endtask

initial
begin
    error_count = 0;
    dataA = 4'd0;
    dataB = 4'd0;

    // 低电平复位：reset=0复位，reset=1运行
    reset = 1'b0;
    repeat(3) @(posedge clock);
    reset = 1'b1;
    repeat(2) @(posedge clock);

    // bit3直接分出大小：A大
    check_case(4'b1010, 4'b0111, 4'b1010);

    // bit3直接分出大小：B大
    check_case(4'b0011, 4'b1000, 4'b1000);

    // bit3相等，bit2分出大小
    check_case(4'b1100, 4'b1011, 4'b1100);

    // bit3、bit2相等，bit1分出大小
    check_case(4'b1001, 4'b1010, 4'b1010);

    // 前三位相等，bit0分出大小
    check_case(4'b0010, 4'b0011, 4'b0011);

    // 四位完全相等
    check_case(4'b1111, 4'b1111, 4'b1111);

    if(error_count == 0)
        $display("ALL TESTS PASSED.");
    else
        $display("TEST FINISHED WITH %0d ERROR(S).", error_count);

    $stop;
end

endmodule