module ConvCore
(
 clk,
 rst_n,
 vert_loc,
 address,
 dataout_en,
 dataout_Ln1,
 dataout_Ln2,
 dataout_Ln3
);

input clk;
input rst_n;
input [2:0] vert_loc;   // 卷积核在像素矩阵中的垂直位置
input [1:0] address;    // 卷积核映射地址
input dataout_en;

output [15:0] dataout_Ln1;
output [15:0] dataout_Ln2;
output [15:0] dataout_Ln3;

reg [15:0] LUT [0:8];
reg [3:0] addr1;
reg [3:0] addr2;
reg [3:0] addr3;

// 存储卷积核9个权重
always @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    begin
        LUT[0] <= 16'd1;
        LUT[1] <= 16'd2;
        LUT[2] <= 16'd1;
        LUT[3] <= 16'd2;
        LUT[4] <= 16'd4;
        LUT[5] <= 16'd2;
        LUT[6] <= 16'd1;
        LUT[7] <= 16'd2;
        LUT[8] <= 16'd1;
    end
end

// 卷积核地址映射
always @(*)
begin
    case(vert_loc)
        3'b001, 3'b100:   // 卷积核位于像素矩阵第1、4行
        begin
            addr1 = address;
            addr2 = address + 3;
            addr3 = address + 6;
        end

        3'b010, 3'b101:   // 卷积核位于像素矩阵第2、5行
        begin
            addr1 = address + 6;
            addr2 = address;
            addr3 = address + 3;
        end

        3'b011, 3'b110:   // 卷积核位于像素矩阵第3、6行
        begin
            addr1 = address + 3;
            addr2 = address + 6;
            addr3 = address;
        end

        default:
        begin
            addr1 = 4'd0;
            addr2 = 4'd0;
            addr3 = 4'd0;
        end
    endcase
end

assign dataout_Ln1 = dataout_en ? LUT[addr1] : 16'd0;
assign dataout_Ln2 = dataout_en ? LUT[addr2] : 16'd0;
assign dataout_Ln3 = dataout_en ? LUT[addr3] : 16'd0;

endmodule