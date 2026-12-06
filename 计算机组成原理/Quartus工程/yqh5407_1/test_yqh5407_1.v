`timescale 1ns/100ps

module test_yqh5407_1();


reg a1,a2,a3,a4,b1,b2,b3,b4,cin_1;
wire sum_1,sum_2,sum_3,sum_4,cout_4;

yqh5407_1 uut(
	.a1(a1),
	.a2(a2),
	.a3(a3),
	.a4(a4),
	.b1(b1),
	.b2(b2),
	.b3(b3),
	.b4(b4),
	.cin_1(cin_1),
	.sum_1(sum_1),
	.sum_2(sum_2),
	.sum_3(sum_3),
	.sum_4(sum_4),
	.cout_4(cout_4)
);

initial begin
a1 = 1;a2 = 1;a3 = 0;a4 = 1;
b1 = 1;b2 = 1;b3 = 1;b4 = 0;
cin_1=0;
#1000;
end

endmodule