module sys_Comp4678
(
    clock,
    reset,
    dataout
);

input           clock;
input           reset;
output  [3:0]   dataout;

/* 两路 4 位随机数输出 */
wire [3:0] dataA_raw;
wire [3:0] dataB_raw;

/* 两路随机数有效信号 */
wire dataA_valid;
wire dataB_valid;

/* 送入比较器的两个 4 位数据 */
reg [3:0] dataA;
reg [3:0] dataB;

/* 产生随机数生成器使能信号 */
reg [3:0] en_cnt;

wire datagen_en_A;
wire datagen_en_B;

/* 
   A 和 B 的使能错开 1 个时钟周期。
   原因：如果两个 PixDat_Gen4678 内部初值完全一样，
   同时启动会产生完全相同的数据，比较器就没有意义。
*/
assign datagen_en_A = reset && (en_cnt == 4'd0);
assign datagen_en_B = reset && (en_cnt == 4'd1);

/*====================================================
  产生周期性使能脉冲
  每 8 个时钟周期启动一次随机数输出
====================================================*/
always @(posedge clock or negedge reset)
begin
    if(!reset)
    begin
        en_cnt <= 4'd0;
    end
    else if(en_cnt == 4'd7)
    begin
        en_cnt <= 4'd0;
    end
    else
    begin
        en_cnt <= en_cnt + 4'd1;
    end
end

/*====================================================
  例化第 1 个 4 位随机数生成器，产生 dataA
====================================================*/
PixDat_Gen4678 u_pixdat_gen_A
(
    .clk            (clock),
    .rst_n          (reset),
    .datagen_en     (datagen_en_A),
    .dataout_valid  (dataA_valid),
    .dataout        (dataA_raw)
);

/*====================================================
  例化第 2 个 4 位随机数生成器，产生 dataB
====================================================*/
PixDat_Gen4678 u_pixdat_gen_B
(
    .clk            (clock),
    .rst_n          (reset),
    .datagen_en     (datagen_en_B),
    .dataout_valid  (dataB_valid),
    .dataout        (dataB_raw)
);

/*====================================================
  在随机数有效时锁存 dataA
====================================================*/
always @(posedge clock or negedge reset)
begin
    if(!reset)
    begin
        dataA <= 4'b0000;
    end
    else if(dataA_valid)
    begin
        dataA <= dataA_raw;
    end
    else
    begin
        dataA <= dataA;
    end
end

/*====================================================
  在随机数有效时锁存 dataB
====================================================*/
always @(posedge clock or negedge reset)
begin
    if(!reset)
    begin
        dataB <= 4'b0000;
    end
    else if(dataB_valid)
    begin
        dataB <= dataB_raw;
    end
    else
    begin
        dataB <= dataB;
    end
end

/*====================================================
  例化比较器模块
====================================================*/
Comp4678 u_comp
(
    .clock      (clock),
    .reset      (reset),
    .dataA      (dataA),
    .dataB      (dataB),
    .dataout    (dataout)
);

endmodule