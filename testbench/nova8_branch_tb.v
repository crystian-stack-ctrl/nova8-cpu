
`timescale 1ns/1ps

module nova8_branch_tb;

    reg clk;
    reg reset;

    wire [7:0] pc;
    wire halted;

    integer cycles;

    nova8_cpu dut (
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .halted(halted)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        cycles = 0;

        #1;

        // Load equal values
        dut.instruction_memory.memory[0] = 16'h7205; // LDI R1, 5
        dut.instruction_memory.memory[1] = 16'h7405; // LDI R2, 5

        // Compare equal values and jump
        dut.instruction_memory.memory[2] = 16'hD050; // CMP R0, R1, R2
        dut.instruction_memory.memory[3] = 16'hC006; // JZ 6

        // This instruction must be skipped
        dut.instruction_memory.memory[4] = 16'h7663; // LDI R3, 99

        dut.instruction_memory.memory[5] = 16'hB007; // JMP 7

        // Branch destination
        dut.instruction_memory.memory[6] = 16'h7642; // LDI R3, 66

        // Compare unequal values
        dut.instruction_memory.memory[7] = 16'h7801; // LDI R4, 1
        dut.instruction_memory.memory[8] = 16'hD0E0; // CMP R0, R3, R4

        // Must NOT jump because values are unequal
        dut.instruction_memory.memory[9] = 16'hC00C; // JZ 12

        dut.instruction_memory.memory[10] = 16'h7A07; // LDI R5, 7
        dut.instruction_memory.memory[11] = 16'hB00D; // JMP 13

        // Must be skipped
        dut.instruction_memory.memory[12] = 16'h7A63; // LDI R5, 99

        dut.instruction_memory.memory[13] = 16'hF000; // HALT

        #11;
        reset = 0;

        while (!halted && cycles < 400) begin
            @(posedge clk);
            cycles = cycles + 1;
        end

        #1;

        $display("--------------------------------");
        $display("     NOVA-8 BRANCH TEST");
        $display("--------------------------------");

        $display("R3 = %d", dut.register_file.registers[3]);
        $display("R5 = %d", dut.register_file.registers[5]);
        $display("Zero flag = %b", dut.zero_flag);
        $display("Halted = %b", halted);

        if (halted &&
            dut.register_file.registers[3] == 8'd66 &&
            dut.register_file.registers[5] == 8'd7 &&
            dut.zero_flag == 1'b0) begin

            $display("--------------------------------");
            $display("NOVA-8 BRANCH TEST PASSED!");
            $display("--------------------------------");

        end
        else begin
            $display("--------------------------------");
            $display("NOVA-8 BRANCH TEST FAILED!");
            $display("--------------------------------");
        end

        $finish;
    end

endmodule
