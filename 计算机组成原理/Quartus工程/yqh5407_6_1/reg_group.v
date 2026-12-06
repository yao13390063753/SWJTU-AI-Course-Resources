module reg_group (
    input        clk,
    input        rst_n,

    input  [7:0] Data,
    input  [7:0] F,
    input        Sin,

    input        WrEn,
    input  [1:0] WrReg,
    input        WrPC,

    input        Sout,
    input  [1:0] RS,

    input  [1:0] Disp_Reg_Sel,

    output reg [7:0] Bus_out,
    output reg [7:0] Disp_Reg_Data,
    output     [7:0] PC_Data
);

    reg [7:0] R0;
    reg [7:0] R1;
    reg [7:0] R2;
    reg [7:0] R3;
    reg [7:0] PC;

    wire [7:0] write_data;

    // Sin = 0：写外部 Data
    // Sin = 1：写 ALU 输出 F
    assign write_data = (Sin == 1'b0) ? Data : F;

    assign PC_Data = PC;

    // 写寄存器组 / PC
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            R0 <= 8'b0000_0000;
            R1 <= 8'b0000_0000;
            R2 <= 8'b0000_0000;
            R3 <= 8'b0000_0000;
            PC <= 8'b0000_0000;
        end
        else if (WrEn) begin
            if (WrPC) begin
                PC <= write_data;
            end
            else begin
                case (WrReg)
                    2'b00: R0 <= write_data;
                    2'b01: R1 <= write_data;
                    2'b10: R2 <= write_data;
                    2'b11: R3 <= write_data;
                    default: R0 <= write_data;
                endcase
            end
        end
    end

    // 输出到暂存器 A/B
    // Sout = 0：输出 R0~R3
    // Sout = 1：输出 PC
    always @(*) begin
        if (Sout == 1'b1) begin
            Bus_out = PC;
        end
        else begin
            case (RS)
                2'b00: Bus_out = R0;
                2'b01: Bus_out = R1;
                2'b10: Bus_out = R2;
                2'b11: Bus_out = R3;
                default: Bus_out = R0;
            endcase
        end
    end

    // 数码管左边两位显示哪个通用寄存器
    always @(*) begin
        case (Disp_Reg_Sel)
            2'b00: Disp_Reg_Data = R0;
            2'b01: Disp_Reg_Data = R1;
            2'b10: Disp_Reg_Data = R2;
            2'b11: Disp_Reg_Data = R3;
            default: Disp_Reg_Data = R0;
        endcase
    end

endmodule