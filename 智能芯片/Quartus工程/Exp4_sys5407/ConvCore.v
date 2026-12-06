module ConvCore (
    input             clk,
    input             rst_n,
    input      [1:0]  address,
    input             dataout_en,
    output reg [15:0] dataout
);

    reg [15:0] core_reg [0:2];

    // 复位时预写入卷积核寄存器
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            core_reg[0] <= 16'd0;
            core_reg[1] <= 16'd2;
            core_reg[2] <= 16'd1;
        end
    end

    // 运算时直接从寄存器读
    always @(*) begin
        if (!dataout_en) begin
            dataout = 16'd0;
        end
        else begin
            case(address)
                2'd0: dataout = core_reg[0];
                2'd1: dataout = core_reg[1];
                2'd2: dataout = core_reg[2];
                default: dataout = 16'd0;
            endcase
        end
    end

endmodule