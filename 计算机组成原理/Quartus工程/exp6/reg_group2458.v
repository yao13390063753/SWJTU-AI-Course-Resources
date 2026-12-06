module reg_group2458 (
    input             clk,
    input             rst_n,

    input             wr,
    input      [2:0]  addr,
    input             sin,

    input      [7:0]  data_in,
    input      [7:0]  alu_in,

    input             pc_inc,

    output reg [7:0]  qout,

    output reg [7:0]  r0,
    output reg [7:0]  r1,
    output reg [7:0]  r2,
    output reg [7:0]  r3,
    output reg [7:0]  pc
);

    wire [7:0] write_data;

    assign write_data = sin ? alu_in : data_in;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            r0 <= 8'h00;
            r1 <= 8'h00;
            r2 <= 8'h00;
            r3 <= 8'h00;
            pc <= 8'h00;
        end else begin
            if (pc_inc) begin
                pc <= pc + 8'd1;
            end

            if (wr) begin
                case (addr)
                    3'd0: r0 <= write_data;
                    3'd1: r1 <= write_data;
                    3'd2: r2 <= write_data;
                    3'd3: r3 <= write_data;
                    3'd4: pc <= write_data;
                    default: ;
                endcase
            end
        end
    end

    always @(*) begin
        case (addr)
            3'd0: qout = r0;
            3'd1: qout = r1;
            3'd2: qout = r2;
            3'd3: qout = r3;
            3'd4: qout = pc;
            default: qout = 8'h00;
        endcase
    end

endmodule