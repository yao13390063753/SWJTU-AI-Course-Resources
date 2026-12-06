//十进制可逆计数器
module yqh_5407_7_4_4(
	input key_pulse,
    input clk,
    input upd,     //1为加计数，0为减计数
 //   input rst,
    output reg CO,
    output reg [3:0] Q
);

always@(posedge clk) begin
//    if(!rst) begin
//        Q <= 4'b1;
//        CO <= 1'b0;
//    end else begin 
           if(key_pulse) begin
                if(upd) begin
                    if(Q == 4'd10) begin
                        Q <= 4'd1;
                        CO <= 1'b1;
                    end else begin
                        Q <= Q + 4'd1;
                        CO <= 1'b0;
                    end
               end else if(!upd) begin
                   if(Q == 4'd1) begin
                        Q <= 4'd10;
                        CO <= 1'b1;
                    end else begin
                        Q <= Q - 4'd1;
                        CO <= 1'b0;
                    end
               end
           end else begin
					CO <= 0;
					Q <= Q;
        end
//	end
 
end
//assign CO = (upd && Q == 4'd10)||(!upd && Q == 4'd1);//不推荐这么写

endmodule