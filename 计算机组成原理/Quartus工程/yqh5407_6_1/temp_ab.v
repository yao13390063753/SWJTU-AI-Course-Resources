module temp_ab (
    input        clk,
    input        rst_n,
    input        Wt,
    input        Sel,        // 0: 写暂存器A；1: 写暂存器B
    input  [7:0] Data_in,

    output reg [7:0] A,
    output reg [7:0] B
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            A <= 8'b0000_0000;
            B <= 8'b0000_0000;
        end
        else if (Wt) begin
            if (Sel == 1'b0)
                A <= Data_in;
            else
                B <= Data_in;
        end
    end

endmodule