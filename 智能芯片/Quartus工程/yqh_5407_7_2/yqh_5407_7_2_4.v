module yqh_5407_7_2_4(
	input key_flag,
	input clk,
    input upd,
	input rst_n,
	output reg [3:0] Q,
	output reg [6:0] SEG
);

wire CO;

always@(posedge key_flag or negedge rst_n) begin
    if(!rst_n) begin  // 异步复位：最高优先级，复位时状态统一为1（或10，根据需求选）
        Q <= 4'd0;    // 建议复位值统一为1（与加计数初始状态一致，也可改为10，需明确需求）
    end else begin
        if(upd) begin  // upd=1：加计数（1→2→...→10→1）
            if(Q < 4'd9) begin
                Q <= Q + 1'b1;
            end else begin
                Q <= 4'd0;  // 计数到10，回到1
            end
        end else begin  // upd=0：减计数（1→10→9→...→2→1）
            if(Q > 4'd0) begin  // 修正：Q>1时减1，避免出现0
                Q <= Q - 1'b1;
            end else begin
                Q <= 4'd9;  // Q=1时，回到10
            end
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