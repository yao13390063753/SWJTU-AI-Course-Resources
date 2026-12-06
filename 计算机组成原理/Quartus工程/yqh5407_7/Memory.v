module Memory (
    input  [7:0] address,
    input        clock,
    output reg [15:0] q
);

always @(posedge clock) begin
    case (address)
        8'h00: q <= 16'h1234;
        8'h02: q <= 16'h5678;
        8'h04: q <= 16'hABCD;
        8'h06: q <= 16'h0F0F;
        8'h08: q <= 16'hAAAA;
        8'h0A: q <= 16'h5555;
        8'h0C: q <= 16'h00FF;
        8'h0E: q <= 16'hFF00;
        default: q <= 16'h0000;
    endcase
end

endmodule