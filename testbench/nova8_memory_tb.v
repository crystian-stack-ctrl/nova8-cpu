
`timescale 1ns/1ps

module nova8_memory_tb;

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

        // Load test values
        dut.instruction_memory.memory[0] = 16'h72A5; // LDI R1, A5
        dut.instruction_memory.memory[1] = 16'h745A; // LDI R2, 5A

        // Store at first and last memory addresses
        dut.instruction_memory.memory[2] = 16'h9200; // STORE R1, 00
        dut.instruction_memory.memory[3] = 16'h94FF; // STORE R2, FF

        // Read back the stored values
        dut.instruction_memory.memory[4] = 16'h8600; // LOAD R3, 00
        dut.instruction_memory.memory[5] = 16'h88FF; // LOAD R4, FF

        dut.instruction_memory.memory[6] = 16'hF000; // HALT

        #11;
        reset = 0;

        while (!halted && cycles < 300) begin
            @(posedge clk);
            cycles = cycles + 1;
        end

        #1;

        $display("--------------------------------");
        $display("    NOVA-8 MEMORY TEST");
        $display("--------------------------------");

        $display("Memory[0]   = %h",
                 dut.data_memory.memory[8'h00]);

        $display("Memory[255] = %h",
                 dut.data_memory.memory[8'hFF]);

        $display("R3 = %h", dut.register_file.registers[3]);
        $display("R4 = %h", dut.register_file.registers[4]);
        $display("Halted = %b", halted);

        if (halted &&
            dut.data_memory.memory[8'h00] == 8'hA5 &&
            dut.data_memory.memory[8'hFF] == 8'h5A &&
            dut.register_file.registers[3] == 8'hA5 &&
            dut.register_file.registers[4] == 8'h5A) begin

            $display("--------------------------------");
            $display("NOVA-8 MEMORY TEST PASSED!");
            $display("--------------------------------");

        end
        else begin
            $display("--------------------------------");
            $display("NOVA-8 MEMORY TEST FAILED!");
            $display("--------------------------------");
        end

        $finish;
    end

endmodule
