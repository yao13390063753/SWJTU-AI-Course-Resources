module seg_scan5407(
    input clk,
    input rst_n,

    input [7:0] reg_data,
    input [7:0] pc_data,

    output reg [7:0] seg,
    output reg [2:0] sel
);

    reg [15:0] scan_cnt;
    reg [1:0] scan_sel;
    reg [3:0] display_data;

    //====================================================
    // 扫描计数器
    //====================================================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            scan_cnt <= 16'd0;
        end
        else begin
            scan_cnt <= scan_cnt + 1'b1;
        end
    end

    always @(*) begin
        scan_sel = scan_cnt[15:14];
    end

    //====================================================
    // 三位 sel 选择8个数码管中的某一位
    //
    // 显示格式：
    // sel=000：PC 高4位
    // sel=001：PC 低4位
    // sel=010：REG 高4位
    // sel=011：REG 低4位
    //
    // 也就是显示：
    // PC高 PC低 REG高 REG低
    //====================================================
    always @(*) begin
        case (scan_sel)
            2'b00: begin
                sel = 3'b000;
                display_data = pc_data[7:4];
            end

            2'b01: begin
                sel = 3'b001;
                display_data = pc_data[3:0];
            end

            2'b10: begin
                sel = 3'b010;
                display_data = reg_data[7:4];
            end

            2'b11: begin
                sel = 3'b011;
                display_data = reg_data[3:0];
            end

            default: begin
                sel = 3'b000;
                display_data = 4'h0;
            end
        endcase
    end

    //====================================================
    // 七段译码
    // 共阴极，高电平点亮
    //
    // seg[7:0] = {DP, G, F, E, D, C, B, A}
    //====================================================
    always @(*) begin
        case (display_data)
            4'h0: seg = 8'h3F;
            4'h1: seg = 8'h06;
            4'h2: seg = 8'h5B;
            4'h3: seg = 8'h4F;
            4'h4: seg = 8'h66;
            4'h5: seg = 8'h6D;
            4'h6: seg = 8'h7D;
            4'h7: seg = 8'h07;
            4'h8: seg = 8'h7F;
            4'h9: seg = 8'h6F;
            4'hA: seg = 8'h77;
            4'hB: seg = 8'h7C;
            4'hC: seg = 8'h39;
            4'hD: seg = 8'h5E;
            4'hE: seg = 8'h79;
            4'hF: seg = 8'h71;
            default: seg = 8'h00;
        endcase
    end

endmodule