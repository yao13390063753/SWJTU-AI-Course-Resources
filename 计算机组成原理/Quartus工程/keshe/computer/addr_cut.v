module addr_cut(
    input  [11:0] addr12,
    output [5:0]  addr6
);

    assign addr6 = addr12[5:0];

endmodule