 //代码2：Gate-level description of a 2-to-1-line multiplexer
 module yqh_5407_2_2(A,B,SEL,L);
 input A,B,SEL;
 output L;
 tri L;
 bufif0 (L,A,SEL);
 bufif1 (L,B,SEL);
 endmodule