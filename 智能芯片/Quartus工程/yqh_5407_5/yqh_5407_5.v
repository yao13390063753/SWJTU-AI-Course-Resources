module yqh_5407_5(
    input clkin,
    input sel,
    input rst,//最好加一个复位,diyouxiao
    output reg clk_out
);
//[XUEHAO]
//当sel=0时，clk_out=sn{3:0]Hz=5407Hz
//50MHz一个周期为20ns
//9247.27取0-9246
//sel=1，clk_out=sn[4:1]=1540Hz
//32467.53取0-32466
reg [14:0] cnt; //2^15 = 32468

//分频常数
localparam N0 = 15'd9247;
localparam N1 = 15'd32467;
localparam TH0 = N0 * 60 / 100;
localparam TH1 = N1 * 60 / 100;

always@(posedge clkin or negedge rst) begin
  if(!rst) begin  
        cnt <= 15'd0;
        clk_out <= 15'd0;
	end else begin
     if(!sel) begin
        if(cnt == N0-1) begin 
            cnt <= 15'd0;
        end else begin
            cnt <= cnt + 15'd1;
        end
        if(cnt < TH0) begin 
            clk_out <= 1'd1;
        end else begin
            clk_out <= 1'd0;
        end
     end else begin
        if(cnt == N1-1) begin 
            cnt <= 15'd0;
        end else begin
            cnt <= cnt + 15'd1;
        end
        if(cnt < TH1) begin
            clk_out <= 1'd1;
        end else begin
            clk_out <= 1'd0;
        end
     end
	end
end

endmodule
            
    