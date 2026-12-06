module disp_data_sel5407(
    input  [2:0] sel,
    output reg [3:0] data
);

always @(*) begin
    case(sel)
        3'd0: data = 4'd1;
        3'd1: data = 4'd2;
        3'd2: data = 4'd3;
        3'd3: data = 4'd4;
        3'd4: data = 4'd5;
        3'd5: data = 4'd6;
        3'd6: data = 4'd7;
        3'd7: data = 4'd8;
        default: data = 4'd0;
    endcase
end

endmodule