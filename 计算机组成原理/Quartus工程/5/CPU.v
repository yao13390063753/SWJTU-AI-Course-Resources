module CPU (
    input wire clk_50m,         // 50MHz 系统时钟 (用于数码管动态扫描)
    input wire clk_cpu,         // CPU 工作时钟 (计数脉冲，下降沿有效)
    input wire rst_n,           // PC 清零信号，低电平有效 (注意：此处为同步复位)
    
    // 通用寄存器控制引脚
    input wire RA1,             // 寄存器地址选择高位
    input wire RA0,             // 寄存器地址选择低位
    input wire Wt,              // 写使能控制 (根据图1要求，名称修正为Wt，0有效)
    input wire Rd,              // 读使能控制 (0有效)
    
    // PC 控制引脚
    input wire [1:0] M,         // PC 操作控制: 00=-1, 01=预置(装载D), 10=加1, 11=保持
    
    // 数据输入引脚
    input wire [7:0] D,         // 8位分时共用数据输入端
    
    // 数码管输出引脚
    output reg [7:0] seg,       // 七段数码管段选信号
    output reg [2:0] sel,       // 七段数码管位选信号
    output reg [7:0] reg_out    // 强行引出通用寄存器读出数据，防止仿真被优化为 U
);

//==================== 1. 内部寄存器定义 ====================
reg [7:0] R0, R1, R2, R3;       // 4个8位通用寄存器
reg [7:0] PC;                   // 8位程序计数器

wire [1:0] reg_addr = {RA1, RA0}; // 拼接寻址信号

//==================== 2. 通用寄存器 独立写操作 ====================
// 采用下降沿有效，不受复位信号影响
always @(negedge clk_cpu) begin
    // Wt=0 且 Rd=1 时为写入操作
    if (Wt == 1'b0 && Rd == 1'b1) begin
        case (reg_addr)
            2'b00: R0 <= D;
            2'b01: R1 <= D;
            2'b10: R2 <= D;
            2'b11: R3 <= D;
        endcase
    end
end

//==================== 3. 通用寄存器 独立读操作 ====================
// 组合逻辑读出，只要地址和读信号有效，立刻输出数据
always @(*) begin
    // Wt=1 且 Rd=0 时为读出操作
    if (Wt == 1'b1 && Rd == 1'b0) begin
        case (reg_addr)
            2'b00: reg_out = R0;
            2'b01: reg_out = R1;
            2'b10: reg_out = R2;
            2'b11: reg_out = R3;
        endcase
    end else begin
        reg_out = 8'd0; // 无操作或写入时，读出总线置零
    end
end

//==================== 4. PC 专用寄存器控制 (严格按要求：同步方式) ====================
// 敏感列表只有时钟边沿，没有 rst_n！这就是真正的“同步复位”
always @(negedge clk_cpu) begin
    if (!rst_n) begin
        PC <= 8'd0;             // 【同步清零】：按住复位键时，必须来一个时钟下降沿才清零
    end else begin
        case (M)
            2'b11: PC <= PC;        // 保持不变
            2'b01: PC <= D;         // 预置数 (装载输入数据D)
            2'b10: PC <= PC + 1'b1; // 加一计数
            2'b00: PC <= PC - 1'b1; // 减一计数
        endcase
    end
end

//==================== 5. 七段数码管动态扫描显示 ====================
// 扫描计数器同样使用同步复位机制
reg [17:0] scan_cnt;
always @(posedge clk_50m) begin
    if (!rst_n)
        scan_cnt <= 18'd0;
    else
        scan_cnt <= scan_cnt + 1'b1;
end

wire [1:0] scan_sel = scan_cnt[17:16]; 
reg [3:0] hex_data;

always @(*) begin
    case (scan_sel)
        2'b01: begin sel = 3'b000; hex_data = reg_out[7:4]; end // 寄存器输出 低4位
        2'b00: begin sel = 3'b001; hex_data = reg_out[3:0]; end // 寄存器输出 高4位
        2'b11: begin sel = 3'b010; hex_data = PC[7:4];      end // PC寄存器 低4位
        2'b10: begin sel = 3'b011; hex_data = PC[3:0];      end // PC寄存器 高4位
        default: begin sel = 3'b111; hex_data = 4'h0; end
    endcase
end

// 七段译码（共阴极）
always @(*) begin
    case (hex_data)
        4'h0: seg = 8'b00111111;
        4'h1: seg = 8'b00000110;
        4'h2: seg = 8'b01011011;
        4'h3: seg = 8'b01001111;
        4'h4: seg = 8'b01100110;
        4'h5: seg = 8'b01101101;
        4'h6: seg = 8'b01111101;
        4'h7: seg = 8'b00000111;
        4'h8: seg = 8'b01111111;
        4'h9: seg = 8'b01101111;
        4'hA: seg = 8'b01110111;
        4'hB: seg = 8'b01111100;
        4'hC: seg = 8'b00111001;
        4'hD: seg = 8'b01011110;
        4'hE: seg = 8'b01111001;
        4'hF: seg = 8'b01110001;
        default: seg = 8'b00000000;
    endcase
end

endmodule