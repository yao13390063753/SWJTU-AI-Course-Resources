module pc_reg5407(
    input clk,
    input rst_n,
    input slow_en,

    input [7:0] data_in,
    input [1:0] M,

    output reg [7:0] pc_out
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_out <= 8'd0;
        end
        else begin
            if (slow_en) begin
                case (M)
                    2'b00: pc_out <= pc_out;          // 保持
                    2'b01: pc_out <= data_in;         // 预置
                    2'b10: pc_out <= pc_out + 8'd1;   // 加一
                    2'b11: pc_out <= pc_out - 8'd1;   // 减一
                    default: pc_out <= pc_out;
                endcase
            end
        end
    end

endmodule