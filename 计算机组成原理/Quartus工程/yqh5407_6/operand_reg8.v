module operand_reg8(
    input        clk,
    input        rst_n,
    input        load,
    input  [7:0] din,
    output reg [7:0] dout
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dout <= 8'd0;
        end
        else begin
            if (load) begin
                dout <= din;
            end
        end
    end

endmodule