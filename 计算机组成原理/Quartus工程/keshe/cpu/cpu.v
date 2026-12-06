module cpu(
    input reset,                  // 低电平复位
    input clock,

    input  [7:0]  M_data_in,      // 来自存储器 q
    output        write_read,     // 0读，1写
    output [11:0] M_address,      // 地址总线
    output [7:0]  M_data_out,     // 写入存储器的数据
    output        overflow
);

    reg [11:0] PC;
    reg [11:0] MAR;
    reg [15:0] IR;
    reg [7:0]  MDR;
    reg [7:0]  A;

    reg [7:0] R0;
    reg [7:0] R1;
    reg [7:0] R2;
    reg [7:0] R3;

    reg ov;

    reg [2:0] state;

    localparam ST_0 = 3'd0;
    localparam ST_1 = 3'd1;
    localparam ST_2 = 3'd2;
    localparam ST_3 = 3'd3;
    localparam ST_4 = 3'd4;

    wire [3:0] OP;
    wire [1:0] Rx;
    wire [1:0] Ry;

    assign OP = IR[15:12];
    assign Rx = IR[11:10];
    assign Ry = IR[9:8];

    assign M_address  = MAR;
    assign M_data_out = MDR;
    assign overflow   = ov;

    // 只有 Write 指令在 ST_3 状态写存储器，其余时间读
    assign write_read = (state == ST_3 && OP == 4'b1110) ? 1'b1 : 1'b0;

    function [7:0] read_reg;
        input [1:0] sel;
        begin
            case(sel)
                2'b00: read_reg = R0;
                2'b01: read_reg = R1;
                2'b10: read_reg = R2;
                2'b11: read_reg = R3;
                default: read_reg = 8'h00;
            endcase
        end
    endfunction

    task write_reg;
        input [1:0] sel;
        input [7:0] value;
        begin
            case(sel)
                2'b00: R0 <= value;
                2'b01: R1 <= value;
                2'b10: R2 <= value;
                2'b11: R3 <= value;
            endcase
        end
    endtask

    reg [7:0] x;
    reg [7:0] y;
    reg [8:0] temp9;
    reg [11:0] addr12;

    always @(posedge clock or negedge reset) begin
        if(reset == 1'b0) begin
            state <= ST_0;

            PC  <= 12'h000;
            MAR <= 12'h000;
            IR  <= 16'h0000;
            MDR <= 8'h00;
            A   <= 8'h00;

            R0 <= 8'h00;
            R1 <= 8'h00;
            R2 <= 8'h00;
            R3 <= 8'h00;

            ov <= 1'b0;
        end
        else begin
            case(state)

                // ST_0：取指令第 1 字节
                ST_0: begin
                    IR[15:8] <= M_data_in;
                    IR[7:0]  <= 8'h00;

                    PC  <= PC + 12'd1;
                    MAR <= PC + 12'd1;

                    // M_data_in[1:0] 对应 Ry
                    A <= read_reg(M_data_in[1:0]);

                    state <= ST_1;
                end

                // ST_1：执行单字节指令，或者进入双字节指令后续状态
                ST_1: begin
                    ov <= 1'b0;

                    case(OP)

                        4'b0000: begin
                            // Idle
                            state <= ST_0;
                        end

                        4'b0001: begin
                            // Load Data: R0 <- I
                            R0 <= {4'b0000, IR[11:8]};
                            state <= ST_0;
                        end

                        4'b0010: begin
                            // Move Rx, Ry: Rx <- Ry
                            write_reg(Rx, A);
                            state <= ST_0;
                        end

                        4'b0011: begin
                            // Add Rx, Ry: Rx <- Rx + Ry
                            x = read_reg(Rx);
                            y = A;
                            temp9 = {x[7], x} + {y[7], y};
                            write_reg(Rx, temp9[7:0]);

                            if((x[7] == y[7]) && (temp9[7] != x[7]))
                                ov <= 1'b1;
                            else
                                ov <= 1'b0;

                            state <= ST_0;
                        end

                        4'b0100: begin
                            // Sub Rx, Ry: Rx <- Rx - Ry
                            x = read_reg(Rx);
                            y = A;
                            temp9 = {x[7], x} - {y[7], y};
                            write_reg(Rx, temp9[7:0]);

                            if((x[7] != y[7]) && (temp9[7] != x[7]))
                                ov <= 1'b1;
                            else
                                ov <= 1'b0;

                            state <= ST_0;
                        end

                        4'b0101: begin
                            // AND Rx, Ry
                            write_reg(Rx, read_reg(Rx) & A);
                            state <= ST_0;
                        end

                        4'b0110: begin
                            // OR Rx, Ry
                            write_reg(Rx, read_reg(Rx) | A);
                            state <= ST_0;
                        end

                        4'b0111: begin
                            // XOR Rx, Ry
                            write_reg(Rx, read_reg(Rx) ^ A);
                            state <= ST_0;
                        end

                        4'b1000: begin
                            // Shr Rx：逻辑右移
                            x = read_reg(Rx);
                            write_reg(Rx, {1'b0, x[7:1]});
                            state <= ST_0;
                        end

                        4'b1001: begin
                            // Shl Rx：逻辑左移
                            x = read_reg(Rx);
                            write_reg(Rx, {x[6:0], 1'b0});
                            state <= ST_0;
                        end

                        4'b1010: begin
                            // Swap Rx, Ry 第一步：Ry <- Rx
                            write_reg(Ry, read_reg(Rx));
                            state <= ST_2;
                        end

                        4'b1011,
                        4'b1100,
                        4'b1101,
                        4'b1110: begin
                            // Jmp / Jz / Read / Write 都需要读取第 2 字节
                            state <= ST_2;
                        end

                        4'b1111: begin
                            // Stop：PC 保持，停在当前状态
                            state <= ST_1;
                        end

                        default: begin
                            state <= ST_0;
                        end

                    endcase
                end

                // ST_2：Swap 第二步，或者读取双字节指令的第 2 字节
                ST_2: begin
                    if(OP == 4'b1010) begin
                        // Swap 第二步：Rx <- A，其中 A 保存了原 Ry
                        write_reg(Rx, A);
                        state <= ST_0;
                    end
                    else begin
                        IR[7:0] <= M_data_in;
                        PC <= PC + 12'd1;

                        addr12 = {IR[11:8], M_data_in};

                        if(OP == 4'b1100) begin
                            // Jz Addr
                            if(R0 == 8'h00)
                                MAR <= addr12;
                            else
                                MAR <= PC + 12'd1;
                        end
                        else begin
                            MAR <= addr12;
                        end

                        if(OP == 4'b1110) begin
                            // Write Addr，先把 R0 放入 MDR
                            MDR <= R0;
                        end

                        state <= ST_3;
                    end
                end

                // ST_3：跳转 / 读写内存
                ST_3: begin
                    case(OP)

                        4'b1011: begin
                            // Jmp Addr
                            PC <= IR[11:0];
                            MAR <= IR[11:0];
                            state <= ST_0;
                        end

                        4'b1100: begin
                            // Jz Addr
                            if(R0 == 8'h00) begin
                                PC <= IR[11:0];
                                MAR <= IR[11:0];
                            end
                            state <= ST_0;
                        end

                        4'b1101: begin
                            // Read Addr
                            // 此时 MAR 已经是要读的数据地址
                            state <= ST_4;
                        end

                        4'b1110: begin
                            // Write Addr
                            // 此时 write_read=1，MAR 是写地址，MDR 是写数据
                            state <= ST_4;
                        end

                        default: begin
                            state <= ST_0;
                        end

                    endcase
                end

                // ST_4：Read 把内存数据送 R0；Write 后回到取指
                ST_4: begin
                    if(OP == 4'b1101) begin
                        R0 <= M_data_in;
                    end

                    MAR <= PC;
                    state <= ST_0;
                end

                default: begin
                    state <= ST_0;
                end

            endcase
        end
    end

endmodule