module fenpin(
    input  clk,
    output reg clk0
);
    reg [14:0] count;  // 24999 只需15位即可
    
    initial begin
        clk0  = 1'b0;
        count = 15'd0;
    end
    
    always @(posedge clk) begin
        if (count >= 15'd24999) begin
            count <= 15'd0;
            clk0  <= ~clk0;
        end else begin
            count <= count + 1'b1;
        end
    end
endmodule