module seg8_scan (
    input  wire       clk,
    input  wire       rst_n,

    input  wire [3:0] hex0,
    input  wire [3:0] hex1,
    input  wire [3:0] hex2,
    input  wire [3:0] hex3,
    input  wire [3:0] hex4,
    input  wire [3:0] hex5,
    input  wire [3:0] hex6,
    input  wire [3:0] hex7,

    input  wire       en0,
    input  wire       en1,
    input  wire       en2,
    input  wire       en3,
    input  wire       en4,
    input  wire       en5,
    input  wire       en6,
    input  wire       en7,

    output reg  [7:0] seg,
    output reg  [2:0] sel
);

    reg [15:0] div_cnt;
    reg [2:0]  scan_sel;
    reg [3:0]  cur_hex;
    reg        cur_en;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            div_cnt  <= 16'd0;
            scan_sel <= 3'd0;
        end else begin
            div_cnt <= div_cnt + 16'd1;

            if (div_cnt == 16'd5000) begin
                div_cnt  <= 16'd0;
                scan_sel <= scan_sel + 3'd1;
            end
        end
    end

    always @(*) begin
        sel = scan_sel;

        case (scan_sel)
            3'd0: begin cur_hex = hex0; cur_en = en0; end
            3'd1: begin cur_hex = hex1; cur_en = en1; end
            3'd2: begin cur_hex = hex2; cur_en = en2; end
            3'd3: begin cur_hex = hex3; cur_en = en3; end
            3'd4: begin cur_hex = hex4; cur_en = en4; end
            3'd5: begin cur_hex = hex5; cur_en = en5; end
            3'd6: begin cur_hex = hex6; cur_en = en6; end
            3'd7: begin cur_hex = hex7; cur_en = en7; end
            default: begin cur_hex = 4'h0; cur_en = 1'b0; end
        endcase
    end

    always @(*) begin
        if (!cur_en) begin
            seg = 8'b0000_0000;
        end else begin
            case (cur_hex)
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
    end

endmodule