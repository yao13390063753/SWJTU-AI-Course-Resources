`timescale 1ns/1ps

module mem (
    input  [7:0] data,
    input  [5:0] address,
    input        wren,
    input        clock,
    output [7:0] q
);

    reg [7:0] memory [0:63];
    integer i;

    initial begin
        for (i = 0; i < 64; i = i + 1)
            memory[i] = 8'h00;

        memory[6'h00] = 8'h00;
        memory[6'h01] = 8'h15;
        memory[6'h02] = 8'h24;
        memory[6'h03] = 8'hD0;
        memory[6'h04] = 8'h1F;
        memory[6'h05] = 8'h94;
        memory[6'h06] = 8'h31;
        memory[6'h07] = 8'hE0;
        memory[6'h08] = 8'h1E;
        memory[6'h09] = 8'h41;
        memory[6'h0A] = 8'hA1;
        memory[6'h0B] = 8'h61;
        memory[6'h0C] = 8'h84;
        memory[6'h0D] = 8'h51;
        memory[6'h0E] = 8'h28;
        memory[6'h0F] = 8'h2D;
        memory[6'h10] = 8'h7B;
        memory[6'h11] = 8'hD0;
        memory[6'h12] = 8'h1E;
        memory[6'h13] = 8'hC0;
        memory[6'h14] = 8'h19;
        memory[6'h15] = 8'hD0;
        memory[6'h16] = 8'h1D;
        memory[6'h17] = 8'hB0;
        memory[6'h18] = 8'h13;
        memory[6'h19] = 8'hF0;
        memory[6'h1A] = 8'h00;
        memory[6'h1B] = 8'h00;
        memory[6'h1C] = 8'h00;
        memory[6'h1D] = 8'h00;
        memory[6'h1E] = 8'h00;
        memory[6'h1F] = 8'h39;
    end

    assign q = memory[address];

    always @(posedge clock) begin
        if (wren)
            memory[address] <= data;
    end

endmodule