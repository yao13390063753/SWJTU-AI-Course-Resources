module reg_file_4 (
    input  wire        clk,
    input  wire        rst_n,

    input  wire [1:0]  rd_addr_a,
    input  wire [1:0]  rd_addr_b,
    output reg  [7:0]  rd_data_a,
    output reg  [7:0]  rd_data_b,

    input  wire        wr_en,
    input  wire [1:0]  wr_addr,
    input  wire [7:0]  wr_data,

    output wire [7:0]  r1_data,
    output wire [7:0]  r2_data,
    output wire [7:0]  r3_data,
    output wire [7:0]  r4_data
);

    reg [7:0] R1;
    reg [7:0] R2;
    reg [7:0] R3;
    reg [7:0] R4;

    assign r1_data = R1;
    assign r2_data = R2;
    assign r3_data = R3;
    assign r4_data = R4;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            R1 <= 8'h00;
            R2 <= 8'h00;
            R3 <= 8'h00;
            R4 <= 8'h00;
        end else if (wr_en) begin
            case (wr_addr)
                2'b00: R1 <= wr_data;
                2'b01: R2 <= wr_data;
                2'b10: R3 <= wr_data;
                2'b11: R4 <= wr_data;
                default: ;
            endcase
        end
    end

    always @(*) begin
        case (rd_addr_a)
            2'b00: rd_data_a = R1;
            2'b01: rd_data_a = R2;
            2'b10: rd_data_a = R3;
            2'b11: rd_data_a = R4;
            default: rd_data_a = 8'h00;
        endcase
    end

    always @(*) begin
        case (rd_addr_b)
            2'b00: rd_data_b = R1;
            2'b01: rd_data_b = R2;
            2'b10: rd_data_b = R3;
            2'b11: rd_data_b = R4;
            default: rd_data_b = 8'h00;
        endcase
    end

endmodule