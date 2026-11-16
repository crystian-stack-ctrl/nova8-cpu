
`timescale 1ns/1ps

module nova8_alu_ops_tb;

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

        // Load initial values
        dut.instruction_memory.memory[0] = 16'h720C; // LDI R1, 12
        dut.instruction_memory.memory[1] = 16'h740A; // LDI R2, 10

        // ALU operations
        dut.instruction_memory.memory[2] = 16'h2650; // SUB R3, R1, R2
        dut.instruction_memory.memory[3] = 16'h3850; // AND R4, R1, R2
        dut.instruction_memory.memory[4] = 16'h4A50; // OR R5, R1, R2
        dut.instruction_memory.memory[5] = 16'h5C50; // XOR R6, R1, R2
        dut.instruction_memory.memory[6] = 16'h6E40; // NOT R7, R1
        dut.instruction_memory.memory[7] = 16'hA080; // MOV R0, R2
        dut.instruction_memory.memory[8] = 16'hF000; // HALT

        #11;
        reset = 0;

        while (!halted && cycles < 300) begin
            @(posedge clk);
            cycles = cycles + 1;
        end

        #1;

        $display("--------------------------------");
        $display("       NOVA-8 ALU TEST");
        $display("--------------------------------");

        $display("SUB R3 = %d", dut.register_file.registers[3]);
        $display("AND R4 = %d", dut.register_file.registers[4]);
        $display("OR  R5 = %d", dut.register_file.registers[5]);
        $display("XOR R6 = %d", dut.register_file.registers[6]);
        $display("NOT R7 = %h", dut.register_file.registers[7]);
        $display("MOV R0 = %d", dut.register_file.registers[0]);
        $display("Halted = %b", halted);

        if (halted &&
            dut.register_file.registers[3] == 8'd2 &&
            dut.register_file.registers[4] == 8'd8 &&
            dut.register_file.registers[5] == 8'd14 &&
            dut.register_file.registers[6] == 8'd6 &&
            dut.register_file.registers[7] == 8'hF3 &&
            dut.register_file.registers[0] == 8'd10) begin

            $display("--------------------------------");
            $display("NOVA-8 ALU TEST PASSED!");
            $display("--------------------------------");

        end
        else begin
            $display("--------------------------------");
            $display("NOVA-8 ALU TEST FAILED!");
            $display("--------------------------------");
        end

        $finish;
    end

endmodule
