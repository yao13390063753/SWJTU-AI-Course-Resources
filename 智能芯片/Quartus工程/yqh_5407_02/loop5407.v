module loop5407(
	input clk,    //时钟信号
	input rst_n,  //高有效复位
	input [63:0] a,  //16个4位数据拼接
	output reg [3:0] res
);

reg [3:0] i;

always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		i <= 4'd0;
		res <= 4'd0;
	end else if(i <= 4'd12) begin
		case(i) 
			4'b0000:res <= a[3:0];  
			4'b0100:res <= a[19:16];
			4'b1000:res <= a[35:32]; 
			4'b1100:res <= a[51:48];
			default:res <= 4'd0;
		endcase
		i <= i + 4'd4;   
	end

end

endmodule

