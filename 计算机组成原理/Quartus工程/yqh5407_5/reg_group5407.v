module reg_group5407(
    input clk,
    input rst_n,
    input slow_en,

    input [7:0] data_in,
    input [1:0] addr,

    input Wt,
    input Rd,

    output reg [7:0] data_out
);

    reg [7:0] R0;
    reg [7:0] R1;
    reg [7:0] R2;
    reg [7:0] R3;

    //====================================================
    // 写寄存器
    // slow_en 到来时，若 Wt=0, Rd=1，则写入选中寄存器
    //====================================================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            R0 <= 8'd0;
            R1 <= 8'd0;
            R2 <= 8'd0;
            R3 <= 8'd0;
        end
        else begin
            if (slow_en) begin
                if (Wt == 1'b0 && Rd == 1'b1) begin
                    case (addr)
                        2'b00: R0 <= data_in;
                        2'b01: R1 <= data_in;
                        2'b10: R2 <= data_in;
                        2'b11: R3 <= data_in;
                        default: ;
                    endcase
                end
            end
        end
    end

    //====================================================
    // 读寄存器
    // Wt=1, Rd=0 时，输出选中寄存器
    // 其它情况输出 0
    //====================================================
    always @(*) begin
        if (Wt == 1'b1 && Rd == 1'b0) begin
            case (addr)
                2'b00: data_out = R0;
                2'b01: data_out = R1;
                2'b10: data_out = R2;
                2'b11: data_out = R3;
                default: data_out = 8'd0;
            endcase
        end
        else begin
            data_out = 8'd0;
        end
    end

endmodule