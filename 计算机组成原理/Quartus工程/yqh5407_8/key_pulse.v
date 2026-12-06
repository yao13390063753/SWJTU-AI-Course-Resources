module key_pulse (
    input  wire clk,
    input  wire rst_n,
    input  wire key_n,
    output reg  pulse
);

    reg key_d0;
    reg key_d1;
    reg key_d2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            key_d0 <= 1'b1;
            key_d1 <= 1'b1;
            key_d2 <= 1'b1;
        end else begin
            key_d0 <= key_n;
            key_d1 <= key_d0;
            key_d2 <= key_d1;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pulse <= 1'b0;
        end else begin
            pulse <= key_d2 & (~key_d1);
        end
    end

endmodule