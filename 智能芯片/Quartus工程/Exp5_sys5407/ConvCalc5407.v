module ConvCalc5407
( 
 /*模块输入信号*/ 
 clk, 
 rst_n, 
 datain_valid, 
 datain, 
 /************/ 
 /*模块输出信号*/ 
 wait_datain, 
 dataout_valid, 
 dataout 
 /************/ 
); 

/*******************模块输入/输出信号定义******************/ 
input clk; //时钟信号
input rst_n; //复位信号（低电平有效）
input datain_valid; //输入数据有效（高电平有效）
input [ 7 : 0 ] datain; //输入数据
output wait_datain; //允许数据输入（高电平有效）
output dataout_valid; //输出数据有效（高电平有效）
output [ 15 : 0 ] dataout; //输出数据
/*******************************************************/ 

/*********************状态机参数设置*********************/ 
parameter IDLE = 6'b00_0001; //状态 1：空闲
parameter READY = 6'b00_0010; //状态 2：准备接收数据
parameter WR_DAT_RAM = 6'b00_0100; //状态 3：写数据存储器
parameter CALC_CONV = 6'b00_1000; //状态 4：卷积运算
parameter ADD_DAT = 6'b01_0000; //状态 5：补写数据存储器
parameter DAT_OUT = 6'b10_0000; //状态 6：输出结果
reg [ 5 : 0 ] state; //当前状态
/******************************************************/ 

/**************************************************模块内部信号定义**************************************************/ 
reg wait_datain; //允许数据输入信号（高电平有效）
reg delay_datain_valid; //输入数据有效信号延迟信号（延迟 1 个时钟周期）
reg [ 3 : 0 ] cnt_wrDatRAM; //写数据存储器次数计数器
reg [ 7 : 0 ] delay_datain; //输入数据延迟信号（延迟 1 个时钟周期）
reg [ 2 : 0 ] addr_wrDatRAM; //数据存储器写地址
reg [ 2 : 0 ] wrDatRAM_en; //数据存储器写使能（对应位高电平有效，001：写存储器 1；010：写存储器 2；100：写存储器 3）
reg [ 2 : 0 ] addr_DatRAM; //数据存储器读/写地址
reg [ 15 : 0 ] DatRAM_din; //数据存储器写入数据
reg [ 2 : 0 ] rdDatRAM_en; //数据存储器读使能（对应位高电平有效，001：读存储器 1；010：读存储器 2；100：读存储器 3）
reg [ 2 : 0 ] delay_rdDatRAM_en; //数据存储器读使能延迟信号（延迟 1 个时钟周期）
reg [ 4 : 0 ] cnt_rdDatRAM; //读数据存储器次数计数器
reg [ 1 : 0 ] addr_ConvCore; //卷积核读地址
reg [ 1 : 0 ] delay_addr_ConvCore [ 0 : 1 ]; //卷积核读地址延迟信号（延迟 2 个时钟周期）
reg [ 2 : 0 ] addr_rdDatRAM; //数据存储器读地址
reg DatRAMdout_valid; //数据存储器输出数据有效（高电平有效）
reg delay_DatRAMdout_valid; //数据存储器输出数据有效信号延迟信号（延迟 1 个时钟周期）
reg rdConvCore_en; //卷积核读使能（高电平有效）
reg [ 2 : 0 ] ConvCore_VertLoc; //卷积核纵向位置（卷积核在像素矩阵中的第几行）
reg sel_wrVecResult; //卷积各行向量运算结果写选择信号（高电平：写入 VecResult[0]；低电平：写入 VecResult[1]）
reg [ 15 : 0 ] VecResult1 [ 0 : 1 ]; //第 1 行向量运算结果寄存器（共 2 个存储单元，交替存放相邻两次向量运算结果）
reg [ 15 : 0 ] VecResult2 [ 0 : 1 ]; //第 2 行向量运算结果寄存器（共 2 个存储单元，交替存放相邻两次向量运算结果）
reg [ 15 : 0 ] VecResult3 [ 0 : 1 ]; //第 3 行向量运算结果寄存器（共 2 个存储单元，交替存放相邻两次向量运算结果）
reg [ 2 : 0 ] addr_TempRAM; //卷积运算结果临时存储器读/写地址
reg wrTempRAM_en; //卷积运算结果临时存储器写使能（高电平有效）
reg rdTempRAM_en; //卷积运算结果临时存储器读使能（高电平有效）
reg delay_rdTempRAM_en [ 0 : 1 ]; //卷积运算结果临时存储器读使能延迟信号（延迟 2 个时钟周期）
reg delay_dataout_valid; //输出数据有效信号延迟信号（延迟 1 个时钟周期）
wire [ 15 : 0 ] DatRAM1_dout; //数据存储器 1 读出数据
wire [ 15 : 0 ] DatRAM2_dout; //数据存储器 2 读出数据
wire [ 15 : 0 ] DatRAM3_dout; //数据存储器 3 读出数据
wire [ 15 : 0 ] ConvCore1_dout; //卷积核第 1 行读出数据
wire [ 15 : 0 ] ConvCore2_dout; //卷积核第 2 行读出数据
wire [ 15 : 0 ] ConvCore3_dout; //卷积核第 3 行读出数据
wire [ 15 : 0 ] conv_result; //卷积运算结果（3 个行向量运算结果寄存器中交替存放的运算结果对应相加）
wire [ 15 : 0 ] TempRAM_dout; //卷积运算结果临时存储器读出数据
/******************************************************************************************************************/ 

