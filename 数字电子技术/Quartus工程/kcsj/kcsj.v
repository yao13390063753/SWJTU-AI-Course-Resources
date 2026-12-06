module kcsj(
    input  wire        clk_50M,
    input  wire        clear_raw,
    input  wire        start_raw,
    input  wire        stop_raw,
    input  wire        key3_raw,
    input  wire        key4_raw,
    input  wire        key5_raw,
    input  wire        key6_raw,
    input  wire        key8_raw,
    input  wire        rst_raw,

    output wire [7:0]  DIG,
    output wire [7:0]  codeout,

    output wire        LED_start,
    output wire        LED_InRuning,
    output wire [8:0]  LED_FLOW,

    output wire        buzzer_out
	 
	
);

    // =====================================================
    // 按键去抖（低电平有效）
    // =====================================================
    wire clear_f, start_f, stop_f, k3_f, k4_f, k5_f, k6_f, k8_f, rst_f;
    KeyDebounce db0(.clk(clk_50M), .key_in(clear_raw), .key_out(clear_f));
    KeyDebounce db1(.clk(clk_50M), .key_in(start_raw), .key_out(start_f));
    KeyDebounce db2(.clk(clk_50M), .key_in(stop_raw ), .key_out(stop_f));
    KeyDebounce db3(.clk(clk_50M), .key_in(key3_raw ), .key_out(k3_f));
    KeyDebounce db4(.clk(clk_50M), .key_in(key4_raw ), .key_out(k4_f));
    KeyDebounce db5(.clk(clk_50M), .key_in(key5_raw ), .key_out(k5_f));
    KeyDebounce db6(.clk(clk_50M), .key_in(key6_raw ), .key_out(k6_f));
    KeyDebounce db7(.clk(clk_50M), .key_in(key8_raw ), .key_out(k8_f));
    KeyDebounce db8(.clk(clk_50M), .key_in(rst_raw  ), .key_out(rst_f));

    wire clear_p = ~clear_f;
    wire start_p = ~start_f;
    wire stop_p  = ~stop_f;
    wire k3_p    = ~k3_f;
    wire k4_p    = ~k4_f;
    wire k5_p    = ~k5_f;
    wire k6_p    = ~k6_f;
    wire k8_p    = ~k8_f;
    wire rst_p   = ~rst_f;

    // =====================================================
    // 上升沿检测（按下瞬间）
    // =====================================================
    reg clear_d, k3_d, k4_d, k5_d, k6_d, k8_d, rst_d;
    always @(posedge clk_50M) begin
        clear_d <= clear_p;
        k3_d    <= k3_p;
        k4_d    <= k4_p;
        k5_d    <= k5_p;
        k6_d    <= k6_p;
        k8_d    <= k8_p;
        rst_d   <= rst_p;
    end

    wire clear_rise = clear_p & ~clear_d;
    wire k3_rise    = k3_p    & ~k3_d;
    wire k4_rise    = k4_p    & ~k4_d;
    wire k5_rise    = k5_p    & ~k5_d;
    wire k6_rise    = k6_p    & ~k6_d;
    wire k8_rise    = k8_p    & ~k8_d;
    wire rst_rise   = rst_p   & ~rst_d;

    // =====================================================
    // MainLogic / Counter
    // =====================================================
    wire [1:0] CounterFlag;
    wire ErrorFlag;
    wire LED_start_ml, LED_InRuning_ml;
    wire BuzzerEn, BuzzerErr;
	 
	 wire music_en;
	wire [1:0] music_sel;
	wire music_buz;

    MainLogic ML(
        .clk_50M(clk_50M),
        .clear(clear_p),
        .start(start_p),
        .stop(stop_p),
        .CounterFlag(CounterFlag),
        .ErrorFlag(ErrorFlag),
        .LED(LED_start_ml),
        .LED_InRuning(LED_InRuning_ml),
        .BuzzerEn(BuzzerEn),
        .BuzzerErr(BuzzerErr)
    );

    wire [13:0] CounterOut;
    Counter C(
        .clk_50M(clk_50M),
        .CounterFlag(CounterFlag),
        .CounterOut(CounterOut)
    );

    assign LED_start    = LED_start_ml;
    assign LED_InRuning = LED_InRuning_ml;

    // =====================================================
    // ★ 蜂鸣器：错误锁存（关键修正点）
    // =====================================================
    reg buzzer_err_latch;

    always @(posedge clk_50M) begin
        if (clear_rise)
            buzzer_err_latch <= 1'b0;
        else if (ErrorFlag)
            buzzer_err_latch <= 1'b1;
    end

    reg [15:0] buz_cnt = 16'd0;
reg        buz_sq  = 1'b0;

