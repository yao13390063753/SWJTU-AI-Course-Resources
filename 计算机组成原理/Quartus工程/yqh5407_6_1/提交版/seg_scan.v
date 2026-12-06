module seg_scan (
    input        clk,
    input        rst_n,

    input  [7:0] reg_data,   // 左边两位：当前显示的R0/R1/R2/R3
    input  [7:0] pc_data,    // 右边两位：PC

    output [7:0] seg,
    output reg [2:0] sel
);

    reg [15:0] div_cnt;
    reg [1:0] scan_cnt;
    reg [3:0] hex_now;

    wire [7:0] seg_temp;

    seg_decoder u_seg_decoder (
        .hex(hex_now),
        .seg(seg_temp)
    );

    assign seg = seg_temp;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            div_cnt <= 16'd0;
        else
            div_cnt <= div_cnt + 1'b1;
    end

    always @(posedge div_cnt[12] or negedge rst_n) begin
        if (!rst_n)
            scan_cnt <= 2'b00;
        else
            scan_cnt <= scan_cnt + 1'b1;
    end

    always @(*) begin
        sel = 3'b000;
        hex_now = 4'h0;

        case (scan_cnt)
            // 右边两位显示 PC
            // 修正：高位在左，低位在右
            2'b00: begin
                sel = 3'b000;
                hex_now = pc_data[7:4];   // PC高4位
            end

            2'b01: begin
                sel = 3'b001;
                hex_now = pc_data[3:0];   // PC低4位
            end

            // 左边两位显示当前寄存器
            // 修正：高位在左，低位在右
            2'b10: begin
                sel = 3'b010;
                hex_now = reg_data[7:4];  // 寄存器高4位
            end

            2'b11: begin
                sel = 3'b011;
                hex_now = reg_data[3:0];  // 寄存器低4位
            end

            default: begin
                sel = 3'b000;
                hex_now = 4'h0;
            end
        endcase
    end

endmodule