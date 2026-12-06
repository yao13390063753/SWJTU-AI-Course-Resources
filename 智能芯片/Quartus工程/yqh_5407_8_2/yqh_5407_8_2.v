//顶层
module yqh_5407_8_2(
	input clk,
	input f0,
	output pedge,
	output f1
);

//实例化
yqh_5407_8_2_1 yqh1(
	.clk(clk),
	.pedge(pedge),
	.f0(f0)
);

yqh_5407_8_2_2 yqh2(
	.clk(clk),
	.pedge(pedge),
	.f1(f1)
);

endmodule