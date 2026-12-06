// MainLogic.v
// 支持仿真模式（短等待），上板模式（长随机等待）

module MainLogic(
    input  wire        clk_50M,
    input  wire        clear,
    input  wire        start,
    input  wire        stop,

    output reg [1:0]   CounterFlag,
    output reg         ErrorFlag,
    output reg         LED,
    output reg         LED_InRuning,
    output reg         BuzzerEn,
    output reg         BuzzerErr
);

// 状态定义
localparam IDLE        = 3'd0;
localparam WAIT_RANDOM = 3'd1;
localparam TIMING      = 3'd2;
localparam STOPPED     = 3'd3;
localparam ERROR       = 3'd4;

reg [2:0] state, next_state;

// 按键上升沿检测
reg start_d, stop_d, clear_d;
wire start_rise = start & ~start_d;
wire stop_rise  = stop  & ~stop_d;
wire clear_rise = clear & ~clear_d;

// 随机数与等待计数
reg [31:0] RandomGen;
reg [31:0] RandomNum;
reg [31:0] wait_counter;

always @(posedge clk_50M) begin
    start_d <= start;
    stop_d  <= stop;
    clear_d <= clear;
    RandomGen <= RandomGen + 32'd1;
end

// 状态寄存器
always @(posedge clk_50M) begin
    if (clear_rise)
        state <= IDLE;
    else
        state <= next_state;
end

// 下一个状态逻辑
always @(*) begin
    next_state = state;
    case(state)
        IDLE: begin
            if (start_rise) next_state = WAIT_RANDOM;
        end
        WAIT_RANDOM: begin
            if (wait_counter >= RandomNum && RandomNum != 0)
                next_state = TIMING;
            else if (stop_rise)
                next_state = ERROR;
        end
        TIMING: begin
            if (stop_rise) next_state = STOPPED;
        end
        STOPPED: begin
            next_state = STOPPED;
        end
        ERROR: begin
            next_state = ERROR;
        end
    endcase
end

// 输出逻辑
always @(posedge clk_50M) begin
    if (clear_rise) begin
        CounterFlag   <= 0;
        ErrorFlag     <= 0;
        LED           <= 0;
        LED_InRuning  <= 0;
        BuzzerEn      <= 0;
        BuzzerErr     <= 0;
        RandomNum     <= 0;
        wait_counter  <= 0;
    end else begin
        case(state)

            IDLE: begin
                CounterFlag   <= 2'b00;
                LED           <= 0;
                LED_InRuning  <= 0;
                BuzzerEn      <= 0;
                BuzzerErr     <= 0;
                ErrorFlag     <= 0;
                RandomNum     <= 0;
                wait_counter  <= 0;
            end

            WAIT_RANDOM: begin
                LED_InRuning  <= 1;

                // ----------- 关键：仿真模式等待时间极短 ------------
                if (RandomNum == 0) begin
`ifdef SIM
                    RandomNum <= (RandomGen % 15) + 5;   // 仿真：等待 5~20 cycles
`else
                    RandomNum <= (RandomGen % 200_000_000) + 100_000_000; // 上板 2~6 秒
`endif
                end
                // ---------------------------------------------------

                wait_counter <= wait_counter + 1;
                CounterFlag <= 2'b00;
                BuzzerEn <= 0;
                BuzzerErr <= 0;

                // 犯规（提前按 stop）
                if (stop_rise) begin
                    ErrorFlag <= 1;
                    BuzzerErr <= 1;
                end
            end

            TIMING: begin
                CounterFlag <= 2'b10;
                LED <= 1;
                LED_InRuning <= 1;
                BuzzerEn <= 1;
                ErrorFlag <= 0;
            end

            STOPPED: begin
                CounterFlag <= 2'b01;
                LED_InRuning <= 0;
                BuzzerEn <= 0;
            end

            ERROR: begin
                CounterFlag <= 2'b01;
                LED <= 0;
                LED_InRuning <= 0;
                BuzzerEn <= 0;
                BuzzerErr <= 1;
                ErrorFlag <= 1;
            end
        endcase
    end
end

endmodule
