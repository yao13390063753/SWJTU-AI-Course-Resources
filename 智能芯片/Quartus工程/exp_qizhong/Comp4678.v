module Comp4678
(
    clock,
    reset,
    dataA,
    dataB,
    dataout
);

/**********************模块输入/输出信号定义**********************/

input           clock;      //时钟信号
input           reset;      //复位信号（低电平有效）
input   [3:0]   dataA;      //输入数据A，4位二进制宽度
input   [3:0]   dataB;      //输入数据B，4位二进制宽度
output  [3:0]   dataout;    //输出数据，输出dataA和dataB中较大的一个数

/**********************模块内部信号定义**********************/

reg     [3:0]   dataout;        //输出数据寄存器

reg     [1:0]   current_state;  //当前状态寄存器
reg     [1:0]   next_state;     //下一状态寄存器

reg     [3:0]   dataout_next;   //输出数据中间变量，用于组合逻辑计算下一拍输出值

/**********************状态机参数设置**********************/

parameter   S_BUFFER = 2'b00;   //状态1：缓冲/空闲状态
parameter   S_READY  = 2'b01;   //状态2：就绪状态
parameter   S_COMP   = 2'b10;   //状态3：比较状态

/**********************************************************/

/**********************状态机设计（二段式）**********************/

/**********************状态机第一段：状态转移控制**********************/

always @(posedge clock or negedge reset)
begin
    if(!reset) //复位时，状态机进入缓冲/空闲状态
    begin
        current_state <= S_BUFFER;
    end
    else //复位结束后，状态机根据下一状态进行跳转
    begin
        current_state <= next_state;
    end
end

/**********************状态机第二段：与状态机直接关联的组合逻辑**********************/

always @(*)
begin
    next_state   = current_state;   //默认保持当前状态，避免组合逻辑产生锁存器
    dataout_next = dataout;         //默认保持当前输出，避免组合逻辑产生锁存器

    case(current_state)

        S_BUFFER: //状态1：缓冲/空闲状态
        begin
            next_state   = S_READY;     //缓冲结束后，无条件转移到就绪状态
            dataout_next = 4'b0000;     //缓冲状态下，输出数据清零
        end

        S_READY: //状态2：就绪状态
        begin
            next_state   = S_COMP;      //比较器准备完成后，无条件转移到比较状态
            dataout_next = 4'b0000;     //就绪状态下，输出数据保持为0
        end

        S_COMP: //状态3：比较状态
        begin
            next_state = S_COMP;        //持续停留在比较状态，连续进行数据比较

            if(dataA >= dataB)          //当dataA大于或等于dataB时
            begin
                dataout_next = dataA;   //输出dataA
            end
            else                        //当dataA小于dataB时
            begin
                dataout_next = dataB;   //输出dataB
            end
        end

        default: //错误状态/非法状态
        begin
            next_state   = S_BUFFER;    //若状态机进入非法状态，则无条件返回缓冲/空闲状态
            dataout_next = 4'b0000;     //错误状态下，输出数据清零
        end

    endcase
end

/**********************状态机第二段：与状态机直接关联的时序逻辑**********************/

always @(posedge clock or negedge reset)
begin
    if(!reset) //复位时
    begin
        dataout <= 4'b0000;             //输出数据寄存器清零
    end
    else //复位结束后
    begin
        dataout <= dataout_next;        //在时钟上升沿更新比较结果
    end
end

/**********************************************************/

endmodule