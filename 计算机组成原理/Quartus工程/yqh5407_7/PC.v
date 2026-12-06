module PC (
    input clk,
    input rst_n,
    input en,
    input [7:0] pc_next,
    output reg [7:0] pc
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        pc <= 8'h00;
    else if (en)
        pc <= pc_next;
    else
        pc <= pc;
end

endmodule