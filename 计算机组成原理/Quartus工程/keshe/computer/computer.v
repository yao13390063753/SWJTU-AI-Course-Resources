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
// CREATED		"Wed Jun 10 20:51:08 2026"

module computer(
	reset,
	clock,
	overflow,
	write_read,
	M_address,
	M_data_out,
	M_q
);


input wire	reset;
input wire	clock;
output wire	overflow;
output wire	write_read;
output wire	[11:0] M_address;
output wire	[7:0] M_data_out;
output wire	[7:0] M_q;

wire	[7:0] SYNTHESIZED_WIRE_0;
wire	SYNTHESIZED_WIRE_1;
wire	[5:0] SYNTHESIZED_WIRE_2;
wire	[7:0] SYNTHESIZED_WIRE_3;
wire	[11:0] SYNTHESIZED_WIRE_4;

assign	write_read = SYNTHESIZED_WIRE_1;
assign	M_address = SYNTHESIZED_WIRE_4;
assign	M_data_out = SYNTHESIZED_WIRE_3;
assign	M_q = SYNTHESIZED_WIRE_0;




cpu	b2v_inst(
	.reset(reset),
	.clock(clock),
	.M_data_in(SYNTHESIZED_WIRE_0),
	.write_read(SYNTHESIZED_WIRE_1),
	.overflow(overflow),
	.M_address(SYNTHESIZED_WIRE_4),
	.M_data_out(SYNTHESIZED_WIRE_3));


mem	b2v_inst1(
	.wren(SYNTHESIZED_WIRE_1),
	.clock(clock),
	.address(SYNTHESIZED_WIRE_2),
	.data(SYNTHESIZED_WIRE_3),
	.q(SYNTHESIZED_WIRE_0));


addr_cut	b2v_inst2(
	.addr12(SYNTHESIZED_WIRE_4),
	.addr6(SYNTHESIZED_WIRE_2));


endmodule
