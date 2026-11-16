
`timescale 1ns/1ps

module program_counter_tb;

    reg clk;
    reg reset;
    reg enable;
    reg jump;
    reg [7:0] jump_address;

    wire [7:0] pc;

    nova8_program_counter uut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .jump(jump),
        .jump_address(jump_address),
        .pc(pc)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("program_counter.vcd");
        $dumpvars(0, program_counter_tb);

        clk = 0;
        reset = 1;
        enable = 0;
        jump = 0;
        jump_address = 0;

        // Test reset
        #10;
        reset = 0;

        if (pc !== 8'h00)
            $fatal(1, "PC reset failed");

        // Test counting
        enable = 1;
        #10;

        if (pc !== 8'h01)
            $fatal(1, "PC increment failed");

        #10;

        if (pc !== 8'h02)
            $fatal(1, "PC second increment failed");

        // Test jump
        enable = 0;
        jump = 1;
        jump_address = 8'h40;
        #10;

        if (pc !== 8'h40)
            $fatal(1, "PC jump failed");

        // Test holding its value
        jump = 0;
        #10;

        if (pc !== 8'h40)
            $fatal(1, "PC hold failed");

        $display("--------------------------------");
        $display("ALL PROGRAM COUNTER TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
