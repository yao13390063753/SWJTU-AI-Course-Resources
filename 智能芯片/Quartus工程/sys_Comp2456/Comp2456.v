// 4位比较器模块
// 比较方式：从最高位到最低位逐位比较
// 状态顺序：IDLE -> CMP3 -> CMP2 -> CMP1 -> CMP0 -> DONE
// 二段式状态机：时序逻辑只更新寄存器，组合逻辑只计算next值
module Comp2456(
    input        clock,       // 系统时钟
    input        reset,       // 低电平复位
    input  [3:0] dataA,       // 输入数据A
    input  [3:0] dataB,       // 输入数据B
    output reg [3:0] dataout  // 输出dataA和dataB中较大的数
);

// 独热码状态定义
localparam S_IDLE = 6'b000001;
localparam S_CMP3 = 6'b000010;
localparam S_CMP2 = 6'b000100;
localparam S_CMP1 = 6'b001000;
localparam S_CMP0 = 6'b010000;
localparam S_DONE = 6'b100000;

reg [5:0] state;
reg [5:0] next_state;

// 逐位比较需要多个时钟，因此先锁存输入，防止比较中途输入变化
reg [3:0] A_reg;
reg [3:0] B_reg;
reg [3:0] next_A_reg;
reg [3:0] next_B_reg;

reg [3:0] next_dataout;

// 第一段：时序逻辑，只负责复位和寄存器更新
always @(posedge clock or negedge reset)
begin
    if(!reset)
    begin
        state   <= S_IDLE;
        A_reg   <= 4'd0;
        B_reg   <= 4'd0;
        dataout <= 4'd0;
    end
    else
    begin
        state   <= next_state;
        A_reg   <= next_A_reg;
        B_reg   <= next_B_reg;
        dataout <= next_dataout;
    end
end

// 第二段：组合逻辑，只负责计算下一状态和下一输出
always @(*)
begin
    // 默认保持，避免产生锁存器，也避免比较过程中输出被清零
    next_state   = state;
    next_A_reg   = A_reg;
    next_B_reg   = B_reg;
    next_dataout = dataout;

    case(state)
        // 锁存当前输入，准备从最高位开始比较
        S_IDLE:
        begin
            next_A_reg = dataA;
            next_B_reg = dataB;
            next_state = S_CMP3;
        end

        // 比较bit3：最高位先分出大小，则直接结束
        S_CMP3:
        begin
            if(A_reg[3] > B_reg[3])
            begin
                next_dataout = A_reg;
                next_state   = S_DONE;
            end
            else if(A_reg[3] < B_reg[3])
            begin
                next_dataout = B_reg;
                next_state   = S_DONE;
            end
            else
            begin
                next_state = S_CMP2;
            end
        end

        // bit3相等时，继续比较bit2
        S_CMP2:
        begin
            if(A_reg[2] > B_reg[2])
            begin
                next_dataout = A_reg;
                next_state   = S_DONE;
            end
            else if(A_reg[2] < B_reg[2])
            begin
                next_dataout = B_reg;
                next_state   = S_DONE;
            end
            else
            begin
                next_state = S_CMP1;
            end
        end

        // bit2也相等时，继续比较bit1
        S_CMP1:
        begin
            if(A_reg[1] > B_reg[1])
            begin
                next_dataout = A_reg;
                next_state   = S_DONE;
            end
            else if(A_reg[1] < B_reg[1])
            begin
                next_dataout = B_reg;
                next_state   = S_DONE;
            end
            else
            begin
                next_state = S_CMP0;
            end
        end

        // 最后比较bit0；如果全部相等，输出A或B均可，这里输出A
        S_CMP0:
        begin
            if(A_reg[0] > B_reg[0])
                next_dataout = A_reg;
            else if(A_reg[0] < B_reg[0])
                next_dataout = B_reg;
            else
                next_dataout = A_reg;

            next_state = S_DONE;
        end

        // 完成态：保持结果一拍，然后回到IDLE开始下一轮
        S_DONE:
        begin
            next_state = S_IDLE;
        end

        default:
        begin
            next_state   = S_IDLE;
            next_A_reg   = 4'd0;
            next_B_reg   = 4'd0;
            next_dataout = 4'd0;
        end
    endcase
end

endmodule
