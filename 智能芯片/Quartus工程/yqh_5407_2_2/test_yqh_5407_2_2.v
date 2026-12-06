`timescale 1ns/1ps 
module test_yqh_5407_2_2();
reg A, B, SEL;  // 输入信号为reg类型，未初始化则默认是X
wire L;         // 输出信号


yqh_5407_2_2 UUT(
    .A(A),
    .B(B),
    .SEL(SEL),
    .L(L)
);

// 生成输入激励
initial begin
	forever begin
		A = 1'b0;B = 1'b0;SEL = 1'b0;
		#20;
		A = 1'b1; B = 1'b0; SEL = 1'b0;  
		#20;
		A = 1'b0; B = 1'b1; SEL = 1'b0;  
		#20;
		A = 1'b1; B = 1'b1; SEL = 1'b0;  
		#20;
		A = 1'b0; B = 1'b0; SEL = 1'b1;  
		#20;
		A = 1'b1; B = 1'b0; SEL = 1'b1; 
		#20;
		A = 1'b0; B = 1'b1; SEL = 1'b1; 
		#20;
		A = 1'b1; B = 1'b1; SEL = 1'b1;  
		#20;
	end
end
endmodule