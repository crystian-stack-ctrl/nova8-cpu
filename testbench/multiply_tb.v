
`timescale 1ns/1ps

module multiply_tb;

    reg clk;
    reg reset;

    wire [7:0] pc;
    wire halted;

    nova8_cpu #(
        .PROGRAM_FILE("programs/multiply.hex")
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

        if (dut.register_file.registers[1] !== 8'd4)
            $fatal(1, "MULTIPLICAND FAILED");

        if (dut.register_file.registers[2] !== 8'd0)
            $fatal(1, "COUNTER FAILED");

        if (dut.register_file.registers[3] !== 8'd12)
            $fatal(1, "PRODUCT FAILED");

        if (dut.data_memory.memory[61] !== 8'd12)
            $fatal(1, "MEMORY FAILED");

        $display("====================================");
        $display(" MULTIPLICATION TEST PASSED!");
        $display("====================================");
        $display("MULTIPLICAND = %0d", dut.register_file.registers[1]);
        $display("COUNTER = %0d", dut.register_file.registers[2]);
        $display("PRODUCT = %0d", dut.register_file.registers[3]);
        $display("MEM[61] = %0d", dut.data_memory.memory[61]);
        $display("CPU HALTED = %0d", halted);
        $display("====================================");

        $finish;
    end

    initial begin
        #5000;
        $fatal(1, "TIMEOUT: CPU DID NOT HALT");
    end

endmodule
