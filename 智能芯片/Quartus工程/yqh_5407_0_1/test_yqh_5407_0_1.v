`timescale 1ns / 1ns;
module test_yqh_5407_0_1;

  // Inputs
  reg clk;
  reg rst;
  wire  [3:0] Q;

  yqh_5407_0_1 uut (
    .clk(clk),
	.rst(rst),
    .Q(Q)
  );

  initial begin
    clk = 1'b0;
	 rst = 1'b0;
    #10;       
	 rst = 1'b1;
    #2000;
    $stop;
  end

  // Clock generation
  always #10 clk = ~clk;
endmodule