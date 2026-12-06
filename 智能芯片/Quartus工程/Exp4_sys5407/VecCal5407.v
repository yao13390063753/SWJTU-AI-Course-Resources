module VecCalc5407 (
    input              clk,
    input              rst_n,
    input              datain_valid,
    input      [7:0]   datain,

    output reg         wait_datain,
    output             dataout_valid,
    output     [15:0]  dataout
);

    /******************** 状态机参数 ********************/
    parameter IDLE       = 5'b0_0001; // 空闲
    parameter READY      = 5'b0_0010; // 准备接收数据
    parameter WR_DAT_RAM = 5'b0_0100; // 写输入数据RAM
    parameter MULT_ADD   = 5'b0_1000; // 向量乘加
    parameter DAT_OUT    = 5'b1_0000; // 输出结果

    reg [4:0] state;

    /******************** 内部信号定义 ********************/
    reg         delay_datain_valid;
    reg  [7:0]  delay_datain;

    reg  [2:0]  addr_wrDatRAM;
    reg         wrDatRAM_en;
    reg  [2:0]  addr_DatRAM;
    reg  [15:0] DatRAM_din;

    reg  [4:0]  cnt_rdDatRAM;
    reg         rdDatRAM_en;
    reg         delay_rdDatRAM_en;

    reg  [1:0]  addr_ConvCore;
    reg  [1:0]  delay_addr_ConvCore [0:1];

    reg  [2:0]  addr_rdDatRAM;
    reg         DatRAMdout_valid;
    reg         delay_DatRAMdout_valid;

    reg         rdConvCore_en;

    reg         sel_wrVecResult;
    reg  [15:0] VecResult [0:1];

    reg  [2:0]  addr_TempRAM;
    reg         wrTempRAM_en;
    reg         rdTempRAM_en;
    reg         delay_rdTempRAM_en [0:1];

    reg         delay_dataout_valid;

    wire [15:0] DatRAM_dout;
    wire [15:0] ConvCore_dout;
    wire [15:0] conv_result;
    wire [15:0] TempRAM_dout;

    /******************** 子模块例化 ********************/
    // 输入数据RAM
    inchip_RAM data_ram (
        .aclr    (!rst_n),
        .address (addr_DatRAM),
        .clock   (clk),
        .data    (DatRAM_din),
        .rden    (rdDatRAM_en),
        .wren    (wrDatRAM_en),
        .q       (DatRAM_dout)
    );

    // 仿卷积核
    ConvCore conv_core (
        .clk        (clk),
        .rst_n      (rst_n),
        .address    (delay_addr_ConvCore[1]),
        .dataout_en (rdConvCore_en),
        .dataout    (ConvCore_dout)
    );

    // 结果暂存RAM
    inchip_RAM temp_ram (
        .aclr    (!rst_n),
        .address (addr_TempRAM),
        .clock   (clk),
        .data    (conv_result),
        .rden    (rdTempRAM_en),
        .wren    (wrTempRAM_en),
        .q       (TempRAM_dout)
    );

    /******************** 状态机第一段：状态转移 ********************/
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
        end
        else begin
            case (state)
                IDLE: begin
                    if (addr_wrDatRAM == 3'b110)
                        state <= READY;
                end

                READY: begin
                    if (datain_valid && !delay_datain_valid)
                        state <= WR_DAT_RAM;
                end

                WR_DAT_RAM: begin
                    if (addr_wrDatRAM == 3'b110)
                        state <= MULT_ADD;
                end

                MULT_ADD: begin
                    if (!DatRAMdout_valid && delay_DatRAMdout_valid)
                        state <= DAT_OUT;
                end

                DAT_OUT: begin
                    if (!dataout_valid && delay_dataout_valid)
                        state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end

    /******************** 状态机第二段：时序逻辑 ********************/
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wait_datain    <= 1'b0;
            addr_wrDatRAM  <= 3'b001;
            cnt_rdDatRAM   <= 5'b0_0000;
            rdDatRAM_en    <= 1'b0;
            addr_ConvCore  <= 2'b00;
            addr_rdDatRAM  <= 3'b000;
            sel_wrVecResult<= 1'b0;
            addr_TempRAM   <= 3'b000;
            wrTempRAM_en   <= 1'b0;
            rdTempRAM_en   <= 1'b0;
        end
        else begin
            case (state)
                IDLE: begin
                    wait_datain <= 1'b0;

                    if (addr_wrDatRAM < 3'b110)
                        addr_wrDatRAM <= addr_wrDatRAM + 3'b001;
                    else
                        addr_wrDatRAM <= 3'b001;

                    cnt_rdDatRAM    <= 5'b0_0000;
                    rdDatRAM_en     <= 1'b0;
                    addr_ConvCore   <= 2'b00;
                    addr_rdDatRAM   <= 3'b000;
                    sel_wrVecResult <= 1'b0;
                    addr_TempRAM    <= 3'b000;
                    wrTempRAM_en    <= 1'b0;
                    rdTempRAM_en    <= 1'b0;
                end

                READY: begin
                    wait_datain     <= 1'b1;
                    addr_wrDatRAM   <= 3'b001;
                    cnt_rdDatRAM    <= 5'b0_0000;
                    rdDatRAM_en     <= 1'b0;
                    addr_ConvCore   <= 2'b00;
                    addr_rdDatRAM   <= 3'b000;
                    sel_wrVecResult <= 1'b0;
                    addr_TempRAM    <= 3'b000;
                    wrTempRAM_en    <= 1'b0;
                    rdTempRAM_en    <= 1'b0;
                end

                WR_DAT_RAM: begin
                    wait_datain <= 1'b0;

                    if (addr_wrDatRAM < 3'b110)
                        addr_wrDatRAM <= addr_wrDatRAM + 3'b001;

                    cnt_rdDatRAM    <= 5'b0_0001;
                    rdDatRAM_en     <= 1'b0;
                    addr_ConvCore   <= 2'b00;
                    addr_rdDatRAM   <= 3'b000;
                    sel_wrVecResult <= 1'b0;
                    addr_TempRAM    <= 3'b000;
                    wrTempRAM_en    <= 1'b0;
                    rdTempRAM_en    <= 1'b0;
                end

                MULT_ADD: begin
                    wait_datain   <= 1'b0;
                    addr_wrDatRAM <= 3'b001;

                    if ((cnt_rdDatRAM > 5'b0_0000) && (cnt_rdDatRAM < 5'b1_0011))
                        cnt_rdDatRAM <= cnt_rdDatRAM + 5'b0_0001;

                    if ((cnt_rdDatRAM > 5'b0_0000) && (cnt_rdDatRAM < 5'b1_0011))
                        rdDatRAM_en <= 1'b1;
                    else
                        rdDatRAM_en <= 1'b0;

                    if (rdDatRAM_en && (addr_ConvCore < 2'b10))
                        addr_ConvCore <= addr_ConvCore + 2'b01;
                    else
                        addr_ConvCore <= 2'b00;

                    if (rdDatRAM_en && (addr_ConvCore < 2'b10))
                        addr_rdDatRAM <= addr_rdDatRAM + 3'b001;
                    else if (addr_ConvCore == 2'b10)
                        addr_rdDatRAM <= addr_rdDatRAM - 3'b001;

                    if (addr_ConvCore == 2'b01)
                        sel_wrVecResult <= ~sel_wrVecResult;

                    if (delay_addr_ConvCore[1] == 2'b10)
                        addr_TempRAM <= addr_TempRAM + 3'b001;
                    else if (addr_TempRAM == 3'b110)
                        addr_TempRAM <= 3'b000;

                    if (delay_addr_ConvCore[1] == 2'b10)
                        wrTempRAM_en <= 1'b1;
                    else
                        wrTempRAM_en <= 1'b0;

                    rdTempRAM_en <= 1'b0;
                end

                DAT_OUT: begin
                    wait_datain     <= 1'b0;
                    addr_wrDatRAM   <= 3'b001;
                    cnt_rdDatRAM    <= 5'b0_0000;
                    rdDatRAM_en     <= 1'b0;
                    addr_ConvCore   <= 2'b00;
                    addr_rdDatRAM   <= 3'b000;
                    sel_wrVecResult <= 1'b0;

                    if ((addr_TempRAM >= 3'b000) && (addr_TempRAM < 3'b110))
                        addr_TempRAM <= addr_TempRAM + 3'b001;

                    wrTempRAM_en <= 1'b0;

                    if ((addr_TempRAM >= 3'b000) && (addr_TempRAM < 3'b110))
                        rdTempRAM_en <= 1'b1;
                    else
                        rdTempRAM_en <= 1'b0;
                end

                default: begin
                    wait_datain     <= 1'b0;
                    addr_wrDatRAM   <= 3'b001;
                    cnt_rdDatRAM    <= 5'b0_0000;
                    rdDatRAM_en     <= 1'b0;
                    addr_ConvCore   <= 2'b00;
                    addr_rdDatRAM   <= 3'b000;
                    sel_wrVecResult <= 1'b0;
                    addr_TempRAM    <= 3'b000;
                    wrTempRAM_en    <= 1'b0;
                    rdTempRAM_en    <= 1'b0;
                end
            endcase
        end
    end

    /******************** 状态机第二段：组合逻辑 ********************/
    always @(*) begin
        case (state)
            IDLE: begin
                wrDatRAM_en  = 1'b1;
                addr_DatRAM  = addr_wrDatRAM;
                DatRAM_din   = 16'b0000_0000_0000_0000;
                rdConvCore_en= 1'b0;
            end

            READY: begin
                wrDatRAM_en  = 1'b0;
                addr_DatRAM  = 3'b000;
                DatRAM_din   = 16'b0000_0000_0000_0000;
                rdConvCore_en= 1'b0;
            end

            WR_DAT_RAM: begin
                wrDatRAM_en  = delay_datain_valid;
                DatRAM_din   = {8'b0000_0000, delay_datain};
                addr_DatRAM  = addr_wrDatRAM;
                rdConvCore_en= 1'b0;
            end

            MULT_ADD: begin
                wrDatRAM_en  = 1'b0;
                addr_DatRAM  = addr_rdDatRAM;
                DatRAM_din   = 16'b0000_0000_0000_0000;
                rdConvCore_en= DatRAMdout_valid;
            end

            DAT_OUT: begin
                wrDatRAM_en  = 1'b0;
                addr_DatRAM  = 3'b000;
                DatRAM_din   = 16'b0000_0000_0000_0000;
                rdConvCore_en= 1'b0;
            end

            default: begin
                wrDatRAM_en  = 1'b0;
                addr_DatRAM  = 3'b000;
                DatRAM_din   = 16'b0000_0000_0000_0000;
                rdConvCore_en= 1'b0;
            end
        endcase
    end

    /******************** 其它辅助逻辑 ********************/
    // datain_valid 延迟1拍
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            delay_datain_valid <= 1'b0;
        else
            delay_datain_valid <= datain_valid;
    end

    // datain 延迟1拍
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            delay_datain <= 8'b0000_0000;
        else
            delay_datain <= datain;
    end

    // rdDatRAM_en 延迟2拍，生成 DatRAMdout_valid
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            delay_rdDatRAM_en <= 1'b0;
            DatRAMdout_valid  <= 1'b0;
        end
        else begin
            delay_rdDatRAM_en <= rdDatRAM_en;
            DatRAMdout_valid  <= delay_rdDatRAM_en;
        end
    end

    // addr_ConvCore 延迟2拍
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            delay_addr_ConvCore[0] <= 2'b00;
            delay_addr_ConvCore[1] <= 2'b00;
        end
        else begin
            delay_addr_ConvCore[0] <= addr_ConvCore;
            delay_addr_ConvCore[1] <= delay_addr_ConvCore[0];
        end
    end

    // 保存向量运算结果
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            VecResult[0] <= 16'b0000_0000_0000_0000;
            VecResult[1] <= 16'b0000_0000_0000_0000;
        end
        else if (sel_wrVecResult) begin
            VecResult[0] <= VecResult[0] + DatRAM_dout * ConvCore_dout;
            VecResult[1] <= 16'b0000_0000_0000_0000;
        end
        else begin
            VecResult[1] <= VecResult[1] + DatRAM_dout * ConvCore_dout;
            VecResult[0] <= 16'b0000_0000_0000_0000;
        end
    end

    // 根据地址奇偶选择当前结果
    assign conv_result = addr_TempRAM[0] ? VecResult[0] : VecResult[1];

    // DatRAMdout_valid 延迟1拍
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            delay_DatRAMdout_valid <= 1'b0;
        else
            delay_DatRAMdout_valid <= DatRAMdout_valid;
    end

    // rdTempRAM_en 延迟2拍
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            delay_rdTempRAM_en[0] <= 1'b0;
            delay_rdTempRAM_en[1] <= 1'b0;
        end
        else begin
            delay_rdTempRAM_en[0] <= rdTempRAM_en;
            delay_rdTempRAM_en[1] <= delay_rdTempRAM_en[0];
        end
    end

    // dataout_valid 延迟1拍
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            delay_dataout_valid <= 1'b0;
        else
            delay_dataout_valid <= dataout_valid;
    end

    /******************** 模块输出 ********************/
    assign dataout_valid = (state == DAT_OUT) ? delay_rdTempRAM_en[1] : 1'b0;
    assign dataout       = (state == DAT_OUT) ? TempRAM_dout : 16'b0000_0000_0000_0000;

endmodule