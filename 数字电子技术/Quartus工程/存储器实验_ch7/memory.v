module memory(clk,clk0,Q_in,Q_out,control,sel,out,Add);
input clk,clk0;             //时钟，输入地址使能en,控制地址递增使能start
input[15:0] Q_in;      //从存储器mem读入的数据
input control;         //Add控制端
input[7:0] out;        //当下读出数据的地址
output reg[7:0] Q_out; //数码管显示
output reg[2:0] sel;   //数码管位选
reg[3:0] data;
output reg Add;


//显示
always @(posedge clk)
begin
	if(control)
		Add=1;
	else
		Add=0;
end

always @(posedge clk0)
begin
	if(sel>=8)
		sel=0;
	sel=sel+1;
	
	case(sel)
		0: data=out[7:4];
		1: data=out[3:0];
		2: data=0;
		3: data=0;
		4: data=Q_in[15:12];
		5: data=Q_in[11:8];
		6: data=Q_in[7:4];
		7: data=Q_in[3:0];
	endcase
	case(data)
		4'h0: Q_out=8'h3F;
		4'h1: Q_out=8'h06;
		4'h2: Q_out=8'h5B;
		4'h3: Q_out=8'h4F;
		4'h4: Q_out=8'h66;
		4'h5: Q_out=8'h6D;
		4'h6: Q_out=8'h7D;
		4'h7: Q_out=8'h07;
		4'h8: Q_out=8'h7F;
		4'h9: Q_out=8'h6F;
		4'hA: Q_out=8'h77;
		4'hB: Q_out=8'h7C;
		4'hC: Q_out=8'h39;
		4'hD: Q_out=8'h5E;
		4'hE: Q_out=8'h79;
		4'hF: Q_out=8'h71;
	endcase
end

endmodule