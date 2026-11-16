`timescale 1ns/1ps

module conditional_branch_tb;

    reg clk;
    reg reset;

    wire [7:0] pc;
    wire halted;

    integer cycles;

    nova8_cpu #(
        .PROGRAM_FILE("programs/conditional_branch.hex")
    ) dut (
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

        #20;
        reset = 0;

        while (!halted && cycles < 200) begin
            #10;
            cycles = cycles + 1;
        end

        $display("================================");
        $display(" CONDITIONAL BRANCH TEST");
        $display("================================");

        $display("R1 = %d", dut.register_file.registers[1]);
        $display("R2 = %d", dut.register_file.registers[2]);
        $display("R3 = %d", dut.register_file.registers[3]);
        $display("MEM[62] = %d", dut.data_memory.memory[62]);
        $display("CPU HALTED = %d", halted);

        if (
            dut.register_file.registers[3] == 1 &&
            dut.data_memory.memory[62] == 1 &&
            halted == 1
        ) begin
            $display("");
            $display("CONDITIONAL BRANCH TEST PASSED!");
        end
        else begin
            $display("");
            $display("CONDITIONAL BRANCH TEST FAILED!");
        end

        $display("================================");

        $finish;
    end

endmodule