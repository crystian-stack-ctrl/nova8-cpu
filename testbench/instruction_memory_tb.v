
`timescale 1ns/1ps

module instruction_memory_tb;

    reg [7:0] address;
    wire [15:0] instruction;

    nova8_instruction_memory uut (
        .address(address),
        .instruction(instruction)
    );

    initial begin

        $dumpfile("instruction_memory.vcd");
        $dumpvars(0, instruction_memory_tb);

        // Test initial memory contents
        address = 8'h00;
        #2;

        if (instruction !== 16'h0000)
            $fatal(1, "Memory initialization failed");

        address = 8'h80;
        #2;

        if (instruction !== 16'h0000)
            $fatal(1, "Middle memory read failed");

        address = 8'hFF;
        #2;

        if (instruction !== 16'h0000)
            $fatal(1, "Last memory location read failed");

        $display("--------------------------------");
        $display("ALL INSTRUCTION MEMORY TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