/****************************子模块例化调用****************************/ 
///////////////////////////数据存储器例化调用/////////////////////////// 
inchip_RAM data_ram1 ( //数据存储器 1（存储像素数据矩阵的一行，包含补入的 0）
 .aclr( !rst_n ), 
 .address( addr_DatRAM ), 
 .clock( clk ), 
 .data( DatRAM_din ), 
 .rden( rdDatRAM_en[ 0 ] ), 
 .wren( wrDatRAM_en[ 0 ] ), 
 .q( DatRAM1_dout ) 
); 

inchip_RAM data_ram2 ( //数据存储器 2（存储像素数据矩阵的一行，包含补入的 0）
 .aclr( !rst_n ), 
 .address( addr_DatRAM ), 
 .clock( clk ), 
 .data( DatRAM_din ), 
 .rden( rdDatRAM_en[ 1 ] ), 
 .wren( wrDatRAM_en[ 1 ] ), 
 .q( DatRAM2_dout ) 
); 

inchip_RAM data_ram3 ( //数据存储器 3（存储像素数据矩阵的一行，包含补入的 0）
 .aclr( !rst_n ), 
 .address( addr_DatRAM ), 
 .clock( clk ), 
 .data( DatRAM_din ), 
 .rden( rdDatRAM_en[ 2 ] ), 
 .wren( wrDatRAM_en[ 2 ] ), 
 .q( DatRAM3_dout ) 
); 
////////////////////////////////////////////////////////////////////// 

/////////////////////////卷积核例化调用//////////////////////// 
ConvCore conv_core ( 
 .clk( clk ), 
 .rst_n( rst_n ), 
 .vert_loc( ConvCore_VertLoc ), 
 .address( delay_addr_ConvCore[ 1 ] ), 
 .dataout_en( rdConvCore_en ), 
 .dataout_Ln1( ConvCore1_dout ), 
 .dataout_Ln2( ConvCore2_dout ), 
 .dataout_Ln3( ConvCore3_dout ) 
); 
///////////////////////////////////////////////////////////// 

////////////卷积运算结果临时存储器例化调用/////////// 
inchip_RAM temp_ram ( 
 .aclr( !rst_n ), 
 .address( addr_TempRAM ), 
 .clock( clk ), 
 .data( conv_result ), 
 .rden( rdTempRAM_en ), 
 .wren( wrTempRAM_en ), 
 .q( TempRAM_dout ) 
); 
///////////////////////////////////////////////// 
/********************************************************************/ 

