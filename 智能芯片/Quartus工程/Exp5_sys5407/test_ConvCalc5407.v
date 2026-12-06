`timescale 1ns/100ps
module test_ConvCal5407;

reg clk;
reg rst_n;
reg datain_valid;
reg [7:0] datain;
wire wait_datain;
wire dataout_valid;
wire [15:0] dataout;

//实例化
ConvCalc5407 uut(
	.clk(clk),
	.rst_n(rst_n),
	.datain_valid(datain_valid),
	.datain(datain),
	.dataout_valid(dataout_valid),
	.dataout(dataout),
	.wait_datain(wait_datain)
);

always begin
	#10 clk = ~clk;
end

initial begin
	clk = 1'b0;
	rst_n = 1'b0;
	datain_valid = 1'b0;
	datain = 8'b0;
	#100;
	rst_n = 1'b1;

	//================ 第1行 ================
	wait(wait_datain == 1'b1);
	@(posedge clk);
	datain_valid <= 1'b1;
	datain <= 8'd1;  @(posedge clk);
	datain <= 8'd2;  @(posedge clk);
	datain <= 8'd3;  @(posedge clk);
	datain <= 8'd4;  @(posedge clk);
	datain <= 8'd5;  @(posedge clk);
	datain <= 8'd6;  @(posedge clk);
	datain_valid <= 1'b0;
	datain <= 8'd0;

	//================ 第2行 ================
	wait(wait_datain == 1'b1);
	@(posedge clk);
	datain_valid <= 1'b1;
	datain <= 8'd7;  @(posedge clk);
	datain <= 8'd8;  @(posedge clk);
	datain <= 8'd9;  @(posedge clk);
	datain <= 8'd10; @(posedge clk);
	datain <= 8'd11; @(posedge clk);
	datain <= 8'd12; @(posedge clk);
	datain_valid <= 1'b0;
	datain <= 8'd0;

	//================ 第3行 ================
	wait(wait_datain == 1'b1);
	@(posedge clk);
	datain_valid <= 1'b1;
	datain <= 8'd13; @(posedge clk);
	datain <= 8'd14; @(posedge clk);
	datain <= 8'd15; @(posedge clk);
	datain <= 8'd16; @(posedge clk);
	datain <= 8'd17; @(posedge clk);
	datain <= 8'd18; @(posedge clk);
	datain_valid <= 1'b0;
	datain <= 8'd0;

	//================ 第4行 ================
	wait(wait_datain == 1'b1);
	@(posedge clk);
	datain_valid <= 1'b1;
	datain <= 8'd19; @(posedge clk);
	datain <= 8'd20; @(posedge clk);
	datain <= 8'd21; @(posedge clk);
	datain <= 8'd22; @(posedge clk);
	datain <= 8'd23; @(posedge clk);
	datain <= 8'd24; @(posedge clk);
	datain_valid <= 1'b0;
	datain <= 8'd0;

	//================ 第5行 ================
	wait(wait_datain == 1'b1);
	@(posedge clk);
	datain_valid <= 1'b1;
	datain <= 8'd25; @(posedge clk);
	datain <= 8'd26; @(posedge clk);
	datain <= 8'd27; @(posedge clk);
	datain <= 8'd28; @(posedge clk);
	datain <= 8'd29; @(posedge clk);
	datain <= 8'd30; @(posedge clk);
	datain_valid <= 1'b0;
	datain <= 8'd0;

	//================ 第6行 ================
	wait(wait_datain == 1'b1);
	@(posedge clk);
	datain_valid <= 1'b1;
	datain <= 8'd31; @(posedge clk);
	datain <= 8'd32; @(posedge clk);
	datain <= 8'd33; @(posedge clk);
	datain <= 8'd34; @(posedge clk);
	datain <= 8'd35; @(posedge clk);
	datain <= 8'd36; @(posedge clk);
	datain_valid <= 1'b0;
	datain <= 8'd0;

	// 后面别再喂了，让模块自己往后跑
	#20000;
	$stop;
end

// 调试输出
initial begin
	$display("time rst wait din_v din dout_v dout state cnt_wr addr_wr cnt_rd addr_rd vert temp");
	$monitor("%0t %b %b %b %d %b %d %b %d %d %d %d %d %d",
		$time, rst_n, wait_datain, datain_valid, datain,
		dataout_valid, dataout,
		uut.state, uut.cnt_wrDatRAM, uut.addr_wrDatRAM,
		uut.cnt_rdDatRAM, uut.addr_rdDatRAM,
		uut.ConvCore_VertLoc, uut.addr_TempRAM
	);
end

always @(posedge clk) begin
	if(dataout_valid)
		$display(">>>> time=%0t dataout=%d", $time, dataout);
end

endmodule