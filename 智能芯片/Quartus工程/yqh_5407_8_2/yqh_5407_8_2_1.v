//边沿检测
module yqh_5407_8_2_1(
	input clk,
	input f0,
	output reg pedge
);

reg reg_t1,reg_t2; //定义中间信号寄存器
always@(posedge clk) begin
	reg_t1 <= f0;   //当前时刻f0
	reg_t2 <= reg_t1;  //上一时刻f0
	if(!reg_t2 && reg_t1) begin
		pedge <= 1'b1;
	end else begin
		pedge <= 1'b0;
	end
end

endmodule
	