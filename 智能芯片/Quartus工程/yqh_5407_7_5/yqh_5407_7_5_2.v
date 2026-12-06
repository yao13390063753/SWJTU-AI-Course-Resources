module yqh_5407_7_5_2(
	input clk,
	input rst_n,
	input key_in,
	output nedge,
	output pedge
);
 
reg key_tmp0, key_tmp1;  // 两个寄存器：存储当前拍和上一拍的按键信号
 
always@(posedge clk or negedge rst_n) begin
    if(!rst_n) begin          // 复位时默认按键未按（初始化寄存器为1）
        key_tmp0 <= 1'b1;
        key_tmp1 <= 1'b1;
    end else begin            // 每时钟上升沿更新：寄存2拍
        key_tmp0 <= key_in;   // 第一拍：存储当前按键信号
        key_tmp1 <= key_tmp0; // 第二拍：存储上一拍按键信号（比tmp0慢1拍）
    end
end
// 定义按键动作信号：下降沿=按下去，上升沿=松开
 
assign nedge = (!key_tmp0) & key_tmp1;  // 按下去（key_in从1→0）：当前0，上一1
assign pedge = key_tmp0 & (!key_tmp1);  // 松开（key_in从0→1）：当前1，上一0
 
endmodule