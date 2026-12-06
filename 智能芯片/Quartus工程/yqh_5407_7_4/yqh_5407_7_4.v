//顶层
module yqh_5407_7_4(
	input clk,
//	input rst,
	input key_n,
	input upd,
	output [1:0] key_state,
	output [3:0] Q,
	output CO
);

wire key_sync;
wire [1:0]state;
wire key_pulse;
wire cnt_done;

//实例化
yqh_5407_7_4_1 yqh1(
	.clk(clk),
//	.rst(rst),
	.key_n(key_n),
	.key_sync(key_sync)
);

yqh_5407_7_4_2 yqh2(
	.clk(clk),
//	.rst(rst),
	.key_sync(key_sync),
	.cnt_done(cnt_done),
	.state(state),
	//.key_state(key_state),
	.key_pulse(key_pulse)
);

yqh_5407_7_4_3 yqh3(
	.clk(clk),
//	.rst(rst),
	.state(state),
	.cnt_done(cnt_done)
);

yqh_5407_7_4_4 yqh4(
	.key_pulse(key_pulse),
	.clk(clk),
	.upd(upd),
//	.rst(rst),
	.CO(CO),
	.Q(Q)
);

endmodule