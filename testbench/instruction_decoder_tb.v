
`timescale 1ns/1ps

module instruction_decoder_tb;

    reg [15:0] instruction;

    wire [3:0] opcode;
    wire [2:0] rd;
    wire [2:0] rs;
    wire [2:0] rt;
    wire [7:0] immediate;
    wire [7:0] memory_address;
    wire [7:0] jump_address;

    nova8_instruction_decoder uut (
        .instruction(instruction),
        .opcode(opcode),
        .rd(rd),
        .rs(rs),
        .rt(rt),
        .immediate(immediate),
        .memory_address(memory_address),
        .jump_address(jump_address)
    );

    initial begin

        $dumpfile("instruction_decoder.vcd");
        $dumpvars(0, instruction_decoder_tb);

        // Test register instruction
        instruction = 16'b0001_010_011_100_000;
        #2;

        if (opcode !== 4'h1)
            $fatal(1, "Opcode failed");

        if (rd !== 3'd2)
            $fatal(1, "RD failed");

        if (rs !== 3'd3)
            $fatal(1, "RS failed");

        if (rt !== 3'd4)
            $fatal(1, "RT failed");

        // Test immediate instruction
        instruction = 16'h72A5;
        #2;

        if (opcode !== 4'h7 || rd !== 3'd1)
            $fatal(1, "LDI decoding failed");

        if (immediate !== 8'hA5)
            $fatal(1, "Immediate decoding failed");

        // Test memory address
        instruction = 16'h920A;
        #2;

        if (opcode !== 4'h9)
            $fatal(1, "STORE opcode failed");

        if (memory_address !== 8'h0A)
            $fatal(1, "Memory address failed");

        // Test jump address
        instruction = 16'hB440;
        #2;

        if (opcode !== 4'hB)
            $fatal(1, "JMP opcode failed");

        if (jump_address !== 8'h40)
            $fatal(1, "Jump address failed");

        $display("--------------------------------");
        $display("ALL UPDATED DECODER TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
