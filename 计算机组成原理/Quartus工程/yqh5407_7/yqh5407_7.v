module yqh5407_7 (
    input clk,          // 数字时钟，建议用 1KHz
    input rst_n,        // 复位，低电平有效
    input key_step,     // BT0，按一下切换到下一条指令

    output [7:0] seg,
    output [2:0] sel
);

wire [7:0] pc;
wire [7:0] pc_next;
wire [15:0] instruction;

reg [2:0] scan_sel;
reg [3:0] disp_data;
wire [7:0] seg_data;

// =======================
// 按键消抖 + 下降沿检测
// 假设 BT0 按下为低电平
// =======================
reg key_sync0;
reg key_sync1;
reg key_last;

reg [4:0] debounce_cnt;
reg key_stable;

wire key_pressed;
wire pc_en;

// 先同步按键，防止异步输入带来的毛刺
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        key_sync0 <= 1'b1;
        key_sync1 <= 1'b1;
    end
    else begin
        key_sync0 <= key_step;
        key_sync1 <= key_sync0;
    end
end

// 简单消抖
// clk 如果是 1KHz，20 次大约是 20ms
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        debounce_cnt <= 5'd0;
        key_stable <= 1'b1;
    end
    else begin
        if (key_sync1 == key_stable) begin
            debounce_cnt <= 5'd0;
        end
        else begin
            if (debounce_cnt == 5'd20) begin
                key_stable <= key_sync1;
                debounce_cnt <= 5'd0;
            end
            else begin
                debounce_cnt <= debounce_cnt + 1'b1;
            end
        end
    end
end

// 检测“松开到按下”的瞬间
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        key_last <= 1'b1;
    else
        key_last <= key_stable;
end

assign key_pressed = (key_last == 1'b1) && (key_stable == 1'b0);

// 按下一次，只产生一个时钟周期的 pc_en
assign pc_en = key_pressed;

// =======================
// PC 寄存器
// =======================
PC u_PC (
    .clk(clk),
    .rst_n(rst_n),
    .en(pc_en),
    .pc_next(pc_next),
    .pc(pc)
);

// =======================
// PC + 2，且到 0E 后回到 00
// =======================
Add u_Add (
    .pc(pc),
    .pc_next(pc_next)
);

// =======================
// ROM 指令存储器
// =======================
Memory u_Memory (
    .address(pc),
    .clock(clk),
    .q(instruction)
);

// =======================
// 八位数码管动态扫描
// =======================
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        scan_sel <= 3'd0;
    else
        scan_sel <= scan_sel + 1'b1;
end

// =======================
// 左到右显示：00 + PC + Instruction
// 例如：00001234
// 按一下：00025678
// 再按一下：0004ABCD
// =======================
always @(*) begin
    case (scan_sel)
        3'd0: disp_data = 4'h0;
        3'd1: disp_data = 4'h0;
        3'd2: disp_data = pc[7:4];
        3'd3: disp_data = pc[3:0];
        3'd4: disp_data = instruction[15:12];
        3'd5: disp_data = instruction[11:8];
        3'd6: disp_data = instruction[7:4];
        3'd7: disp_data = instruction[3:0];
        default: disp_data = 4'h0;
    endcase
end

// 使用你已经验证正确的共阴极译码器
seg_decoder u_seg_decoder (
    .hex(disp_data),
    .seg(seg_data)
);

assign sel = scan_sel;
assign seg = seg_data;

endmodule