module yqh_5407_7_5_4(
	input key_flag,
	input clk,
	input rst_n,
	output reg [3:0] Q,
	output reg [6:0] SEG
);
 
wire CO;
 
always@(posedge key_flag or negedge rst_n) begin
    if(!rst_n) begin
        Q <= 4'd0;  // 复位时计数器归零
    end else begin
        if(Q < 4'd9) begin  // 0~9循环：计数到9之前，每按一次加1
            Q <= Q + 1'b1;
        end else begin      // 计数到9后，归零循环
            Q <= 4'd0;
        end
    end
end
//进位信号（Q=9时，CO=1，提示计满一轮）
assign CO = (rst_n && Q == 4'd9);
 
always@(Q) begin
    case(Q)
        4'd0: SEG <= 7'b1111110;  // 0
        4'd1: SEG <= 7'b0110000;  // 1
        4'd2: SEG <= 7'b1101101;  // 2
        4'd3: SEG <= 7'b1111001;  // 3
        4'd4: SEG <= 7'b0110011;  // 4
        4'd5: SEG <= 7'b1011011;  // 5
        4'd6: SEG <= 7'b1011111;  // 6
        4'd7: SEG <= 7'b1110000;  // 7
        4'd8: SEG <= 7'b1111111;  // 8
        4'd9: SEG <= 7'b1111011;  // 9
        default: SEG <= 7'bx; // 异常状态
    endcase
end
endmodule