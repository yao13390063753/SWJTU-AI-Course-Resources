//按键同步
module yqh_5407_7_4_1(
	input clk,
//	input rst,
	input key_n,
	output key_sync //同步后按键
);

reg key_ff1,key_ff2;

always @(posedge clk) begin
//    if(!rst) begin
//        key_ff1 <= 1'b1;
//        key_ff2 <= 1'b1;
//    end else begin
        key_ff1 <= key_n;     // 第一次采样
        key_ff2 <= key_ff1;   // 第二次采样（同步完成）
//    end
end

assign key_sync = key_ff2;

endmodule