module alu8 (
    input  [7:0] A,
    input  [7:0] B,
    input  [2:0] ALU_Sel,
    output reg [7:0] F,
    output reg Cout
);

    reg [8:0] temp;

    always @(*) begin
        Cout = 1'b0;
        temp = 9'b0;
        F = 8'b0;

        case (ALU_Sel)
            3'b000: begin
                temp = A + B;
                F = temp[7:0];
                Cout = temp[8];
            end

            3'b001: begin
                temp = A - B;
                F = temp[7:0];
                Cout = temp[8];
            end

            3'b010: begin
                F = A & B;
            end

            3'b011: begin
                F = A | B;
            end

            3'b100: begin
                F = A ^ B;
            end

            3'b101: begin
                F = ~A;
            end

            3'b110: begin
                F = A << 1;
                Cout = A[7];
            end

            3'b111: begin
                F = A >> 1;
                Cout = A[0];
            end

            default: begin
                F = 8'b0;
                Cout = 1'b0;
            end
        endcase
    end

endmodule