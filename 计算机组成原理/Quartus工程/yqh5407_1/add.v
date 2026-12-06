module add(
	input a,
	input b,
	input cin,
	output cout,
	output sum
);

assign cout = (a&b)|((a^b)&cin);
assign sum = a^b^cin;

endmodule
	