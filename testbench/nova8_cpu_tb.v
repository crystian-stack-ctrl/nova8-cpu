
`timescale 1ns/1ps

module nova8_cpu_tb;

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

        // Program instructions
        dut.instruction_memory.memory[0] = 16'h7205; // LDI R1, 5
        dut.instruction_memory.memory[1] = 16'h7403; // LDI R2, 3
        dut.instruction_memory.memory[2] = 16'h1650; // ADD R3, R1, R2
        dut.instruction_memory.memory[3] = 16'h9620; // STORE R3, 0x20
        dut.instruction_memory.memory[4] = 16'h8820; // LOAD R4, 0x20
        dut.instruction_memory.memory[5] = 16'hF000; // HALT

        #11;
        reset = 0;

        while (!halted && cycles < 200) begin
            @(posedge clk);
            cycles = cycles + 1;
        end

        #1;

        $display("--------------------------------");
        $display("       NOVA-8 CPU TEST");
        $display("--------------------------------");

        $display("R1 = %d", dut.register_file.registers[1]);
        $display("R2 = %d", dut.register_file.registers[2]);
        $display("R3 = %d", dut.register_file.registers[3]);
        $display("R4 = %d", dut.register_file.registers[4]);
        $display("Memory[0x20] = %d",
                 dut.data_memory.memory[8'h20]);
        $display("PC = %d", pc);
        $display("Halted = %b", halted);

        if (halted &&
            dut.register_file.registers[1] == 8'd5 &&
            dut.register_file.registers[2] == 8'd3 &&
            dut.register_file.registers[3] == 8'd8 &&
            dut.register_file.registers[4] == 8'd8 &&
            dut.data_memory.memory[8'h20] == 8'd8) begin

            $display("--------------------------------");
            $display("NOVA-8 CPU TEST PASSED!");
            $display("--------------------------------");

        end
        else begin
            $display("--------------------------------");
            $display("NOVA-8 CPU TEST FAILED!");
            $display("--------------------------------");
        end

        $finish;
    end

endmodule

