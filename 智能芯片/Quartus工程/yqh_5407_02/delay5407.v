module delay5407(
	input clk,
	input rst_n,
	input [1:0] datain,
	output reg [1:0] sig5407 
);

reg [1:0] reg1,reg2,reg3;

always@(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		sig5407 <= 2'b00;
		reg1 <= 2'b00;
		reg2 <= 2'b00;
		reg3 <= 2'b00;
	end else begin
		reg1 <= datain;
		reg2 <= reg1;
		reg3 <= reg2;
		sig5407 <= reg3;
	end
end

endmodule  