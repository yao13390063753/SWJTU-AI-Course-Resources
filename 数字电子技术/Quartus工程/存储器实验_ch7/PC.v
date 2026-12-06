module PC(clk0,cin,Reset,M,Add,out);
input clk0;
input Reset;
input Add;
input M;
input[7:0] cin;        //外部输入8位地址
output reg[7:0] out;   //输出地址到存储器

always @(negedge clk0 or negedge Reset) begin
    if(!Reset)
        out <= 0;
    else begin
        if(M == 0)
            out <= cin;
        else begin
            if(Add == 1)
                out <= out + 1;
            else
                out <= out - 1;
        end
    end
end

endmodule