module Add (
    input  [7:0] pc,
    output [7:0] pc_next
);

assign pc_next = (pc >= 8'h0E) ? 8'h00 : pc + 8'd2;

endmodule