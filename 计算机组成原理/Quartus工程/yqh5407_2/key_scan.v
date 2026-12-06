//键盘扫描模块
module key_scan(
	input scan_clk,
	input rst_n,
	input [3:0] col,  //列输入
	output reg [3:0] row,   //行输出
	output reg [3:0] key_value,   //按键值
	output reg key_valid   //按键有效标志
);

reg [1:0] current_state,next_state;
parameter S0 = 2'd0;
parameter S1 = 2'd1;
parameter S2 = 2'd2;
parameter S3 = 2'd3;

always@(posedge scan_clk or negedge rst_n) begin
	if(!rst_n) begin
		current_state <= S0;
	end else begin
		current_state <= next_state;
	end
end

always@(*) begin
    next_state = current_state;
    row       = 4'b1111;
    key_valid = 1'b0;
    key_value = 4'h0;

	case(current_state) 
		S0:begin
			row = 4'b1110;   //扫描第一行
			if(col != 4'b1111) begin
				key_valid = 1'b1;
				case(col) 
					4'b1110:key_value = 4'h1;
					4'b1101:key_value = 4'h2;
					4'b1011:key_value = 4'h3;
					4'b0111:key_value = 4'hA;
					default:key_value = 4'h0;
				endcase
			end
			next_state = S1;
		end
		S1:begin
			row = 4'b1101;  //扫描第二行
			if(col != 4'b1111) begin
				key_valid = 1'b1;
				case(col) 
					4'b1110:key_value = 4'h4;
					4'b1101:key_value = 4'h5;
					4'b1011:key_value = 4'h6;
					4'b0111:key_value = 4'hB;
					default:key_value = 4'h0;
				endcase
			end
			next_state = S2;
		end
		S2:begin
			row = 4'b1011;   //扫描第三行
			if(col != 4'b1111) begin
				key_valid = 1'b1;
				case(col) 
					4'b1110:key_value = 4'h7;
					4'b1101:key_value = 4'h8;
					4'b1011:key_value = 4'h9;
					4'b0111:key_value = 4'hC;
					default:key_value = 4'h0;
				endcase
			end
			next_state = S3;
		end
		S3:begin 
			row = 4'b0111;    //扫描第四行
			if(col != 4'b1111) begin
				key_valid = 1'b1;
				case(col) 
					4'b1110:key_value = 4'hE; //*
					4'b1101:key_value = 4'h0;
					4'b1011:key_value = 4'hF;//#
					4'b0111:key_value = 4'hD;
					default:key_value = 4'h0;
				endcase
			end
			next_state = S0;
		end
		
		default:begin
			row = 4'b1110;
			key_value = 4'h0;
			key_valid = 1'b0;
			next_state = S0;
		end
	endcase
end


endmodule