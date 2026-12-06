//输入codein（接计数器Q），输出codeout（接LED）
module yqh_5407_3_decoderled(
    input [2:0] codein,    // 输入：计数器的Q[2:0]
    output reg [6:0] codeout// 输出：控制7个LED（LED16-10）
);


always @(*) begin  
    case (codein)
        3'd0: codeout = 7'b1111100;  // t0
        3'd1: codeout = 7'b0111110;  // t1
        3'd2: codeout = 7'b0011111;  // t2
        3'd3: codeout = 7'b0001111;  // t3
        3'd4: codeout = 7'b0000111;  // t4
        3'd5: codeout = 7'b0000011;  // t5
        3'd6: codeout = 7'b0000001;  // t6
        default: codeout = 7'b0000000; 
    endcase
end

endmodule