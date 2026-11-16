
`timescale 1ns/1ps

module nova8_flags_tb;

    reg clk;
    reg reset;

    wire [7:0] pc;
    wire halted;

    integer cycles;
    reg add_flags_passed;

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
        add_flags_passed = 0;

        #1;

        // Load maximum 8-bit value and 1
        dut.instruction_memory.memory[0] = 16'h72FF; // LDI R1, 255
        dut.instruction_memory.memory[1] = 16'h7401; // LDI R2, 1

        // Addition overflow: 255 + 1 = 0
        dut.instruction_memory.memory[2] = 16'h1650; // ADD R3, R1, R2

        // Subtraction underflow: 0 - 1 = 255
        dut.instruction_memory.memory[3] = 16'h2810; // SUB R4, R0, R2

        dut.instruction_memory.memory[4] = 16'hF000; // HALT

        #11;
        reset = 0;

        // Wait until the ADD instruction reaches WRITEBACK
        while (!(dut.instruction_register == 16'h1650 &&
                 dut.controller_state == 3'd4) &&
                 cycles < 200) begin
            @(negedge clk);
            cycles = cycles + 1;
        end

        #1;

        // Check ADD flags
        if (dut.alu_result == 8'd0 &&
            dut.zero_flag == 1'b1 &&
            dut.carry_flag == 1'b1)
            add_flags_passed = 1;

        // Continue until HALT
        while (!halted && cycles < 300) begin
            @(posedge clk);
            cycles = cycles + 1;
        end

        #1;

        $display("--------------------------------");
        $display("      NOVA-8 FLAGS TEST");
        $display("--------------------------------");

        $display("ADD result = %d", dut.register_file.registers[3]);
        $display("ADD flags passed = %b", add_flags_passed);

        $display("SUB result = %d", dut.register_file.registers[4]);
        $display("Final zero flag = %b", dut.zero_flag);
        $display("Final carry flag = %b", dut.carry_flag);

        if (halted &&
            add_flags_passed &&
            dut.register_file.registers[3] == 8'd0 &&
            dut.register_file.registers[4] == 8'd255 &&
            dut.zero_flag == 1'b0 &&
            dut.carry_flag == 1'b0) begin

            $display("--------------------------------");
            $display("NOVA-8 FLAGS TEST PASSED!");
            $display("--------------------------------");

        end
        else begin
            $display("--------------------------------");
            $display("NOVA-8 FLAGS TEST FAILED!");
            $display("--------------------------------");
        end

        $finish;
    end

endmodule
