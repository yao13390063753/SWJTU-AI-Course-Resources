module bcd_Decoder(
    input [3:0]Din,
	 output reg [7:0]Dout
);
  always@(*)
  begin
     case (Din)
            4'd0: Dout = 8'b11111100; // 0
            4'd1: Dout = 8'b01100000; // 1
            4'd2: Dout = 8'b11011010; // 2
            4'd3: Dout = 8'b11110010; // 3
            4'd4: Dout = 8'b01100110; // 4
            4'd5: Dout = 8'b10110110; // 5
            4'd6: Dout = 8'b10111110; // 6
            4'd7: Dout = 8'b11100000; // 7
            4'd8: Dout = 8'b11111110; // 8
            4'd9: Dout = 8'b11110110; // 9
            default: Dout = 8'b00000000;
     endcase
  end
 endmodule