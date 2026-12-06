module seg7_dyn2458 (
    input             clk,
    input             rst_n,

    input      [7:0]  r0,
    input      [7:0]  r1,
    input      [7:0]  r2,
    input      [7:0]  r3,

    output reg [7:0]  seg,
    output reg [2:0]  sel
);

    reg [15:0] scan_cnt;
    reg [3:0]  hex;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            scan_cnt <= 16'd0;
        else
            scan_cnt <= scan_cnt + 16'd1;
    end

    always @(*) begin
        sel = scan_cnt[15:13];

        case (sel)
            3'd0: hex = r0[3:0];
            3'd1: hex = r0[7:4];

            3'd2: hex = r1[3:0];
            3'd3: hex = r1[7:4];

            3'd4: hex = r2[3:0];
            3'd5: hex = r2[7:4];

            3'd6: hex = r3[3:0];
            3'd7: hex = r3[7:4];

            default: hex = 4'h0;
        endcase

        case (hex)
            4'h0: seg = 8'b0011_1111;
            4'h1: seg = 8'b0000_0110;
            4'h2: seg = 8'b0101_1011;
            4'h3: seg = 8'b0100_1111;
            4'h4: seg = 8'b0110_0110;
            4'h5: seg = 8'b0110_1101;
            4'h6: seg = 8'b0111_1101;
            4'h7: seg = 8'b0000_0111;
            4'h8: seg = 8'b0111_1111;
            4'h9: seg = 8'b0110_1111;
            4'hA: seg = 8'b0111_0111;
            4'hB: seg = 8'b0111_1100;
            4'hC: seg = 8'b0011_1001;
            4'hD: seg = 8'b0101_1110;
            4'hE: seg = 8'b0111_1001;
            4'hF: seg = 8'b0111_0001;
            default: seg = 8'b0000_0000;
        endcase
    end

endmodule