// Copyright (C) 2018  Intel Corporation. All rights reserved.
// Your use of Intel Corporation's design tools, logic functions 
// and other software and tools, and its AMPP partner logic 
// functions, and any output files from any of the foregoing 
// (including device programming or simulation files), and any 
// associated documentation or information are expressly subject 
// to the terms and conditions of the Intel Program License 
// Subscription Agreement, the Intel Quartus Prime License Agreement,
// the Intel FPGA IP License Agreement, or other applicable license
// agreement, including, without limitation, that your use is for
// the sole purpose of programming logic devices manufactured by
// Intel and sold by Intel or its authorized distributors.  Please
// refer to the applicable agreement for further details.

// PROGRAM		"Quartus Prime"
// VERSION		"Version 18.1.0 Build 625 09/12/2018 SJ Lite Edition"
// CREATED		"Mon Apr 13 20:52:34 2026"

module yqh5407_1(
	a1,
	a2,
	a3,
	a4,
	b1,
	b2,
	b3,
	b4,
	cin_1,
	cout_4,
	sum_4,
	sum_1,
	sum_2,
	sum_3
);


input wire	a1;
input wire	a2;
input wire	a3;
input wire	a4;
input wire	b1;
input wire	b2;
input wire	b3;
input wire	b4;
input wire	cin_1;
output wire	cout_4;
output wire	sum_4;
output wire	sum_1;
output wire	sum_2;
output wire	sum_3;

wire	SYNTHESIZED_WIRE_0;
wire	SYNTHESIZED_WIRE_1;
wire	SYNTHESIZED_WIRE_2;





add	b2v_inst(
	.a(a4),
	.b(b4),
	.cin(SYNTHESIZED_WIRE_0),
	.cout(cout_4),
	.sum(sum_4));


add	b2v_inst1(
	.a(a3),
	.b(b3),
	.cin(SYNTHESIZED_WIRE_1),
	.cout(SYNTHESIZED_WIRE_0),
	.sum(sum_3));


add	b2v_inst2(
	.a(a2),
	.b(b2),
	.cin(SYNTHESIZED_WIRE_2),
	.cout(SYNTHESIZED_WIRE_1),
	.sum(sum_2));


add	b2v_inst3(
	.a(a1),
	.b(b1),
	.cin(cin_1),
	.cout(SYNTHESIZED_WIRE_2),
	.sum(sum_1));


endmodule
