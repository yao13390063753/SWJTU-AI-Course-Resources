module reg_ab(
    input        clk,
    input        rst_n,
    input        wt_pulse,
    input        Sel,
    input  [7:0] D,
    output reg [7:0] A,
    output reg [7:0] B
);

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        A <= 8'b00000000;
        B <= 8'b00000000;
    end
    else if(wt_pulse) begin
        if(Sel == 1'b0)
            A <= D;
        else
            B <= D;
    end
end

endmodule
