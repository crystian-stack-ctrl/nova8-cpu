
`timescale 1ns/1ps

module nova8_pc_tb;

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

        // Sequential instruction
        dut.instruction_memory.memory[0] = 16'h7201; // LDI R1, 1

        // Jump directly to address 4
        dut.instruction_memory.memory[1] = 16'hB004; // JMP 4

        // This instruction must be skipped
        dut.instruction_memory.memory[2] = 16'h7463; // LDI R2, 99

        dut.instruction_memory.memory[3] = 16'hB006; // JMP 6

        // Jump destination
        dut.instruction_memory.memory[4] = 16'h7407; // LDI R2, 7

        dut.instruction_memory.memory[5] = 16'hF000; // HALT

        #11;
        reset = 0;

        while (!halted && cycles < 200) begin
            @(posedge clk);
            cycles = cycles + 1;
        end

        #1;

        $display("--------------------------------");
        $display("       NOVA-8 PC TEST");
        $display("--------------------------------");

        $display("R1 = %d", dut.register_file.registers[1]);
        $display("R2 = %d", dut.register_file.registers[2]);
        $display("Program Counter = %d", pc);
        $display("Halted = %b", halted);

        if (halted &&
            dut.register_file.registers[1] == 8'd1 &&
            dut.register_file.registers[2] == 8'd7 &&
            pc == 8'd6) begin

            $display("--------------------------------");
            $display("NOVA-8 PC TEST PASSED!");
            $display("--------------------------------");

        end
        else begin
            $display("--------------------------------");
            $display("NOVA-8 PC TEST FAILED!");
            $display("--------------------------------");
        end

        $finish;
    end

endmodule
