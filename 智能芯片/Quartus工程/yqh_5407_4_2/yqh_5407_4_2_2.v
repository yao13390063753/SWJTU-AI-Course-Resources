//译码器模块
module yqh_5407_4_2_2 (
  //  input clk,
    input clr,
    input [3:0] Q,
    output reg [3:0] LED  
);
    always @(*) begin
        if(!clr) begin
            LED = 4'b0001; // 复位时LED熄灭
        end else begin
            case (Q)
                4'd1: LED = 4'b0001;
                4'd2: LED = 4'b0010;
                4'd3: LED = 4'b0011;
                4'd4: LED = 4'b0100;
                4'd5: LED = 4'b0101;
                4'd6: LED = 4'b0110;
                4'd7: LED = 4'b0111;
                4'd8: LED = 4'b1000;
                4'd9: LED = 4'b1001;
                4'd10: LED = 4'b1010;
                default: LED = 4'b0001; // 异常状态
            endcase
        end
      end

endmodule