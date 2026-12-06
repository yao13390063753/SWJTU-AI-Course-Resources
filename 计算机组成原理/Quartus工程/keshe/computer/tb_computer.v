`timescale 1ns/1ps

module tb_computer;

    reg reset;
    reg clock;

    wire write_read;
    wire [11:0] M_address;
    wire overflow;
    wire [7:0] M_data_out;
    wire [7:0] M_q;

    computer uut (
        .reset(reset),
        .clock(clock),
        .write_read(write_read),
        .M_address(M_address),
        .overflow(overflow),
        .M_data_out(M_data_out),
        .M_q(M_q)
    );

    // clock period = 20 ns
    initial begin
        clock = 1'b0;
        forever #10 clock = ~clock;
    end

    // reset and simulation control
    initial begin
        reset = 1'b0;      // active-low reset
        #50;
        reset = 1'b1;      // release reset

        #5000;             // enough time to run the test program

        $stop;
    end

endmodule