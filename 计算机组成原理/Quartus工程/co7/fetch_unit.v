module fetch_unit(
    input wire clk_50m,  // 50MHz 系统时钟 (用于数码管动态扫描)
    input wire key_step, // 取指令按键 (BT0)
    input wire rst_n,    // 复位按键 (RST，低电平有效)
    
    output reg [7:0] seg,// 数码管段选 (a~g, dp)
    output wire [2:0] sel// 数码管位选 (只用前4个管子)
);

    // ================= 1. 取指令部分 (PC & ROM) =================
    reg [8:0] pc;
    wire [15:0] instruction;
    reg [1:0] key_sr;    // 用于按键边沿检测

    // 核心取指逻辑：检测到按键下降沿时，PC + 2
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            key_sr <= 2'b11;
            pc <= 9'd0;       // 复位时 PC 清零
        end else begin
            key_sr <= {key_sr[0], key_step}; // 移位寄存器记录按键状态
            if (key_sr == 2'b10) begin       // 检测到下降沿 (按键被按下)
                pc <= pc + 9'd2;             // 增2，取下一条指令
            end
        end
    end

    // 例化 ROM 存储器
    // 【注意】如果你用 IP 核生成的 ROM 名字不叫 inst_rom，请把这里的 inst_rom 改成你生成的名字！
    inst_rom u_rom (
        .address ( pc[8:1] ),  // 提取高 8 位作为 ROM 的字地址
        .clock   ( clk_50m ),
        .q       ( instruction )
    );


    // ================= 2. 动态数码管扫描译码部分 =================
    reg [15:0] scan_cnt;
    always @(posedge clk_50m) scan_cnt <= scan_cnt + 1'b1;
    wire scan_clk = scan_cnt[15]; // 分频产生约 1kHz 的扫描时钟

    reg [1:0] digit_sel; // 0~3 循环，用于选中前 4 个数码管
    always @(posedge scan_clk or negedge rst_n) begin
        if(!rst_n) digit_sel <= 2'b00;
        else digit_sel <= digit_sel + 1'b1;
    end

    assign sel = {1'b0, digit_sel}; // 输出位选信号：000, 001, 010, 011

    // 数据多路选择器：根据当前选中的数码管，分配对应的 4 位十六进制指令数据
    reg [3:0] current_hex;
    always @(*) begin
        case(digit_sel)
            2'd0: current_hex = instruction[15:12]; // 最高位数字
            2'd1: current_hex = instruction[11:8]; 
            2'd2: current_hex = instruction[7:4];  
            2'd3: current_hex = instruction[3:0];   // 最低位数字
        endcase
    end

    // 十六进制转七段码译码器 (根据说明书图10：共阴极，高电平点亮)
    always @(*) begin
        case(current_hex)
            4'h0: seg = 8'b0011_1111; // 0
            4'h1: seg = 8'b0000_0110; // 1
            4'h2: seg = 8'b0101_1011; // 2
            4'h3: seg = 8'b0100_1111; // 3
            4'h4: seg = 8'b0110_0110; // 4
            4'h5: seg = 8'b0110_1101; // 5
            4'h6: seg = 8'b0111_1101; // 6
            4'h7: seg = 8'b0000_0111; // 7
            4'h8: seg = 8'b0111_1111; // 8
            4'h9: seg = 8'b0110_1111; // 9
            4'hA: seg = 8'b0111_0111; // A
            4'hB: seg = 8'b0111_1100; // B
            4'hC: seg = 8'b0011_1001; // C
            4'hD: seg = 8'b0101_1110; // D
            4'hE: seg = 8'b0111_1001; // E
            4'hF: seg = 8'b0111_0001; // F
            default: seg = 8'b0000_0000;
        endcase
    end

endmodule