/****************************************************状态机设计（二段式）***************************************************/ 
//////////////////////////////////////////////状态机第一段：状态转移控制////////////////////////////////////////////// 
always @( posedge clk or negedge rst_n ) 
begin 
 if( !rst_n ) 
 begin 
  state <= IDLE; //复位时，状态机首先进入空闲状态，进行初始化
 end 
 else 
 begin 
  case( state ) 
   IDLE: //状态 1：空闲
   begin 
    if( addr_wrDatRAM == 3'b110 ) //数据存储器初始化完成（3 个数据存储器全部置 0）
    begin 
     state <= READY; //转移到准备接收数据状态
    end 
   end 

   READY: //状态 2：准备接收数据
   begin 
    if( datain_valid && !delay_datain_valid ) //输入数据有效信号出现上升沿（输入数据到达）
    begin 
     if( cnt_wrDatRAM < 4'b1011 ) //像素矩阵前 2 行还未全部写入数据存储器
     begin 
      state <= WR_DAT_RAM; //转移到写数据存储器状态，继续写入前 2 行数据
     end 
     else //像素矩阵前两行已写入数据存储器，再接收到的输入数据是像素矩阵新的一行
     begin 
      state <= ADD_DAT; //转移到补写数据存储器状态，写入新的一行数据
     end 
    end 
   end 

   WR_DAT_RAM: //状态 3：写数据存储器
   begin 
    if( cnt_wrDatRAM == 4'b0101 ) //cnt_wrDatRAM 值为 5 时，已接收完像素矩阵第 1 行数据
    begin 
     state <= READY; //转移到写数据存储器状态，继续接收像素矩阵第 2 行数据
    end 
    else if( cnt_wrDatRAM == 4'b1011 ) //cnt_wrDatRAM 值为 11 时，已接收完像素矩阵第 2 行数据
    begin 
     state <= CALC_CONV; //转移到卷积运算状态，计算卷积
    end 
   end 

   CALC_CONV: //状态 4：卷积运算
   begin 
    if( !DatRAMdout_valid && delay_DatRAMdout_valid ) //数据存储器输出数据有效信号出现下降沿，表示一行卷积运算完成
    begin 
     state <= DAT_OUT; //转移到输出结果状态，输出卷积运算结果
    end 
   end 

   ADD_DAT: //状态 5：补写数据存储器
   begin 
    if( addr_wrDatRAM == 3'b110 ) //addr_wrDatRAM 值为 6 时，像素矩阵新的一行数据已接收完
    begin 
     state <= CALC_CONV; //转移到卷积运算状态，计算卷积
    end 
   end 

   DAT_OUT: //状态 6：输出结果
   begin 
    if( !dataout_valid && delay_dataout_valid ) //模块输出数据有效信号出现下降沿（当前行卷积结果已输出）
    begin 
     if( ConvCore_VertLoc == 3'b110 ) //卷积核位于像素矩阵最下一行（全部卷积已计算完成）
     begin 
      state <= IDLE; //转移到空闲状态，重新进行初始化，准备计算下一个像素矩阵的卷积
     end 
     else if( ConvCore_VertLoc == 3'b101 ) //卷积核位于像素矩阵倒数第 2 行（根据卷积原理，像素矩阵需要补一行 0）
     begin 
      state <= ADD_DAT; //转移到补写数据存储器状态，补写一行 0
     end 
     else //卷积核位于像素矩阵其它位置
     begin 
      state <= READY; //转移到准备接收数据状态，继续接收像素矩阵新的一行数据
     end 
    end 
   end 

   default: //异常状态
   begin 
    state <= IDLE; //状态机返回空闲状态，重新进行初始化
   end 
  endcase 
 end 
end 
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////// 

/////////////////////////////////////状态机第二段：与状态机直接关联的信号变化（时序逻辑部分）//////////////////////////////////// 
always @( posedge clk or negedge rst_n ) 
begin 
 if( !rst_n ) //复位时
 begin 
  wait_datain <= 1'b0; //允许数据输入信号无效
  cnt_wrDatRAM <= 4'b0000; //写数据存储器次数计数器初值置 0 
  addr_wrDatRAM <= 3'b001; //数据存储器写地址初值置 1（每行像素数据写入地址 1～6）
  cnt_rdDatRAM <= 5'b0_0000; //读数据存储器读地址初值置 0 
  rdDatRAM_en <= 3'b000; //数据存储器读使能无效
  addr_ConvCore <= 2'b00; //卷积核读地址初值置 0 
  addr_rdDatRAM <= 3'b000; //数据存储器读地址初值置 0 
  ConvCore_VertLoc <= 3'b000; //卷积核纵向位置初值置 0 
  sel_wrVecResult <= 1'b0; //单个卷积运算结果写选择信号初值置 0
  addr_TempRAM <= 3'b000; //卷积运算结果临时存储器读/写地址初值置 0 
  wrTempRAM_en <= 1'b0; //卷积运算结果临时存储器写使能无效
  rdTempRAM_en <= 1'b0; //卷积运算结果临时存储器读使能无效
 end 
 else 
 begin 
  case( state ) 
   IDLE: //状态 1：空闲
   begin 
    wait_datain <= 1'b0; 
    cnt_wrDatRAM <= 4'b0000; 
    if( addr_wrDatRAM < 3'b110 ) //数据存储器写地址信号变化（初始化数据存储器，全部置 0）
    begin 
     addr_wrDatRAM <= addr_wrDatRAM + 3'b001; //顺序产生写地址
    end 
    else 
    begin 
     addr_wrDatRAM <= 3'b001; 
    end 
    cnt_rdDatRAM <= 5'b0_0000; 
    rdDatRAM_en <= 3'b000; 
    addr_ConvCore <= 2'b00; 
    addr_rdDatRAM <= 3'b000; 
    ConvCore_VertLoc <= 3'b000; 
    sel_wrVecResult <= 1'b0; 
    addr_TempRAM <= 3'b000; 
    wrTempRAM_en <= 1'b0; 
    rdTempRAM_en <= 1'b0; 
   end 

   READY: //状态 2：准备接收数据
   begin 
    wait_datain <= 1'b1; //允许数据输入
    cnt_wrDatRAM <= cnt_wrDatRAM; //保持写数据存储器次数
    addr_wrDatRAM <= 3'b001; 
    cnt_rdDatRAM <= 5'b0_0001; //置初值 1，在卷积运算状态下控制计数器 cnt_rdDatRAM 启动
    rdDatRAM_en <= 3'b000; 
    addr_ConvCore <= 2'b00; 
    addr_rdDatRAM <= 3'b000; 
    ConvCore_VertLoc <= ConvCore_VertLoc; //保持卷积核纵向位置
    sel_wrVecResult <= 1'b0; 
    addr_TempRAM <= 3'b000; 
    wrTempRAM_en <= 1'b0; 
    rdTempRAM_en <= 1'b0; 
   end 

   WR_DAT_RAM: //状态 3：写数据存储器
   begin 
    wait_datain <= 1'b0; 
    if( cnt_wrDatRAM < 4'b1011 ) //写数据存储器次数计数器计数值变化
    begin 
     cnt_wrDatRAM <= cnt_wrDatRAM + 4'b0001; //记录写入数据存储器的数据个数
    end 
    if( addr_wrDatRAM < 3'b110 ) //数据存储器写地址变化
    begin 
     addr_wrDatRAM <= addr_wrDatRAM + 3'b001; //顺序产生写地址
    end 
    cnt_rdDatRAM <= 5'b0_0001; 
    rdDatRAM_en <= 3'b000; 
    addr_ConvCore <= 2'b00; 
    addr_rdDatRAM <= 3'b000; 
    ConvCore_VertLoc <= ConvCore_VertLoc; 
    sel_wrVecResult <= 1'b0; 
    addr_TempRAM <= 3'b000; 
    wrTempRAM_en <= 1'b0; 
    rdTempRAM_en <= 1'b0; 
   end 

   CALC_CONV: //状态 4：卷积运算
   begin 
    wait_datain <= 1'b0; 
    cnt_wrDatRAM <= cnt_wrDatRAM; 
    addr_wrDatRAM <= 3'b001; 
    if( ( cnt_rdDatRAM > 5'b0_0000 ) && ( cnt_rdDatRAM < 5'b1_0011 ) ) //读数据存储器次数计数器计数范围（1～19）
    begin 
     cnt_rdDatRAM <= cnt_rdDatRAM + 5'b0_0001; //计数（根据卷积原理，每行卷积需要读数据存储器 18 次）
    end 
    if( ( cnt_rdDatRAM > 5'b0_0000 ) && ( cnt_rdDatRAM < 5'b1_0011 ) ) //数据存储器读使能信号变化（受计数器控制）
    begin 
     rdDatRAM_en <= 3'b111; //计数范围内，各数据存储器读使能信号有效，同时读 3 个数据存储器
    end 
    else 
    begin 
     rdDatRAM_en <= 3'b000; 
    end 
    if( ( rdDatRAM_en == 3'b111 ) && ( addr_ConvCore < 2'b10 ) ) //卷积核每行读地址变化（地址范围 0～2）
    begin 
     addr_ConvCore <= addr_ConvCore + 2'b01; //顺序产生每行的 3 个读地址
    end 
    else 
    begin 
     addr_ConvCore <= 2'b00; 
    end 
    if( ( rdDatRAM_en == 3'b111 ) && ( addr_ConvCore < 2'b10 ) ) //数据存储器读地址变化（按照卷积运算原理变化）
    begin 
     addr_rdDatRAM <= addr_rdDatRAM + 3'b001; //顺序产生读地址
    end 
    else if( addr_ConvCore == 2'b10 ) //读地址达到上限条件（与卷积核各行长度相同）
    begin 
     addr_rdDatRAM <= addr_rdDatRAM - 3'b001; //读地址回退一个值，置为新的初值（卷积核横向移动一次）
    end 
    if( ( addr_rdDatRAM == 3'b000 ) && ( rdDatRAM_en == 3'b111 ) ) //卷积核纵向位置变化
    begin 
     ConvCore_VertLoc <= ConvCore_VertLoc + 3'b001; //每计算完一行卷积，卷积核向下移动一行
    end 
    if( addr_ConvCore == 2'b01 ) //卷积各行向量运算结果写选择信号变化（高/低电平交替翻转）
    begin 
     sel_wrVecResult <= ~sel_wrVecResult; //选择信号电平翻转，交替选择 2 个行向量运算结果寄存器
    end 
    if( delay_addr_ConvCore[ 1 ] == 2'b10 ) //卷积运算结果临时存储器读/写地址变化（写地址，变化范围 1～6）
    begin 
     addr_TempRAM <= addr_TempRAM + 3'b001; //顺序产生写地址
    end 
    else if( addr_TempRAM == 3'b110 ) //地址值为 6 时（有效数据只需写入地址 1～6，0 和 7 地址存放的是补的 0）
    begin 
     addr_TempRAM <= 3'b000; //地址值归零（初值）
    end 
    if( delay_addr_ConvCore[ 1 ] == 2'b10 ) //产生卷积运算结果临时存储器写使能信号（与 addr_TempRAM 和 conv_result 时序对齐）
    begin 
     wrTempRAM_en <= 1'b1; //卷积运算结果写入临时存储器
    end 
    else 
    begin 
     wrTempRAM_en <= 1'b0; 
    end 
   end 

   ADD_DAT: //状态 5：补写数据存储器
   begin 
    wait_datain <= 1'b0; 
    cnt_wrDatRAM <= cnt_wrDatRAM; 
    if( addr_wrDatRAM < 3'b110 ) //数据存储器写地址变化
    begin 
     addr_wrDatRAM <= addr_wrDatRAM + 3'b001; //顺序产生写地址
    end 
    cnt_rdDatRAM <= 5'b0_0001; 
    rdDatRAM_en <= 3'b000; 
    addr_ConvCore <= 2'b00; 
    addr_rdDatRAM <= 3'b000; 
    ConvCore_VertLoc <= ConvCore_VertLoc; 
    sel_wrVecResult <= 1'b0; 
    addr_TempRAM <= 3'b000; 
    wrTempRAM_en <= 1'b0; 
    rdTempRAM_en <= 1'b0; 
   end 

   DAT_OUT: //状态 6：输出结果
   begin 
    wait_datain <= 1'b0; 
    cnt_wrDatRAM <= cnt_wrDatRAM; 
    addr_wrDatRAM <= 3'b001; 
    cnt_rdDatRAM <= 5'b0_0001; 
    rdDatRAM_en <= 3'b000; 
    addr_ConvCore <= 2'b00; 
    addr_rdDatRAM <= 3'b000; 
    ConvCore_VertLoc <= ConvCore_VertLoc; 
    sel_wrVecResult <= 1'b0; 
    if( ( addr_TempRAM >= 3'b000 ) && ( addr_TempRAM < 3'b110 ) ) //产生卷积结果临时存储器读地址信号
    begin 
     addr_TempRAM <= addr_TempRAM + 3'b001; //顺序产生读地址
    end 
    wrTempRAM_en <= 1'b0; 
    if( ( addr_TempRAM >= 3'b000 ) && ( addr_TempRAM < 3'b110 ) ) //产生卷积结果临时存储器读使能信号
    begin 
     rdTempRAM_en <= 1'b1; //读地址范围内，读使能有效
    end 
    else 
    begin 
     rdTempRAM_en <= 1'b0; 
    end 
   end 

   default: //异常状态
   begin 
    wait_datain <= 1'b0; 
    cnt_wrDatRAM <= 4'b0000; 
    addr_wrDatRAM <= 3'b001; 
    cnt_rdDatRAM <= 5'b0_0000; 
    rdDatRAM_en <= 3'b000; 
    addr_ConvCore <= 2'b00; 
    addr_rdDatRAM <= 3'b000; 
    ConvCore_VertLoc <= 3'b000; 
    sel_wrVecResult <= 1'b0; 
    addr_TempRAM <= 3'b000; 
    wrTempRAM_en <= 1'b0; 
    rdTempRAM_en <= 1'b0; 
   end 
  endcase 
 end 
end 
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////// 

///////////////////////////////状态机第二段：与状态机直接关联的信号变化（组合逻辑部分）////////////////////////////// 
always @( * ) 
begin 
 case( state ) 
  IDLE: //状态 1：空闲
  begin 
   wrDatRAM_en = 3'b111; //3 个数据存储器写使能全部有效，初始化 3 个数据存储器
   addr_DatRAM = addr_wrDatRAM; //数据存储器地址是写地址
   DatRAM_din = 16'b0000_0000_0000_0000; //数据存储器写入数据为 0，初始化 3 个数据存储器
   rdConvCore_en = 1'b0; //卷积核读使能无效
  end 

  READY: //状态 2：准备接收数据
  begin 
   wrDatRAM_en = 3'b000; //数据存储器写使能全部无效
   addr_DatRAM = 3'b000; //数据存储器地址置 0 
   DatRAM_din = 16'b0000_0000_0000_0000; 
   rdConvCore_en = 1'b0; 
  end 

  WR_DAT_RAM: //状态 3：写数据存储器
  begin 
   if( cnt_wrDatRAM < 4'b0110 ) //输入数据是像素矩阵第 1 行
   begin 
    wrDatRAM_en = { 1'b0, delay_datain_valid, 1'b0 }; //写入数据存储器 2 
   end 
   else //输入数据是像素矩阵第 2 行
   begin 
    wrDatRAM_en = { delay_datain_valid, 2'b00 }; //写入数据存储器 3 
   end 
   addr_DatRAM = addr_wrDatRAM; //数据存储器地址是写地址
   DatRAM_din = { 8'b0000_0000, delay_datain }; //数据存储器写入数据为输入数据，高 8 位补 0 
   rdConvCore_en = 1'b0; 
  end 

  CALC_CONV: //状态 4：卷积运算
  begin 
   wrDatRAM_en = 3'b000; //数据存储器写使能全部无效
   addr_DatRAM = addr_rdDatRAM; //数据存储器地址是读地址
   DatRAM_din = 16'b0000_0000_0000_0000; 
   rdConvCore_en = DatRAMdout_valid; //卷积核读使能与数据存储器输出数据有效同步，同时读取各行像素数据和卷积核
  end 

  ADD_DAT: //状态 5：补写数据存储器
  begin 
   if( ( ConvCore_VertLoc == 3'b001 ) || ( ConvCore_VertLoc == 3'b100 ) ) //卷积核位于像素矩阵第 1、4 行
   begin 
    wrDatRAM_en = 3'b001; //像素矩阵新输入的一行写入数据存储器 1 
   end 
   else if( ( ConvCore_VertLoc == 3'b010 ) || ( ConvCore_VertLoc == 3'b101 ) ) //卷积核位于像素矩阵第 2、5 行
   begin 
    wrDatRAM_en = 3'b010; //像素矩阵新输入的一行写入数据存储器 2 
   end 
   else if( ConvCore_VertLoc == 3'b011 ) //卷积核位于像素矩阵第 3 行
   begin 
    wrDatRAM_en = 3'b100; //像素矩阵新输入的一行写入数据存储器 3 
   end 
   else //卷积核位于像素矩阵其它位置（受状态转移控制，实际不会进入状态 5）
   begin 
    wrDatRAM_en = 3'b000; //数据存储器写使能全部无效，禁止写操作
   end 
   addr_DatRAM = addr_wrDatRAM; //数据存储器地址是写地址
   if( ConvCore_VertLoc == 3'b101 ) //卷积核位于像素矩阵第 5 行（不再输入新一行像素数据，需在像素矩阵最后补一行 0）
   begin 
    DatRAM_din = 16'b0000_0000_0000_0000; //数据存储器写入数据为 0，在像素矩阵最后补一行 0 
   end 
   else //卷积核位于像素矩阵第 5 行之前
   begin 
    DatRAM_din = { 8'b0000_0000, delay_datain }; //数据存储器写入数据为输入数据，高 8 位补 0 
   end 
   rdConvCore_en = 1'b0; 
  end 

  DAT_OUT: //状态 6：输出结果
  begin 
   wrDatRAM_en = 3'b000; 
   addr_DatRAM = 3'b000; 
   DatRAM_din = 16'b0000_0000_0000_0000; 
   rdConvCore_en = 1'b0; 
  end 

  default: //异常状态
  begin 
   wrDatRAM_en = 3'b000; 
   addr_DatRAM = 3'b000; 
   DatRAM_din = 16'b0000_0000_0000_0000; 
   rdConvCore_en = 1'b0; 
  end 
 endcase 
end 
/////////////////////////////////////////////////////////////////////////////////////////////////////////////// 

/************************************************************************************************************************/ 
/*******************************************************其它辅助信号变化*****************************************************/ 

//输入数据有效信号 datain_valid 延迟 1 个时钟周期（判断 datain_valid 信号的边沿跳变）// 
always @( posedge clk or negedge rst_n ) 
begin 
 if( !rst_n ) 
 begin 
  delay_datain_valid <= 1'b0; 
 end 
 else 
 begin 
  delay_datain_valid <= datain_valid; //延迟 1 个时钟周期
 end 
end 

//输入数据 datain 延迟 1 个时钟周期（与 delay_datain_valid 信号对齐）// 
always @( posedge clk or negedge rst_n ) 
begin 
 if( !rst_n ) 
 begin 
  delay_datain <= 8'b0000_0000; 
 end 
 else 
 begin 
  delay_datain <= datain; //延迟 1 个时钟周期
 end 
end 

//数据存储器读使能信号 rdDatRAM_en 延迟 2 个时钟周期（产生数据存储器输出数据有效信号 DatRAMdout_valid）// 
always @( posedge clk or negedge rst_n ) 
begin 
 if( !rst_n ) 
 begin 
  delay_rdDatRAM_en <= 3'b000; 
  DatRAMdout_valid <= 1'b0; 
 end 
 else 
 begin 
  delay_rdDatRAM_en <= rdDatRAM_en; //延迟第 1 个时钟周期
  DatRAMdout_valid <= delay_rdDatRAM_en[ 0 ]; //延迟第 2 个时钟周期
 end 
end 

//卷积核各行数据读地址 addr_ConvCore 延迟 2 个时钟周期（与卷积运算时序对齐，为 addr_TempRAM 变化提供判断条件）// 
always @( posedge clk or negedge rst_n ) 
begin 
 if( !rst_n ) 
 begin 
  delay_addr_ConvCore[ 0 ] <= 2'b00; 
  delay_addr_ConvCore[ 1 ] <= 2'b00; 
 end 
 else 
 begin 
  delay_addr_ConvCore[ 0 ] <= addr_ConvCore; //延迟第 1 个时钟周期
  delay_addr_ConvCore[ 1 ] <= delay_addr_ConvCore[ 0 ]; //延迟第 2 个时钟周期
 end 
end 

//////////////////////////////////////////保存卷积各行向量运算结果///////////////////////////////////////// 
always @( posedge clk or negedge rst_n ) 
begin 
 if( !rst_n ) 
 begin 
  VecResult1[ 0 ] <= 16'b0000_0000_0000_0000; //所有行向量运算结果寄存器置初值 0 
  VecResult1[ 1 ] <= 16'b0000_0000_0000_0000; 
  VecResult2[ 0 ] <= 16'b0000_0000_0000_0000; 
  VecResult2[ 1 ] <= 16'b0000_0000_0000_0000; 
  VecResult3[ 0 ] <= 16'b0000_0000_0000_0000; 
  VecResult3[ 1 ] <= 16'b0000_0000_0000_0000; 
 end 
 else if( sel_wrVecResult ) //各行向量运算结果写选择信号为高电平
 begin 
  VecResult1[ 0 ] <= VecResult1[ 0 ] + DatRAM1_dout * ConvCore1_dout; //第 1 行当前运算结果写入第 1 个寄存器
  VecResult1[ 1 ] <= 16'b0000_0000_0000_0000; //第 2 个寄存器同时清零
  VecResult2[ 0 ] <= VecResult2[ 0 ] + DatRAM2_dout * ConvCore2_dout; //第 2 行当前运算结果写入第 1 个寄存器
  VecResult2[ 1 ] <= 16'b0000_0000_0000_0000; //第 2 个寄存器同时清零
  VecResult3[ 0 ] <= VecResult3[ 0 ] + DatRAM3_dout * ConvCore3_dout; //第 3 行当前运算结果写入第 1 个寄存器
  VecResult3[ 1 ] <= 16'b0000_0000_0000_0000; //第 2 个寄存器同时清零
 end 
 else if( !sel_wrVecResult ) //各行向量运算结果写选择信号为低电平
 begin 
  VecResult1[ 1 ] <= VecResult1[ 1 ] + DatRAM1_dout * ConvCore1_dout; //第 1 行当前运算结果写入第 2 个寄存器
  VecResult1[ 0 ] <= 16'b0000_0000_0000_0000; //第 1 个寄存器同时清零
  VecResult2[ 1 ] <= VecResult2[ 1 ] + DatRAM2_dout * ConvCore2_dout; //第 2 行当前运算结果写入第 2 个寄存器
  VecResult2[ 0 ] <= 16'b0000_0000_0000_0000; //第 1 个寄存器同时清零
  VecResult3[ 1 ] <= VecResult3[ 1 ] + DatRAM3_dout * ConvCore3_dout; //第 3 行当前运算结果写入第 2 个寄存器
  VecResult3[ 0 ] <= 16'b0000_0000_0000_0000; //第 1 个寄存器同时清零
 end 
end 
//////////////////////////////////////////////////////////////////////////////////////////////////////// 

/////////计算每个卷积运算结果（根据 addr_TempRAM 的奇偶性，奇数：连接 VecResult[0]保存的结果；偶数：连接 VecResult[1]保存的结果）///////// 
assign conv_result = addr_TempRAM[0] ? VecResult1[0] + VecResult2[0] + VecResult3[0] : VecResult1[1] + VecResult2[1] + VecResult3[1]; 
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////// 

//数据存储器输出数据有效信号 DatRAMdout_valid 延迟 1 个时钟周期（判断 DatRAMdout_valid 信号的边沿跳变）// 
always @( posedge clk or negedge rst_n ) 
begin 
 if( !rst_n ) 
 begin 
  delay_DatRAMdout_valid <= 1'b0; 
 end 
 else 
 begin 
  delay_DatRAMdout_valid <= DatRAMdout_valid; //延迟 1 个时钟周期
 end 
end 

//卷积运算结果临时存储器读使能 rdTempRAM_en 延迟 2 个时钟周期（与读出的数据时序对齐）// 
always @( posedge clk or negedge rst_n ) 
begin 
 if( !rst_n ) 
 begin 
  delay_rdTempRAM_en[ 0 ] <= 1'b0; 
  delay_rdTempRAM_en[ 1 ] <= 1'b0; 
 end 
 else 
 begin 
  delay_rdTempRAM_en[ 0 ] <= rdTempRAM_en; //延迟第 1 个时钟周期
  delay_rdTempRAM_en[ 1 ] <= delay_rdTempRAM_en[ 0 ]; //延迟第 2 个时钟周期
 end 
end 

//模块输出数据有效信号 dataout_valid 延迟 1 个时钟周期（判断输出结果状态结束）// 
always @( posedge clk or negedge rst_n ) 
begin 
 if( !rst_n ) 
 begin 
  delay_dataout_valid <= 1'b0; 
 end 
 else 
 begin 
  delay_dataout_valid <= dataout_valid; //延迟 1 个时钟周期
 end 
end 
///////////////////////////////////////////////////////////////////// 

/**************************************************************************************************************************/ 
/*****************************连接模块输出信号（输出卷积运算结果有效信号和卷积运算结果）***************************/ 
assign dataout_valid = ( state == DAT_OUT ) ? delay_rdTempRAM_en[ 1 ] : 1'b0; //连接输出数据有效信号
assign dataout = ( state == DAT_OUT ) ? TempRAM_dout : 16'b0000_0000_0000_0000; //连接输出数据
/***********************************************************************************************************/ 

endmodule