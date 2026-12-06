//七段译码器
module seg7_decoder(
	input [3:0] data,
	output reg [7:0] seg
);

always@(*) begin
	case(data)
        4'h0: seg = 8'hC0;
        4'h1: seg = 8'hF9;
        4'h2: seg = 8'hA4;
        4'h3: seg = 8'hB0;
        4'h4: seg = 8'h99;
        4'h5: seg = 8'h92;
        4'h6: seg = 8'h82;
        4'h7: seg = 8'hF8;
        4'h8: seg = 8'h80;
        4'h9: seg = 8'h90;
        4'hA: seg = 8'h88; // A
        4'hB: seg = 8'h83; // b
        4'hC: seg = 8'hC6; // C
        4'hD: seg = 8'hA1; // d
        4'hE: seg = 8'h86; // E
        4'hF: seg = 8'h8E; // F
        default: seg = 8'hFF;		
	
	endcase

end

endmodule