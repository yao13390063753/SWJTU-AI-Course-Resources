module mul_core(
    input        clk,
    input        rst_n,
    input  [7:0] Din,
    input        f1,
    input        f2,

    output reg [7:0]  D,   // 保存被乘数原码
    output reg [7:0]  E,   // 保存乘数原码
    output reg [15:0] s,   // 保存乘积原码

    output reg [8:0] A,    // 部分积寄存器
    output reg [7:0] B,    // 被乘数数值
    output reg [7:0] C,    // 乘数/结果低位
    output reg [2:0] CR    // 计数器，7位数值运算7次
);

reg Q1, Q2;          // 输入数符号位
reg [8:0] A_add;
reg [8:0] A_next;
reg [7:0] C_next;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        A  <= 9'd0;
        B  <= 8'd0;
        C  <= 8'd0;
        CR <= 3'd0;

        Q1 <= 1'b0;
        Q2 <= 1'b0;

        D  <= 8'd0;
        E  <= 8'd0;
        s  <= 16'd0;
    end

    // f1=1, f2=0：输入被乘数
    else if(f1 && !f2) begin
        A  <= 9'd0;
        CR <= 3'd0;
        s  <= 16'd0;

        Q1 <= Din[7];
        B  <= {1'b0, Din[6:0]};
        D  <= Din;
    end

    // f1=0, f2=1：输入乘数
    else if(!f1 && f2) begin
        A  <= 9'd0;
        CR <= 3'd0;
        s  <= 16'd0;

        Q2 <= Din[7];
        C  <= {1'b0, Din[6:0]};
        E  <= Din;
    end

    // f1=1, f2=1：执行原码一位乘法
    else if(f1 && f2) begin
        if(CR < 3'd7) begin

            // 若 C[0] 为1，则 A = A + B
            if(C[0] == 1'b1)
                A_add = A + {1'b0, B};
            else
                A_add = A;

            // 右移：C[6]接A最低位，A整体右移
            C_next = {1'b0, A_add[0], C[6:1]};
            A_next = A_add >> 1;

            A  <= A_next;
            C  <= C_next;
            CR <= CR + 1'b1;

            // 第7次完成后保存乘积
            if(CR == 3'd6) begin
                s[15]   <= Q1 ^ Q2;       // 乘积符号位
                s[14]   <= 1'b0;
                s[13:7] <= A_next[6:0];   // 乘积高7位
                s[6:0]  <= C_next[6:0];   // 乘积低7位
            end
        end
    end
end

endmodule