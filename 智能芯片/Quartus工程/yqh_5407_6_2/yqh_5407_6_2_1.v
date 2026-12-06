//module yqh_5407_6_2_1( //分频器模块
//	input clk,
//	output reg [15:0] cnt,
//	output reg scan_en  //1kHz 扫描
//);
//
//initial begin
//    cnt     = 16'd0;
//    scan_en = 1'b0;
//end
//
//	
////1kHz:一个周期是1000000ns，1000000/20=50000
////reg [15:0] cnt;
//localparam N0 = 16'd50000;
//
//always@(posedge clk) begin
//	if(cnt == N0-1) begin
//		cnt <= 16'd0;
//		scan_en <= 1'b1;
//	end else begin
//		cnt <= cnt + 16'd1;
//		scan_en <= 1'b0;
//	end
//
//end
//
//endmodule

module yqh_5407_6_2_1(
	input clk,
	output reg [15:0] cnt,
	output reg clk_1KHz
);

initial begin
    cnt     = 16'd0;
    clk_1KHz = 1'b0;
end

localparam N0 = 16'd50000;
localparam TH0 = 16'd25000;

always@(posedge clk) begin
	if(cnt == N0-1) begin
		cnt <= 16'd0;
	end else begin
		cnt <= cnt + 16'd1;
	end
	if(cnt < TH0) begin
		clk_1KHz <= 1'b1;
	end else begin
		clk_1KHz <= 1'b0;
	end
		
end

endmodule