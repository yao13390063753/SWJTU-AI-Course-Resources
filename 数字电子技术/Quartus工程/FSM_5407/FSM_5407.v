module FSM_5407(
    input clk,
    input cr, // 高电平异步有效复位
    input A,
    input B
);
reg [1:0] current_state;
reg [1:0] next_state;
parameter S0 = 2'b00,S1 = 2'b01,S2 = 2'b11;
always @(*) begin
    next_state = current_state;
    case(current_state)
        S0: begin
            if(A == 1'b1)
                next_state = S1;
            else
                next_state = S0;
        end
        S1: begin
            if(B == 1'b0)
                next_state = S2;
            else
                next_state = S0;
        end
        S2: begin
            if(A&&B)
                next_state = S2;
            else
                next_state = S0;
        end
        default: next_state = S0;
    endcase
end
always @(posedge clk or posedge cr) begin
    if(cr) begin
        current_state <= S0;
    end
    else begin
        current_state <= next_state;
    end 
end
endmodule