module Dat_Rx5407(
	input clk,
	input rst_n,
	input datain_valid,    //随机数输入有效
	input [7:0]datain,      //随机数据输入
	output reg waitdata,   //等待数据输入
	output datavalid,  //数据输出有效
	output [7:0] data  //数据输出
);

reg [1:0] next_state,current_state;

localparam S_IDLE = 4'b0001;  //空闲
localparam S_READY = 4'b0010;  //等待
localparam S_RECV = 4'b0100;  //接收
localparam S_OUT = 4'b1000;  //输出

//RAM相关信号
reg wrDatRAM_en;                     //数据存储器写使能
reg delay_wrDatRAM_en;               //写使能延时1拍
reg [7:0] DatRAM_din;                //写入RAM的数据
reg [2:0] addr_wrDatRAM;             //写地址
reg [2:0] addr_DatRAM;               //RAM总地址（读/写共用）
reg [2:0] addr_rdDatRAM;             //读地址
reg [2:0] delay_addr_rdDatRAM;       //读地址延时1拍
reg rdDatRAM_en;                     //读使能
reg delay_rdDatRAM_en;               //读使能延时1拍
reg DatRAMdout_valid;                //RAM输出有效
reg delay_DatRAMdout_valid;          //RAM输出有效延时1拍
wire [7:0] DatRAM_dout;              //RAM读出数据

reg delay_datain_valid;              //输入有效延时1拍
reg [7:0] delay_datain;              //输入数据延时1拍

ram_rx data_ram(
    .aclr(!rst_n),   //数据存储器复位信号
	 .address(addr_DatRAM),   //数据存储器读/写地址 
	 .clock(clk),     //数据存储器时钟信号
	 .data(DatRAM_din),   //数据存储器写入数据
	 .rden(rdDatRAM_en),  //数据存储器读使能
	 .wren(wrDatRAM_en),  //数据存储器写使能 
	 .q(DatRAM_dout)   //数据存储器读出数据
);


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
			if(datain_valid&&!delay_datain_valid) begin    //输入数据有效信号出现上升沿，表示有效的输入数据到达 
					next_state = S_RECV;
				end else begin
					next_state = S_READY;
				end
			end
			S_RECV: begin
				if(!wrDatRAM_en&&delay_wrDatRAM_en) begin   //数据存储器写使能信号出现下降沿，写存储器完成 
					next_state = S_OUT;
				end else begin
					next_state = S_RECV;
				end
			end
			S_OUT: begin
				if(!DatRAMdout_valid&&delay_DatRAMdout_valid) begin//数据存储器输出数据有效信号出现下降沿，表示结果输出完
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
		waitdata <= 1'b0;
		addr_wrDatRAM <= 3'b000;
		addr_rdDatRAM <= 3'b000;
		rdDatRAM_en <= 1'b0;
	end else begin
		case(current_state)
			S_IDLE:begin
				waitdata <= 1'b0;
				addr_wrDatRAM <= 3'b000;
				addr_rdDatRAM <= 3'b000;
				rdDatRAM_en <= 1'b0;
			end
			S_READY:begin
				waitdata <= 1'b1;  //允许数据输入
				addr_wrDatRAM <= 3'b000;
				addr_rdDatRAM <= 3'b000;
				rdDatRAM_en <= 1'b0;
			end
	      S_RECV:begin
				waitdata    <= 1'b0;  
				addr_wrDatRAM <= addr_wrDatRAM+3'b001;
				addr_rdDatRAM <= 3'b000;
				rdDatRAM_en <= 1'b0;
			end
			S_OUT: begin
            waitdata <= 1'b0;      // 输出阶段不再等待输入
				addr_wrDatRAM <= 3'b000;
				if((addr_rdDatRAM >= 3'b000)&&(addr_rdDatRAM < 3'b110)) begin
					addr_rdDatRAM <= addr_rdDatRAM + 3'b001;
				end
				if((addr_rdDatRAM >= 3'b000)&&(addr_rdDatRAM < 3'b110)) begin
					rdDatRAM_en <= 1'b1;
				end else rdDatRAM_en <= 1'b0;
			end
			
			
			default:begin
				waitdata <= 1'b0;
				addr_wrDatRAM <= 3'b000;
				addr_rdDatRAM <= 3'b000;
				rdDatRAM_en <= 1'b0;
			end
			
		endcase

	end
end

//状态机第二段：与状态机直接关联的信号变化（组合逻辑部分）
always @(*) begin
	case(current_state)
		S_IDLE: begin
			wrDatRAM_en = 1'b0;
			DatRAM_din  = 8'b0000_0000;
			addr_DatRAM = 3'b000;
		end
		
		S_READY: begin
			wrDatRAM_en = 1'b0;
			DatRAM_din  = 8'b0000_0000;
			addr_DatRAM = 3'b000;
		end
		
		S_RECV: begin
			// 写RAM
			wrDatRAM_en = delay_datain_valid;
			DatRAM_din  = delay_datain;
			addr_DatRAM = addr_wrDatRAM;
		end
		
		S_OUT: begin
			// 读RAM
			wrDatRAM_en = 1'b0;
			DatRAM_din  = 8'b0000_0000;
			addr_DatRAM = delay_addr_rdDatRAM;
		end
		
		default: begin
			wrDatRAM_en = 1'b0;
			DatRAM_din  = 8'b0000_0000;
			addr_DatRAM = 3'b000;
		end
	endcase
end

// 输入有效延时1拍
always @(posedge clk or negedge rst_n) begin
	if(!rst_n)
		delay_datain_valid <= 1'b0;
	else
		delay_datain_valid <= datain_valid;
end


// 输入数据延时1拍
always @(posedge clk or negedge rst_n) begin 
    if(!rst_n) begin 
        delay_datain <= 8'b0;  // 复位时赋0
    end else begin 
        delay_datain <= datain;       // 时钟上升沿延迟1拍	    
	 end
end


// 写使能延时1拍
always @(posedge clk or negedge rst_n) begin 
    if(!rst_n) begin 
        delay_wrDatRAM_en <= 1'b0;  // 复位时赋0
    end else begin 
        delay_wrDatRAM_en <= wrDatRAM_en;// 延迟第1个时钟周期  
	 end
end

// 读地址延时1拍
always @(posedge clk or negedge rst_n) begin
	if(!rst_n)
		delay_addr_rdDatRAM <= 3'b000;
	else
		delay_addr_rdDatRAM <= addr_rdDatRAM;
end

// 读使能延时2拍，生成RAM输出有效
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		delay_rdDatRAM_en <= 1'b0;
		DatRAMdout_valid  <= 1'b0;
	end
	else begin
		delay_rdDatRAM_en <= rdDatRAM_en;
		DatRAMdout_valid  <= delay_rdDatRAM_en;
	end
end

// RAM输出有效延时1拍
always @(posedge clk or negedge rst_n) begin
	if(!rst_n)
		delay_DatRAMdout_valid <= 1'b0;
	else
		delay_DatRAMdout_valid <= DatRAMdout_valid;
end


//连接模块输出信号
assign datavalid = (current_state == S_OUT)?DatRAMdout_valid:1'b0;
assign data = (current_state == S_OUT)?DatRAM_dout:8'b0;

endmodule




