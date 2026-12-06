 //代码3：Dataflow description of 2-to-1-line multiplexer
 module yqh_5407_2_3(A,B,SEL,L);
 input A,B,SEL;
 output L;
 assign L = SEL ? B : A;
 endmodule