module Dat_Rx5407(
	input clk,
	input rst_n,
	input dataout_valid,    //随机数输入有效
	input [7:0]dataout,      //随机数据输入
	
	output reg waitdata,   //等待数据输入
	
	output reg datavalid,  //数据输出有效
	output reg [7:0] data  //数据输出
);

reg [1:0] next_state,current_state;

localparam S_IDLE = 2'b00;  //空闲
localparam S_READY = 2'b11;  //等待
localparam S_RECV = 2'b01;  //接收
localparam S_OUT = 2'b10;  //输出

integer i;

//存储器用寄存器数组模拟RAM
reg [7:0] mem [0:5];    

reg [4:0] ram_addr;
reg [7:0] ram_din;
wire [7:0] ram_dout;
reg ram_wren;

ram_rx u_ram(
    .clock(clk),
    .address(ram_addr),
    .data(ram_din),
    .wren(ram_wren),
    .q(ram_dout)
);

reg [2:0] cnt_recv;   // 已接收数据个数：0~6
reg [2:0] cnt_send;   // 已输出数据个数：0~6
always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		current_state <= S_IDLE;
	end else begin
		current_state <= next_state;
	end
end


always@(*) begin
		case(current_state)
			S_IDLE:begin
				next_state = S_READY;
			end
			S_READY: begin
			if(dataout_valid) begin   //上升沿
					next_state = S_RECV;
				end else begin
					next_state = S_READY;
				end
			end
			S_RECV: begin
//				if(cnt_recv == 3'd6) begin
					next_state = S_OUT;
				end else begin
					next_state = S_RECV;
				end
			end
			S_OUT: begin
//				if(cnt_send == 3'd6) begin
					next_state = S_IDLE;
				end else begin
					next_state = S_OUT;
				end
			end
			default:next_state = S_IDLE;
		endcase
end


always@(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		cnt_recv <= 3'b0;
		cnt_send <= 3'b0;
		waitdata <= 1'b0;
		datavalid <= 1'b0;
		data <= 8'd0;
		for(i = 0;i < 6;i = i+1) mem[i] <= 8'd0;
	end else begin
		case(current_state)
			S_IDLE:begin
				waitdata <= 1'b0;
				datavalid <= 1'b0;
				data <= 8'd0;
				cnt_recv <= 3'b0;
				cnt_send <= 3'b0;
				
			end
			S_READY:begin
				datavalid <= 1'b0;
				data <= 8'd0;
				if(dataout_valid) begin
					waitdata <= 1'b0;
					mem[0] <= dataout;
					cnt_recv <= 3'd1;
				end else
					waitdata <= 1'b1;
			end
	      S_RECV:begin
				waitdata    <= 1'b0;  
				datavalid <= 1'b0;
				data      <= 8'd0;
				// 只有输入有效时才真正接收
				if (dataout_valid && (cnt_recv < 3'd6)) begin
					ram_addr <= cnt_recv;
					ram_din  <= dataout;
					ram_wren <= 1'b1;
					cnt_recv <= cnt_recv + 3'd1;
				end 
			end
			S_OUT: begin
	//			cnt_recv <= 3'b0;
            waitdata <= 1'b0;      // 输出阶段不再等待输入
            if (cnt_send < 3'd6) begin
                datavalid <= 1'b1;
                ram_addr <= cnt_send;
					 ram_wren <= 1'b0;
					 data <= ram_dout;
                cnt_send <= cnt_send + 3'd1;
            end else begin
                datavalid <= 1'b0;
                data <= 8'd0;
	//				 cnt_send <= 3'b0;
            end
         end
			
			
			default:begin
				cnt_recv <= 3'b0;
				cnt_send <= 3'b0;
				waitdata <= 1'b0;
				datavalid <= 1'b0;
				data <= 8'd0;
			end
			
		endcase

	end
end

endmodule
