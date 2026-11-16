
`timescale 1ns/1ps

module alu_mux_tb;

    reg [7:0] register_data;
    reg [7:0] immediate_data;
    reg select_immediate;

    wire [7:0] alu_input;

    nova8_alu_mux uut (
        .register_data(register_data),
        .immediate_data(immediate_data),
        .select_immediate(select_immediate),
        .alu_input(alu_input)
    );

    initial begin

        $dumpfile("alu_mux.vcd");
        $dumpvars(0, alu_mux_tb);

        // Initialize inputs
        register_data = 8'h25;
        immediate_data = 8'hA5;

        // Select register data
        select_immediate = 0;
        #2;

        if (alu_input !== 8'h25)
            $fatal(1, "Register selection failed");

        // Select immediate data
        select_immediate = 1;
        #2;

        if (alu_input !== 8'hA5)
            $fatal(1, "Immediate selection failed");

        // Change register data
        register_data = 8'h77;
        select_immediate = 0;
        #2;

        if (alu_input !== 8'h77)
            $fatal(1, "Register input update failed");

        $display("--------------------------------");
        $display("ALL ALU MUX TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
