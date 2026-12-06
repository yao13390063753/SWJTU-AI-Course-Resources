module seg_decoder5407(
    input  [3:0] din,
    output reg [7:0] seg
);

always @(*) begin
    case(din)
        4'h0: seg = 8'hC0;   // 0
        4'h1: seg = 8'hF9;   // 1
        4'h2: seg = 8'hA4;   // 2
        4'h3: seg = 8'hB0;   // 3
        4'h4: seg = 8'h99;   // 4
        4'h5: seg = 8'h92;   // 5
        4'h6: seg = 8'h82;   // 6
        4'h7: seg = 8'hF8;   // 7
        4'h8: seg = 8'h80;   // 8
        4'h9: seg = 8'h90;   // 9
        4'hA: seg = 8'h88;   // A
        4'hB: seg = 8'h83;   // b
        4'hC: seg = 8'hC6;   // C
        4'hD: seg = 8'hA1;   // d
        4'hE: seg = 8'h86;   // E
        4'hF: seg = 8'h8E;   // F
        default: seg = 8'hFF; // 全灭
    endcase
end

endmodule