module yqh_5407_4(
    input clkin,
    input upd,     //1为加计数，0为减计数
    input clr,
    input load,   //置数低有效
    input [3:0] data,
    input en,
    output reg CO,
    output reg [3:0] Q
);

always@(posedge clkin or negedge clr) begin
    if(!clr) begin
        Q <= 4'b1;
        CO <= 1'b0;
    end else begin
        if(!load) begin
            Q <= data;
            CO <= 1'b0;
        end else begin
            if(en) begin
                if(upd) begin
                    if(Q == 4'd10) begin
                        Q <= 4'd1;
                        CO <= 1'b1;
                    end else begin
                        Q <= Q + 4'd1;
                        CO <= 1'b0;
                    end
               end else if(!upd) begin
                   if(Q == 4'd1) begin
                        Q <= 4'd10;
                        CO <= 1'b1;
                    end else begin
                        Q <= Q - 4'd1;
                        CO <= 1'b0;
                    end
               end
           end else CO <= 0;
        end
    end
end
//assign CO = (upd && Q == 4'd10)||(!upd && Q == 4'd1);//不推荐这么写

endmodule