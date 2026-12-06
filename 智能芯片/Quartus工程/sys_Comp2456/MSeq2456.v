// 4位M序列发生器
// 作用：每个时钟产生1位伪随机串行数据 m_bit
// 复位方式：低电平复位，reset=0复位，reset=1工作
module MSeq2456 #(
    parameter SEED = 4'b0001       // 初值不能为4'b0000
)(
    input  wire clock,
    input  wire reset,
    output wire m_bit
);

    reg [3:0] DatReg;

    always @(posedge clock or negedge reset)
    begin
        if(!reset)
        begin
            DatReg <= SEED;
        end
        else
        begin
            DatReg[3] <= DatReg[2];
            DatReg[2] <= DatReg[1];
            DatReg[1] <= DatReg[0];
            DatReg[0] <= DatReg[3] ^ DatReg[0];
        end
    end

    // 每拍输出当前最高位，作为串行伪随机位
    assign m_bit = DatReg[3];

endmodule
