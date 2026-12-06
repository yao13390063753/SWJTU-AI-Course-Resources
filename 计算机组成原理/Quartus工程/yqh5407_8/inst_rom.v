module inst_rom (
    input  wire [3:0]  address,
    input  wire        clock,
    output reg  [15:0] q
);

    always @(*) begin
        case (address)
            4'h0: q = 16'h7600;   // XOR R1, R2, R3
            4'h1: q = 16'h8300;   // Shr R4, R1
            4'h2: q = 16'h7340;   // XOR R2, R1, R4
            default: q = 16'h0000;
        endcase
    end

endmodule