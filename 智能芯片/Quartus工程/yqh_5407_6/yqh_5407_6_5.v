module yqh_5407_6_5(SEL, DIG);
  input [1:0] SEL;
  output reg [7:0] DIG; // 改为8位宽
  always @(SEL) begin
    case(SEL) 
      2'b00: DIG <= 8'b00000001; // 第1个数码管亮，其余5位0
      2'b01: DIG <= 8'b00000010; // 第2个数码管亮
      2'b10: DIG <= 8'b00000100; // 第3个数码管亮
      default:DIG <= 8'b00000000; // 全灭
    endcase
  end
endmodule