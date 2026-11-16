`timescale 1ns/1ps

module pc_mux_tb;

    reg [7:0] sequential_address;
    reg [7:0] jump_address;
    reg jump_enable;

    wire [7:0] next_address;

    nova8_pc_mux uut (
        .sequential_address(sequential_address),
        .jump_address(jump_address),
        .jump_enable(jump_enable),
        .next_address(next_address)
    );

    initial begin

        $dumpfile("pc_mux.vcd");
        $dumpvars(0, pc_mux_tb);

        sequential_address = 8'h10;
        jump_address = 8'h80;

        // Test normal sequential execution
        jump_enable = 0;
        #2;

        if (next_address !== 8'h10)
            $fatal(1, "Sequential address selection failed");

        // Test jump
        jump_enable = 1;
        #2;

        if (next_address !== 8'h80)
            $fatal(1, "Jump address selection failed");

        $display("--------------------------------");
        $display("ALL PC MUX TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule