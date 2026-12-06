module alu2458 (
    input             clk,
    input             rst_n,

    input      [7:0]  din,

    input             wt_a,
    input             wt_b,

    input      [3:0]  op,

    output reg [7:0]  A,
    output reg [7:0]  B,
    output reg [7:0]  F,
    output reg        Cout
);

    reg [8:0] tmp;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            A <= 8'h00;
            B <= 8'h00;
        end else begin
            if (wt_a)
                A <= din;

            if (wt_b)
                B <= din;
        end
    end

    always @(*) begin
        tmp  = 9'h000;
        F    = 8'h00;
        Cout = 1'b0;

        case (op)
            4'h0: begin
                F = A;
            end

            4'h1: begin
                F = B;
            end

            4'h2: begin
                tmp  = {1'b0, A} + {1'b0, B};
                F    = tmp[7:0];
                Cout = tmp[8];
            end

            4'h3: begin
                tmp  = {1'b0, A} - {1'b0, B};
                F    = tmp[7:0];
                Cout = tmp[8];
            end

            4'h4: begin
                tmp  = {1'b0, A} + 9'd1;
                F    = tmp[7:0];
                Cout = tmp[8];
            end

            4'h5: begin
                tmp  = {1'b0, A} - 9'd1;
                F    = tmp[7:0];
                Cout = tmp[8];
            end

            4'h6: begin
                F = A & B;
            end

            4'h7: begin
                F = A | B;
            end

            4'h8: begin
                F = A ^ B;
            end

            4'h9: begin
                F = ~A;
            end

            4'hA: begin
                F    = {A[6:0], 1'b0};
                Cout = A[7];
            end

            4'hB: begin
                F    = {1'b0, A[7:1]};
                Cout = A[0];
            end

            4'hC: begin
                F = {A[6:0], A[7]};
            end

            4'hD: begin
                F = {A[0], A[7:1]};
            end

            4'hE: begin
                F = {7'b0000000, A == B};
            end

            4'hF: begin
                F = {7'b0000000, A > B};
            end

            default: begin
                F    = 8'h00;
                Cout = 1'b0;
            end
        endcase
    end

endmodule