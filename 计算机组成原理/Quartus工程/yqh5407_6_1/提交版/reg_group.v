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
    output     [7:0] PC_Data,

    output [7:0] R0_out,
    output [7:0] R1_out,
    output [7:0] R2_out,
    output [7:0] R3_out
);

    reg [7:0] R0;
    reg [7:0] R1;
    reg [7:0] R2;
    reg [7:0] R3;
    reg [7:0] PC;

    wire [7:0] write_data;

    assign write_data = (Sin == 1'b0) ? Data : F;

    assign PC_Data = PC;

    assign R0_out = R0;
    assign R1_out = R1;
    assign R2_out = R2;
    assign R3_out = R3;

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