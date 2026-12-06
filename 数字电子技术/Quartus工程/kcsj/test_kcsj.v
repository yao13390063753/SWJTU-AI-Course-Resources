`timescale 1ns/1ps

module test_kcsj;

reg clk;
reg clear;
reg start;
reg stop;

wire [1:0] CounterFlag;
wire ErrorFlag;
wire LED;
wire LED_InRuning;
wire BuzzerEn;
wire BuzzerErr;

// 使用仿真版本的 MainLogic_sim
MainLogic_sim dut (
    .clk_50M(clk),
    .clear(clear),
    .start(start),
    .stop(stop),
    .CounterFlag(CounterFlag),
    .ErrorFlag(ErrorFlag),
    .LED(LED),
    .LED_InRuning(LED_InRuning),
    .BuzzerEn(BuzzerEn),
    .BuzzerErr(BuzzerErr)
);

// 50MHz 时钟
initial begin
    clk = 0;
    forever #10 clk = ~clk;
end

task press_ms(output reg key, input integer ms);
    begin
        key = 1;
        #(ms*1000);   // 仿真加速：1ms → 1000ns
        key = 0;
        #1000;
    end
endtask

initial begin
    clear = 0; start = 0; stop = 0;
    #1000;

    $display("press CLEAR");
    press_ms(clear, 1);

    #2000;

    $display("press START");
    press_ms(start, 1);

    #2000;

    $display("press STOP");
    press_ms(stop, 1);

    #2000;

    $stop;
end

endmodule
