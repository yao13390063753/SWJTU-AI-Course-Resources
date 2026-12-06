`timescale 1ns/1ps

module test_sys_Comp5407;

reg clock;
reg reset;

wire [3:0] dataout;
wire [3:0] dataA;
wire [3:0] dataB;

// 实例化顶层模块
sys_Comp5407 uut(
	.clock(clock),
	.reset(reset),
	.dataout(dataout)
);

// 把顶层内部信号引出来方便看
assign dataA = uut.dataA;
assign dataB = uut.dataB;

// 时钟：20ns周期
always begin
	#10;
	clock = ~clock;
end

initial begin
	clock = 1'b0;
	reset = 1'b0;

	#20;
	reset = 1'b1;

	#4000;
	$stop;
end

// 每到时钟上升沿打印一次
always @(posedge clock) begin
	$monitor("time=%0t | reset=%b | cnt=%d | pn_en=%b | dataA=%b | dataB=%b | regA=%b | regB=%b | state=%d | dataout=%b",
         $time, reset, uut.cnt, uut.pn_en, uut.dataA, uut.dataB, uut.u3.regA, uut.u3.regB, uut.u3.state, dataout);
end

endmodule