always @(posedge clk_50M) begin
    if (buzzer_err_latch) begin
        if (buz_cnt == 16'd12499) begin   // 50MHz/(2*12500)=2kHz
            buz_cnt <= 16'd0;
            buz_sq  <= ~buz_sq;
        end else begin
            buz_cnt <= buz_cnt + 1'b1;
        end
    end else begin
        buz_cnt <= 16'd0;
        buz_sq  <= 1'b0;
    end
end

assign buzzer_out = music_en ? music_buz : buz_sq;


    // =====================================================
    // STOP 事件
    // =====================================================
    reg [1:0] CF_d;
    always @(posedge clk_50M) CF_d <= CounterFlag;
    wire stop_event = (CF_d == 2'b10) && (CounterFlag == 2'b01);

    // =====================================================
    // ★ 双人模式（与你原版一致）
    // =====================================================
    reg        duel_mode = 1'b0;
    reg [2:0]  duel_state = 3'd0;

    reg [13:0] p1_time = 14'd0, p2_time = 14'd0;
    reg [3:0]  p1_score = 4'd0, p2_score = 4'd0;

    localparam DM_IDLE     = 3'd0,
               DM_P1_READY = 3'd1,
               DM_P2_READY = 3'd4,
               DM_RESULT   = 3'd6,
               DM_SCORE    = 3'd7;

    always @(posedge clk_50M) begin
        if (rst_rise) begin
            duel_mode  <= 1'b0;
            duel_state <= DM_IDLE;
            p1_time    <= 14'd0;
            p2_time    <= 14'd0;
            p1_score   <= 4'd0;
            p2_score   <= 4'd0;
        end
        else if (k5_rise) begin
            duel_mode  <= ~duel_mode;
            duel_state <= DM_P1_READY;
            p1_time    <= 14'd0;
            p2_time    <= 14'd0;
        end
        else if (!duel_mode) begin
            duel_state <= DM_IDLE;
        end
        else begin
            if (k6_rise) begin
                if      (duel_state == DM_P1_READY) duel_state <= DM_P2_READY;
                else if (duel_state == DM_P2_READY) duel_state <= DM_SCORE;
                else if (duel_state == DM_SCORE)    duel_state <= DM_P1_READY;
            end

            if (k8_rise) begin
                if      (duel_state == DM_SCORE)  duel_state <= DM_RESULT;
                else if (duel_state == DM_RESULT) duel_state <= DM_SCORE;
            end

            if (stop_event && duel_state == DM_P1_READY && !ErrorFlag && CounterOut != 0)
                p1_time <= CounterOut;

            if (stop_event && duel_state == DM_P2_READY && !ErrorFlag && CounterOut != 0) begin
                p2_time <= CounterOut;
                if (p1_time != 0) begin
                    if      (p1_time < CounterOut) p1_score <= p1_score + 1'b1;
                    else if (CounterOut < p1_time) p2_score <= p2_score + 1'b1;
                end
            end
        end
    end

    // =====================================================
    // ★ 单人 Best + 排序 History（与你原版一致）
    // =====================================================
    reg [13:0] best_value = 14'd9999;
    reg        best_valid = 1'b0;
    reg        best_mode  = 1'b0;

    reg [13:0] history [0:9];
    reg [3:0]  history_index = 4'd0;
    reg        history_mode  = 1'b0;

    integer i;
    integer pos;

    always @(posedge clk_50M) begin
        if (rst_rise) begin
            best_value    <= 14'd9999;
            best_valid    <= 1'b0;
            best_mode     <= 1'b0;
            history_mode  <= 1'b0;
            history_index <= 4'd0;
            for (i = 0; i < 10; i = i + 1)
                history[i] <= 14'd0;
        end
        else if (!duel_mode) begin
            if (clear_rise) begin
                best_mode     <= 1'b0;
                history_mode  <= 1'b0;
                history_index <= 4'd0;
            end

            if (k3_rise) begin
                best_mode    <= ~best_mode;
                history_mode <= 1'b0;
            end

            if (k4_rise) begin
                if (!history_mode) begin
                    history_mode  <= 1'b1;
                    best_mode     <= 1'b0;
                    history_index <= 4'd0;
                end else
                    history_index <= (history_index == 9) ? 0 : history_index + 1'b1;
            end

            if (stop_event && !ErrorFlag && CounterOut != 0) begin
                if (!best_valid || CounterOut < best_value) begin
                    best_value <= CounterOut;
                    best_valid <= 1'b1;
                end

                pos = 10;
                for (i = 0; i < 10; i = i + 1)
                    if (pos == 10 && (history[i] == 0 || CounterOut < history[i]))
                        pos = i;

                if (pos < 10) begin
                    for (i = 9; i >= 1; i = i - 1)
                        if (i > pos)
                            history[i] <= history[i-1];
                    history[pos] <= CounterOut;
                end
            end
        end
    end

    // =====================================================
    // 显示选择
    // =====================================================
    reg [13:0] disp;
    reg        disp_E;

    always @(*) begin
        if (duel_mode) begin
            disp   = CounterOut;
            disp_E = ErrorFlag;
        end else if (best_mode) begin
            disp   = best_valid ? best_value : 0;
            disp_E = 0;
        end else if (history_mode) begin
            disp   = history[history_index];
            disp_E = 0;
        end else begin
            disp   = CounterOut;
            disp_E = ErrorFlag;
        end
    end
	assign music_en  = duel_mode && duel_state == DM_RESULT;
	assign music_sel = (p1_score > p2_score) ? 2'b01 :
                   (p2_score > p1_score) ? 2'b10 : 2'b00;
	MusicBuzzer MB(
    .clk_50M(clk_50M),
    .en(music_en),
    .song(music_sel),
    .buz(music_buz)
);

    // =====================================================
    // 流水灯
    // =====================================================
    LedFlow9 FLOW(
        .clk_50M(clk_50M),
        .en(duel_mode && duel_state == DM_RESULT),
        .led(LED_FLOW)
    );

    // =====================================================
    // 数码管
    // =====================================================
    DynamicScanTubes DST(
        .clk_50M(clk_50M),
        .data_in(disp),
        .ErrorFlag(disp_E),
        .duel_mode(duel_mode),
        .duel_state(duel_state),
        .p1_score(p1_score),
        .p2_score(p2_score),
        .seg(codeout),
        .dig(DIG)
    );

endmodule
