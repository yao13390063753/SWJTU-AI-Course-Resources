module controller_exec (
    input  wire [3:0] op,
    input  wire [1:0] rx,
    input  wire [1:0] ry,
    input  wire [1:0] rz,

    input  wire [7:0] rx_data,
    input  wire [7:0] ry_data,

    input  wire       exec_en,

    output reg        wr_en,
    output reg [1:0]  wr_addr,
    output reg [7:0]  wr_data
);

    always @(*) begin
        wr_en   = 1'b0;
        wr_addr = 2'b00;
        wr_data = 8'h00;

        if (exec_en) begin
            case (op)
                4'b0111: begin
                    // XOR Rz, Rx, Ry
                    // Rz <- Rx XOR Ry
                    wr_en   = 1'b1;
                    wr_addr = rz;
                    wr_data = rx_data ^ ry_data;
                end

                4'b1000: begin
                    // Shr Ry, Rx
                    // Ry <- Rx >> 1
                    wr_en   = 1'b1;
                    wr_addr = ry;
                    wr_data = rx_data >> 1;
                end

                default: begin
                    wr_en   = 1'b0;
                    wr_addr = 2'b00;
                    wr_data = 8'h00;
                end
            endcase
        end
    end

endmodule