module seg_decoder(
    input  [3:0] data,
    output reg [7:0] seg
);

always @(*) begin
    case(data)
        4'h0: seg = 8'h3F;   // 0
        4'h1: seg = 8'h06;   // 1
        4'h2: seg = 8'h5B;   // 2
        4'h3: seg = 8'h4F;   // 3
        4'h4: seg = 8'h66;   // 4
        4'h5: seg = 8'h6D;   // 5
        4'h6: seg = 8'h7D;   // 6
        4'h7: seg = 8'h07;   // 7
        4'h8: seg = 8'h7F;   // 8
        4'h9: seg = 8'h6F;   // 9
        4'hA: seg = 8'h77;   // A
        4'hB: seg = 8'h7C;   // b
        4'hC: seg = 8'h39;   // C
        4'hD: seg = 8'h5E;   // d
        4'hE: seg = 8'h79;   // E
        4'hF: seg = 8'h71;   // F
        default: seg = 8'h00; // 全灭
    endcase
end

endmodule