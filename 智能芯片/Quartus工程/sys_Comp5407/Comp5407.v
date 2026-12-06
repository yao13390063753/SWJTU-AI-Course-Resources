module Comp5407(
    input clock,
    input reset,
    input [3:0] dataA,
    input [3:0] dataB,
    output reg [3:0] dataout
);

parameter S_IDLE = 3'd0;   // 空闲状态，等待新数据
parameter S_CMP3 = 3'd1;   // 比较最高位
parameter S_CMP2 = 3'd2;   // 比较次高位
parameter S_CMP1 = 3'd3;   // 比较次低位
parameter S_CMP0 = 3'd4;   // 比较最低位
parameter S_OUT  = 3'd5;   // 输出完成状态

reg [2:0] state;

reg [3:0] regA;
reg [3:0] regB;

reg [3:0] dataA_d;
reg [3:0] dataB_d;

reg [3:0] result_reg;
reg [3:0] result_next;
reg       result_valid;

// 状态机第一段：状态转移控制
always @(posedge clock or negedge reset) begin
    if(!reset)
        state <= S_IDLE;
    else begin
        case(state)
            S_IDLE: begin
                if((dataA_d != dataA) || (dataB_d != dataB))
                    state <= S_CMP3;
                else
                    state <= S_IDLE;
            end

            S_CMP3: begin
                if(regA[3] == regB[3])
                    state <= S_CMP2;
                else
                    state <= S_OUT;
            end

            S_CMP2: begin
                if(regA[2] == regB[2])
                    state <= S_CMP1;
                else
                    state <= S_OUT;
            end

            S_CMP1: begin
                if(regA[1] == regB[1])
                    state <= S_CMP0;
                else
                    state <= S_OUT;
            end

            S_CMP0: begin
                state <= S_OUT;
            end

            S_OUT: begin
                state <= S_IDLE;
            end

            default: begin
                state <= S_IDLE;
            end
        endcase
    end
end

// 状态机第二段：与状态机直接关联的时序逻辑部分
always @(posedge clock or negedge reset) begin
    if(!reset) begin
        regA       <= 4'b0000;
        regB       <= 4'b0000;
        dataA_d    <= 4'b0000;
        dataB_d    <= 4'b0000;
        result_reg <= 4'b0000;
    end
    else begin
        // 记录上一拍输入，用于判断 dataA/dataB 是否变化
        dataA_d <= dataA;
        dataB_d <= dataB;

        case(state)
            S_IDLE: begin
                // 检测到新数据时，锁存当前输入
                if((dataA_d != dataA) || (dataB_d != dataB)) begin
                    regA <= dataA;
                    regB <= dataB;
                end
            end

            default: begin
                regA <= regA;
                regB <= regB;
            end
        endcase

        // 组合逻辑判断出新结果后，在时钟沿保存
        if(result_valid)
            result_reg <= result_next;
    end
end


// 状态机第二段：与状态机直接关联的组合逻辑部分
always @(*) begin
    // 默认值，防止锁存器
    result_next  = result_reg;
    result_valid = 1'b0;
    dataout      = result_reg;

    case(state)
        S_IDLE: begin
            dataout = result_reg;
        end

        S_CMP3: begin
            if(regA[3] > regB[3]) begin
                result_next  = regA;
                result_valid = 1'b1;
                dataout      = regA;
            end
            else if(regA[3] < regB[3]) begin
                result_next  = regB;
                result_valid = 1'b1;
                dataout      = regB;
            end
            else begin
                dataout = result_reg;
            end
        end

        S_CMP2: begin
            if(regA[2] > regB[2]) begin
                result_next  = regA;
                result_valid = 1'b1;
                dataout      = regA;
            end
            else if(regA[2] < regB[2]) begin
                result_next  = regB;
                result_valid = 1'b1;
                dataout      = regB;
            end
            else begin
                dataout = result_reg;
            end
        end

        S_CMP1: begin
            if(regA[1] > regB[1]) begin
                result_next  = regA;
                result_valid = 1'b1;
                dataout      = regA;
            end
            else if(regA[1] < regB[1]) begin
                result_next  = regB;
                result_valid = 1'b1;
                dataout      = regB;
            end
            else begin
                dataout = result_reg;
            end
        end

        S_CMP0: begin
            if(regA[0] > regB[0]) begin
                result_next = regA;
                dataout     = regA;
            end
            else if(regA[0] < regB[0]) begin
                result_next = regB;
                dataout     = regB;
            end
            else begin
                result_next = regA;   // 完全相等
                dataout     = regA;
            end

            result_valid = 1'b1;
        end

        S_OUT: begin
            dataout = result_reg;
        end

        default: begin
            dataout = result_reg;
        end
    endcase
end

endmodule