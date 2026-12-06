module seg_scan(
    input        clk,
    input        rst_n,
    input  [7:0] D,
    input  [7:0] E,
    input [15:0] s,

    output reg [7:0] out,
    output reg [2:0] sel
);

reg [15:0] div_cnt;
reg [3:0] k;

wire [7:0] seg_code;

// 七段译码模块
seg_decoder u_decoder(
    .data(k),
    .seg(seg_code)
);

// 分频扫描
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        div_cnt <= 16'd0;
        sel     <= 3'd0;
    end
    else begin
        if(div_cnt == 16'd9) begin
            div_cnt <= 16'd0;
            sel <= sel + 1'b1;
        end
        else begin
            div_cnt <= div_cnt + 1'b1;
        end
    end
end

// 根据 sel 选择显示内容
always @(*) begin
    case(sel)
        3'd0: k = D[7:4];
        3'd1: k = D[3:0];

        3'd2: k = E[7:4];
        3'd3: k = E[3:0];

        3'd4: k = s[15:12];
        3'd5: k = s[11:8];
        3'd6: k = s[7:4];
        3'd7: k = s[3:0];

        default: k = 4'h0;
    endcase
end

// 输出段码
always @(*) begin
    out = seg_code;

    // 如果上板发现数码管亮灭反了，就改成：
    // out = ~seg_code;
end

endmodule