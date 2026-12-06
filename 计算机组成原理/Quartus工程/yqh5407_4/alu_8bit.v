module alu_8bit(
    input  [2:0] S,
    input        cin,
    input  [7:0] A,
    input  [7:0] B,
    output reg   overflow,
    output reg [7:0] f
);

reg [8:0] temp;

always @(*) begin
    f = 8'b00000000;
    overflow = 1'b0;
    temp = 9'b000000000;

    case(S)
        3'b000: begin
            f = 8'b00000000;
            overflow = 1'b0;
        end

        3'b001: begin
            f = A & B;
            overflow = 1'b0;
        end

        3'b010: begin
            f = A | B;
            overflow = 1'b0;
        end

        3'b011: begin
            f = A ^ B;
            overflow = 1'b0;
        end

        3'b100: begin
            // 双符号位法判断补码加法溢出
            temp = {A[7], A} + {B[7], B} + cin;
            f = temp[7:0];
            overflow = temp[8] ^ temp[7];
        end

        3'b101: begin
            f = A << 1;
            overflow = 1'b0;
        end

        3'b110: begin
            f = A >> 1;
            overflow = 1'b0;
        end

        3'b111: begin
            // 算术右移，左侧补符号位
            f = {A[7], A[7:1]};
            overflow = 1'b0;
        end

        default: begin
            f = 8'b00000000;
            overflow = 1'b0;
        end
    endcase
end

endmodule
