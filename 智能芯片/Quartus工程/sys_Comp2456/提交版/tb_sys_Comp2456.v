`timescale 1ns/1ps

// 系统级仿真：测试 M序列 -> 串并转换 -> 逐位比较器 的完整链路
// 不是只测Comp2456，而是基于工程中的伪随机数产生模块进行验证
module tb_sys_Comp2456;

reg        clock;
reg        reset;
wire [3:0] dataout;

integer error_count;
integer check_count;
reg [3:0] expected;
reg       first_valid_seen;

sys_Comp2456 dut (
    .clock   (clock),
    .reset   (reset),
    .dataout (dataout)
);

// 50MHz时钟，周期20ns
initial
begin
    clock = 1'b0;
    forever #10 clock = ~clock;
end

initial
begin
    error_count = 0;
    check_count = 0;
    first_valid_seen = 1'b0;

    // 低电平复位：先复位，再释放
    reset = 1'b0;
    #60;
    reset = 1'b1;

    // 运行足够长时间，检查多组伪随机数比较结果
    #3000;

    if(error_count == 0)
    begin
        $display("====================================");
        $display("ALL SYSTEM PRBS TESTS PASSED, checked %0d result(s).", check_count);
        $display("====================================");
    end
    else
    begin
        $display("====================================");
        $display("SYSTEM PRBS TEST FINISHED WITH %0d ERROR(S), checked %0d result(s).", error_count, check_count);
        $display("====================================");
    end

    $stop;
end

// 记录两路伪随机数据已经产生过有效值
always @(posedge clock)
begin
    if(!reset)
        first_valid_seen <= 1'b0;
    else if(dut.validA && dut.validB)
        first_valid_seen <= 1'b1;
end

// 当比较器进入DONE状态时，说明一轮逐位比较完成，此时检查dataout
always @(posedge clock)
begin
    if(reset)
    begin
        #1; // 避开非阻塞赋值的同一时刻竞争

        if(first_valid_seen && dut.u_comp.state == 6'b100000) // S_DONE
        begin
            if(dut.u_comp.A_reg >= dut.u_comp.B_reg)
                expected = dut.u_comp.A_reg;
            else
                expected = dut.u_comp.B_reg;

            check_count = check_count + 1;

            if(dataout !== expected)
            begin
                $display("ERROR %0d at time %0t: A=%b(%0d), B=%b(%0d), dataout=%b(%0d), expected=%b(%0d)",
                         check_count, $time,
                         dut.u_comp.A_reg, dut.u_comp.A_reg,
                         dut.u_comp.B_reg, dut.u_comp.B_reg,
                         dataout, dataout,
                         expected, expected);
                error_count = error_count + 1;
            end
            else
            begin
                $display("PASS  %0d at time %0t: A=%b(%0d), B=%b(%0d), dataout=%b(%0d)",
                         check_count, $time,
                         dut.u_comp.A_reg, dut.u_comp.A_reg,
                         dut.u_comp.B_reg, dut.u_comp.B_reg,
                         dataout, dataout);
            end
        end
    end
end

endmodule
