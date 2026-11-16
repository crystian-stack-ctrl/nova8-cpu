
`timescale 1ns/1ps

module cpu_controller_tb;

    reg clk;
    reg reset;
    reg halt_instruction;
    reg memory_instruction;
    reg writeback_instruction;

    wire instruction_read;
    wire decode_enable;
    wire execute_enable;
    wire memory_enable;
    wire writeback_enable;
    wire halted;
    wire [2:0] state;

    nova8_cpu_controller uut (
        .clk(clk),
        .reset(reset),
        .halt_instruction(halt_instruction),
        .memory_instruction(memory_instruction),
        .writeback_instruction(writeback_instruction),
        .instruction_read(instruction_read),
        .decode_enable(decode_enable),
        .execute_enable(execute_enable),
        .memory_enable(memory_enable),
        .writeback_enable(writeback_enable),
        .halted(halted),
        .state(state)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("cpu_controller.vcd");
        $dumpvars(0, cpu_controller_tb);

        clk = 0;
        reset = 1;
        halt_instruction = 0;
        memory_instruction = 0;
        writeback_instruction = 0;

        // Reset
        #10;
        reset = 0;

        // FETCH
        #1;
        if (state !== 3'd0 || instruction_read !== 1'b1)
            $fatal(1, "FETCH state failed");

        // DECODE
        #9;
        if (state !== 3'd1 || decode_enable !== 1'b1)
            $fatal(1, "DECODE state failed");

        // EXECUTE
        #10;
        if (state !== 3'd2 || execute_enable !== 1'b1)
            $fatal(1, "EXECUTE state failed");

        // Return to FETCH for a simple instruction
        #10;
        if (state !== 3'd0)
            $fatal(1, "Return to FETCH failed");

        // Move through FETCH and DECODE
        #10;
        memory_instruction = 1;
        #10;

        // EXECUTE should transition to MEMORY
        #10;
        if (state !== 3'd3 || memory_enable !== 1'b1)
            $fatal(1, "MEMORY state failed");

        // MEMORY should transition to WRITEBACK
        memory_instruction = 0;
        writeback_instruction = 1;
        #10;

        if (state !== 3'd4 || writeback_enable !== 1'b1)
            $fatal(1, "WRITEBACK state failed");

        // WRITEBACK returns to FETCH
        #10;
        if (state !== 3'd0)
            $fatal(1, "WRITEBACK return failed");

        // Test HALT
        writeback_instruction = 0;
        #10;
        halt_instruction = 1;
        #10;
        #10;

        if (state !== 3'd5 || halted !== 1'b1)
            $fatal(1, "HALT state failed");

        $display("--------------------------------");
        $display("ALL CPU CONTROLLER TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
