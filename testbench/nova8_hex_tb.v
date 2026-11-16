
`timescale 1ns/1ps

module nova8_hex_tb;

    reg clk;
    reg reset;

    wire [7:0] pc;
    wire halted;

    nova8_cpu #(
        .PROGRAM_FILE("programs/first_program.hex")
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

        #20;
        reset = 0;

        wait(halted == 1'b1);
        #10;

        if (dut.register_file.registers[0] !== 8'd250)
            $fatal(1, "R0 FAILED");

        if (dut.register_file.registers[1] !== 8'd17)
            $fatal(1, "R1 FAILED");

        if (dut.register_file.registers[2] !== 8'd17)
            $fatal(1, "R2 FAILED");

        if (dut.register_file.registers[3] !== 8'd17)
            $fatal(1, "R3 FAILED");

        if (dut.register_file.registers[4] !== 8'd12)
            $fatal(1, "R4 FAILED");

        if (dut.register_file.registers[5] !== 8'd4)
            $fatal(1, "R5 FAILED");

        if (dut.register_file.registers[6] !== 8'd13)
            $fatal(1, "R6 FAILED");

        if (dut.register_file.registers[7] !== 8'd9)
            $fatal(1, "R7 FAILED");

        if (dut.data_memory.memory[40] !== 8'd17)
            $fatal(1, "MEMORY FAILED");

        $display("====================================");
        $display(" FULL INSTRUCTION TEST PASSED!");
        $display("====================================");
        $display("R0 = %0d", dut.register_file.registers[0]);
        $display("R1 = %0d", dut.register_file.registers[1]);
        $display("R2 = %0d", dut.register_file.registers[2]);
        $display("R3 = %0d", dut.register_file.registers[3]);
        $display("R4 = %0d", dut.register_file.registers[4]);
        $display("R5 = %0d", dut.register_file.registers[5]);
        $display("R6 = %0d", dut.register_file.registers[6]);
        $display("R7 = %0d", dut.register_file.registers[7]);
        $display("MEM[40] = %0d", dut.data_memory.memory[40]);
        $display("CPU HALTED = %0d", halted);
        $display("====================================");

        $finish;
    end

    initial begin
        #5000;
        $fatal(1, "TIMEOUT: CPU DID NOT HALT");
    end

endmodule
