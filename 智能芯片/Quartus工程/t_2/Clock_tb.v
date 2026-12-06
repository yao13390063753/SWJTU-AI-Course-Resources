`timescale 1ms / 1us
// 1ms 时基：非常适合你这种 100Hz 的设计

module Clock_tb;

    // ========================
    // 1. 时钟 & 复位
    // ========================
    reg clk;
    reg rst_n;

    // 100Hz 时钟 -> 10ms 一个周期
    initial clk = 0;
    always #5 clk = ~clk;   // 5ms 翻转一次 → 10ms 周期 → 100Hz

    // ========================
    // 2. 按键输入
    // ========================
    reg key_mode_raw;     // 模式切换键
    reg key_id_raw;       // ID 切换键

    // ========================
    // 3. DUT 输出（只列关键的）
    // ========================
    wire beep;
    wire [2:0] mode;
    wire [1:0] IDindex;

    wire [3:0] Y;
    wire [2:0] SEL;

    // ========================
    // 4. 实例化你写的模块
    // ⚠️ 模块名请和你顶层模块名一致
    // ========================
    t_2 u_Clock (
        .clk        (clk),
        .rst_n      (rst_n),

        .Key_mode   (key_mode_raw),
        .Key_id     (key_id_raw),

        .beep       (beep),

        .mode       (mode),
        .IDindex    (IDindex),

        .Y          (Y),
        .SEL        (SEL)
    );

    // ========================
    // 5. 仿真流程
    // ========================
    initial begin
        // 初始状态
        rst_n        = 0;
        key_mode_raw = 1;
        key_id_raw   = 1;

        // 保持复位一段时间
        #50;
        rst_n = 1;

        // ========================
        // 切换模式
        // ========================
        #100;
        press_key_mode();

        #200;
        press_key_mode();

        #200;
        press_key_mode();

        // ========================
        // 切换 ID
        // ========================
        #200;
        press_key_id();

        #200;
        press_key_id();

        // ========================
        // 长时间运行，观察蜂鸣器
        // ========================
        #5000;

        $stop;
    end

    // ========================
    // 6. 按键仿真 task（含抖动）
    // ========================
    task press_key_mode;
        begin
            // 模拟抖动
            key_mode_raw = 0; #10;
            key_mode_raw = 1; #10;
            key_mode_raw = 0; #10;
            key_mode_raw = 1; #10;

            // 稳定按下
            key_mode_raw = 0;
            #100;
            key_mode_raw = 1;
        end
    endtask

    task press_key_id;
        begin
            key_id_raw = 0; #10;
            key_id_raw = 1; #10;
            key_id_raw = 0; #10;
            key_id_raw = 1; #10;

            key_id_raw = 0;
            #100;
            key_id_raw = 1;
        end
    endtask

endmodule