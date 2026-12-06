always @(posedge clkin or negedge clr) begin
    if (!clr) begin
        Q  <= 4'd1;
        CO <= 1'b0;
    end else if (!load) begin
        Q  <= data;
        CO <= 1'b0;
    end else 
       if (en) begin
        // ===== 计数 =====
            if (upd) begin
                if (Q == 4'd10) 
                    Q <= 4'd1;
                else
                    Q <= Q + 4'd1;
            end else begin
                if (Q == 4'd1)
                    Q <= 4'd10;
                else
                    Q <= Q - 4'd1;
            end

            // ===== 状态型进位 / 借位 =====
            if ( (upd && Q == 4'd10) || (!upd && Q == 4'd1) )
                CO <= 1'b1;
            else
                CO <= 1'b0;
        end else begin
            CO <= 1'b0;
       end
end