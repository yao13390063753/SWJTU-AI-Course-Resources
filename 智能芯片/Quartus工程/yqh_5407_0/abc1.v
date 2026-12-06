if (div_cnt == 25'd1_000_000) begin
    pos <= pos + 1'b1;
    led <= (9'b1 << pos);
end
